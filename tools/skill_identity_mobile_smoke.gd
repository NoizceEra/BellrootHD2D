extends SceneTree
## In-game validation of all 220 icon resources, borrowed-skill art,
## shared hotbar, touch buttons and narrow Skills/Talents navigation.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Data := preload("res://scripts/data.gd")
const Art := preload("res://scripts/skill_art.gd")

func fail(reason: String) -> void:
	push_error("SKILL_IDENTITY_MOBILE_FAIL: " + reason)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var seen: Dictionary = {}
	for cls in Data.CLASSES:
		for i in Paths.END_INDEX:
			var id := str(i)
			var a: Dictionary = Skills.base(cls, id)
			if a.is_empty():
				fail("skill catalog has no entry: " + cls + "/" + id)
				return
			var key: String = Art.key(cls, id)
			if seen.has(key):
				fail("duplicate skill art identity: " + key)
				return
			seen[key] = true
			var path: String = Art.path(cls, id)
			if not ResourceLoader.exists(path, "Texture2D"):
				fail("missing imported art " + path)
				return
			var tex: Texture2D = load(path)
			if tex == null or tex.get_size() != Vector2(64, 64):
				fail("skill art not an imported 64px icon: " + key)
				return
	if seen.size() != 220 or Art.key("bellstaff", "bow:0") != "skill_bow_0":
		fail("broken catalog or borrowed kit naming")
		return
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = ProjectSettings.globalize_path("user://skill_identity_mobile_qa.json")
	for cls in Data.CLASSES:
		game.new_game(cls)
		var hud: Node = game.hud
		hud.rebuild_hotbar()
		for i in 4:
			var skill_id := str(game.player.build().loadout[i])
			var name := Art.key(cls, skill_id)
			var icon: Texture2D = hud.slots[i].icon.texture
			if icon == null or icon.resource_path != Art.path(cls, skill_id):
				fail("desktop hotbar not using individual ability art: " + cls + "/" + name)
				return
			if hud.touch._icon(name) == null:
				fail("touch control cannot load " + name)
				return
		hud.skill_panel.tab = 0
		hud.skill_panel.redraw()
		var temp := HBoxContainer.new()
		hud.skill_panel.body.add_child(temp)
		var button: Button = hud.skill_panel._ability_tile(temp, "0", 62.0, game.player.build(), 1)
		var picture: TextureRect = button.get_child(0)
		if picture.texture == null or picture.texture.resource_path != Art.path(cls, "0"):
			fail("ability tile art missing in real panel for " + cls)
			return
		temp.queue_free()
	# Landscape 640x360 uses Godot aspect expansion (1280 logical pixels).
	# Test the narrow portrait layout using the actual _design_size(480x720) path.
	root.get_window().size = Vector2i(480, 720)
	game.hud.apply_layout()
	await process_frame
	await process_frame
	var panel: Node = game.hud.skill_panel
	print("MOBILE_VIEWPORT_DEBUG: window=", root.get_window().size, " viewport=", panel.hud.root.get_viewport_rect().size, " hudroot=", panel.hud.root.size, " touch=", panel.hud.touch.size)
	if not panel._narrow():
		fail("480px portrait logical view did not activate mobile layout")
		return
	panel.tab = 1
	panel.redraw()
	var temp_mobile := VBoxContainer.new()
	panel.body.add_child(temp_mobile)
	var layout: Container = panel._content_columns(temp_mobile, 12)
	if not layout is VBoxContainer:
		fail("talent columns not stacked vertically on narrow viewport")
		return
	temp_mobile.queue_free()
	game.options.touch = "on"
	game.apply_options()
	var check_parent := HBoxContainer.new()
	panel.body.add_child(check_parent)
	var touch_button: Button = panel._btn(check_parent, "Learn", func(): pass, 90.0)
	if touch_button.custom_minimum_size.y < 44.0:
		fail("mobile skills button hit target under 44 logical pixels")
		return
	check_parent.queue_free()
	panel.tab = 0
	panel.redraw()
	# Current Classic navigation is a persistent strip outside the scroll body.
	# Assert the actual 480px contract: four columns, all eleven unique
	# destinations, compact width, and touch-size buttons, not the obsolete grid.
	if panel.nav_strip.get_child_count() != 1:
		fail("mobile navigation strip missing or duplicated")
		return
	var nav: Container = panel.nav_strip.get_child(0)
	if not nav is GridContainer or nav.columns != 4:
		fail("mobile navigation not built as 4-column classic strip")
		return
	var expected := ["bag","hero","skills","talents","paths","wardrobe","journal","map","companions","options","close"]
	var destinations: Array = []
	for child in nav.get_children():
		if not child is Button or not child.has_meta("classic_destination"):
			fail("mobile nav control lost its destination")
			return
		destinations.append(str(child.get_meta("classic_destination")))
		if child.custom_minimum_size.x > 100 or child.custom_minimum_size.y < 44.0:
			fail("mobile nav control violates compact width or touch height")
			return
	if destinations != expected:
		fail("mobile navigation lost, duplicated, or reordered destinations: " + str(destinations))
		return
	print("CLASSIC_NAV_480_PASS: 4 columns, all eleven ordered destinations, width <= 100, touch height >= 44")
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("SKILL_IDENTITY_MOBILE_PASS: 220 imported icons, five callings, desktop/touch/loadout, borrowed kits and 480px vertical Skills layout")
	quit(0)
