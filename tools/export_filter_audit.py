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
  * 85 byte-identical art/layers sheets (5.56 MiB source, ~3.4 MiB of
    lossless .ctex; placeholder order_* depth maps, regalia shared across
    poses) shipped twice. They now ship once: alias PNGs are excluded in
    the preset and scripts/look.gd LAYER_ALIASES resolves them to their
    canonical sheet. Lossy import was measured and rejected for these
    classes: lossless .ctex already beats WebP q85 for capital_pixel /
    enemies / heroes, and layers would trade pixel-art fidelity for a
    similar saving. This audit fails if an alias diverges from its
    canonical, loses its exclusion, or a new duplicate ships unaliased.
  * 512 shipped PNGs (of 1,417) had no tracked .import sidecar, so
    fresh clones/web exports re-imported them on exporter-machine
    defaults (storybook 220, icons 74, layers 71, rest scattered).
    All 512 are now pinned lossless/no-mip; this audit fails if any
    shipped PNG lacks a sidecar or gains mipmaps. (28 painted
    arrivals sheets intentionally import lossy compress/mode=1, so
    mode is only pinned in PINNED_IMPORT_DIRS, not bundle-wide.)
  * 89 shipped audio files (of 98: 45 WAV + 44 OGG) likewise had no
    tracked .import sidecar. All 89 are now pinned at the uniform
    generated defaults (WAV compress/mode=2, edit/loop_mode=0; OGG
    loop=false -- ambience looping is set at runtime in sfx.gd);
    this audit fails if any shipped WAV/OGG lacks a sidecar or
    drifts from those params. Excluded audio (11 dead ambience
    OGGs, art/living_world/audio) needs no sidecar.
  * 389 shipped GLBs (of 928; every one outside art/models/) had
    no tracked .import sidecar either. All 389 are now pinned at
    the uniform Godot-generated scene-import defaults (params
    byte-identical to the 511 tracked art/models sidecars; the
    other 28 tracked carry one extra legacy mesh_library key);
    this audit fails if any shipped GLB lacks a sidecar or drifts
    from meshes/generate_lods=true, meshes/create_shadow_meshes=
    true, animation/import=true. Excluded GLBs (123:
    art/capital_species_3d, art/living_world/models) need none.
  * 3 shipped fonts (of 5; Briarhand-Bold/Regular + _base_regular,
    the display/body/readable faces) had no tracked .import sidecar
    either -- only the two subset Bellroot faces were pinned, so
    hinting/subpixel/MSDF re-imported on exporter-machine defaults.
    All 5 shipped TTFs are now pinned at the uniform generated
    params; this audit fails if any shipped TTF lacks a sidecar or
    drifts from antialiasing=1, hinting=3, subpixel_positioning=4,
    compress=true, multichannel_signed_distance_field=false.
    art/fonts/_base_bold.ttf is build_briarhand.py source only (no
    script references it), now excluded from the preset instead of
    shipping 113,916 dead bytes, and art/fonts/OFL.txt is
    include-filtered so the licence ships with the derived fonts.
    That closes the last importable shipped asset class (PNG,
    audio, GLB, TTF all pinned); OGV/JSON have no importer and
    need classification allowlists, not pinning.
  * 8 raw load_from_file(globalize_path("res://art/underroot/..."))
    sites in scripts/ (C02 web-gate analysis 2026-12-18): raw
    filesystem loads work in the editor/native dev tree but break
    in any export, where res:// assets exist only as imported
    resources. Hushbell's 2 plus enemy (deep + regional sheets),
    arsenal icons and deep_regions art now load via ResourceLoader
    (standard detail shares the imported texture, no duplicate copy;
    Lite resizes a get_image() copy); the last 2 (online_visual
    pre-import dev fallback removed -- pinned imports make a null
    load a genuinely missing sheet; journey ogg stream duplicated
    before looping so the shared cached resource is not mutated)
    took the census to 0. RAW_LOAD_ALLOWLIST below stays as a
    shrink-only census guard: any new raw load anywhere in
    scripts/ fails, so the count cannot climb back above the
    C02 gate.
  * 3.12 MiB of dead payload with no loader at all (audit
    2026-12-18): art/cloudgrove_scholars GLBs (folder literal in
    no script/content), scorpion/treant/yeti enemy sheets (no
    kind ids), turtle festival/rain hero sheets (missed twins of
    the excluded owl ones). Now excluded; DEAD_EXCLUDED below
    fails if an exclusion drops or a token reappears in scripts/
    (art live again). Not excluded: art/underroot (4.07 MiB,
    Ch IV-V campaign, live on web since the C02 owner flip 2026-12-18) and
    5 unplaced model kits (3.42 MiB, placement queue).

