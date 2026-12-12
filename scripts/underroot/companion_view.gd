extends RefCounted

## Local, decorative field models for Underroot encounter previews.
## These nodes have no collision, ownership, or gameplay behavior.

const GLEAMCOIL := "chorling:gleamcoil"
const WAYROOT := "chorling:wayroot"


static func build(id: String) -> Node3D:
	match id:
		GLEAMCOIL:
			return _build_gleamcoil()
		WAYROOT:
			return _build_wayroot()
		_:
			return null


static func _material(color: Color, roughness := 0.75) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func _mesh_part(parent: Node3D, part_name: String, mesh: PrimitiveMesh, color: Color, position: Vector3, scale := Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.material_override = _material(color)
	part.position = position
	part.scale = scale
	parent.add_child(part)
	return part


static func _sphere(parent: Node3D, part_name: String, color: Color, position: Vector3, scale: Vector3) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	return _mesh_part(parent, part_name, mesh, color, position, scale)


static func _stem(parent: Node3D, part_name: String, color: Color, start: Vector3, finish: Vector3, radius: float) -> MeshInstance3D:
	var delta := finish - start
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 1.08
	mesh.height = delta.length()
	mesh.radial_segments = 8
	var part := _mesh_part(parent, part_name, mesh, color, (start + finish) * 0.5)
	part.quaternion = Quaternion(Vector3.UP, delta.normalized())
	return part


static func _build_gleamcoil() -> Node3D:
	var root := Node3D.new()
	root.name = "Gleamcoil"
	var aqua := Color("78d9c8")
	var pale := Color("b9f1d8")
	var shell := Color("e8b978")
	_sphere(root, "Body", aqua, Vector3(0.0, 0.48, 0.0), Vector3(1.45, 0.72, 0.72))
	_sphere(root, "Head", pale, Vector3(0.66, 0.66, -0.02), Vector3(0.70, 0.66, 0.66))
	_sphere(root, "EyeLeft", Color("263c39"), Vector3(0.91, 0.78, -0.23), Vector3(0.10, 0.13, 0.10))
	_sphere(root, "EyeRight", Color("263c39"), Vector3(0.91, 0.78, 0.23), Vector3(0.10, 0.13, 0.10))
	# A warm shell disk, with a raised logarithmic spiral laid across its outer face.
	_sphere(root, "Shell", shell, Vector3(-0.20, 0.91, 0.0), Vector3(1.20, 1.20, 0.38))
	var previous := Vector3(-0.20, 0.91, -0.205)
	for index in range(1, 19):
		var angle := float(index) * 0.66
		var radius := 0.025 + float(index) * 0.026
		var point := Vector3(-0.20 + cos(angle) * radius, 0.91 + sin(angle) * radius, -0.215)
		_stem(root, "Spiral%02d" % index, Color("fff0b0"), previous, point, 0.035)
		previous = point
	_stem(root, "FeelLeft", aqua, Vector3(0.78, 0.88, -0.20), Vector3(1.05, 1.14, -0.34), 0.025)
	_stem(root, "FeelRight", aqua, Vector3(0.78, 0.88, 0.20), Vector3(1.05, 1.14, 0.34), 0.025)
	return root


static func _build_wayroot() -> Node3D:
	var root := Node3D.new()
	root.name = "Wayroot"
	var bark := Color("8a6948")
	var moss := Color("76a85a")
	var cream := Color("d9c99b")
	_sphere(root, "Body", bark, Vector3(0.0, 0.52, 0.0), Vector3(1.40, 0.86, 0.82))
	_sphere(root, "Muzzle", cream, Vector3(0.62, 0.55, 0.0), Vector3(0.62, 0.48, 0.54))
	_sphere(root, "Nose", Color("3c332b"), Vector3(0.91, 0.58, 0.0), Vector3(0.15, 0.13, 0.17))
	_sphere(root, "EyeLeft", Color("202c22"), Vector3(0.66, 0.76, -0.22), Vector3(0.10, 0.13, 0.10))
	_sphere(root, "EyeRight", Color("202c22"), Vector3(0.66, 0.76, 0.22), Vector3(0.10, 0.13, 0.10))
	for index in range(7):
		var x := -0.52 + float(index % 4) * 0.31
		var z := -0.25 + float(index / 4) * 0.50
		var height := 0.16 + float((index * 7) % 3) * 0.035
		_sphere(root, "Moss%02d" % index, moss, Vector3(x, 0.99 + height * 0.2, z), Vector3(0.36, height, 0.34))
	for side in [-1.0, 1.0]:
		for index in range(3):
			var start := Vector3(0.76, 0.60 - float(index) * 0.08, side * 0.20)
			var finish := Vector3(1.20, 0.68 - float(index) * 0.14, side * (0.39 + float(index) * 0.08))
			_stem(root, "Whisker%s%d" % ["L" if side < 0.0 else "R", index], cream, start, finish, 0.018)
	_stem(root, "RootTail", bark, Vector3(-0.62, 0.52, 0.0), Vector3(-1.12, 0.32, 0.18), 0.075)
	return root
