"""Blender-authored, single-material vertex-colour 3D capital citizens.
Run: blender -b --factory-startup -P tools/build_capital_species_3d.py
No flat costume overlays. Existing species silhouettes, new tailored meshes.
"""
import bpy,sys,math,json
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import render_heroes as a
import render_owl_npcs as owl
import render_turtle_incumbents as turtle
import render_species_r1 as species
OUT=ROOT/'art/capital_species_3d';OUT.mkdir(exist_ok=True)
# name, anatomy, cloth, trim, occupation garment design
ROWS=[
('ilex','turtle','705143','e3bd7b','council'),('sapphira','owl','786096','e0c4ae','scribe'),
('tern','turtle','4a8780','d3c18a','artisan'),('anise','frog','ad6543','e3c887','merchant'),
('flint','frog','805f4b','e2a564','artisan'),('roselle','frog','78955a','efb8c3','garden'),
('swift','mouse','507a92','c9e1d7','courier'),('myrtle','frog','985a76','f3d3ae','merchant'),
('yarrow','owl','625783','e5ce9a','council'),('cask','mouse','84633e','d5b56c','courier'),
('rime','rat','526780','a6bdc4','watch'),('bramblette','frog','628360','e7c799','scribe'),
('lebellia_court','owl','916b52','efca85','council'),('lebellia_exchangehall','frog','b88b55','ead2a3','merchant'),
('lebellia_foundry','turtle','5f9294','e8bc78','artisan'),('lebellia_conservatory','frog','75975d','e2c2d0','garden'),
('lebellia_embassyhall','owl','8076a6','d9bcdd','council'),('lebellia_freighthall','frog','aa7846','edcb7b','courier'),
('lebellia_observatory','turtle','768ca8','d5e3e4','watch'),('lebellia_posthouse','frog','638a80','f0c999','courier'),
('service_gate','turtle','4d8290','e8c88e','courier'),
('service_guide','owl','446d74','e8c47a','council'),
('service_crown','turtle','845663','f0ca83','council'),
('service_archive','owl','68688c','e7cc9e','scribe'),
('service_guild','turtle','405e7d','bca56b','watch'),
('service_market','turtle','b17f45','f3d59b','merchant'),
('service_artisan','owl','5f7d87','ddb777','artisan'),
('service_garden','turtle','688658','ecc8b3','garden'),
('service_lodge','turtle','a17a66','e8cc8f','merchant'),
('service_embassy','frog','78618e','e2c597','council'),
('service_exchange','frog','82734a','e8c282','courier'),
('service_watch','frog','50677f','b4c7d7','watch'),
('service_commons','frog','698759','f1d19c','scribe')]
def rgb(h):return tuple(int(h[i:i+2],16) for i in (0,2,4))
def linear(c):
    x=c/255.;return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
def mat(rgb,glow=False):
    name='Capital_'+str(tuple(rgb))
    m=bpy.data.materials.get(name)
    if m:return m
    m=bpy.data.materials.new(name);m.diffuse_color=(*map(linear,rgb),1)
    return m
a.toon=mat
def frog():
    # Upright original frog anatomy, bare of old casting gear and oversized hats.
    rig,root,chest=species.new_rig()
    green=(100,163,72);cream=(222,222,151);dark=(55,91,52)
    species.limbs(rig,root,chest,green,green,green,toe=(157,193,95),sx=.18)
    species.torso(chest,green,cream)
    head=a.pivot(chest,(0,-.025,.4));rig['head']=head
    a.ball(head,(0,0,.22),(.48,.40,.31),green)
    a.ball(head,(0,-.18,.10),(.38,.29,.15),cream)
    for x in [-.24,.24]:
        a.ball(head,(x,-.07,.44),(.19,.18,.20),green)
        a.ball(head,(x,-.205,.45),(.135,.095,.14),(246,239,218))
        a.ball(head,(x,-.28,.45),(.082,.045,.106),(91,116,61))
        a.ball(head,(x,-.313,.45),(.048,.022,.080),(31,36,31))
        a.ball(head,(x-.018,-.331,.49),(.022,.012,.026),(255,255,243))
        a.ball(head,(x*1.4,-.32,.17),(.072,.03,.045),(196,127,105))
    species.smile(head,-.44,.13,.14)
    for x in [-.13,.13]:a.ball(head,(x,-.40,.245),(.018,.015,.015),dark)
    return rig
