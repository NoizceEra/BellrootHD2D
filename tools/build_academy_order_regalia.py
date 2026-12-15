from pathlib import Path
from PIL import Image
import sys, colorsys, shutil, json
w=Path(sys.argv[1]); a=Path(sys.argv[2])
rows=[("arcanist","sky_robe","skyhalo",.76),("ranger","sky_ranger","skyfeather",.57),("windblade","sky_dancer","skymask",.87),("knight","sky_plate","skybastion",.10),("skywarden","sky_rider","skygoggles",.43)]
def recolor(src,dst,hue):
    im=Image.open(src).convert("RGBA")
    colors=im.getcolors(im.width*im.height)
    table={}
    for _,(r,g,b,alpha) in colors:
        h,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
        if alpha and s>.20 and v>.12:
            # Preserve warm metallic trim, tint other colored cloth/enamel.
            hh=.12 if .05<h<.17 else hue
            ss=min(.78,max(.30,s*.92))
            rr,gg,bb=colorsys.hsv_to_rgb(hh,ss,v)
            table[(r,g,b,alpha)]=(round(rr*255),round(gg*255),round(bb*255),alpha)
    im.putdata([table.get(p,p) for p in im.getdata()])
    dst.parent.mkdir(parents=True,exist_ok=True);im.save(dst)
    return im.size
out=[]
for order,body,hat,hue in rows:
    for pose in ("cast","melee","heavy","shoot"):
        for source,target in [(body,"order_"+order),(hat,"order_"+order+"_crest")]:
            src=w/"art/layers"/f"{pose}_{source}.png"
            dst=a/"art/layers"/f"{pose}_{target}.png"
            size=recolor(src,dst,hue)
            shutil.copyfile(src.with_name(src.stem+"_d.png"),dst.with_name(dst.stem+"_d.png"))
            assert Image.open(src).convert("RGBA").getchannel("A").tobytes()==Image.open(dst).getchannel("A").tobytes()
            out.append(str(dst.relative_to(a)))
    recolor(w/"art/icons"/f"{body}.png",a/"art/icons"/f"order_{order}.png",hue)
(a/"manifest.json").write_text(json.dumps({"source":"existing original Bellroot sky layers; new order palettes, unchanged depth and silhouettes","orders":[r[0] for r in rows],"layer_pairs":len(out),"icons":5},indent=2))
print("ORDER_ART",len(out),"color/depth pairs and 5 icons")
