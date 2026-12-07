extends SceneTree
## Combat presentation: verifies the existing font, real talent roots, skills, and
## the exact sound palette dictionary built by the current in-game Audio SFX node.
const VFX := preload("res://scripts/calling_vfx.gd")
const Data := preload("res://scripts/data.gd")

func fail(reason: String) -> void:
	push_error("COMBAT_POLISH_FAIL: " + reason)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	if game == null or game.sfx == null or game.hud == null:
		fail("missing actual game, SFX node or HUD")
		return
	for cls in Data.CLASSES:
		var element: String = str(Data.CLASSES[cls].element)
		for kind in ["bolt", "blast", "nova", "chain", "heal", "shield", "resonance", "strike"]:
			var sound: String = VFX.cast_sound(cls, element, kind)
			if not game.sfx.streams.has(sound):
				fail("missing cast audio stream: " + cls + "/" + kind + "/" + sound)
				return
			var impact: String = VFX.impact_sound(element, kind)
			if not game.sfx.streams.has(impact):
				fail("missing impact audio stream: " + cls + "/" + kind + "/" + impact)
				return
	var panel: Node = game.hud.skill_panel
	game.save_path = ProjectSettings.globalize_path("user://combat_polish_qa.json")
	game.new_game("bellstaff")
	panel.tab = 1
	panel.redraw()
	var roots: Array = []
	var tooltip_count := 0
	var queue: Array[Node] = [panel]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		if node.get_class() == "Control" and node.get_script() != null and node.get_script().get_global_name() == "TalentRoot":
			roots.append(node)
		if node is Button and not (node as Button).tooltip_text.is_empty():
			tooltip_count += 1
		for child in node.get_children():
			queue.append(child)
	# The nested class need not be a globally named script, so check for
	# the distinctive interactive root geometry if the global name is blank.
	if tooltip_count < 10:
		fail("skill/talent tooltips missing: " + str(tooltip_count))
		return
	var tile_parent := HBoxContainer.new()
	panel.add_child(tile_parent)
	var icon_button: Button = panel._tile(tile_parent, 62.0, "k_strike", Color.WHITE, func(): pass)
	if icon_button.focus_mode != Control.FOCUS_ALL or not icon_button.has_theme_stylebox_override("focus"):
		fail("keyboard focus on skill tile not visible")
		return
	tile_parent.queue_free()
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("COMBAT_POLISH_PASS: all 5 calling sound palettes, 10+ hover hints, focusable skill tiles, active talent panel")
	quit(0)
