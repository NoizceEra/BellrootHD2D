"""Storm Crown story kit. Procedural low-poly GLBs, primitives only.

Run: blender --background --factory-startup --python tools/build_stormcrown_story.py -- [--sheet /abs/sheet.png]
Writes art/models/stormcrown_story/ (+MANIFEST.json).
Z up, -Y faces game camera, pivot base centre, metres, one mesh + ONE vertex-colour material.
Lore: Storm Crown thunderstorm, sights that can't be real, Thunder Toll guardian shrine,
Cog's cog marker / observatory dish, lightning rods, storm bells, charged stone.
Cozy storybook, never grim; no asset answers what the sights are or settles a mystery.
"""
import bpy, bmesh, math, json, sys, random
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sheet_path = None
if "--sheet" in args:
    i = args.index("--sheet"); sheet_path = Path(args[i + 1])
TRI_BUDGET = 1500
random.seed(4177)
PAL = dict(slate='5d6b7f', slate2='77869a', darkslate='36404f', pale='aeb9c6',
           gold='ffe35a', copper='b87333', brass='c9a86a', violet='8a5cf6',
           violet2='b18cff', cream='efe6d0', wood='6b4a30', darkwood='4c3524',
           rain='6fa8c8', moss='5d8a6a', cloud='dfe6ee')

def lin(h):
    c = PAL.get(h, h)
    return tuple(((int(c[i:i+2], 16)/255) ** 2.2) for i in (0, 2, 4)) + (1.0,)

def paint(o, c):
    me = o.data
    attr = me.color_attributes.get('Col') or me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    col = lin(c)
    for d in attr.data: d.color = col
    return o

def B(p, s, c, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p, rotation=rot)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def C(p, r1, r2, h, c, n=8, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r1, radius2=r2, depth=h, location=p, rotation=rot)
    return paint(bpy.context.object, c)

def S(p, s, c, detail=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=p)
    o = bpy.context.object; o.scale = s
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return paint(o, c)

def L(a, b, r1, r2, c, n=6):
    a, b = Vector(a), Vector(b); d = b - a
    o = C((a+b)/2, r1, r2, d.length, c, n)
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    return o

def ring(p, r, t, c, rot=(0, 0, 0), maj=12, mnr=4):
    bpy.ops.mesh.primitive_torus_add(location=p, rotation=rot, major_radius=r, minor_radius=t,
                                     major_segments=maj, minor_segments=mnr)
    return paint(bpy.context.object, c)

def poly(verts, c, thick=0.0):
    me = bpy.data.meshes.new('poly'); o = bpy.data.objects.new('poly', me)
    bpy.context.collection.objects.link(o)
    n = len(verts)
    me.from_pydata([tuple(v) for v in verts] + ([(v[0], v[1]+thick, v[2]) for v in verts] if thick else []),
                   [], [tuple(range(n))] + ([tuple(range(2*n-1, n-1, -1))] if thick else []) +
                   ([(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)] if thick else []))
    me.update()
    if not thick:
        bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        vs = [v.co.copy() for v in bm.faces[0].verts]
        nv = [bm.verts.new(v) for v in reversed(vs)]; bm.faces.new(nv)
        bm.to_mesh(me); bm.free()
    return paint(o, c)

def rnd(a, b): return random.uniform(a, b)

def bell(cx, cy, top, r, h, col='brass'):
    C((cx, cy, top-h*0.18), r*0.45, r*0.3, h*0.36, col, 8)
    C((cx, cy, top-h*0.62), r, r*0.45, h*0.62, col, 10)
    ring((cx, cy, top-h*0.93), r*0.98, r*0.1, col, maj=10, mnr=3)
    S((cx, cy, top-h*1.02), (r*0.24,)*3, 'darkslate')

def bolt(cx, cy, top, s=1.0, col='gold'):
    # flat storybook lightning bolt, thick so it reads from the game camera
    pts = [(0.10, 0), (-0.16, -0.42), (-0.02, -0.42), (-0.14, -0.85),
           (0.20, -0.34), (0.05, -0.34), (0.24, 0)]
    poly([(cx+x*s, cy, top+z*s) for x, z in pts], col, thick=0.05*s)

def crystal(x, y, z, h, r, col='violet', tilt=0.0):
    C((x, y, z+h/2), r, r*0.55, h*0.7, col, 6, (tilt, tilt*0.6, 0))
    C((x+tilt*h*0.4, y, z+h*0.85), r*0.55, 0.005, h*0.35, 'violet2', 6, (tilt, tilt*0.6, 0))

