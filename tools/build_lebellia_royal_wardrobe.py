"""Lebellia Royal Watch: original kingdom palette variants of the existing frogfolk
tailored armor geometry. Preserve alpha and authored depth exactly across poses."""
from pathlib import Path
from PIL import Image
import shutil
ROOT=Path(__file__).resolve().parents[1]/"art"
PARTS={
 "lebellia-watch-cuirass":("royal-guardian",("162f38","518d87","f2d59b")),
 "lebellia-watch-crest":("royal-laurel",("493529","ad7b39","f9e2aa")),
 "lebellia-watch-greaves":("guard-greaves",("18323a","628c8b","d9bd82")),
 "lebellia-watch-boots":("shellguard-boots",("26363a","7a9b91","ebd6a9")),
}
POSES=("cast","melee","heavy","shoot")
def generate():
 count=0
 for target,(source,palette) in PARTS.items():
  colors=[tuple(bytes.fromhex(c)) for c in palette]
  for pose in POSES:
   src=ROOT/"renaissance_wardrobe"/(pose+"_"+source+".png")
   dest=ROOT/"field_wardrobe"/(pose+"_"+target+".png")
   image=Image.open(src).convert("RGBA")
   assert image.size==(1200,640)
   lum=image.convert("RGB").convert("L")
   bands=[]
   for j in range(3):
    lut=[]
    for v in range(256):
     k=min(1,v//128); t=(v-k*128)/(127 if k else 128)
     lut.append(round(colors[k][j]*(1-t)+colors[k+1][j]*t))
    bands.append(lum.point(lut))
   out=Image.merge("RGBA",(*bands,image.getchannel("A")))
   blank=Image.new("RGBA",image.size)
   blank.paste(out,mask=image.getchannel("A").point(lambda a:255 if a else 0))
   assert blank.getchannel("A").tobytes()==image.getchannel("A").tobytes()
   blank.save(dest,optimize=True)
   depth=src.with_name(src.stem+"_d.png")
   target_depth=dest.with_name(dest.stem+"_d.png")
   shutil.copyfile(depth,target_depth)
   assert target_depth.read_bytes()==depth.read_bytes()
   count+=2
 print("LEBELLIA_ROYAL_WARDROBE",count,"color/depth sheets")
if __name__=="__main__":generate()
