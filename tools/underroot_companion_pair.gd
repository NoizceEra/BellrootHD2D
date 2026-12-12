extends SceneTree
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
	var eligible:bool=fixture.get("peer")=="eligible"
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
	for note in ["spring","waterline","shell_imprint","root_span","survey_post","weathered_mark"]:game.deep_progress.observe(note)
	var before:Dictionary=game.flags.duplicate(true)
	var local_before:Dictionary=game.deep_progress.snapshot()
	var p:Node=game.shared_presence
	check("private begin",p.qa_begin(fixture))
	var ready:=await wait_for(func():return p.qa_ready and not p.qa_companion_state.is_empty())
	check("authenticated negotiated state",ready and p.qa_companions_enabled and p.qa_companion_state.get("owned",[])==[])
	check("server observations only",p.qa_companion_state.get("observations",[]).size()==(2 if eligible else 0))
	check("real field prompt",game.nearby_prompt().contains("Shell Imprint"))
	game.interact()
	check("actual E action submits",p.qa_pending=="underroot_companion")
	var observed:=await wait_for(func():return p.qa_revision==1 and p.qa_pending.is_empty())
	check("server observation committed",observed and "shell_imprint" in p.qa_companion_state.get("observations",[]))
	if eligible:
		check("befriend prompt",game.nearby_prompt().contains("Gleamcoil"))
		game.interact()
		var claimed:=await wait_for(func():return p.qa_revision==2 and p.qa_pending.is_empty())
		check("server earned Gleamcoil",claimed and p.qa_companion_state.get("owned",[])==["chorling:gleamcoil"])
		check("repeat not available",p.qa_companion_action().is_empty())
	else:
		check("local journal cannot grant companion",p.qa_companion_action().is_empty() and p.qa_companion_state.get("owned",[])==[])
		check("direct forged befriend request submitted",p._qa_request({"type":"underroot_companion","revision":p.qa_revision,"requestId":"forged_claim","operation":"befriend","target":"chorling:gleamcoil"}))
		var denied:=await wait_for(func():return p.qa_pending.is_empty())
		check("server denies forged ownership",denied and p.qa_last_result.get("code")=="notes_required" and p.qa_revision==1)
	check("local state unchanged",game.deep_progress.snapshot()==local_before and game.flags==before)
	check("local save prohibited",not game.save_game())
	p.qa_end()
	await process_frame
	check("disconnect clears companion state",p.qa_companion_state.is_empty() and not p.qa_companions_enabled)
	print("NATIVE_COMPANION_PAIR %d checks, %d failures" % [checks,failures])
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
