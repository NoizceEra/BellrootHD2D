"""Split the exported Web PCK into a boot pack and a "far lands" pack.

index.pck keeps everything the title and Chimecross use. Assets that belong
only to later regions move to packs/later-<sha256>.pck, which the game fetches
in the background (scripts/later_pack.gd). Files are copied byte for byte.

  python tools/split_web_pack.py build/web [--keep-original]
"""
import hashlib
import json
import re
import struct
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
HEADER = 112          # magic, version, flags, file_base, dir_offset, reserved
REL_FILEBASE = 2
ALIGN = 32

# Source paths that may arrive after boot. Anything a script preload()s stays in
# the boot pack regardless. The build checks that the boot pack starts cleanly.
LATER = re.compile(r"^art/(?:"
    r"arrivals/(?!chimecross)|underroot/|capital_pixel/(?!roam_)|capital_environment/|cloudgrove_|royal_|"
    r"willowmere_(?:deep|dew|marsh|quay|row|sedge|swamp|props)/|outer_environment/|sky_isles/|"
    r"celestial_kingdom/|grandmaster/|heartroot_canopy/|eternal_scholars/|crownlands/|"
    r"layers/[^/]*(?:sky|order_)|"
    r"ambience/(?:cloudgrove|lebellia|underroot|willowmere|root_|plains|crownlands)|"
    r"models/(?:cloudgrove|lebellia|underroot|willowmere_interiors|great_plains|plains_|royal|capital|"
    r"eastern_|northwatch|lumenwater|open_sky|rootside|hollow_hand))")


# These seven requested aliases are exclusive to the Cloudgrove interior
# encounters: Forgotten Citadel, Grandmaster Sanctum and Eternal Scholars.
# The ordinary echoburl/cloudray/starspool sheets MUST stay in boot. Sky
# Ferry demands the far pack before departure; every late save is fenced.
# Do not broaden this to all enemy art: mainland encounters are open-world.
CLOUD_TRIAL_ATLASES = {
    "art/enemies/forgotten_guardian_survey.png",
    "art/enemies/forgotten_guardian_warden.png",
    "art/enemies/grand_guardian_wind.png",
    "art/enemies/grand_guardian_crown.png",
    "art/enemies/grand_guardian_star.png",
    "art/enemies/eternal_guardian_echo.png",
    "art/enemies/eternal_guardian_root.png",
}

def read_pack(data):
    if data[:4] != b"GDPC":
        raise ValueError("Not a Godot pack")
    version, _, _, _, flags = struct.unpack_from("<5I", data, 4)
    base, directory = struct.unpack_from("<QQ", data, 24)
    if version < 3 or flags != REL_FILEBASE:
        raise ValueError(f"Unsupported pack (version {version}, flags {flags})")
    count = struct.unpack_from("<I", data, directory)[0]
    at = directory + 4
    entries = []
    for _ in range(count):
        length = struct.unpack_from("<I", data, at)[0]
        name = data[at + 4:at + 4 + length]
        at += 4 + length
        offset, size = struct.unpack_from("<QQ", data, at)
        tail = data[at + 16:at + 36]          # md5 + file flags
        at += 36
        entries.append((name, base + offset, size, tail))
    return entries


def write_pack(path, header, data, entries):
    out = bytearray(header[:HEADER])
    index = bytearray(struct.pack("<I", len(entries)))
    for name, offset, size, tail in entries:
        out += bytes(-len(out) % ALIGN)
        index += struct.pack("<I", len(name)) + name
        index += struct.pack("<QQ", len(out) - HEADER, size) + tail
        out += data[offset:offset + size]
    out += bytes(-len(out) % ALIGN)
    struct.pack_into("<QQ", out, 24, HEADER, len(out))
    out += index
    path.write_bytes(out)


def sources(data, entries):
    """Map each packed path to the project file it came from."""
    plain = lambda n: n.rstrip(b"\0").decode().removeprefix("res://")
    owner = {}
    for name, offset, size, _ in entries:
        path = plain(name)
        if path.endswith((".import", ".remap")):
            text = data[offset:offset + size].decode("utf-8", "ignore")
            for target in re.findall(r'res://(\.godot/(?:imported|exported)/[^"\]\s]+)', text):
                owner[target] = path.rsplit(".", 1)[0]
    result = []
    for entry in entries:
        path = plain(entry[0])
        source = owner.get(path) or re.sub(r"\.(import|remap)$", "", path)
        result.append(source)
    return result


def preloaded():
    found = set()
    for script in (PROJECT / "scripts").rglob("*.gd"):
        found.update(re.findall(r'preload\(\s*"res://([^"]+)"', script.read_text(encoding="utf-8")))
    return found


