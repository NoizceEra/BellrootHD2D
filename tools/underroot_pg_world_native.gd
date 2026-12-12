extends SceneTree
## Exercise the real gameplay connection and player input in a scratch scene.
const Main=preload("res://main.tscn")
const Routes=preload("res://scripts/underroot/routes.gd")
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func wait_for(predicate:Callable,ms:=12000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await create_timer(.02).timeout
	return false
func _run()->void:
	var file:=OS.get_environment("BELLROOT_QA_FIXTURE")
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if file.is_empty() or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(file))
	if not fixture is Dictionary or not Routes.enabled():quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("underroot-wave03.json")
	game.new_game("bow")
	game.started=true
	game.hud.close_menus()
	await process_frame
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	var p:Node=game.shared_presence
	var origin:Vector3=game.player.global_position
	var before:Dictionary=game.flags.duplicate(true)
	var saved:=FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else ""
	check("no local charter fabricated",not game.underroot_route_allowed())
	check("gameplay presence starts private connection",p.qa_begin(fixture))
	var ready:=await wait_for(func():return p.qa_ready or not p.qa_expedition)
	check("selected character and PG state",ready and p.qa_ready and p.connected and p.qa_revision==0)
	check("archive geometry and real avatar",game.world.region_stream.live.has("underroot_archive") and Routes.at(game.player.global_position)=="underroot_archive")
	check("local save denied during expedition",not game.save_game())
	check("interaction requests gate",p.qa_travel_at_gate())
	var arrived:=await wait_for(func():return p.qa_region=="underroot_annex" or not p.qa_expedition)
	check("regional handoff",arrived and p.qa_region=="underroot_annex" and p.qa_revision==1 and game.world.region_stream.live.size()==1)
	var near:=await wait_for(func():return p.peers.size()==1)
	check("remote sprite",near and p.peers.size()==1 and p.peers.values()[0].label_name==str(fixture.get("peer","SurveyB")))
	var prior:Vector3=game.player.global_position
	game.player.forced_input=Vector2(1,0)
	var moved:=await wait_for(func():return p.qa_revision>=2 or not p.qa_expedition)
	game.player.forced_input=Vector2.ZERO
	await wait_for(func():return p.qa_pending.is_empty())
	check("real input drives server movement",moved and p.qa_ready and p.qa_revision>=2 and game.player.global_position.x>prior.x)
	var stable:Vector3=game.player.global_position
	await create_timer(.3).timeout
	check("released input stops",game.player.global_position.is_equal_approx(stable))
	check("scene still running",main.process_mode!=Node.PROCESS_MODE_DISABLED and game.is_processing())
	if fixture.has("peer"):await create_timer(1.0).timeout
	p.qa_end()
	await process_frame
	check("safe return",not p.qa_expedition and not p.connected and game.player.is_physics_processing() and game.player.global_position.distance_to(origin)<.5 and not game.world.region_stream.live.has("underroot_annex"))
	check("save and inventory unchanged",saved==(FileAccess.get_file_as_string(game.save_path) if FileAccess.file_exists(game.save_path) else "") and game.flags.bag==before.bag and game.flags.coins==before.coins)
	print("NATIVE_PG_WORLD_PRESENCE %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.navigator.reset()
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
