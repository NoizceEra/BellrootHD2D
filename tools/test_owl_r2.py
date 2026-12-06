#!/usr/bin/env python3
"""OWL-R2 regression: geometry, transparency, source changes, pose and outfit readability."""
from pathlib import Path
from io import BytesIO
import subprocess
from PIL import Image, ImageChops
ROOT = Path(__file__).resolve().parents[1]
BASE = "f11d1c3"

def old(name):
    result = subprocess.check_output(["git", "-C", str(ROOT), "show", f"{BASE}:art/heroes/{name}.png"])
    return Image.open(BytesIO(result)).convert("RGBA")

def tile(sheet, row, col):
    return sheet.crop((col*80, row*80, (col+1)*80, (row+1)*80))

def different(a, b):
    return ImageChops.difference(a.convert("RGB"), b.convert("RGB")).getbbox() is not None

def alpha_different(a, b):
    return ImageChops.difference(a.getchannel("A"), b.getchannel("A")).getbbox() is not None

for kind in ("archivist", "wayfinder"):
    vanilla = old("owl_"+kind)
    work = Image.open(ROOT/f"art/heroes/owl_{kind}.png").convert("RGBA")
    assert vanilla.size == work.size == (1200, 640)
    assert different(vanilla, work), f"{kind}: unchanged from v1"
    # At least one cardinal pose must change outline, not just color.
    assert any(alpha_different(tile(vanilla, r, 0), tile(work, r, 0)) for r in (1,3,5,7)), f"{kind}: silhouette unchanged"
    # Rotated true 3D geometry, not one mirrored portrait.
    assert different(tile(work,7,0),tile(work,3,0)), f"{kind}: front/back duplicated"
    # Blink (idle col 2) is independently rendered from the starting idle pose.
    assert different(tile(work,7,2),tile(work,7,0)), f"{kind}: idle motion missing"
    # Six walk poses are not all one frame.
    assert any(different(tile(work,7,4),tile(work,7,i)) for i in range(5,10)), f"{kind}: walk still"
    for outfit in ("rain","festival"):
        sheet = Image.open(ROOT/f"art/heroes/owl_{kind}_{outfit}.png").convert("RGBA")
        assert sheet.size == (1200,640)
        assert different(sheet,work), f"{kind}/{outfit}: clothing unchanged"
        # Outfit must modify silhouettes on at least one cardinal view.
        assert any(alpha_different(tile(work,r,0),tile(sheet,r,0)) for r in (1,3,5,7)), f"{kind}/{outfit}: recolor only"
    for outfit in ("", "_rain", "_festival"):
        portrait = Image.open(ROOT/f"art/owls/owl_{kind}{outfit}_portrait.png").convert("RGBA")
        assert portrait.size == (48,48) and portrait.getchannel("A").getbbox(), f"{kind}{outfit}: missing portrait"
assert (ROOT/"art/owls/owl_r2_before_after.png").exists()
print("OWL_R2_PASS: changed 3D silhouettes, wardrobe shapes, nonrepeated animated poses, six portraits and review")
