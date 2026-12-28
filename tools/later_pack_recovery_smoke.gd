extends SceneTree
## QA fixture only: native engine, isolated save and PCK, real title button,
## pack mount and departure methods. No production accounts or progression.
var checks := 0
var fails := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("LATER_RECOVERY_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty() or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2)
		return
	var save_path := scratch.path_join("later-recovery-hero.json")
	var fixture_path := scratch.path_join("later-recovery-fixture.txt")
	var valid_path := scratch.path_join("later-recovery-valid.pck")
	var attempt_path := scratch.path_join("later-recovery-attempt.pck")
	for path in [save_path, fixture_path, valid_path, attempt_path]:
		if FileAccess.file_exists(path):
			quit(2)
			return
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node = world.game
	var pack: Node = world.later_pack
	check(pack.mounted, "native without streaming argument starts mounted")
	game.save_path = save_path
	game.new_game("hammer")
	if world.arrival.locked(): world.arrival.finish()
	game.hud.close_menus()
	game.flags.chests.append("lebellia_test_road_open") # explicit gate-isolation fixture, not earned campaign QA
	game.player.level = 12
	game.player.refresh_stats()
	game.flags.coins = 500
	check(game.save_game(), "isolated fixture saved")
	var save_hash := FileAccess.get_sha256(save_path)
	var file := FileAccess.open(fixture_path, FileAccess.WRITE)
	file.store_string("original far-lands fixture")
	file.close()
	var packer := PCKPacker.new()
	check(packer.pck_start(valid_path) == OK, "synthetic real GDPC created")
	check(packer.add_file("res://later_recovery_smoke_only.txt", fixture_path) == OK, "unique pack entry added")
	check(packer.flush() == OK, "synthetic PCK flush")
	file = FileAccess.open(valid_path, FileAccess.READ)
	var expected := file.get_length()
	file.close()
	check(not FileAccess.file_exists("res://later_recovery_smoke_only.txt"), "fixture entry absent before mount")
	file = FileAccess.open(attempt_path, FileAccess.WRITE)
	file.store_string("short transfer")
	file.close()
	pack.mount_path = attempt_path
	pack.setup(PackedStringArray(["--later-pack=%d" % expected]))
	var arrivals: Array = []
	pack.arrived.connect(func(): arrivals.append("mounted"))
	game.hud.continue_button.disabled = false
	game.hud._hold_continue_for_later_pack()
	check(game.hud.continue_button.disabled and not pack.mounted, "pending Continue blocked")
	pack._process(0.2)
	check(pack.state == "failed" and not pack.mounted and arrivals.is_empty(), "short pack rejected")
	check(not game.hud.continue_button.disabled and game.hud.continue_button.text == "Retry journey download", "visible retry action")
	check(not game.load_game(), "direct recovery entry fenced")
	check(FileAccess.get_sha256(save_path) == save_hash, "direct Continue preserved exact save bytes")
	pack._process(0.2)
	check(pack.state == "failed" and arrivals.is_empty(), "repeat bad file has no successful mount")
	game.hud.continue_button.pressed.emit()
	check(pack.state == "loading" and game.hud.continue_button.disabled, "retry action requests pack, not gameplay")
	check(FileAccess.get_sha256(save_path) == save_hash and game.flags.coins == 500, "retry preserved hero save and coins")
	var cloud: GDScript = load("res://scripts/cloudgrove.gd")
	var city: GDScript = load("res://scripts/lebellia.gd")
	var willow: GDScript = load("res://scripts/willowmere.gd")
	var lotte: Vector3 = game.town.npc_position("hopper")
	game.dungeon._move(lotte + Vector3(0,0,0.7))
	var departure: Vector3 = game.player.global_position
	check(game.town.nearby() == "hopper", "real sky ferry location")
	check(not game.sky_ferry(true) and game.player.global_position == departure and game.flags.coins == 500, "sky departure waits without fee")
	check(not world.region_stream.capital_transition and not world.region_stream.live.has("cloudgrove"), "no sky build was staged")
	check(not city.move(game, city.ARRIVAL, 10) and game.flags.coins == 500 and game.player.global_position == departure, "capital departure waits without fee")
	check(not world.region_stream.capital_transition and not world.region_stream.live.has("lebellia"), "no capital build was staged")
	game.dungeon._move(willow.FERRY)
	var willow_from: Vector3 = game.player.global_position
	game.interact()
	check(game.player.global_position == willow_from and not world.region_stream.live.has("willowmere"), "mainland Willowmere entry waits")
	check(FileAccess.get_sha256(save_path) == save_hash, "blocked travel preserved exact checkpoint")
	check(DirAccess.copy_absolute(valid_path, attempt_path) == OK, "copy exact valid fixture")
	pack.request()
	pack._process(0.2)
	check(pack.mounted and pack.state == "mounted" and arrivals == ["mounted"], "valid retry mounts exactly once")
	check(not game.hud.continue_button.disabled and game.hud.continue_button.text == "Continue", "Continue restored only after mount")
	check(FileAccess.get_file_as_string("res://later_recovery_smoke_only.txt") == "original far-lands fixture", "actual packed bytes readable")
	check(FileAccess.get_sha256(save_path) == save_hash, "mount itself did not change saved hero")
	check(game.require_later_pack(), "ready gate permits unchanged travel logic")
	pack.request()
	check(arrivals.size() == 1 and not pack.is_processing(), "ready request is inert")
	check(game.load_game(), "native Continue succeeds after verified mount")
	# Continue leaves an eligible native hero near the sky ferry. Exercise
	# world ownership while a staged destination is only partly prepared.
	# This is a deliberate active-prefetch shutdown, not a wait-for-ready.
	world.region_stream.prepare_near_ferry(Vector3(-5.8, 0, 5.0), true)
	check(world.region_stream.prep_root != null and not world.region_stream.prep_steps.is_empty()
		and not world.region_stream.live.has("cloudgrove"), "staged prefetch pending at shutdown")
	var stream_ref: WeakRef = weakref(world.region_stream)
	world.queue_free()
	await process_frame
	check(not is_instance_valid(world) and stream_ref.get_ref() == null,
		"active prefetch releases world and RegionStream on scene teardown")
	print("LATER_RECOVERY ", checks, " checks; ", fails, " failures")
	quit(0 if fails == 0 else 1)
