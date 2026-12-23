extends SceneTree
const Profile=preload("res://scripts/underroot/campaign_profile.gd")
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var args:Array=[Profile.FLAG]+Profile.REQUIRED
	check(Profile.resolve(args,[],folder,"",false)==folder.path_join(Profile.FILE).simplify_path(),"isolated path")
	check(Profile.resolve(args,[],folder,"",true)=="","web denied")
	check(Profile.resolve(args,[],folder,"https://invalid.example",false)=="","shared URL denied")
	check(Profile.resolve(args,["--world-url=https://invalid.example"],folder,"",false)=="","engine URL denied")
	check(Profile.resolve(args+["--balance"],[],folder,"",false)=="","conflicting mode denied")
	check(Profile.resolve(args.slice(0,2),[],folder,"",false)=="","missing flags denied")
	check(Profile.resolve(args,[],"relative", "",false)=="","relative path denied")
	check(Profile.resolve(args,[],"", "",false)=="","missing folder denied")
	check(Profile.resolve(Profile.REQUIRED,[],folder,"",false)=="","explicit profile required")
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	check(is_instance_valid(g),"main scene booted")
	if not is_instance_valid(g):quit(1);return
	check(g.save_path==folder.path_join(Profile.FILE).simplify_path(),"normal startup selected isolated save")
	check(not g.has_save(),"fresh profile")
	check(g.underroot_charter_preview(),"real title-screen game supports candidate")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	check(g.save_game(),"fresh game save")
	check(Store.read(g.save_path).get("flags",{}).get("underroot_act")==null,"no preseeded campaign ending")
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check(g.accept_underroot_charter(),"eligible charter through normal startup")
	check(g.underroot_route("underroot_landing"),"actual entry from normal profile")
	check(g.shared_presence.endpoint.is_empty() and not g.shared_presence.connected,"no shared endpoint")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("WORLD_TREE_SAGA_PROFILE %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
