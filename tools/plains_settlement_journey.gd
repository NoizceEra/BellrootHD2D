extends SceneTree
const Main=preload("res://main.tscn")
const S=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Chapter=preload("res://scripts/underroot/plains_chapter.gd")
const Complete=preload("res://scripts/underroot/campaign_completion.gd")
const Services=preload("res://scripts/underroot/exterior_services.gd")
const Civic=preload("res://scripts/underroot/plains_settlement.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func walk(at:Vector3)->bool:
	var deadline:=Time.get_ticks_msec()+16000
	while g.player.global_position.distance_to(at)>1.15 and Time.get_ticks_msec()<deadline:
		var d:Vector3=at-g.player.global_position
		var touch:bool=OS.get_environment("BELLROOT_QA_TOUCH")=="1"
		g.player.forced_input=Vector2.ZERO if touch else Vector2(d.x,d.z).normalized()
		g.player.touch_input=Vector2(d.x,d.z).normalized() if touch else Vector2.ZERO
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	g.player.touch_input=Vector2.ZERO
	return g.player.global_position.distance_to(at)<=1.15
func civic_visit(id:String)->void:
	var before:Dictionary=g.flags.duplicate(true)
	var level:int=g.player.level
	var xp:int=g.player.xp
	var entry:Dictionary=g.world.region_stream.live.get(id,{})
	var group:Node=entry.get("root")
	check(is_instance_valid(group) and is_instance_valid(group.find_child("PlainsSettlement",true,false)),"streamed settlement "+id)
	for kind in ["rest","archive"]:
		var doorway:Vector3=Civic.center(id)+Civic.ROOMS[id][kind]+Vector3(0,0,2.3)
		check(await walk(Vector3(doorway.x,0,Civic.center(id).z)),"walk along main road "+kind)
		check(await walk(doorway),"approach open doorway "+kind)
		var service:Vector3=Civic.point(id,kind)
		check(await walk(service),"walk inside "+kind)
		check(g.plains_civic_action().get("kind","")==kind,"bounded civic action "+kind)
		check(g.nearby_prompt().contains("hearth" if kind=="rest" else "archive"),"real prompt "+kind)
		if kind=="rest":
			g.player.hp=g.player.max_hp*.4
			g.player.mana=g.player.max_mana*.3
			g.interact()
			check(g.player.hp==g.player.max_hp and g.player.mana==g.player.max_mana,"rest restores only health and mana")
		else:
			g.interact()
			await process_frame
			check(g.hud.dialog_panel.visible,"archive dialogue")
			g.interact()
		check(await walk(doorway),"walk out "+kind)
		check(g.plains_civic_action().is_empty(),"outside action radius")
	for key in Civic.PEOPLE[id]:
		var person:Dictionary=Civic.PEOPLE[id][key]
		var at:Vector3=Civic.center(id)+person.at
		check(await walk(Vector3(at.x,0,Civic.center(id).z)),"resident road "+key)
		check(await walk(at),"walk to resident "+key)
		check(g.nearby_prompt().contains(person.name),"resident prompt "+key)
		g.interact()
		await process_frame
		check(g.hud.dialog_panel.visible,"resident conversation "+key)
		g.interact()
		await process_frame
	# No mutation to durable economy, quest or level state from civic services.
	check(g.flags==before and g.player.level==level and g.player.xp==xp,"civic services never grant progression")
	check(Civic.nearby({},Civic.point(id,"rest")).is_empty(),"ineligible rest denied")
	var was_started:bool=g.started
	g.started=false
	check(g.plains_civic_action().is_empty(),"inactive game denied")
	g.started=was_started
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	root.size=Vector2i(390,720) if OS.get_environment("BELLROOT_QA_TOUCH")=="1" else Vector2i(1280,720)
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.options.touch="on"
	g.options.readable_text=true
	g.options.reduced_motion=true
	g.apply_options()
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":3,"choice":""}
	check(not g.plains_allowed(),"unfinished Vault denies exterior")
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share" if "--share" in OS.get_cmdline_user_args() or OS.get_environment("BELLROOT_QA_CHOICE")=="share" else "preserve"}
	check(g.plains_allowed(),"completed Vault grants candidate exterior")
	check(g.world.region_stream.registry.enable_underroot_preview(),"registry enabled")
	g.world.region_stream.ensure("underroot_vault")
	# Preseed only completed prior chapter and place at its final chamber.
	g.dungeon._move(Vector3(1162,0,400))
	await physics_frame
	await physics_frame
	check(not g.plains_travel(true),"remote entry rejected")
	Engine.time_scale=3.0
	check(await walk(S.VAULT_EXIT),"walk to actual Vault east gate")
	check(g.nearby_prompt().contains("Beyond the World Tree"),"entry prompt")
	g.interact()
	await physics_frame
	await process_frame
	check(S.holds(g.player.global_position),"arrive in Great Plains")
	check(g.world.region_stream.live.has(S.ID),"frontier streamed")
	check(g.zone_at(g.player.global_position)==S.NAME,"frontier zone")
	check(not g.windgrass_allowed(),"Windgrass locked before first contact")
	check(Chapter.count(g.flags)==0 and Chapter.next_id(g.flags)=="fox_scout","chapter opens at zero")
	check(not g.exterior_allowed("briarwood_commons"),"Outer Realms gated")
	check(g.save_game(),"precontact checkpoint")
	check(Store.read(g.save_path).flags.get(Services.CAMP_KEY)==S.ID,"precontact safe camp saved")
	check(g.load_game() and g.player.global_position.distance_to(Services.camp_point(S.ID))<.1,"precontact resume at safe arrival")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	await civic_visit(S.ID)
	check(await walk(S.CENTER+S.SITES.owl_liaison),"walk to out-of-order liaison")
	g.interact()
	await process_frame
	check(Chapter.count(g.flags)==0 and g.hud.dialog_panel.visible,"out-of-order no record, guidance shown")
	g.interact()
	await process_frame
	var before:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	for id in S.ORDER:
		check(await walk(S.CENTER+S.SITES[id]),"walk to "+id)
		check(g.nearby_prompt().contains("Speak"),"visible prompt "+id)
		g.interact()
		await process_frame
		check(id in g.flags.get(S.KEY,{}).get("records",[]),"record "+id)
		check(Chapter.count(g.flags)==S.ORDER.find(id)+1 and not Complete.complete(g.flags),"chapter progress "+id)
		check(g.hud.windows.mode!="campaign_epilogue","no premature ending "+id)
		check(g.hud.dialog_panel.visible,"dialogue "+id)
		g.interact()
		await process_frame
	check(g.flags.get(S.KEY,{}).get("records",[])==S.ORDER,"all four witnesses recorded")
	var saved:Dictionary=Store.read(g.save_path)
	check(saved.get("flags",{}).get(S.KEY,{}).get("records",[])==S.ORDER,"persistent ordered records")
	check(g.windgrass_allowed(),"first contact unlocks eastern road")
	check(W.propose(g.flags,"waystation").is_empty(),"out of order route report denied")
	check(not g.windgrass_travel(true),"remote eastern travel denied")
	check(await walk(W.FRONTIER_EXIT),"walk frontier east gate")
	check(g.nearby_prompt().contains("Windgrass Reach"),"eastern gate prompt")
	g.interact()
	await physics_frame
	await process_frame
	check(W.holds(g.player.global_position),"arrive Windgrass Reach")
	check(g.world.region_stream.live.has(W.ID) and not g.world.region_stream.live.has(S.ID),"new region streamed, old evicted")
	check(g.zone_at(g.player.global_position)==W.NAME,"Windgrass zone")
	check(g.save_game() and g.load_game() and g.player.global_position.distance_to(Services.camp_point(W.ID))<.1,"Windgrass safe resume")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	await civic_visit(W.ID)
	for id in W.ORDER:
		check(await walk(W.CENTER+W.SITES[id]),"walk to "+id)
		check(g.nearby_prompt().contains("Speak"),"visible eastern prompt "+id)
		g.interact()
		await process_frame
		check(id in g.flags.get(W.KEY,{}).get("records",[]),"eastern record "+id)
		check(Chapter.count(g.flags)==5+W.ORDER.find(id),"chapter progress "+id)
		if id=="waystation":
			check(Complete.complete(g.flags) and g.hud.windows.mode=="campaign_epilogue" and g.hud.windows.visible,"ending opens after final report")
			var next:Button
			for b in g.hud.windows.find_children("*","Button",true,false):
				if b.text=="Continue exploring":next=b
			check(is_instance_valid(next),"continue exploring control")
			if is_instance_valid(next):next.pressed.emit()
			await process_frame
			check(not g.hud.windows.visible,"ending dismisses")
		else:
			check(not Complete.complete(g.flags) and g.hud.dialog_panel.visible,"eastern dialogue "+id)
			g.interact()
			await process_frame
	check(g.flags.get(W.KEY,{}).get("records",[])==W.ORDER,"three eastern route records")
	check(Store.read(g.save_path).get("flags",{}).get(W.KEY,{}).get("records",[])==W.ORDER,"persist eastern route report")
	check(g.flags.bag==before and g.flags.coins==coins,"ordinary economy unchanged")
	check(g.exterior_allowed("briarwood_commons") and Complete.complete(Store.read(g.save_path).flags),"durable handoff eligibility; no exterior travel")
	check(g.load_game() and Complete.complete(g.flags),"completed chapter reload")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	check(g.hud.windows.mode!="campaign_epilogue","reload never forces ending")
	check(await walk(W.ARRIVAL),"walk Windgrass return gate")
	g.interact()
	await physics_frame
	await process_frame
	check(g.player.global_position.distance_to(W.FRONTIER_EXIT)<1.5,"actual frontier return")
	check(not g.world.region_stream.live.has(W.ID),"Windgrass unloaded")
	check(await walk(S.ARRIVAL),"walk return gate")
	g.interact()
	await physics_frame
	await process_frame
	check(g.player.global_position.distance_to(S.VAULT_EXIT)<1.5,"actual Vault return")
	check(not g.world.region_stream.live.has(S.ID),"frontier unloaded")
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
	print("PLAINS_SETTLEMENT_JOURNEY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
