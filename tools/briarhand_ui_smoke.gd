extends SceneTree
## Ensures every shared storybook UI style uses the installable Briarhand family.
## Headless-safe: checks actual HUD construction, labels, buttons and talent screen.
const Body := preload("res://art/fonts/Briarhand-Regular.ttf")
const Display := preload("res://art/fonts/Briarhand-Bold.ttf")

func fail(reason: String) -> void:
	push_error("BRIARHAND_UI_FAIL: " + reason)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if Body.get_font_name() != "Briarhand" or Display.get_font_name() != "Briarhand":
		fail("font family metadata does not match Briarhand")
		return
	for glyph in "Bellroot A Bellkeeper's Tale 0123456789!?":
		if not Body.has_char(glyph.unicode_at(0)) or not Display.has_char(glyph.unicode_at(0)):
			fail("missing essential glyph " + glyph)
			return
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	if game == null or game.hud == null:
		fail("the actual game HUD was not constructed")
		return
	var hud: Node = game.hud
	if hud.body_font.get_font_name() != "Briarhand" or hud.title_font.get_font_name() != "Briarhand":
		fail("HUD is not using Briarhand fonts")
		return
	if hud.root.theme.default_font != hud.body_font:
		fail("HUD default font did not switch to Briarhand")
		return
	var body: Label = hud._label(null, "The Bellkeeper's Tale", 18)
	var heading: Label = hud._heading(null, "Briarhand", 30)
	var button: Button = hud._button(null, "New Journey", func(): pass, 210.0)
	if body.get_theme_font("font") != hud.body_font:
		fail("story text is not using Briarhand Regular")
		return
	if heading.get_theme_font("font") != (hud.briarhand if hud.ui_skin == "storybook" else hud.title_font):
		fail("chapter heading is not using the correct Briarhand display face")
		return
	if button.get_theme_font("font") != hud.body_font:
		fail("parchment button is not using Briarhand")
		return
	body.free()
	heading.free()
	button.free()
	game.save_path = ProjectSettings.globalize_path("user://briarhand_font_qa.json")
	game.new_game("bellstaff")
	game.hud.skill_panel.tab = 1
	game.hud.skill_panel.redraw()
	if game.hud.skill_panel.get_theme_default_font() != hud.body_font:
		fail("talent page did not inherit Briarhand")
		return
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	print("BRIARHAND_UI_PASS: regular + display family, glyph coverage, HUD, buttons, headings, talent page")
	quit(0)
