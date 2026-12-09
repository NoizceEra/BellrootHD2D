"""V09 static integration gate for Bellroot's illustrated visual milestones.

Run: python tools/check_visual_wave.py
Source checks complement, never replace, native Godot parse and physical WebGL QA.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
ZONES = (
    "Reedmarsh", "Amber Fields", "Glasswater Shore",
    "Emberdeep", "Starfall Heights", "The Silent Root",
)


def source(path: str) -> str:
    file = ROOT / path
    if not file.is_file():
        raise AssertionError(f"missing file: {path}")
    return file.read_text(encoding="utf-8-sig")


def check() -> None:
    wardrobe = source("scripts/field_wardrobe.gd")
    zones = source("scripts/zones.gd")
    for zone in ZONES:
        assert f'"name": "{zone}"' in zones, f"world zone missing: {zone}"
        assert f'"{zone}": {{"top":' in wardrobe, f"V03 preset missing: {zone}"
    # Verify every Field Wardrobe preset references a declared art layer key.
    options_block = wardrobe.split("const OPTIONS :=", 1)[1].split("const CLOSED_HEADS", 1)[0]
    presets_block = wardrobe.split("const PRESETS :=", 1)[1].split("static func is_closed_head", 1)[0]
    for slot, value in re.findall(r'"(top|pants|feet|head|face|mouth|staff)":\s*"([^"]*)"', presets_block):
        options_match = re.search(r'"' + slot + r'":\s*\{([^}]*)\}', options_block)
        assert options_match is not None, f"V03 missing slot options: {slot}"
        assert value == "" or f'"{value}":' in options_match.group(1), f"V03 bad preset: {slot}={value}"
        if value:
            if slot == "staff":
                family = re.search(r'"'+re.escape(value)+r'":"([^"]+)"', wardrobe.split("const WEAPON_FAMILIES",1)[1].split("const PRESETS",1)[0])
                assert family is not None, f"Missing weapon skin family: {value}"
                poses = ({"staff":"cast","sword":"melee","hook":"melee","bow":"shoot","hammer":"heavy"}[family.group(1)],)
            else:
                poses = ("cast","heavy","melee","shoot")
            for pose in poses:
                for suffix in ("", "_d"):
                    texture = ROOT / f"art/field_wardrobe/{pose}_{value}{suffix}.png"
                    assert texture.is_file(), f"V03 missing wardrobe texture: {texture.name}"

    main = source("scripts/main.gd")
    assert "region_arrivals" in main and "game.hud.banner(zone" in main, "V07 arrival chapter missing"
    assert "VisualGrade.apply" in main, "V01 cosmetic grading missing"
    assert "region_arrivals[zone]" in main, "V07 should be session-limited"

    vista = source("scripts/region_vistas.gd")
    assert "_architecture(holder, zone, lite)" in vista, "V06 architecture not wired"
    assert "_scatter_blooms(holder, zone, colors, lite, seed)" in vista, "V02 blooms missing"
    for model in ("arch", "lantern_string", "stall", "windmill", "observatory",
                  "forge", "winch", "storm_rod", "root_arch", "statue"):
        assert (ROOT / f"art/models/{model}.glb").is_file(), f"V06 asset missing: {model}"

    combat = source("scripts/combat.gd")
    assert "9 if Lite.on() else 30" in combat, "V05 particle budget missing"
    assert "4 if Lite.on() else 7" in combat, "V05 slash budget missing"

    map_src = source("scripts/minimap.gd")
    assert "Inked travel-chart border" in map_src, "V08 cartography missing"


if __name__ == "__main__":
    try:
        check()
    except (AssertionError, OSError, ValueError, IndexError) as exc:
        print(f"VISUAL_WAVE_STATIC_FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
    print("VISUAL_WAVE_STATIC_PASS: V01-V08 presence, gear presets and model assets verified")
