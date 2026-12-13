extends Node3D
## Visual-only; no collision or combat authority.
const CENTER:=Vector3(-29,0.045,19)
func _ready()->void:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(0.93,0.74,0.38,0.85)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for offset:Vector3 in [Vector3(-3,0,0),Vector3(3,0,0),Vector3(0,0,-3),Vector3(0,0,3)]:
		var edge:=MeshInstance3D.new()
		var mesh:=BoxMesh.new()
		mesh.size=Vector3(0.07,0.035,6.0) if absf(offset.x)>0 else Vector3(6.0,0.035,0.07)
		edge.mesh=mesh
		edge.material_override=mat
		edge.position=CENTER+offset
		add_child(edge)
	for x in [-32.0,-26.0]:
		for z in [16.0,22.0]:
			var post:=MeshInstance3D.new()
			var mesh:=CylinderMesh.new()
			mesh.top_radius=0.12
			mesh.bottom_radius=0.16
			mesh.height=1.15
			post.mesh=mesh
			post.material_override=mat
			post.position=Vector3(x,0.575,z)
			add_child(post)
	var sign_label:=Label3D.new()
	sign_label.text="CHIMECROSS SPARRING GROUNDS"
	sign_label.position=Vector3(-29,1.8,16)
	sign_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign_label.font_size=38
	sign_label.pixel_size=0.008
	sign_label.modulate=Color(1,0.91,0.69)
	add_child(sign_label)
