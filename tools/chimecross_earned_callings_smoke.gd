extends SceneTree
## C03 earned-opening and Bellsmithing matrix. Real starting kits, walking, targeting, casts,
## normal loot, gather, save/reload. No seeded quest flags, levels, gear,
## damage, refills, warps, or resurrection. This is not a full campaign run.
const Main = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Items = preload("res://scripts/items.gd")
const Skills = preload("res://scripts/skills.gd")
const Data = preload("res://scripts/data.gd")
const CALLINGS = ["bellstaff", "bow", "blades", "hammer", "windhook"]
const MATERIALS = ["wood1", "wood2", "wood3", "silver1", "silver2"]
var g: Node
var calling: String
var stage := "opening"
var checks := 0
var failures := 0
var casts := [0, 0, 0, 0]
var min_hp := 1.0
var potions_used := 0
var potions_bought := 0
var earned_opening := false
var durable_bell := false
var durable_south := false
var durable_water := false
var materials_verified := false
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
	if stage in ["bellsmith", "water"] and earned_opening and calling == "bellstaff" and g.player.hp < g.player.max_hp * .72:
		cast(1)
	var healing_threshold := .60 if stage in ["bellsmith", "water"] and earned_opening else .45
	if g.player.hp < g.player.max_hp * healing_threshold and Items.count(g.flags, "potion_red") > 0:
		var before := Items.count(g.flags, "potion_red")
		g.town.use("potion_red")
		potions_used += before - Items.count(g.flags, "potion_red")
	if not is_instance_valid(foe) or not foe.alive:
		return
	g.target = foe
	var d: float = g.player.global_position.distance_to(foe.global_position)
	if calling == "bellstaff" and g.player.hp < g.player.max_hp * .70:
		cast(1)
	if calling in ["hammer", "windhook"] and d < 5.0 and g.player.shield < 5.0 and (engage or (stage in ["bellsmith", "water"] and earned_opening and d < 3.5)):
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

func walk(at: Vector3, touch := false, precision := .55) -> bool:
	var end := mini(deadline, Time.get_ticks_msec() + 16000)
	while g.player.alive and Time.get_ticks_msec() < end:
		var d: Vector3 = at - g.player.global_position
		if d.length() < precision:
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
	return g.player.alive and g.player.global_position.distance_to(at) < precision + .30

func route(points: Array, touch := false, precision := .55) -> bool:
	for at in points:
		if not check(await walk(at, touch, precision), "walk " + str(at)):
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
	earned_opening = failures == 0
	return failures == 0

func gather(id: String, approach: Vector3) -> bool:
	if not check(await walk(approach, true), "walk to " + id):
		return false
	if not check(g.nearby_item().get("id", "") == id and not id in g.flags.taken, "gathering target " + id):
		return false
	var wood_before: int = g.flags.wood
	var silver_before: int = g.flags.silver
	g.interact()
	await process_frame
	var saved = Store.read(g.save_path)
	# No manual save before this assertion. Gathering must have committed the
	# correct single material from the actual interaction and location.
	var expected_wood := wood_before + (1 if id.begins_with("wood") else 0)
	var expected_silver := silver_before + (1 if id.begins_with("silver") else 0)
	return check(id in g.flags.taken and g.flags.wood == expected_wood and g.flags.silver == expected_silver and saved is Dictionary and saved.flags.taken.count(id) == 1 and saved.flags.wood == expected_wood and saved.flags.silver == expected_silver, "earned and immediately saved " + id)

func prepare_cold_road() -> bool:
	if not check(g.player.alive and g.player.global_position.distance_to(g.town.npc_position("bramble")) < 4.0, "Bramble within shop range"):
		return false
	var before_count := Items.count(g.flags, "potion_red")
	var before_coins: int = g.flags.coins
	while g.flags.coins >= 30 and Items.count(g.flags, "potion_red") < 7:
		if not g.town.buy("potion_red", "bramble"):
			break
		potions_bought += 1
	var after_count := Items.count(g.flags, "potion_red")
	# If no purchase was needed, checkpoint the already earned supplies and
	# loot. A successful purchase, by contrast, must itself have persisted.
	if after_count == before_count and not check(g.save_game(), "retained supplies checkpoint"):
		return false
	var saved = Store.read(g.save_path)
	if not check(after_count >= before_count and g.flags.coins <= before_coins and (after_count == before_count or g.flags.coins < before_coins) and after_count >= 2 and saved is Dictionary and saved.flags.coins == g.flags.coins and Items.count(saved.flags, "potion_red") == after_count, "earned road provisions retained durably"):
		return false
	# A road foe can continue targeting the hero across the river without
	# being able to reach Bramble. Walk farther along the actual village
	# road until there is room to rest; do not clear combat state in code.
	if not await route([Vector3(-6, 0, 1.2), Vector3(-16, 0, 1.2)], true):
		return false
	var end := mini(deadline, Time.get_ticks_msec() + 12000)
	while g.player.alive and Time.get_ticks_msec() < end:
		if not g.in_combat() and g.player.hp >= g.player.max_hp * .98 and g.player.mana >= g.player.max_mana * .95:
			break
		if g.in_combat():
			combat_tick(g.nearest_foe(14.0), false)
		await create_timer(.2).timeout
	print("RECOVERY hp=", g.player.hp, "/", g.player.max_hp, " combat=", g.in_combat(), " pos=", g.player.global_position)
	return check(g.player.alive and not g.in_combat() and g.player.hp > g.player.max_hp * .85, "natural recovery in village")

