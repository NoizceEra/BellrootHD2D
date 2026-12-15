extends SceneTree
## C02 boundary check using an isolated, legitimately earned Rain Bell save.
const Main = preload("res://main.tscn")
var checked := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func expect(ok: bool, label: String) -> void:
	checked += 1
	if not ok:
		failed += 1
	print("PASS " if ok else "FAIL ", label)

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var path := folder.path_join("underroot-wave03.json")
	if folder.is_empty() or not FileAccess.file_exists(path) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	var g: Node = main.game
	g.save_path = path
	g.new_game("bow")
	g.started = true
	if g.world.arrival.locked():
		g.world.arrival.finish()
	expect(g.load_game(), "reload the earned checkpoint")
	expect(g.flags.rain_bell and not g.flags.warden and g.flags.sluices.is_empty(), "bell earned; neither sluice nor Warden completed")
	expect(not g.tower_open(), "crafting alone does not unlock the tower")
	var save_hash := FileAccess.get_sha256(path)
	var materials := Vector2i(g.flags.wood, g.flags.silver)
	expect(not g.can_craft_rain(), "the crafting option is unavailable after reload")
	expect(not g.craft_rain_bell(), "repeating the craft is rejected")
	expect(Vector2i(g.flags.wood, g.flags.silver) == materials, "repeat craft spends no materials")
	expect(not save_hash.is_empty() and FileAccess.get_sha256(path) == save_hash, "repeat craft does not rewrite the checkpoint")
	expect(g.flags.rain_bell and g.flags.sluices.is_empty() and not g.tower_open(), "the original bell and locked tower are preserved")
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(0.25).timeout
	main.queue_free()
	await process_frame
	print("C02_BELL_CRAFT_REPLAY %d checks, %d failures" % [checked, failed])
	quit(0 if failed == 0 else 1)
