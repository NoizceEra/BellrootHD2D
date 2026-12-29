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
    desktop-web combat PixelFX, so they are the explicit exported set
    below. Wave 19 moves seven proven never-selected ordered fallbacks
    to the existing far pack after export, without changing these source
    filters or any original art. Any *new* effect must be classified here
    or excluded in the preset, never defaulted in.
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
    Regression 2026-12-21: 53 shipped GLBs added since (cloudgrove
    buildings/props/yards/canopy, willowmere props) again had no
    tracked sidecar -- the check tested filesystem existence, so
    untracked Godot-generated sidecars in dev trees passed it. All
    53 are now pinned and every sidecar check below verifies the
    .import is git-tracked (index), not merely present on disk.
    Same audit found this file itself stale-red on main: pinned-dir
    check still demanded lossless after the 2026-12-19 Basis waves
    (capital_pixel 128 + underroot colour 46 at compress/mode=4,
    depth/lossless 41) and 24 shipped storybook JPGs had no census.
    Pinned dirs now accept mode 0|4 + no-mip (budget smokes own the
    Basis-vs-lossless split) and JPG joins the shipped-image census.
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
    the excluded owl ones). Now excluded (except the live Hesh and
    rain-wayfinder SideTales variants restored 2026-12-28); DEAD_EXCLUDED below
    fails if an exclusion drops or a token reappears in scripts/
    (art live again). Not excluded: art/underroot (4.07 MiB,
    Ch IV-V campaign, live on web since the C02 owner flip 2026-12-18) and
    5 unplaced model kits (3.42 MiB, placement queue).
  * 10 unwired hero variant sheets (1.05 MiB: beetle_brindle /
    mouse_tuck / salamander_marl base+wearable variants, stems in
    no script/content, loaders take ids verbatim) shipped the same
    way; now DEAD_EXCLUDED, and a heroes census fails any shipped
    art/heroes sheet named in neither scripts/ nor content/ JSON.
    include_filter was likewise unguarded: REQUIRED_INCLUDES fails
    if a load-bearing pattern (content/vfx JSON, font licence)
    drops or matches nothing -- a web-only silent break.
  * 2 raw-buffer image loads remained outside that census
    (load_png_from_buffer(FileAccess.get_file_as_bytes(...)) in
    look.gd/pixelfx.gd, audit 2026-12-18). Both are correct and
    web-safe only because of where they read: optional cosmetic
    packs mounted at runtime under res://bellroot_optional/
    (raw PNGs in a downloaded .pck have no imported resource to
    ResourceLoader), plus look.gd's regional wardrobe sheets on
    native only (the branch is gated `not OS.has_feature("web")`;
    web takes ResourceLoader). RAW_BUFFER_ALLOWLIST censuses the
    pair shrink-only and the guard checks below fail if an
    optional prefix leaves bellroot_optional/ or the native-only
    gate drops -- either change silently breaks web wardrobe/VFX.
  * Non-importable classes had no guard at all (audit 2026-12-18):
    1 live OGV arrival film (2.76 MiB), 5 baked .res biome maps
    (0.32 MiB), and 138 JSONs -- of which only 35 are include-
    filtered live data (vfx/content); the other 103 (96 kit/art
    manifests + ambience/civic compose reports + hero manifests,
    0.48 MiB) are provenance written by tools/, read by no script,
    yet shipped anyway because .json is a Godot resource and
    all_resources defaults it in. Dead JSON is now excluded by
    pattern (art/*manifest.json, art/*MANIFEST.json,
    art/ambience/*.json, art/civic_audio/*.json -- new kits'
    manifests stay out automatically); NONIMPORTABLE_ALLOWLIST
    censuses the OGV/.res/source-only remainder exact-path, and
    any shipped JSON/TXT not matched by include_filter, or any
    other unclassified extension under art//content/, fails.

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
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Combat PixelFX sheets intentionally retained in the initial Godot export
# prior to pack splitting (desktop web; Lite spawns none). Keep in sync with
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


# Shrink-only census of raw-buffer asset loads in scripts/:
# load_*_from_buffer( + FileAccess.get_file_as_bytes( tokens per
# file (each live site is one of each, so allowance 2 = 1 site).
# The two allowed sites read runtime-mounted optional packs under
# res://bellroot_optional/ (look.gd wardrobe, pixelfx.gd ambient
# VFX) where no imported resource exists; look.gd also raw-reads
# regional wardrobe sheets native-only behind
# `not OS.has_feature("web")`. Any other raw-buffer load reads a
# path that does not exist as a raw file in an export -- use
# ResourceLoader. Fixing a site must lower its entry same-change.
RAW_BUFFER_ALLOWLIST = {
    "scripts/look.gd": 2,
    "scripts/pixelfx.gd": 2,
}

# Invariants that make the allowlisted sites web-safe: file ->
# substrings that must stay present while the file raw-buffer
# loads. Optional prefixes must stay under the runtime-mounted
# bellroot_optional/ root (pack_catalog.gd destinations), and
# look.gd's shipped-art raw branch must stay native-only.
RAW_BUFFER_GUARDS = {
    "scripts/look.gd": (
        'FIELD_OPTIONAL := "res://bellroot_optional/field/"',
        'REN_OPTIONAL := "res://bellroot_optional/wardrobe/"',
        'HER_OPTIONAL := "res://bellroot_optional/heritage/"',
        'not OS.has_feature("web")',
    ),
    "scripts/pixelfx.gd": (
        '"res://bellroot_optional/ambient/"',
    ),
}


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
    # Unwired wearable/base variants (audit 2026-12-18): the plain
    # beetle_brindle / mouse_tuck / salamander_marl sheets are live,
    # these 10 variant stems appear in no script or content file and
    # no loader constructs them (hero.gd loads the id verbatim).
    # 1.05 MiB. Wiring a variant means removing its entry here and
    # its preset exclusion in the same change.
    ("art/heroes/beetle_brindle_base.png", "beetle_brindle_base"),
    ("art/heroes/beetle_brindle_garden_straw_trowel.png",
     "beetle_brindle_garden_straw_trowel"),
    ("art/heroes/beetle_brindle_herald_petals_buckler.png",
     "beetle_brindle_herald_petals_buckler"),
    ("art/heroes/beetle_brindle_knight_helm_spear.png",
     "beetle_brindle_knight_helm_spear"),
    ("art/heroes/mouse_tuck_baker_toque_needle.png",
     "mouse_tuck_baker_toque_needle"),
    ("art/heroes/mouse_tuck_base.png", "mouse_tuck_base"),
    ("art/heroes/mouse_tuck_squire_acorn_mallet.png",
     "mouse_tuck_squire_acorn_mallet"),
    ("art/heroes/mouse_tuck_tinker_goggles_wrench.png",
     "mouse_tuck_tinker_goggles_wrench"),
    ("art/heroes/salamander_marl_base.png", "salamander_marl_base"),
    ("art/heroes/salamander_marl_star_tiara_trident.png",
     "salamander_marl_star_tiara_trident"),
    # Already excluded before this audit; guarded now so the
    # exclusion cannot drop silently (stem in no script).
    ("art/heroes/owl_archivist_festival.png",
     "owl_archivist_festival"),
    # Dead content JSON swept in by content/regions/*.json include
    # (audit 2026-12-18): stems in no script; minimap.gd's dynamic
    # content/regions/<pair>.json loads only the willowmere pair.
    ("content/regions/lebellia_armory.json", "lebellia_armory"),
    ("content/regions/lebellia_citizen_variants.json",
     "lebellia_citizen_variants"),
)


# Include patterns the Web build silently depends on: all_resources
# does not ship non-resource files, so dropping one of these breaks
# web only (native selftest still passes, files exist in the repo).
# content JSONs are read via FileAccess (lebellia.gd,
# narrative_copy.gd), vfx JSONs by pixelfx.gd, OFL.txt is the font
# licence. Audit fails if a pattern leaves include_filter or stops
# matching any file (renamed tree shipping nothing).
REQUIRED_INCLUDES = (
    "art/vfx/*.json",
    "content/regions/*.json",
    "content/narrative/*.json",
    "art/fonts/OFL.txt",
)


# Non-importable files under art//content/ allowed to exist
# unexcluded (see module docstring): exact path -> why. The OGV is
# the Lebellia arrival film (name must stay referenced from
# scripts/); the .res files are biome.gd's baked maps (loaded via
# the BAKED %s pattern, guard-checked below); fonts README/build
# script are source-only non-resources all_resources never ships.
# Shipped .json/.txt need no entry: they must match include_filter
# (live data) or be excluded (dead provenance). Anything else --
# a second film, a stray .res, a new extension -- fails until
# classified here or excluded in the preset. Stale entries fail.
NONIMPORTABLE_ALLOWLIST = {
    "art/arrivals/lebellia_arrival.ogv": "arrival film, live",
    "art/baked/flecks.res": "baked biome map",
    "art/baked/map.res": "baked biome map",
    "art/baked/mask.res": "baked biome map",
    "art/baked/tone_a.res": "baked biome map",
    "art/baked/tone_b.res": "baked biome map",
    "art/fonts/README.md": "source-only, never ships",
    "art/fonts/build_briarhand.py": "source-only, never ships",
}

# Extensions with their own pinned-.import census above (plus the
# sidecars themselves); everything else under art//content/ is
# non-importable and must classify via NONIMPORTABLE_ALLOWLIST or
# include_filter.
IMPORTABLE_EXTS = {".png", ".jpg", ".wav", ".ogg", ".glb", ".ttf",
                   ".import", ".uid"}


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


def _include_matches(root: Path, pattern: str) -> bool:
    # Godot export filters match with String.match semantics: *
    # crosses directories (art/vfx/*.json covers the nested effect
    # JSONs), so fnmatch the relative path, not Path.glob.
    prefix = pattern.split("*")[0]
    base = root / prefix.rsplit("/", 1)[0] if "/" in prefix else root
    if not base.exists():
        return False
    return any(p.is_file() and fnmatch.fnmatch(
        p.relative_to(root).as_posix(), pattern)
        for p in base.rglob("*"))


def _scripts_text(root: Path) -> str:
    parts = []
    for path in sorted((root / "scripts").rglob("*.gd")):
        parts.append(path.read_text(encoding="utf-8", errors="ignore"))
    return "\n".join(parts)


def _tracked_files(root: Path):
    """Git-tracked (index) paths under root, or None outside a repo.

    Sidecar pinning only protects fresh clones/web exports if the
    .import is committed; a Godot-generated sidecar sitting untracked
    in a dev tree passed the old filesystem-exists check while 53
    shipped GLBs (cloudgrove buildings/props/yards/canopy,
    willowmere props) silently re-imported on exporter defaults
    (audit 2026-12-21). Outside a git worktree (synthetic test
    trees, source tarballs) there is no index to check, so callers
    fall back to filesystem existence.
    """
    try:
        out = subprocess.run(
            ["git", "-C", str(root), "ls-files"],
            capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return None
    if out.returncode != 0:
        return None
    return set(out.stdout.splitlines())


def _sidecar_pinned(relative: str, sidecar: Path, tracked) -> bool:
    if not sidecar.exists():
        return False
    return tracked is None or relative + ".import" in tracked


def side_tale_figure_sources(root: Path) -> set:
    """Literal sheets for figures refreshed globally, not by region stream.

    SideTales._figures calls Hero.sheet_frame with the values verbatim.
    Composited look:/species: IDs have no single source atlas. Sky IDs
    use the capital pixel atlas directory. Ordinary IDs are original
    hero sheets and must be present at boot even for a late-region tale.
    """
    source = root / "scripts" / "side_tales.gd"
    if not source.is_file():
        return set()  # synthetic audit trees without side tales
    text = source.read_text(encoding="utf-8")
    maps = re.findall(r'"figures"\s*:\s*(\{[^{}]*\})', text)
    declared = len(re.findall(r'"figures"\s*:', text))
    if not maps or len(maps) != declared:
        raise ValueError("SideTales figures map format changed; re-audit live sheets")
    paths = set()
    for block in maps:
        figures = json.loads(block)
        if not isinstance(figures, dict) or not figures:
            raise ValueError("SideTales figures must name their literal sprite IDs")
        for sheet in figures.values():
            if not isinstance(sheet, str) or not sheet:
                raise ValueError("SideTales figures must name their literal sprite IDs")
            if sheet.startswith(("look:", "species:")):
                continue
            if sheet.startswith("sky:"):
                paths.add(f"art/capital_pixel/{sheet[4:]}.png")
            else:
                paths.add(f"art/heroes/{sheet}.png")
    return paths


def audit(root: Path = ROOT) -> dict:
    include, exclude = _filters(root)
    tracked = _tracked_files(root)
    scripts = _scripts_text(root)
    problems = []

    # Shipped-but-unreferenced is only one direction of the contract.
    # A live SideTales sheet can be mistakenly excluded and invisible;
    # globally refreshed figures are not region-owned. No generic fallback.
    live_figures = set()
    try:
        live_figures = side_tale_figure_sources(root)
    except (ValueError, json.JSONDecodeError) as err:
        problems.append(str(err))
    for path in sorted(live_figures):
        if not (root / path).is_file():
            problems.append(f"SideTales live figure source missing: {path}")
        if _excluded(path, exclude):
            problems.append(f"SideTales live figure excluded from Web: {path}")

    # --- include_filter: load-bearing non-resource files ship ---
    for pattern in REQUIRED_INCLUDES:
        if pattern not in include:
            problems.append(
                f"REQUIRED_INCLUDES {pattern} is not in the preset "
                "include_filter; web silently loses those files "
                "(native still passes)")
        elif not _include_matches(root, pattern):
            problems.append(
                f"REQUIRED_INCLUDES {pattern} matches no file; "
                "the tree moved and web ships nothing for it")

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

    # --- art/heroes: shipped sheets must be named by a loader ---
    # hero.gd and friends load "res://art/heroes/<id>.png" with the id
    # verbatim from scripts/ or content/ JSON; nothing constructs a
    # variant stem, so a shipped sheet whose stem appears in neither
    # is dead payload defaulting in under all_resources (the 10
    # unwired beetle/mouse/salamander variants, 1.05 MiB, audit
    # 2026-12-18). Exclude it (DEAD_EXCLUDED) or wire it.
    content_text = ""
    content_root = root / "content"
    if content_root.exists():
        content_text = "\n".join(
            p.read_text(encoding="utf-8", errors="ignore")
            for p in sorted(content_root.rglob("*.json")))
    hero_files = hero_shipped = 0
    hero_dead_shipped = []
    heroes_root = root / "art" / "heroes"
    if heroes_root.exists():
        for path in sorted(heroes_root.glob("*.png")):
            hero_files += 1
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            hero_shipped += 1
            if path.stem not in scripts and path.stem not in content_text:
                hero_dead_shipped.append(relative)
    if hero_dead_shipped:
        problems.append(
            "hero sheets shipped but named in no script/content "
            "(dead payload; wire or DEAD_EXCLUDED): "
            + ", ".join(hero_dead_shipped))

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
            if not _sidecar_pinned(relative, sidecar, tracked):
                pinned_missing += 1
                problems.append(
                    f"{relative} has no tracked .import sidecar; import "
                    "it in Godot and commit the .import so fresh clones "
                    "and web exports use the pinned settings")
                continue
            if path.suffix == ".png":
                params = sidecar.read_text(encoding="utf-8",
                                            errors="ignore")
                # Lossless (0) or Basis Universal (4): opt waves
                # Basis-converted the capital_pixel citizens and
                # underroot colour sheets 2026-12-19, depth sheets
                # stay lossless; the *_texture_budget smokes own
                # that classification. Here: no lossy/VRAM mode and
                # never mipmaps.
                if (not re.search(r"^compress/mode=[04]$", params, re.M)
                        or "mipmaps/generate=false" not in params):
                    problems.append(
                        f"{relative}.import drifted from pinned "
                        "compress/mode=0|4 + mipmaps/generate=false")

    # --- every shipped PNG/JPG: .import sidecar present, no mipmaps ---
    # (24 storybook JPGs, art/chapter1 + art/prologue, shipped
    # unclassified until 2026-12-21; same pinning as PNG.)
    shipped_pngs = shipped_png_missing = 0
    art_root = root / "art"
    if art_root.exists():
        for path in sorted(list(art_root.rglob("*.png"))
                           + list(art_root.rglob("*.jpg"))):
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                continue
            shipped_pngs += 1
            sidecar = path.with_name(path.name + ".import")
            if not _sidecar_pinned(relative, sidecar, tracked):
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
                    f"{relative}.import drifted from shipped-image "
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
            if not _sidecar_pinned(relative, sidecar, tracked):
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
            if not _sidecar_pinned(relative, sidecar, tracked):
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
            if not _sidecar_pinned(relative, sidecar, tracked):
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

    # --- raw-buffer census: optional-pack loads only, shrink-only ---
    raw_buffers = {}
    if scripts_root.exists():
        for path in sorted(scripts_root.rglob("*.gd")):
            text = path.read_text(encoding="utf-8", errors="ignore")
            count = len(re.findall(
                r"\bload_(?:png|jpg|jpeg|webp|bmp|tga|svg)"
                r"_from_buffer\s*\(|\bget_file_as_bytes\s*\(",
                text))
            if count:
                raw_buffers[path.relative_to(root).as_posix()] = count
    for relative in sorted(set(raw_buffers)
                           | set(RAW_BUFFER_ALLOWLIST)):
        found = raw_buffers.get(relative, 0)
        allowed = RAW_BUFFER_ALLOWLIST.get(relative, 0)
        if found > allowed:
            problems.append(
                f"{relative} has {found} raw-buffer load token(s) "
                f"(load_*_from_buffer/get_file_as_bytes), allowance "
                f"{allowed}; raw bytes only exist for runtime-"
                "mounted optional packs under "
                "res://bellroot_optional/ -- shipped art must load "
                "via ResourceLoader (C02 web gate)")
        elif found < allowed:
            problems.append(
                f"RAW_BUFFER_ALLOWLIST {relative} allowance "
                f"{allowed} but only {found} raw-buffer token(s) "
                "remain; lower/remove the entry so the census "
                "ratchets down")
    for relative, guards in RAW_BUFFER_GUARDS.items():
        if relative not in raw_buffers:
            continue
        text = (root / relative).read_text(encoding="utf-8",
                                           errors="ignore")
        for guard in guards:
            if guard not in text:
                problems.append(
                    f"{relative} raw-buffer loads but guard "
                    f"{guard!r} is gone; optional prefixes must "
                    "stay under res://bellroot_optional/ and "
                    "shipped-art raw reads native-only, or web "
                    "wardrobe/VFX silently load nothing")

    # --- non-importable classes: classified or excluded, no default-in ---
    nonimportable = {}
    dead_json = dead_json_bytes = 0
    for base_name in ("art", "content"):
        base = root / base_name
        if not base.exists():
            continue
        for path in sorted(base.rglob("*")):
            if not path.is_file():
                continue
            suffix = path.suffix.lower()
            if suffix in IMPORTABLE_EXTS:
                continue
            relative = path.relative_to(root).as_posix()
            if _excluded(relative, exclude):
                # Provenance JSON kept out by the manifest/report
                # patterns (excluded vfx JSON is counted elsewhere).
                if suffix == ".json" and (
                        "manifest" in path.name.lower()
                        or relative.startswith(
                            ("art/ambience/", "art/civic_audio/"))):
                    dead_json += 1
                    dead_json_bytes += path.stat().st_size
                continue
            nonimportable[relative] = path.stat().st_size
            if suffix in (".json", ".txt"):
                if not _excluded(relative, include):
                    problems.append(
                        f"{relative} ships but matches no "
                        "include_filter pattern; .json is a Godot "
                        "resource, so all_resources defaults it in "
                        "even though nothing loads it -- wire it + "
                        "include-filter it, or exclude it as dead "
                        "provenance")
            elif relative not in NONIMPORTABLE_ALLOWLIST:
                problems.append(
                    f"{relative} is an unclassified file under "
                    "art//content/ (non-importable, or an importable "
                    "extension with no pinned census yet); classify "
                    "it in NONIMPORTABLE_ALLOWLIST (with why it "
                    "ships), add its census, or exclude it")
    for relative in sorted(NONIMPORTABLE_ALLOWLIST):
        if relative not in nonimportable:
            problems.append(
                f"NONIMPORTABLE_ALLOWLIST {relative} is gone or "
                "now excluded; drop the stale entry so the census "
                "ratchets")
        elif relative.endswith(".ogv") and (
                Path(relative).name not in scripts):
            problems.append(
                f"{relative} allowlisted as live film but its "
                "name is referenced from no script; exclude it "
                "or drop the entry")
    if any(r.endswith(".res") for r in nonimportable) and (
            '"res://art/baked/%s.res"' not in scripts):
        problems.append(
            "allowlisted .res baked maps ship but biome.gd's "
            'BAKED "res://art/baked/%s.res" loader pattern is '
            "gone; the maps load nothing on web")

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
        "side_tale_figures": {"paths": sorted(live_figures), "count": len(live_figures)},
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
        "raw_buffers": {
            "files": len(raw_buffers),
            "calls": sum(raw_buffers.values()),
            "allowance": sum(RAW_BUFFER_ALLOWLIST.values()),
            "by_file": raw_buffers,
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
        "heroes": {
            "files": hero_files,
            "shipped": hero_shipped,
            "dead_shipped": hero_dead_shipped,
        },
        "nonimportable": {
            "files": len(nonimportable),
            "mib": round(sum(nonimportable.values()) / 1048576, 2),
            "allowlisted": len(NONIMPORTABLE_ALLOWLIST),
            "dead_json_excluded": dead_json,
            "dead_json_mib": round(dead_json_bytes / 1048576, 2),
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
    print(f"shipped image imports: {shipped_png['files']} shipped PNG/JPGs, "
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
    buf = result["raw_buffers"]
    print(f"raw buffers: {buf['calls']} load_*_from_buffer/"
          f"get_file_as_bytes token(s) in {buf['files']} scripts/ "
          f"files, allowance {buf['allowance']} "
          "(optional packs only, shrink-only)")
    dead = result["dead_excluded"]
    print(f"dead payload: {dead['entries']} exclusions, "
          f"{dead['mib']} MiB source kept out of the bundle")
    print(f"ambience: {amb['shipped_mib']} MiB shipped, "
          f"{amb['excluded_mib']} MiB excluded, "
          f"{len(amb['dead_shipped'])} dead-but-shipped")
    heroes = result["heroes"]
    print(f"heroes: {heroes['shipped']}/{heroes['files']} sheets "
          f"shipped, {len(heroes['dead_shipped'])} dead-but-shipped")
    print(f"live SideTales direct sheets: {result['side_tale_figures']['count']} required")
    nonimp = result["nonimportable"]
    print(f"non-importable: {nonimp['files']} classified files "
          f"{nonimp['mib']} MiB (OGV/.res/source-only + included "
          f"JSON/TXT), {nonimp['dead_json_excluded']} dead JSON "
          f"excluded ({nonimp['dead_json_mib']} MiB provenance "
          "kept out)")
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
