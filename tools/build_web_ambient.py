"""Generate compact web-only ambient atlases without modifying the source artwork."""
from pathlib import Path
from PIL import Image
import json
root=Path(__file__).resolve().parents[1]
for name in ("god-rays","fireflies","falling-leaves","fog"):
    base=root/"art/vfx/weather"/name/name
    image=Image.open(str(base)+".png").convert("RGBA")
    assert image.width%2==image.height%2==0
    new=base.with_name(name+"-web")
    image.resize((image.width//2,image.height//2),Image.Resampling.BOX).save(str(new)+".png",optimize=True)
    data=json.loads(Path(str(base)+".json").read_text())
    for entry in data["frames"]:
        for field in ("frame","spriteSourceSize","sourceSize"):
            for k,v in entry.get(field,{}).items():
                if k in ("x","y","w","h"):
                    assert isinstance(v,int) and v%2==0,(name,field,k,v)
                    entry[field][k]=v//2
    meta=data.get("meta",{})
    if "size" in meta:
        for k in ("w","h"):
            meta["size"][k]//=2
    meta["image"]=new.name+".png"
    for field in ("frameSize","pivot"):
        if field in meta.get("pixelfx",{}):
            meta["pixelfx"][field]=[x/2 for x in meta["pixelfx"][field]]
    Path(str(new)+".json").write_text(json.dumps(data,separators=(",",":"))+"\n")
    print(name,image.size,"->",Image.open(str(new)+".png").size)