# ---------------- Storm Crown ----------------
def thunder_toll_shrine():
    C((0, 0, .12), .95, .8, .24, 'darkslate', 8); C((0, 0, .33), .7, .58, .18, 'slate', 8)
    for x in (-0.62, 0.62):
        C((x, .08, 1.35), .17, .13, 1.9, 'slate2', 8)
        B((x, .08, 2.36), (.42, .42, .14), 'darkslate')
        L((x, .08, 2.43), (x, .08, 2.95), .028, .006, 'copper', 6)  # roof lightning rods
        S((x, .08, 2.78), (.055,)*3, 'gold')
    B((0, .08, 2.55), (1.85, .5, .2), 'slate')
    C((0, .08, 2.82), .55, .08, .36, 'darkslate', 4, (0, 0, math.pi/4))  # little cap roof
    bell(0, 0, 2.45, .44, .82, 'brass')  # the Thunder Toll's bell, waiting, not rung for you
    bolt(0.0, -0.5, 1.55, 0.62)  # gold bolt plaque on the shrine step
    for x in (-0.8, 0.8):
        crystal(x, -0.42, .22, .42, .09)
        S((x*1.05, .35, .1), (.17, .14, .1), 'moss')
    for i in range(5):  # rain beads on the step
        S((rnd(-.5, .5), -.68, .1), (.045, .045, .06), 'rain')

def storm_bell_post():
    C((0, 0, .1), .34, .27, .2, 'darkslate', 8)
    L((0, 0, .12), (0, 0, 2.25), .065, .05, 'darkwood', 7)
    L((-0.72, 0, 2.12), (0.72, 0, 2.12), .04, .04, 'wood', 6)
    B((0, -.16, 2.44), (1.1, .42, .08), 'slate', (0.55, 0, 0)); B((0, .16, 2.44), (1.1, .42, .08), 'darkslate', (-0.55, 0, 0))  # pitched rain cap
    L((0, 0, 2.25), (0, 0, 2.72), .022, .005, 'copper', 6); S((0, 0, 2.6), (.05,)*3, 'gold')
    for x, r, h in ((-0.52, .17, .34), (0, .22, .44), (0.52, .17, .34)):
        bell(x, -0.04, 2.1, r, h, 'brass' if x else 'copper')
    bolt(0.0, -0.12, 1.28, 0.5)
    S((-0.4, -0.32, .08), (.16, .13, .08), 'moss'); S((0.42, .3, .07), (.15, .12, .07), 'slate2')

def lightning_rod_cluster():
    C((0, 0, .14), .85, .68, .28, 'darkslate', 8); C((0.1, .1, .36), .55, .44, .18, 'slate', 8)
    rods = [(-0.48, .18, 2.15), (0.05, -0.12, 2.85), (0.52, .22, 1.75)]
    for x, y, top in rods:
        L((x, y, .3), (x, y, top), .035, .02, 'copper', 6)
        C((x, y, top+.16), .05, .004, .34, 'copper', 6)
        S((x, y, top-.08), (.075,)*3, 'gold', 1)
        ring((x, y, .62), .11, .025, 'brass', maj=8, mnr=3)
    # friendly gold arcs hopping between tips (charged, not dangerous-looking)
    for a, b in (((-0.48, .18, 2.3), (-0.2, 0, 2.62)), ((-0.2, 0, 2.62), (0.05, -.12, 3.0)),
                 ((0.05, -.12, 3.0), (0.3, .05, 2.35)), ((0.3, .05, 2.35), (0.52, .22, 1.9))):
        L(a, b, .016, .016, 'gold', 4)
    crystal(-0.62, -0.45, .2, .4, .09); crystal(0.68, -0.38, .18, .3, .07)
    S((0.75, .42, .09), (.18, .14, .09), 'moss')

def charged_stone():
    S((0, 0, .56), (.72, .6, .55), 'slate', 1)
    S((-0.5, .25, .33), (.38, .32, .32), 'darkslate', 1)
    S((0.52, .2, .29), (.34, .3, .28), 'slate2', 1)
    crystal(-0.18, -0.12, .82, .72, .15); crystal(0.3, .08, .72, .52, .11, tilt=0.22)
    crystal(-0.55, -0.3, .42, .38, .08, tilt=-0.25)
    # gold charge veins crawling over the front face
    for a, b in (((-0.45, -.52, .75), (-0.15, -.58, .5)), ((-0.15, -.58, .5), (0.12, -.55, .68)),
                 ((0.12, -.55, .68), (0.42, -.48, .42)), ((-0.15, -.58, .5), (-0.05, -.6, .18))):
        L(a, b, .022, .016, 'gold', 4)
    for x, y in ((-0.85, -0.45), (0.85, -0.4), (0.2, -0.72)):
        S((x, y, .09), (.15, .12, .09), 'slate2')
        S((x, y-.05, .18), (.04,)*3, 'violet2')