def split(output, keep_original=False):
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    keep = preloaded()
    owners = sources(data, entries)
    # Explicit membership and preload fences: fail rather than silently
    # shipping a missing trial atlas or narrowing a known split.
    if CLOUD_TRIAL_ATLASES & keep:
        raise RuntimeError("Cloud trial atlas has a hard preload")
    if not CLOUD_TRIAL_ATLASES <= set(owners):
        raise RuntimeError(f"Missing Cloud trial atlases: {sorted(CLOUD_TRIAL_ATLASES - set(owners))}")
    core, later = [], []
    for entry, source in zip(entries, owners):
        (later if (LATER.search(source) or source in CLOUD_TRIAL_ATLASES) and source not in keep else core).append(entry)
    if not later:
        raise RuntimeError("Nothing matched the later-pack rules")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    for old in packs.glob("later-*.pck"):
        old.unlink()
    temp = packs / "later.tmp"
    write_pack(temp, data, data, later)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"later-{digest}.pck"
    temp.replace(target)
    if keep_original:
        (output / "index.full.pck").write_bytes(data)
    write_pack(pack, data, data, core)
    record = {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}
    print(f"Split pack: boot {pack.stat().st_size} bytes, later {record['bytes']} bytes "
          f"({len(later)} of {len(entries)} files)")
    return record


# Only resources exclusive to the optional six-page Chapter 0 storybook.
# Shared beds, chapter 1 interludes, UI, geometry and all scripts stay put.
PROLOGUE = re.compile(r"^art/(?:prologue/(?:page|sheet)_[1-6]\.jpg|narration/p[1-6]\.ogg)$")


def split_prologue(output):
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    keep = preloaded()
    core, optional = [], []
    for entry, source in zip(entries, sources(data, entries)):
        (optional if PROLOGUE.fullmatch(source) and source not in keep else core).append(entry)
    # Files may have both a remap and imported payload, so derive membership
    # from the full path map rather than a raw count of packed entries.
    optional_entries = set(optional)
    owners = {source for entry, source in zip(entries, sources(data, entries)) if entry in optional_entries}
    required = {f"art/prologue/{kind}_{n}.jpg" for kind in ("page", "sheet") for n in range(1, 7)} | {f"art/narration/p{n}.ogg" for n in range(1, 7)}
    if not required <= owners:
        raise RuntimeError(f"Missing prologue media: {sorted(required - owners)}")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    for old in packs.glob("prologue-*.pck"):
        old.unlink()
    temp = packs / "prologue.tmp"
    write_pack(temp, data, data, optional)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"prologue-{digest}.pck"
    temp.replace(target)
    write_pack(pack, data, data, core)
    print(f"Prologue pack: {target.stat().st_size} bytes, {len(optional)} entries")
    return {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}


# Chapter I page text and all decisions stay in scripts/story_pages.gd.
# The optional rendered media are exclusively referenced by the story pages,
# and share no resource paths with traversal, actor atlases or UI geometry.
CHAPTER1_MEDIA = re.compile(
    r"^art/(?:chapter1/(?:bell|drawer|gap|light|rain|wheel)(?:_sheet)?\.jpg|"
    r"narration/(?:bell|drawer1|drawer2|gap|light|rain|wheel)\.ogg)$"
)
CHAPTER1_SOURCES = {
    f"art/chapter1/{name}{suffix}.jpg"
    for name in ("bell", "drawer", "gap", "light", "rain", "wheel")
    for suffix in ("", "_sheet")
} | {
    f"art/narration/{name}.ogg"
    for name in ("bell", "drawer1", "drawer2", "gap", "light", "rain", "wheel")
}


def split_chapter1(output):
    """Move only exact, optional story media into a content-addressed pack."""
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    owners = sources(data, entries)
    if CHAPTER1_SOURCES & preloaded():
        raise RuntimeError("Chapter I optional media has a hard script preload")
    core, media = [], []
    for entry, owner in zip(entries, owners):
        (media if CHAPTER1_MEDIA.fullmatch(owner) else core).append(entry)
    found = {owner for owner in owners if CHAPTER1_MEDIA.fullmatch(owner)}
    if found != CHAPTER1_SOURCES:
        raise RuntimeError(f"Chapter I media set changed: {sorted(CHAPTER1_SOURCES ^ found)}")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    temp = packs / "chapter1.tmp"
    write_pack(temp, data, data, media)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"chapter1-{digest}.pck"
    temp.replace(target)
    write_pack(pack, data, data, core)
    for old in packs.glob("chapter1-*.pck"):
        if old != target:
            old.unlink()
    print(f"Chapter I media pack: {target.stat().st_size} bytes, {len(media)} entries")
    return {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}


if __name__ == "__main__":
    split(Path(sys.argv[1]), "--keep-original" in sys.argv[2:])
