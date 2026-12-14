"""Original capital environment kit. Blender source, one vertex-colour mesh per prop.
Run with Blender -b --factory-startup -P tools/build_lebellia_environment.py.
Coordinates: Z up, -Y front. All workbenches use existing display footprints.
"""
import bpy, math, json, random
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'art/capital_environment';OUT.mkdir(exist_ok=True)
# Reuse the established scene geometry helpers, without executing its entrypoint.
exec((ROOT/'tools/build_art.py').read_text().split('def statue():')[0])
OUT=ROOT/'art/capital_environment';OUT.mkdir(exist_ok=True)
random.seed(2184)
def color(h):return tuple(int(h[i:i+2],16) for i in (0,2,4))
def M(h):return mat('capital_'+h,color(h))
wood='79553c'; dark='493b43'; ivory='dec6a0'; gold='d7ac56'; teal='427e80'; rose='a95070'; plum='77639a'; leaf='68964c'; green='476e48'; blue='588fb8'; glass='8cc9ba'; stone='a99a82'
def B(p,s,c,rot=(0,0,0)):return box(p,s,M(c),rot,bevel=.012)
def C(p,r1,r2,h,c,n=10,rot=(0,0,0)):return cone(p,r1,r2,h,M(c),n,rot,bevel=0)
def S(p,s,c):return ball(p,s,M(c),1)
def L(a,b,r1,r2,c):return limb(a,b,r1,r2,M(c),6)
def ring(p,r,t,c,rot=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=t,major_segments=16,minor_segments=5,location=p,rotation=rot)
    finish(bpy.context.object,M(c))
def cloth_panel(verts,c):
    mesh=bpy.data.meshes.new('cloth');mesh.from_pydata(verts,[],[(0,1,2,3)]);mesh.update()
    o=bpy.data.objects.new('cloth',mesh);bpy.context.collection.objects.link(o);o.data.materials.append(M(c))
    solid=o.modifiers.new('hem','SOLIDIFY');solid.thickness=.018
def desk(c=wood):
    for x in [-.44,.44]:
        B((x,0,.25),(.12,.48,.50),wood)
        B((x,0,.06),(.20,.56,.12),dark)
    B((0,0,.52),(1.16,.65,.13),c)
    B((0,-.33,.48),(1.18,.055,.08),gold)
    B((0,.24,.28),(.85,.08,.16),wood)
def book(x,y,z,c,angle=0):
    B((x,y,z),(.26,.31,.065),c,(0,0,angle));B((x,y-.015,z+.012),(.22,.29,.045),ivory,(0,0,angle))
    B((x-.105,y,z+.044),(.035,.31,.015),gold,(0,0,angle))
def pot(x,y,z,c=rose):
    C((x,y,z+.12),.115,.15,.24,c);ring((x,y,z+.24),.13,.018,gold)
def flower(x,y,z,c):
    L((x,y,z),(x,y,z+.29),.024,.014,green)
    for i in range(5):
        a=i*math.tau/5
        S((x+math.cos(a)*.057,y+math.sin(a)*.057,z+.30),(.057,.055,.03),c)
    S((x,y,z+.33),(.04,.04,.027),gold)
def crate(x,y,z,sz=.42):
    B((x,y,z+sz/2),(sz,sz*.85,sz),wood)
    for side in [-1,1]:
        B((x+side*sz*.35,y-sz*.43,z+sz*.50),(.055,.035,sz),gold)
    B((x,y,z+sz), (sz+.02,sz*.86,.045),ivory)
def basket(x,y,z,c=wood):
    C((x,y,z+.11),.16,.24,.22,c);ring((x,y,z+.22),.23,.024,gold)
    for j in range(6):
        a=j*math.tau/6;S((x+.12*math.cos(a),y+.12*math.sin(a),z+.24),(.073,.07,.07),[rose,gold,leaf][j%3])
def lantern(x,y,z):
    C((x,y,z+.03),.12,.12,.06,gold)
    B((x,y,z+.18),(.15,.15,.25),'f0cf84')
    for a in [-.09,.09]:
        for b in [-.09,.09]:L((x+a,y+b,z+.06),(x+a,y+b,z+.31),.014,.014,dark)
    C((x,y,z+.35),.15,.025,.11,teal)
