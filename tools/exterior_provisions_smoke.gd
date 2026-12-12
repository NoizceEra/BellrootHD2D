extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const S=preload("res://scripts/underroot/exterior_services.gd")
const Items=preload("res://scripts/items.gd")
const Skills=preload("res://scripts/skills.gd")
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
	check(g.save_path.simplify_path()==folder.path_join("underroot-wave03.json").simplify_path(),"actual isolated startup")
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
	g.flags.coins=1000
	g.player.level=54
	g.player.xp=Skills.xp_needed(54)-1
	g.player.refresh_stats()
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
		var shop:Dictionary=S.spec(id).shop
		check(await walk(S.center(id)+S.local(shop)),"walk to vendor "+id)
		check(g.nearby_prompt().contains("Shop at"),"vendor prompt "+id)
		check(not g.exterior_buy(id,shop.stock[0]),"closed panel purchase denied")
		g.interact()
		check(g.hud.windows.mode=="exterior_provisions","real vendor panel")
		check(S.offers(g.flags,id).size()==1,"second offer locked")
		check(not g.exterior_buy(id,shop.stock[1]),"rank locked item denied")
		check(not g.exterior_buy(id,"w_bow0"),"unlisted item denied")
		g.hud.close_menus()
		var count:int=1
		for loop in count:
			for index in [0,1,2,0]:
				var site:Dictionary=sites[index]
				var at:=S.center(id)+S.local(site)
				check(await walk(at),"walk "+site.id)
				check(g.nearby_prompt()!="","prompt "+site.id)
				var prior:Dictionary=S.row(g.flags,id)
				var old_level:int=g.player.level
				var old_xp:int=g.player.xp
				var expected:=Skills.advance_xp(old_level,old_xp,S.circuit_xp(old_level,int(prior.completed))) if prior.stage==3 else Vector2i(old_level,old_xp)
				if id==F.ID and loop==0 and prior.stage in [0,3]:
					check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"fault fixture")
					g.interact()
					check(S.row(g.flags,id)==prior,"failed write rollback")
					check(g.player.level==old_level and g.player.xp==old_xp,"XP rollback on failed checkpoint")
					check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
				g.interact()
				await process_frame
				check(g.player.level==expected.x and g.player.xp==expected.y,"XP only at completed circuit")
				check(g.hud.dialog_panel.visible,"actual dialogue "+site.id)
				var after:Dictionary=S.row(g.flags,id)
				check(after.stage==(0 if prior.stage==3 else prior.stage+1),"actual stage "+site.id)
				if after.stage!=0:
					check(g.quest_info()[2]==S.center(id)+S.local(S.next_site(g.flags,id)),"active objective")
				g.interact()
				await process_frame
			check(S.row(g.flags,id).completed==loop+1,"circuit completion "+id)
			if id==F.ID:check(g.player.level==55 and g.player.hp==g.player.max_hp,"earned mastery unlock via circuit")
		check(await walk(S.center(id)+S.local(shop)),"walk back to vendor "+id)
		g.interact()
		check(g.hud.windows.mode=="exterior_provisions","vendor panel after commission")
		check(S.offers(g.flags,id).size()==2,"rank unlocks second offer")
		var item:String=shop.stock[1]
		var price:int=Items.ITEMS[item].value
		var before_count:=Items.count(g.flags,item)
		if id==F.ID:
			check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"purchase fault")
			check(not g.exterior_buy(id,item),"failed purchase")
			check(g.flags.coins==coins and Items.count(g.flags,item)==before_count,"purchase rollback")
			check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove purchase fault")
		var button:Button
		for child in g.hud.windows.find_children("*","Button",true,false):
			if child.text=="Buy — "+str(price)+" Chimes":button=child
		check(is_instance_valid(button) and not button.disabled,"real buy button")
		if is_instance_valid(button):button.pressed.emit()
		await process_frame
		coins-=price
		bag[item]=int(bag.get(item,0))+1
		check(g.flags.coins==coins and Items.count(g.flags,item)==before_count+1,"exact Chime/item transaction")
		g.hud.close_menus()
		check(not g.exterior_buy(id,item),"closed stale transaction denied")
		g.hud.windows.open("journal","",3)
		var text_found:=false
		for label in g.hud.windows.find_children("*","Label",true,false):
			if label.text.contains("WORLD TREE SAGA"):text_found=true
		check(text_found,"actual campaign journal")
		g.hud.close_menus()
		var saved:Dictionary=Store.read(g.save_path).get("flags",{})
		check(S.valid(saved.get(S.KEY),saved),"valid saved service ledger")
		check(S.row(saved,id).completed==count,"persisted count")
		if id!="highwind_ridge":
			var exit:Vector3=W.FRONTIER_EXIT if id==F.ID else W.CENTER+Vector3(45,0,0) if id==W.ID else E.exit_at(id)
			check(await walk(exit),"walk east gate")
			g.interact()
			await physics_frame
			await process_frame
	check(g.flags.bag==bag and g.flags.coins==coins and g.flags[E.KEY]==story,"only paid items and no story mutation")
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
	check(saved.get(S.CAMP_KEY)=="highwind_ridge","safe camp stored")
	check(Vector3(Store.read(g.save_path).pos[0],0,Store.read(g.save_path).pos[1])==preload("res://scripts/lebellia.gd").RETURN,"legacy position stays safe")
	check(not S.camp_valid("unknown",saved),"unknown camp denied")
	var expected_progress:=Vector2i(g.player.level,g.player.xp)
	check(g.load_game(),"actual checkpoint reload")
	check(Vector2i(g.player.level,g.player.xp)==expected_progress,"XP and circuit persisted together")
	check(g.player.global_position.distance_to(S.camp_point("highwind_ridge"))<.1,"safe exterior camp resumed")
	check(g.world.region_stream.live.has("highwind_ridge"),"resume region streamed")
	check(S.row(g.flags,F.ID).completed==1 and S.row(g.flags,"highwind_ridge").completed==1,"all service records restored")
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
	print("EXTERIOR_PROVISIONS %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
