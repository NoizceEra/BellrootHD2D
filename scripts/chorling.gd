extends Node3D
## A Chorling. Waits in its home region until befriended; the one you walk with helps in its own way.

const Data := preload("res://scripts/data.gd")
const Enemy := preload("res://scripts/enemy.gd")

var game: Node
var id := "drizzlet"
var sprite := Sprite3D.new()
var plate := Label3D.new()
var anim := 0.0
var act_cd := 2.0

func _ready() -> void:
	Enemy.setup_sprite(sprite, Enemy.frame_of(id, 0, 0))
	sprite.pixel_size = 0.022
	sprite.offset = Vector2(0, 96 * 0.5 - 9)
	add_child(sprite)
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	plate.font_size = 30
	plate.outline_size = 10
	plate.pixel_size = 0.006
	plate.text = Data.CHORLINGS[id].name
	plate.modulate = Data.CHORLINGS[id].color
	plate.position.y = 1.25
	add_child(plate)
	position = Data.CHORLINGS[id].spot

func friend() -> bool:
	return id in game.flags.chorlings

func following() -> bool:
	return game.flags.companion == id

func _process(delta: float) -> void:
	# befriended Chorlings you are not walking with rest out of sight
	visible = not friend() or following()
	if not game.started or get_tree().paused or not visible:
		return
	anim += delta
	var move := Vector3.ZERO
	if friend():
		var to: Vector3 = game.player.global_position + Vector3(0.9, 0, 0.7) - global_position
		to.y = 0
		if to.length() > 12.0:
			global_position += to
		elif to.length() > 0.35:
			move = to.normalized() * minf(to.length() * 3.0, 7.0)
			global_position += move * delta
		_help(delta)
	else:
		position = Data.CHORLINGS[id].spot
	var look: Vector3 = move if move.length() > 0.2 else game.player.global_position - global_position
	var col := 4 + int(anim * 9.0) % 6 if move.length() > 0.2 else int(anim * 5.0) % 4
	sprite.texture = Enemy.frame_of(id, Pixel.dir_from(Vector2(look.x, look.z)), col)
	sprite.position.y = absf(sin(anim * 4.0)) * 0.12

## The active companion only helps the living frog party. Skills have distinct cooldowns.
func _help(delta: float) -> void:
	act_cd -= delta
	if act_cd > 0.0 or not game.player.alive:
		return
	if id == "puffernote":
		_gust_guard()
	elif id == "hushcap":
		_hushing_spores()
	elif id == "drizzlet":
		var foe: Node3D = game.ally_target()
		if foe != null and foe.global_position.distance_to(global_position) < 9.0:
			act_cd = 4.0
			game.combat.burst(foe.global_position + Vector3(0, 0.8, 0), Color("7ac8ff"), 24, 2.5)
			foe.apply_status("slow", 2.5)
			foe.take_damage(6.0 + game.player.level, "ice", self)
	elif id == "mossbell":
		var hurt: Node = game.most_wounded()
		if hurt != null and hurt.hp < hurt.max_hp:
			act_cd = 5.0
			hurt.heal(10.0 + game.player.level)
			game.combat.burst(hurt.global_position + Vector3(0, 1.0, 0), Color("b8e07a"), 18, 1.5)
	elif id in ["cindersong", "knockroot", "thundersnoot", "glimmermoth"]:
		var foe: Node3D = game.ally_target()
		if foe == null or foe.global_position.distance_to(global_position) > 9.0:
			return
		var at := foe.global_position + Vector3(0, 0.8, 0)
		var level: int = game.player.level
		match id:
			"cindersong":
				act_cd = 1.6
				game.combat.zap(global_position + Vector3(0, 0.6, 0), at, Color("ff8a3a"))
				foe.take_damage(4.0 + level * 0.7, "fire", self)
			"knockroot":
				act_cd = 7.0
				game.combat.ring(foe.global_position, 1.3, Color("e0b888"))
				foe.apply_status("stun", 1.0)
				foe.apply_status("break", 4.0)
				foe.take_damage(5.0 + level, "steel", self)
			"thundersnoot":
				act_cd = 9.0
				game.combat.zap(at + Vector3(0, 6, 0), at, Color("ffe34a"))
				game.shake(0.15)
				foe.take_damage(24.0 + level * 3.0, "lightning", self)
			"glimmermoth":
				act_cd = 6.0
				for e in game.combat.foes_in(foe.global_position, 4.0):
					e.apply_status("break", 4.0)
					game.combat.burst(e.global_position + Vector3(0, 1.0, 0), Color("e0c8ff"), 14, 1.5)

## A small, non-stacking barrier. Only trigger after damage in a nearby fight.
func _gust_guard() -> void:
	var player: Node3D = game.player
	if player.since_hurt > 3.5 or player.hp >= player.max_hp or player.shield > 0.0:
		return
	var foes: Array = game.combat.foes_in(player.global_position, 6.0)
	if not foes.any(func(foe): return foe.target != null):
		return
	act_cd = 10.0
	player.shield = minf(20.0, 8.0 + 0.24 * player.level)
	game.combat.ring(player.global_position, 1.1, Color("9fe6c0"), 0.55)
	game.combat.burst(player.global_position + Vector3(0, 0.65, 0), Color("d7fff0"), 10, 1.2)

## No damage and no aggro: this only buys breathing room once enemies engage.
func _hushing_spores() -> void:
	var player: Node3D = game.player
	var foes: Array = game.combat.foes_in(player.global_position, 3.8).filter(func(foe): return foe.target != null)
	if foes.is_empty():
		return
	foes.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.global_position.distance_squared_to(player.global_position) < b.global_position.distance_squared_to(player.global_position))
	act_cd = 9.0
	game.combat.ring(player.global_position, 3.8, Color("c8b0ff"), 0.6)
	for i in mini(3, foes.size()):
		var foe: Node3D = foes[i]
		foe.apply_status("stun", 0.7)
		game.combat.burst(foe.global_position + Vector3(0, 0.65, 0), Color("c8b0ff"), 10, 1.1)
