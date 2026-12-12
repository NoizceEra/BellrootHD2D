extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const S=preload("res://scripts/underroot/exterior_services.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func walk(at:Vector3)->bool:
	var end:=Time.get_ticks_msec()+16000
	while g.player.global_position.distance_to(at)>1.1 and Time.get_ticks_msec()<end:
		var d:Vector3=at-g.player.global_position
		g.player.forced_input=Vector2(d.x,d.z).normalized()
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	return g.player.global_position.distance_to(at)<=1.1
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=folder.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	check(not S.eligible(g.flags,F.ID),"before campaign completion denied")
	g.flags[F.KEY]={"schema":1,"records":F.ORDER.duplicate()}
	check(S.eligible(g.flags,F.ID) and not S.eligible(g.flags,W.ID),"region story prerequisite")
	g.flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
	g.flags[E.KEY]={"schema":1,"records":{"briarwood_commons":E.order("briarwood_commons"),"highwind_ridge":E.order("highwind_ridge")}}
	check(g.exterior_services_allowed(),"after core completion")
	check(S.ids().size()==4,"four commissions")
	var bag:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	var story:Dictionary=g.flags[E.KEY].duplicate(true)
	check(g.world.region_stream.registry.enable_underroot_preview(),"registry")
	# Fixture only establishes previous story and places at first arrival.
	g.world.region_stream.ensure(F.ID)
	g.dungeon._move(F.ARRIVAL)
	await physics_frame
	await process_frame
	Engine.time_scale=3.0
	for id in S.ids():
		check(S.region(g.player.global_position)==id,"arrived "+id)
		var sites:Array=S.spec(id).sites
		check(S.propose(g.flags,id,sites[2].id).is_empty(),"skip denied "+id)
		var count:int=2 if id==F.ID else 1
		for loop in count:
			for index in [0,1,2,0]:
				var site:Dictionary=sites[index]
				var at:=S.center(id)+S.local(site)
				check(await walk(at),"walk "+site.id)
				check(g.nearby_prompt()!="","prompt "+site.id)
				var prior:Dictionary=S.row(g.flags,id)
				if id==F.ID and loop==0 and prior.stage==0:
					check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"fault fixture")
					g.interact()
					check(S.row(g.flags,id)==prior,"failed write rollback")
					check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
				g.interact()
				await process_frame
				check(g.hud.dialog_panel.visible,"actual dialogue "+site.id)
				var after:Dictionary=S.row(g.flags,id)
				check(after.stage==(0 if prior.stage==3 else prior.stage+1),"actual stage "+site.id)
				if after.stage!=0:
					check(g.quest_info()[2]==S.center(id)+S.local(S.next_site(g.flags,id)),"active objective")
				g.interact()
				await process_frame
			check(S.row(g.flags,id).completed==loop+1,"circuit completion "+id)
		var saved:Dictionary=Store.read(g.save_path).get("flags",{})
		check(S.valid(saved.get(S.KEY),saved),"valid saved service ledger")
		check(S.row(saved,id).completed==count,"persisted count")
		if id!="highwind_ridge":
			var exit:Vector3=W.FRONTIER_EXIT if id==F.ID else W.CENTER+Vector3(45,0,0) if id==W.ID else E.exit_at(id)
			check(await walk(exit),"walk east gate")
			g.interact()
			await physics_frame
			await process_frame
	check(g.flags.bag==bag and g.flags.coins==coins and g.flags[E.KEY]==story,"no ordinary economy or story mutation")
	var saved:Dictionary=Store.read(g.save_path).get("flags",{})
	var forged:=saved.duplicate(true)
	forged[S.KEY].regions[F.ID].stage=4
	check(not S.valid(forged[S.KEY],forged),"stage forgery denied")
	forged=saved.duplicate(true)
	forged[S.KEY].regions[F.ID].completed=1000
	check(not S.valid(forged[S.KEY],forged),"counter overflow denied")
	forged=saved.duplicate(true)
	forged.erase(F.KEY)
	check(not S.valid(forged[S.KEY],forged),"orphaned service denied")
	check(g.load_game(),"actual checkpoint reload")
	check(S.row(g.flags,F.ID).completed==2 and S.row(g.flags,"highwind_ridge").completed==1,"all service records restored")
	Engine.time_scale=1.0
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("EXTERIOR_SERVICES %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
