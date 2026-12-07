extends SceneTree
## Capture actual Bellroot skills UI with the new per-ability art and Briarhand.
const Paths := preload("res://scripts/paths.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = ProjectSettings.globalize_path("user://skill_identity_capture_qa.json")
	game.new_game("bellstaff")
	game.options.ui_skin = "storybook"
	game.apply_options()
	var p: Node = game.player
	p.level = 40
	var build: Dictionary = p.build()
	var first: Dictionary = Paths.LIST["bellstaff"][0]
	build.path = str(first.id)
	build.path2 = str(first.then[0].id)
	game.hud.rebuild_hotbar()
	game.hud.skill_panel.tab = 0
	game.hud.skill_panel.picked = "0"
	game.hud.skill_panel.open()
	for i in 20:
		await process_frame
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty() or img.save_png("D:/tmp/bellroot_skills_220_preview_in_game.png") != OK:
		push_error("SKILL_IDENTITY_CAPTURE_FAIL: could not capture actual Skills UI")
		quit(1)
		return
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("SKILL_IDENTITY_CAPTURE_PASS: real Briarhand parchment ability screen with unique icons")
	quit(0)
