"""Living World additive environment kits, using existing Bellroot GLB helpers.
Every kit is standalone dressing with a common origin; no gameplay collision.
Blender -b --factory-startup -P tools/build_living_world_props.py -- output
"""
import bpy, sys, math
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import types
a=types.ModuleType('bellroot_prop_helpers')
a.__file__=str(Path(__file__).with_name('build_art.py'))
exec(Path(a.__file__).read_text(encoding='utf-8').split('def statue():',1)[0],a.__dict__)
from mathutils import Vector
OUT=Path(sys.argv[sys.argv.index("--")+1]).resolve()
OUT.mkdir(parents=True,exist_ok=True)
def m(name,rgb,glow=0):return a.mat(name,rgb,.85,glow)
def box(p,s,m,rot=(0,0,0),bevel=.015):
    return a.box(p,s,m,rot,min(bevel,min(s)*.12))
def cone(p,r1,r2,h,m,sides=8,rot=(0,0,0)):
    return a.cone(p,r1,r2,h,m,sides,rot,bevel=0)
def garden(stage):
    stone=m("garden_stone",(150,135,112)); soil=m("soil",(105,68,45)); wood=m("oak",(129,82,49))
    leaf=m("leaf",(91,155,81)); bud=m("bud",(242,188,124))
    # Two shallow beds leave a central clear path, entire set fits 2.8 x 1.5.
    for x in (-.90,.90):
        box((x,0,.08),(.90,1.32,.16),soil)
        for y in (-.68,.68):box((x,y,.16),(1.04,.14,.22),stone)
        for s in (-1,1):box((x+s*.48,0,.16),(.14,1.24,.22),stone)
        for i in range(3):
            y=(i-1)*.38
            a.limb((x,y,.14),(x,y,.35),.026,.018,leaf)
            for s in (-1,1):a.ball((x+s*.075,y,.30),(.12,.065,.04),leaf,1)
            a.ball((x,y,.40),(.066,.066,.060),bud,1)
    if stage>=2:
        glow=m("warm_light",(255,202,105),2.0);gold=m("brass",(205,159,68))
        for x in (-1.33,1.33):
            a.limb((x,.65,0),(x,.65,1.65),.062,.042,wood)
            box((x,.65,.11),(.28,.28,.22),stone)
            a.limb((x,.65,1.65),(x,.39,1.65),.040,.032,wood)
            box((x,.39,1.33),(.22,.22,.30),glow)
            cone((x,.39,1.55),.19,.03,.16,gold,6)
            box((x,.39,1.14),(.28,.28,.07),gold)
            for dx in (-.118,.118):
                for dy in (-.118,.118):box((x+dx,.39+dy,1.33),(.024,.024,.36),gold,bevel=0)
    if stage>=3:
        red=m("ribbon_coral",(181,86,95));teal=m("ribbon_teal",(75,150,149));cream=m("ribbon_cream",(239,217,160))
        for x in (-1.33,1.33):a.limb((x,.65,1.65),(x,.65,1.94),.042,.035,wood)
        pts=[(-1.33,.65,1.94),(-.66,.65,1.79),(0,.65,1.73),(.66,.65,1.79),(1.33,.65,1.94)]
        for q,w in zip(pts,pts[1:]):a.limb(q,w,.014,.014,wood)
        for i,x in enumerate((-1.02,-.68,-.34,0,.34,.68,1.02)):
            z=1.73+.16*abs(x)/1.33
            cone((x,.65,z-.10),0,.115,.22,(red,cream,teal)[i%3],3,(0,0,math.pi/2))
        # small harvest basket beside each bed.
        for x in (-1.38,1.38):
            cone((x,-.39,.14),.13,.18,.28,wood,8)
            for i in range(3):a.ball((x+(i-1)*.085,-.39,.31),(.071,.071,.074),bud,1)
