extends SceneTree
## C03 earned-opening matrix. Real starting kits, walking, targeting, casts,
## normal loot, gather, save/reload. No seeded quest flags, levels, gear,
## damage, refills, warps, or resurrection. This is not a full campaign run.
const Main = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Items = preload("res://scripts/items.gd")
const Skills = preload("res://scripts/skills.gd")
const CALLINGS = ["bellstaff", "bow", "blades", "hammer", "windhook"]
var g: Node
var calling: String
var checks := 0
var failures := 0
var casts := [0, 0, 0, 0]
var min_hp := 1.0
var potions_used := 0
var deadline := 0

func check(ok: bool, label: String) -> bool:
	checks += 1
	print(("PASS " if ok else "FAIL ") + calling + " " + label)
	if not ok:
		failures += 1
	return ok

func _initialize() -> void:
	call_deferred("_run")

func stop() -> void:
	g.player.forced_input = Vector2.ZERO
	g.player.touch_input = Vector2.ZERO

func within(a: Dictionary, distance: float) -> bool:
	if a.has("range"):
		# Conservative admission: normal cast_slot still owns the actual
		# weather-adjusted reach check, target selection and damage.
		return distance <= float(a.range)
	if a.has("radius"):
		return distance <= float(a.radius) * .86
	return false

func cast(i: int) -> void:
	var a: Dictionary = g.player.ability(i)
	if not a.is_empty() and g.player.cooldowns[i] <= 0.0 and g.player.mana >= float(a.cost):
		if g.cast_slot(i):
			casts[i] += 1

func combat_tick(foe: Node, engage: bool) -> void:
	min_hp = minf(min_hp, g.player.hp / g.player.max_hp)
	if g.player.hp < g.player.max_hp * .45 and Items.count(g.flags, "potion_red") > 0:
		var before := Items.count(g.flags, "potion_red")
		g.town.use("potion_red")
		potions_used += before - Items.count(g.flags, "potion_red")
	if not is_instance_valid(foe) or not foe.alive:
		return
	g.target = foe
	var d: float = g.player.global_position.distance_to(foe.global_position)
	if calling == "bellstaff" and g.player.hp < g.player.max_hp * .70:
		cast(1)
	if calling in ["hammer", "windhook"] and d < 5.0 and g.player.shield < 5.0 and engage:
		cast(3)
	# Do not spend move abilities while following an exploration waypoint.
	# The dedicated engagement may use a real charge, never direct movement.
	var secondary: Array = [1, 2] if calling != "bellstaff" else [2]
	if calling == "windhook":
		secondary = [1] # Skyfall is a directed leap, not an auto-aimed cast.
	if not engage and calling == "blades":
		secondary = [1] # Thunder Rush would move off the exploration route.
	for i in secondary:
		var a: Dictionary = g.player.ability(i)
		if within(a, d):
			cast(i)
	if within(g.player.ability(0), d):
		cast(0)

func walk(at: Vector3, touch := false) -> bool:
	var end := mini(deadline, Time.get_ticks_msec() + 16000)
	while g.player.alive and Time.get_ticks_msec() < end:
		var d: Vector3 = at - g.player.global_position
		if d.length() < .55:
			break
		if g.input_locked():
			stop()
			return false
		if g.flags.talked:
			combat_tick(g.nearest_foe(12.0), false)
		var v := Vector2(d.x, d.z).normalized()
		g.player.forced_input = Vector2.ZERO if touch else v
		g.player.touch_input = v if touch else Vector2.ZERO
		await physics_frame
	stop()
	print("WALK target=", at, " actual=", g.player.global_position, " hp=", g.player.hp)
	return g.player.alive and g.player.global_position.distance_to(at) < .85

func route(points: Array, touch := false) -> bool:
	for at in points:
		if not check(await walk(at, touch), "walk " + str(at)):
			return false
	return true

func hunt() -> void:
	var end := mini(deadline, Time.get_ticks_msec() + 12000)
	while g.player.alive and g.flags.kills < 4 and Time.get_ticks_msec() < end:
		if g.input_locked():
			break
		var foe: Node = g.nearest_foe(12.0)
		var v := Vector2.ZERO
		if is_instance_valid(foe) and foe.alive:
			var d: Vector3 = foe.global_position - g.player.global_position
			# Short-range callings physically approach their opponent.
			# Ranged callings hold back instead of chasing into melee.
			var preferred := 1.75 if calling in ["blades", "hammer"] else (2.8 if calling == "windhook" else 7.0)
			if d.length() > preferred:
				v = Vector2(d.x, d.z).normalized()
		combat_tick(foe, true)
		g.player.touch_input = v
		await physics_frame
	stop()

