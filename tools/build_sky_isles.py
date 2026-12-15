"""Original Cloudgrove scenic islands and bridge garden swags.
Blender -b -t 2 -P this.py -- REPO OUTPUT.
Scenic only: no terrain authority. Z up, -Y outward."""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
kit=REPO/"tools/build_lebellia_environment.py"
__file__=str(kit)
kit_source=kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0]
water_materials=['capital_75b5ca', 'capital_b6e0e2', 'capital_5ba4c1', 'capital_cde9e5']
kit_source=kit_source.replace("colors=mesh.color_attributes.new", "for layer in list(mesh.uv_layers):mesh.uv_layers.remove(layer)\n    flow_uv=mesh.uv_layers.new(name='FlowMask')\n    colors=mesh.color_attributes.new")
kit_source=kit_source.replace("for i in poly.loop_indices:colors.data[i].color=c","for i in poly.loop_indices:\n            colors.data[i].color=c\n            flow_uv.data[i].uv=(1.0 if any(mesh.materials[poly.material_index].name.startswith(name) for name in water_materials) else 0.0,0.0)")
exec(kit_source)
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
def cliff(rx,ry,depth):
    # Irregular continuous tapered cliff rings, rather than repeated rock spheres.
    verts=[];faces=[];sides=12
    for j,(z,r) in enumerate([(0.,.96),(-.35,1.),(-1.1,.85),(-depth*.62,.48),(-depth,.10)]):
        for i in range(sides):
            a=i*math.tau/sides;f=1+.08*math.sin(i*2.1+j*.8)
            verts.append((rx*r*f*math.cos(a)+.14*j,ry*r*f*math.sin(a),z+.07*math.sin(i*2.4)))
    for j in range(4):
        for i in range(sides):
            a=j*sides+i;b=j*sides+(i+1)%sides
            faces.append((a,a+sides,b+sides,b))
    faces.extend([tuple(range(sides)),tuple(reversed(range(4*sides,5*sides)))])
    mesh=bpy.data.meshes.new("sky_cliff");mesh.from_pydata(verts,[],faces);mesh.update()
    obj=bpy.data.objects.new("sky_cliff",mesh);bpy.context.collection.objects.link(obj)
    for col in ['799494','526c79','a3b3a7','5b854f']:mesh.materials.append(M(col))
    for poly in mesh.polygons:poly.material_index=3 if poly.index==48 else poly.index%3
def vine(x,y,length,c):
    pts=[(x,y,-.12),(x+.14,y-.13,-length*.35),(x-.11,y-.22,-length*.72),(x+.11,y-.35,-length)]
    for a,b in zip(pts,pts[1:]):L(a,b,.045,.02,green)
    for i in range(5):
        z=-.2-(length-.3)*i/5
        S((x+.14*(-1)**i,y-.12-i*.04,z),(.19,.09,.12),leaf)
        if i%2==0:S((x+.20*(-1)**i,y-.23-i*.04,z),(.075,.075,.07),c)
def island(kind):
    cliff(2.05,1.65,3.5 if kind!="shrine" else 4.2)
    for i in range(6):
        a=i*math.tau/6
        S((1.38*math.cos(a),1.0*math.sin(a),.08),(.70,.48,.22),[leaf,green,'93b477'][i%3])
    if kind=="garden":
        for x in [-1.0,0,1.0]:
            C((x,0,.23),.28,.38,.42,teal)
            C((x,0,.45),.36,.36,.07,gold)
            for j in range(5):
                a=j*math.tau/5;flower(x+.19*math.cos(a),.19*math.sin(a),.50,[rose,ivory,blue][j%3])
        for x in [-1.4,-.7,.7,1.4]:vine(x,-1.12,2.1,rose)
    elif kind=="shrine":
        C((0,0,.16),.95,1.12,.28,stone,12)
        for x in [-.65,.65]:
            L((x,.20,.30),(x,.20,1.67),.10,.075,ivory)
            C((x,.20,1.62),.15,.15,.12,gold)
        for a,b in zip([(-.65,.2,1.64),(-.40,.2,1.93),(0,.2,2.08),(.40,.2,1.93)], [(-.40,.2,1.93),(0,.2,2.08),(.40,.2,1.93),(.65,.2,1.64)]):L(a,b,.105,.085,ivory)
        C((0,.2,1.35),.13,.26,.38,gold)
        lantern(-1.1,-.4,.10);lantern(1.1,-.4,.10)
        for x in [-1.3,1.3]:vine(x,-.9,1.6,ivory)
    else:
        # Water veil with faceted blue-white ribbons and a small lower mist wreath.
        C((0,-.25,.09),.94,.94,.09,glass,14)
        for j in range(4):
            x=-.62+.39*j;length=4.4+.34*j
            pts=[(x,-1.08,-.04),(x+.05,-1.56,-.58),(x-.1,-1.87,-2.30),(x+.15,-2.10,-length)]
            for a,b in zip(pts,pts[1:]):L(a,b,.15 if j%2 else .20,.10,['75b5ca','b6e0e2','5ba4c1','cde9e5'][j])
        for j in range(5):
            S((-.65+j*.32,-2.10,-5.4),(.32,.25,.15),'d8e9e6')
        for x in [-1.45,1.45]:vine(x,-1.0,2.2,ivory)
def swag():
    # Under-deck ornament, anchored at local x +/-1.1; no rail collision.
    for x in [-1.1,1.1]:
        B((x,0,-.15),(.15,.24,.30),wood)
        C((x,0,-.32),.13,.10,.08,gold)
    pts=[(-1.1,0,-.20),(-.55,-.05,-.48),(0,-.08,-.60),(.55,-.05,-.48),(1.1,0,-.20)]
    for a,b in zip(pts,pts[1:]):L(a,b,.055,.055,wood)
    for x in [-.72,0,.72]:
        C((x,-.14,-.73),.18,.24,.28,teal)
        C((x,-.14,-.57),.23,.23,.05,gold)
        for j in range(3):flower(x+.12*(j-1),-.15,-.54,[rose,ivory,blue][j])
        vine(x,-.20,1.25,rose)
    lantern(0,-.36,-1.2)
rows=[]
for kind in ["garden","shrine","waterfall","swag"]:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    if kind=="swag":swag()
    else:island(kind)
    rows.append(export_prop("sky_"+kind))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("SKY_ISLES_COMPLETE",rows,flush=True)
