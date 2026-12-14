extends RefCounted
## Capital-only Blender mesh bodies, with original sprite fallback for low graphics.
const Lite:=preload("res://scripts/lite.gd")
static var palette:ShaderMaterial
static func attach(actor:Sprite3D,id:String)->Node3D:
	actor.set_meta("capital_model_id",id)
	if Lite.on():return null
	var existing:=actor.get_node_or_null("Citizen3D") as Node3D
	if existing!=null:return existing
	var path:="res://art/capital_species_3d/"+id+".glb"
	if not ResourceLoader.exists(path,"PackedScene"):return null
	var packed:=load(path) as PackedScene
	if packed==null:return null
	var body:=packed.instantiate() as Node3D
	if body==null:return null
	body.name="Citizen3D"
	# Blender -Y front maps to Godot +Z, towards the gameplay camera.
	actor.add_child(body)
	# GLTF retains COLOR_0, but the compatibility renderer needs an explicit
	# vertex-colour material binding rather than the imported default white.
	if palette==null:
		palette=ShaderMaterial.new()
		palette.shader=preload("res://shaders/capital_species_3d.gdshader")
	for mesh in body.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=palette
	# Keep the actor and its Label3D visible; only suppress its billboard pixels.
	actor.modulate.a=0.0
	actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return body


static func pose(actor:Sprite3D,heading:float,seconds:float,moving:bool,reduced:bool=false,performing:bool=false)->void:
	var body:=actor.get_node_or_null("Citizen3D") as Node3D
	if body==null:return
	body.rotation.y=heading
	var skeleton:Skeleton3D=body.get_meta("citizen_skeleton") if body.has_meta("citizen_skeleton") else null
	if not is_instance_valid(skeleton):
		var found:=body.find_children("*","Skeleton3D",true,false)
		if found.is_empty():return
		skeleton=found[0]
		body.set_meta("citizen_skeleton",skeleton)
	var phase:=seconds*TAU*(1.65 if moving else .65)
	var stride:=0.0 if reduced else sin(phase)*(.48 if moving else .025)
	for key in ["Leg0","Leg1","Arm0","Arm1","Torso","Head"]:
		var i:=skeleton.find_bone(key)
		if i<0:continue
		var angle:=0.0
		match key:
			"Leg0":angle=stride if moving else 0.0
			"Leg1":angle=-stride if moving else 0.0
			"Arm0":angle=-stride*.8 if moving else (0.20*sin(phase) if performing and not reduced else stride)
			"Arm1":angle=stride*.8 if moving else (0.20*cos(phase) if performing and not reduced else -stride)
			"Torso":angle=0.0 if reduced else (.045*sin(phase*2.0) if moving else .018*sin(phase))
			"Head":angle=0.0 if reduced else .04*cos(phase)
		skeleton.set_bone_pose_rotation(i,skeleton.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,angle))
