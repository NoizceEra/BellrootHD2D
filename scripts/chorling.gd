extends Node3D
## A Chorling. Waits in its home region until befriended; the one you walk with helps in its own way.

const Data := preload("res://scripts/data.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Profiles := preload("res://scripts/chorling_profiles.gd")
const Lite := preload("res://scripts/lite.gd")
const LabelCull := preload("res://scripts/label_cull.gd")

var game: Node
var id := "drizzlet"
var sprite := Sprite3D.new()
var plate := Label3D.new()
var anim := 0.0
var act_cd := 2.0
var skill_anim := 0.0
var facing := 0
var last_col := -1
var last_dir := -1
var assist_probe := 0.0
const ASSIST_INTERVAL := .2

func _ready() -> void:
	Enemy.setup_sprite(sprite, Enemy.frame_of(id, 0, 0))
	var cell:float=sprite.texture.get_height()
	sprite.pixel_size = 0.022*96.0/cell
	sprite.offset = Vector2(0,cell*(0.5-9.0/96.0))
	if Lite.on():
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sprite.visibility_range_end=40.0
		plate.visibility_range_end=11.0
	sprite.modulate=Data.CHORLINGS[id].get("tint",Color.WHITE)
	add_child(sprite)
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	plate.font_size = 30
	plate.outline_size = 10
	plate.pixel_size = 0.006
	plate.text = Data.CHORLINGS[id].name
	plate.modulate = Data.CHORLINGS[id].color
	plate.position.y = 1.25
	plate.add_to_group("nameplate") # wave 79: Alt+V sweep
	add_child(plate)
	position = Data.CHORLINGS[id].spot

func friend() -> bool:
	return id in game.flags.chorlings

func following() -> bool:
	if is_instance_valid(game.shared_presence) and game.shared_presence.chorling_authority and game.shared_presence.uses_authoritative_movement():
		return game.shared_presence.shared_companion()==id
	return friend() and game.flags.companion == id

func _process(delta: float) -> void:
	# befriended Chorlings you are not walking with rest out of sight
	var shared:bool=is_instance_valid(game.shared_presence) and game.shared_presence.chorling_authority and game.shared_presence.uses_authoritative_movement()
	visible = following() if shared else (not friend() and game.chorling_available(id)) or following()
	# Wave 42: wild Chorlings cast double-sided at any distance
	# (5/3/5 casters at 24-50 m per census spot); same 24 m profile
	# as enemies/town NPCs. Lite keeps its authored shadow-off.
	if visible and not Lite.on():
		Enemy.apply_shadow_profile(sprite, global_position.distance_squared_to(game.player.global_position))
	if not game.started or get_tree().paused:
		return
	# Resting friends retain and recover their own cooldowns; swapping cannot reset them.
	if friend():
		act_cd=maxf(0.0,act_cd-delta)
	if not visible:
		return
	if not following() and global_position.distance_squared_to(game.player.global_position)>1600.0:
		return
	anim += delta
	skill_anim=maxf(0.0,skill_anim-delta)
	var move := Vector3.ZERO
	if following():
		var heading:Vector3=game.player.velocity
		heading.y=0.0
		var offset:=Vector3(.9,0,.7) if heading.length_squared()<.1 else -heading.normalized()*1.25+Vector3(-heading.z,0,heading.x).normalized()*.6
		var destination:Vector3=game.player.global_position+offset
		var to:Vector3=destination-global_position
		if to.length()>10.0 or absf(to.y)>1.5:
			global_position=destination
		elif to.length()>0.35:
			move=to.normalized()*minf(to.length()*3.0,9.0)
			global_position+=move*delta
		assist_probe=maxf(0.0,assist_probe-delta)
		if Profiles.stance(game.flags)=="auto" and act_cd<=0.0 and assist_probe<=0.0001:
			assist_probe=ASSIST_INTERVAL
			assist()
	else:
		position = Data.CHORLINGS[id].spot
	var look: Vector3 = move if move.length() > 0.2 else game.player.global_position - global_position
	var col := 4 + int(anim * 9.0) % 6 if move.length() > 0.2 else int(anim * 5.0) % 4
	if look.length_squared()>.04:
		facing=Pixel.dir_from(Vector2(look.x,look.z))
	if skill_anim>0.0:
		col=10+clampi(int((.48-skill_anim)/.12),0,3)
	if col!=last_col or facing!=last_dir:
		sprite.texture=Enemy.frame_of(id,facing,col)
		last_col=col
		last_dir=facing
	sprite.position.y=absf(sin(anim*4.0))*.09
	var awakened:bool=game.shared_presence.shared_chorling_awakened(id) if shared else Profiles.LivingWorld.evolved(game.flags,id)
	sprite.scale=Vector3.ONE*(1.12 if awakened else 1.0)
	sprite.modulate=Data.CHORLINGS[id].get("tint",Color.WHITE).lerp(Profiles.LivingWorld.awakening_color(id),.38 if awakened else 0.0)
	plate.visible=LabelCull.plates_shown and not following()

func assist()->bool:
	if not following() or not game.player.alive or act_cd>0.0:
		return false
	# Shared movement/combat is server-owned; do not introduce client-side damage there.
	if is_instance_valid(game.shared_presence) and game.shared_presence.uses_authoritative_movement():
		return false
	_help(0.0)
	if act_cd<=0.0:
		return false
	skill_anim=.48
	if Profiles.record_assist(game.flags,id):
		var n:=Profiles.bond(game.flags,id)
		if n in [10,30]:
			game.hud.toast("%s: %s bond" % [Profiles.display_name(game.flags,id),Profiles.rank(game.flags,id)])
		# Checkpoint every five assists, plus ordinary game saves. Avoid a disk write on every hit.
		if n%5==0:
			game.save_game()
	return true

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
		var foe: Node3D = _near_foe()
		if foe != null:
			act_cd = 4.0
			game.combat.burst(foe.global_position + Vector3(0, 0.8, 0), Color("7ac8ff"), 24, 2.5)
			foe.apply_status("slow", 2.5)
			foe.take_damage(6.0 + game.player.level, "ice", self)
	elif id=="lilychime":
		if game.in_combat() and game.player.mana<game.player.max_mana*.5:
			act_cd=12.0
			game.player.mana=minf(game.player.max_mana,game.player.mana+game.player.max_mana*.12)
			game.combat.burst(game.player.global_position+Vector3(0,1,0),Color("b3eac5"),16,1.4)
	elif id == "mossbell":
		var hurt: Node = game.most_wounded()
		if hurt != null and hurt.hp < hurt.max_hp:
			act_cd = 5.0
			hurt.heal(10.0 + game.player.level)
			game.combat.burst(hurt.global_position + Vector3(0, 1.0, 0), Color("b8e07a"), 18, 1.5)
	elif id in ["cindersong", "knockroot", "thundersnoot", "glimmermoth"]:
		var foe: Node3D = _near_foe()
		if foe == null:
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
					if e.target==null:
						continue
					e.apply_status("break", 4.0)
					game.combat.burst(e.global_position + Vector3(0, 1.0, 0), Color("e0c8ff"), 14, 1.5)

func _near_foe()->Node3D:
	var target:Node3D=game.ally_target()
	if is_instance_valid(target) and target.global_position.distance_to(global_position)<=9.0:
		return target
	var best:Node3D
	var distance:=81.0
	for foe in game.combat.foes_in(global_position,9.0):
		if foe.target!=null:
			var d:float=foe.global_position.distance_squared_to(global_position)
			if d<distance:
				best=foe
				distance=d
	return best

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
