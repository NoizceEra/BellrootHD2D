extends SceneTree
const R=preload("res://scripts/underroot/routes.gd")
const L=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
const U=preload("res://scripts/underroot/unaa.gd")
var g:Node
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func phase(label:String)->void:
	print("STREAM_PHASE ",Time.get_ticks_msec()," ",label)
func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	phase("route "+source+" -> "+target)
	g.player.global_position=R.arrival(source,target)
	check("actual route "+source+" to "+target,g.underroot_route(target))
	await physics_frame
	await process_frame
	check("actual arrival "+target,R.at(g.player.global_position)==target)
	check("one resident region",g.world.region_stream.live.size()==1 and g.world.region_stream.live.has(target))
	phase("arrived "+target)
func enter(desk:Vector3)->void:
	g.dungeon._move(desk)
	await physics_frame
	check("entry",g.underroot_route(R.IDS[0]))
	await physics_frame
	await process_frame
	check("landing resident",g.world.region_stream.live.has(R.IDS[0]))
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		push_error("BELLROOT_QA_SAVE_ROOT must be an existing isolated directory");quit(2);return
	if not R.enabled():
		push_error("Required flags: --qa-underroot-charter --qa-underroot-routes");quit(2);return
	phase("load main scene")
	var main_scene:=load("res://main.tscn") as PackedScene
	if main_scene==null:
		push_error("Main scene failed to load");quit(2);return
	phase("instantiate main")
	var main:Node=main_scene.instantiate()
	phase("main instantiated")
	root.add_child(main)
	phase("main added")
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	phase("new game")
	g.new_game("bellstaff")
	phase("new game ready")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	var watch:=L.npc("watch")
	var desk:=L.at(float(watch.x),float(watch.z))
	g.dungeon._move(desk)
	await physics_frame
	check("ineligible entry denied",not g.underroot_route(R.IDS[0]))
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	check("no automatic charter",not g.underroot_route(R.IDS[0]))
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("accept charter",g.accept_underroot_charter())
	phase("charter accepted; entering landing")
	await enter(desk)
	phase("landing ready")
	# Full graph, both directions, fixture supplies already-earned archive unlock.
	g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
	var walk:=["underroot_refuge","underroot_hushbell","underroot_accord","underroot_archive","underroot_annex","underroot_vault","underroot_annex","underroot_archive","underroot_lumenwater","underroot_refuge","underroot_lumenwater","underroot_archive","underroot_accord","underroot_hushbell","underroot_refuge","underroot_landing"]
	for id in walk:await go(id)
	# All eight regions, repeated in one real game instance. Report wall time and
	# engine counters, not a physical-device FPS or 20-minute certification.
	var samples:Array=[]
	var began:=Time.get_ticks_msec()
	var before:Dictionary=g.flags.duplicate(true)
	var start_loads:int=g.world.region_stream.loads
	var start_unloads:int=g.world.region_stream.unloads
	var tours:=clampi(int(OS.get_environment("BELLROOT_QA_STREAM_TOURS")),1,8) if OS.has_environment("BELLROOT_QA_STREAM_TOURS") else 8
	for i in tours:
		for id in walk:await go(id)
		await process_frame
		await process_frame
		var stats:Dictionary=g.world.region_stream.stats()
		check("balanced ownership "+str(i),stats.loads-start_loads==stats.unloads-start_unloads)
		check("no stranded deep foes "+str(i),g.enemies.all(func(e):return not e.has_meta("deep_foe") or R.at(e.global_position)==R.IDS[0]))
		check("economy conserved "+str(i),g.flags.bag==before.bag and g.flags.coins==before.coins and g.flags.gear==before.gear)
		samples.append({"tour":i+1,"elapsed_ms":Time.get_ticks_msec()-began,"static_bytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),"orphans":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),"stream":stats})
	var report:=FileAccess.open(scratch.path_join("stream-metrics.json"),FileAccess.WRITE)
	check("report writable",report!=null)
	if report!=null:
		report.store_string(JSON.stringify({"lite":preload("res://scripts/lite.gd").on(),"tours":tours,"transitions":walk.size()*tours,"samples":samples,"elapsed_ms":Time.get_ticks_msec()-began}, "  "))
		report.close()
	print("UNDERROOT_STREAM_PROBE %d checks, %d failures; %d transitions; elapsed_ms=%d" % [checks,failures,walk.size()*tours,Time.get_ticks_msec()-began])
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
