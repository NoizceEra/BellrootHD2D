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
var phase_ticks := 0
var locked_mark := 0.0
var quiet_shapes: Array[PackedVector2Array] = []
var decoy_spots := PackedVector2Array()
const CUE := {
	"burrow":"regional_seam", "dash":"regional_glider", "globe":"regional_globe",
	"beats":"regional_drum", "root_fork":"regional_root", "broken_ring":"regional_hoof",
	"scatter":"regional_stones", "storm_stripes":"regional_storm_feather", "ripples":"regional_ripples",
	"hedge_fan":"regional_hedges", "vein_tracks":"regional_veins", "dust_funnel":"regional_dust",
}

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
			if profile.pattern == "beats":
				_drum_count_in()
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
	plate.visible = LabelCull.plates_shown and not plate.text.is_empty() # wave 42: no empty-plate draw
	plate.modulate = Color("ffe5a6") if selected else Color("ff7966")

func _update_visual() -> void:
	var col := int(anim * (6.0 if fly > 0.0 else 3.0)) % 4
	if winding > 0.0:
		col = 10 if CUE.has(profile.pattern) and winding > float(profile.windup) * .52 else 11
	elif strike_time > 0.0:
		col = 12
	elif flash > 0.0:
		col = 14
	elif recover_time > 0.0:
		col = 13
	if not has_status("freeze") and not pose_held():
		sprite.texture = frame_of(visual_kind, facing, col)
	sprite.position.y = 0.0 if fly <= 0.0 or recover_time > 0.0 else fly + sin(anim * 3.0) * .09
	if strike_time > 0.0 and profile.pattern in ["wake", "rake", "dash"]:
		var lunge := .86 if profile.pattern == "dash" else .33
		sprite.position = locked_axis * sin(strike_time / .24 * PI) * lunge + Vector3.UP * sprite.position.y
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
	elif profile.pattern == "broken_ring":
		# A quiet opening never begins aimed at the person who triggered the cast.
		locked_axis = locked_axis.rotated(Vector3.UP, PI * .5)
	facing = Pixel.dir_from(Vector2(locked_axis.x, locked_axis.z))
	var reach := float(profile.radius)
	var half := float(profile.half_width)
	locked_mark = Rules.mark_distance(reach, .36 if profile.pattern == "vein_tracks" else half, aim.length())
	quiet_shapes.clear()
	decoy_spots.clear()
	locked_shapes = _clip_to_pocket(Rules.polygons(str(profile.pattern), reach, half, aim.length()))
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
	phase_ticks = 0
	_illustrate_tell(str(profile.pattern), tell[1])
	game.sfx.play(CUE.get(profile.pattern, "underroot_line"))

