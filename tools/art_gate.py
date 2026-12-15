#!/usr/bin/env python3
"""Render acceptance gate: compare new Blender renders with shipped art at native size.

The render scripts write straight into art/, so the default reference is the committed
file at --ref (HEAD):

    blender ... -P tools/render_enemies.py -- imp
    python tools/art_gate.py art/enemies/imp.png

For renders kept elsewhere, pass --against FILE_OR_DIR. Exit 0 = pass, 1 = rejected,
2 = bad usage. A contact sheet (shipped, candidate, changed pixels; 1:1, never scaled)
is written to build/art_gate/ for the owner to look at. A pass is not art approval.
"""
import argparse
import io
import subprocess
import sys
from pathlib import Path

try:
    from PIL import Image, ImageChops, ImageDraw
except ImportError:
    sys.exit("art_gate: Pillow is required and not installed for this Python (%s)." % sys.executable)

ROOT = Path(__file__).resolve().parents[1]
DIRECTIONS = 8  # character and enemy sheets have one row per facing


def cell_size(image, override=None):
    """Square cell edge of a sprite sheet; 0 means treat the image as one frame."""
    if override is not None:
        return override
    w, h = image.size
    cell = h // DIRECTIONS
    return cell if h % DIRECTIONS == 0 and cell >= 48 and w % cell == 0 else 0


def cells(image, cell):
    w, h = image.size
    if not cell:
        return [image]
    return [image.crop((x, y, x + cell, y + cell)) for y in range(0, h, cell) for x in range(0, w, cell)]


def solid_bbox(frame):
    return frame.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()


def alpha_stats(image):
    hist = image.getchannel("A").histogram()
    visible = sum(hist[1:])
    return (sum(hist[1:255]) / visible if visible else 0.0), visible


def opaque_colors(image):
    """{rgb: pixel count} for solid pixels."""
    found = {}
    for count, (r, g, b, a) in image.getcolors(image.width * image.height):
        if a >= 128:
            found[(r, g, b)] = found.get((r, g, b), 0) + count
    return found


def foreign_fraction(shipped, candidate, distance):
    """Share of the candidate's solid pixels whose colour is far from every shipped colour."""
    base = list(opaque_colors(shipped))
    new = opaque_colors(candidate)
    total = sum(new.values())
    if not total:
        return 0.0
    limit = distance * distance
    known = set(base)
    far = sum(n for c, n in new.items() if c not in known and
              all((c[0] - d[0]) ** 2 + (c[1] - d[1]) ** 2 + (c[2] - d[2]) ** 2 > limit for d in base))
    return far / total


def median(values):
    ordered = sorted(values)
    mid = len(ordered) // 2
    return ordered[mid] if len(ordered) % 2 else (ordered[mid - 1] + ordered[mid]) / 2


def compare(shipped, candidate, limits, cell=None):
    """Returns (failures, notes). Both images must be RGBA."""
    failures, notes = [], []
    if shipped.size != candidate.size:
        return ["dimensions %dx%d, shipped %dx%d" % (candidate.size + shipped.size)], notes
    cell = cell_size(shipped, cell)
    if cell and (shipped.width % cell or shipped.height % cell):
        return ["cell %d does not divide %dx%d" % ((cell,) + shipped.size)], notes

    old_soft, _ = alpha_stats(shipped)
    new_soft, visible = alpha_stats(candidate)
    if not visible:
        return ["candidate is fully transparent"], notes
    notes.append("soft-alpha pixels %.2f%% (shipped %.2f%%)" % (new_soft * 100, old_soft * 100))
    if new_soft > old_soft + limits.soft_alpha:
        failures.append("alpha edges softened: %.2f%% partial-alpha, shipped %.2f%%" % (new_soft * 100, old_soft * 100))

    baselines, centres, scales = [], [], []
    emptied, filled, clipped = [], [], []
    for index, (old, new) in enumerate(zip(cells(shipped, cell), cells(candidate, cell))):
        a, b = solid_bbox(old), solid_bbox(new)
        if a and not b:
            emptied.append(index)
        elif b and not a:
            filled.append(index)
        if not b:
            continue
        edges = lambda box, size: (box[0] == 0, box[1] == 0, box[2] == size[0], box[3] == size[1])
        if any(n and not (a and o) for n, o in zip(edges(b, new.size), edges(a or (1, 1, 0, 0), old.size))):
            clipped.append(index)
        if a:
            baselines.append(b[3] - a[3])
            centres.append((b[0] + b[2] - a[0] - a[2]) / 2)
            scales.append((b[3] - b[1]) / (a[3] - a[1]))
    if emptied:
        failures.append("%d frames are now empty (first: %d)" % (len(emptied), emptied[0]))
    if filled:
        failures.append("%d frames gained content that shipped empty (first: %d)" % (len(filled), filled[0]))
    if clipped:
        failures.append("%d frames newly touch the cell edge, likely clipped (first: %d)" % (len(clipped), clipped[0]))
    if scales:
        scale = median(scales)
        base, centre = max(map(abs, baselines)), max(map(abs, centres))
        notes.append("height x%.3f, worst foot shift %dpx, worst centre shift %.1fpx" % (scale, base, centre))
        if abs(scale - 1) > limits.scale:
            failures.append("scale changed: median frame height x%.3f" % scale)
        if base > limits.baseline:
            failures.append("pivot: feet/baseline moved up to %dpx" % base)
        if centre > limits.centre:
            failures.append("pivot: horizontal centre moved up to %.1fpx" % centre)

    foreign = foreign_fraction(shipped, candidate, limits.colour_distance)
    notes.append("colours %d (shipped %d), %.1f%% of pixels off-palette" %
                 (len(opaque_colors(candidate)), len(opaque_colors(shipped)), foreign * 100))
    if foreign > limits.off_palette:
        failures.append("palette drift: %.1f%% of pixels use colours unlike any shipped colour" % (foreign * 100))
    return failures, notes