def cog_marker():
    # Cog's trail marker: a brass cog on a slate plinth, bolt at its heart
    C((0, 0, .14), .62, .5, .28, 'darkslate', 8)
    B((0, .12, .62), (.34, .3, .72), 'slate')
    cz, cy = 1.42, -0.08
    C((0, cy, cz), .56, .56, .16, 'brass', 14, (math.pi/2, 0, 0))
    for i in range(10):  # cog teeth
        a = i*math.tau/10
        B((0.64*math.cos(a), cy, cz+0.64*math.sin(a)), (.2, .15, .2), 'copper', (0, -a, 0))
    C((0, cy-.1, cz), .34, .34, .06, 'darkslate', 12, (math.pi/2, 0, 0))
    bolt(0.0, cy-.17, cz+.3, 0.62)
    S((0, cy-.18, cz), (.07, .04, .07), 'gold')
    crystal(-0.62, -0.42, .12, .34, .08); S((0.66, -0.35, .08), (.16, .13, .08), 'moss')

def observatory_dish_small():
    C((0, 0, .09), .42, .34, .18, 'darkslate', 8)
    for i in range(3):
        a = i*math.tau/3 + 0.5
        L((.5*math.cos(a), .5*math.sin(a), .02), (0, 0, .95), .04, .032, 'copper', 6)
    C((0, 0, 1.02), .2, .16, .24, 'brass', 8)  # mount drum
    # dish tilted up toward the impossible sky, open face to camera
    C((0, -0.12, 1.62), .88, .18, .42, 'pale', 14, (math.radians(40), 0, 0))
    C((0, -0.2, 1.68), .72, .14, .36, 'cloud', 14, (math.radians(40), 0, 0))
    ring((0, -0.34, 1.84), .8, .035, 'copper', rot=(math.radians(40), 0, 0), maj=16, mnr=4)
    L((0, -0.18, 1.66), (0, -0.62, 2.05), .025, .02, 'copper', 5)  # feed arm
    S((0, -0.66, 2.1), (.11, .11, .11), 'gold', 1)
    bolt(0.42, -0.52, .95, 0.42)
    S((-0.55, -0.42, .08), (.16, .13, .08), 'moss'); crystal(0.58, .3, .1, .3, .07)

def storm_cairn():
    layers = [(.62, .26, 'darkslate'), (.5, .62, 'slate'), (.4, .94, 'slate2'),
              (.3, 1.2, 'slate'), (.21, 1.42, 'darkslate')]
    for i, (r, z, col) in enumerate(layers):
        S((0.05*math.sin(i*2.1), 0.04*math.cos(i*1.7), z), (r, r*.85, .2), col, 1)
    ring((0, 0, .94), .42, .035, 'copper', maj=12, mnr=4)  # copper band, traveller's mark
    bell(0.34, -0.3, 1.28, .13, .26, 'brass')  # little storm bell hung on the cairn
    L((0, 0, 1.55), (0, 0, 2.02), .024, .005, 'copper', 6); S((0, 0, 1.9), (.055,)*3, 'gold')
    bolt(-0.12, -0.5, .72, 0.5)
    crystal(-0.58, -0.38, .1, .34, .08); S((0.62, .32, .08), (.17, .13, .08), 'moss')

