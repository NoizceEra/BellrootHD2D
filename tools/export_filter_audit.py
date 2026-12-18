#!/usr/bin/env python3
"""Source-side audit of the Web export preset's include/exclude filters.

The Web preset uses export_filter="all_resources": anything not matched by
exclude_filter silently ships in the essential bundle. That default-in
behaviour hid two things (measured 2026-12-18):

  * 25 combat PixelFX sheets (13.60 MiB of source PNG/JSON) that are NOT on
    the enumerated art/vfx exclude list. They are not accidental: every one
    is referenced by scripts/combat.gd SKILL_FX or scripts/calling_vfx.gd
    candidate pairs, and PixelFX.pick() falls through to them on web when
    the first candidate is excluded. Excluding them would remove all
    desktop-web combat PixelFX, so they are the explicit essential set
    below -- and any *new* effect must be classified here or excluded in
    the preset, never defaulted in.
  * 11 ambience OGGs (2.36 MiB) no script references (superseded base
    tracks and *_settlement beds), now excluded in export_presets.cfg.
    Any ambience OGG that is neither referenced from scripts/ nor excluded
    fails this audit.

This is a source-side estimate only (pre-import-conversion bytes); the
shipped payload gate remains tools/m25_package_audit.py.

Usage: python3 tools/export_filter_audit.py [--json PATH]
Exit code: 0 when every effect/track is classified, 1 otherwise.
"""
import argparse
import fnmatch
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Combat PixelFX sheets that intentionally ship in the essential web
# bundle (desktop web; Lite spawns none). Keep in sync with
# scripts/combat.gd SKILL_FX and scripts/calling_vfx.gd candidates: the
# audit fails if an entry here stops being referenced from scripts/.
ESSENTIAL_VFX = (
    "arcane/arcane-orb", "arcane/mana-burst",
    "fire/fire-ring", "fire/fireball", "fire/flame-pillar",
    "holy/blessing", "holy/divine-shield", "holy/feather-burst",
    "holy/halo", "holy/heal/heal", "holy/heal-aoe", "holy/smite",
    "holy/sunburst",
    "ice/frost-nova", "ice/ice-spikes", "ice/snowflake-burst",
    "impacts/hit-spark",
    "lightning/chain-lightning", "lightning/thunderclap",
    "lightning/zap-hit",
    "melee/sword-slash",
    "nature/earth-spike", "nature/leaf-storm", "nature/quake",
    "nature/tornado",
)


def _filters(root: Path) -> tuple[list, list]:
    cfg = (root / "export_presets.cfg").read_text(encoding="utf-8")
    def grab(key):
        match = re.search(rf'^{key}="([^"]*)"', cfg, re.M)
        if not match:
            raise ValueError(f"export_presets.cfg has no {key}")
        return [p.strip() for p in match.group(1).split(",") if p.strip()]
    return grab("include_filter"), grab("exclude_filter")


def _excluded(relative: str, patterns: list) -> bool:
    return any(fnmatch.fnmatch(relative, pat) for pat in patterns)


def _scripts_text(root: Path) -> str:
    parts = []
    for path in sorted((root / "scripts").rglob("*.gd")):
        parts.append(path.read_text(encoding="utf-8", errors="ignore"))
    return "\n".join(parts)


def audit(root: Path = ROOT) -> dict:
    _, exclude = _filters(root)
    scripts = _scripts_text(root)
    problems = []

    # --- art/vfx: every sheet is excluded or explicitly essential ---
    vfx_files = sorted(p for p in (root / "art" / "vfx").rglob("*")
                       if p.is_file())
    essential_bytes = excluded_bytes = 0
    unclassified = []
    for path in vfx_files:
        relative = path.relative_to(root).as_posix()
        if _excluded(relative, exclude):
            excluded_bytes += path.stat().st_size
            continue
        # art/vfx/<category>/<name>/<name>.png -> <category>/<name>
        effect = "/".join(relative.split("/")[2:4])
        if effect in ESSENTIAL_VFX or relative.startswith(
                "art/vfx/holy/heal/heal."):
            essential_bytes += path.stat().st_size
        else:
            unclassified.append(relative)
    if unclassified:
        problems.append(
            "vfx files neither excluded nor in ESSENTIAL_VFX "
            "(would silently ship): " + ", ".join(unclassified))
    for effect in ESSENTIAL_VFX:
        if f'"{effect}"' not in scripts:
            problems.append(
                f"ESSENTIAL_VFX entry {effect} is no longer referenced "
                "from scripts/; exclude it or drop it from the allowlist")

    # --- art/ambience: shipped tracks must be reachable from scripts ---
    dead_shipped = []
    ambience_bytes = ambience_excluded_bytes = 0
    for path in sorted((root / "art" / "ambience").glob("*.ogg")):
        relative = path.relative_to(root).as_posix()
        if _excluded(relative, exclude):
            ambience_excluded_bytes += path.stat().st_size
            continue
        ambience_bytes += path.stat().st_size
        if path.name not in scripts:
            dead_shipped.append(relative)
    if dead_shipped:
        problems.append(
            "ambience OGGs shipped but unreferenced from scripts/: "
            + ", ".join(dead_shipped))

    return {
        "problems": problems,
        "vfx": {
            "files": len(vfx_files),
            "essential_effects": len(ESSENTIAL_VFX),
            "essential_mib": round(essential_bytes / 1048576, 2),
            "excluded_mib": round(excluded_bytes / 1048576, 2),
            "unclassified": unclassified,
        },
        "ambience": {
            "shipped_mib": round(ambience_bytes / 1048576, 2),
            "excluded_mib": round(ambience_excluded_bytes / 1048576, 2),
            "dead_shipped": dead_shipped,
        },
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", metavar="PATH",
                        help="also write the audit result as JSON")
    args = parser.parse_args()
    result = audit()
    vfx, amb = result["vfx"], result["ambience"]
    print(f"vfx: {vfx['files']} files, {vfx['essential_effects']} essential "
          f"effects {vfx['essential_mib']} MiB shipped, "
          f"{vfx['excluded_mib']} MiB excluded, "
          f"{len(vfx['unclassified'])} unclassified")
    print(f"ambience: {amb['shipped_mib']} MiB shipped, "
          f"{amb['excluded_mib']} MiB excluded, "
          f"{len(amb['dead_shipped'])} dead-but-shipped")
    for problem in result["problems"]:
        print(f"FAIL: {problem}")
    if args.json:
        out = Path(args.json)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(result, indent=1), encoding="utf-8")
    print("export_filter_audit: " +
          ("FAIL" if result["problems"] else "PASS"))
    return 1 if result["problems"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
