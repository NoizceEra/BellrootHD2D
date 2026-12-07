extends SceneTree
## M24 integration: solo finale, finite rewards, Cloudgrove decision, older saves.
const Items := preload("res://scripts/items.gd")
const Finale := preload("res://scripts/m24_finale.gd")
const SaveStore := preload("res://scripts/save_store.gd")

class FakeDiscord extends Node3D:
	var kind: String = "snarl"
	var xp: int = 10
	var level: int = 4
	var title: String = "Road Discord"
	func is_discord() -> bool:
		return true
	func is_guardian() -> bool:
		return false

func fail(why: String) -> void:
	push_error("M24_FAIL: " + why)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = ProjectSettings.globalize_path("user://bellroot_m24_smoke_temp.json")
	game.new_game("bellstaff")
	if Finale.unlocked(game.flags) or game.town.quest_of("lantern-keeper") != "" or game.town.finale_sign.visible:
		fail("new journey exposed finale too early")
		return
	# The existing first-game Chorus, not five optional region records, opens M24.
	game.flags.done = true
	game.flags.chorus = true
	if not Finale.unlocked(game.flags) or Finale.stage(game.flags) != "watch":
		fail("main campaign gate")
		return
	if game.town.quest_of("lantern-keeper") != Finale.FIRST or not game.town.accept(Finale.FIRST):
		fail("opening quest not offered")
		return
	if game.town.can_finish(Finale.FIRST):
		fail("watch finished without combat")
		return
	for i in 2:
		var enemy := FakeDiscord.new()
		game.world.add_child(enemy)
		game.town.on_kill(enemy)
		enemy.queue_free()
	if int(game.flags.quests[Finale.FIRST].n) != 2 or game.town.can_finish(Finale.FIRST):
		fail("two Discords counted as three")
		return
	var last_enemy := FakeDiscord.new()
	game.world.add_child(last_enemy)
	game.town.on_kill(last_enemy)
	last_enemy.queue_free()
	if not game.town.can_finish(Finale.FIRST) or not game.town.finish(Finale.FIRST):
		fail("watch reward/progression")
		return
	if game.town.finish(Finale.FIRST):
		fail("watch duplicate reward")
		return
	if Finale.stage(game.flags) != "lantern" or game.town.quest_of("lantern-keeper") != Finale.LAST:
		fail("follow-up quest not unlocked")
		return
	if not game.town.accept(Finale.LAST):
		fail("lantern commission not accepted")
		return
	Items.add(game.flags, "bark", 3)
	if game.town.can_finish(Finale.LAST):
		fail("underfunded materials accepted")
		return
	Items.add(game.flags, "bark", 1)
	var paid: int = Items.count(game.flags, "bark")
	var coins_before: int = int(game.flags.coins)
	if not game.town.finish(Finale.LAST) or Items.count(game.flags, "bark") != paid - 4 or int(game.flags.coins) != coins_before + 350:
		fail("real material payment")
		return
	if not Finale.complete(game.flags) or game.town.finish(Finale.LAST) or game.town.quest_of("lantern-keeper") != "" or int(game.flags.coins) != coins_before + 350:
		fail("finite completion and no duplicate")
		return
	game.town._process(0.016)
	if not game.town.finale_sign.visible or not game.town.finale_light.visible or not game.town.finale_beacon.visible:
		fail("in-world passage not visibly restored")
		return
	if not Finale.ending(game.flags).contains("journey continues"):
		fail("epilogue lacks ongoing play")
		return
	var original_sky: String = str(game.flags.sky)
	for choice in ["tie", "free", ""]:
		game.flags.sky = choice
		var words: String = Finale.sky_acknowledgement(game.flags)
		if choice == "tie" and not words.contains("tethers hold"):
			fail("tied branch altered")
			return
		if choice == "free" and not words.contains("sails remain free"):
			fail("free branch altered")
			return
		if choice == "" and not words.contains("remains its own decision"):
			fail("unset branch overwritten")
			return
		if game.flags.sky != choice:
			fail("reading epilogue changed Cloudgrove")
			return
	game.flags.sky = original_sky
	var json: Variant = JSON.parse_string(JSON.stringify(game.flags))
	if not Finale.complete(json) or Finale.stage(json) != "complete":
		fail("JSON state persistence")
		return
	game.save_game()
	if not game.load_game() or not Finale.complete(game.flags) or Finale.stage(game.flags) != "complete":
		fail("save/reload finale")
		return
	game.town._process(0.016)
	if not game.town.finale_sign.visible or game.town.quest_of("lantern-keeper") != "":
		fail("restored state after reload")
		return
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		var p: String = game.save_path + suffix
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	print("M24_PASS: original-Chorus gating, finite combat and materials, no replay rewards, local world repair, all sky branches, JSON/save reload, continuing world")
	quit(0)
