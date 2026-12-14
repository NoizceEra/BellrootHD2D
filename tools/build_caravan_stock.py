"""Original miniature product meshes for existing traveling merchant stock."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/caravan_stock';OUT.mkdir(exist_ok=True)
def stock(k):
    if k=="bark":
        for i in range(3):B((0,0,.045+i*.06),(.22,.17,.055),wood if i%2 else dark,(0,0,i*.15))
        B((0,0,.11),(.045,.19,.17),ivory)
    elif k in ("wickthread","kite_silk"):
        C((0,0,.12),.085,.085,.20,ivory if k=="wickthread" else blue,10)
        for z in [.025,.215]:C((0,0,z),.115,.115,.035,wood,10)
        for z in [.07,.12,.17]:ring((0,0,z),.087,.008,gold)
    else:
        c=glass if k=="sky_dew" else gold
        S((0,0,.10),(.095,.082,.10),c)
        C((0,0,.205),.045,.053,.06,wood,8)
        ring((0,0,.15),.060,.009,ivory)
rows=[]
for k in ["bark","wickthread","kite_silk","sky_dew","lantern_amber"]:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    stock(k);rows.append(export_prop(k))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
