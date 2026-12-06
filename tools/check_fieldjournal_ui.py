"""Source-level field-journal UI integration gates, not a renderer test.

Run: python tools/check_fieldjournal_ui.py
"""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]

def main() -> None:
    ui = (ROOT / "scripts/fieldjournal_ui.gd").read_text(encoding="utf-8-sig")
    hud = (ROOT / "scripts/hud.gd").read_text(encoding="utf-8-sig")
    windows = (ROOT / "scripts/windows.gd").read_text(encoding="utf-8-sig")
    gdd = ROOT / "docs/FIELD_JOURNAL_UI_GDD.md"
    for key in ("static func plaque(", "static func tag(", "static func timber(",
                "static func parchment(", "static func ribbon(", "Control.MOUSE_FILTER_IGNORE"):
        assert key in ui, f"UI helper missing: {key}"
    for heading in ("BELLKEEPER", "WAYFINDER", "FIELD NOTES",
                    "TRAVEL BELT  /  SKILLS & TONICS"):
        assert heading in hud, f"HUD component missing: {heading}"
    for heading in ("EQUIPPED  /  FIELD GEAR", "SATCHEL  /  SUPPLIES",
                    "ITEM NOTES", "MANUSCRIPT  /  QUESTS & TESTIMONY",
                    "DRESSING BOARD  /  REGIONAL OUTFITS", "GARMENTS & TRAVEL GEAR"):
        assert heading in windows, f"Menu component missing: {heading}"
    assert gdd.is_file(), "Field-Journal GDD not found"
    assert 'CHAPTER  /  FIELD RECORD' in hud, "Chapter presentation missing"
    assert 'ui_selected_ribbon' in hud, "Selected menu state missing"
    assert (ROOT / "tools/ui_fieldjournal_smoke.gd").is_file(), "Godot smoke missing"
    for asset in ("panel", "parchment", "button", "button_hover", "button_pressed", "button_off"):
        assert (ROOT / f"art/storybook/{asset}.png").is_file(), f"Missing base UI asset {asset}"
    print("FIELD_JOURNAL_STATIC_PASS: UI primitives, HUD, inventory, journal, wardrobe, GDD and assets")

if __name__ == "__main__":
    try:
        main()
    except (OSError, AssertionError) as exc:
        print(f"FIELD_JOURNAL_STATIC_FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
