extends SceneTree
## Actual desktop and simulated mobile visual QA using isolated saves.
func _initialize()->void:call_deferred("_run")
func shot(dir:String,name:String)->bool:
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	return not img.is_empty() and img.save_png(dir.path_join(name+".png"))==OK
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):quit(2);return
	root.size=Vector2i(1280,720)
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	var hud:Node=game.hud
	game.save_path=dir.path_join("storybook-render.json")
	game.new_game("bellstaff")
	game.flags["chimecross_intro_seen"]=true
	game.started=true
	hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.options.touch="off"
	game.options.ui_skin="storybook"
	game.options.hud_profile="adaptive"
	game.apply_options()
	var ok:=await shot(dir,"storybook-desktop-hud")
	hud.open_menu("hero")
	ok=(await shot(dir,"storybook-character")) and ok
	hud.open_menu("bag")
	ok=(await shot(dir,"storybook-satchel")) and ok
	hud.close_menu_pages()
	root.size=Vector2i(926,428)
	game.options.touch="on"
	game.apply_options()
	ok=(await shot(dir,"storybook-mobile-hud")) and ok
	hud.open_menu("bag")
	ok=(await shot(dir,"storybook-mobile-satchel")) and ok
	hud.windows.selected="potion_red"
	hud.windows.bag_section="detail"
	hud.windows.redraw()
	ok=(await shot(dir,"storybook-mobile-item")) and ok
	hud.open_menu("hero")
	ok=(await shot(dir,"storybook-mobile-character")) and ok
	hud.open_menu("skills")
	ok=(await shot(dir,"storybook-mobile-skills")) and ok
	hud.skill_panel.ability_section="inspect"
	hud.skill_panel.redraw()
	ok=(await shot(dir,"storybook-mobile-skill-detail")) and ok
	hud.skill_panel.show_tab(1)
	ok=(await shot(dir,"storybook-mobile-talents")) and ok
	hud.close_menu_pages()
	hud.open_menu("journal")
	ok=(await shot(dir,"storybook-mobile-journal")) and ok
	hud.windows.tab=1
	hud.windows.redraw()
	ok=(await shot(dir,"storybook-mobile-field-notes")) and ok
	hud.open_menu("map")
	ok=(await shot(dir,"storybook-mobile-atlas")) and ok
	hud.close_menu_pages()
	hud.open_menu("companions")
	ok=(await shot(dir,"storybook-mobile-chorlings")) and ok
	hud.close_menu_pages()
	hud.show_dialog("Elder Wren","The bells remember more than we do. Keep a little light for the road ahead.")
	ok=(await shot(dir,"storybook-mobile-dialogue")) and ok
	hud.dialog_panel.hide()
	var social:Node=load("res://scripts/world_social_ui.gd").new()
	root.add_child(social)
	social.apply_state({"friends":[{"handle":"Fern","status":"friend","online":true,"region":"Chimecross"}]})
	social.show_section("friends",false)
	ok=(await shot(dir,"storybook-mobile-social-fixture")) and ok
	social.queue_free()
	game.options.touch_hand="left"
	game.options.touch_size="large"
	game.options.readable_text=true
	game.options.reduced_motion=true
	game.apply_options()
	ok=(await shot(dir,"storybook-grand-left-handed")) and ok
	hud.open_menu("options")
	hud.windows.settings_section="Touch"
	hud.windows.redraw()
	ok=(await shot(dir,"storybook-grand-settings")) and ok
	hud.windows.settings_section="Comfort"
	hud.windows.redraw()
	ok=(await shot(dir,"storybook-grand-comfort")) and ok
	hud.close_menu_pages()
	hud.show_dialog("Elder Wren","The bells remember more than we do. Keep a little light for the road ahead.")
	ok=(await shot(dir,"storybook-grand-portrait")) and ok
	hud.dialog_panel.hide()
	print("STORYBOOK_CAPTURE_PASS" if ok else "STORYBOOK_CAPTURE_FAIL")
	quit(0 if ok else 1)