func bellsmith() -> bool:
	var starter_gear: Dictionary = g.flags.gear.duplicate(true)
	if not check(earned_opening and g.flags.wood == 1 and not g.flags.rain_bell and not g.tower_open(), "continue real opening save, tower locked"):
		return false
	if not await route([Vector3(15, 0, 1.2), Vector3(24, 0, 5)], true):
		return false
	if not await gather("wood2", Vector3(25.5, 0, 6.1)):
		return false
	if not await route([Vector3(27, 0, 1.2), Vector3(34, 0, 1.2)], true):
		return false
	if not await gather("wood3", Vector3(35, 0, -2.1)):
		return false
	# Resupply before the first cold region, not merely after it. Every coin
	# is from the actual fresh journey's starting purse/normal rewards.
	if not await route([Vector3(34, 0, 1.2), Vector3(22, 0, 1.2), Vector3(13, 0, 1.2), Vector3(5, 0, 1.2), Vector3(-1, 0, 1.2), Vector3(-6, 0, 1.2), Vector3(-7, 0, 5.8)], true):
		return false
	if not await prepare_cold_road():
		return false
	if not await route([Vector3(-6, 0, 1.2), Vector3(-1, 0, 1.2), Vector3(5, 0, 1.2), Vector3(13, 0, 1.2), Vector3(23, 0, 1.2), Vector3(23, 0, -12), Vector3(23, 0, -24), Vector3(22, 0, -35)], true):
		return false
	if not await gather("silver1", Vector3(22, 0, -40.1)):
		return false
	if not await route([Vector3(22, 0, -35), Vector3(23, 0, -24), Vector3(23, 0, -12), Vector3(22, 0, 1.2), Vector3(13, 0, 1.2), Vector3(5, 0, 1.2), Vector3(-1, 0, 1.2), Vector3(-6, 0, 1.2), Vector3(-7, 0, 5.8)], true):
		return false
	if not await prepare_cold_road():
		return false
	if not await route([Vector3(-4.5, 0, 1.2), Vector3(-4.5, 0, -7), Vector3(-9, 0, -7)], true):
		return false
	# The old straight x=-9 leg hits the porch lantern at (-9,-14).
	# Walk through the actual garden gate at x=-8 with precise waypoints
	# rather than moving or disabling any scenery collider.
	if not await route([Vector3(-8, 0, -11.5), Vector3(-8, 0, -15.5), Vector3(-8, 0, -23)], true, .25):
		return false
	if not await route([Vector3(-12, 0, -28), Vector3(-12, 0, -34)], true):
		return false
	if not await gather("silver2", Vector3(-13.2, 0, -42)):
		return false
	materials_verified = check(g.can_craft_rain() and g.flags.wood == Data.RAIN_BELL.wood and g.flags.silver == Data.RAIN_BELL.silver and MATERIALS.all(func(id): return g.flags.taken.count(id) == 1), "all five materials earned exactly once")
	if not materials_verified:
		return false
	if not await route([Vector3(-12, 0, -34), Vector3(-12, 0, -28)], true):
		return false
	if not await route([Vector3(-8, 0, -23), Vector3(-8, 0, -15.5), Vector3(-8, 0, -11.5)], true, .25):
		return false
	if not await route([Vector3(-9, 0, -7), Vector3(-4.5, 0, -7), Vector3(-4.5, 0, 1.2), Vector3(-8, 0, 1.2), Vector3(-8, 0, -.8)], true):
		return false
	if not check(g.nearby_prompt().to_lower().contains("rain bell"), "Rain Bell workbench prompt"):
		return false
	g.interact()
	await process_frame
	var saved = Store.read(g.save_path)
	if not check(g.flags.rain_bell and g.flags.wood == 0 and g.flags.silver == 0 and saved is Dictionary and saved.flags.rain_bell and saved.flags.wood == 0 and saved.flags.silver == 0 and MATERIALS.all(func(id): return saved.flags.taken.count(id) == 1), "Rain Bell crafting immediately saved and materials consumed once"):
		return false
	var level: int = g.player.level
	var xp: int = g.player.xp
	var kills: int = g.flags.kills
	durable_bell = check(g.load_game() and g.flags.rain_bell and g.flags.wood == 0 and g.flags.silver == 0 and not g.tower_open() and g.flags.sluices.is_empty() and g.quest_info()[0] == "Water Routes" and g.flags.gear == starter_gear and g.flags.companion == "drizzlet" and g.player.class_id == calling and g.player.alive and g.player.level == level and g.player.xp == xp and g.flags.kills == kills, "Rain Bell reloaded; earned stats, original gear and Chorling; sluices still locked")
	return check(potions_bought > 0, "supplies purchased through actual merchant without a grant") and durable_bell and failures == 0

