extends SceneTree
## Native renderer capture and skin-switch verification.
## Set BELLROOT_QA_SAVE_ROOT to a dedicated output directory before running.

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _shot(dir: String, label: String) -> bool:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null or img.is_empty() or img.save_png(dir.path_join(label + ".png")) != OK:
		push_error("ROOTBLOOM_CAPTURE_FAIL: " + label)
		return false
	print("ROOTBLOOM_CAPTURE: ", label, " ", img.get_size())
	return true

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if dir.is_empty() or not DirAccess.dir_exists_absolute(dir):
		push_error("Set a dedicated BELLROOT_QA_SAVE_ROOT directory.")
		quit(1)
		return
	root.size = Vector2i(1280, 720)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await _frames(8)
	var game: Node = world.game
	var hud: Node = game.hud
	game.save_path = dir.path_join("rootbloom_visual_save.json")
	game.new_game("bellstaff")
	game.options.ui_skin = "storybook"
	game.apply_options()
	hud.banner_time = 0.0
	await _frames(14)
	var styled: StyleBoxTexture = hud.target_panel.get_theme_stylebox("panel")
	var before: String = styled.texture.resource_path
	hud.apply_ui_skin("classic")
	var classic: String = styled.texture.resource_path
	hud.apply_ui_skin("storybook")
	if not before.ends_with("/bloom_hud.png") or not classic.ends_with("/ui/panel.png") or styled.texture.resource_path != before:
		push_error("ROOTBLOOM_SKIN_FAIL: frame textures did not toggle correctly")
		quit(1)
		return
	if hud.points_label.get_global_rect().intersects(hud.dock.get_global_rect()):
		push_error("ROOTBLOOM_LAYOUT_FAIL: the skill-point hint overlaps the dock")
		quit(1)
		return
	if not await _shot(dir, "hud"):
		quit(1)
		return
	var enemy: Node = game.enemies.filter(func(candidate): return candidate.kind == "snarl")[0]
	game.target = enemy
	game.player.cooldowns[0] = 3.0
	await _frames(5)
	if not hud.target_panel.visible or not await _shot(dir, "combat"):
		quit(1)
		return
	game.target = null
	game.player.cooldowns[0] = 0.0
	hud.windows.open("journal", "", 1)
	await _frames(10)
	if not await _shot(dir, "journal"):
		quit(1)
		return
	hud.windows.open("bag")
	await _frames(10)
	if not await _shot(dir, "inventory"):
		quit(1)
		return
	hud.windows.open("wardrobe")
	await _frames(10)
	if not await _shot(dir, "wardrobe"):
		quit(1)
		return
	hud.close_overlays()
	hud.windows.close()
	root.size = Vector2i(926, 428)
	game.options.touch = "on"
	game.apply_options()
	await _frames(16)
	if not hud.touch.active or hud.dock.visible or not await _shot(dir, "touch"):
		quit(1)
		return
	print("ROOTBLOOM_VISUAL_PASS")
	quit(0)
