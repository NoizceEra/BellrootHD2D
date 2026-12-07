extends "res://scripts/unit.gd"

var kind := "imp"
var home := Vector3.ZERO
var damage := 8.0
var speed := 2.0
var xp := 20
var fly := 0.0
var target: Node3D
var taunt := 0.0
var attack_cd := 1.0
var slam_cd := 5.0
var winding := 0.0
var respawn := 0.0
var anim := 0.0
var dying := 0.0
var level := 1
var facing := 0
var cell := 96
var rule_cd := 3.0

func make_elite() -> void:
	title = "Elder " + title
	max_hp *= 2.0
	hp = max_hp
	damage *= 1.3
	xp *= 3
	sprite_scale *= 1.3
	sprite.scale = Vector3.ONE * sprite_scale
	plate.position.y *= 1.3

## Sheets from tools/render_enemies.py, laid out like the hero sheets.
static var _frames := {}
static var _sheets := {}
const Lite := preload("res://scripts/lite.gd")

## Phones keep each monster sheet at half size: a quarter of the memory.
static func sheet_of(id: String) -> Texture2D:
	if not _sheets.has(id):
		var sheet: Texture2D = load("res://art/enemies/%s.png" % id)
		if Lite.on():
			var img := sheet.get_image()
			img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_NEAREST)
			sheet = ImageTexture.create_from_image(img)
		_sheets[id] = sheet
	return _sheets[id]

static func frame_of(id: String, dir: int, col: int) -> AtlasTexture:
	var key := "%s/%d/%d" % [id, dir, col]
	if not _frames.has(key):
		var sheet := sheet_of(id)
		var size := sheet.get_height() / 8
		var t := AtlasTexture.new()
		t.atlas = sheet
		t.region = Rect2(col * size, dir * size, size, size)
		_frames[key] = t
	return _frames[key]

## Monsters above level 1 are tougher, hit harder and are worth more.
func init(id: String, at: Vector3, lvl := 1) -> void:
	kind = id
	team = "foe"
	level = lvl
	var e: Dictionary = Data.ENEMIES[id]
	title = e.name
	element = e.element
	weak = e.weak
	max_hp = roundf(e.hp * Data.foe_hp_mult(lvl, e.has("guardian")))
	hp = max_hp
	damage = e.dmg * Data.foe_dmg_mult(lvl)
	speed = e.speed
	xp = int(e.xp * (1.0 + 0.18 * (lvl - 1)))
	fly = e.fly
	home = at
	position = at
	anim = randf() * 10.0
	var first := frame_of(id, 0, 0)
	cell = int(first.region.size.x)
	var pixel := 0.025 * 96.0 / cell
	build_body(first, e.size, pixel)
	# Rootwild sheets have extra lower padding for the strike / flap silhouettes.
	var feet_padding := (22.0 if kind == "cloudray" else 16.5) if e.get("wild", false) else 9.0
	sprite.offset = Vector2(0, cell * (0.5 - feet_padding / 96.0))
	plate.position.y = 1.9 * e.size
	if Lite.on():       # phones skip drawing the far crowd
		sprite.visibility_range_end = 40.0
		plate.visibility_range_end = 30.0

func is_guardian() -> bool:
	return Data.ENEMIES[kind].has("guardian")

func is_discord() -> bool:
	return Data.ENEMIES[kind].has("discord")

## The unstable rule each Discord brings to a fight.
func discord_rule() -> void:
	match kind:
		"snarl":     # burrows, then bursts up beside its prey
			rule_cd = 6.0
			game.combat.burst(global_position + Vector3(0, 0.2, 0), Color("8a5a7a"), 40, 3.0)
			global_position = target.global_position + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 1.6
			game.combat.enemy_slam(self, global_position, 1.8, damage * 1.3, 0.7)
		"shrill":    # a screech that slows every frog nearby
			rule_cd = 7.0
			game.combat.ring(global_position, 5.0, Color("78fff0"), 0.6)
			game.sfx.play("deny")
			for f in game.frogs():
				if f.alive and f.global_position.distance_to(global_position) < 5.0:
					f.apply_status("slow", 2.5)
		"knell":     # a toll that wears down anyone standing close
			rule_cd = 1.2
			game.combat.ring(global_position, 3.0, Color("ffbe3c"), 0.5)
			for f in game.frogs():
				if f.alive and f.global_position.distance_to(global_position) < 3.0:
					f.take_damage(damage * 0.3, "none", self)

