extends SceneTree
## Save/Continue depth (Ember-cover QA 2026-12-19): the gaps the existing
## save smokes leave open. save_recovery/m25 prove Store-level backup
## fallback and legacy migration; nothing proved (a) Continue through the
## real game after the primary checkpoint is truncated mid-write, with
## ch3_/ch4lb_ chests keys and bag inventory restored from the backup --
## not the newer corrupt state -- and re-committed durably, (b) unknown
## future flags surviving a load + re-save by this client, (c) an
## empty-flags minimal older save loading with fresh defaults, or
## (d) total loss (primary truncated, backup empty, staging garbage, only
## an uncommitted .tmp valid) refusing Continue with NO partial mutation
## of the live journey.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/save_continue_recovery_depth_smoke.gd
const Main = preload("res://main.tscn")
const Store = preload("res://scripts/save_store.gd")
const Ch3 = preload("res://scripts/ch3_lebellia_depth.gd")
const Ch4lb = preload("res://scripts/ch4_lumen_brass_depth.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SAVE_CONTINUE_DEPTH_FAIL " + label)
		print("FAIL ", label)

func _future_ok(flags: Dictionary) -> bool:
	# JSON round-trips numbers as floats; compare values, not Variant types.
	var nested: Variant = flags.get("future_wave_flag", {}).get("nested", [])
	return nested is Array and nested.size() == 2 and int(nested[0]) == 1 and nested[1] == "x"

func _write_raw(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(contents)
	file.close()

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("save_continue_depth.json")
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		if FileAccess.file_exists(g.save_path + suffix):
			DirAccess.remove_absolute(g.save_path + suffix)
	g.new_game("bellstaff")
	g.started = true

	# Checkpoint A: distinctive level/coins, ch3 + ch4lb chests keys, bag.
	var ch3_done: String = Ch3.done_key("ilex_petition_margin")
	var ch4lb_ask: String = Ch4lb.ask_key("sella_jar_for_plates")
	var ch4lb_done: String = Ch4lb.done_key("sella_jar_for_plates")
	g.player.level = 7
	g.flags.coins = 777
	g.flags.chests = [ch3_done, ch4lb_ask]
	g.flags.bag = {"potion_red": 5, "shard": 3}
	check(g.save_game(), "checkpoint A writes")

	# Checkpoint B (newer): primary becomes B, backup keeps A.
	g.player.level = 8
	g.flags.coins = 999
	g.flags.chests.append(ch4lb_done)
	g.flags.bag["shard"] = 9
	check(g.save_game(), "checkpoint B writes")
	check(int(Store.read(g.save_path).flags.coins) == 999, "primary is B before corruption")
	check(int(Store.read(g.save_path + ".bak").flags.coins) == 777, "backup is A before corruption")

	# Truncate the primary mid-JSON, as an interrupted write would.
	var whole := FileAccess.get_file_as_string(g.save_path)
	_write_raw(g.save_path, whole.substr(0, whole.length() / 2))
	check(g.has_save(), "Continue still offered after primary truncation")
	check(g.load_game(), "Continue loads after primary truncation")
	check(g.player.level == 7, "recovery restores backup level, not corrupt newer")
	check(int(g.flags.coins) == 777, "recovery restores backup coins")
	check(ch3_done in g.flags.chests and ch4lb_ask in g.flags.chests,
		"ch3_/ch4lb_ chests keys survive recovery")
	check(not ch4lb_done in g.flags.chests, "newer-only chests key not resurrected")
	check(int(g.flags.bag.get("potion_red", 0)) == 5 and int(g.flags.bag.get("shard", 0)) == 3,
		"bag inventory restored from backup")

	# Re-committing the recovered journey is durable and does not let the
	# truncated primary poison the backup.
	check(g.save_game(), "recovered journey re-saves")
	check(int(Store.read(g.save_path).flags.coins) == 777, "re-committed primary is recovered state")
	check(int(Store.read(g.save_path + ".bak").flags.coins) == 777,
		"truncated primary never poisoned backup on re-save")
	g.flags.coins = 1
	check(g.load_game() and int(g.flags.coins) == 777, "re-committed checkpoint reloads")

	# Forward tolerance: unknown future flag + top-level field load, and the
	# unknown flag is preserved across this client's re-save.
	var future: Dictionary = Store.read(g.save_path)
	future["future_top_level"] = 123
	future.flags["future_wave_flag"] = {"nested": [1, "x"]}
	check(Store.valid(future), "save with unknown future fields is valid")
	check(Store.write(g.save_path, future), "future-shaped save writes")
	check(g.load_game(), "future-shaped save loads")
	check(_future_ok(g.flags),
		"unknown future flag present after load")
	check(g.save_game(), "re-save after future-shaped load")
	check(_future_ok(Store.read(g.save_path).flags),
		"unknown future flag preserved across re-save")

	# Minimal older save: empty flags object, no party/builds/options/
	# waystones -- fresh defaults fill in through the real load.
	var minimal := {"class": "bow", "level": 3, "xp": 10, "pos": [0.6, 1.8], "flags": {}}
	check(Store.write(g.save_path, minimal), "minimal older save writes")
	check(g.load_game(), "minimal older save loads")
	check(g.player.class_id == "bow" and g.player.level == 3, "minimal save class/level applied")
	check(int(g.flags.coins) == 40, "absent coins default to fresh value")
	check(int(g.flags.bag.get("potion_red", 0)) == 2, "absent bag defaults to fresh kit")
	check(g.flags.chests.is_empty(), "absent chests default empty")
	check(g.waystones == ["Chimecross"], "absent waystones default to Chimecross")

	# Total loss: truncated primary, empty backup, garbage staging, and a
	# VALID but uncommitted .tmp. Continue must refuse and the live journey
	# must be byte-for-byte the state it was before the attempt.
	g.flags.coins = 4242
	g.flags.chests = [ch3_done]
	var live_level: int = g.player.level
	var live_pos: Vector3 = g.player.global_position
	_write_raw(g.save_path, whole.substr(0, whole.length() / 3))
	_write_raw(g.save_path + ".bak", "")
	_write_raw(g.save_path + ".bak.tmp", "{staging garbage")
	_write_raw(g.save_path + ".tmp", JSON.stringify(
		{"class": "hammer", "level": 9, "xp": 0, "pos": [9, 9], "flags": {"coins": 31337}}))
	check(Store.read(g.save_path).is_empty(), "uncommitted .tmp alone is never read")
	check(not g.has_save(), "Continue not offered on total loss")
	check(not g.load_game(), "Continue refuses on total loss")
	check(int(g.flags.coins) == 4242, "total loss leaves live coins untouched")
	check(g.player.level == live_level, "total loss leaves live level untouched")
	check(g.flags.chests == [ch3_done], "total loss leaves live chests untouched")
	check(g.player.global_position == live_pos, "total loss leaves live position untouched")

	# No files at all: same refusal, same untouched journey.
	for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
		if FileAccess.file_exists(g.save_path + suffix):
			DirAccess.remove_absolute(g.save_path + suffix)
	check(not g.has_save() and not g.load_game(), "no save files: Continue refuses")
	check(int(g.flags.coins) == 4242, "no save files: live journey untouched")

	print("save continue recovery depth smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
