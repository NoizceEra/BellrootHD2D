#!/usr/bin/env python3
"""Check future playable-species art against the existing Bellroot hero animation contract.

Usage: python tools/validate_species_sheet.py art/heroes/farmer.png
       python tools/validate_species_sheet.py art/heroes/turtle_guide.png
Requires Pillow, already used by Bellroot's art pipeline. Does NOT enable new races.
"""
from pathlib import Path
import sys
from PIL import Image

CELL = 80
COLS = 15
ROWS = 8
POSES = {"idle": range(0, 4), "walk": range(4, 10), "attack": range(10, 14), "hurt": range(14, 15)}


def verify(path: Path) -> list[str]:
    issues: list[str] = []
    if not path.is_file():
        return [f"Missing file: {path}"]
    with Image.open(path) as img:
        if img.size != (CELL * COLS, CELL * ROWS):
            return [f"Expected 1200x640 animation sheet, got {img.size[0]}x{img.size[1]}"]
        if img.mode not in ("RGBA", "LA", "P"):
            issues.append("Sprite sheet should use a transparency-capable image mode")
        alpha = img.convert("RGBA").getchannel("A")
        for direction in range(ROWS):
            for pose, frames in POSES.items():
                for frame in frames:
                    rect = (frame * CELL, direction * CELL, (frame + 1) * CELL, (direction + 1) * CELL)
                    if alpha.crop(rect).getbbox() is None:
                        issues.append(f"Missing {pose} frame at direction {direction}, column {frame}")
    return issues


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python tools/validate_species_sheet.py <hero-sheet.png> [more-sheets.png]")
        raise SystemExit(2)
    failures = 0
    for raw in sys.argv[1:]:
        errors = verify(Path(raw))
        if errors:
            failures += 1
            print(f"FAIL {raw}: " + "; ".join(errors))
        else:
            print(f"PASS {raw}: {ROWS} directions x {COLS} populated frames; compatible with current hero animation layout")
    raise SystemExit(1 if failures else 0)
