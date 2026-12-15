"""Original Cloudgrove cliff gardens; Blender one-surface vertex-color art.
Z up, -Y outward. All geometry is below the existing walkable surface.
Blender -b --factory-startup -t 2 -P tools/build_cloudfall_gardens.py -- REPO OUTPUT
"""
import sys
from pathlib import Path
REPO,DEST=map(Path,sys.argv[sys.argv.index("--")+1:])
kit=REPO/"tools/build_lebellia_environment.py"
__file__=str(kit)
kit_source=kit.read_text(encoding="utf8").split("rows=[]\njobs=")[0]
water_materials=['capital_71b6c5', 'capital_b3e0df', 'capital_579cae', 'capital_d6f0df']
kit_source=kit_source.replace("colors=mesh.color_attributes.new", "for layer in list(mesh.uv_layers):mesh.uv_layers.remove(layer)\n    flow_uv=mesh.uv_layers.new(name='FlowMask')\n    colors=mesh.color_attributes.new")
kit_source=kit_source.replace("for i in poly.loop_indices:colors.data[i].color=c","for i in poly.loop_indices:\n            colors.data[i].color=c\n            flow_uv.data[i].uv=(1.0 if any(mesh.materials[poly.material_index].name.startswith(name) for name in water_materials) else 0.0,0.0)")
exec(kit_source)
OUT=DEST;OUT.mkdir(parents=True,exist_ok=True)
def ribbon(points,widths,c):
    vs=[];faces=[]
    for (x,y,z),w in zip(points,widths):
        vs.extend([(x-w/2,y,z),(x+w/2,y,z)])
    for i in range(len(points)-1):faces.append((2*i,2*i+1,2*i+3,2*i+2))
    mesh=bpy.data.meshes.new("silk_water");mesh.from_pydata(vs,[],faces);mesh.update()
    o=bpy.data.objects.new("silk_water",mesh);bpy.context.collection.objects.link(o);mesh.materials.append(M(c))
def build(kind):
    # Carved rock lip, scalloped cliff, water ribbons and hanging root vines.
    for i,x in enumerate([-1.03,-.52,0,.52,1.03]):
        S((x,.02,-.44),(.53,.58,.39),['779398','96aaa7','617d87'][i%3])
    if kind!="garden":
        length=4.8 if kind=="cascade" else 3.0
        for i,(x,w,c) in enumerate([(-.57,.50,'71b6c5'),(-.14,.44,'b3e0df'),(.28,.48,'579cae'),(.60,.28,'d6f0df')]):
            pts=[(x,-.20,-.10),(x+.04,-.52,-.8),(x-.08,-.69,-length*.53),(x+.19,-.89,-length)]
            ribbon(pts,[w,w*1.04,w*.78,w*.19],c)
        for i in range(5 if kind=="cascade" else 3):
            S((-.72+i*.36,-.36,-.19),(.25,.21,.10),'e0efdf')
    for sign in [-1,1]:
        for i in range(3 if kind=="garden" else 2):
            x=sign*(.90+i*.19);y=-.28
            pts=[(x,y,-.12),(x+.13*sign,y-.13,-.78),(x-.15*sign,y-.29,-1.60),(x+.12*sign,y-.39,-2.25)]
            for a,b in zip(pts,pts[1:]):L(a,b,.055,.027,green)
            for k in range(6):
                zz=-.32-k*.30;xx=x+(.14 if k%2==0 else -.14)
                S((xx,y-.12-k*.05,zz),(.20,.075,.13),[leaf,'8cab62',green][k%3])
                if k%3==1:S((xx+sign*.10,y-.22-k*.05,zz),(.078,.068,.075),[rose,ivory,blue][i%3])
    if kind=="garden":
        # Ornamented suspension chains, additional pendant flowers and gold bands.
        for x in [-.72,.72]:
            for z in [-.25,-.42,-.59]:
                ring((x,-.47,z),.052,.012,gold,(math.pi/2,0,0))
            L((x,-.47,-.61),(x,-.47,-.84),.020,.012,gold)
            S((x,-.49,-.91),(.10,.10,.13),gold)
        for x in [-.55,0,.55]:
            C((x,-.18,-.34),.22,.30,.38,teal)
            C((x,-.18,-.14),.30,.30,.06,gold)
            for j in range(3):
                L((x,-.42,-.16),(x+(j-1)*.12,-.59,-.72),.034,.020,green)
                S((x+(j-1)*.14,-.60,-.73),(.13,.08,.12),[rose,ivory,blue][j])
rows=[]
for k in ["cascade","rill","garden"]:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    build(k);rows.append(export_prop("cloudfall_"+k))
(OUT/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print("CLOUDFALL_MODELS",rows,flush=True)
