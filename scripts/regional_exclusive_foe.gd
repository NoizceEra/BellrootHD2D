extends "res://scripts/enemy.gd"
## Native sandbox-only, stationary fights. No patrol or progression hooks.
const Rules := preload("res://scripts/regional_exclusive_rules.gd")
const EdgeWidth := .035

var profile: Dictionary
var region_id := ""
var locked_axis := Vector3.FORWARD
var locked_shapes: Array[PackedVector2Array] = []
var warning: Node3D
var recover_time := 0.0
var strike_time := 0.0
var next_tell := .32
var was_engaged := false
var wheel_phase := 0
var wheel_axis := Vector3.FORWARD

func init_regional(id: String, p: Dictionary) -> bool:
	var atlas_path := "res://art/enemies/%s.png" % id
	if not ResourceLoader.exists(atlas_path, "Texture2D"):
		return false
	var first: AtlasTexture = frame_of(id, 0, 0)
	if first == null or first.region.size.x < 32.0 or first.atlas.get_width() != int(first.region.size.x) * 15:
		return false
	profile = p
	region_id = id
	set_meta("regional_exclusive", id)
	visual_kind = id
	title = p.name
	team = "foe"
	level = int(p.level)
	element = p.element
	weak = p.weak
	home = p.home
	global_position = home
	max_hp = float(p.hp)
	hp = max_hp
	damage = float(p.dmg)
	fly = float(p.fly)
	speed = 0.0
	xp = 0
	local_zone = str(p.zone)
	var size := float(p.size)
	cell = int(first.region.size.x)
	build_body(first, size, .025 * 96.0 / cell)
	sprite.offset = Vector2(0, cell * (.5 - float(p.get("feet_padding", 17.25)) / 96.0))
	plate.position.y = 1.85 * size + fly
	if Lite.on():
		sprite.visibility_range_end = 40.0
		plate.visibility_range_end = 30.0
	return true

func _inside_local_pocket(at: Vector3) -> bool:
	if profile.is_empty() or game.zone_at(at) != local_zone or absf(at.y - home.y) > 1.4:
		return false
	var pocket: Rect2 = profile.get("pocket", Rect2())
	if pocket.has_area() and not pocket.has_point(Vector2(at.x, at.z)):
		return false
	var span: Vector2 = Vector2(at.x - home.x, at.z - home.z)
	return span.length_squared() <= pow(maxf(float(profile.radius), float(profile.aggro)) + .85, 2)

func take_damage(amount: float, source_element: String, source: Node = null) -> float:
	# Delayed status damage has no source; it only persists while the player stays in the pocket.
	if not is_instance_valid(game.player) or not game.player.alive or not _inside_local_pocket(game.player.global_position):
		return 0.0
	if is_instance_valid(source) and source is Node3D and (not _inside_local_pocket(source.global_position) or not _clear_line(source as Node3D)):
		return 0.0
	was_engaged = true
	return super.take_damage(amount, source_element, source)

func reward_allowed() -> bool:
	return not has_meta("regional_rewarded") and is_instance_valid(game.player) and game.player.alive and _inside_local_pocket(game.player.global_position)

func _clear_line(other: Node3D) -> bool:
	var eye := home + Vector3.UP * .48
	var to := other.global_position + Vector3.UP * .48
	if eye.distance_squared_to(to) < .0025:
		return true
	var exclude: Array[RID] = [get_rid()]
	if other is CollisionObject3D:
		exclude.append(other.get_rid())
	var q := PhysicsRayQueryParameters3D.create(eye, to, 1, exclude)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _physics_process(delta: float) -> void:
	if not alive:
		_cancel_tell()
		_die_anim(delta)
		return
	if profile.is_empty() or not is_instance_valid(game.player) or not game.started:
		return
	var frog: Node3D = game.player
	velocity = Vector3.ZERO
	var nearby := frog.global_position.distance_squared_to(home) < 500.0
	_update_name(nearby)
	if not nearby or not frog.alive or not _inside_local_pocket(frog.global_position):
		_leave_pocket()
		return
	tick_statuses(delta)
	if not alive:
		return
	anim += delta
	recover_time = maxf(0.0, recover_time - delta)
	strike_time = maxf(0.0, strike_time - delta)
	if winding > 0.0:
		if not can_act():
			_cancel_tell()
			next_tell = .7
		else:
			winding -= delta
			if winding <= 0.0:
				_resolve()
	elif recover_time <= 0.0:
		next_tell = maxf(0.0, next_tell - delta)
		var offset: Vector3 = frog.global_position - home
		offset.y = 0.0
		if can_act() and offset.length_squared() <= pow(float(profile.aggro), 2) and _clear_line(frog):
			if offset.length_squared() > .001:
				facing = Pixel.dir_from(Vector2(offset.x, offset.z))
			if next_tell <= 0.0:
				_begin(frog)
		else:
			target = null
	_update_visual()

func _update_name(nearby: bool) -> void:
	var selected: bool = game.target == self
	plate.text = "%s  Lv%d" % [title, level] if selected else ("|".repeat(ceili(hp / max_hp * 12.0)) if nearby and hp < max_hp else "")
	plate.modulate = Color("ffe5a6") if selected else Color("ff7966")

