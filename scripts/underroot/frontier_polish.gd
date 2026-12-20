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
	# All clusters replace or augment the outside scenery bands. No road/door crowding.
	var count:=48 if lite else 96
	var rng:=RandomNumberGenerator.new()
	rng.seed=77102
	var poses:Array[Transform3D]=[]
	for i in count:
		var x:float=lerpf(-half_x+3.0,half_x-3.0,float(i/2)/float(count/2-1))
		var z:float=(-1.0 if i%2==0 else 1.0)*rng.randf_range(half_z-6.0,half_z-2.0)
		var size:=rng.randf_range(.7,1.1)
		poses.append(Transform3D(Basis(Vector3.UP,rng.randf_range(-PI,PI)).scaled(Vector3.ONE*size),Vector3(x,0,z)))
	# Patch streaming (Ember-cover 2026-12-19): one batch spanned
	# both verge strips (x +/-half_x, z +/-half_z), so it drew
	# whenever either strip was in frustum and never range-culled.
	# Split by strip side + x half into patches recentred on their
	# centroid (instance world positions unchanged), range-culled
	# at 58 m + patch spread, like lebellia_dressing ground cover.
	var mat:=ShaderMaterial.new();mat.shader=Model.SHADER
	var patches:Dictionary={}
	for t in poses:
		var key:=(1 if t.origin.x>=0.0 else 0)+(2 if t.origin.z>=0.0 else 0)
		if not patches.has(key):patches[key]=[]
		patches[key].append(t)
	for key in patches:
		var list:Array=patches[key]
		var centroid:=Vector3.ZERO
		for t:Transform3D in list:centroid+=t.origin
		centroid/=list.size()
		var spread:=0.0
		var lo:=Vector3.INF
		var hi:=-Vector3.INF
		for t:Transform3D in list:
			var local:Vector3=t.origin-centroid
			spread=maxf(spread,local.length())
			lo=lo.min(local)
			hi=hi.max(local)
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=list.size()
		for i in list.size():
			var t:Transform3D=list[i]
			mm.set_instance_transform(i,Transform3D(t.basis,t.origin-centroid))
		var batch:=MultiMeshInstance3D.new()
		batch.name="FrontierGroundCover_Q"+str(key)
		batch.position=centroid
		batch.multimesh=mm
		batch.material_override=mat
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.visibility_range_end=58.0+spread
		batch.visibility_range_end_margin=6.0
		batch.custom_aabb=AABB(lo-Vector3.ONE,(hi-lo)+Vector3.ONE*2.0)
		batch.set_meta("frontier_cover_kind",kind)
		n.add_child(batch)