def work(kind):
    if kind=='garden':
        for x in [-.38,.38]:
            C((x,0,.15),.23,.29,.30,stone);C((x,0,.31),.24,.24,.035,dark)
            for j in range(5):
                a=j*math.tau/5;flower(x+.12*math.cos(a),.12*math.sin(a),.32,[rose,ivory,plum][j%3])
        return
    if kind=='freight':
        crate(-.32,0,0,.54);crate(.33,0,0,.46);crate(-.32,0,.56,.34)
        return
    if kind=='story':
        for x in [-.42,.42]:
            B((x,0,.20),(.35,.45,.40),wood);B((x,0,.42),(.38,.48,.09),plum)
        lantern(0,0,.15);return
    desk({'seal':ivory,'books':plum,'produce':teal,'glass':wood,'tea':rose}.get(kind,wood))
    z=.59
    if kind=='seal':
        book(-.24,-.02,z+.04,rose,.08);C((.28,0,z+.10),.075,.06,.2,gold);S((.28,0,z+.22),(.09,.09,.09),teal)
        B((-.22,-.01,z+.10),(.12,.13,.018),ivory)
    elif kind=='books':
        for j,c in enumerate([rose,teal,plum]):book(-.32+j*.31,0,z+.04,c,(j-1)*.09)
        L((.35,-.13,z+.10),(.52,.12,z+.36),.016,.006,ivory)
    elif kind=='tools':
        for x in [-.36,-.08,.20]:
            L((x,-.19,z+.04),(x,.12,z+.07),.026,.026,dark);B((x,.15,z+.07),(.16,.12,.10),gold)
        S((.40,-.12,z+.08),(.08,.08,.08),blue)
    elif kind=='produce':
        for x in [-.35,.35]:basket(x,0,z)
        C((0,0,z+.04),.09,.09,.08,gold);L((0,0,z+.07),(0,0,z+.42),.022,.022,gold)
        L((-.15,0,z+.36),(.15,0,z+.36),.018,.018,gold)
    elif kind=='glass':
        for i,x in enumerate([-.35,0,.35]):
            C((x,0,z+.10),.11,.065,.20,[glass,blue,plum][i]);C((x,0,z+.24),.045,.045,.13,[glass,blue,plum][i]);ring((x,0,z+.31),.046,.013,gold)
    elif kind=='parcels':
        crate(-.31,0,z,.36);crate(.23,0,z,.32);B((.23,-.17,z+.32),(.12,.025,.08),rose)
    elif kind=='tea':
        S((0,0,z+.15),(.18,.16,.16),teal);C((0,0,z+.30),.11,.10,.04,gold)
        L((.12,0,z+.12),(.29,0,z+.26),.055,.032,teal);ring((-.17,0,z+.17),.1,.025,gold,(math.pi/2,0,0))
        for x in [-.39,.38]:C((x,0,z+.07),.065,.10,.14,ivory);ring((x,0,z+.14),.09,.013,gold)
    elif kind=='flags':
        for x,c in [(-.30,plum),(.30,teal)]:
            L((x,0,z),(x,0,z+.53),.018,.018,gold)
            cloth_panel([(x,0,z+.48),(x+.21,0,z+.48),(x+.18,0,z+.24),(x,0,z+.27)],c)
    elif kind=='survey':
        B((0,0,z+.025),(.88,.42,.035),ivory)
        for j in range(4):B((-.30+j*.19,0,z+.05),(.022,.35,.016),teal,(0,0,.13))
        C((.35,.12,z+.10),.07,.07,.15,gold);ring((.35,.12,z+.19),.065,.012,blue)
def stall():
    # Existing stall envelope 3.5 wide / 2.5 deep / 2.6 tall.
    for x in [-1.45,1.45]:
        for y in [-.82,.82]:
            L((x,y,0),(x,y,2.05),.085,.060,wood);C((x,y,.10),.13,.13,.20,stone)
    B((0,-.18,.80),(2.9,.95,.14),wood)
    for x in [-1.15,1.15]:B((x,-.18,.38),(.16,.78,.80),wood)
    for i in range(9):
        x=-1.65+i*.366
        for y0,y1,z0,z1 in [(-1.16,0,2.05,2.55),(0,1.16,2.55,2.05)]:
            cloth_panel([(x,y0,z0),(x+.365,y0,z0),(x+.365,y1,z1),(x,y1,z1)],teal if i%2 else ivory)
        B((x+.18,-1.17,1.96),(.33,.055,.16),teal if i%2 else ivory)
    L((-1.7,0,2.55),(1.7,0,2.55),.06,.06,gold)
    for x in [-.95,0,.95]:basket(x,-.20,.88)
    crate(-1.02,.45,0,.45);crate(.95,.40,0,.50)
    for x in [-1.42,1.42]:lantern(x,-.81,1.65)
