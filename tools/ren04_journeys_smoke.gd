extends SceneTree
const Ren := preload("res://scripts/renaissance_journeys.gd")
const Encounters := preload("res://scripts/dungeon_encounters.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Main := preload("res://main.tscn")
const Lite := preload("res://scripts/lite.gd")
const SaveStore := preload("res://scripts/save_store.gd")
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var f := {"coins":1000,"bag":{"spark":5,"bark":5,"shard":5},"discovered_regions":[]}
	var ok: bool = not Ren.furnish(f,"lantern") and Ren.buy_home(f) and not Ren.buy_home(f)
	ok = ok and Ren.furnish(f,"lantern") and not Ren.furnish(f,"lantern") and f.coins == 640 and f.bag.spark == 3
	ok = ok and not Ren.accept(f,"deep",1) and Ren.accept(f,"sunken",12) and not Ren.claim(f)
	ok = ok and not Ren.complete(f,"sunken","lanes") and Ren.complete(f,"sunken","runes") and Ren.claim(f) and not Ren.claim(f)
	ok = ok and Ren.accept(f,"sunken",12) and Ren.abandon(f) and not Ren.claim(f)
	ok = ok and Encounters.make_plan("forge",1,["imp","golem"],4,"lanes").hazard == "lanes"
	ok = ok and not Ren.pledge(f,"keepers")
	f.discovered_regions = Ren.STORY_REGIONS.duplicate()
	ok = ok and Ren.pledge(f,"keepers") and not Ren.pledge(f,"wayfarers")
	Ren.record(f,"imp")
	Ren.record(f,"imp")
	var restored: Variant = JSON.parse_string(JSON.stringify(f))
	ok = ok and Ren.home_owned(restored) and Ren.kills(restored,"imp") == 2 and "lantern" in Ren.furnishings(restored)
	if not ok:
		push_error("REN04_LOGIC_FAIL")
		quit(1)
		return
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty():
		quit(2)
		return
	Lite.cached = 1
	var world := Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path = scratch.replace("\\","/").path_join("ren04.json")
	game.new_game("bellstaff")
	game.started = true
	game.flags.coins = 1000
	Items.add(game.flags,"spark",5)
	game.player.global_position = Rooms.LIST.bellkeeper_cottage.door
	ok = ok and Rooms.interact(game) and game.hud.windows.mode == "home"
	ok = ok and Ren.buy_home(game.flags)
	game.hud.windows.close()
	ok = ok and Rooms.interact(game) and Rooms.at(game.player.global_position) == "bellkeeper_cottage"
	ok = ok and Ren.furnish(game.flags,"lantern")
	world.room_stream.refresh_home()
	ok = ok and world.room_stream.live.bellkeeper_cottage.get_node("Furnishings").get_child_count() == 1
	game.save_game()
	ok = ok and game.load_game() and Ren.home_owned(game.flags) and "lantern" in Ren.furnishings(game.flags)
	game.hud.windows.open("journal","",3)
	ok = ok and game.hud.windows.body.get_child_count() > 5
	game.hud.windows.open("journal","",4)
	ok = ok and game.hud.windows.body.get_child_count() > 5
	game.hud.windows.close()
	game.player.level = 35
	ok = ok and Ren.accept(game.flags,"forge",35)
	ok = ok and game.dungeon.enter("forge") and game.dungeon.encounter.profile == "lanes"
	game.dungeon.leave()
	ok = ok and not Ren.ready(game.flags) and not Ren.claim(game.flags)
	ok = ok and game.dungeon.enter("forge")
	game.dungeon.build_floor(game.dungeon.info().floors)
	for foe in game.dungeon.foes:
		foe.alive = false
	game.dungeon._process(0.0)
	ok = ok and Ren.ready(game.flags)
	var before: int = game.flags.coins
	game.dungeon.leave()
	ok = ok and Ren.claim(game.flags) and game.flags.coins == before + 220 and not Ren.claim(game.flags)
	game.save_game()
	ok = ok and game.load_game() and int(game.flags.renaissance.expeditions) == 1
	var path: String = game.save_path
	game.save_path = scratch.path_join("missing_directory/rollback.json")
	game.player.level = 35
	game.hud.windows._journey_action(func(): return Ren.accept(game.flags,"forge",35))
	ok = ok and Ren.active(game.flags) == "" and int(game.flags.renaissance.expeditions) == 1
	game.save_path = path
	var bad := {"class":"bellstaff","flags":{"renaissance":{"creatures":{"imp":-1}}},"level":1,"xp":0,"pos":[0,0]}
	ok = ok and not SaveStore.valid(bad)
	print("REN04_JOURNEYS_PASS" if ok else "REN04_JOURNEYS_FAIL")
	world.queue_free()
	await process_frame
	quit(0 if ok else 1)