def wind_vane_post():
    C((0, 0, .1), .32, .26, .2, 'darkslate', 8)
    L((0, 0, .12), (0, 0, 2.3), .06, .045, 'darkwood', 7)
    for a in (0, math.pi/2):  # cardinal cross
        L((-.42*math.cos(a), -.42*math.sin(a), 1.78), (.42*math.cos(a), .42*math.sin(a), 1.78), .025, .025, 'copper', 5)
        for sx in (-1, 1):
            S((sx*.46*math.cos(a), sx*.46*math.sin(a), 1.78), (.055,)*3, 'brass')
    L((-0.72, 0, 2.34), (0.72, 0, 2.34), .028, .028, 'copper', 5)  # arrow shaft
    C((0.86, 0, 2.34), .13, .005, .3, 'gold', 4, (0, math.pi/2, 0))  # arrow head
    poly([(-0.72, 0, 2.34), (-1.02, 0, 2.56), (-0.94, 0, 2.34), (-1.02, 0, 2.12)], 'violet', thick=0.04)  # tail fin
    # plump storybook storm-bird riding the vane
    S((0, 0, 2.6), (.3, .21, .24), 'violet2', 1)
    S((0.3, 0, 2.78), (.16, .14, .16), 'cloud', 1)
    C((0.5, 0, 2.76), .05, .005, .18, 'gold', 5, (0, math.pi/2, 0))
    poly([(-0.22, 0, 2.64), (-0.56, 0, 2.92), (-0.46, 0, 2.5)], 'violet', thick=0.04)
    S((0.34, -0.13, 2.82), (.035, .02, .035), 'darkslate')
    bolt(0.0, -0.1, 1.3, 0.5)
    S((-0.42, -0.3, .08), (.16, .13, .08), 'moss')

def rain_chain_barrel():
    # gutter arm, copper rain chain of links, barrel catching the storm politely
    L((-0.62, .18, 0), (-0.62, .18, 2.1), .055, .045, 'darkwood', 7)
    L((-0.62, .18, 2.05), (0.28, .05, 2.18), .04, .035, 'wood', 6)
    B((-0.15, .1, 2.26), (1.05, .3, .14), 'copper', (0, 0.1, 0))  # gutter trough
    for i in range(7):  # chain links, alternating twist
        z = 2.02 - i*0.17
        ring((0.28, .05, z), .1, .028, 'copper', rot=(0, math.pi/2 if i % 2 else 0, 0), maj=8, mnr=3)
    C((0.28, .05, .48), .46, .4, .96, 'wood', 12)  # barrel
    for z in (.18, .5, .82):
        ring((0.28, .05, z), .465, .032, 'darkslate', maj=14, mnr=4)
    C((0.28, .05, .98), .4, .4, .05, 'rain', 12)  # rainwater surface
    ring((0.28, .05, 1.0), .2, .018, 'cloud', maj=12, mnr=3)  # ripple
    S((0.28, .05, 1.06), (.04, .04, .06), 'rain')
    C((0.28, -0.62, .035), .42, .38, .06, 'rain', 10)  # puddle
    bolt(-0.62, 0.08, 1.45, 0.5)
    S((-0.85, -0.35, .08), (.16, .13, .08), 'moss')

def sky_anchor_rock():
    # a rock the sky seems to be holding onto; nobody explains the floating shards
    S((0, 0, .79), (.68, .58, .78), 'slate', 1)
    S((-0.52, .22, .37), (.36, .3, .36), 'darkslate', 1)
    S((0.55, .18, .31), (.32, .28, .3), 'slate2', 1)
    C((0.08, .05, 1.72), .3, .02, .62, 'slate2', 7, (0.12, -0.1, 0))  # spire tip
    ring((0, -0.56, 1.02), .3, .055, 'copper', rot=(math.pi/2, 0, 0), maj=14, mnr=5)  # anchor ring
    for i in range(4):  # chain climbing off the ring, then simply stopping
        ring((0.1+i*0.16, -0.52, 1.34+i*0.2), .09, .026, 'brass',
             rot=(math.pi/2, 0, 0.5 if i % 2 else -0.5), maj=8, mnr=3)
    crystal(-0.42, -0.38, .55, .46, .1, tilt=-0.2)
    bolt(0.34, -0.6, .68, 0.5)
    for x, y, z, r in ((-0.85, -0.2, 1.55, .14), (0.92, .1, 1.9, .11), (-0.6, .3, 2.25, .09)):
        S((x, y, z), (r, r*.85, r*1.25), 'slate2', 0)  # shards that can't be real
        S((x, y-.1, z-r), (.035,)*3, 'gold')
    S((-0.8, -0.5, .08), (.17, .13, .08), 'moss'); S((0.85, -0.42, .07), (.15, .12, .07), 'moss')

