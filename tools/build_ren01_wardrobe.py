"""Generate two new palette variants of the existing animated silhouettes."""
from pathlib import Path
import shutil
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]/"art/field_wardrobe"
VARIANTS=[
    ("mistcap","willowleaf-cap",("233d31","668b48","d6e9a0")),
    ("porcelain-mask","reedglass-mask",("243e45","5bafa2","e2f8de")),
]
def make(source,destination,palette):
    with Image.open(source) as raw:
        image=raw.convert("RGBA")
    assert image.size==(1200,640)
    colors=[tuple(bytes.fromhex(v)) for v in palette]
    lut=[]
    for v in range(256):
        k=min(1,v//128);t=(v-k*128)/(127 if k else 128)
        lut.append(tuple(round(colors[k][j]*(1-t)+colors[k+1][j]*t) for j in range(3)))
    pixels=[]
    for r,g,b,a in image.getdata():
        pixels.append((*lut[(r*54+g*183+b*19)//256],a) if a else (r,g,b,a))
    recolor=Image.new("RGBA",image.size);recolor.putdata(pixels)
    assert recolor.getchannel("A").tobytes()==image.getchannel("A").tobytes()
    recolor.save(destination,optimize=True)
for old,new,palette in VARIANTS:
    for pose in ("cast","melee","heavy","shoot"):
        source=ROOT/(pose+"_"+old+".png")
        dest=ROOT/(pose+"_"+new+".png")
        make(source,dest,palette)
        shutil.copyfile(ROOT/(pose+"_"+old+"_d.png"),ROOT/(pose+"_"+new+"_d.png"))
print("REN01_ART_PASS 8 animated color sheets and 8 matching depth sheets")
