"""Re-import every new GLB in a clean scene, validate geometry and render
a consistent three-quarter orthographic preview. No scene edits in game."""
import bpy, sys, math, json
from pathlib import Path
from mathutils import Vector
ROOT=Path(sys.argv[sys.argv.index("--")+1]).resolve()
OUT=Path(sys.argv[sys.argv.index("--")+2]).resolve();OUT.mkdir(parents=True,exist_ok=True)
report=[]
for path in sorted(ROOT.glob("*.glb")):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    assert meshes,path
    points=[o.matrix_world@Vector(v) for o in meshes for v in o.bound_box]
    low=Vector(tuple(min(p[i] for p in points) for i in range(3)));high=Vector(tuple(max(p[i] for p in points) for i in range(3)))
    dims=high-low;center=(high+low)/2
    triangles=0
    for o in meshes:
        o.data.calc_loop_triangles();triangles+=len(o.data.loop_triangles)
        assert o.data.materials and all(math.isfinite(v) for p in o.data.vertices for v in p.co)
        assert all(t.area>1e-9 for t in o.data.loop_triangles),f"Degenerate triangle {path}:{o.name}"
    assert max(dims)<5 and triangles<24000,(path,dims,triangles)
    assert low.z>=-.04,(path,low.z)
    sc=bpy.context.scene
    try:sc.render.engine="BLENDER_EEVEE_NEXT"
    except TypeError:sc.render.engine="BLENDER_EEVEE"
    sc.render.resolution_x=320;sc.render.resolution_y=256;sc.render.resolution_percentage=100
    sc.render.film_transparent=True;sc.view_settings.view_transform="Standard"
    cam=bpy.data.cameras.new("review");cam.type="ORTHO";cam.ortho_scale=max(dims)*1.75
    o=bpy.data.objects.new("review",cam);sc.collection.objects.link(o);o.location=center+Vector((4,-7,5));o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler();sc.camera=o
    for pos,energy,size in [((3,-4,6),850,5),((-4,1,4),500,4)]:
        l=bpy.data.lights.new("soft","AREA");l.energy=energy;l.shape="DISK";l.size=size
        o=bpy.data.objects.new("soft",l);sc.collection.objects.link(o);o.location=pos;o.rotation_euler=(center-o.location).to_track_quat("-Z","Y").to_euler()
    sc.render.filepath=str(OUT/(path.stem+".png"));bpy.ops.render.render(write_still=True)
    report.append({"name":path.name,"meshes":len(meshes),"triangles":triangles,"bounds":[round(x,3) for x in dims],"bytes":path.stat().st_size})
    print("LW_GLB_REIMPORT_PASS",path.name,triangles,flush=True)
(OUT/"glb_qa.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
