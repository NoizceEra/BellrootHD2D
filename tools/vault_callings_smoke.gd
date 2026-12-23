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

func fight(id:String,touch:bool)->bool:
	var foe:Node=active_foe(id)
	check("one live foe "+id,is_instance_valid(foe))
	if not is_instance_valid(foe):return false
	var spawn:Vector3=R.CENTERS[A.REGION]+A.SPAWNS[id]
	if not await corridor_to(spawn+Vector3(0,0,4.2),touch):return false
	g.target=null
	g.cycle_target()
	check("normal target selection "+id,g.target==foe)
	var start_hp:float=foe.hp
	var min_hp:float=g.player.hp
	var casts:=0
	var warnings:=0
	var last_warning:Label3D
	var start:=Time.get_ticks_msec()
	var end:=mini(start+35000,deadline)
	var kit:String=g.player.class_id
	var reach:=4.2 if kit in ["bow","bellstaff"] else (2.8 if kit=="windhook" else 1.9)
	while is_instance_valid(foe) and foe.alive and g.player.alive and Time.get_ticks_msec()<end:
		g.target=foe
		min_hp=minf(min_hp,g.player.hp)
		var distance:float=g.player.global_position.distance_to(foe.global_position)
		var cue:Label3D
		for n in g.combat.find_children("*","Label3D",true,false):
			if n.text.contains(" | "):cue=n;break
		if is_instance_valid(cue) and cue!=last_warning:
			warnings+=1
			last_warning=cue
		var direction:Vector3=foe.global_position-g.player.global_position
		if distance>reach+.25:
			g.player.forced_input=Vector2(direction.x,direction.z).normalized()
		else:stop_input()
		if kit in ["hammer","windhook"] and g.player.shield<5:
			if g.cast_slot(3):casts+=1
		if kit=="bellstaff" and g.player.hp<g.player.max_hp*.7:
			if g.cast_slot(1):casts+=1
		if distance<=reach+.5:
			if g.cast_slot(0):casts+=1
			if kit!="bellstaff" and g.cast_slot(1):casts+=1
			if kit!="windhook" and g.cast_slot(2):casts+=1
		await physics_frame
	stop_input()
	check("real casts "+id,casts>0 and foe.hp<start_hp)
	check("actual defeat "+id,g.player.alive and not foe.alive and g.deep_progress.defeated.has(id))
	print("VAULT_BALANCE ",kit," ",id," hp=",g.player.hp,"/",g.player.max_hp," min_hp=",min_hp," mana=",g.player.mana," casts=",casts," warnings=",warnings," real_ms=",Time.get_ticks_msec()-start)
	return g.player.alive and not foe.alive
func interact_site(target: Vector3, expected_stage: int, touch: bool) -> bool:
	if not await corridor_to(target, touch):
		return false
	g.interact()
	return await wait_until(func() -> bool: return g.vault_stage() == expected_stage, 2500)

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

func _run()->void:
	print("BENCHMARK_BEGIN")
	deadline=Time.get_ticks_msec()+180000
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var calling:=OS.get_environment("BELLROOT_QA_CALLING")
	if not DirAccess.dir_exists_absolute(scratch) or calling not in ["bow","bellstaff","blades","hammer","windhook"]:quit(2);return
	print("SCENE_INSTANTIATE")
	var main:=Main.instantiate()
	print("SCENE_INSTANTIATED")
	root.add_child(main)
	print("SCENE_ADDED")
	await process_frame
	print("SCENE_FRAME_READY")
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game(calling)
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.options.touch="on"
	g.options.reduced_motion=true
	g.options.readable_text=true
	g.apply_options()
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("eligible charter",g.accept_underroot_charter())
	g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
	g.player.level=16
	g.player.refresh_stats()
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
	print("BALANCE_START ",calling," level=",g.player.level," gear=",g.flags.gear," hp=",g.player.hp," mana=",g.player.mana)
	check("fixture checkpoint",g.save_game())
	check("preview registry",g.world.region_stream.registry.enable_underroot_preview())
	g.world.region_stream.ensure("underroot_annex")
	g.dungeon._move(R.port("underroot_annex","east"))
	await physics_frame
	Engine.time_scale=3.0
	check("starts Annex east gate", R.at(g.player.global_position) == "underroot_annex" and R.next_at(g.player.global_position) == A.REGION)
	var ordinary_bag: Dictionary = g.flags.bag.duplicate(true)
	var ordinary_gear: Dictionary = g.flags.gear.duplicate(true)
	var ordinary_coins: int = g.flags.coins
	var ordinary_xp: int = g.player.xp

	g.interact()
	check("actual east-gate entry", await wait_until(func() -> bool: return R.at(g.player.global_position) == A.REGION, 3500))
	check("stage zero on entry", g.vault_stage() == 0)
	check("listener gate closed", not g.vault_advance("listen"))
	if not await fight("vault_listener",false):
		Engine.time_scale=1.0
		await cleanup(main)
		print("VAULT_CALLINGS %s %d checks, %d failures" % [calling,checks,failures])
		quit(1)
		return
	check("listen actual interaction", await interact_site(R.CENTERS[A.REGION] + A.SITES.listen, 1, true))
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check("relay spawned after gate", is_instance_valid(active_foe("vault_relay")))
	check("relay gate closed", not g.vault_advance("relay"))
	if not await fight("vault_relay",true):
		Engine.time_scale=1.0
		await cleanup(main)
		print("VAULT_CALLINGS %s %d checks, %d failures" % [calling,checks,failures])
		quit(1)
		return
	check("relay actual interaction", await interact_site(R.CENTERS[A.REGION] + A.SITES.relay, 2, false))
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	var boss: Node = active_foe("vault_custodian")
	check("custodian stage gate and stats", is_instance_valid(boss) and boss.hp == 180.0 and not g.vault_advance("custodian"))
	if not await fight("vault_custodian",false):
		Engine.time_scale=1.0
		await cleanup(main)
		print("VAULT_CALLINGS %s %d checks, %d failures" % [calling,checks,failures])
		quit(1)
		return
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
	check("reload stage four",g.save_game() and g.load_game() and g.vault_stage()==4)
	Engine.time_scale=1.0
	await cleanup(main)
	print("VAULT_CALLINGS %s %d checks, %d failures" % [calling,checks,failures])
	quit(0 if failures==0 else 1)