This is a source-side estimate only (pre-import-conversion bytes); the
shipped payload gate remains tools/m25_package_audit.py.

Usage: python3 tools/export_filter_audit.py [--json PATH]
Exit code: 0 when every effect/track is classified, 1 otherwise.
"""
import argparse
import fnmatch
import hashlib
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


# Shrink-only census of raw load_from_file( calls in scripts/ (see
# module docstring): repo-relative path -> exact count still allowed.
# Fixing a site must lower/remove its entry in the same change; adding
# a raw load anywhere fails. tools/ smokes are dev-only, not censused.
RAW_LOAD_ALLOWLIST = {}


# Dead payload excluded from the Web preset (audit 2026-12-18): each
# entry is (exclude pattern, token that must stay absent from scripts/).
# cloudgrove_scholars GLBs have no loader anywhere (folder literal
# exists in no script/content); scorpion/treant/yeti enemy sheets have
# no enemy kind ids; the turtle festival/rain sheets are the missed
# twins of the already-excluded owl festival/rain sheets. Together
# 3.12 MiB of source that shipped under all_resources. If a token
# appears in scripts/, the art is live again: remove the exclusion and
# this entry together, or web loads nothing. Deliberately NOT here:
# art/underroot (Ch IV-V campaign, live on web since C02 flip 2026-12-18)
# and the 5 unplaced model kits (placement lane; excluding risks
# props silently vanishing when placed).
DEAD_EXCLUDED = (
    ("art/cloudgrove_scholars/*", "cloudgrove_scholars"),
    ("art/enemies/scorpion.png", "scorpion"),
    ("art/enemies/treant.png", "treant"),
    ("art/enemies/yeti.png", "yeti"),
    ("art/heroes/turtle_orra_festival.png", "turtle_orra_festival"),
    ("art/heroes/turtle_hesh_rain.png", "turtle_hesh_rain"),
    ("art/heroes/turtle_hesh_festival.png", "turtle_hesh_festival"),
)


# Dirs whose .import sidecars are pinned in git (see module docstring).
PINNED_IMPORT_DIRS = ("art/capital_pixel", "art/underroot")
PINNED_IMPORT_EXTS = (".png", ".ogg")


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


    # --- art/layers: byte-identical sheets ship once via LAYER_ALIASES ---
    look_path = root / "scripts" / "look.gd"
    aliases = {}
    if look_path.exists():
        block = re.search(r"LAYER_ALIASES\s*:=\s*\{(.*?)\n\}",
                          look_path.read_text(encoding="utf-8",
                                              errors="ignore"), re.S)
        if block:
            aliases = dict(re.findall(r'"([^"]+)":\s*"([^"]+)"',
                                      block.group(1)))
    layer_files = {p.stem: p for p in
                   sorted((root / "art" / "layers").glob("*.png"))}
    digests = {stem: hashlib.md5(p.read_bytes()).hexdigest()
               for stem, p in layer_files.items()}
    alias_saved = 0
    for alias, canonical in sorted(aliases.items()):
        if alias not in layer_files or canonical not in layer_files:
            problems.append(
                f"LAYER_ALIASES {alias} -> {canonical}: file missing")
            continue
        if canonical in aliases:
            problems.append(
                f"LAYER_ALIASES {alias} -> {canonical}: canonical is "
                "itself an alias (chains are not resolved)")
        if digests[alias] != digests[canonical]:
            problems.append(
                f"LAYER_ALIASES {alias} -> {canonical}: sheets diverged; "
                "remove the alias + exclusion so both ship")
        if not _excluded(f"art/layers/{alias}.png", exclude):
            problems.append(
                f"LAYER_ALIASES {alias}: not excluded in export preset, "
                "so it still ships twice")
        if _excluded(f"art/layers/{canonical}.png", exclude):
            problems.append(
                f"LAYER_ALIASES {alias} -> {canonical}: canonical sheet "
                "is excluded, so the alias resolves to nothing on web")
        alias_saved += layer_files[alias].stat().st_size
    for stem in sorted(layer_files):
        if (_excluded(f"art/layers/{stem}.png", exclude)
                and stem not in aliases):
            problems.append(
                f"art/layers/{stem}.png excluded but not in "
                "LAYER_ALIASES; look.gd would load nothing for it on web")
    shipped_digests = {}
    for stem in sorted(layer_files):
        if _excluded(f"art/layers/{stem}.png", exclude):
            continue
        twin = shipped_digests.setdefault(digests[stem], stem)
        if twin != stem:
            problems.append(
                f"art/layers/{stem}.png is byte-identical to shipped "
                f"{twin}.png; alias + exclude it or differentiate the art")

    # --- pinned .import dirs: sidecar present + lossless/no-mip params ---
    pinned_files = pinned_missing = 0
    for pinned_dir in PINNED_IMPORT_DIRS:
        base = root / pinned_dir
        if not base.exists():
            continue
        for path in sorted(base.rglob("*")):
            if not path.is_file() or path.suffix not in PINNED_IMPORT_EXTS:
                continue
            pinned_files += 1
            relative = path.relative_to(root).as_posix()
            sidecar = path.with_name(path.name + ".import")
            if not sidecar.exists():
                pinned_missing += 1
                problems.append(
                    f"{relative} has no tracked .import sidecar; import "
                    "it in Godot and commit the .import so fresh clones "
                    "and web exports use the pinned settings")
                continue
            if path.suffix == ".png":
                params = sidecar.read_text(encoding="utf-8",
                                            errors="ignore")
                if ("compress/mode=0" not in params
                        or "mipmaps/generate=false" not in params):
                    problems.append(
                        f"{relative}.import drifted from pinned lossless "
                        "compress/mode=0 + mipmaps/generate=false")

    # --- every shipped PNG: .import sidecar present, no mipmaps ---
    shipped_pngs = shipped_png_missing = 0
    art_root = root / "art"
    if art_root.exists():
        for path in sorted(art_root.rglob("*.png")):
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            shipped_pngs += 1
            sidecar = path.with_name(path.name + ".import")
            if not sidecar.exists():
                shipped_png_missing += 1
                problems.append(
                    f"{relative} ships but has no tracked .import "
                    "sidecar; import it in Godot and commit the "
                    ".import so fresh clones and web exports use the "
                    "pinned settings")
                continue
            params = sidecar.read_text(encoding="utf-8", errors="ignore")
            if "mipmaps/generate=false" not in params:
                problems.append(
                    f"{relative}.import drifted from shipped-PNG "
                    "mipmaps/generate=false")

    # --- every shipped audio file: .import sidecar + pinned params ---
    shipped_audio = shipped_audio_missing = 0
    if art_root.exists():
        audio_paths = sorted(
            list(art_root.rglob("*.wav")) + list(art_root.rglob("*.ogg")))
        for path in audio_paths:
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            shipped_audio += 1
            sidecar = path.with_name(path.name + ".import")
            if not sidecar.exists():
                shipped_audio_missing += 1
                problems.append(
                    f"{relative} ships but has no tracked .import "
                    "sidecar; import it in Godot and commit the "
                    ".import so fresh clones and web exports use the "
                    "pinned settings")
                continue
            params = sidecar.read_text(encoding="utf-8", errors="ignore")
            if path.suffix == ".ogg":
                if not re.search(r"^loop=false$", params, re.M):
                    problems.append(
                        f"{relative}.import drifted from shipped-OGG "
                        "loop=false (looping is set at runtime)")
            elif ("compress/mode=2" not in params
                    or "edit/loop_mode=0" not in params):
                problems.append(
                    f"{relative}.import drifted from shipped-WAV "
                    "compress/mode=2 + edit/loop_mode=0")

    # --- every shipped GLB: .import sidecar + pinned scene params ---
    shipped_glbs = shipped_glb_missing = 0
    if art_root.exists():
        for path in sorted(art_root.rglob("*.glb")):
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            shipped_glbs += 1
            sidecar = path.with_name(path.name + ".import")
            if not sidecar.exists():
                shipped_glb_missing += 1
                problems.append(
                    f"{relative} ships but has no tracked .import "
                    "sidecar; import it in Godot and commit the "
                    ".import so fresh clones and web exports use the "
                    "pinned settings")
                continue
            params = sidecar.read_text(encoding="utf-8",
                                       errors="ignore")
            if ("meshes/generate_lods=true" not in params
                    or "meshes/create_shadow_meshes=true" not in params
                    or "animation/import=true" not in params):
                problems.append(
                    f"{relative}.import drifted from shipped-GLB "
                    "meshes/generate_lods=true + "
                    "meshes/create_shadow_meshes=true + "
                    "animation/import=true")

    # --- every shipped font: .import sidecar + pinned params ---
    shipped_fonts = shipped_font_missing = 0
    if art_root.exists():
        for path in sorted(art_root.rglob("*.ttf")):
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            shipped_fonts += 1
            sidecar = path.with_name(path.name + ".import")
            if not sidecar.exists():
                shipped_font_missing += 1
                problems.append(
                    f"{relative} ships but has no tracked .import "
                    "sidecar; import it in Godot and commit the "
                    ".import so fresh clones and web exports use the "
                    "pinned settings")
                continue
            params = sidecar.read_text(encoding="utf-8",
                                       errors="ignore")
            if ("antialiasing=1" not in params
                    or "hinting=3" not in params
                    or "subpixel_positioning=4" not in params
                    or "compress=true" not in params
                    or "multichannel_signed_distance_field=false"
                    not in params):
                problems.append(
                    f"{relative}.import drifted from shipped-font "
                    "antialiasing=1 + hinting=3 + "
                    "subpixel_positioning=4 + compress=true + "
                    "multichannel_signed_distance_field=false")

    # --- raw-load census: load_from_file( in scripts/ only shrinks ---
    # Word boundary so reload_from_file( does not count; comments or
    # strings containing the token count too (conservative on purpose).
    raw_loads = {}
    scripts_root = root / "scripts"
    if scripts_root.exists():
        for path in sorted(scripts_root.rglob("*.gd")):
            count = len(re.findall(
                r"\bload_from_file\s*\(",
                path.read_text(encoding="utf-8", errors="ignore")))
            if count:
                raw_loads[path.relative_to(root).as_posix()] = count
    for relative in sorted(set(raw_loads) | set(RAW_LOAD_ALLOWLIST)):
        found = raw_loads.get(relative, 0)
        allowed = RAW_LOAD_ALLOWLIST.get(relative, 0)
        if found > allowed:
            problems.append(
                f"{relative} has {found} raw load_from_file( call(s), "
                f"allowance {allowed}; raw filesystem loads break in "
                "exported builds -- load the imported resource via "
                "ResourceLoader instead (C02 web gate)")
        elif found < allowed:
            problems.append(
                f"RAW_LOAD_ALLOWLIST {relative} allowance {allowed} "
                f"but only {found} raw load(s) remain; lower/remove "
                "the entry so the census ratchets down")

    # --- dead payload: exclusions present, art still unreferenced ---
    dead_bytes = 0
    for pattern, token in DEAD_EXCLUDED:
        if pattern not in exclude:
            problems.append(
                f"DEAD_EXCLUDED {pattern} is not in the preset "
                "exclude_filter; dead payload ships again")
        if token in scripts:
            problems.append(
                f"DEAD_EXCLUDED {pattern}: token {token!r} now appears "
                "in scripts/; the art is live -- remove the exclusion "
                "and this entry together")
        for path in sorted(root.glob(pattern)):
            if path.is_file() and not path.name.endswith(".import"):
                dead_bytes += path.stat().st_size

    return {
        "problems": problems,
        "dead_excluded": {
            "entries": len(DEAD_EXCLUDED),
            "mib": round(dead_bytes / 1048576, 2),
        },
        "raw_loads": {
            "files": len(raw_loads),
            "calls": sum(raw_loads.values()),
            "allowance": sum(RAW_LOAD_ALLOWLIST.values()),
            "by_file": raw_loads,
        },
        "pinned_imports": {
            "dirs": list(PINNED_IMPORT_DIRS),
            "files": pinned_files,
            "missing": pinned_missing,
        },
        "shipped_png_imports": {
            "files": shipped_pngs,
            "missing": shipped_png_missing,
        },
        "shipped_audio_imports": {
            "files": shipped_audio,
            "missing": shipped_audio_missing,
        },
        "shipped_glb_imports": {
            "files": shipped_glbs,
            "missing": shipped_glb_missing,
        },
        "shipped_font_imports": {
            "files": shipped_fonts,
            "missing": shipped_font_missing,
        },
        "vfx": {
            "files": len(vfx_files),
            "essential_effects": len(ESSENTIAL_VFX),
            "essential_mib": round(essential_bytes / 1048576, 2),
            "excluded_mib": round(excluded_bytes / 1048576, 2),
            "unclassified": unclassified,
        },
        "layers": {
            "files": len(layer_files),
            "aliases": len(aliases),
            "alias_saved_mib": round(alias_saved / 1048576, 2),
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
    layers = result["layers"]
    print(f"vfx: {vfx['files']} files, {vfx['essential_effects']} essential "
          f"effects {vfx['essential_mib']} MiB shipped, "
          f"{vfx['excluded_mib']} MiB excluded, "
          f"{len(vfx['unclassified'])} unclassified")
    print(f"layers: {layers['files']} sheets, {layers['aliases']} "
          f"byte-identical aliases excluded "
          f"({layers['alias_saved_mib']} MiB source saved)")
    pinned = result["pinned_imports"]
    print(f"pinned imports: {pinned['files']} files in "
          f"{', '.join(pinned['dirs'])}, {pinned['missing']} missing "
          ".import")
    shipped_png = result["shipped_png_imports"]
    print(f"shipped PNG imports: {shipped_png['files']} shipped PNGs, "
          f"{shipped_png['missing']} missing .import")
    shipped_audio = result["shipped_audio_imports"]
    print(f"shipped audio imports: {shipped_audio['files']} shipped "
          f"WAV/OGG, {shipped_audio['missing']} missing .import")
    shipped_glb = result["shipped_glb_imports"]
    print(f"shipped GLB imports: {shipped_glb['files']} shipped "
          f"GLBs, {shipped_glb['missing']} missing .import")
    shipped_font = result["shipped_font_imports"]
    print(f"shipped font imports: {shipped_font['files']} shipped "
          f"TTFs, {shipped_font['missing']} missing .import")
    raw = result["raw_loads"]
    print(f"raw loads: {raw['calls']} load_from_file( call(s) in "
          f"{raw['files']} scripts/ files, allowance "
          f"{raw['allowance']} (shrink-only, C02)")
    dead = result["dead_excluded"]
    print(f"dead payload: {dead['entries']} exclusions, "
          f"{dead['mib']} MiB source kept out of the bundle")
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