def fountain():
    C((0,0,.13),1.58,1.65,.26,stone,16)
    C((0,0,.28),1.40,1.40,.04,blue,16);ring((0,0,.30),1.43,.08,gold)
    C((0,0,.51),.38,.48,.46,ivory)
    C((0,0,.78),.64,.25,.15,stone,12);ring((0,0,.87),.58,.035,gold)
    C((0,0,.96),.52,.52,.035,glass)
    C((0,0,1.18),.08,.15,.44,ivory);S((0,0,1.44),(.12,.12,.18),gold)
    for i in range(6):
        a=i*math.tau/6
        L((.07*math.cos(a),.07*math.sin(a),1.35),(.45*math.cos(a),.45*math.sin(a),.96),.018,.012,glass)
def planter():
    C((0,0,.13),.84,.93,.26,stone,12);C((0,0,.28),.77,.77,.04,dark,12);ring((0,0,.29),.82,.04,gold)
    for i in range(10):
        a=i*math.tau/10;r=.45 if i%2 else .60
        x,y=r*math.cos(a),r*math.sin(a)
        S((x,y,.39),(.20,.16,.14),leaf if i%2 else green);flower(x,y,.43,[rose,ivory,plum,gold][i%4])
def crowncrest():
    # Flat-backed facade ornament, all within facade elevation.
    B((0,0,.38),(1.1,.08,.65),dark)
    B((0,-.06,.38),(.96,.07,.52),teal)
    for x in [-.32,.32]:
        L((x,-.12,.21),(x,-.12,.54),.025,.025,gold)
    C((0,-.13,.33),.18,.12,.25,gold,10)
    ring((0,-.13,.47),.09,.023,gold,(math.pi/2,0,0))
    for x in [-.40,.40]:S((x,-.11,.57),(.06,.035,.06),gold)
