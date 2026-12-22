extends "res://scripts/hero.gd"
## A recruitable companion. Follows the player and fights with its own class.

## Calling -> which ability is the ally's occasional special.
const SPECIAL := {"bellstaff": 2, "bow": 1, "blades": 1, "hammer": 3, "windhook": 1, "orra": 2, "rook": 1, "rowan": 3, "marl": 3, "vega": 3}
const MELEE := ["blades", "hammer", "windhook", "rook"]
const Skills = preload("res://scripts/skills.gd")

var recruited := false
var slot := 0
var cd := 0.0
var special_cd := 3.0
var down_time := 0.0
var home := Vector3.ZERO
## Always the level of the frog who recruits.
var level := 1

func init(id: String, at: Vector3) -> void:
	apply_class(id)
	home = at
	position = at
	max_hp = Data.companion_def(id).hp
	hp = max_hp
	match_level(true)
	build_hero()

## Health and damage grow as a player's would, including what attribute points would have added.
func match_level(refill := false) -> void:
	level = game.player.level if game.player != null else 1
	var old_max: float = max_hp
	var old_hp: float = hp
	var growth:=Skills.growth_level(level)
	max_hp = roundf((Data.companion_def(class_id).hp + (growth - 1) * 15.0) * (1.0 + 0.02 * (growth - 1)))
	# Never heal an injured ally to full merely because the player leveled.
	# Scale the same HP fraction onto the higher ceiling; preserve downed HP=0.
	hp = max_hp if refill else (clampf(old_hp / old_max, 0.0, 1.0) * max_hp if old_max > 0.0 else minf(old_hp, max_hp))

func power() -> float:
	var growth:=Skills.growth_level(level)
	return (1.0 + (growth - 1) * 0.1) * (1.0 + 0.025 * (growth - 1))

func _physics_process(delta: float) -> void:
	# A species companion waits offstage until their ask is promised
	# (Orra: orra_ask_promised); recruited always shows.
	var gate: String = Data.companion_def(class_id).get("gate", "")
	visible = recruited or gate.is_empty() or gate in game.flags.get("chests", [])
	if not visible:
		return
	tick_statuses(delta)
	var c: Dictionary = Data.companion_def(class_id)
	if level != game.player.level:
		match_level(false)
	var hp_pct: int = roundi(clampf(hp / maxf(1.0, max_hp), 0.0, 1.0) * 100.0)
	plate.text = ("Lv%d  %d%% HP" % [level, hp_pct] if alive else "DOWN  %.0fs" % maxf(0.0, 14.0 - down_time)) if recruited else "%s - %s  Lv%d" % [title, c.title, level]
	plate.modulate = Data.COLORS[element]
	plate.visible = LabelCull.plates_shown and (recruited or global_position.distance_to(game.player.global_position) < 4.0)
	if not recruited:
		animate(delta, false)
		return
	if not alive:
		sprite.rotation.z = PI / 2.0
		down_time += delta
		if down_time > 14.0:
			revive(0.5)
		return
	cd -= delta
	special_cd -= delta
	if game.ally_target() == null:
		hp = minf(max_hp, hp + max_hp * 0.04 * delta)
	var player: Node3D = game.player
	var offsets := [Vector3(-1.7, 0, 0.8), Vector3(-1.5, 0, -0.9), Vector3(-2.8, 0, 0.0)]
	var goal: Vector3 = player.global_position + offsets[slot % 3]
	var foe: Node3D = game.ally_target()
	if foe != null and global_position.distance_to(foe.global_position) > 12.0:
		foe = null
	var melee: bool = class_id in MELEE
	if foe != null and melee:
		var gap: Vector3 = global_position - foe.global_position
		goal = foe.global_position + gap.normalized() * (0.8 + foe.sprite_scale * 0.4)
	if global_position.distance_to(player.global_position) > 14.0:
		global_position = player.global_position + offsets[slot % 3]
	var move := goal - global_position
	move.y = 0
	velocity = move.normalized() * 4.4 * speed_mult() if move.length() > 0.4 and can_act() else Vector3.ZERO
	move_and_slide()
	separate(game.enemies + game.frogs(), delta)
	position.y = 0.0
	if can_act():
		_fight(foe, c.abilities)
	if foe != null and velocity.length() < 0.1:
		face(foe.global_position - global_position)
	else:
		face(velocity)
	animate(delta, velocity.length() > 0.1)

func _fight(foe: Node3D, abilities: Array) -> void:
	if class_id == "orra":
		# Reedwarden (bible): mend the badly hurt, else wall them,
		# else tangle what is close. Never flashy.
		var hurt: Node = game.most_wounded()
		if hurt != null and hurt.hp < hurt.max_hp * 0.65 and cd <= 0.0:
			cd = 8.0
			game.combat.cast(self, abilities[3], null, 0.6)
			return
		if foe == null:
			return
		face(foe.global_position - global_position)
		if cd > 0.0 or global_position.distance_to(foe.global_position) > 11.0:
			return
		if special_cd <= 0.0:
			special_cd = 10.0
			cd = 1.7
			var near_foe: bool = global_position.distance_to(foe.global_position) <= 3.0
			game.combat.cast(self, abilities[2] if near_foe else abilities[1], foe, 0.6)
		else:
			cd = 1.7
			game.combat.cast(self, abilities[0], foe, 0.5)
		return
	if class_id == "bellstaff":
		var hurt: Node = game.most_wounded()
		if hurt != null and hurt.hp < hurt.max_hp * 0.65 and cd <= 0.0:
			cd = 5.0
			game.combat.cast(self, abilities[1], null, 0.6)
			return
	if foe == null:
		return
	face(foe.global_position - global_position)
	var dist := global_position.distance_to(foe.global_position)
	var melee: bool = class_id in MELEE
	if cd > 0.0 or dist > (2.8 if melee else 11.0):
		return
	cd = 1.2 if melee else 1.7
	if special_cd <= 0.0:
		special_cd = 10.0
		game.combat.cast(self, abilities[SPECIAL[class_id]], foe, 0.45)
	else:
		game.combat.cast(self, abilities[0], foe, 0.5)

func revive(fraction: float) -> void:
	alive = true
	hp = max_hp * fraction
	down_time = 0.0
	sprite.rotation.z = 0.0