func _update_visual() -> void:
	var col := int(anim * (6.0 if fly > 0.0 else 3.0)) % 4
	if winding > 0.0:
		col = 11
	elif strike_time > 0.0:
		col = 12
	elif flash > 0.0:
		col = 14
	elif recover_time > 0.0:
		col = 13
	if not has_status("freeze"):
		sprite.texture = frame_of(visual_kind, facing, col)
	sprite.position.y = 0.0 if fly <= 0.0 or recover_time > 0.0 else fly + sin(anim * 3.0) * .09
	if strike_time > 0.0 and profile.pattern in ["wake", "rake"]:
		sprite.position = locked_axis * sin(strike_time / .24 * PI) * .33 + Vector3.UP * sprite.position.y
	else:
		sprite.position.x = 0.0
		sprite.position.z = 0.0

func _leave_pocket() -> void:
	if not was_engaged:
		return
	_cancel_tell()
	target = null
	statuses.clear()
	burn_tick = 0.0
	flash = 0.0
	hp = max_hp
	recover_time = 0.0
	strike_time = 0.0
	next_tell = .32
	wheel_phase = 0
	was_engaged = false
	sprite.modulate = base_tint
	_update_visual()

func _begin(frog: Node3D) -> void:
	target = frog
	was_engaged = true
	var aim: Vector3 = frog.global_position - home
	aim.y = 0.0
	locked_axis = aim.normalized() if aim.length_squared() > .001 else Vector3.FORWARD
	if profile.pattern == "spokes":
		if wheel_phase == 0:
			wheel_axis = locked_axis
		locked_axis = wheel_axis.rotated(Vector3.UP, PI / 3.0 if wheel_phase % 2 == 1 else 0.0)
		wheel_phase += 1
	facing = Pixel.dir_from(Vector2(locked_axis.x, locked_axis.z))
	locked_shapes = _clip_to_pocket(Rules.polygons(str(profile.pattern), float(profile.radius), float(profile.half_width)))
	winding = float(profile.windup)
	warning = Node3D.new()
	warning.name = "RegionalFootprint"
	add_child(warning)
	warning.global_position = home + Vector3.UP * .12
	warning.rotation.y = atan2(locked_axis.x, locked_axis.z)
	var tell: Array = Rules.TELLS[profile.pattern]
	for polygon in locked_shapes:
		_ground_shape(polygon, tell[1])
	var label := Label3D.new()
	label.name = "RegionalTell"
	label.text = str(tell[0])
	label.modulate = Color("fff6dc")
	label.font_size = 39
	label.outline_size = 10
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = .007
	label.position.y = plate.position.y + .43
	warning.add_child(label)
	game.sfx.play("underroot_line")

func _clip_to_pocket(shapes: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var bounds: Rect2 = profile.get("pocket", Rect2())
	if not bounds.has_area():
		return shapes
	var right := Vector2(locked_axis.z, -locked_axis.x)
	var forward := Vector2(locked_axis.x, locked_axis.z)
	var center := Vector2(home.x, home.z)
	var loop := PackedVector2Array()
	for v: Vector2 in [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]:
		loop.append(Vector2((v - center).dot(right), (v - center).dot(forward)))
	var trimmed: Array[PackedVector2Array] = []
	for shape in shapes:
		for kept in Geometry2D.intersect_polygons(shape, loop):
			if kept.size() >= 3:
				trimmed.append(kept)
	return trimmed

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	return mat

func _ground_shape(points: PackedVector2Array, color: Color) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material(Color(color, .51)))
	for i in Geometry2D.triangulate_polygon(points):
		mesh.surface_add_vertex(Vector3(points[i].x, 0.0, points[i].y))
	mesh.surface_end()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material(Color(color.lightened(.45), .93)))
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var n := (b - a).normalized().orthogonal() * EdgeWidth
		for v: Vector2 in [a - n, a + n, b + n, a - n, b + n, b - n]:
			mesh.surface_add_vertex(Vector3(v.x, .012, v.y))
	mesh.surface_end()
	var pixels := MeshInstance3D.new()
	pixels.mesh = mesh
	pixels.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warning.add_child(pixels)

func footprint_contains(at: Vector3) -> bool:
	var off := at - home
	var side := Vector3(locked_axis.z, 0.0, -locked_axis.x)
	return Rules.hit(locked_shapes, Vector2(off.dot(side), off.dot(locked_axis)))

func _cancel_tell() -> void:
	winding = 0.0
	if is_instance_valid(warning):
		warning.queue_free()
	warning = null

func _resolve() -> void:
	_cancel_tell()
	strike_time = .24
	recover_time = float(profile.recover)
	next_tell = .85
	var tell: Array = Rules.TELLS[profile.pattern]
	game.sfx.play("boom")
	for shape in locked_shapes:
		var midpoint := Vector2.ZERO
		for v in shape:
			midpoint += v
		midpoint /= float(shape.size())
		var side := Vector3(locked_axis.z, 0.0, -locked_axis.x)
		game.combat.burst(home + side * midpoint.x + locked_axis * midpoint.y + Vector3.UP * .25, tell[1], 8, 1.3)
	for frog in game.frogs():
		if frog.alive and _inside_local_pocket(frog.global_position) and footprint_contains(frog.global_position) and _clear_line(frog):
			frog.take_damage(damage, element, self)
