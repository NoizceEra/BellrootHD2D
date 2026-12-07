extends SceneTree
## Run without --headless. Set BELLROOT_QA_SAVE_ROOT to an existing scratch directory.

func _initialize() -> void:
	call_deferred("_run")

func _settle() -> void:
	for i in 7:
		await process_frame

func _capture(dir: String, name: String) -> bool:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	return not image.is_empty() and image.save_png(dir.path_join(name + ".png")) == OK

func _large_labels(n: Node, caption: String) -> Array[Label]:
	var out: Array[Label] = []
	if n is Label and n.text == caption:
		out.append(n)
	for child in n.get_children():
		out.append_array(_large_labels(child, caption))
	return out

func _check(ok: bool, reason: String) -> bool:
	if not ok:
		push_error("BRIARHAND_FAIL: " + reason)
	return ok

func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not _check(DirAccess.dir_exists_absolute(dir), "Use a separate capture directory"):
		quit(1)
		return
	root.size = Vector2i(1280, 720)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await _settle()
	var game: Node = world.game
	var hud: Node = game.hud
	game.save_path = dir.path_join("briarhand_visual_save.json")
	game.options.ui_skin = "storybook"
	game.apply_options()
	await _settle()
	var title: Label = _large_labels(hud.root, "Bellroot")[0]
	if not _check(title.get_theme_font("font") == hud.briarhand, "Storybook title font") or not await _capture(dir, "Bellroot_Briarhand_Title"):
		quit(1)
		return
	hud.apply_ui_skin("classic")
	if not _check(title.get_theme_font("font") == hud.title_font, "Classic title remains unchanged"):
		quit(1)
		return
	hud.apply_ui_skin("storybook")
	game.new_game("bellstaff")
	await _settle()
	game.options.numbers = true
	hud.close_overlays()
	hud.banner_time = 0.0
	hud.banner("Chimecross", "A Bellkeeper’s Tale")
	await _settle()
	seed(100)
	var position: Vector3 = game.player.global_position
	game.float_text(position + Vector3(-2.3, 2.2, 0), "124", Color("fff0da"))
	game.float_text(position + Vector3(-0.3, 1.87, 0), "CRIT", Color("ffd84a"), 1.3)
	var crit := world.get_child(world.get_child_count() - 1) as Label3D
	if not _check(crit != null and crit.font == hud.bellstrike and crit.scale.x > 1.0, "Bellstrike critical emphasis"):
		quit(1)
		return
	game.float_text(position + Vector3(1.77, 2.35, 0), "+86", Color("7dff8a"))
	game.float_text(position + Vector3(3.7, 1.6, 0), "dodge", Color.WHITE)
	var combat := world.get_child(world.get_child_count() - 1) as Label3D
	if not _check(combat != null and combat.font == hud.bellstrike, "Storybook combat font") or not await _capture(dir, "Bellroot_Bellstrike_Combat"):
		quit(1)
		return
	hud.apply_ui_skin("classic")
	game.float_text(position + Vector3(0, 1, 0), "14", Color.WHITE)
	var classic := world.get_child(world.get_child_count() - 1) as Label3D
	if not _check(classic != null and classic.font != hud.bellstrike and classic.outline_size == 14, "Classic combat remains unchanged"):
		quit(1)
		return
	hud.apply_ui_skin("storybook")
	game.options.numbers = false
	var before_count := world.get_child_count()
	game.float_text(position, "999", Color.WHITE)
	if not _check(before_count == world.get_child_count(), "Combat numbers opt-out"):
		quit(1)
		return
	game.options.numbers = true
	hud.banner_time = 0.0
	hud.windows.open("journal", "", 1)
	await _settle()
	var heading: Label = _large_labels(hud.root, "Journal").filter(func(l): return l.has_meta("briarhand_title"))[0]
	if not _check(heading.get_theme_font("font") == hud.briarhand, "Journal section heading") or not await _capture(dir, "Bellroot_Briarhand_Journal"):
		quit(1)
		return
	root.size = Vector2i(926, 428)
	game.options.touch = "on"
	game.apply_options()
	await _settle()
	var advance := heading.get_theme_font("font").get_string_size(heading.text, HORIZONTAL_ALIGNMENT_LEFT, -1, heading.get_theme_font_size("font_size")).x
	var text_origin := heading.get_global_transform_with_canvas().origin
	var bounds := root.get_visible_rect()
	var text_end := heading.get_global_transform_with_canvas() * Vector2(advance, 0)
	if not await _capture(dir, "Bellroot_Briarhand_Touch") or not _check(bounds.has_point(text_origin) and bounds.has_point(text_end), "Journal title ink fits touch viewport: %s to %s in %s" % [text_origin, text_end, bounds]):
		quit(1)
		return
	print("BRIARHAND_VISUAL_PASS")
	quit(0)
