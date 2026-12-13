extends CharacterBody3D
## Base for anything that fights: player, allies, enemies.

signal died(unit)

const Data := preload("res://scripts/data.gd")
const Weather := preload("res://scripts/weather.gd")

var base_tint := Color.WHITE      # regional colouring
var game: Node
var team := "frog"
var title := "Unit"
var element := "none"
var weak := ""
var max_hp := 100.0
var hp := 100.0
var shield := 0.0
var statuses := {}
var alive := true
var sprite := Sprite3D.new()
var plate := Label3D.new()
var burn_tick := 0.0
var sprite_scale := 1.0
var flash := 0.0
var attack_pose := 0.0

static func setup_sprite(s: Sprite3D, texture: Texture2D) -> void:
	s.texture = texture
	s.pixel_size = 0.04
	s.offset = Vector2(0, texture.get_height() / 2.0) if texture!=null else Vector2.ZERO
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

func build_body(texture: Texture2D, size := 1.0, pixel := 0.04) -> void:
	sprite_scale = size
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.1
	shape.shape = capsule
	shape.position.y = 0.55
	add_child(shape)
	setup_sprite(sprite, texture)
	sprite.pixel_size = pixel
	sprite.scale = Vector3.ONE * size
	add_child(sprite)
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.no_depth_test = true
	plate.render_priority = 5
	plate.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	plate.font_size = 30
	plate.outline_size = 10
	plate.pixel_size = 0.006
	plate.position.y = texture.get_height() * pixel * size + 0.3
	add_child(plate)

func has_status(s: String) -> bool:
	return statuses.has(s)

func apply_status(s: String, dur: float) -> void:
	if not alive:
		return
	# the boss shrugs off most of any lockdown
	if sprite_scale > 2.0 and (s == "freeze" or s == "stun"):
		dur *= 0.25
	statuses[s] = maxf(statuses.get(s, 0.0), dur)

## Returns the damage dealt after weakness, resistance and shatter.
func take_damage(amount: float, source_element: String, source: Node = null) -> float:
	if not alive:
		return 0.0
	var mult := 1.0
	var tag := ""
	if weak != "" and source_element == weak:
		mult *= Data.WEAK_MULT
		tag = " weak!"
	elif source_element != "none" and source_element == element:
		mult *= Data.RESIST_MULT
		tag = " resist"
	if has_status("freeze") and source_element != "ice":
		mult *= Data.SHATTER_MULT
		tag = " SHATTER!"
		statuses.erase("freeze")
	if has_status("break"):
		mult *= 1.3
	mult *= Weather.damage_mult(local_weather(), source_element)
	var dealt := amount * mult
	var absorbed := minf(shield, dealt)
	shield -= absorbed
	hp -= dealt - absorbed
	flash = 0.12
	game.float_text(global_position + Vector3(0, plate.position.y - 0.3, 0), str(roundi(dealt)) + tag,
		Data.COLORS[source_element] if team == "foe" else Color("ff5a5a"), 1.4 if tag.ends_with("!") else 1.0)
	on_hurt(source)
	if hp <= 0.0 and not cheat_death():
		hp = 0.0
		alive = false
		statuses.clear()
		died.emit(self)
	return dealt

## The weather where this combatant stands.
func local_weather() -> String:
	return Weather.at(global_position, game.flags.warden)

func cheat_death() -> bool:
	return false

func on_hurt(_source: Node) -> void:
	pass

func heal(amount: float) -> void:
	if alive:
		hp = minf(max_hp, hp + amount)

## Squash, flash and status tint.
func tick_statuses(delta: float) -> void:
	if has_status("burn"):
		burn_tick += delta
		if burn_tick >= 1.0:
			burn_tick = 0.0
			take_damage(5.0, "fire")
	for s in statuses.keys():
		statuses[s] -= delta
		if statuses[s] <= 0.0:
			statuses.erase(s)
	flash = maxf(0.0, flash - delta)
	attack_pose = maxf(0.0, attack_pose - delta)
	var tint := base_tint
	if has_status("freeze"):
		tint = Color(0.45, 0.8, 1.6)
	elif has_status("stun"):
		tint = Color(1.5, 1.4, 0.5)
	elif has_status("burn"):
		tint = Color(1.5, 0.7, 0.45)
	elif has_status("slow"):
		tint = Color(0.7, 0.85, 1.2)
	elif has_status("break"):
		tint = Color(1.4, 0.9, 1.4)
	var quiet:bool=is_instance_valid(game) and bool(game.options.get("reduced_motion",false))
	if flash > 0.0 and not quiet:
		tint = Color(3.0, 3.0, 3.0)
	sprite.modulate = tint
	var squash := 0.0 if quiet else flash / 0.12 * 0.18
	sprite.scale = Vector3(1.0 + squash, 1.0 - squash, 1.0) * sprite_scale

func can_act() -> bool:
	return alive and not has_status("freeze") and not has_status("stun")

func speed_mult() -> float:
	return 0.5 if has_status("slow") else 1.0

## Nudges overlapping combatants apart so sprites stay readable.
func separate(others: Array, delta: float) -> void:
	for o in others:
		if o == self or not o.alive:
			continue
		var away: Vector3 = global_position - o.global_position
		away.y = 0
		var want: float = 0.45 * (sprite_scale + o.sprite_scale)
		var d := away.length()
		if d < want:
			var dir := away / d if d > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
			move_and_collide(dir * minf(want - d, 2.0 * delta))
