extends "res://scripts/hero.gd"

const Mastery := preload("res://scripts/mastery.gd")
const Paths := preload("res://scripts/paths.gd")
const Skills := preload("res://scripts/skills.gd")
const FieldWardrobe := preload("res://scripts/field_wardrobe.gd")
const Items := preload("res://scripts/items.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const PartyRoster := preload("res://scripts/party_roster.gd")

const SPEED := 4.0

var forced_input := Vector2.ZERO
var touch_input := Vector2.ZERO
## Wave 70 auto-run: latched walk direction (X / NumLock / left-stick
## click), session-only. Manual input, menus, death, dodge and interact
## cancel it; chat typing does not, so you can talk while travelling.
var auto_run := Vector2.ZERO
## Wave 73 party Follow: peer id being followed (session-only, client
## steering toward the replicated peer actor; no protocol change).
## Same cancel rules as auto-run: hands, menus, death, dodge, interact.
var follow_id := ""
var follow_name := ""
var mana := 100.0
var max_mana := 100.0
var cooldowns := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var footstep_distance := 0.0
var dodge_cd := 0.0
var dodge_time := 0.0
var dodge_dir := Vector3.ZERO
var since_hurt := 99.0
var level := 1
var xp := 0
var builds := {}
var second_wind_cd := 0.0
## Clapper Blades: a perfect dodge doubles the next damaging skill.
var charged := false
## Thunder Cordial time left.
var buff_time := 0.0
## Close-range hits store up to five chimes that strengthen the next heal or shield.
var chimes := 0
## Session-only: shared-world run hint shown once (see movement cap).
var _mp_run_hinted := false

func _ready() -> void:
	apply_class("bellstaff")
	build_hero()

func set_class(id: String) -> void:
	apply_class(id)
	second_wind_cd = 0.0
	charged = false
	buff_time = 0.0
	chimes = 0
	refresh_stats()
	hp = max_hp
	mana = max_mana

## The saved build for the current class.
func build() -> Dictionary:
	if not builds.get(class_id) is Dictionary:
		builds[class_id] = Skills.blank()
		builds[class_id].attrs = Skills.KITS[class_id].attrs.duplicate()
	_sanitize_build(builds[class_id], class_id)
	if not builds[class_id].get("loadout", []) is Array or builds[class_id].get("loadout", []).size() != Skills.SLOT_COUNT:
		Skills.normalize_slots(builds[class_id])
	return builds[class_id]

## Save-store validation only proves builds values are dictionaries; a
## corrupt or partial build (missing talents/ranks, wrong inner types,
## non-skill loadout entries) otherwise loads "successfully" while every
## stat/hotbar read errors and the corruption re-saves forever. Backfill
## the known fields with safe defaults, preserving unknown future keys
## and every well-formed value exactly. Fast path: well-formed builds
## (the only kind this client writes) are untouched.
static func _sanitize_build(b: Dictionary, class_id: String) -> void:
	for field in ["ranks", "talents", "attrs"]:
		var raw: Variant = b.get(field)
		if not raw is Dictionary or (field == "attrs" and raw.is_empty()):
			# Absent/empty attrs means a partial build (build() always seeds
			# the kit base before a build can be saved): seed it exactly as
			# build() does for a class with no saved build at all.
			b[field] = Skills.KITS[class_id].attrs.duplicate() \
				if field == "attrs" and Skills.KITS.has(class_id) else {}
			continue
		for id in raw.keys():
			var value: Variant = raw[id]
			if not id is String:
				raw.erase(id)
			elif value is int:
				# Ordinary saved builds use integers. Their boundedness and
				# integrality need no float conversions; preserve the old
				# repair/clamp rules even for negative or huge integers.
				if value < 0:
					raw.erase(id)
				elif value > 10000:
					raw[id] = 10000
			elif value is float:
				if not is_finite(value) or value < 0.0 or floor(value) != value:
					raw.erase(id)
				elif value > 10000.0:
					# Clamp before conversion, including whole overflow values.
					raw[id] = 10000
				else:
					raw[id] = int(value)
			else:
				raw.erase(id)
	# path/path2 are read into typed Strings (paths.current) and granted
	# into `in` checks (Skills.knows); wrong types error on every read.
	for field in ["path", "path2"]:
		if b.has(field) and not b[field] is String:
			b.erase(field)
	var granted: Variant = b.get("granted")
	if b.has("granted") and not granted is Array:
		b.erase("granted")
	elif granted is Array and granted.any(func(id): return not id is String):
		b["granted"] = granted.filter(func(id): return id is String)
	var mods: Variant = b.get("mods")
	if not mods is Dictionary:
		b["mods"] = {}
	else:
		for id in mods.keys():
			if not id is String or not mods[id] is String:
				mods.erase(id)
	var learned: Variant = b.get("learned")
	if not learned is Array:
		b["learned"] = []
	elif learned.any(func(id): return not id is String):
		b["learned"] = learned.filter(func(id): return id is String)
	var loadout: Variant = b.get("loadout")
	if loadout is Array:
		for slot in loadout.size():
			var id: Variant = loadout[slot]
			if not id is String or not _valid_saved_slot(id):
				# Fall back to the kit's starting slot, never a dead hotbar.
				loadout[slot] = str(slot) if slot < 4 else ""

## Check the saved identifier's shape before any catalogue lookup. A
## numeric suffix alone does not prove a known calling or a real ability.
## Keep canonical legacy own IDs and cross-trained IDs; mastery/academy
## abilities are local IDs only. Avoid constructing skill dictionaries on
## this hot path; these catalogue ranges are contiguous by contract.
static var _saved_slot_ids: Dictionary = {}

static func _valid_saved_slot(id: String) -> bool:
	# The grammar depends only on immutable calling/catalogue constants.
	# Construct the exact canonical set once, not a cache of player/build
	# state. All live ranks, slots, attributes and repairs are still read.
	if _saved_slot_ids.is_empty():
		_saved_slot_ids[""] = true
		for index in Skills.AcademyArts.END_INDEX:
			var key := str(index)
			_saved_slot_ids[key] = true
			if Skills.AcademyArts.includes(index) or (index >= Skills.OuterArts.FIRST and index < Skills.OuterArts.END_INDEX):
				continue
			for calling in Skills.KITS:
				_saved_slot_ids[str(calling) + ":" + key] = true
	return _saved_slot_ids.has(id)

func ability(slot: int) -> Dictionary:
	if slot < 0 or slot >= Skills.SLOT_COUNT:
		return {}
	return _ability_from_build(slot, build())

## A synchronous snapshot for presentation only. Reuse the validated build
## during this call, never across frames/casts or loadout/gear changes.
## Masked-out slots are not read (mobile pages and realm feature gates).
## If sanitation emptied corrupt attrs, retain the next-read reseed rule.
func ability_snapshot(mask: int = -1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var b: Dictionary = {}
	for slot in Skills.SLOT_COUNT:
		if (mask & (1 << slot)) == 0:
			result.append({})
			continue
		if b.is_empty() or b.attrs.is_empty():
			b = build()
		result.append(_ability_from_build(slot, b))
	return result

func _ability_from_build(slot: int, b: Dictionary) -> Dictionary:
	var id: String = b.loadout[slot]
	if id == "":
		return {}
	# A wholly invalid attribute dictionary may become empty on its
	# first sanitation; the legacy next read reseeded the calling.
	if b.attrs.is_empty():
		b = build()
	if Skills.index(id) >= Skills.OuterArts.FIRST:
		if not Skills.knows(b,id) or level < Skills.unlock_level(id):
			return {}
	return _scaled_from_build(id,b)

## A skill as this frog casts it: ranks and talents, then attributes, weapon, armour and gear.
func scaled(id: String) -> Dictionary:
	return _scaled_from_build(id,build())

func _scaled_from_build(id: String, b: Dictionary) -> Dictionary:
	# Only this synchronous calculation shares the sanitized dictionary.
	# No persistent cache: edits to ranks, gear, class or saves are visible
	# on the next call, as are current companion and underroot bonuses.
	var a: Dictionary = Skills.effective(class_id,b,id)
	var school := Skills.school(a)
	if b.attrs.is_empty():
		b = build() # preserve the old second-read repair for corrupt attrs
	var mult := 1.0 + 0.04 * Skills.attr(b,school)
	if Skills.WEAPONS[weapon()].suits == school:
		mult += Skills.MATCH_BONUS
	for key in ["dmg", "amount"]:
		if a.has(key):
			a[key] *= mult if key == "dmg" or school == "spirit" else 1.0 + 0.04 * Skills.attr(b,"spirit")
	a.school = school
	a.fx_tier = 2 if str(b.get("path2", "")) != "" else (1 if str(b.get("path", "")) != "" else 0)
	a.cost = roundi(a.cost * (1.0 - _bonus_with_build("cost",b)))
	a.cd *= (1.0 - _bonus_with_build("haste",b)) * (1.0 - minf(0.3, 0.01 * Skills.attr(b,"agility")))
	return a

func attr(id: String) -> int:
	return Skills.attr(build(), id)

## The worn item, or the calling's starting one.
func weapon_item() -> String:
	var id: String = game.flags.gear.get("weapon", "") if game != null else ""
	return id if id != "" else "w_%s0" % Skills.KITS[class_id].weapon

func armour_item() -> String:
	var id: String = game.flags.gear.get("armour", "") if game != null else ""
	return id if id != "" else "a_%s0" % Skills.KITS[class_id].armour

func weapon() -> String:
	return Items.ITEMS[weapon_item()].type

func armour() -> String:
	return Items.ITEMS[armour_item()].type

## The accessories shown: the current class by default, any earned one, or none. Purely cosmetic.
func regalia() -> Array:
	if game == null:
		return []
	var choice: String = game.flags.get("look", {}).get("regalia", "")
	if choice == "none":
		return []
	if choice != "":
		var earned: Dictionary = game.earned_classes()
		if earned.has(choice):
			return Paths.regalia(earned[choice], choice)
	var now := path()
	return [] if now.is_empty() else Paths.regalia(class_id, now.id)

## The calling's own sprite while it wears its starting gear; layered once anything changes.
func look_id() -> String:
	var wardrobe: Dictionary = game.flags.get("look", {}) if game != null else {}
	var kit: Dictionary = Skills.KITS[class_id]
	var extra := regalia()
	var weapon_art: String = Items.ITEMS[weapon_item()].art
	var worn: Dictionary = game.flags.get("gear", {}) if game != null else {}
	var field_style := FieldWardrobe.encode_equipped(wardrobe, worn, weapon_art.left(-1))
	var has_classic_style := not wardrobe.is_empty() and not (wardrobe.size() == 1 and wardrobe.has(FieldWardrobe.KEY))
	if not has_classic_style and field_style == "" and extra.is_empty() and weapon_item() == "w_%s0" % kit.weapon and armour_item() == "a_%s0" % kit.armour:
		return class_id
	var outfit: String = wardrobe.get("outfit", Items.ITEMS[armour_item()].art)
	var hat: String = wardrobe.get("hat", Items.ITEMS[armour_item()].get("hat", kit.hat))
	var dye: String = wardrobe.get("dye", "")
	var Sky = preload("res://scripts/cloudgrove.gd")
	if Sky.DYES.has(dye):
		outfit += "~" + Sky.DYES[dye][1]
		if hat != "none":
			hat += "~" + Sky.DYES[dye][1]
	return Look.id_of({"outfit": outfit, "hat": hat, "weapon": weapon_art,
		"regalia": extra, "field": field_style})

var _arsenal_frames:Dictionary={}
func frame_tex(dir: int, col: int) -> Texture2D:
	if game!=null and game.underroot_gear_active():
		var choices:=preload("res://scripts/underroot/arsenal.gd").choices(game.deep_progress.active_gear(class_id),class_id)
		if not choices.is_empty():
			var id:=look_id()
			if not id.begins_with("look:"):
				id=Look.id_of({"outfit":Items.ITEMS[armour_item()].art,"hat":Items.ITEMS[armour_item()].get("hat",Skills.KITS[class_id].hat),"weapon":Items.ITEMS[weapon_item()].art})
			var key:="%s/%s/%d/%d" % [id,str(choices),dir,col]
			if not _arsenal_frames.has(key):
				if _arsenal_frames.size()>=120:_arsenal_frames.erase(_arsenal_frames.keys().front())
				_arsenal_frames[key]=ImageTexture.create_from_image(Look.compose_regional(id,dir,col,choices))
			return _arsenal_frames[key]
	return sheet_frame(look_id(), dir, col)

## Sum of one kind of bonus from Murmurs, worn gear and cordials.
func bonus(key: String) -> float:
	return _bonus_with_build(key,{})

func _bonus_with_build(key: String, b: Dictionary) -> float:
	var total: float = Skills.ARMOUR[armour()].get(key, 0.0) + Skills.WEAPONS[weapon()].get(key, 0.0)
	if key == "power" and buff_time > 0.0:
		total += 0.2
	if game != null:
		total += game.chorling_bonus(key)
		total += Items.gear_bonus(game.flags, key) + Mastery.bonus(game.flags, weapon(), key)
		total += Paths.bonus(class_id, b if not b.is_empty() else build(), key)
		for need in Data.MURMUR_REWARDS:
			if game.flags.get("murmurs", []).size() >= need:
				total += Data.MURMUR_REWARDS[need].get(key, 0.0)
	if game!=null and game.underroot_gear_active():total+=game.deep_progress.gear_bonus(class_id,key)
	return minf(total, Items.CAPS.get(key, 1.0))

## The highest advanced class taken, or {}.
func path() -> Dictionary:
	return Paths.current(class_id, build())

func talent(id: String) -> int:
	return Skills.talent(build(), id)

func refresh_stats() -> void:
	max_hp = roundf((Skills.BASE_HP + (Skills.growth_level(level) - 1.0) * 15.0) * (1.0 + 0.1 * talent("vigor")) * (1.0 + 0.04 * attr("vigor")) * (1.0 + bonus("hp")))
	max_mana = 100.0 + (Skills.growth_level(level) - 1.0) * 6.0 + 3.0 * attr("spirit")
	hp = minf(hp, max_hp)
	mana = minf(mana, max_mana)

func power() -> float:
	return (1.0 + (Skills.growth_level(level) - 1.0) * 0.1) * (1.0 + 0.08 * talent("power")) * (1.0 + bonus("power"))

func xp_needed() -> int:
	return Skills.xp_needed(level)

func gain_xp(amount: int) -> void:
	if level >= Skills.LEVEL_CAP:
		return
	xp += amount
	while level < Skills.LEVEL_CAP and xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		refresh_stats()
		hp = max_hp
		mana = max_mana
		if level >= Skills.LEVEL_CAP:xp=0
		game.on_level_up()
	if level >= Skills.LEVEL_CAP:
		xp = 0

func cheat_death() -> bool:
	if talent("second_wind") == 0 or second_wind_cd > 0.0:
		return false
	second_wind_cd = 60.0
	hp = max_hp * 0.3
	game.say("Second Wind!")
	game.combat.ring(global_position, 1.6, Color("ffd84a"))
	return true

func on_hurt(source: Node) -> void:
	since_hurt = 0.0
	if source != null:
		game.on_player_hurt()

func take_damage(amount: float, source_element: String, source: Node = null) -> float:
	if dodge_time > 0.0:
		game.float_text(global_position + Vector3(0, 1.6, 0), "dodge", Color.WHITE)
		if class_id == "blades" and source != null and not charged:
			charged = true
			game.float_text(global_position + Vector3(0, 2.1, 0), "CHARGED", Color("ffe34a"), 1.3)
			game.combat.ring(global_position, 1.3, Color("ffe34a"))
		return 0.0
	return super.take_damage(amount * (1.0 - 0.06 * talent("ward")) * (1.0 - bonus("ward")), source_element, source)

func dodge() -> void:
	if game.persistent_realm: return
	if is_instance_valid(game.shared_presence) and game.shared_presence.qa_expedition:return
	if dodge_cd > 0.0 or not can_act():
		return
	auto_run = Vector2.ZERO
	follow_id = ""
	dodge_cd = 0.7 if talent("fleet") > 0 else 1.4
	dodge_time = 0.25
	var v := Vector3(velocity.x, 0, velocity.z)
	dodge_dir = v.normalized() if v.length() > 0.1 else facing_vector()
	game.sfx.play("dash")
	game.combat.motion_cue(self,{"kind":"dash","visual_origin":class_id},global_position,"cast",.85,dodge_dir)
	begin_combat_pose("dash",.25)

## The direction the player's hands are asking for right now: keys, then
## gamepad stick, then touch stick. Zero when hands are off.
func manual_input() -> Vector2:
	var x := float(_held(KEY_D, KEY_RIGHT)) - float(_held(KEY_A, KEY_LEFT))
	var y := float(_held(KEY_S, KEY_DOWN)) - float(_held(KEY_W, KEY_UP))
	var dir := Vector2(x, y)
	if dir == Vector2.ZERO:
		var stick := Gamepad.move()
		dir = stick if stick != Vector2.ZERO else touch_input
	return dir

## Wave 70: latch the current hand direction (or facing, standing still)
## and keep walking it hands-free. Pressing again stops.
func toggle_auto_run() -> void:
	if auto_run != Vector2.ZERO:
		auto_run = Vector2.ZERO
		return
	var dir := manual_input()
	if dir == Vector2.ZERO:
		var f := facing_vector()
		dir = Vector2(f.x, f.z)
	auto_run = dir.normalized()

## Wave 73: start/stop following a nearby party member. Returns a
## plain-words notice for the caller to show ("" = silent).
func toggle_follow(peer_id: String, peer_name: String) -> String:
	if follow_id == peer_id and peer_id != "":
		follow_id = ""
		follow_name = ""
		return "Stopped following %s." % peer_name
	follow_id = peer_id
	follow_name = peer_name
	auto_run = Vector2.ZERO
	return "Following %s — move, dodge or talk to stop." % peer_name

func stop_follow() -> void:
	follow_id = ""
	follow_name = ""

## Steering for Follow: direction toward the followed peer actor, or
## zero while waiting behind them. Peer gone / ported away ends the
## follow with a notice instead of walking at a stale point.
func _follow_input() -> Vector2:
	var presence: Variant = game.get("shared_presence")
	var peers: Dictionary = presence.get("peers") if is_instance_valid(presence) and presence.get("peers") is Dictionary else {}
	var actor: Variant = peers.get(follow_id)
	if actor == null or not is_instance_valid(actor):
		var gone := follow_name
		stop_follow()
		game.hud.toast("%s is no longer nearby — follow ended." % gone)
		return Vector2.ZERO
	var target_pos: Vector3 = actor.get("target_position") if actor.get("target_position") is Vector3 else actor.global_position
	var step: Dictionary = PartyRoster.follow_step(
		Vector2(global_position.x, global_position.z),
		Vector2(target_pos.x, target_pos.z))
	if step.state == "lost":
		var far := follow_name
		stop_follow()
		game.hud.toast("%s is too far away — follow ended." % far)
		return Vector2.ZERO
	return step.input

func _physics_process(delta: float) -> void:
	if game.persistent_realm and not (is_instance_valid(game.shared_presence) and game.shared_presence.realm_can_play()):
		velocity = Vector3.ZERO
		auto_run = Vector2.ZERO
		stop_follow()
		return
	game.world.region_stream.update(global_position)
	game.world.room_stream.update(global_position)
	for i in Skills.SLOT_COUNT:
		cooldowns[i] = maxf(0.0, cooldowns[i] - delta)
	dodge_cd = maxf(0.0, dodge_cd - delta)
	dodge_time = maxf(0.0, dodge_time - delta)
	since_hurt += delta
	buff_time = maxf(0.0, buff_time - delta)
	second_wind_cd = maxf(0.0, second_wind_cd - delta)
	tick_statuses(delta)
	if not alive:
		auto_run = Vector2.ZERO
		stop_follow()
		return
	mana = minf(max_mana, mana + 7.0 * (1.0 + 0.2 * talent("focus")) * delta)
	if since_hurt > 5.0:
		hp = minf(max_hp, hp + max_hp * 0.05 * delta)
	var input := forced_input
	if input == Vector2.ZERO:
		if game.input_locked():
			# A menu/dialog opening stops the latch for good; it must not
			# silently resume when the panel closes. (Pause/skill panels
			# halt physics, so game._process clears it there too.)
			auto_run = Vector2.ZERO
			stop_follow()
		elif not game.chat_typing():
			input = manual_input()
			if input != Vector2.ZERO:
				auto_run = Vector2.ZERO
				stop_follow()
		if input == Vector2.ZERO and follow_id != "":
			input = _follow_input()
		if input == Vector2.ZERO:
			input = auto_run
	input = input.limit_length(1.0)
	var run := 1.55 if (Input.is_physical_key_pressed(KEY_SHIFT) and not game.chat_typing()) or touch_input.length() > 0.98 or Gamepad.move().length() > 0.98 else 1.0
	velocity = Vector3(input.x, 0, input.y) * SPEED * run * speed_mult() * (1.2 if talent("fleet") > 0 else 1.0) * game.chorling_speed() * (1.0 + bonus("speed"))
	if not can_act():
		velocity = Vector3.ZERO
	if dodge_time > 0.0:
		velocity = dodge_dir * 11.0
	# Server movement currently authorizes a maximum of 4 units/s. Solo
	# sprint, talents, companions and dodge displacement remain unchanged.
	var authoritative: bool = game.shared_presence!=null and game.shared_presence.uses_authoritative_movement()
	if authoritative:
		velocity=velocity.limit_length(SPEED)
		if run > 1.0 and input != Vector2.ZERO and can_act() and dodge_time <= 0.0 and not _mp_run_hinted:
			_mp_run_hinted = true
			game.hud.toast("Shared world keeps an even pace — run works solo.")
			game.say("Shared world keeps an even pace — Shift run works solo.")
	var before_step := global_position
	move_and_slide()
	if dodge_time>0.0 and dodge_time+delta>=.25:
		game.combat.weapon_trail(before_step+Vector3.UP*.8,global_position+Vector3.UP*.8,Data.COLORS[element],"dash")
	if game.started and dodge_time <= 0.0 and input != Vector2.ZERO and can_act():
		footstep_distance += minf(before_step.distance_to(global_position),0.3)
		if footstep_distance >= 1.5:
			footstep_distance = 0.0
			game.sfx.footstep(game.zone_at(global_position))
	else:
		footstep_distance = 0.0
	if authoritative:
		game.shared_presence.physics_correction(delta)
	position.y = 0.0
	if input != Vector2.ZERO:
		face(Vector3(input.x, 0, input.y))
	animate(delta, input != Vector2.ZERO, 8.0 * (1.0 if authoritative else run))

func _held(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)
