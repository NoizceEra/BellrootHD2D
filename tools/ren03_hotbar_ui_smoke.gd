extends SceneTree
const Main := preload("res://main.tscn")
const Skills := preload("res://scripts/skills.gd")
const Loot := preload("res://scripts/loot_guide.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty():
		quit(2)
		return
	var world := Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path = scratch.path_join("ren03.json")
	game.new_game("bellstaff")
	game.started = true
	var hud: Node = game.hud
	hud.close_menu_pages()
	var ok: bool = hud.slots.size() == 6 and game.player.cooldowns.size() == 6
	ok = ok and game.player.ability(4).is_empty() and not game.cast_slot(4)
	game.player.level = 60
	ok = ok and Skills.equip(game.player.build(), 60, "4", 4)
	ok = ok and Skills.equip(game.player.build(), 60, "5", 5)
	hud.rebuild_hotbar()
	ok = ok and hud.slots[4].icon.texture != null and hud.slots[5].icon.texture != null
	hud.title_screen.visible = false
	hud.select_panel.visible = false
	hud.pause_menu.visible = false
	hud.dialog_panel.visible = false
	paused = false
	game.player.mana = game.player.max_mana
	for key in [KEY_5, KEY_6]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		game._unhandled_input(event)
	ok = ok and game.player.cooldowns[4] > 0.0 and game.player.cooldowns[5] > 0.0
	hud.touch.skill_page = 0
	ok = ok and hud.touch.buttons().has("a3")
	hud.touch.press("page")
	ok = ok and hud.touch.buttons().has("a4") and hud.touch.buttons().has("a5") and not hud.touch.buttons().has("a0")
	hud.touch.press("page")
	ok = ok and hud.touch.buttons().has("a0")
	game.save_game()
	ok = ok and game.load_game() and game.player.build().loadout[4] == "4" and game.player.build().loadout[5] == "5"
	hud.windows.open("journal", "", 2)
	ok = ok and hud.windows.tab == 2 and hud.windows.body.get_child_count() > 6
	ok = ok and not Loot.habitats("imp", game.enemies).is_empty()
	ok = ok and Loot.gear_candidates("staff", "light", 2).has("w_staff2") and "100%; Discord gear roll 6%. Tier 2" in Loot.gear_source("w_staff2", "staff", "light")
	hud.windows.loot_by_item = true
	hud.windows.redraw()
	ok = ok and "pith" in Loot.material_ids() and hud.windows.body.get_child_count() > 6
	hud.windows.close()
	hud.skill_panel.redraw()
	print("REN03_HOTBAR_UI_PASS" if ok else "REN03_HOTBAR_UI_FAIL")
	world.queue_free()
	await process_frame
	quit(0 if ok else 1)
