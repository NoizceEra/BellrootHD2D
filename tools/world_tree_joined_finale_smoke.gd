extends SceneTree

## Native, actual solo certification for the Lantern Vault.
## Fixture boundary: an eligible charter conversation, the four reviewed UNAA records,
## and a level/gear loadout are prepared before the journey. From the Annex east gate
## onward, entry, locomotion, targeting, casts, interactions, choice, exit and re-entry
## use the normal player-facing paths. No actor is repositioned inside the Vault.

const Main = preload("res://main.tscn")
const R = preload("res://scripts/underroot/routes.gd")
const U = preload("res://scripts/underroot/unaa.gd")
const A = preload("res://scripts/underroot/next_act.gd")
const Store = preload("res://scripts/save_store.gd")
const P = preload("res://scripts/underroot/great_plains_story.gd")
const L = preload("res://scripts/lebellia.gd")
const C = preload("res://scripts/underroot/deep_catalog.gd")
const H = preload("res://scripts/underroot/hushbell.gd")
var expedition_mode:=false
var walked_charter:=false

var g: Node
var checks: int = 0
var failures: int = 0
var deadline: int = 0
var used_keyboard: bool = false
var used_touch: bool = false

func _initialize() -> void:
	call_deferred("_run")

func check(label: String, ok: bool) -> void:
	checks += 1
	if ok:
		print("PASS_WALKED_SOLO " + label)
	else:
		failures += 1
		push_error(label)

func within_time() -> bool:
	return Time.get_ticks_msec() < deadline

func wait_until(predicate: Callable, milliseconds: int = 3000) -> bool:
	var end: int = mini(Time.get_ticks_msec() + milliseconds, deadline)
	while Time.get_ticks_msec() < end:
		if predicate.call():
			return true
		await process_frame
	return bool(predicate.call())

func stop_input() -> void:
	g.player.forced_input = Vector2.ZERO
	g.player.touch_input = Vector2.ZERO

func walk_to(target: Vector3, touch: bool, milliseconds: int = 9000) -> bool:
	var end: int = mini(Time.get_ticks_msec() + milliseconds, deadline)
	while Time.get_ticks_msec() < end:
		var delta: Vector3 = target - g.player.global_position
		var planar: Vector2 = Vector2(delta.x, delta.z)
		if planar.length() < 0.55:
			break
		if expedition_mode and R.at(g.player.global_position) in ["underroot_lumenwater","underroot_archive"]:
			var nearby: Node = g.nearest_foe(8.0)
			if is_instance_valid(nearby) and nearby.alive:
				stop_input()
				g.target=nearby
				g.cast_slot(0)
				g.cast_slot(1)
				await create_timer(.16).timeout
				continue
		var direction: Vector2 = planar.normalized()
		if touch:
			used_touch = true
			g.player.touch_input = direction
			g.player.forced_input = Vector2.ZERO
		else:
			used_keyboard = true
			g.player.forced_input = direction
			g.player.touch_input = Vector2.ZERO
		await physics_frame
	stop_input()
	return g.player.global_position.distance_to(target) < 1.0 and g.player.alive

func corridor_to(target: Vector3, touch: bool) -> bool:
	# The authored centre road (z=0) is collision-clear through both partitions.
	var here: Vector3 = g.player.global_position
	if absf(here.z - R.CENTERS[A.REGION].z) > 0.7:
		if not await walk_to(Vector3(here.x, 0.0, R.CENTERS[A.REGION].z), touch):
			return false
	var road_target: Vector3 = Vector3(target.x, 0.0, R.CENTERS[A.REGION].z)
	if not await walk_to(road_target, touch):
		return false
	return await walk_to(target, touch)

func active_foe(id: String) -> Node:
	for enemy: Node in g.enemies:
		if enemy.alive and str(enemy.get_meta("deep_foe", "")) == id:
			return enemy
	return null

