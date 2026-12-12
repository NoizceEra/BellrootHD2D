extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func walk(at:Vector3,touch:bool=false)->bool:
	var deadline:=Time.get_ticks_msec()+18000
	while g.player.global_position.distance_to(at)>1.15 and Time.get_ticks_msec()<deadline:
		var d:Vector3=at-g.player.global_position
		var v:=Vector2(d.x,d.z).normalized()
		g.player.forced_input=Vector2.ZERO if touch else v
		g.player.touch_input=v if touch else Vector2.ZERO
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	g.player.touch_input=Vector2.ZERO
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
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	g.flags[F.KEY]={"schema":1,"records":F.ORDER.duplicate()}
	check(not g.exterior_allowed("briarwood_commons"),"prior eastern road gate")
	g.flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
	check(g.exterior_allowed("briarwood_commons") and not g.exterior_allowed("highwind_ridge"),"correct initial eligibility")
	g.world.region_stream.registry.enable_underroot_preview()
	g.world.region_stream.ensure(W.ID)
	# Prior chapter fixture at last witness; all new travel uses actual input and interactions.
	g.dungeon._move(W.CENTER+W.SITES.waystation)
	await physics_frame
	await physics_frame
	Engine.time_scale=3.0
	var bag:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	var first:bool=true
	for id in E.ids():
		var gate:Vector3=W.CENTER+Vector3(45,0,0) if first else E.exit_at("briarwood_commons")
		check(await walk(gate),"walk eastern gate "+id)
		check(g.nearby_prompt().contains(E.region(id).name),"visible route prompt "+id)
		g.interact()
		await physics_frame
		await process_frame
		check(E.holds(id,g.player.global_position),"arrival "+id)
		check(g.world.region_stream.live.has(id),"stream "+id)
		check(g.zone_at(g.player.global_position)==E.region(id).name,"zone "+id)
		var i:=0
		for site in E.region(id).sites:
			check(await walk(E.point(id,site.at),i%2==1),"walk "+site.id)
			check(g.nearby_prompt().contains(site.title),"visible contact "+site.id)
			if first and i==0:
				var old:Dictionary=g.flags.duplicate(true)
				check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"block checkpoint")
				g.interact()
				check(g.flags==old,"failed record rollback")
				check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"unblock checkpoint")
			g.interact()
			await process_frame
			check(site.id in g.flags.get(E.KEY,{}).get("records",{}).get(id,[]),"record "+site.id)
			check(g.hud.dialog_panel.visible,"dialogue "+site.id)
			g.interact()
			await process_frame
			i+=1
		check(E.complete(g.flags,id),"region complete "+id)
		first=false
	var saved:Dictionary=Store.read(g.save_path).get("flags",{})
	check(E.valid(saved.get(E.KEY),saved),"checkpoint schema and prerequisites valid")
	for id in E.ids():
		check(saved.get(E.KEY,{}).get("records",{}).get(id,[])==E.order(id),"checkpoint ordered records "+id)
	var forged:=saved.duplicate(true)
	forged[E.KEY].records.highwind_ridge=["owl_envoy"]
	check(not E.valid(forged[E.KEY],forged),"forged checkpoint rejected")
	check(g.flags.bag==bag and g.flags.coins==coins,"normal economy unchanged")
	for id in ["highwind_ridge","briarwood_commons"]:
		check(await walk(E.arrival(id),true),"walk return "+id)
		g.interact()
		await physics_frame
		await process_frame
		check(not g.world.region_stream.live.has(id),"unload "+id)
	check(W.holds(g.player.global_position),"return to Windgrass")
	Engine.time_scale=1.0
	main.queue_free()
	await process_frame
	print("EXTERIOR_EXPANSION_JOURNEY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
