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
	# W23: repeat runs never duplicate seals; legacy rewards require actual distinct claims.
	var heritage := preload("res://scripts/heritage.gd")
	var oath: Dictionary = {"coins":0,"bag":{},"discovered_regions":Ren.STORY_REGIONS.duplicate(),"restored_sites":heritage.SITES.keys(),"willowmere_journey":{"phase":3}}
	for choice in ["keepers","wayfarers"]:
		var journey := oath.duplicate(true)
		ok = ok and Ren.pledge(journey,choice) and not Ren.claim_legacy(journey)
		for id in Ren.CONTRACTS:
			ok = ok and Ren.accept(journey,id,50) and not Ren.claim(journey)
			ok = ok and Ren.complete(journey,id,Ren.CONTRACTS[id].modifier) and Ren.claim(journey)
		ok = ok and Ren.accept(journey,"sunken",50) and Ren.complete(journey,"sunken","runes") and Ren.claim(journey)
		ok = ok and Ren.seals(journey).size()==4 and journey.renaissance.expeditions==5
		var missing_site := journey.duplicate(true)
		missing_site.restored_sites.pop_back()
		ok = ok and not Ren.claim_legacy(missing_site)
		var old_save := journey.duplicate(true)
		old_save.renaissance.erase("expedition_seals")
		ok = ok and Ren.seals(old_save).is_empty() and not Ren.claim_legacy(old_save)
		var reward: String = Ren.legacy_reward(journey)
		ok = ok and reward==("bell_4" if choice=="keepers" else "charm_4")
		ok = ok and Ren.can_claim_legacy(journey) and Ren.claim_legacy(journey) and Items.count(journey,reward)==1 and not Ren.claim_legacy(journey)
		var roundtrip: Dictionary = JSON.parse_string(JSON.stringify(journey))
		ok = ok and Ren.legacy_claimed(roundtrip) and not Ren.claim_legacy(roundtrip)
	# Exercise real UI claim, failed save rollback, then persistence.
	game.flags.discovered_regions=Ren.STORY_REGIONS.duplicate()
	game.flags.restored_sites=heritage.SITES.keys()
	game.flags.renaissance.pledge="keepers"
	game.flags.renaissance.expedition_seals=Ren.CONTRACTS.keys()
	game.flags.renaissance.expeditions=4
	game.save_path=scratch.path_join("missing_directory/rollback.json")
	var reward_before: int=Items.count(game.flags,"bell_4")
	game.hud.windows._journey_action(func(): return Ren.claim_legacy(game.flags))
	ok = ok and not Ren.legacy_claimed(game.flags) and Items.count(game.flags,"bell_4")==reward_before
	game.save_path=path
	game.hud.windows.open("journal","",4)
	var claim_button: Button
	for b in game.hud.windows.body.find_children("*","Button",true,false):
		if b.text=="Claim legendary relic": claim_button=b
	if claim_button==null or claim_button.disabled:
		ok=false
	else:
		claim_button.pressed.emit()
		ok = ok and Ren.legacy_claimed(game.flags) and Items.count(game.flags,"bell_4")==reward_before+1
	game.hud.windows.close()
	ok = ok and game.load_game() and Ren.legacy_claimed(game.flags) and Items.count(game.flags,"bell_4")==reward_before+1
	var invalid: Dictionary = {"class":"bellstaff","flags":{"renaissance":{"expeditions":4,"expedition_seals":["sunken","sunken"]}},"level":1,"xp":0,"pos":[0,0]}
	ok = ok and not SaveStore.valid(invalid)
	invalid.flags.renaissance={"pledge":"keepers","legacy_oath":"keepers"}
	ok = ok and not SaveStore.valid(invalid)
	print("REN04_JOURNEYS_PASS" if ok else "REN04_JOURNEYS_FAIL")
	world.queue_free()
	await process_frame
	quit(0 if ok else 1)
