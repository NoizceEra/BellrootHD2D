extends SceneTree
const Main=preload("res://main.tscn")
const Lite=preload("res://scripts/lite.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
const Look=preload("res://scripts/look.gd")
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->bool:
	if not ok:
		push_error(msg)
		quit(1)
	return ok
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=1
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=qa.path_join("ren01.json")
	game.new_game("bellstaff")
	game.started=true
	var hud=game.hud
	hud.pause_menu.visible=false
	hud.close_menu_pages()
	var panel=hud.skill_panel
	var baseline:int=panel.redraw_count
	hud.open_menu("hero")
	if not check(panel.visible and panel.tab==2 and panel.redraw_count==baseline+1,"Hero must build exactly once"):
		return
	baseline=panel.redraw_count
	hud.open_menu("skills")
	panel.show_tab(1,true)
	panel.show_tab(3,true)
	await process_frame
	if not check(panel.tab==3 and panel.redraw_count==baseline+1,"Menu requests must coalesce"):
		return
	baseline=panel.redraw_count
	panel.show_tab(3,true)
	await process_frame
	if not check(panel.redraw_count==baseline,"Same page rebuilt"):
		return
	hud.toggle_skills()
	hud.open_menu("hero")
	if not check(panel.attribute_labels.has("vigor"),"Hero attributes missing"):
		return
	hud.toggle_skills()
	hud.touch.stick_finger=2
	hud.touch.stick_at=Vector2(15,0)
	hud.touch.finger_move(3,Vector2(30,30))
	if not check(hud.touch.stick_finger==2 and hud.touch.stick_at==Vector2(15,0),"Second finger reset stick"):
		return
	hud.touch.release()
	for i in 50:
		game.combat.burst(Vector3.ZERO,Color.GOLD)
	if not check(get_nodes_in_group("bellroot_impact_burst").size()<=10,"Burst cap"):
		return
	await create_timer(1.3).timeout
	if not check(get_nodes_in_group("bellroot_impact_burst").is_empty(),"Burst cleanup"):
		return
	for pose in ["cast","melee","heavy","shoot"]:
		for asset in ["willowleaf-cap","reedglass-mask"]:
			for suffix in ["","_d"]:
				var path:String="res://art/field_wardrobe/"+pose+"_"+asset+suffix+".png"
				if not check(ResourceLoader.exists(path,"Texture2D"),"Missing imported art "+path):
					return
	game.sfx.play("steamveil")
	game.sfx.play("cinderwind")
	if not check(game.sfx.streams.has("steamveil") and game.sfx.streams.has("cinderwind"),"Reaction cue creation"):
		return
	var ids=["Willowmere Naturalist","Silverwind Courier","Emberbell Knight"]
	var families=["staff","hook","hammer"]
	for i in ids.size():
		var look:Dictionary={}
		if not check(Wardrobe.set_preset(look,ids[i]),"Preset missing"):
			return
		var encoded:=Wardrobe.encode(look,families[i])
		var parts:=Wardrobe.decode(encoded)
		if not check(parts.has("staff") and parts.has("head"),"Preset round-trip"):
			return
		var frame:=Look.compose("look:robe0.none."+families[i]+"0|"+encoded,0,0)
		if not check(not frame.is_empty() and frame.get_used_rect().has_area(),"Preset art empty"):
			return
	print("REN01_PASS menu single/coalesced redraw, multitouch isolation, burst cap/cleanup, three wardrobe ensembles")
	world.queue_free()
	await process_frame
	quit(0)