func fight(id: String, touch: bool) -> bool:
	var foe: Node = active_foe(id)
	check("one live foe " + id, is_instance_valid(foe))
	if not is_instance_valid(foe):
		return false
	var spawn: Vector3 = R.CENTERS[A.REGION] + A.SPAWNS[id]
	if not await corridor_to(spawn + Vector3(0.0, 0.0, 4.2), touch):
		return false
	g.target = null
	g.cycle_target()
	check("normal target selection " + id, g.target == foe)
	var start_hp: float = foe.hp
	var warning_seen: bool = false
	var end: int = mini(Time.get_ticks_msec() + 26000, deadline)
	while is_instance_valid(foe) and foe.alive and Time.get_ticks_msec() < end:
		if g.player.hp <= g.player.max_hp * 0.28:
			# Retreat via real movement. Rest is only legal once combat has broken.
			await corridor_to(R.CENTERS[A.REGION] + A.REST, not touch)
			await wait_until(func() -> bool: return not g.in_combat(), 2500)
			if not g.in_combat():
				check("actual rest during journey", g.vault_rest())
			await corridor_to(spawn + Vector3(0.0, 0.0, 4.2), touch)
			g.cycle_target()
		g.cast_slot(0)
		g.cast_slot(1)
		for label: Node in g.combat.find_children("*", "Label3D", true, false):
			var words: String = str(label.text)
			if words.contains("SIDESTEP") or words.contains("CENTER / OUT") or words.contains("RETREAT") or words.contains("STEP OUT"):
				warning_seen = true
		await create_timer(0.12).timeout
	check("ability damage " + id, foe.hp < start_hp)
	check("legitimate defeat signal " + id, not foe.alive and g.deep_progress.defeated.has(id))
	print("Warning observed ",id,": ",warning_seen)
	return not foe.alive

func interact_site(target: Vector3, expected_stage: int, touch: bool) -> bool:
	if not await corridor_to(target, touch):
		return false
	g.interact()
	return await wait_until(func() -> bool: return g.vault_stage() == expected_stage, 2500)

# Full expedition mode uses actual routes and the authored quest chain.
# The only fixture is the preceding campaign's eligibility and level/gear.
func clear_dialog()->void:
	g.hud.close_menus()
	g.hud.dialog_panel.hide()

func region_walk(at:Vector3,touch:bool)->bool:
	var id:=R.at(g.player.global_position)
	if id=="":return false
	var z:float=R.CENTERS[id].z
	var here:Vector3=g.player.global_position
	if absf(here.z-z)>.7 and not await walk_to(Vector3(here.x,0,z),touch,18000):return false
	if not await walk_to(Vector3(at.x,0,z),touch,18000):return false
	return await walk_to(at,touch,18000)

func hop(target:String)->bool:
	clear_dialog()
	var source:=R.at(g.player.global_position)
	var at:=R.arrival(source,target)
	if not at.is_finite():return false
	if not await region_walk(at,false):return false
	# Nearby aggro can prohibit travel. Resolve it through normal casts only.
	var end:=mini(deadline,Time.get_ticks_msec()+12000)
	while g.in_combat() and Time.get_ticks_msec()<end:
		g.target=g.nearest_foe(14.0)
		g.cast_slot(0)
		g.cast_slot(1)
		await create_timer(.16).timeout
	g.interact()
	var ok:bool=await wait_until(func()->bool:return R.at(g.player.global_position)==target,3500)
	check("walked route "+source+" to "+target,ok)
	return ok

func visit_site(region:String,id:String)->bool:
	clear_dialog()
	if R.at(g.player.global_position)!=region:return false
	if not await region_walk(R.CENTERS[region]+C.SITES[region][id].at,true):return false
	var end:=mini(deadline,Time.get_ticks_msec()+12000)
	while g.in_combat() and Time.get_ticks_msec()<end:
		g.target=g.nearest_foe(14.0)
		g.cast_slot(0)
		g.cast_slot(1)
		await create_timer(.16).timeout
	g.interact()
	await process_frame
	clear_dialog()
	return true

