extends SceneTree
## Save-safe offline starter resume, real save/load and real title button.
## Run with a fresh BELLROOT_QA_SAVE_ROOT and -- --world-url=off --chimecross-playtest.
## --boot-only additionally requires that deferred exported art is absent.
var checks := 0
var fails := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("STARTER_RESUME_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var args := OS.get_cmdline_user_args()
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty() or not "--world-url=off" in args or not "--chimecross-playtest" in args:
		quit(2)
		return
	var path := scratch.path_join("starter-resume-hero.json")
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		if FileAccess.file_exists(path + suffix):
			quit(2)
			return
	if "--boot-only" in args:
		for asset in ["res://art/arrivals/lebellia_arrival.ogv", "res://art/arrivals/cloudgrove_painted.png", "res://art/ambience/cloudgrove_skyline.ogg"]:
			check(not ResourceLoader.exists(asset), "deferred asset genuinely absent: " + asset)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node = world.game
	var pack: Node = world.later_pack
	var store := load("res://scripts/save_store.gd")
	check(game._resume_offline(), "test endpoint explicitly off")
	game.save_path = path
	# Native fixture mounts no far pack. On boot-only export, the actual
	# deferred resources above are absent even before this state is set.
	pack.mount_path = scratch.path_join("absent-later.pck")
	pack.setup(PackedStringArray(["--later-pack=99000000"]))
	check(not pack.mounted and pack.state == "idle", "far pack deliberately absent")
	var initial: Dictionary = {}
	for calling in ["bellstaff", "bow", "blades", "hammer", "windhook"]:
		game.new_game(calling, "ResumeQA")
		if world.arrival.locked(): world.arrival.finish()
		game.hud.close_menus()
		check(game.save_game(), calling + " writes native starter checkpoint")
		var before: Dictionary = store.read(path)
		if calling == "bellstaff": initial = before.duplicate(true)
		check(game.starter_resume_safe(before, true), calling + " valid starter eligible")
		if not game.starter_resume_safe(before, true):
			print("STARTER_RESUME_DEBUG ", calling, " flags=", before.get("flags", {}))
		check(not game.starter_resume_safe(before, false), calling + " online remains fenced")
		check(not game.saved_hero_requires_later_pack(), calling + " exact saved reading qualifies")
		var hash_before := FileAccess.get_sha256(path)
		var expected := Vector3(before.pos[0], 0.0, before.pos[1])
		game.player.global_position += Vector3(1.5, 0, 1)
		game.hud.continue_button.disabled = false
		game.hud.continue_button.text = "Continue"
		game.hud._hold_continue_for_later_pack()
		check(not game.hud.continue_button.disabled and game.hud.continue_button.text == "Continue", calling + " genuine title action not blocked")
		game.hud.continue_button.pressed.emit()
		check(game.player.global_position == expected and game.player.class_id == calling and game.flags.companion == "drizzlet", calling + " actual Continue restored hero position, class, companion")
		check(not pack.mounted and pack.state == "idle", calling + " Continue did not request pack")
		check(FileAccess.get_sha256(path) == hash_before, calling + " Continue preserved exact save file")
		await process_frame
	# Classifier rejection examples, based on a real checkpoint. Unknown flags
	# are safe to preserve after mount, but must not become fast-path eligible.
	if not initial.is_empty():
		var cases: Array = [
			["high level", {"level":8}, {}],
			["far road", {"pos":[125.0,15.0]}, {}],
			["corrupt offworld", {"pos":[-5000.0,0.0]}, {}],
			["late stone", {"waystones":["Chimecross","Reedmarsh"]}, {}],
			["late discovery", {}, {"discovered_regions":["Chimecross","Lebellia"]}],
			["late chapter", {}, {"chests":["lebellia_test_road_open"]}],
			["late sky", {}, {"sky":"tie"}],
			["late gate", {}, {"warden":true}],
			["cloud marker", {}, {"cloudgrove_intro_seen":true}],
			["future state", {}, {"future_region_state":{"x":true}}],
			["custom look", {}, {"look":{"outfit":"sky_robe"}}],
			["late equipped gear", {}, {"gear":{"weapon":"w_staff0","armour":"lebellia_inkscribe_coat"}}],
		]
		for row in cases:
			var item := initial.duplicate(true)
			item.merge(row[1], true)
			item.flags.merge(row[2], true)
			check(not game.starter_resume_safe(item, true), "reject " + str(row[0]))
	# Exercise the ordinary first Wren dialogue/save callback (not a route
	# certification). A real early story receipt must still be eligible.
	game._talk_wren()
	var first_wren: Dictionary = store.read(path)
	check(first_wren.flags.get("talked", false), "normal first Wren dialogue committed")
	check(game.starter_resume_safe(first_wren, true), "earned early Wren receipt remains eligible")
	game.hud.close_menus()
	# A terminal failed far-pack transfer need not strand an offline starter.
	pack._mount_failed()
	game.hud.continue_button.disabled = false
	game.hud.continue_button.text = "Continue"
	game.hud._hold_continue_for_later_pack()
	check(not game.hud.continue_button.disabled and game.hud.continue_button.text == "Continue", "failed far pack leaves starter Continue ready")
	game.hud.continue_button.pressed.emit()
	check(game.flags.talked and pack.state == "failed" and not pack.mounted, "first Wren hero restores without retrying failed pack")
	pack.setup(PackedStringArray(["--later-pack=99000000"]))
	# Backup recovery through actual validated read: preserve both raw files.
	check(game.save_game(), "backup recovery A")
	game.flags.coins = 123
	check(game.save_game(), "backup recovery B")
	var backup: Dictionary = store.read(path + ".bak")
	var backup_hash := FileAccess.get_sha256(path + ".bak")
	var bad := FileAccess.open(path, FileAccess.WRITE)
	bad.store_string("{truncated")
	bad.close()
	var bad_hash := FileAccess.get_sha256(path)
	check(not game.saved_hero_requires_later_pack(), "validated starter backup still eligible")
	check(game.load_game() and game.flags.coins == int(backup.flags.coins), "real backup Continue succeeds without pack")
	check(FileAccess.get_sha256(path + ".bak") == backup_hash and FileAccess.get_sha256(path) == bad_hash, "backup Continue does not alter either file")
	# A valid later checkpoint must still be fenced at both entry points;
	# the currently loaded in-memory starter and its file cannot be altered.
	var late: Dictionary = backup.duplicate(true)
	late.level = 12
	late.pos = [125, 10]
	late.flags.chests.append("lebellia_test_road_open")
	check(store.write(path, late), "valid late checkpoint written")
	var later_hash := FileAccess.get_sha256(path)
	var current: Vector3 = game.player.global_position
	var previous_coins: int = game.flags.coins
	game.hud.continue_button.disabled = false
	game.hud._hold_continue_for_later_pack()
	check(game.hud.continue_button.disabled and pack.state == "loading" and not pack.mounted, "late title must still wait")
	check(not game.load_game(), "late direct Continue still fenced")
	check(game.player.global_position == current and game.flags.coins == previous_coins and FileAccess.get_sha256(path) == later_hash, "late wait retains exact checkpoint and live hero")
	world.queue_free()
	await process_frame
	print("STARTER_RESUME ", checks, " checks; ", fails, " failures")
	quit(0 if fails == 0 else 1)
