extends CharacterBody3D
## Base for anything that fights: player, allies, enemies.

signal died(unit)

const Data := preload("res://scripts/data.gd")
const LabelCull := preload("res://scripts/label_cull.gd")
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
## Hit pause: this actor's drawn pose freezes for a moment. Simulation and time scale run on.
var hold := 0.0
var _hold_rest := 0.0
var _hold_drawn := false

const HIT_HOLD := 0.055
const HEAVY_HOLD := 0.09
## Breathing space after a hold, so rapid hits cannot freeze an actor solid.
const HOLD_GAP := 0.15

func hit_hold(seconds: float) -> void:
	if _hold_rest > 0.0 or (is_instance_valid(game) and bool(game.options.get("reduced_motion", false))):
		return
	hold = seconds
	_hold_rest = seconds + HOLD_GAP
	_hold_drawn = false

## True while the current sprite frame should stay. The first held tick still draws, so the struck pose shows.
func pose_held() -> bool:
	if hold <= 0.0:
		return false
	if not _hold_drawn:
		_hold_drawn = true
		return false
	return true

## Enemy/NPC sprite shadow profile (draw ratchet 2026-12-19): billboard
## actor sprites are the sole grounding (no blob shadows), so near actors
## keep their double-sided cast; beyond SHADOW_RANGE the silhouette is
## unreadable yet still redraws into both sun shadow splits (36 m max,
## scripts/main.gd). Large actors (boss/guardian scale) cast to the full
## sun range. QA 2026-12-21 draw ceilings: 24 -> 20 m (visible
## ground ends ~21 m north; paired --shot orchard/roots/fogwood
## draws down, screenshot diff inside animation noise).
## Callers pass squared distance to the player each tick;
## assignment only on change, so steady state costs one compare.
const SHADOW_RANGE := 20.0
const SHADOW_RANGE_LARGE := 36.0

static func apply_shadow_profile(s: Sprite3D, dist_sq: float, large := false) -> void:
	var range_m := SHADOW_RANGE_LARGE if large else SHADOW_RANGE
	if dist_sq <= range_m * range_m:
		if s.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED:
			s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	elif s.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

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
	plate.visible = false # wave 42: shown only when a foe sets plate text
	plate.add_to_group("nameplate") # wave 79: Alt+V sweep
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
	# Direct hits only: damage over time has no source and never pauses anyone.
	if source != null and dealt > 0.0:
		var weight := HEAVY_HOLD if hp <= 0.0 or tag.ends_with("!") else HIT_HOLD
		hit_hold(weight)
		if source != self and source.has_method("hit_hold"):
			source.hit_hold(weight)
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
	if hold <= 0.0:
		flash = maxf(0.0, flash - delta)
	hold = maxf(0.0, hold - delta)
	_hold_rest = maxf(0.0, _hold_rest - delta)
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
		tint = Color(3.0, 3.0, 3.0) if sprite.shaded else Color(1.0, 0.45, 0.4)  # unshaded clamps at 1: blink warm red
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