def clothes(rig,kind,cloth,trim,role):
    c=rig['torso'];h=rig['head'];leather=(104,72,49);linen=(235,220,187)
    dark=tuple(int(x*.68) for x in cloth)
    # New dimensional clothing, tailored around each existing anatomy.
    if kind in ('frog','mouse','rat'):
        a.cone(c,(0,0,.115),.345,.27,.35,cloth)
        a.cone(c,(0,0,-.06),.36,.345,.055,trim)
        a.cone(c,(0,0,.32),.29,.245,.09,dark)
    # Existing owl/turtle clothes retain the original shell and wing geometry.
    # A broad collar, belt, clasp, and occupation-specific accessories sit over them.
    z=.28 if kind in ('owl','turtle') else .16
    y=-.37 if kind in ('owl','turtle') else -.285
    a.box(c,(0,y,z),(.46,.06,.075),leather)
    a.ball(c,(0,y-.045,z),(.07,.035,.066),trim)
    for x in [-.10,.10]:a.ball(c,(x,y-.025,z+.12),(.034,.021,.034),trim)
    if role=='council':
        a.box(c,(.12,y-.015,z+.18),(.12,.07,.46),trim,(0,.10,-.23))
        a.ball(h,(0,.05,.52 if kind=='owl' else .66),(.20,.17,.10),cloth)
        a.ball(h,(0,-.04,.61 if kind=='owl' else .75),(.065,.05,.06),trim)
    elif role=='scribe':
        a.box(c,(.18,y-.04,z+.08),(.24,.11,.31),dark,(0,.10,-.12))
        a.box(c,(.18,y-.11,z+.08),(.20,.03,.26),linen,(0,.10,-.12))
        a.box(c,(.18,y-.14,z+.08),(.045,.025,.21),trim)
    elif role=='artisan':
        a.box(c,(0,y-.04,z+.04),(.39,.10,.40),leather)
        for x in [-.12,0,.12]:a.rod(c,(x,y-.10,z-.09),(x,y-.10,z+.13),.025,trim)
        a.ball(c,(.19,y-.10,z+.19),(.065,.037,.065),trim)
    elif role=='merchant':
        a.box(c,(-.17,y-.025,z+.13),(.105,.065,.30),trim,(0,.10,.25))
        a.ball(c,(.27,.11,.10),(.13,.12,.18),leather)
        a.ball(c,(.27,.11,.27),(.09,.10,.035),trim)
        a.ball(h,(0,.05,.65),(.34,.29,.09),dark)
        a.ball(h,(0,.05,.74),(.23,.22,.13),cloth)
    elif role=='garden':
        a.box(c,(0,y-.02,z+.065),(.33,.07,.34),linen)
        for x in [-.12,.12]:a.rod(c,(x,y-.03,z+.16),(x,-.12,z+.32),.033,cloth)
        a.ball(h,(0,.03,.65),(.37,.31,.055),trim)
        a.ball(h,(0,.04,.72),(.23,.20,.12),dark)
        a.ball(h,(.24,-.02,.74),(.08,.04,.07),(222,152,160))
    elif role=='courier':
        a.box(c,(-.13,y-.04,z+.14),(.09,.06,.37),trim,(0,.10,.30))
        a.box(c,(.29,.06,z),(.22,.19,.26),leather)
        a.box(c,(.29,-.045,z+.04),(.17,.04,.07),trim)
    elif role=='watch':
        for x in [-.29,.29]:a.ball(c,(x,0,.43),(.16,.15,.11),trim)
        a.box(c,(0,y-.025,z+.19),(.22,.08,.23),dark)
        a.ball(c,(0,y-.075,z+.19),(.075,.03,.08),trim)
        a.rod(c,(.43,.02,-.10),(.43,.02,1.02),.031,leather)
        a.cone(c,(.43,.02,1.11),.095,.016,.24,trim)
