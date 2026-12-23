extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const Roads=preload("res://scripts/underroot/roads.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const L=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func move_to(pos:Vector3)->void:
	g.dungeon._move(pos)
	await physics_frame
	await physics_frame
	await process_frame
func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	g.player.global_position=R.arrival(source,target)
	check("route "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
	await process_frame
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	await move_to(L.at(float(desk.x),float(desk.z)))
	var memory:Dictionary={"schema":1,"records":U.ORDER.duplicate()}
	for choice in ["preserve","share"]:
		var act:Dictionary={"schema":1,"stage":4,"choice":choice}
		var progress:Dictionary={}
		for id in Roads.ORDER:
			progress=Roads.add(progress,id,act,memory)
			check("both choices eligible",Roads.valid(progress,act,memory))
			check("duplicate denied",Roads.add(progress,id,act,memory).is_empty())
		check("three records",progress.records.size()==3)
		for bad in [{},{"schema":true,"records":["waterway"]},{"schema":1,"records":[]},{"schema":1,"records":["waterway","waterway"]},{"schema":1,"records":["unknown"]},{"schema":1,"records":[{}]},{"schema":1,"records":["signal"],"reward":99}]:
			check("reject malformed",not Roads.valid(bad,act,memory))
		check("unresolved act denied",not Roads.valid(progress,{"schema":1,"stage":3,"choice":""},memory))
		check("incomplete original memory denied",not Roads.valid(progress,act,U.initial()))
	check("unknown coordinates",not Roads.location("unknown").is_finite())
	check("wrong region denied",Roads.near("cloudgrove",Roads.location("waterway"))=="")
	if R.enabled():
		g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("charter",g.accept_underroot_charter())
		check("early invite denied",not g.navigator_command("follow"))
		check("landing",g.underroot_route(R.IDS[0]))
		await go("underroot_refuge")
		await go("underroot_lumenwater")
		await go("underroot_archive")
		# Fixture supplies the verified Act II prerequisite, not a new quest bypass.
		g.flags.underroot_unaa=memory
		g.flags.underroot_act={"schema":1,"stage":4,"choice":"share" if "--share" in OS.get_cmdline_user_args() else "preserve"}
		check("navigator enabled",g.navigator_enabled())
		g.unaa_sync()
		var group:Node=g.world.region_stream.live.underroot_archive.root
		var stationary:AnimatedSprite3D=group.find_children("UNAA_XII","AnimatedSprite3D",true,false)[0]
		check("stationary initially visible",stationary.visible)
		g.hud.windows.open("unaa_archive")
		var button:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Invite UNAA-XII":button=n
		check("real invite button",is_instance_valid(button))
		if is_instance_valid(button):button.pressed.emit()
		g.hud.close_menus()
		await process_frame
		check("one traveller",g.world.find_children("UNAA_Traveller","Node3D",true,false).size()==1 and is_instance_valid(g.navigator.actor))
		check("stationary hidden",not stationary.visible)
		var actor:Node3D=g.navigator.actor
		var s:AnimatedSprite3D=actor.get_node("UNAA_XII")
		check("travel atlas eight frames",s.sprite_frames.get_frame_count("travel")==8)
		check("no collision",actor.find_children("*","CollisionObject3D",true,false).is_empty())
		var start:Vector3=g.player.global_position
		for i in range(1,10):
			g.player.global_position=start+Vector3(0,0,float(i)*.4)
			g.navigator.tick(g.world,g.navigator_zone(),g.player.global_position,true)
		check("actual breadcrumb following",actor.global_position.distance_to(start)>.3 and actor.global_position.distance_to(g.player.global_position)<=4)
		check("bounded trail",g.navigator.trail.size()<=16)
		check("wait",g.navigator_command("wait"))
		var anchor:Vector3=actor.global_position
		g.player.global_position+=Vector3(0,0,1)
		await process_frame
		check("wait anchor",actor.global_position==anchor)
		await go("underroot_annex")
		check("wait hides elsewhere",not is_instance_valid(g.navigator.actor))
		g.hud.windows.open("journal")
		var shortcut:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="UNAA-XII | Navigation archive":shortcut=n
		check("journal shortcut",is_instance_valid(shortcut))
		if is_instance_valid(shortcut):shortcut.pressed.emit()
		check("archive accessible",g.hud.windows.mode=="unaa_archive")
		var recall:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Recall UNAA-XII":recall=n
		check("real recall button",is_instance_valid(recall))
		if is_instance_valid(recall):recall.pressed.emit()
		g.hud.close_menus()
		check("recall",g.navigator.mode=="follow")
		check("recall same region",is_instance_valid(g.navigator.actor) and g.navigator.region=="underroot_annex")
		await go("underroot_vault")
		check("follows reciprocal gate",g.navigator.region=="underroot_vault")
		check("one after gate",g.world.find_children("UNAA_Traveller","Node3D",true,false).size()==1)
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture="):
				g.player.global_position=R.CENTERS.underroot_vault+Vector3(-6,0,3)
				g.navigator.tick(g.world,g.navigator_zone(),g.player.global_position,true)
				for i in range(1,7):
					g.player.global_position+=Vector3(.4,0,0)
					g.navigator.tick(g.world,g.navigator_zone(),g.player.global_position,true)
				g.world._follow(1.0)
				for i in 15:await process_frame
				await RenderingServer.frame_post_draw
				check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
		check("remote record denied",not g.navigator_record("signal"))
		var normal:Dictionary=g.flags.duplicate(true)
		var xp:int=g.player.xp
		# Existing kingdom coordinates are fixtures; this test does not certify ferry/lift travel.
		for id in Roads.ORDER:
			await move_to(Roads.location(id))
			check("loaded discovery region",g.navigator_zone()==Roads.RECORDS[id].region)
			check("prompt",g.navigator_lead()==id and g.nearby_prompt().contains(Roads.RECORDS[id].title))
			if id=="waterway":
				check("baseline save",g.save_game())
				var previous:=FileAccess.get_file_as_string(g.save_path)
				var blocked:String=g.save_path+".tmp"
				check("inject failed write",DirAccess.make_dir_absolute(blocked)==OK)
				check("failed record rollback",not g.navigator_record(id) and not g.flags.has("underroot_roads"))
				check("checkpoint unchanged",FileAccess.get_file_as_string(g.save_path)==previous)
				DirAccess.remove_absolute(blocked)
			g.interact()
			check("actual discovery interaction",id in g.flags.get("underroot_roads",{}).get("records",[]))
			g.hud.close_menus()
			g.hud.dialog_panel.visible=false
			check("repeat denied",not g.navigator_record(id))
		check("three preserved",g.flags.underroot_roads.records.size()==3)
		check("no economy or party grant",g.flags.bag==normal.bag and g.flags.coins==normal.coins and g.flags.gear==normal.gear and g.flags.chorlings==normal.chorlings and g.player.xp==xp)
		check("final objective",g.navigator_goal()[1].contains("Three leads preserved"))
		var saved:=Store.read(g.save_path)
		check("durable discovery records",Roads.valid(saved.flags.underroot_roads,saved.flags.underroot_act,saved.flags.underroot_unaa))
		var bad:Dictionary=saved.duplicate(true)
		bad.flags.underroot_roads.records.append("ledger")
		check("save validation",not Store.valid(bad))
		g.shared_presence.connecting=true
		g._process(0.0)
		check("shared suppresses actor",not is_instance_valid(g.navigator.actor) and not g.navigator_controls_allowed())
		g.shared_presence.connecting=false
		check("reload",g.load_game())
		check("records restored, mode reset",g.flags.underroot_roads.records.size()==3 and g.navigator.mode=="archive" and not is_instance_valid(g.navigator.actor))
		check("preservation choice unchanged",g.flags.underroot_act.choice==saved.flags.underroot_act.choice)
	else:
		check("default disabled",not g.navigator_enabled() and not g.navigator_command("follow") and not g.navigator_record("ledger"))
		check("default no actor",not is_instance_valid(g.navigator.actor))
	print("NAVIGATOR_INTEGRATION %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.navigator.reset()
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
