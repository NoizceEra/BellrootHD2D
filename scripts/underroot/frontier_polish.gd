extends RefCounted
## Cosmetic visual density in reserved landscape bands. No collision or service authority.
const Model=preload("res://scripts/lebellia_environment.gd")
const P=preload("res://scripts/underroot/props.gd")
const TILES={"meadow":preload("res://art/frontier_polish/ground_meadow.png"),"wheat":preload("res://art/frontier_polish/ground_wheat.png"),"forest":preload("res://art/frontier_polish/ground_forest.png"),"ridge":preload("res://art/frontier_polish/ground_ridge.png"),"road":preload("res://art/frontier_polish/ground_road.png")}
static func ground(tint:Color,kind:String)->StandardMaterial3D:
	var m:=P.material(tint)
	m.albedo_texture=TILES[kind]
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*.42
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return m
static func prop(n:Node3D,id:String,at:Vector3,scale_factor:float=1.0)->Node3D:
	var item:=Model.prop(n,id,at,scale_factor,0.0,"frontier_polish")
	if item!=null:
		item.remove_meta("capital_environment_id")
		item.set_meta("frontier_polish_id",id)
	return item
static func cover(n:Node3D,kind:String,lite:bool,half_x:float,half_z:float)->void:
	var scene:=load("res://art/frontier_polish/cover_"+kind+".glb") as PackedScene
	var source:=scene.instantiate()
	var mesh:Mesh=source.find_children("*","MeshInstance3D",true,false)[0].mesh
	source.free()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	# All clusters replace or augment the outside scenery bands. No road/door crowding.
	var count:=48 if lite else 96
	mm.instance_count=count
	var rng:=RandomNumberGenerator.new()
	rng.seed=77102
	for i in count:
		var x:float=lerpf(-half_x+3.0,half_x-3.0,float(i/2)/float(count/2-1))
		var z:float=(-1.0 if i%2==0 else 1.0)*rng.randf_range(half_z-6.0,half_z-2.0)
		var size:=rng.randf_range(.7,1.1)
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf_range(-PI,PI)).scaled(Vector3.ONE*size),Vector3(x,0,z)))
	var batch:=MultiMeshInstance3D.new()
	batch.name="FrontierGroundCover"
	batch.multimesh=mm
	var mat:=ShaderMaterial.new();mat.shader=Model.SHADER
	batch.material_override=mat
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	batch.set_meta("frontier_cover_kind",kind)
	n.add_child(batch)
