extends SceneTree
## Exact color-presence parity with the former full-array readback.
const Scenery=preload("res://scripts/scenery.gd")
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
class TestPrimitive extends PrimitiveMesh:
    var colored:=true
    func _create_mesh_array()->Array:
        var a:Array=[];a.resize(Mesh.ARRAY_MAX)
        a[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
        if colored:a[Mesh.ARRAY_COLOR]=PackedColorArray([Color.RED,Color.GREEN,Color.BLUE])
        return a
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        failures+=1
        print("FAIL ",label)
func reference(mesh:Mesh,i:int)->bool:
    var a:=mesh.surface_get_arrays(i)
    if a.size()<=Mesh.ARRAY_COLOR:return false
    var c:Variant=a[Mesh.ARRAY_COLOR]
    return c!=null and not c.is_empty()
func arrays(mode:int)->Array:
    var a:Array=[];a.resize(Mesh.ARRAY_MAX)
    a[Mesh.ARRAY_VERTEX]=PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
    a[Mesh.ARRAY_NORMAL]=PackedVector3Array([Vector3.BACK,Vector3.BACK,Vector3.BACK])
    a[Mesh.ARRAY_TANGENT]=PackedFloat32Array([1,0,0,1,1,0,0,1,1,0,0,1])
    a[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.UP])
    if mode==1:a[Mesh.ARRAY_COLOR]=PackedColorArray([Color.RED,Color.GREEN,Color.BLUE])
    if mode==2:a[Mesh.ARRAY_COLOR]=PackedColorArray()
    if mode==3:a[Mesh.ARRAY_COLOR]=PackedColorArray([Color.WHITE,Color.WHITE,Color.WHITE])
    return a
func _run()->void:
    if "--invalid-color-array" in OS.get_cmdline_user_args():
        var invalid:=ArrayMesh.new()
        invalid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays(2))
        check(invalid.get_surface_count()==0,"engine rejects empty COLOR_0 on nonempty geometry")
        print("SCENERY_INVALID_COLOR_ARRAY ",checks-failures,"/",checks," failures=",failures)
        quit(0 if failures==0 else 1);return
    var mesh:=ArrayMesh.new()
    for mode in [0,1,3]:
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays(mode))
    check(mesh.get_surface_count()==3,"mixed surfaces count")
    for i in mesh.get_surface_count():
        var expect:bool=i in [1,2]
        check(reference(mesh,i)==expect,"reference synthetic surface %d"%i)
        check(Scenery._surface_has_vertex_colours(mesh,i)==expect,"candidate synthetic surface %d"%i)
        check((mesh.surface_get_format(i)&Mesh.ARRAY_FORMAT_COLOR!=0)==expect,"format color bit %d"%i)
    var compressed:=ArrayMesh.new()
    compressed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays(1),[],{},Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
    check(Scenery._surface_has_vertex_colours(compressed,0),"compressed colored surface")
    check(Scenery._surface_has_vertex_colours(compressed,0)==reference(compressed,0),"compressed parity")
    var flags:=ArrayMesh.new()
    flags.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays(0),[],{},Mesh.ARRAY_FORMAT_COLOR)
    check(Scenery._surface_has_vertex_colours(flags,0)==reference(flags,0),"flags-only color bit parity")
    var p:Mesh=TestPrimitive.new()
    check(not p is ArrayMesh,"custom primitive fallback type")
    check(reference(p,0),"primitive custom colored reference")
    check(Scenery._surface_has_vertex_colours(p,0),"primitive custom colored fallback")
    var q:=TestPrimitive.new();q.colored=false
    check(not reference(q,0),"primitive custom plain reference")
    check(not Scenery._surface_has_vertex_colours(q,0),"primitive custom plain fallback")
    var cube:=BoxMesh.new()
    check(Scenery._surface_has_vertex_colours(cube,0)==reference(cube,0),"primitive box fallback")
    # Authored and collapsed examples; actual material policy unchanged.
    var builder:=Scenery.new()
    for id in ["fogwood_wave1/fog_bell_post","lantern_bell_family/roadside_lantern_post_tall","willow","fern","great_trunk","field_amber"]:
        var m:Mesh=builder.mesh_of(id)
        check(m!=null,id+" mesh loads")
        if m==null:continue
        for i in m.get_surface_count():
            check(Scenery._surface_has_vertex_colours(m,i)==reference(m,i),id+" surface parity")
            var mat:=m.surface_get_material(i) as BaseMaterial3D
            if mat!=null and reference(m,i):check(mat.vertex_color_use_as_albedo,id+" colored BaseMaterial retains vertex albedo")
    print("SCENERY_COLOR_FORMAT ",checks-failures,"/",checks," failures=",failures)
    quit(0 if failures==0 else 1)