func _illustrate_tell(pattern: String, color: Color) -> void:
	match pattern:
		"burrow":
			# This thin seam points to the marked disk; it is not a second hazard.
			for i in 5:
				var pebble := BoxMesh.new()
				pebble.size = Vector3(.09, .025, .12)
				var dot := MeshInstance3D.new()
				dot.mesh = pebble
				dot.material_override = _material(Color(color, .40))
				dot.position = Vector3(0.0, .035, locked_mark * float(i + 1) / 6.0)
				warning.add_child(dot)
		"globe":
			var orb := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = .135
			sphere.height = .27
			orb.mesh = sphere
			orb.material_override = _material(Color("ffe7a2"))
			orb.position = Vector3(0, 1.18, .25)
			warning.add_child(orb)
			var toss := orb.create_tween()
			toss.tween_property(orb, "position", Vector3(0, 1.8, locked_mark * .60), winding * .6).set_trans(Tween.TRANS_SINE)
			toss.tween_property(orb, "position", Vector3(0, .16, locked_mark), winding * .4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"beats":
			for index in 2:
				var shell := MeshInstance3D.new()
				var note := SphereMesh.new()
				note.radius = .13
				note.height = .26
				shell.name = "DrumBeat%d" % index
				shell.mesh = note
				shell.material_override = _material(Color(color, .92))
				shell.position = Vector3(-.39 if index == 0 else .39, 1.8, .1)
				shell.visible = false
				warning.add_child(shell)
		"root_fork":
			for root_mark in 3:
				var glint := MeshInstance3D.new()
				var stone := SphereMesh.new()
				stone.radius = .10
				stone.height = .20
				glint.mesh = stone
				glint.material_override = _material(Color(color, .89))
				glint.position = Vector3(0, .7 + .18 * root_mark, .29 - .26 * root_mark)
				glint.scale = Vector3.ONE * .25
				warning.add_child(glint)
				var spark := glint.create_tween()
				spark.tween_interval(winding * .19 * root_mark)
				spark.tween_property(glint, "scale", Vector3.ONE, winding * .27)
	_decorate_wave04(pattern,color)

func _footprint_center(poly: PackedVector2Array) -> Vector2:
	var mid := Vector2.ZERO
	for v in poly:
		mid += v
	return mid / float(poly.size())

func _area(shapes: Array[PackedVector2Array]) -> float:
	var sum := 0.0
	for poly in shapes:
		var signed := 0.0
		for i in poly.size():
			signed += poly[i].cross(poly[(i+1)%poly.size()])
		sum += absf(signed) * .5
	return sum

func _bead(at: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = 2.0 * radius
	node.mesh = sphere
	node.material_override = _material(color)
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warning.add_child(node)
	return node

func _circle_feint(at: Vector2, radius: float, color: Color) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = radius * .92
	torus.outer_radius = radius
	var wheel := MeshInstance3D.new()
	var glaze := _material(Color(color,.31))
	wheel.mesh = torus
	wheel.material_override = glaze
	wheel.position = Vector3(at.x,.028,at.y)
	wheel.scale.y = .12
	wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warning.add_child(wheel)
	var fade := wheel.create_tween()
	fade.tween_interval(winding * .23)
	fade.tween_property(glaze,"albedo_color",Color(color,0),winding*.49)
	fade.tween_callback(wheel.queue_free)

func _decorate_wave04(pattern: String, color: Color) -> void:
	match pattern:
		"scatter":
			for poly in locked_shapes:
				var at := _footprint_center(poly)
				var stone := _bead(Vector3(at.x,1.38,at.y),.095,Color("ffe0a1"))
				var fall := stone.create_tween()
				fall.tween_interval(winding * .38)
				fall.tween_property(stone,"position:y",.13,winding*.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"storm_stripes":
			var left: Array[PackedVector2Array] = [Rules.quiet_stripe(float(profile.radius),float(profile.half_width),-1.0)]
			var right: Array[PackedVector2Array] = [Rules.quiet_stripe(float(profile.radius),float(profile.half_width),1.0)]
			var l := _clip_to_pocket(left)
			var rr := _clip_to_pocket(right)
			quiet_shapes = l if _area(l) > _area(rr) else rr
			for poly in quiet_shapes:
				_ground_shape(poly,Color("d6ffff"),.15,.54)
			if not quiet_shapes.is_empty():
				var mid := _footprint_center(quiet_shapes[0])
				var quiet := Label3D.new()
				quiet.text = "QUIET"
				quiet.outline_size = 9
				quiet.font_size = 26
				quiet.pixel_size = .007
				quiet.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				quiet.modulate = Color("dcfff6")
				quiet.position = Vector3(mid.x,.42,mid.y)
				warning.add_child(quiet)
		"ripples":
			for at: Vector2 in [Vector2(-1.55,locked_mark), Vector2(.0,locked_mark+1.36)]:
				if not Rules.hit(locked_shapes,at):
					decoy_spots.append(at)
					_circle_feint(at,float(profile.half_width)*.73,Color("e0d0ff"))
		"hedge_fan":
			for poly in locked_shapes:
				var at := _footprint_center(poly)
				for i in 3:
					var step := at * (.42 + .31 * float(i))
					_bead(Vector3(step.x,.26+.21*float(i),step.y),.07,color)
		"vein_tracks":
			for i in 6:
				var spark := _bead(Vector3(sin(i*.7)*.17,.06,locked_mark*float(i+1)/6.0),.085,color)
				spark.scale = Vector3.ONE*.12
				var ignite := spark.create_tween()
				ignite.tween_interval(winding*.09*i)
				ignite.tween_property(spark,"scale",Vector3.ONE,winding*.20)
		"dust_funnel":
			for i in 5:
				var at := (i - 2) * .18
				var thread := _bead(Vector3(at,.36 + i*.045,locked_mark*1.24 + .31),.051,color)
				var curl := thread.create_tween()
				curl.tween_property(thread,"position",Vector3(at*.18,.12 + i*.02,.28),winding*.94).set_trans(Tween.TRANS_SINE)

func _drum_count_in() -> void:
	if not is_instance_valid(warning):
		return
	var progress := 1.0 - winding / float(profile.windup)
	var due := 0 if progress < .25 else (1 if progress < .54 else 2)
	if due > phase_ticks:
		phase_ticks = due
		game.sfx.play("regional_drum")
	var a: Node3D = warning.get_node("DrumBeat0")
	var b: Node3D = warning.get_node("DrumBeat1")
	a.visible = (progress >= .25 and progress < .46) or progress >= .81
	b.visible = progress >= .54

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

func _ground_shape(points: PackedVector2Array, color: Color, fill_alpha: float = .51, border_alpha: float = .93) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material(Color(color, fill_alpha)))
	for i in Geometry2D.triangulate_polygon(points):
		mesh.surface_add_vertex(Vector3(points[i].x, 0.0, points[i].y))
	mesh.surface_end()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material(Color(color.lightened(.45), border_alpha)))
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
	game.sfx.play(CUE.get(profile.pattern, "boom"))
	if profile.pattern == "dash":
		var wake_side := Vector3(locked_axis.z, 0.0, -locked_axis.x)
		for i in 4:
			var t := float(i + 1) / 5.0
			game.combat.burst(home + locked_axis * (t * float(profile.radius)) + wake_side * .33 + Vector3.UP * .26, Color("c8ddf1"), 5, .7)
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
