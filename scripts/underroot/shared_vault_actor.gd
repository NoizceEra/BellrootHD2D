extends Node3D
## Read-only projection of the shared Lantern Vault boss and its current warning.

const V = preload("res://scripts/underroot/shared_vault_view.gd")
const P = preload("res://scripts/underroot/attack_patterns.gd")
const NAMES := ["Listening Sentinel", "Relay Keeper", "Vault Custodian"]

var actor: Node3D
var warning: Node3D
var built_stage := -1
var built_cast := -1

static func _integer(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and int(value) >= minimum and int(value) <= maximum

static func _point(value: Variant) -> Vector3:
	if not value is Dictionary or value.size() != 2 or not value.has("x") or not value.has("z"):
		return Vector3(INF, 0, INF)
	if not (value.x is int or value.x is float) or not (value.z is int or value.z is float):
		return Vector3(INF, 0, INF)
	var result := Vector3(float(value.x), 0, float(value.z))
	return result if result.is_finite() and absf(result.x) <= 2000.0 and absf(result.z) <= 2000.0 else Vector3(INF, 0, INF)

static func _valid_hazard(value: Variant, stage: int) -> bool:
	if not value is Dictionary or value.size() != 7:
		return false
	for key in ["cast", "stage", "shape", "phase_two", "origin", "axis", "remaining_ms"]:
		if not value.has(key):
			return false
	if not _integer(value.cast, 1, 9007199254740991) or not _integer(value.stage, 0, 2) or int(value.stage) != stage:
		return false
	if not value.shape is String or not value.shape in ["disc", "line", "ring"] or not value.phase_two is bool:
		return false
	if not _integer(value.remaining_ms, 0, 1500):
		return false
	var origin := _point(value.origin)
	var axis := _point(value.axis)
	if not origin.is_finite() or not axis.is_finite() or origin.distance_to(Vector3(1150,0,400)+V.SPAWNS[V.ENCOUNTERS[stage]])>.01 or absf(axis.length()-1.0)>.01 or (value.phase_two and stage!=2):
		return false
	var expected: Dictionary = P.spec(V.ENCOUNTERS[stage], value.phase_two)
	if expected.is_empty() or value.shape != expected.shape:
		return false
	return value.shape != "line" or axis.length_squared() > 0.0001

func _remove_warning() -> void:
	if is_instance_valid(warning):
		warning.free()
	warning = null
	built_cast = -1

func clear() -> void:
	for child in get_children():
		child.free()
	actor = null
	warning = null
	built_stage = -1
	built_cast = -1

func _build_actor(stage: int) -> void:
	if is_instance_valid(actor):
		actor.free()
	actor = Node3D.new()
	actor.name = "VaultActor"
	add_child(actor)
	actor.position = Vector3(1150,0,400) + V.SPAWNS[V.ENCOUNTERS[stage]]
	var body := MeshInstance3D.new()
	body.name = "Body"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.55 if stage < 2 else 0.72
	mesh.height = 1.8 if stage < 2 else 2.25
	body.mesh = mesh
	body.position.y = mesh.height * 0.5
	actor.add_child(body)
	var material := StandardMaterial3D.new()
	material.albedo_color = [Color("8eb9a9"), Color("b79b63"), Color("765c8e")][stage]
	body.material_override = material
	var label := Label3D.new()
	label.name = "Vitals"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 36
	label.outline_size = 9
	label.pixel_size = 0.009
	label.position.y = 2.45 if stage < 2 else 2.8
	actor.add_child(label)
	built_stage = stage

func _build_warning(stage: int, hazard: Dictionary) -> void:
	_remove_warning()
	var spec: Dictionary = P.spec(V.ENCOUNTERS[stage], hazard.phase_two)
	warning = Node3D.new()
	warning.name = "Hazard"
	add_child(warning)
	warning.position = _point(hazard.origin)
	var shape := MeshInstance3D.new()
	shape.name = "Shape"
	if spec.shape == "line":
		var box := BoxMesh.new()
		box.size = Vector3(spec.width, 0.035, spec.length)
		shape.mesh = box
		var axis := _point(hazard.axis)
		shape.rotation.y = atan2(axis.x, axis.z)
	elif spec.shape == "ring":
		var torus := TorusMesh.new()
		torus.inner_radius = spec.inner
		torus.outer_radius = spec.radius
		shape.mesh = torus
		shape.scale.y = 0.025
	else:
		var disc := CylinderMesh.new()
		disc.top_radius = spec.radius
		disc.bottom_radius = spec.radius
		disc.height = 0.035
		shape.mesh = disc
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.48, 0.14, 0.48)
	shape.material_override = material
	shape.position.y = 0.1
	warning.add_child(shape)
	var counter := Label3D.new()
	counter.name = "Counter"
	counter.text = "%s | %d ms | %s" % [spec.name, int(hazard.remaining_ms), "MOVE SIDEWAYS" if spec.shape == "line" else ("CENTER OR CLEAR" if spec.shape == "ring" else "CLEAR THE AREA")]
	counter.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	counter.font_size = 40
	counter.outline_size = 10
	counter.pixel_size = 0.009
	counter.position.y = 1.7
	warning.add_child(counter)
	built_cast = int(hazard.cast)

func apply(state: Dictionary, hazard: Dictionary = {}) -> bool:
	if not V.valid_state(state):
		clear()
		return false
	if state.expired or int(state.stage) == 3:
		clear()
		return true
	var stage := int(state.stage)
	if built_stage != stage or not is_instance_valid(actor):
		_remove_warning()
		_build_actor(stage)
	var hazard_valid:bool = not hazard.is_empty() and _valid_hazard(hazard, stage) and (not hazard.phase_two or int(state.hp)<=40)
	var vitals := actor.get_node("Vitals") as Label3D
	vitals.text = "%s  HP %d/%d  |  PHASE %d%s" % [NAMES[stage], int(state.hp), int(state.max_hp), stage + 1, " / II" if stage==2 and int(state.hp)<=40 else ""]
	if hazard.is_empty():
		_remove_warning()
		return true
	if not hazard_valid:
		_remove_warning()
		return false
	if int(hazard.remaining_ms) == 0:
		_remove_warning()
		return true
	if built_cast != int(hazard.cast) or not is_instance_valid(warning):
		_build_warning(stage, hazard)
	else:
		var counter := warning.get_node("Counter") as Label3D
		var spec: Dictionary = P.spec(V.ENCOUNTERS[stage], hazard.phase_two)
		counter.text = "%s | %d ms | %s" % [spec.name, int(hazard.remaining_ms), "MOVE SIDEWAYS" if spec.shape == "line" else ("CENTER OR CLEAR" if spec.shape == "ring" else "CLEAR THE AREA")]
	return true
