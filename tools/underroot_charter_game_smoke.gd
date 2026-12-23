extends SceneTree
const Main=preload("res://main.tscn")
const Store=preload("res://scripts/save_store.gd")
const Charter=preload("res://scripts/underroot/charter.gd")
const Lebellia=preload("res://scripts/lebellia.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func button(panel:Node,label:String)->Button:
	for b in panel.find_children("*","Button",true,false):
		if b.text==label:return b
	return null
func has_text(panel:Node,needle:String)->bool:
	for l in panel.find_children("*","Label",true,false):
		if l.text.contains(needle):return true
	return false
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		quit(2)
		return
	if "--mobile" in OS.get_cmdline_user_args():root.size=Vector2i(926,428)
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("underroot-wave03.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.close_menus()
	await process_frame
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	if not "--qa-underroot-charter" in OS.get_cmdline_user_args():
		game.flags.quests["m24_lantern"]={"n":1,"done":true}
		game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
		var desk:=Lebellia.npc("watch")
		game.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
		await physics_frame
		await physics_frame
		check("default gate closed",not game.underroot_charter_preview())
		game.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("default action rejected",not game.accept_underroot_charter())
		check("default desk interaction",Lebellia.interact(game))
		check("default button absent",button(game.hud.windows,"Accept survey charter")==null)
		check("default no charter state",not game.flags.has(Charter.KEY))
		print("UNDERROOT_DEFAULT_GATE: %d checks, %d failures" % [checks,failures])
		main.queue_free()
		await process_frame
		quit(0 if failures==0 else 1)
		return
	check("native explicit opt-in",game.underroot_charter_preview())
	check("fresh refusal",not game.accept_underroot_charter())
	game.flags.chests.append("underroot_test_road_open") # beat order: story_chain_smoke
	game.flags.quests["m24_lantern"]={"n":1,"done":true}
	game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	check("remote refusal",not game.accept_underroot_charter())
	var watch:=Lebellia.npc("watch")
	game.dungeon._move(Lebellia.at(float(watch.x),float(watch.z)))
	await physics_frame
	await physics_frame
	check("at desk",Lebellia.nearby(game.player.global_position)=="watch")
	if not game.save_game():
		push_error("initial checkpoint failed")
		quit(1)
		return
	check("initial checkpoint",true)
	var before:Dictionary=game.flags.duplicate(true)
	var old_path:String=game.save_path
	var checkpoint:=FileAccess.get_file_as_string(old_path)
	check("block temporary file with directory",DirAccess.make_dir_absolute(old_path+".tmp")==OK)
	check("gate remains eligible",game.underroot_charter_available())
	check("actual writer refusal",not game.accept_underroot_charter())
	check("rollback",game.flags==before)
	check("prior checkpoint unchanged",FileAccess.get_file_as_string(old_path)==checkpoint)
	check("remove empty test directory",DirAccess.remove_absolute(old_path+".tmp")==OK)
	game.shared_presence.connecting=true
	check("shared connecting refusal",not game.accept_underroot_charter())
	game.shared_presence.connecting=false
	check("real desk interaction",Lebellia.interact(game))
	var accept:=button(game.hud.windows,"Accept survey charter")
	check("real button enabled",is_instance_valid(accept) and not accept.disabled)
	if is_instance_valid(accept) and not accept.disabled:accept.pressed.emit()
	await process_frame
	check("accepted",Charter.state(game.flags)=="accepted")
	var saved:=Store.read(old_path)
	check("real save contains charter",not saved.is_empty() and Charter.state(saved.flags)=="accepted")
	check("economy unchanged",game.flags.coins==before.coins and game.flags.bag==before.bag)
	check("duplicate refusal",not game.accept_underroot_charter())
	if saved.is_empty():
		quit(1)
		return
	var forged:=saved.duplicate(true)
	forged.flags[Charter.KEY]={"schema":Charter.SCHEMA,"accepted":"true"}
	check("malformed save rejected",not Store.valid(forged))
	forged=saved.duplicate(true)
	forged.flags.testimonies=[]
	check("ineligible charter save rejected",not Store.valid(forged))
	game.hud.windows.open("journal","",3)
	check("journal records charter",has_text(game.hud.windows,"Charter accepted"))
	if preload("res://scripts/underroot/routes.gd").enabled():
		check("journal points to open route",has_text(game.hud.windows,"Enter via Northwatch"))
		game.hud.close_menus()
		check("reopen accepted desk",Lebellia.interact(game))
		check("optional route advice",has_text(game.hud.windows,"Optional field advice"))
		check("return route advice",has_text(game.hud.windows,"Return through the west gate"))
		check("route button",is_instance_valid(button(game.hud.windows,"Enter the Underroot")))
		game.hud.close_menus()
		if "--mobile" in OS.get_cmdline_user_args():
			game.options.touch="on"
			game.options.readable_text=true
			game.options.reduced_motion=true
			game.apply_options()
			check("reopen accessible briefing",Lebellia.interact(game))
			await process_frame
			await process_frame
			var entry:=button(game.hud.windows,"Enter the Underroot")
			check("touch entry target and keyboard focus",is_instance_valid(entry) and entry.custom_minimum_size.y>=44 and entry.focus_mode==Control.FOCUS_ALL)
			if is_instance_valid(entry):entry.grab_focus()
			check("keyboard entry focus",is_instance_valid(entry) and entry.has_focus())
			var advice:Label
			for item in game.hud.windows.find_children("*","Label",true,false):
				if item.text.contains("Optional field advice"):advice=item
			check("larger readable field advice",is_instance_valid(advice) and advice.get_theme_font_size("font_size")>=18 and advice.get_theme_font("font")==game.hud.readable_font)
			check("reduced motion enabled",game.hud.access_motion and is_equal_approx(game.hud.windows.modulate.a,1.0))
			var bar:ScrollBar=game.hud.windows.scroll_box.get_h_scroll_bar()
			check("landscape briefing has no horizontal overflow",bar.max_value-bar.page<=2)
			game.hud.close_menus()
			await process_frame
			check("optional advice can be skipped",not game.hud.windows.visible and Charter.state(game.flags)=="accepted")
			check("reopen after skip",Lebellia.interact(game))
			var route:=button(game.hud.windows,"Enter the Underroot")
			if is_instance_valid(route):route.pressed.emit()
			await physics_frame
			check("actual touch-sized entry button reaches Landing",preload("res://scripts/underroot/routes.gd").at(game.player.global_position)=="underroot_landing")
			game.hud.close_menus()
	game.flags.erase(Charter.KEY)
	check("actual reload",game.load_game() and Charter.state(game.flags)=="accepted")
	check("safe return location",not Lebellia.holds(game.player.global_position))
	print("UNDERROOT_CHARTER_GAME: %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
