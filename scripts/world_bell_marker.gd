extends Node3D
## Cosmetic only. Server owns all interaction and reward authority.
var halo: MeshInstance3D
var shimmer := 0.0
var celebration := 0.0

func _ready() -> void:
	position = Vector3(2.2, 0.0, 1.8)
	_make_cylinder(0.53, 0.53, 0.20, 0.15, Color("57432e"))
	_make_cylinder(0.35, 0.44, 0.68, 0.59, Color("c4a365"))
	_make_cylinder(0.11, 0.10, 0.20, 1.03, Color("f5d78a"))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.59
	ring.outer_radius = 0.67
	halo = MeshInstance3D.new()
	halo.mesh = ring
	halo.position.y = 0.18
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("eed08b")
	mat.emission_enabled = true
	mat.emission = Color("d49e4b")
	mat.emission_energy_multiplier = 1.2
	halo.material_override = mat
	add_child(halo)
	var label := Label3D.new()
	label.text = "HARMONY BELL"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 28
	label.pixel_size = 0.0045
	label.position.y = 1.45
	label.modulate = Color("f4dfb1")
	add_child(label)

func _make_cylinder(top: float, bottom: float, height: float, y: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.position.y = y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.5
	mat.roughness = 0.45
	obj.material_override = mat
	add_child(obj)

func celebrate() -> void:
	celebration = 2.0

func _process(delta: float) -> void:
	if halo == null:
		return
	shimmer += delta
	celebration = maxf(0.0, celebration - delta)
	var rhythm := 1.0 + 0.08 * sin(shimmer * 2.8)
	var boost := 1.0 + celebration * 0.34
	halo.scale = Vector3.ONE * rhythm * boost