def build(name,kind,cloth,trim,role):
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    cloth,trim=rgb(cloth),rgb(trim)
    if kind=='owl':
        # Apply authored palette to actual robe / wing geometry, no texture painting.
        key='archivist' if role in ('scribe','council') else 'wayfinder'
        old=owl.PALETTES[key].copy();owl.PALETTES[key].update(robe=cloth,trim=trim)
        rig=owl.build(key);owl.PALETTES[key]=old
    elif kind=='turtle':
        key='hesh_candidate' if role in ('watch','council') else 'orra_candidate'
        old=turtle.P[key].copy();turtle.P[key].update(robe=cloth,trim=trim)
        rig=turtle.build(key);turtle.P[key]=old
    elif kind=='frog':rig=frog()
    else:
        # Rat anatomy derives from the mouse rig but has a longer snout and darker fur.
        rig=species.mouse(False)
        if kind=='rat':
            head=rig['head'];a.ball(head,(0,-.32,.16),(.19,.21,.12),(137,123,128))
            a.ball(head,(0,-.52,.20),(.055,.045,.045),(79,58,64))
    clothes(rig,kind,cloth,trim,role)
    bpy.context.view_layer.update()
    # Exclude alternate eyelid poses. Bake transforms and all material hues into one mesh.
    meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.hide_render]
    bpy.ops.object.select_all(action='DESELECT')
    for obj in meshes:
        obj.select_set(True)
        world=obj.matrix_world.copy();obj.parent=None;obj.matrix_world=world
    bpy.context.view_layer.objects.active=meshes[0]
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    bpy.ops.object.join();obj=bpy.context.object;obj.name='Citizen_'+name
    mesh=obj.data
    colors=mesh.color_attributes.new(name='Col',type='FLOAT_COLOR',domain='CORNER')
    for poly in mesh.polygons:
        color=mesh.materials[poly.material_index].diffuse_color[:]
        for i in poly.loop_indices:colors.data[i].color=color
        poly.use_smooth=len(poly.vertices)>3 or len(mesh.vertices)>8
    mesh.materials.clear();m=bpy.data.materials.get('CapitalVertexLit') or bpy.data.materials.new('CapitalVertexLit')
    m.use_nodes=True;nodes=m.node_tree.nodes;bs=nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=.77
    v=nodes.get('Capital colour') or nodes.new('ShaderNodeVertexColor');v.name='Capital colour';v.layer_name='Col'
    m.node_tree.links.new(v.outputs['Color'],bs.inputs['Base Color']);mesh.materials.append(m)
    for poly in mesh.polygons:poly.material_index=0
    mesh.color_attributes.active_color=colors
    zmin=min(v.co.z for v in mesh.vertices);zmax=max(v.co.z for v in mesh.vertices)
    factor=1.55/(zmax-zmin)
    for v in mesh.vertices:v.co=Vector((v.co.x*factor,v.co.y*factor,(v.co.z-zmin)*factor))
    # One surface, bounded geometry. Preserve vertex colours.
    mod=obj.modifiers.new('Mobile mesh budget','DECIMATE');mod.ratio=min(1.,6500/max(1,len(mesh.polygons)*2))
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT',export_normals=True)
    obj.data.calc_loop_triangles()
    return dict(id=name,species=kind,role=role,triangles=len(obj.data.loop_triangles),bytes=(OUT/(name+'.glb')).stat().st_size)
selected=set(sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else set()
results=[]
previous={r['id']:r for r in json.loads((OUT/'manifest.json').read_text())} if selected and (OUT/'manifest.json').exists() else {}
for row in ROWS:
    if selected and row[0] not in selected and row[0] in previous:
        results.append(previous[row[0]])
        continue
    results.append(build(*row));print('CAPITAL_MODEL',results[-1],flush=True)
(OUT/'manifest.json').write_text(json.dumps(results,indent=2)+'\n')
