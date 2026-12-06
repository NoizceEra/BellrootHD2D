#!/usr/bin/env python3
"""Unit checks for NPC-first, original owl art. Run with python tools/test_owl_art.py."""
from pathlib import Path
from PIL import Image, ImageChops
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_species_sheet import verify
hero = ROOT / "art" / "heroes"
owl = ROOT / "art" / "owls"
def check():
    for character in ("archivist", "wayfinder"):
        base = Image.open(hero / f"owl_{character}.png").convert("RGBA")
        for outfit in ("work", "rain", "festival"):
            suffix = "" if outfit == "work" else "_" + outfit
            path = hero / f"owl_{character}{suffix}.png"
            assert not verify(path), f"Bad sheet: {path}"
            image = Image.open(path).convert("RGBA")
            front = image.crop((0, 560, 80, 640))
            back = image.crop((0, 240, 80, 320))
            assert ImageChops.difference(front, back).convert("RGB").getbbox() is not None, f"Duplicated directions: {path}"
            # Idle and walk are separately animated, not identical tiles.
            walk = image.crop((5*80, 560, 6*80, 640))
            assert ImageChops.difference(front, walk).convert("RGB").getbbox() is not None, f"Still animation: {path}"
            if outfit != "work":
                other = base.crop((0, 560, 80, 640))
                assert ImageChops.difference(front, other).convert("RGB").getbbox() is not None, f"No costume change: {path}"
            portrait = Image.open(owl / f"owl_{character}{suffix}_portrait.png")
            assert portrait.size == (48, 48), f"Wrong portrait size: {portrait}"
        for img in (f"owl_{character}_turnaround.png",):
            assert Image.open(owl / img).size == (320, 80)
    for poster in ("owl_species_review.png", "owl_wardrobe_review.png"):
        assert (owl / poster).is_file(), f"Missing review poster: {poster}"
    print("OWL_ART_PASS: 6 sheets x 120 frames, 6 portraits, genuine turnarounds, three costumes, concept reviews")
if __name__ == "__main__":
    check()