func opening() -> bool:
	var kit: Dictionary = Skills.KITS[calling]
	var starter_gear: Dictionary = g.flags.gear.duplicate(true)
	if not check(g.player.class_id == calling and g.player.level == 1 and g.player.xp == 0 and not g.flags.talked and g.flags.kills == 0, "fresh level-one character"):
		return false
	if not check(starter_gear.get("weapon") == "w_%s0" % kit.weapon and starter_gear.get("armour") == "a_%s0" % kit.armour and g.party_count() == 0, "only own calling's starter gear; no recruited species companion"):
		return false
	if not check(g.player.build().get("attrs", {}) == kit.attrs, "calling-specific starter attributes"):
		return false
	if not check(g.flags.companion == "drizzlet" and "drizzlet" in g.flags.chorlings, "normal starting Chorling"):
		return false
	if not await route([Vector3(.6, 0, -3), Vector3(2.8, 0, -2.0)]):
		return false
	print("WREN_PROMPT ", g.nearby_prompt())
	if not check(g.nearby_prompt().contains("Elder Wren"), "Wren prompt matches target"):
		return false
	g.interact()
	await process_frame
	if not check(g.flags.talked and g.hud.dialog_panel.visible, "normal Wren conversation"):
		return false
	g.interact()
	await process_frame
	if not check(g.quest_info()[0] == "Into the Boughs", "opening hunt guidance"):
		return false
	if not await route([Vector3(.6, 0, -3), Vector3(.6, 0, 1.2), Vector3(5, 0, 1.2), Vector3(13, 0, 1.2)], true):
		return false
	for at in [Vector3(13, 0, 1.2), Vector3(19, 0, 1.2), Vector3(23, 0, 1.2)]:
		if g.flags.kills >= 4:
			break
		if not await walk(at, true):
			break
		await hunt()
	if not check(g.flags.kills >= 4 and g.player.level > 1 and casts[0] > 0 and g.player.alive, "four normal defeats and earned XP"):
		return false
	if not check(g.quest_info()[0] == "Bellsmithing", "earned bellsmithing objective"):
		return false
	if not await route([Vector3(15, 0, 1.2), Vector3(15, 0, -5.2)], true):
		return false
	if not check(g.nearby_item().get("id", "") == "wood1", "correct gathering target"):
		return false
	g.interact()
	await process_frame
	if not check(g.flags.wood >= 1 and "wood1" in g.flags.taken, "first real gathering interaction"):
		return false
	if not check(g.flags.gear == starter_gear, "no equipment granted or changed"):
		return false
	var level: int = g.player.level
	var xp: int = g.player.xp
	var kills: int = g.flags.kills
	if not check(g.save_game(), "earned checkpoint written"):
		return false
	var saved := Store.read(g.save_path)
	if not check(str(saved.get("class", "")) == calling and int(saved.level) == level and int(saved.xp) == xp and saved.flags.kills == kills and saved.flags.wood >= 1 and saved.flags.gear == starter_gear, "earned progress and gear persisted"):
		return false
	check(g.load_game() and g.player.class_id == calling and g.player.level == level and g.player.xp == xp and g.flags.kills == kills and g.flags.wood >= 1 and g.flags.gear == starter_gear, "earned progress reloaded")
	return failures == 0

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var env_url := OS.get_environment("BELLROOT_WORLD_URL")
	var external := not env_url.is_empty() and env_url != "off"
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("--world-url=") and arg != "--world-url=off":
			external = true
	if external or OS.has_feature("web"):
		print("CALLINGS_QA_SETUP: only isolated native play allowed")
		quit(2)
		return
	calling = OS.get_environment("BELLROOT_QA_CALLING")
	if folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not calling in CALLINGS:
		print("CALLINGS_QA_SETUP: require disposable QA root and known calling")
		quit(2)
		return
	# Main setup briefly observes user:// before the explicit game.save_path
	# is assigned. Refuse a real user profile, even on direct invocations.
	var base := folder.get_base_dir().simplify_path().replace("\\", "/")
	var user_data := OS.get_user_data_dir().simplify_path().replace("\\", "/")
	if OS.get_name() == "Windows":
		base = base.to_lower()
		user_data = user_data.to_lower()
	if not user_data.begins_with(base + "/") or not DirAccess.get_files_at(folder).is_empty():
		print("CALLINGS_QA_SETUP: require isolated user data and empty save directory; use the launcher")
		quit(2)
		return
	var path := folder.path_join("earned-opening-" + calling + ".json")
	if FileAccess.file_exists(path):
		print("CALLINGS_QA_SETUP: refuse to replace existing save")
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = path
	g.new_game(calling)
	g.started = true
	if g.world.arrival.locked():
		g.world.arrival.finish()
	g.world.arrival.story_available = false
	g.hud.close_menus()
	g.options.reduced_motion = true
	g.apply_options()
	Engine.time_scale = 3.0
	deadline = Time.get_ticks_msec() + 110000
	var passed := await opening()
	stop()
	# Emit machine-readable outcome even when the earned route has a blocker.
	print("CALLINGS_QA_RESULT " + JSON.stringify({"calling":calling, "passed":passed and failures == 0, "checks":checks, "failures":failures, "level":g.player.level, "xp":g.player.xp, "kills":g.flags.kills, "alive":g.player.alive, "wood":g.flags.wood, "casts_by_slot":casts, "min_hp_fraction":min_hp, "potions_used":potions_used, "gear":g.flags.gear, "coins":g.flags.coins, "chorling":g.flags.companion}))
	Engine.time_scale = 1.0
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("CHIMECROSS_EARNED_CALLINGS %d checks, %d failures" % [checks, failures])
	quit(0 if passed and failures == 0 else 1)
