extends SceneTree
const Main=preload("res://main.tscn")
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
func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	g.player.global_position=R.arrival(source,target)
	check("actual route "+source+" to "+target,g.underroot_route(target))
	await physics_frame
	await process_frame
	check("actual arrival "+target,R.at(g.player.global_position)==target)
	check("one resident region",g.world.region_stream.live.size()==1 and g.world.region_stream.live.has(target))
func enter(desk:Vector3)->void:
	g.dungeon._move(desk)
	await physics_frame
	check("entry",g.underroot_route(R.IDS[0]))
	await physics_frame
	await process_frame
	check("landing resident",g.world.region_stream.live.has(R.IDS[0]))
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not R.enabled():quit(2);return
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
	await enter(desk)
	# Full graph, both directions, fixture supplies already-earned archive unlock.
	g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
	var walk:=["underroot_refuge","underroot_hushbell","underroot_accord","underroot_archive","underroot_annex","underroot_vault","underroot_annex","underroot_archive","underroot_lumenwater","underroot_refuge","underroot_lumenwater","underroot_archive","underroot_accord","underroot_hushbell","underroot_refuge","underroot_landing"]
	for id in walk:await go(id)
	# Actual 100 native load_game calls, not JSON reads. Safe mainland fallback is intentional.
	var loops:=100
	var before:Dictionary=g.flags.duplicate(true)
	var start:=Time.get_ticks_msec()
	for i in loops:
		await go("underroot_refuge")
		await go("underroot_landing")
		check("checkpoint "+str(i),g.save_game())
		var saved:=Store.read(g.save_path)
		check("mainland checkpoint "+str(i),saved.pos==[L.RETURN.x,L.RETURN.z])
		g.player.global_position=R.port(R.IDS[0],"west")
		check("return Northwatch "+str(i),g.underroot_route("lebellia") and L.holds(g.player.global_position))
		check("actual reload "+str(i),g.load_game())
		await physics_frame
		check("mainland reload "+str(i),R.at(g.player.global_position)=="" and not L.holds(g.player.global_position))
		check("charter retained "+str(i),g.underroot_route_allowed())
		check("memory retained "+str(i),U.valid(g.flags.get("underroot_unaa")) and g.flags.underroot_unaa.records==before.underroot_unaa.records)
		await enter(desk)
		check("economy conserved "+str(i),g.flags.bag==before.bag and g.flags.coins==before.coins and g.flags.gear==before.gear)
	print("CERTIFICATION_RELOAD %d checks, %d failures; %d actual reloads; elapsed_ms=%d" % [checks,failures,loops,Time.get_ticks_msec()-start])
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
