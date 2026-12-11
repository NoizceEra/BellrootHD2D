extends SceneTree
const Main:=preload("res://main.tscn")
const Save:=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var dir:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):quit(2);return
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	var hud:Node=game.hud
	game.save_path=dir.path_join("storybook-smoke.json")
	game.new_game("bellstaff")
	game.flags["chimecross_intro_seen"]=true
	game.started=true
	hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	game.options.touch="off"
	game.options.ui_skin="storybook"
	game.apply_options()
	for entry in hud.MENU:
		check(hud.menu_group(entry[0])>=0 or entry[0]=="options","Grouped navigation "+entry[0])
		hud.open_menu(entry[0])
		await process_frame
		check(hud.skill_panel.visible if entry[0] in ["hero","skills"] else (hud.bigmap.visible if entry[0]=="map" else hud.windows.visible and hud.windows.mode==entry[0]),"Open "+entry[0])
	hud.close_menu_pages()
	game.target=null
	game.options.hud_profile="immersive"
	hud.hud_combat_poll=0.0
	hud.refresh(.3)
	check(not hud.objective_panel.visible and not hud.dock.visible,"Immersive hides secondary HUD")
	check(hud.left_box.visible and hud.corner_box.visible,"Immersive preserves vitals and menu")
	game.options.hud_profile="full"
	hud.refresh(.3)
	check(hud.objective_panel.visible and hud.dock.visible,"Full restores HUD")
	game.options.hud_profile="adaptive"
	hud.refresh(.3)
	check(hud.objective_panel.visible and not hud.bag_label.visible,"Adaptive preserves main objective")
	check(game.save_game(),"Persist HUD preference")
	var data:Dictionary=Save.read(game.save_path)
	check(data.options.hud_profile=="adaptive" and Save.valid(data),"Valid persisted preference")
	data.options.erase("hud_profile")
	check(Save.valid(data),"Legacy save accepted")
	data.options.hud_profile="invalid"
	check(not Save.valid(data),"Invalid profile rejected")
	game.options.touch="on"
	game.apply_options()
	hud.refresh(.3)
	check(not hud.dock.visible and hud.touch.active,"Mobile uses touch controls")
	hud.open_menu("skills")
	await process_frame
	check(hud.skill_panel.visible and game.input_locked(),"Skill menu blocks world input")
	hud.close_menu_pages()
	check(not hud.skill_panel.visible and not paused,"Closing menu returns to gameplay")
	print("STORYBOOK_INTERFACE ",checks," checks, ",failures," failures")
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
