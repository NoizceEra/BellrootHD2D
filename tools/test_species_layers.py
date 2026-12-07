"""Checks the modular species layers: 28 layer sheets, 12 composed default looks, all 9 outfit x hat mixes per species."""
from pathlib import Path
from PIL import Image
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_species_sheet import verify
from build_species_looks import CAST, compose, layer, cell
seen = set()
for species, (name, outfits, hats) in CAST.items():
    body = layer(species, name, "body"); assert body.size == (1200, 640)
    assert all(cell(body, d).getchannel("A").getbbox() for d in range(8)), f"{name}: body layer missing a direction"
    for kind, ids in (("outfit", outfits), ("hat", hats)):
        assert len(ids) >= 3, f"{name}: needs at least three {kind} variants"
        blobs = set()
        for vid in ids:
            img = layer(species, name, kind, vid); assert img.size == (1200, 640)
            for d in range(8):
                for col in (0, 5, 12):
                    assert cell(img, d, col).getchannel("A").getbbox(), f"{name} {kind} {vid}: empty at dir {d} col {col}"
            blobs.add(img.tobytes())
        assert len(blobs) == len(ids), f"{name}: {kind} variants are identical"
    for oi, outfit in enumerate(outfits):
        for hi, hat in enumerate(hats):
            seen.add(compose(species, outfit, hat).tobytes())
    for i in range(3):
        path = ROOT / f"art/heroes/{species}_{name}_{outfits[i]}_{hats[i]}.png"
        assert not verify(path), verify(path)
assert len(seen) == 36, f"expected 36 distinct looks, got {len(seen)}"
src = (ROOT / "scripts/items.gd").read_text(encoding="utf-8")
for key in ("rowan", "tuck", "marl", "brindle"):
    assert f'"{key}": {{"name":' not in src, f"Unapproved species NPC introduced: {key}"
print("SPECIES_LAYERS_PASS: 4 species x (body + 3 outfits + 3 hats), 36 distinct mix-and-match looks, 12 composed sheets valid")
