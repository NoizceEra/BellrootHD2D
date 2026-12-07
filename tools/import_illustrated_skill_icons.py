"""Install/verify 50 *illustrated* Bellroot skill icons without changing gameplay IDs.

Import requires the 50 PNG source files delivered separately from the artwork sheet.
All PNGs are copied byte-for-byte and verified against their original pixel digests.
The checked-in manifest preserves the illustrated-to-skill curation and guards
against running the procedural generator over finished artwork.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "tools/illustrated_skill_icon_manifest.json"
CATALOG = ROOT / "tools/skill_icon_catalog.json"
OUT = ROOT / "art/storybook"
PREVIEW = ROOT / "docs/images/illustrated_skill_icons_50_preview.png"
CLASSES = ["bellstaff", "bow", "blades", "hammer", "windhook"]


def pixel_sha(path: Path) -> str:
    with Image.open(path) as picture:
        if picture.format != "PNG" or picture.size != (64, 64):
            raise ValueError(f"not original 64x64 PNG: {path}")
        return hashlib.sha256(picture.convert("RGB").tobytes()).hexdigest()


def preview(entries: list[dict]) -> None:
    fontfile = ROOT / "art/fonts/Briarhand-Regular.ttf"
    font = ImageFont.truetype(str(fontfile), 12)
    small = ImageFont.truetype(str(fontfile), 10)
    heading = ImageFont.truetype(str(ROOT / "art/fonts/Briarhand-Bold.ttf"), 18)
    w, h = 10 * 126 + 45, 5 * 120 + 72
    image = Image.new("RGB", (w, h), (225, 210, 178))
    draw = ImageDraw.Draw(image)
    draw.text((17, 9), "BELLROOT  |  50 Base Skill Icons — Style V2", font=heading, fill=(62, 44, 31))
    draw.text((17, 36), "5 callings  -  10 base skills each  -  170 additional skill icons remain procedural", font=font, fill=(86, 66, 47))
    for row, cls in enumerate(CLASSES):
        group = sorted((e for e in entries if e["calling"] == cls), key=lambda e: e["source"])
        assert len(group) == 10
        y = row * 120 + 59
        for col, e in enumerate(group):
            x = col * 126 + 10
            draw.rounded_rectangle((x, y, x + 117, y + 111), 5, fill=(64, 57, 46), outline=(171, 126, 64), width=2)
            ico = Image.open(OUT / f"icon_skill_{cls}_{e['skill_id']}.png").convert("RGB")
            image.paste(ico.resize((76, 76), Image.Resampling.NEAREST), (x + 20, y + 4))
            name = str(e["ability"])
            if len(name) > 18:
                a = name.rfind(" ", 0, 16)
                line1, line2 = (name[:a], name[a + 1:]) if a > 0 else (name[:16], name[16:])
                draw.text((x + 5, y + 80), line1, fill=(255, 240, 207), font=small)
                draw.text((x + 5, y + 93), line2[:18], fill=(246, 222, 175), font=small)
            else:
                draw.text((x + 5, y + 83), name, fill=(255, 240, 207), font=font)
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    image.save(PREVIEW, optimize=True)
    print(f"PREVIEW: {PREVIEW}")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--import-from", type=Path, help="directory containing original 50 generated PNGs")
    ap.add_argument("--preview", action="store_true", help="update the illustrated art contact sheet")
    args = ap.parse_args()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    entries = manifest["icons"]
    active = json.loads((ROOT / "tools/icon_v2_active_manifest.json").read_text(encoding="utf-8"))
    v2_ids = {(e["calling"], int(e["skill_id"])) for e in active["icons"]}
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    expected = {(r["cls"], int(r["id"])): str(r["name"]) for r in catalog}
    seen: set[tuple[str, int]] = set()
    for entry in entries:
        cls, sid = entry["calling"], int(entry["skill_id"])
        key = cls, sid
        if cls not in CLASSES or key in seen or expected.get(key) != entry["ability"]:
            raise ValueError(f"incorrect or duplicate skill-to-illustration mapping: {entry}")
        seen.add(key)
        if key in v2_ids:
            # Original Batch 01 PNG intentionally superseded by owner-approved V2.
            continue
        target = OUT / f"icon_skill_{cls}_{sid}.png"
        desired = entry["pixel_sha256"]
        if args.import_from:
            source = args.import_from / entry["source"]
            if pixel_sha(source) != desired:
                raise ValueError(f"source art mismatch for {key}: {source}")
            shutil.copyfile(source, target)
        if pixel_sha(target) != desired:
            raise ValueError(f"game artwork mismatch for {key}: {target}")
    if len(entries) != 50 or len(seen) != 50 or len(catalog) != 220:
        raise ValueError("unexpected illustrated/total skill counts")
    if args.preview:
        preview(entries)
    remaining = sum(1 for e in entries if (e["calling"], int(e["skill_id"])) not in v2_ids)
    print(f"ILLUSTRATED_ICON_IMPORT_PASS: {remaining} historical originals preserved, {len(v2_ids)} source-backed V2 replacements protected; IDs unchanged")


if __name__ == "__main__":
    main()
