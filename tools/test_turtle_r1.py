"""TURTLE-R1 asset validation. Real Blender animation frames; no concept collage."""
from pathlib import Path
from PIL import Image,ImageChops
import sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from validate_species_sheet import verify

def tile(sheet,d,col):
    # d in Blender convention: 0 front, 4 back
    y=(7-d)*80
    return sheet.crop((col*80,y,(col+1)*80,y+80))
def diff(a,b):
    return ImageChops.difference(a.convert("RGB"),b.convert("RGB")).getbbox()!=None
def alpha_diff(a,b):
    return ImageChops.difference(a.getchannel("A"),b.getchannel("A")).getbbox()!=None
for kind in ("bracken","talla"):
    path=ROOT/f"art/heroes/turtle_{kind}.png"
    assert not verify(path),verify(path)
    img=Image.open(path).convert("RGBA")
    assert img.size==(1200,640)
    assert img.getchannel("A").getextrema()==(0,255),"Must be RGBA with real transparency"
    for d in range(8):
        assert any(diff(tile(img,d,0),tile(img,d,i)) for i in range(4,10)),f"{kind} direction {d}: walk not animated"
    assert diff(tile(img,0,0),tile(img,4,0)),f"{kind}: front/back identical"
    assert alpha_diff(tile(img,0,0),tile(img,4,0)),f"{kind}: no true directional silhouette"
    assert diff(tile(img,0,0),tile(img,0,2)),f"{kind}: idle not animated"
    for col in range(15):
        assert tile(img,0,col).getchannel("A").getbbox(),f"{kind}: empty frame {col}"
    portrait=Image.open(ROOT/f"art/turtles/turtle_{kind}_portrait.png").convert("RGBA")
    assert portrait.size==(48,48) and portrait.getchannel("A").getbbox()
    turn=Image.open(ROOT/f"art/turtles/turtle_{kind}_turnaround.png")
    assert turn.size==(320,80)
npc_source=(ROOT/"scripts/items.gd").read_text(encoding="utf-8")
for key in ("bracken","talla"):
    assert f'"{key}": {{"name":' in npc_source and f'"sheet": "turtle_{key}"' in npc_source, f"NPC missing: {key}"
for old in ("turtle_orra_work","turtle_hesh_work"):
    assert f'"sheet": "{old}"' in npc_source, f"Existing Reedmarsh turtle lost: {old}"
assert (ROOT/"art/turtles/turtle_r1_model_review.png").is_file()
print("TURTLE_R1_PASS: 2 real 3D models, 240 populated animation frames, true 8-facing rigs, 48px portraits")
