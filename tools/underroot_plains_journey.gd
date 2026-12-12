extends SceneTree
const Main=preload("res://main.tscn")
const S=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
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
		g.player.forced_input=Vector2(d.x,d.z).normalized()
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	return g.player.global_position.distance_to(at)<=1.15
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	root.size=Vector2i(926,428)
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
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share" if "--share" in OS.get_cmdline_user_args() else "preserve"}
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
	var before:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	for id in S.ORDER:
		check(await walk(S.CENTER+S.SITES[id]),"walk to "+id)
		check(g.nearby_prompt().contains("Speak"),"visible prompt "+id)
		g.interact()
		await process_frame
		check(id in g.flags.get(S.KEY,{}).get("records",[]),"record "+id)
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
	for id in W.ORDER:
		check(await walk(W.CENTER+W.SITES[id]),"walk to "+id)
		check(g.nearby_prompt().contains("Speak"),"visible eastern prompt "+id)
		g.interact()
		await process_frame
		check(id in g.flags.get(W.KEY,{}).get("records",[]),"eastern record "+id)
		check(g.hud.dialog_panel.visible,"eastern dialogue "+id)
		g.interact()
		await process_frame
	check(g.flags.get(W.KEY,{}).get("records",[])==W.ORDER,"three eastern route records")
	check(Store.read(g.save_path).get("flags",{}).get(W.KEY,{}).get("records",[])==W.ORDER,"persist eastern route report")
	check(g.flags.bag==before and g.flags.coins==coins,"ordinary economy unchanged")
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
	main.queue_free()
	await process_frame
	print("PLAINS_AND_WINDGRASS_JOURNEY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