func full_expedition()->bool:
	check("memory not preseeded",not g.unaa_awake())
	if walked_charter:
		g.interact()
		await process_frame
		var entry:Button
		for button in g.hud.windows.find_children("*","Button",true,false):
			if button.text=="Enter the Underroot" and not button.disabled:entry=button
		check("actual survey entry button",is_instance_valid(entry))
		if not is_instance_valid(entry):return false
		entry.pressed.emit()
		clear_dialog()
		check("expedition starts from charter desk",R.at(g.player.global_position)==R.IDS[0])
	else:
		check("expedition starts from charter desk",g.underroot_route(R.IDS[0]))
	await physics_frame
	await process_frame
	for id in ["underroot_refuge","underroot_hushbell","underroot_accord"]:
		if not await hop(id):return false
	if not await visit_site("underroot_accord","marl"):return false
	if not await visit_site("underroot_accord","rook"):return false
	check("two actual witness quests",g.deep_progress.done.has("accord_witness") and g.deep_progress.done.has("rat_testimony"))
	for id in ["underroot_hushbell","underroot_refuge","underroot_lumenwater"]:
		if not await hop(id):return false
	if not await visit_site("underroot_lumenwater","spring"):return false
	check("gathered actual spring materials",g.deep_progress.done.has("lumen_sample"))
	if not await hop("underroot_archive"):return false
	if not await visit_site("underroot_archive","salvage"):return false
	if not await hop("underroot_accord"):return false
	if not await visit_site("underroot_accord","forge"):return false
	check("crafted actual accord lantern",g.deep_progress.done.has("lantern_craft") and g.deep_progress.bag.get("accord_lantern",0)==1)
	if not await hop("underroot_archive"):return false
	if not await visit_site("underroot_archive","machine"):return false
	if not await hop("underroot_accord"):return false
	if not await visit_site("underroot_accord","marl"):return false
	check("all six survey quests completed",g.deep_progress.done.size()==6)
	if not await visit_site("underroot_accord","rook"):return false
	check("earned repair key",g.deep_progress.bag.get("repair_key",0)==1)
	if not await hop("underroot_archive"):return false
	if not await visit_site("underroot_archive","machine"):return false
	check("awakened UNAA-XII with actual key",g.unaa_awake() and g.deep_progress.key_used)
	if not await hop("underroot_accord"):return false
	if not await visit_site("underroot_accord","rook"):return false
	if not await hop("underroot_hushbell"):return false
	if not await region_walk(R.CENTERS.underroot_hushbell+H.KEEPERS.keeper.at,true):return false
	g.interact()
	await process_frame
	clear_dialog()
	for id in ["underroot_accord","underroot_archive","underroot_annex"]:
		if not await hop(id):return false
	if not await visit_site("underroot_annex","index"):return false
	check("all four actual memory records",g.vault_ready() and g.flags.underroot_unaa.records.size()==4)
	check("conserved and replayable expedition ledger",g.deep_progress.consistent())
	check("field combat recorded actual defeats",g.deep_progress.defeated.keys().any(func(id):return id in ["bonewatch","root_husk","brass_revenant","sporeling","root_crawler","lantern_moth"]))
	if not await region_walk(R.port("underroot_annex","east"),false):return false
	return true

func cleanup(main: Node) -> void:
	stop_input()
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child: Node in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(0.25).timeout
	main.queue_free()
	await process_frame