def contact_sheet(shipped, candidate, path):
    """Native-pixel sheet: side by side for single frames, stacked for wide sheets."""
    width, height = max(shipped.width, candidate.width), max(shipped.height, candidate.height)
    panels = [("shipped", shipped), ("candidate", candidate)]
    if shipped.size == candidate.size:
        diff = ImageChops.difference(shipped, candidate)
        mask = Image.merge("RGB", diff.split()[:3]).convert("L")
        mask = ImageChops.lighter(mask, diff.getchannel("A")).point(lambda v: 255 if v else 0)
        changed = candidate.copy()
        changed.paste((255, 0, 200, 255), (0, 0), mask)
        panels.append(("changed (magenta)", changed))
    across = width <= 640
    label, gap, column = 16, 8, max(width, 112)
    size = ((column + gap) * len(panels), height + label) if across else (column, (height + label + gap) * len(panels))
    sheet = Image.new("RGBA", size, (112, 116, 120, 255))
    draw = ImageDraw.Draw(sheet)
    for i, (name, image) in enumerate(panels):
        x, y = ((column + gap) * i, 0) if across else (0, (height + label + gap) * i)
        draw.text((x + 2, y + 2), "%s %dx%d" % ((name,) + image.size), fill=(255, 255, 255, 255))
        sheet.alpha_composite(image, (x, y + label))
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


def load_reference(path, against, ref):
    if against:
        source = against / path.name if against.is_dir() else against
        return Image.open(source).convert("RGBA") if source.is_file() else None
    try:
        rel = path.resolve().relative_to(ROOT).as_posix()
    except ValueError:
        return None
    result = subprocess.run(["git", "-C", str(ROOT), "show", "%s:%s" % (ref, rel)], capture_output=True)
    return Image.open(io.BytesIO(result.stdout)).convert("RGBA") if result.returncode == 0 else None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("candidates", nargs="+", type=Path, help="PNG files or folders of new renders")
    parser.add_argument("--against", type=Path, help="shipped file or folder (default: the file at --ref)")
    parser.add_argument("--ref", default="HEAD", help="git revision holding the shipped art (default HEAD)")
    parser.add_argument("--out", type=Path, default=ROOT / "build" / "art_gate", help="contact sheet folder")
    parser.add_argument("--cell", type=int, help="frame edge in pixels, 0 for a single image (default: sheet height / 8)")
    parser.add_argument("--allow-new", action="store_true", help="do not fail assets that have no shipped version")
    parser.add_argument("--soft-alpha", type=float, default=0.005, help="extra partial-alpha share allowed")
    parser.add_argument("--scale", type=float, default=0.08, help="allowed median height change")
    parser.add_argument("--baseline", type=int, default=2, help="allowed foot shift, px")
    parser.add_argument("--centre", type=float, default=3, help="allowed horizontal shift, px")
    parser.add_argument("--colour-distance", type=float, default=28, help="RGB distance that counts as a new colour")
    parser.add_argument("--off-palette", type=float, default=0.10, help="allowed share of new-colour pixels")
    args = parser.parse_args(argv)

    files = []
    for item in args.candidates:
        if item.is_dir():
            files += sorted(item.glob("*.png"))
        elif item.is_file():
            files.append(item)
        else:
            parser.error("not found: %s" % item)
    if not files:
        parser.error("no PNG renders to check")

    rejected = 0
    for path in files:
        candidate = Image.open(path).convert("RGBA")
        shipped = load_reference(path, args.against, args.ref)
        if shipped is None:
            print("%s %s: no shipped version to compare" % ("NEW " if args.allow_new else "FAIL", path))
            rejected += not args.allow_new
            continue
        failures, notes = compare(shipped, candidate, args, args.cell)
        sheet = args.out / ("%s_%s.png" % (path.resolve().parent.name, path.stem))
        contact_sheet(shipped, candidate, sheet)
        rejected += bool(failures)
        print("%s %s" % ("FAIL" if failures else "PASS", path))
        for line in failures:
            print("  - " + line)
        for line in notes:
            print("    " + line)
        print("    contact sheet: %s" % sheet)
    print("art_gate: %d checked, %d rejected" % (len(files), rejected))
    return 1 if rejected else 0


if __name__ == "__main__":
    sys.exit(main())
