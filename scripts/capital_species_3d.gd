extends RefCounted
## Capital-only Blender mesh bodies, with original sprite fallback for low graphics.
const Lite:=preload("res://scripts/lite.gd")
static var palette:ShaderMaterial
static func attach(actor:Sprite3D,id:String)->Node3D:
	if Lite.on():return null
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