# Use the existing actual-world waypoints, without relocating the hero.
# Test both gates separately and read the interaction's own save before
# attempting a reload. No direct flag, gear, damage or level modifications.
func earned_sluice(id: String, at: Vector3, expected: Array) -> bool:
	if not check(await walk(at, true), "walk to " + id + " sluice"):
		return false
	if not check(g.nearby_item().get("id", "") == id and g.nearby_prompt().to_lower().contains("sluice") and not id in g.flags.sluices, "actual sluice interaction " + id):
		return false
	g.interact()
	await process_frame
	var saved = Store.read(g.save_path)
	return check(g.flags.sluices == expected and saved is Dictionary and saved.flags.sluices == expected and saved.flags.rain_bell and not saved.flags.warden and g.nearby_item().get("id", "") != id, "sluice committed once by interaction " + id)

func water_routes() -> bool:
	var gear: Dictionary = g.flags.gear.duplicate(true)
	if not check(durable_bell and g.flags.sluices.is_empty() and not g.tower_open() and not g.flags.warden and g.quest_info()[0] == "Water Routes", "earned Water Routes start"):
		return false
	if not await route([Vector3(-8,0,1.2),Vector3(-1,0,1.2),Vector3(5,0,1.2),Vector3(13,0,1.2),Vector3(22,0,1.2),Vector3(22,0,12),Vector3(22,0,24),Vector3(22,0,36),Vector3(37,0,36)],true):
		return false
	if not await route([Vector3(36.5,0,39),Vector3(41,0,39),Vector3(48,0,38.8)],true):
		return false
	if not await earned_sluice("south", Vector3(52,0,38.8), ["south"]):
		return false
	durable_south = check(not g.tower_open() and g.quest_info()[0] == "Water Routes" and g.quest_info()[2] == g._item_pos("north"), "southern sluice alone leaves tower sealed")
	if not durable_south:
		return false
	if not await route([Vector3(52,0,36),Vector3(64,0,36),Vector3(67,0,39),Vector3(78,0,39),Vector3(80,0,24),Vector3(80,0,12),Vector3(80,0,0),Vector3(80,0,-12),Vector3(87,0,-17)],true):
		return false
	if not await earned_sluice("north", Vector3(92,0,-17.4), ["south", "north"]):
		return false
	if not check(g.tower_open() and not g.flags.warden and g.quest_info()[0] == "The Bell Tower", "both earned sluices unlock only the tower"):
		return false
	var level: int = g.player.level
	var xp: int = g.player.xp
	var kills: int = g.flags.kills
	durable_water = check(g.load_game() and g.flags.sluices == ["south", "north"] and g.tower_open() and not g.flags.warden and g.quest_info()[0] == "The Bell Tower" and g.player.alive and g.player.level == level and g.player.xp == xp and g.flags.kills == kills and g.flags.gear == gear and g.player.class_id == calling and g.flags.companion == "drizzlet", "actual water checkpoint reloaded with earned stats and original kit")
	return durable_water and failures == 0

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
	var requested_stage := OS.get_environment("BELLROOT_QA_STAGE")
	if not requested_stage.is_empty():
		stage = requested_stage
	if folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not calling in CALLINGS or not stage in ["opening", "bellsmith", "water"]:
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
	var path := folder.path_join("earned-" + stage + "-" + calling + ".json")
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
	if passed and stage in ["bellsmith", "water"]:
		deadline = Time.get_ticks_msec() + 240000
		passed = await bellsmith()
	if passed and stage == "water":
		deadline = Time.get_ticks_msec() + 240000
		passed = await water_routes()
	stop()
	# Emit machine-readable outcome even when the earned route has a blocker.
	print("CALLINGS_QA_RESULT " + JSON.stringify({"calling":calling, "stage":stage, "passed":passed and failures == 0, "checks":checks, "failures":failures, "level":g.player.level, "xp":g.player.xp, "kills":g.flags.kills, "alive":g.player.alive, "wood":g.flags.wood, "silver":g.flags.silver, "taken":g.flags.taken, "opening_verified":earned_opening, "materials_verified":materials_verified, "rain_bell":g.flags.rain_bell, "durable_bell":durable_bell, "durable_south":durable_south, "durable_water":durable_water, "tower_open":g.tower_open(), "warden":g.flags.warden, "objective":g.quest_info()[0], "sluices":g.flags.sluices, "casts_by_slot":casts, "min_hp_fraction":min_hp, "potions_used":potions_used, "potions_bought":potions_bought, "gear":g.flags.gear, "coins":g.flags.coins, "chorling":g.flags.companion}))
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
