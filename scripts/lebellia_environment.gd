extends RefCounted
## Region-stream-owned, one-surface Blender prop kit. Cosmetic, no gameplay authority.
const SHADER=preload("res://shaders/capital_species_3d.gdshader")
static var material:ShaderMaterial
static func prop(parent:Node3D,id:String,at:Vector3,scale_factor:float=1.0,yaw:float=0.0,folder:String="capital_environment")->Node3D:
	var path:="res://art/"+folder+"/"+id+".glb"
	if not ResourceLoader.exists(path,"PackedScene"):return null
	var scene:=load(path) as PackedScene
	if scene==null:return null
	var n:=scene.instantiate() as Node3D
	if n==null:return null
	n.name="Environment_"+id
	n.position=at
	n.scale=Vector3.ONE*scale_factor
	n.rotation.y=yaw
	n.set_meta("capital_environment_id",id)
	parent.add_child(n)
	if material==null:
		material=ShaderMaterial.new()
		material.shader=SHADER
	for mesh in n.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=material
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Draw-call ratchet: same 58 m streamed-scenery cull as kit landmarks
		# in scenery.landmark(), so far capital/cloudgrove/interior props
		# never submit draws (camera sits ~19.5 m from the party).
		mesh.visibility_range_end=58.0
		mesh.visibility_range_end_margin=6.0
	return n
static func outer(root:Node3D,id:String,c:Vector3,lite:bool)->void:
	var kinds:Dictionary={"crown_north":"observatory","crown_northeast":"watermill","crown_southeast":"granary","crown_south":"survey","crown_southwest":"sanctuary","crown_west":"caravan","crown_northwest":"scriptorium","lebellia_rootwalk":"sanctuary","lebellia_silkterrace":"loom","lebellia_orchard":"orchard"}
	if not kinds.has(id):return
	var group:=Node3D.new()
	group.name="CrownlandBlenderWorksite"
	root.add_child(group)
	var kind:String=kinds[id]
	# Same previously reserved worksite footprints, no new obstruction.
	if id.begins_with("crown_"):
		prop(group,"outer_"+kind,c+Vector3(6,0,8))
	else:
		for x in [-5.5,5.5]:prop(group,"outer_"+kind,c+Vector3(x,0,10),.9)
	load("res://scripts/lebellia_outer_recipes.gd").build(root,id,c,lite)