def regional(kind):
    if kind=='observatory':
        C((0,0,.14),.75,.82,.28,stone);C((0,0,.62),.17,.27,.8,ivory)
        ring((0,0,1.05),.34,.045,gold,(math.pi/2,0,0))
        L((-.40,0,.90),(.43,0,1.73),.15,.20,teal);C((.43,0,1.73),.22,.20,.12,gold,12,(0,math.pi/4,0))
    elif kind=='watermill':
        B((0,.28,.86),(1.65,.52,1.7),stone)
        ring((0,-.10,1.02),.71,.07,wood,(math.pi/2,0,0))
        for i in range(8):
            a=i*math.tau/8
            L((0,-.13,1.02),(.65*math.cos(a),-.13,1.02+.65*math.sin(a)),.04,.04,gold)
        S((0,-.17,1.02),(.13,.08,.13),gold);B((0,-.55,.12),(1.9,.62,.24),blue)
    elif kind=='granary':
        for x in [-.48,.48]:
            crate(x,0,0,.72)
            for j in range(5):
                a=j*math.tau/5;L((x+.15*math.cos(a),.15*math.sin(a),.68),(x+.22*math.cos(a),.22*math.sin(a),1.32),.027,.038,gold)
        basket(0,-.58,0)
    elif kind=='survey':
        for x in [-.67,.67]:
            C((x,0,.77),.20,.29,1.54,stone);C((x,0,1.62),.31,.025,.16,gold)
        B((0,0,1.36),(1.8,.38,.16),wood);B((0,-.22,.86),(.76,.08,.65),teal)
        B((0,-.28,.86),(.60,.035,.46),ivory)
        for x in [-.16,0,.16]:B((x,-.31,.87),(.018,.02,.31),blue,(0,.2,0))
    elif kind=='sanctuary':
        for x in [-.58,.58]:
            C((x,0,.17),.41,.47,.34,stone)
            for j in range(7):
                a=j*math.tau/7;flower(x+.2*math.cos(a),.2*math.sin(a),.38,[rose,plum,ivory][j%3])
        lantern(0,.12,0)
    elif kind=='caravan':
        B((0,0,.62),(1.6,.82,.58),wood);B((0,0,.94),(1.7,.94,.1),gold)
        for x in [-.53,.53]:
            for y in [-.54,.54]:
                ring((x,y,.38),.34,.055,dark,(math.pi/2,0,0))
                for a in [0,math.pi/2]:L((x-.28*math.cos(a),y,.38-.28*math.sin(a)),(x+.28*math.cos(a),y,.38+.28*math.sin(a)),.035,.035,gold)
        crate(-.4,0,1,.38);basket(.38,0,1)
        L((-.4,-.5,.55),(-.4,-1.0,.25),.045,.045,wood);L((.4,-.5,.55),(.4,-1.0,.25),.045,.045,wood)
    elif kind=='scriptorium':
        for x in [-.5,.5]:
            B((x,0,.72),(.85,.52,1.44),wood)
            for z in [.28,.70,1.12]:
                B((x,-.06,z),(.78,.45,.055),gold)
                for j in range(4):B((x-.27+j*.17,-.13,z+.13),(.12,.28,.22),[rose,plum,teal,ivory][j])
    elif kind=='loom':
        for x in [-.72,.72]:
            B((x,0,.8),(.16,.55,1.6),wood)
        B((0,0,1.55),(1.65,.4,.13),gold);B((0,0,.42),(1.65,.40,.12),wood)
        for j in range(14):L((-.59+j*.09,-.1,.49),(-.59+j*.09,-.1,1.46),.015,.015,ivory)
        cloth_panel([(-.60,-.13,.52),(.60,-.13,.52),(.60,-.13,1.02),(-.60,-.13,1.02)],plum)
        for j in range(3):B((0,-.15,.6+j*.13),(1.2,.025,.035),gold)
    elif kind=='orchard':
        L((0,0,0),(.08,0,1.53),.19,.10,wood)
        for x,y,z in [(-.45,0,1.56),(.5,.10,1.62),(0,-.16,2.0)]:
            L((0,0,.95),(x,y,z),.07,.035,wood);S((x,y,z),(.58,.55,.52),leaf)
            for i in range(4):
                a=i*math.tau/4;S((x+.38*math.cos(a),y+.35*math.sin(a),z-.1),(.10,.10,.10),rose if i%2 else gold)
        basket(.62,-.34,0)
def export_prop(id):
    objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True);bpy.context.view_layer.objects.active=o
        for mod in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.join()
    obj=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    mesh=obj.data
    colors=mesh.color_attributes.new(name='Col',type='FLOAT_COLOR',domain='CORNER')
    for poly in mesh.polygons:
        c=mesh.materials[poly.material_index].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value[:]
        for i in poly.loop_indices:colors.data[i].color=c
    mesh.materials.clear();m=bpy.data.materials.new('CapitalEnvironmentVertex');m.use_nodes=True
    v=m.node_tree.nodes.new('ShaderNodeVertexColor');v.layer_name='Col';bs=m.node_tree.nodes['Principled BSDF'];bs.inputs['Roughness'].default_value=.9;m.node_tree.links.new(v.outputs['Color'],bs.inputs['Base Color'])
    mesh.materials.append(m)
    for poly in mesh.polygons:poly.material_index=0
    mesh.color_attributes.active_color=colors
    obj.name=id;mesh.calc_loop_triangles()
    bounds=[[round(min(v.co[i] for v in mesh.vertices),3),round(max(v.co[i] for v in mesh.vertices),3)] for i in range(3)]
    bpy.ops.export_scene.gltf(filepath=str(OUT/(id+'.glb')),export_format='GLB',use_selection=True,export_materials='EXPORT',export_yup=True)
    return {'id':id,'triangles':len(mesh.loop_triangles),'bounds_xyz':bounds,'bytes':(OUT/(id+'.glb')).stat().st_size}
rows=[]
jobs=[('ward_'+k,lambda k=k:work(k)) for k in ['seal','books','tools','produce','glass','garden','parcels','tea','flags','freight','survey','story']]
jobs += [('market_stall',stall),('plaza_fountain',fountain),('flower_planter',planter),('facade_crest',crowncrest)]
jobs += [('outer_'+k,lambda k=k:regional(k)) for k in ['observatory','watermill','granary','survey','sanctuary','caravan','scriptorium','loom','orchard']]
for id,fn in jobs:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    fn();rows.append(export_prop(id));print('ENV_PROP',rows[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
