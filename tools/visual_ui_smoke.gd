extends SceneTree
## Tests the visually refreshed, frog-first UI without depending on a renderer.
func _initialize() -> void:
	call_deferred("_run")

func _fail(reason: String) -> void:
	push_error("UI_FAIL: " + reason)
	quit(1)

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main: Node = scene.instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	if game == null or game.hud == null:
		_fail("game or HUD missing")
		return
	var hud: CanvasLayer = game.hud
	var b: Button = hud._button(null, "Test focus", func(): pass, 150.0)
	if b.focus_mode != Control.FOCUS_ALL or not b.has_theme_stylebox_override("focus"):
		_fail("button does not expose keyboard/controller focus")
		return
	b.queue_free()
	if hud.map_legend == null or hud.prompt_panel == null or hud.toast_panel == null:
		_fail("prompt, toast or map legend absent")
		return
	if not ResourceLoader.exists("res://art/storybook/marker_care.png", "Texture2D"):
		_fail("community glyph missing")
		return
	for name in ["lore", "care", "quest", "danger"]:
		if not ResourceLoader.exists("res://art/storybook/marker_%s.png" % name, "Texture2D"):
			_fail("marker not imported: " + name)
			return
	game.new_game("bellstaff")
	game.options.compact_hud = true
	game.apply_options()
	if hud.left_box.scale.x > 0.87 or hud.weather_tip.visible:
		_fail("compact HUD controls not applied")
		return
	hud._show_map(true)
	if not hud.bigmap.visible or not hud.map_legend.visible:
		_fail("painted travel chart context missing")
		return
	hud._show_map(false)
	if hud.map_legend.visible:
		_fail("map legend does not close")
		return
	root.get_window().size = Vector2i(960, 540)
	await process_frame
	hud.windows.open("bag")
	if not hud.windows.visible:
		_fail("inventory window failed to open")
		return
	hud.windows.open("journal", "", 1)
	if not hud.windows.visible:
		_fail("field notes window failed to open")
		return
	hud.windows.close()
	if game.world_moment_nodes.size() < 6:
		_fail("regional history scenery missing")
		return
	for key in game.world_moment_nodes:
		var marker: Node3D = game.world_moment_nodes[key]
		if marker.get_node_or_null("InkedMarker") == null:
			_fail("unique story glyph absent from " + key)
			return
	print("UI_PASS: focus states, readable prompts, compact mode, travel legend, journal, inventory and in-world glyphs")
	quit(0)
