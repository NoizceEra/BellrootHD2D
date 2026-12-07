extends SceneTree
## Optional visual QA using an actual (non-headless) Godot renderer.
## Game art and animation stay unchanged; only temporary test flags are set.
const Finale := preload("res://scripts/m24_finale.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = "D:/tmp/bellroot_m24_visual_temporary.json"
	game.new_game("bellstaff")
	game.flags.done = true
	game.flags.chorus = true
	game.flags.bells_restored = preload("res://scripts/data.gd").GUARDIANS.keys()
	game.flags.quests[Finale.FIRST] = {"n": 3, "done": true}
	game.flags.quests[Finale.LAST] = {"n": 0, "done": true}
	game.player.global_position = Vector3(4.6, 0.0, 5.3)
	game.town._process(0.016)
	for i in 210:
		await process_frame
	var texture: ViewportTexture = root.get_texture()
	if texture == null:
		push_error("M24_ART_QA: no active rendering viewport")
		quit(1)
		return
	var screenshot: Image = texture.get_image()
	if screenshot == null or screenshot.is_empty():
		push_error("M24_ART_QA: no rendered pixels")
		quit(1)
		return
	var path := "D:/tmp/bellroot-m24-finale-scene.png"
	if screenshot.save_png(path) != OK:
		push_error("M24_ART_QA: could not save screenshot")
		quit(1)
		return
	game.hud.windows.open("journal", "", 1)
	for i in 20:
		await process_frame
	game.hud.windows.scroll_box.scroll_vertical = 99999
	for i in 6:
		await process_frame
	var journal_image: Image = root.get_texture().get_image()
	if journal_image == null or journal_image.is_empty() or journal_image.save_png("D:/tmp/bellroot-m24-journal.png") != OK:
		push_error("M24_ART_QA: journal capture failed")
		quit(1)
		return
	print("M24_ART_QA_PASS: finale crossing and Field Journal screenshots " + str(screenshot.get_size()))
	quit(0)