def caravan():
    wood=m("cart_wood",(138,88,49));iron=m("wheel_iron",(71,62,64));cloth=m("cloth",(81,145,145));cream=m("cream",(234,219,173))
    box((0,0,.55),(1.22,1.72,.17),wood)
    for x in (-.65,.65):
        for y in (-.56,.56):
            cone((x,y,.36),.36,.36,.11,iron,12,(0,math.pi/2,0))
            cone((x*1.03,y,.36),.26,.26,.13,wood,12,(0,math.pi/2,0))
            cone((x*1.14,y,.36),.075,.075,.14,iron,8,(0,math.pi/2,0))
        for y in (-.76,.76):a.limb((x,y,.60),(x,y,1.70),.037,.032,wood)
    for i in range(6):
        x=-.55+i*.22
        box((x,0,1.68+.22*(1-(x/.65)**2)),(.235,1.76,.055),cloth if i%2==0 else cream,(0,x*.43,0))
    for x in (-.36,.36):
        box((x,.30,.87),(.44,.62,.48),wood)
        box((x,.30,1.13),(.48,.65,.09),cream)
    for x in (-.4,.4):a.limb((x,-.80,.60),(x,-1.45,.45),.045,.035,wood)
def season(i):
    colors=[((110,177,101),(242,191,191)),((83,162,160),(241,220,133)),((177,105,61),(249,185,85)),((110,146,183),(225,230,221))]
    base,light=colors[i];wood=m("wood",(123,83,52));fabric=m("fabric",base);trim=m("trim",light)
    for x in (-.78,.78):
        a.limb((x,0,0),(x,0,1.5),.047,.035,wood)
        cone((x,0,1.59),.13,.025,.16,trim,6)
        box((x,0,.075),(.24,.24,.15),wood)
    a.limb((-.78,0,1.5),(.78,0,1.5),.027,.027,wood)
    for j in range(5):
        x=(j-2)*.28
        box((x,0,1.26),(.20,.035,.43),fabric,bevel=.01)
        cone((x,0,1.00),0,.105,.14,trim,3,(0,0,math.pi/2))
        a.ball((x,-.025,1.33),(.065,.023,.065),trim,1)
def secret(i):
    stone=m("ancient",(131,138,122));moss=m("moss",(88,141,74));gold=m("relic",(208,162,71));glow=m("rune",(151,219,184),.8)
    cone((0,0,.14),.52,.47,.28,stone,8)
    if i==0:
        a.limb((-.40,0,.23),(-.40,0,1.0),.07,.055,moss)
        a.limb((.40,0,.23),(.40,0,1.0),.07,.055,moss)
        a.limb((-.40,0,1.0),(.40,0,1.0),.07,.07,moss)
        cone((0,0,.77),.24,.13,.34,gold,12)
        a.ball((0,0,.57),(.073,.073,.074),glow,1)
    elif i==1:
        box((0,0,.60),(.70,.20,.88),stone,(.20,0,0))
        for y in (.45,.67,.88):box((0,-.115,y),(.38,.025,.045),gold,bevel=0)
        a.ball((0,-.12,1.0),(.13,.06,.13),glow,1)
    else:
        for j in range(5):
            t=j*math.tau/5
            a.limb((.40*math.cos(t),.40*math.sin(t),.2),(.28*math.cos(t),.28*math.sin(t),.72),.075,.05,stone)
        a.ball((0,0,.53),(.22,.22,.15),glow,2)
def export(name,fn):
    bpy.ops.wm.read_factory_settings(use_empty=True);fn()
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    for o in meshes:
        assert len(o.data.polygons)>0
        assert all(s>0 for s in o.scale)
        assert all(math.isfinite(x) for v in o.data.vertices for x in v.co)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format="GLB",export_apply=True)
    print("LW_PROP_PASS",name,len(meshes),flush=True)
for i in range(1,4):export("resting_garden_stage_"+str(i),lambda i=i:garden(i))
export("windwright_caravan",caravan)
for i,n in enumerate(("seedwake","highbough","harvestsong","stillwater")):export("season_"+n,lambda i=i:season(i))
for i,n in enumerate(("hidden_garden_bell","sky_archive_marker","fen_listening_shrine")):export(n,lambda i=i:secret(i))
