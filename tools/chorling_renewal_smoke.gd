extends SceneTree
const Main:=preload("res://main.tscn")
const Profiles:=preload("res://scripts/chorling_profiles.gd")
const Data:=preload("res://scripts/data.gd")
const Lite:=preload("res://scripts/lite.gd")
const Enemy:=preload("res://scripts/enemy.gd")
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("chorling.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.title_screen.visible=false
	game.hud.select_panel.visible=false
	game.hud.pause_menu.visible=false
	paused=false
	game.hud.close_menu_pages()
	var player:Node=game.player
	var flags:Dictionary=game.flags
	check(not game.select_chorling("mossbell"),"Cannot summon unknown friend")
	flags.chorlings=["mossbell","drizzlet"]
	check(game.select_chorling("mossbell"),"Summon owned friend")
	check(game.set_chorling_stance("manual"),"Manual mode")
	var pet:Node=game.chorlings.mossbell
	player.hp=10
	pet.act_cd=0.0
	pet._process(.2)
	check(player.hp==10,"Manual never auto fires")
	check(game.command_chorling() and player.hp>10,"Command heals player")
	check(Profiles.bond(flags,"mossbell")==1,"Bond earned from actual assist")
	check(not game.command_chorling() and Profiles.bond(flags,"mossbell")==1,"No cooldown bypass")
	var remaining:float=pet.act_cd
	check(game.select_chorling("drizzlet") and game.select_chorling("mossbell") and pet.act_cd>=remaining,"Swapping preserves recharge")
	check(game.select_chorling("drizzlet"),"Resting cooldown setup")
	pet._process(.5)
	check(is_equal_approx(pet.act_cd,remaining-.5),"Resting friend recharges")
	check(game.select_chorling("mossbell"),"Return to healer")
	pet.act_cd=0.0
	player.hp=10
	var key:=InputEventKey.new()
	key.physical_keycode=KEY_T
	key.pressed=true
	game._unhandled_input(key)
	check(player.hp>10 and Profiles.bond(flags,"mossbell")==2,"T directly commands companion")
	pet.act_cd=0.0
	player.hp=10
	var touch:Control=game.hud.touch
	check(touch.buttons().has("pet"),"Manual companion control exists")
	touch.press("pet")
	check(player.hp>10 and Profiles.bond(flags,"mossbell")==3,"Touch routes companion command")
	check(game.set_chorling_stance("auto"),"Automatic mode")
	player.hp=10
	pet.act_cd=0.0
	pet._process(.2)
	check(player.hp>10 and Profiles.bond(flags,"mossbell")==4,"Auto assist and bond")
	for i in 40:Profiles.record_assist(flags,"mossbell")
	check(Profiles.bond(flags,"mossbell")==30 and Profiles.rank(flags,"mossbell")=="Kindred","Bounded rank")
	check(not Profiles.record_assist(flags,"drizzlet"),"Inactive companion gains no bond")
	player.global_position=Vector3(0,0,10)
	pet.global_position=Vector3(300,5,300)
	pet._process(.1)
	check(pet.global_position.distance_to(player.global_position)<2.0,"Follower catches up including height")
	var frames:=0
	for id in Data.CHORLINGS:
		for d in 8:
			for c in 15:
				var tex:=Enemy.frame_of(id,d,c)
				check(tex!=null and tex.get_width()==48,"Lite frame "+id)
				frames+=1
	game.hud.open_menu("companions")
	var windows:Node=game.hud.windows
	check(windows.visible and windows.mode=="companions" and windows.body.get_child_count()>8,"Companion page accessible")
	windows.tab=1
	windows.redraw()
	check(windows.selected not in flags.chorlings,"Discovery filters")
	windows.tab=0
	windows.redraw()
	check(windows.selected in flags.chorlings,"Owned filter")
	var nick_entries:Array=windows.body.find_children("*","LineEdit",true,false)
	var nick_buttons:Array=windows.body.find_children("*","Button",true,false).map(func(b):return b.text)
	check(nick_entries.size()>=1 and "Keep name" in nick_buttons,"Companions page offers renaming")
	windows.close()
	check(game.set_chorling_name("mossbell","Pip")=="" and game.chorling_name("mossbell")=="Pip","Nickname set and displayed")
	check(game.set_chorling_name("mossbell","x")!="" and game.chorling_name("mossbell")=="Pip","Invalid nickname rejected, old kept")
	check(game.set_chorling_name("hushcap","Pip")!="" and game.chorling_name("hushcap")==Data.CHORLINGS.hushcap.name,"Unowned Chorling cannot be named")
	check(Profiles.display_name(flags,"drizzlet")==Data.CHORLINGS.drizzlet.name,"Unnamed friend keeps species name")
	var malformed:Dictionary={"chorlings":["drizzlet","unknown","drizzlet"],"companion":"unknown","chorling_bond":{"drizzlet":999,"unknown":4},"chorling_stance":"invalid","chorling_names":{"drizzlet":"  Pip ","unknown":"Nope","mossbell":"Unowned","hushcap":7}}
	Profiles.normalize(malformed)
	check(malformed.chorlings==["drizzlet"] and malformed.companion=="" and malformed.chorling_bond=={"drizzlet":30} and malformed.chorling_stance=="auto","Normalize legacy/unknown companion references")
	check(malformed.chorling_names=={"drizzlet":"Pip"},"Normalize prunes unknown/unowned/non-string nicknames, cleans kept one")
	game.hud.open_menu("wardrobe")
	check(windows.earned_only,"Owned filter default")
	windows.earned_only=false
	windows.field_slot="top"
	windows.redraw()
	var names:Array=windows.body.find_children("*","Button",true,false).map(func(b):return b.text)
	for id in preload("res://scripts/field_wardrobe.gd").OPTIONS.top:
		var title:String=preload("res://scripts/field_wardrobe.gd").OPTIONS.top[id]
		check(title in names or title+" (Worn)" in names,"All style choices accessible: "+title)
	check(not "Prev" in names and not "Next" in names,"No wardrobe pagination")
	windows.close()
	var old_look:Dictionary=game.flags.look.duplicate(true)
	var original_path:String=game.save_path
	var blocker:=FileAccess.open(qa.path_join("blocker"),FileAccess.WRITE)
	blocker.store_string("QA file blocks a subdirectory")
	blocker.close()
	game.save_path=qa.path_join("blocker/appearance.json")
	windows.wear_field("top","barkplate")
	check(game.flags.look==old_look,"Failed appearance save rolls back")
	game.save_path=original_path
	check(game.set_chorling_stance("manual"),"Save stance")
	check(game.save_game() and game.load_game(),"Reload saved companion state")
	check(Profiles.bond(game.flags,"mossbell")==30 and Profiles.stance(game.flags)=="manual" and game.flags.companion=="mossbell","Bond, stance and active persist")
	check(game.chorling_name("mossbell")=="Pip","Nickname persists across save/reload")
	check(game.set_chorling_name("mossbell","")=="" and game.chorling_name("mossbell")==Data.CHORLINGS.mossbell.name,"Empty name restores species name")
	check(game.select_chorling("") and game.flags.companion=="","Rest")
	print("CHORLING_SMOKE frames=",frames," failures=",failures)
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
