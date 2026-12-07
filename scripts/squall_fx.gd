extends Node3D
## One terrain layer and one batched mesh, with no lights or world weather changes.
## The combat resolver owns the damage clock and calls hit_wave() on each real tick.

const Lite := preload("res://scripts/lite.gd")
const GROUND := preload("res://shaders/squall_ground.gdshader")
const MAX_ACTIVE := 4
const END_FADE := 0.48
const WAVE_TAIL := 0.35

var radius := 3.2
var elapsed := 0.0
var active_until := 2.15
var wave_age := 10.0
var wave_count := 0
var lite := false
var deep_winter := false
var cuttings := PackedVector4Array()
var ground := ShaderMaterial.new()
var stream := ImmediateMesh.new()
var ink := StandardMaterial3D.new()

static func spawn(parent: Node3D, at: Vector3, reach: float, delay: float, ticks: int, interval: float, frozen: bool) -> Node3D:
	var count := 0
	var oldest: Node = null
	for child in parent.get_children():
		if child.is_in_group("bellroot_squalls") and not child.is_queued_for_deletion():
			count += 1
			if oldest == null:
				oldest = child
	if count >= MAX_ACTIVE and oldest != null:
		oldest.queue_free()
	var fx: Node3D = load("res://scripts/squall_fx.gd").new()
	parent.add_child(fx)
	fx.global_position = at
	fx.setup(reach, delay, ticks, interval, frozen)
	return fx

func setup(reach: float, delay: float, ticks: int, interval: float, frozen: bool) -> void:
	add_to_group("bellroot_squalls")
	radius = reach
	active_until = delay + maxi(0, ticks - 1) * interval + WAVE_TAIL
	lite = Lite.on()
	deep_winter = frozen
	var rng := RandomNumberGenerator.new()
	rng.seed = 419031
	for i in (43 if lite else 94):
		cuttings.append(Vector4(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var footprint := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.04
	footprint.mesh = plane
	footprint.position.y = 0.065
	footprint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.shader = GROUND
	ground.set_shader_parameter("deep_winter", 1.0 if deep_winter else 0.0)
	ground.set_shader_parameter("wind_age", 0.0)
	ground.set_shader_parameter("fade", 0.0)
	ground.set_shader_parameter("pulse_age", wave_age)
	footprint.material_override = ground
	add_child(footprint)
	var flecks := MeshInstance3D.new()
	flecks.mesh = stream
	flecks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flecks.custom_aabb = AABB(Vector3(-radius - 1, -0.1, -radius - 1), Vector3(radius * 2 + 2, 3.6, radius * 2 + 2))
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.vertex_color_use_as_albedo = true
	flecks.material_override = ink
	add_child(flecks)

func hit_wave() -> void:
	wave_age = 0.0
	wave_count += 1

func _process(delta: float) -> void:
	elapsed += delta
	wave_age += delta
	if elapsed >= active_until + END_FADE:
		queue_free()
		return
	var fade := smoothstep(0.0, 0.22, elapsed) * (1.0 - smoothstep(active_until, active_until + END_FADE, elapsed))
	ground.set_shader_parameter("wind_age", elapsed)
	ground.set_shader_parameter("fade", fade)
	ground.set_shader_parameter("pulse_age", wave_age)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	stream.clear_surfaces()
	stream.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := cam.global_basis.x
	var up := cam.global_basis.y
	var gust := 1.0 - smoothstep(0.02, 0.31, wave_age)
	for i in cuttings.size():
		var p := cuttings[i]
		var speed := (0.57 if deep_winter else 0.95) + p.w * (0.37 if deep_winter else 0.55)
		var phase := fposmod(p.x + elapsed * speed, 1.0)
		var chord := (p.y * 2.0 - 1.0) * 0.96
		var width := sqrt(maxf(0.0, 1.0 - chord * chord))
		var sweep := (phase * 2.0 - 1.0) * width * 0.98
		# Diagonal wind: every shard stays within a chord of the actual damage radius.
		var x := (sweep * 0.94 - chord * 0.34) * radius
		var z := (sweep * 0.34 + chord * 0.94) * radius
		var y := lerpf(2.78, 0.19, phase) * lerpf(0.42, 1.1, p.z)
		var edge := smoothstep(0.0, 0.16, phase) * (1.0 - smoothstep(0.83, 1.0, phase))
		var is_ribbon := i % 8 == 0
		var is_ice := i % (3 if deep_winter else 5) == 0
		var col := Color("effaff") if i % 3 != 0 else (Color("bbc2ff") if deep_winter else Color("7bd9ff"))
		var length := lerpf(0.09, 0.26, p.w)
		var depth := lerpf(0.026, 0.060, p.z)
		if is_ribbon:
			length = lerpf(0.37, 0.85, p.w)
			depth = 0.035 if lite else 0.048
			col.a = edge * fade * (0.33 + gust * 0.19)
		elif is_ice:
			length *= 1.6
			depth *= 1.4
			col.a = edge * fade * (0.71 + gust * 0.27)
		else:
			col.a = edge * fade * (0.52 + gust * 0.20)
		var lean := (side * 0.92 - up * 0.38) if is_ribbon else (side * 0.72 - up * 0.69)
		var cross := (side * 0.38 + up * 0.92) if is_ribbon else (side * 0.69 + up * 0.72)
		_shard(Vector3(x, y, z), lean * length, cross * depth, col)
	stream.surface_end()

func _shard(center: Vector3, along: Vector3, across: Vector3, color: Color) -> void:
	var pale := Color(color, color.a * 0.12)
	stream.surface_set_color(pale)
	stream.surface_add_vertex(center - along)
	stream.surface_set_color(color)
	stream.surface_add_vertex(center + across)
	stream.surface_set_color(pale)
	stream.surface_add_vertex(center + along)
	stream.surface_set_color(pale)
	stream.surface_add_vertex(center - along)
	stream.surface_set_color(pale)
	stream.surface_add_vertex(center + along)
	stream.surface_set_color(color)
	stream.surface_add_vertex(center - across)