## Each guardian fights in the manner of its region.
func _special() -> void:
	var at: Vector3 = target.global_position
	match kind:
		"fogwarden":      # slips through the fog to your side
			game.combat.burst(global_position + Vector3(0, 1, 0), Color("c8b8ff"), 40, 3.0)
			global_position = at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 2.4
			game.combat.enemy_slam(self, at, 2.8, damage * 2.0, 1.2)
		"rimewarden":     # a wide ring of frost around itself
			game.combat.enemy_slam(self, global_position, 4.6, damage * 1.8, 1.3)
		"stormwarden":    # three strikes at once
			for off in [Vector3.ZERO, Vector3(3.2, 0, 1.4), Vector3(-3.2, 0, -1.4)]:
				game.combat.enemy_slam(self, at + off, 2.0, damage * 2.0, 1.1)
		_:
			game.combat.enemy_slam(self, at, 2.8, damage * 2.2, 1.2)

func reset() -> void:
	_wild_clear()
	rule_cd = 3.0
	alive = true
	hp = max_hp
	statuses.clear()
	target = null
	global_position = home
	visible = true
	winding = 0.0
	dying = 0.0
	flash = 0.0
	sprite.rotation.z = 0.0
	sprite.scale = Vector3.ONE * sprite_scale

func on_hurt(source: Node) -> void:
	if source is Node3D and target == null:
		target = source

func _die_anim(delta: float) -> void:
	if dying <= 0.0:
		return
	dying -= delta
	var t := clampf(dying / 0.5, 0.0, 1.0)
	sprite.scale = Vector3(2.0 - t, t, 1.0) * sprite_scale
	sprite.modulate = base_tint.lerp(Color(3, 3, 3), t)
	if dying <= 0.0:
		visible = false

func _physics_process(delta: float) -> void:
	if not alive:
		if wild_timer > 0.0:
			_wild_clear()
		_die_anim(delta)
		if not is_guardian():
			respawn -= delta
			if respawn <= 0.0:
				reset()
		return
	# far-off monsters sleep
	if target == null and global_position.distance_to(game.player.global_position) > 28.0:
		return
	tick_statuses(delta)
	if not alive:
		return
	anim += delta
	var frozen := has_status("freeze") or has_status("stun")
	var moving := velocity.length() > 0.1
	var col := 4 + int(anim * 9.0) % 6 if moving else int(anim * (7.0 if fly > 0.0 else 3.0)) % 4
	if winding > 0.0 or wild_timer > 0.0:
		col = 11
	elif attack_pose > 0.0:
		col = 12 if attack_pose > 0.15 else 13
	elif flash > 0.0:
		col = 14
	if target != null and not frozen:
		var to_target: Vector3 = target.global_position - global_position
		facing = Pixel.dir_from(Vector2(to_target.x, to_target.z))
	elif moving:
		facing = Pixel.dir_from(Vector2(velocity.x, velocity.z))
	if not frozen:
		sprite.texture = frame_of(kind, facing, col)
	sprite.position.y = fly + (sin(anim * 3.0) * 0.12 if fly > 0.0 and not frozen else 0.0)
	var selected: bool = game.target == self
	var near: bool = global_position.distance_to(game.player.global_position) < 9.0
	plate.text = "%s  Lv%d" % [title, level] if selected else ("|".repeat(ceili(hp / max_hp * 12.0)) if near and hp < max_hp else "")
	plate.modulate = Color("ffd84a") if selected else (Color("e07aff") if is_discord() else Color("ff6a5a"))
	taunt = maxf(0.0, taunt - delta)
	if target == null or not target.alive:
		target = null
		for f in game.frogs():
			if f.alive and global_position.distance_to(f.global_position) < (8.0 if is_guardian() else 5.0) * Weather.aggro_mult(local_weather()) * game.chorling_aggro():
				target = f
				break
	if target != null and global_position.distance_to(home) > 13.0:
		# leash: walk home and recover
		target = null
		hp = max_hp
	separate(game.enemies_near(global_position) + game.frogs(), delta)
	if not can_act():
		velocity = Vector3.ZERO
		if wild_timer > 0.0:
			_wild_clear()
		return
	if wild_timer > 0.0:
		if not is_instance_valid(target) or not target.alive:
			_wild_clear()
			return
		wild_timer -= delta
		if wild_timer <= 0.0:
			_wild_resolve()
		return
	if target != null and WILD_ATTACKS.has(kind):
		var spec: Dictionary = WILD_ATTACKS[kind]
		rule_cd = maxf(0.0, rule_cd - delta)
		if rule_cd == 0.0 and global_position.distance_to(target.global_position) <= spec.reach:
			rule_cd = spec.recovery
			_wild_begin(target.global_position)
			return
	attack_cd -= delta
	slam_cd -= delta
	if is_discord() and target != null:
		rule_cd -= delta
		if rule_cd <= 0.0:
			discord_rule()
	if winding > 0.0:
		winding -= delta
		return
	var goal: Vector3 = target.global_position if target != null else home
	var to := goal - global_position
	to.y = 0
	var reach := 0.7 + sprite_scale * 0.5
	velocity = Vector3.ZERO
	if is_guardian() and target != null and slam_cd <= 0.0:
		slam_cd = 7.0
		winding = 1.3
		_special()
		return
	if to.length() > (reach if target != null else 0.2):
		if attack_pose <= 0.0:
			velocity = to.normalized() * speed * speed_mult() * (Weather.fly_mult(local_weather()) if fly > 0.0 else 1.0)
			move_and_slide()
			position.y = 0.0
	elif target != null and attack_cd <= 0.0:
		attack_cd = 1.8
		attack_pose = 0.35
		var lunge := create_tween()
		lunge.tween_property(sprite, "position:x", to.normalized().x * 0.35, 0.1)
		lunge.tween_property(sprite, "position:x", 0.0, 0.18)
		target.take_damage(damage, element, self)
		game.combat.burst(target.global_position + Vector3(0, 0.7, 0), Data.COLORS[element], 10)

