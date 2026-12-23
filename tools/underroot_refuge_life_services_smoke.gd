extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const L=preload("res://scripts/lebellia.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
const Catalog=preload("res://scripts/underroot/deep_catalog.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func btn(panel:Node,label:String)->Button:
	for b in panel.find_children("*","Button",true,false):
		if b.text==label:return b
	return null
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not R.enabled():quit(2);return
	# Test every sampled walking segment in actual Standard and Lite geometry.
	for lite in [false,true]:
		var n:=R.build("underroot_refuge",lite)
		root.add_child(n)
		await physics_frame
		await physics_frame
		var group:=n.get_node("RefugeLife")
		var centre:Vector3=R.CENTERS.underroot_refuge
		var space:=n.get_world_3d().direct_space_state
		var capsule:=CapsuleShape3D.new()
		capsule.radius=.3
		capsule.height=1.2
		var query:=PhysicsShapeQueryParameters3D.new()
		query.shape=capsule
		check("eight named residents",Life.PEOPLE.size()==8)
		check("three wildlife types",Life.WILDLIFE.size()==3)
		check("life is nonblocking",group.find_children("*","CollisionObject3D",true,false).is_empty())
		check("wildlife mesh budget",group.find_children("*","MeshInstance3D",true,false).size()<=8)
		check("no wildlife lights",group.find_children("*","Light3D",true,false).is_empty())
		for shift in [0,1]:
			for step in 17:
				var elapsed:float=41.0+float(step)*.25
				Life.update_shift(n,shift,elapsed,false)
				for id in Life.PEOPLE:
					var actor:Node3D=group.get_node("Resident_"+id)
					var expected:=Life.position_for(id,shift,elapsed)
					check("schedule sample "+id,actor.position.is_equal_approx(expected))
					query.transform=Transform3D(Basis.IDENTITY,centre+expected+Vector3.UP*.65)
					check("resident clearance "+id,space.intersect_shape(query,1).is_empty())
					check("interaction at visible resident "+id,Life.nearby(expected,shift,elapsed)==id)
					check("bounded pose cache "+id,actor.get_meta("pose_cache",{}).size()<=9)
				for id in Life.WILDLIFE:
					var animal:Node3D=group.get_node("Wildlife_"+id)
					check("wildlife position "+id,animal.position.is_equal_approx(Life.wildlife_position(id,shift,elapsed)))
					check("wildlife bounded "+id,animal.position.distance_to(Life.WILDLIFE[id])<1.2)
			for id in Life.PEOPLE:
				check("continuous shift "+id,Life.position_for(id,shift,45.0)==Life.position_for(id,1-shift,0.0))
		Life.update_shift(n,0,43.0,true)
		for id in Life.WILDLIFE:
			check("reduced motion "+id,group.get_node("Wildlife_"+id).position==Life.WILDLIFE[id])
		# Actual swept capsule through both room openings, in and out.
		for id in ["rest","archive"]:
			var spot:Vector3=Refuge.SERVICE_POINTS[id]
			var body:=CharacterBody3D.new()
			var hit:=CollisionShape3D.new()
			hit.shape=capsule
			body.add_child(hit)
			root.add_child(body)
			var start:=centre+Vector3(spot.x,.65,-2.0)
			var finish:=centre+spot+Vector3.UP*.65
			body.global_position=start
			await physics_frame
			check("enter room "+id,body.move_and_collide(finish-start)==null and body.global_position.distance_to(finish)<.03)
			check("leave room "+id,body.move_and_collide(start-finish)==null and body.global_position.distance_to(start)<.03)
			body.queue_free()
			await process_frame
			await physics_frame
		n.queue_free()
		await process_frame
		await physics_frame
	# Real game route, actual interactions, resource conservation and save/reload.
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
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
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("landing",g.underroot_route("underroot_landing"))
	g.player.global_position=R.port("underroot_landing","east")
	check("refuge",g.underroot_route("underroot_refuge"))
	await physics_frame
	await physics_frame
	var centre:Vector3=R.CENTERS.underroot_refuge
	var group:Node=g.world.region_stream.live.underroot_refuge.root
	check("eight live residents",group.find_children("Resident_*","Node3D",true,false).size()==8)
	check("three live wildlife",group.find_children("Wildlife_*","Node3D",true,false).size()==3)
	var normal:Dictionary=g.flags.duplicate(true)
	g.player.global_position=centre
	g.player.hp=1
	g.player.mana=0
	check("remote rest denied",not g.underroot_rest())
	g.player.global_position=centre+Refuge.SERVICE_POINTS.rest
	check("rest interaction",g.underroot_interact() and g.player.hp==g.player.max_hp and g.player.mana==g.player.max_mana)
	check("repeat rest bounded",g.underroot_rest() and g.player.hp==g.player.max_hp)
	g.player.global_position=centre+Refuge.SERVICE_POINTS.archive
	check("survey desk opens real journal",g.underroot_interact() and g.hud.windows.visible and g.hud.windows.mode=="journal")
	g.hud.close_menus()
	for id in ["weaver","lamplighter","stonemender"]:
		g.player.global_position=centre+Life.position_for(id,g.refuge_shift,g.refuge_shift_timer)
		check("civilian dialogue "+id,g.underroot_interact() and g.hud.dialog_panel.visible)
		g.hud.dialog_panel.hide()
	g.player.global_position=R.port("underroot_refuge","south")
	check("travel to spring",g.underroot_route("underroot_lumenwater"))
	g.player.global_position=R.CENTERS.underroot_lumenwater+Catalog.SITES.underroot_lumenwater.spring.at
	check("real gathering interaction",g.underroot_interact() and g.deep_progress.bag.get("silt_pearl",0)==2)
	g.hud.dialog_panel.hide()
	g.player.global_position=R.port("underroot_lumenwater","north")
	check("return to provisions",g.underroot_route("underroot_refuge"))
	await physics_frame
	await physics_frame
	group=g.world.region_stream.live.underroot_refuge.root
	check("wildlife rebuild unique",group.find_children("Wildlife_*","Node3D",true,false).size()==3)
	g.refuge_shift=0
	g.refuge_shift_timer=43.0
	await process_frame
	await process_frame
	var merchant:Node3D=group.find_child("Resident_provisions",true,false)
	check("merchant mid-walk",merchant.position.x>0 and merchant.position.x<2)
	g.player.global_position=centre+merchant.position
	check("moving merchant interaction",g.underroot_interact() and g.hud.windows.mode=="underroot_provisions")
	var time:float=g.refuge_shift_timer
	for i in 5:await process_frame
	check("open shop holds schedule",is_equal_approx(time,g.refuge_shift_timer))
	# Real save-writer failure must not consume a one-time supply offer.
	var checkpoint:=FileAccess.get_file_as_string(g.save_path)
	var prior:Dictionary=g.deep_progress.snapshot()
	check("block exchange temporary file",DirAccess.make_dir_absolute(g.save_path+".tmp")==OK)
	check("exchange writer denial",not g.underroot_exchange("resin"))
	check("exchange rollback",g.deep_progress.snapshot()==prior and g.deep_progress.bag.silt_pearl==2)
	check("previous checkpoint intact",FileAccess.get_file_as_string(g.save_path)==checkpoint)
	check("clear fault",DirAccess.remove_absolute(g.save_path+".tmp")==OK)
	var trade:=btn(g.hud.windows,"Exchange Lantern Resin")
	check("actual barter button",is_instance_valid(trade) and not trade.disabled)
	if is_instance_valid(trade):trade.pressed.emit()
	check("conserve materials",g.deep_progress.bag.silt_pearl==1 and g.deep_progress.bag.lantern_resin==3)
	check("duplicate barter denied",not g.underroot_exchange("resin"))
	var committed:Variant=preload("res://scripts/save_store.gd").read(g.save_path)
	var replayed:RefCounted=g.deep_progress.replay(committed.flags.get("underroot_expedition",{})) if committed is Dictionary else null
	check("receipt immediately persisted",replayed!=null and replayed.consistent() and replayed.snapshot()==g.deep_progress.snapshot() and replayed.bag==g.deep_progress.bag)
	g.hud.close_menus()
	for i in 5:await process_frame
	check("closed shop resumes schedule",g.refuge_shift_timer>time)
	g.player.global_position=centre
	check("remote barter denied",not g.underroot_exchange("fibre"))
	g.player.global_position=centre+Life.position_for("provisions",g.refuge_shift,g.refuge_shift_timer)
	g.shared_presence.connecting=true
	check("shared barter denied",not g.underroot_exchange("fibre"))
	check("shared rest denied",not g.underroot_rest())
	g.shared_presence.connecting=false
	check("second barter",g.underroot_exchange("fibre") and g.deep_progress.bag.rootglass==1 and g.deep_progress.bag.reed_fibre==4)
	check("normal economy unchanged",g.flags.bag==normal.bag and g.flags.coins==normal.coins and g.flags.gear==normal.gear)
	var snapshot:Dictionary=g.deep_progress.snapshot()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=centre+Vector3(0,0,-1.8)
			g.world._follow(1.0)
			for i in 15:await process_frame
			await RenderingServer.frame_post_draw
			check("actual refuge capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
	g.player.global_position=R.port("underroot_refuge","west")
	check("return landing",g.underroot_route("underroot_landing"))
	await physics_frame
	check("refuge unloaded",not g.world.region_stream.live.has("underroot_refuge"))
	g.player.global_position=R.port("underroot_landing","west")
	check("return mainland",g.underroot_route("lebellia"))
	check("save expedition",g.save_game())
	check("actual reload",g.load_game())
	check("barter persistence",g.deep_progress.snapshot()==snapshot)
	check("schedule reset",g.refuge_shift==0 and g.refuge_shift_timer==0.0)
	print("REFUGE_LIFE_SERVICES %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