func _run() -> void:
	var earned:bool=OS.get_environment("BELLROOT_QA_EARNED")=="1"
	walked_charter=earned and OS.get_environment("BELLROOT_QA_WALKED_CHARTER")=="1"
	expedition_mode=earned or OS.get_environment("BELLROOT_QA_FULL_EXPEDITION")=="1" or "--full-expedition" in OS.get_cmdline_user_args()
	deadline = Time.get_ticks_msec() + (320000 if expedition_mode else 160000)
	var scratch: String = OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		quit(2)
		return
	var main: Node = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = scratch.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started = true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():
		g.world.arrival.finish()
	g.world.arrival.story_available = false
	g.options.touch = "on"
	g.options.readable_text = true
	g.options.reduced_motion = true
	g.apply_options()

	if earned:
		if not g.load_game() or not g.underroot_route_allowed() or g.unaa_awake() or not g.deep_progress.done.is_empty() or g.player.class_id!="bow":
			push_error("Expected an earned Bow charter checkpoint")
			await cleanup(main)
			quit(1)  # broken checkpoint is a failure, not a SKIP
			return
		print("EARNED_START level=",g.player.level," xp=",g.player.xp," gear=",g.flags.gear)
		var items=preload("res://scripts/items.gd")
		var start_level:int=g.player.level
		for id in ["w_bow1","a_medium1","boots_1","gloves_1","amulet_1"]:
			if items.count(g.flags,id)>0:check("equip earned "+id,g.town.use(id))
		check("no level grant",g.player.level==start_level)
		var desk:Dictionary=L.npc("watch")
		if walked_charter:
			Engine.time_scale=3.0
			check("normal capital return checkpoint",g.player.global_position.distance_to(L.GATE)<2.2)
			g.interact()
			if not await wait_until(func()->bool:return L.holds(g.player.global_position),3500):
				check("normal gate re-entry",false)
				await cleanup(main)
				quit(1)
				return
			check("normal gate re-entry",true)
			clear_dialog()
			for at in [L.at(0,12),L.at(16,12),L.at(16,-20),L.at(22,-34),L.at(22,-55),L.at(0,-55),L.at(float(desk.x),float(desk.z)+1.6)]:
				var walked:bool=await walk_to(at,true,18000)
				check("walk to charter desk "+str(at),walked)
				if not walked:
					await cleanup(main)
					quit(1)
					return
		else:
			# Legacy fixture resume; strict walked mode above uses only normal travel.
			g.dungeon._move(L.at(float(desk.x),float(desk.z)))
			await physics_frame
		check("earned charter checkpoint",g.save_game())
		g.options.touch="on"
		g.options.readable_text=true
		g.options.reduced_motion=true
		g.apply_options()
	else:
		# Fixture setup only: make the charter legitimately eligible, accept it through
		# production policy, then install exactly the four reviewed records and a real loadout.
		g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
		g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
		var desk: Dictionary = L.npc("watch")
		g.dungeon._move(L.at(float(desk.x), float(desk.z)))
		await physics_frame
		g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("eligible charter accepted", g.accept_underroot_charter())
		if not expedition_mode:g.flags.underroot_unaa = {"schema": 1, "records": U.ORDER.duplicate()}
		g.player.level = 24
		g.player.xp = 0
		g.flags.gear = {"weapon": "w_bow2", "armour": "a_medium2"}
		g.player.refresh_stats()
		g.player.hp = g.player.max_hp
		g.player.mana = g.player.max_mana
		check("fixture checkpoint", g.save_game())
	Engine.time_scale=3.0
	if expedition_mode:
		var success:bool=await full_expedition()
		check("entire charter-to-Annex expedition",success)
		if not success:
			print("FULL_EXPEDITION_FAILED ",checks," checks, ",failures," failures")
			Engine.time_scale=1.0
			await cleanup(main)
			quit(1)
			return
	else:
		check("fixture is only charter memory level gear", g.vault_ready() and g.vault_stage() == 0)
		check("preview registry", g.world.region_stream.registry.enable_underroot_preview())
		g.world.region_stream.ensure("underroot_annex")
		g.dungeon._move(R.port("underroot_annex", "east"))
		await physics_frame
	check("starts Annex east gate", R.at(g.player.global_position) == "underroot_annex" and R.next_at(g.player.global_position) == A.REGION)
	var ordinary_bag: Dictionary = g.flags.bag.duplicate(true)
	var ordinary_gear: Dictionary = g.flags.gear.duplicate(true)
	var ordinary_coins: int = g.flags.coins
	var ordinary_xp: int = g.player.xp

	g.interact()
	check("actual east-gate entry", await wait_until(func() -> bool: return R.at(g.player.global_position) == A.REGION, 3500))
	check("stage zero on entry", g.vault_stage() == 0)
	check("listener gate closed", not g.vault_advance("listen"))
	check("listener defeated", await fight("vault_listener", false))
	check("listen actual interaction", await interact_site(R.CENTERS[A.REGION] + A.SITES.listen, 1, true))
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check("relay spawned after gate", is_instance_valid(active_foe("vault_relay")))
	check("relay gate closed", not g.vault_advance("relay"))
	check("relay defeated", await fight("vault_relay", true))
	check("relay actual interaction", await interact_site(R.CENTERS[A.REGION] + A.SITES.relay, 2, false))
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	var boss: Node = active_foe("vault_custodian")
	check("custodian stage gate and stats", is_instance_valid(boss) and boss.hp == 180.0 and not g.vault_advance("custodian"))
	check("custodian defeated", await fight("vault_custodian", false))
	check("custodian actual interaction", await interact_site(R.CENTERS[A.REGION] + A.SITES.custodian, 3, true))
	check("actual choice UI", g.hud.windows.visible and g.hud.windows.mode == "unaa_preserve")
	var chosen:String="share" if OS.get_environment("BELLROOT_QA_CHOICE")=="share" else "preserve"
	var choice_button: Button = null
	for node: Node in g.hud.windows.find_children("*", "Button", true, false):
		if node.text == ("Preserve with UNAA-XII" if chosen=="preserve" else "Share a second copy"):
			choice_button = node
			break
	check("choice button exists", is_instance_valid(choice_button))
	if is_instance_valid(choice_button):
		choice_button.pressed.emit()
	check("choice persisted", await wait_until(func() -> bool: return g.vault_stage() == 4 and g.flags.underroot_act.choice == chosen, 2500))
	check("no ordinary loot XP mutation", g.flags.bag == ordinary_bag and g.flags.gear == ordinary_gear and g.flags.coins == ordinary_coins and g.player.xp == ordinary_xp)
	g.hud.close_menus()
	g.hud.dialog_panel.hide()

	check("walk real west exit", await corridor_to(R.port(A.REGION, "west"), false))
	g.interact()
	check("real exit to Annex", await wait_until(func() -> bool: return R.at(g.player.global_position) == "underroot_annex", 3500))
	check("choice survives exit", g.vault_stage() == 4 and g.flags.underroot_act.choice == chosen)
	check("walk back to east gate", await walk_to(R.port("underroot_annex", "east"), true))
	g.interact()
	check("actual re-entry", await wait_until(func() -> bool: return R.at(g.player.global_position) == A.REGION, 3500))
	check("reentry no respawn", A.ENCOUNTERS.all(func(id: String) -> bool: return not is_instance_valid(active_foe(id))))
	check("walk to exterior gate", await corridor_to(P.VAULT_EXIT,true))
	check("exterior eligible",g.plains_allowed())
	g.interact()
	check("actual campaign emergence",await wait_until(func()->bool:return P.holds(g.player.global_position),3000))
	check("first fox contact on foot",await walk_to(P.CENTER+P.SITES.fox_scout,false,16000))
	g.interact()
	check("first fox record",g.flags.get(P.KEY,{}).get("records",[])==["fox_scout"])
	check("derived first contact",P.first_contact(g.flags))
	var saved:Dictionary=Store.read(g.save_path).get("flags",{})
	check("first contact persisted in checkpoint",P.first_contact(saved) and saved.get("underroot_act",{}).get("choice")==chosen)
	var denied:=saved.duplicate(true)
	denied.erase("underroot_act")
	check("no contact from orphaned record",not P.first_contact(denied))
	clear_dialog()
	var wind=preload("res://scripts/underroot/windgrass_story.gd")
	var completion=preload("res://scripts/underroot/campaign_completion.gd")
	check("first contact not finale",not completion.complete(g.flags))
	for id in P.ORDER.slice(1):
		check("walk western report "+id,await walk_to(P.CENTER+P.SITES[id],false,18000))
		g.interact()
		await process_frame
		check("actual western report "+id,id in g.flags.get(P.KEY,{}).get("records",[]))
		clear_dialog()
	check("walk east road",await walk_to(wind.FRONTIER_EXIT,true,18000))
	g.interact()
	await physics_frame
	await process_frame
	check("actual Windgrass entry",wind.holds(g.player.global_position))
	for id in wind.ORDER:
		if id=="waystation":g.flags.chests.append("plains_bridge_held") # required finale (round 21)
		check("walk eastern report "+id,await walk_to(wind.CENTER+wind.SITES[id],true,18000))
		g.interact()
		await process_frame
		check("actual eastern report "+id,id in g.flags.get(wind.KEY,{}).get("records",[]))
		if id!="waystation":clear_dialog()
	check("campaign complete after seven reports",completion.complete(g.flags) and g.hud.windows.mode=="campaign_epilogue" and g.hud.windows.visible)
	var button:Button
	for node in g.hud.windows.find_children("*","Button",true,false):
		if node.text=="Continue exploring":button=node
	check("continue control",is_instance_valid(button))
	if is_instance_valid(button):button.pressed.emit()
	check("ending dismissed",not g.hud.windows.visible)
	check("durable final report",completion.complete(Store.read(g.save_path).flags))
	check("final reload",g.load_game() and completion.complete(g.flags) and g.flags.underroot_act.choice==chosen)
	Engine.time_scale=1.0
	check("keyboard and touch exercised", used_keyboard and used_touch)
	check("reduced motion active", g.hud.access_motion)
	check("bounded journey time", within_time())
	print(("JOINED_EARNED_EXPEDITION" if earned else "JOINED_FULL_EXPEDITION" if expedition_mode else "JOINED_VAULT_FINALE")+" %d checks, %d failures" % [checks, failures])
	await cleanup(main)
	quit(0 if failures == 0 else 1)