## Rootwild has three shape-readable attacks. The same frozen footprint is used for
## the warning and the hit test; re-aiming during a tell would make dodging unfair.
const WILD_ATTACKS := {
	"lanternsnail": {"reach": 3.1, "width": 2.35, "wind": 1.05, "recovery": 5.2, "damage": 1.07, "color": Color("ffc556"), "status": "", "duration": 0.0},
	"rimehare": {"reach": 5.8, "width": 1.65, "wind": 0.88, "recovery": 4.7, "damage": 0.90, "color": Color("a2efff"), "status": "freeze", "duration": 0.85},
	"cloudray": {"reach": 6.0, "width": 0.82, "wind": 0.93, "recovery": 4.9, "damage": 1.0, "color": Color("e5a2ff"), "status": "slow", "duration": 1.3},
}

var wild_timer := 0.0
var wild_at := Vector3.ZERO
var wild_dir := Vector2.RIGHT
var wild_warning: Node3D
var wild_guard := 0.0

func _wild_clear() -> void:
	if is_instance_valid(wild_warning):
		wild_warning.queue_free()
	wild_warning = null
	if wild_guard > 0.0:
		shield = maxf(0.0, shield - wild_guard)
	wild_guard = 0.0
	wild_timer = 0.0

func _wild_begin(at: Vector3) -> void:
	var w: Dictionary = WILD_ATTACKS[kind]
	wild_timer = w.wind
	velocity = Vector3.ZERO
	wild_at = global_position
	var dir2 := Vector2(at.x - wild_at.x, at.z - wild_at.z)
	wild_dir = Vector2.RIGHT if dir2.length_squared() < 0.01 else dir2.normalized()
	if kind == "rimehare":
		wild_at = at
	elif kind == "lanternsnail":
		wild_guard = max_hp * 0.16
		shield += wild_guard
	var hint := MeshInstance3D.new()
	hint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hint.material_override = game.combat.glow(w.color, 0.52, 0.31)
	if kind == "cloudray":
		var strip := BoxMesh.new()
		strip.size = Vector3(w.width * 2.0, 0.027, w.reach)
		hint.mesh = strip
	else:
		var disk := CylinderMesh.new()
		disk.top_radius = w.width
		disk.bottom_radius = w.width
		disk.height = 0.027
		hint.mesh = disk
	add_child(hint)
	hint.top_level = true
	wild_warning = hint
	hint.global_position = wild_at + Vector3(0, 0.09, 0)
	if kind == "cloudray":
		var v := Vector3(wild_dir.x, 0, wild_dir.y)
		hint.global_position += v * (w.reach * 0.5)
		hint.look_at(hint.global_position + v)
	game.sfx.play("deny")

func _wild_contains(at: Vector3) -> bool:
	var p := Vector2(at.x - wild_at.x, at.z - wild_at.z)
	var w: Dictionary = WILD_ATTACKS[kind]
	if kind == "cloudray":
		var along := p.dot(wild_dir)
		return along >= 0.0 and along <= w.reach and absf(p.cross(wild_dir)) <= w.width
	return p.length_squared() <= w.width * w.width

func _wild_resolve() -> void:
	var w: Dictionary = WILD_ATTACKS[kind]
	_wild_clear()
	attack_pose = 0.34
	attack_cd = maxf(attack_cd, 0.65)
	if kind == "cloudray":
		var v := Vector3(wild_dir.x, 0, wild_dir.y)
		for i in range(1, 4):
			game.combat.burst(wild_at + v * w.reach * i / 4.0 + Vector3(0, 0.55, 0), w.color, 8, 1.4)
	else:
		game.combat.ring(wild_at, w.width, w.color, 0.26)
		game.combat.burst(wild_at + Vector3(0, 0.25, 0), w.color, 18, 2.3)
	game.sfx.play("arrow" if kind == "cloudray" else "boom")
	for f in game.frogs():
		if f.alive and _wild_contains(f.global_position):
			f.take_damage(damage * w.damage, element, self)
			if f.alive and w.status != "":
				f.apply_status(w.status, w.duration)
