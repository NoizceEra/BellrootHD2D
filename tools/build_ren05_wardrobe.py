"""Willowmere palette collection, all existing pose silhouettes and depth preserved."""
from pathlib import Path
from PIL import Image
import shutil
ROOT=Path(__file__).resolve().parents[1]/"art/field_wardrobe"
VARIANTS = [('top', 'moonweave-coat', 'willow-silk-coat', 'Willow Silk Coat', ('1c3331', '488d82', 'e9e8be')), ('pants', 'reed-trousers', 'lotusweave-trousers', 'Lotusweave Trousers', ('322d3e', '8e658d', 'e7c7d7')), ('feet', 'mudstep-boots', 'reedlace-boots', 'Reedlace Boots', ('233930', '648a5b', 'dfc98b')), ('head', 'acorn-circlet', 'shellkeeper-circlet', 'Shellkeeper Circlet', ('393b37', 'b88e63', 'fff0cb')), ('face', 'reedglass-mask', 'pearlveil-mask', 'Pearlveil Mask', ('353c50', '8faeb9', 'f9efe6')), ('mouth', 'reed-whistle', 'riversong-whistle', 'Riversong Whistle', ('233b34', '66a78b', 'e6e5b5'))]
def generate():
    count=0
    for slot,source,key,label,palette in VARIANTS:
        colors=[tuple(bytes.fromhex(c)) for c in palette]
        for pose in ("cast","heavy","melee","shoot"):
            src=ROOT/(pose+"_"+source+".png")
            dest=ROOT/(pose+"_"+key+".png")
            image=Image.open(src).convert("RGBA")
            assert image.size==(1200,640)
            lum=image.convert("RGB").convert("L")
            rgb=[]
            for j in range(3):
                lut=[]
                for v in range(256):
                    k=min(1,v//128)
                    t=(v-k*128)/(127 if k else 128)
                    lut.append(round(colors[k][j]*(1-t)+colors[k+1][j]*t))
                rgb.append(lum.point(lut))
            out=Image.merge("RGBA",(*rgb,image.getchannel("A")))
            # Remove invisible RGB to reduce compressed download size.
            blank=Image.new("RGBA",image.size)
            blank.paste(out,mask=image.getchannel("A").point(lambda a:255 if a else 0))
            assert blank.getchannel("A").tobytes()==image.getchannel("A").tobytes()
            blank.save(dest,optimize=True)
            depth=ROOT/(pose+"_"+source+"_d.png")
            target=ROOT/(pose+"_"+key+"_d.png")
            shutil.copyfile(depth,target)
            assert depth.read_bytes()==target.read_bytes()
            count+=2
    print("REN05_ART_PASS",count,"color/depth sheets")
if __name__=="__main__":generate()
