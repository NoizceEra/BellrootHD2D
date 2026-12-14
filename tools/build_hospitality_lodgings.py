"""Regional bed and window meshes; original Blender source, fixed envelopes."""
from pathlib import Path
exec((Path(__file__).resolve().parent/'build_lebellia_environment.py').read_text().split('rows=[]\njobs=')[0])
OUT=ROOT/'art/hospitality_lodgings';OUT.mkdir(exist_ok=True)
styles={"woodland":(rose,ivory),"royal":(teal,gold),"sky":(blue,ivory),"marsh":(green,glass),"root":(plum,gold),"amber":(wood,gold),"glass":(teal,glass),"ember":(dark,rose),"star":(plum,blue)}
def bed(k):
    color,trim=styles[k]
    B((0,0,.25),(1.10,2.0,.50),wood)
    B((0,0,.52),(1.01,1.90,.14),ivory)
    # pillow at back (positive Blender Y maps to negative Godot Z).
    B((0,.72,.63),(.83,.38,.16),ivory)
    B((0,-.16,.61),(1.03,1.45,.12),color)
    for y in [-.78,.40]:
        B((0,y,.676),(1.04,.095,.024),trim)
    for x in [-.43,.43]:B((x,-.16,.676),(.055,1.43,.024),trim)
    for y in [-.56,-.14,.28]:
        B((0,y,.68),(.15,.15,.02),trim,(0,0,math.pi/4))
        B((0,y,.697),(.062,.062,.018),color,(0,0,math.pi/4))
    for x in [-.48,.48]:
        B((x,.91,.40),(.10,.12,.80),wood)
        S((x,.91,.82),(.067,.067,.06),trim)
    B((0,.91,.64),(.89,.12,.22),wood)
def window(k):
    color,trim={"wood":(wood,ivory),"arched":(teal,gold),"stone":(stone,blue)}[k]
    B((0,0,.40),(.91,.10,.80),color)
    B((0,-.06,.40),(.69,.025,.60),"c3d8cf" if k=="wood" else "a4c6d5")
    for x in [-.36,.36]:B((x,-.09,.40),(.09,.06,.70),trim)
    for z in [.07,.73]:B((0,-.09,z),(.79,.06,.08),trim)
    B((0,-.10,.40),(.055,.05,.60),color)
    B((0,-.10,.40),(.69,.05,.055),color)
    B((0,-.13,.02),(.95,.20,.075),wood)
    if k=="arched":
        for x in [-.23,0,.23]:B((x,-.09,.80),(.18,.055,.10),gold)
    elif k=="wood":
        for x in [-.44,.44]:B((x,-.07,.4),(.08,.08,.60),wood)
rows=[]
jobs=[("bed_"+k,lambda k=k:bed(k)) for k in styles]+[("window_"+k,lambda k=k:window(k)) for k in ["wood","arched","stone"]]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id))
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
