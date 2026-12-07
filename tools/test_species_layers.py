"""Checks the modular species layers: 28 layer sheets, 12 composed default looks, all 9 outfit x hat mixes per species."""
from pathlib import Path
from PIL import Image
import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from validate_species_sheet import verify
from build_species_looks import CAST, compose, layer, cell
seen = set()
for species, (name, outfits, hats, tools) in CAST.items():
    body = layer(species, name, "body"); assert body.size == (1200, 640)
    assert all(cell(body, d).getchannel("A").getbbox() for d in range(8)), f"{name}: body layer missing a direction"
    for kind, ids in (("outfit", outfits), ("hat", hats), ("tool", tools)):
        assert len(ids) >= 3, f"{name}: needs at least three {kind} variants"
        blobs = set()
        for vid in ids:
            img = layer(species, name, kind, vid); assert img.size == (1200, 640)
            if kind == "tool":
                # a held tool can be hidden by the body when it is on the far side, but it must show from most angles
                shown = [d for d in range(8) if cell(img, d, 0).getchannel("A").getbbox()]
                assert 0 in shown and len(shown) >= 5, f"{name} tool {vid}: visible in only {len(shown)} of 8 directions"
            else:
                for d in range(8):
                    for col in (0, 5, 12):
                        assert cell(img, d, col).getchannel("A").getbbox(), f"{name} {kind} {vid}: empty at dir {d} col {col}"
            blobs.add(img.tobytes())
        assert len(blobs) == len(ids), f"{name}: {kind} variants are identical"
    for oi, outfit in enumerate(outfits):
        for hi, hat in enumerate(hats):
            seen.add(compose(species, outfit, hat).tobytes())
    assert len({compose(species, outfits[0], hats[0], t).tobytes() for t in tools}) == 3, f"{name}: tools must change the finished sprite"
    for i in range(3):
        path = ROOT / f"art/heroes/{species}_{name}_{outfits[i]}_{hats[i]}_{tools[i]}.png"
        assert not verify(path), verify(path)
assert len(seen) == 36, f"expected 36 distinct looks, got {len(seen)}"
src = (ROOT / "scripts/items.gd").read_text(encoding="utf-8")
for key in ("rowan", "tuck", "marl", "brindle"):
    assert f'"{key}": {{"name":' not in src, f"Unapproved species NPC introduced: {key}"
print("SPECIES_LAYERS_PASS: 4 species x (body + 3 outfits + 3 hats + 3 tools), 36 distinct mix-and-match looks, 12 composed sheets valid")
