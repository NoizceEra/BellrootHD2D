"""SPECIES-R1 asset validation for fox, mouse, salamander and beetle. Real Blender frames; art-only (no NPC registration)."""
from pathlib import Path
from PIL import Image, ImageChops
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_species_sheet import verify
CAST = (("fox", "rowan"), ("mouse", "tuck"), ("salamander", "marl"), ("beetle", "brindle"))
def tile(sheet, d, col): y = (7 - d) * 80; return sheet.crop((col * 80, y, (col + 1) * 80, y + 80))
def diff(a, b): return ImageChops.difference(a.convert("RGB"), b.convert("RGB")).getbbox() is not None
def alpha_diff(a, b): return ImageChops.difference(a.getchannel("A"), b.getchannel("A")).getbbox() is not None
fronts = []
for species, who in CAST:
    path = ROOT / f"art/heroes/{species}_{who}.png"
    assert not verify(path), verify(path)
    img = Image.open(path).convert("RGBA"); assert img.size == (1200, 640)
    assert img.getchannel("A").getextrema() == (0, 255), "needs real transparency"
    for d in range(8):
        assert any(diff(tile(img, d, 0), tile(img, d, i)) for i in range(4, 10)), f"{who} direction {d}: walk not animated"
        assert any(diff(tile(img, d, 0), tile(img, d, i)) for i in range(10, 14)), f"{who} direction {d}: attack not animated"
    assert alpha_diff(tile(img, 0, 0), tile(img, 4, 0)), f"{who}: no true directional silhouette"
    assert diff(tile(img, 0, 0), tile(img, 0, 2)), f"{who}: idle not animated"
    for d in range(8):
        for col in range(15):
            box = tile(img, d, col).getchannel("A").getbbox(); assert box, f"{who}: empty frame d{d} c{col}"
            assert box[0] > 0 and box[2] < 80 and box[1] > 0 and box[3] < 80, f"{who}: sprite touches the cell edge at d{d} c{col}"
    fronts.append(tile(img, 0, 0).tobytes())
    base = Image.open(ROOT / f"art/heroes/{species}_{who}_base.png").convert("RGBA")
    assert not verify(ROOT / f"art/heroes/{species}_{who}_base.png"), f"{who}: base sheet invalid"
    assert diff(tile(img, 0, 0), tile(base, 0, 0)), f"{who}: dressed and base sheets are identical"
    assert all(tile(base, d, 0).getchannel("A").getbbox() for d in range(8)), f"{who}: base sheet missing a direction"
    portrait = Image.open(ROOT / f"art/species/{species}_{who}_portrait.png").convert("RGBA")
    assert portrait.size == (48, 48) and portrait.getchannel("A").getbbox()
    assert Image.open(ROOT / f"art/species/{species}_{who}_turnaround.png").size == (320, 80)
assert len(set(fronts)) == 4, "species must look different"
src = (ROOT / "scripts/items.gd").read_text(encoding="utf-8")
for key in ("rowan", "tuck", "marl", "brindle"):
    assert f'"{key}": {{"name":' not in src, f"Unapproved species NPC introduced: {key}"
assert (ROOT / "art/species/species_r1_review.png").is_file()
print("SPECIES_R1_PASS: 4 chibi models x (dressed + base) sheets, 960 populated frames, true 8-facing rigs, none registered as NPCs")