PROPS = [('thunder_toll_shrine', thunder_toll_shrine, 'Thunder Toll guardian shrine: brass bell, roof rods, gold bolt plaque'),
         ('storm_bell_post', storm_bell_post, 'Storm bell post: three bells under a rain cap, copper rod'),
         ('lightning_rod_cluster', lightning_rod_cluster, 'Copper lightning rods with friendly gold arcs between tips'),
         ('charged_stone', charged_stone, 'Charged stone: violet crystals and gold charge veins on slate'),
         ('cog_marker', cog_marker, "Cog's brass cog trail marker with a gold bolt at its heart"),
         ('observatory_dish_small', observatory_dish_small, 'Small observatory dish tilted at the impossible sky, gold feed orb'),
         ('storm_cairn', storm_cairn, 'Storm cairn with copper band, little bell and rod tip'),
         ('wind_vane_post', wind_vane_post, 'Wind vane post with cardinal cross and a plump storm-bird'),
         ('rain_chain_barrel', rain_chain_barrel, 'Copper rain chain dripping into a banded barrel and puddle'),
         ('sky_anchor_rock', sky_anchor_rock, 'Sky anchor rock: copper ring, chain that stops, floating shards')]

def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def finish(name, out, mat_name):
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join(); obj = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = obj.data
    m = bpy.data.materials.new(mat_name); m.use_nodes = True
    bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .9
    v = m.node_tree.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'
    m.node_tree.links.new(v.outputs['Color'], bs.inputs['Base Color'])
    me.materials.clear(); me.materials.append(m)
    for p in me.polygons: p.material_index = 0
    me.color_attributes.active_color = me.color_attributes['Col']
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges); bm.to_mesh(me); bm.free()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.to_mesh(me); bm.free()
    me.calc_loop_triangles(); obj.name = name; me.name = name
    mn = [min(v.co[i] for v in me.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in me.vertices) for i in range(3)]
    path = out / (name + '.glb')
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_materials='EXPORT', export_yup=True, export_apply=True)
    return dict(id=name, tris=len(me.loop_triangles), meshes=1, materials=[mat_name],
                size_m=[round(mx[0]-mn[0], 3), round(mx[2]-mn[2], 3), round(mx[1]-mn[1], 3)],
                aabb_min_godot=[round(mn[0], 3), round(mn[2], 3), round(-mx[1], 3)],
                bytes=path.stat().st_size)

all_rows = []
out = ROOT / 'art/models/stormcrown_story'; out.mkdir(parents=True, exist_ok=True)
rows = []
for name, fn, desc in PROPS:
    clear(); fn(); row = finish(name, out, 'StormCrownStoryVertex')
    row['description'] = desc; row['kit'] = 'stormcrown_story'
    assert row['tris'] < TRI_BUDGET, (name, row['tris'])
    assert abs(row['aabb_min_godot'][1]) < 0.03, ('pivot', name, row['aabb_min_godot'])
    rows.append(row); all_rows.append(row)
    print('KIT stormcrown_story', name, row['tris'], row['size_m'], row['bytes'], flush=True)
(out / 'MANIFEST.json').write_text(json.dumps(
    dict(kit='stormcrown_story', generator='tools/build_stormcrown_story.py',
         tri_budget=TRI_BUDGET, props=rows), indent=2) + '\n')
print('DONE', len(all_rows), flush=True)

if sheet_path:
    clear(); sheet_path.parent.mkdir(parents=True, exist_ok=True)
    for i, row in enumerate(all_rows):
        bpy.ops.import_scene.gltf(filepath=str(out / (row['id'] + '.glb')))
        for ob in bpy.context.selected_objects:
            if ob.parent is None:
                ob.location = ((i % 5) * 3.7 - 7.4, -(i // 5) * 5.0 + 2.5, 0)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -.01))
    pl = bpy.context.object; pm = bpy.data.materials.new('g'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.2, .24, .3, 1)
    pl.data.materials.append(pm)
    sc = bpy.context.scene
    w = bpy.data.worlds.new('w'); w.use_nodes = True
    w.node_tree.nodes['Background'].inputs['Color'].default_value = (.45, .52, .66, 1); sc.world = w
    sun = bpy.data.lights.new('s', 'SUN'); sun.energy = 3.5
    so = bpy.data.objects.new('s', sun); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
    sc.collection.objects.link(so)
    cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 19
    co = bpy.data.objects.new('c', cam); co.location = (0, -24, 14)
    co.rotation_euler = (math.radians(62), 0, 0); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 8; sc.cycles.device = 'CPU'
    sc.render.resolution_x = 1800; sc.render.resolution_y = 1000
    sc.render.filepath = str(sheet_path); bpy.ops.render.render(write_still=True)
    print('SHEET', sheet_path, flush=True)
