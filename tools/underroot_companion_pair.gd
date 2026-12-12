extends SceneTree
const Main=preload("res://main.tscn")
const Routes=preload("res://scripts/underroot/routes.gd")
const Field=preload("res://scripts/underroot/field_notes.gd")
var g:Node
var p:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(label:String,ok:bool)->void:
	checks+=1
	if ok:print("PASS_SURVEY "+label)
	else:
		failures+=1
		push_error(label)
func wait_for(predicate:Callable,ms:=12000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		if predicate.call():return true
		await create_timer(.02).timeout
	return false
func walk(target:Vector3,touch:bool=false)->bool:
	var end:=Time.get_ticks_msec()+22000
	while p.qa_ready and Time.get_ticks_msec()<end:
		var d:Vector3=target-g.player.global_position
		if Vector2(d.x,d.z).length()<.45:break
		var input:=Vector2(d.x,d.z).limit_length(1.0)
		if touch:g.player.touch_input=input
		else:g.player.forced_input=input
		await process_frame
	g.player.forced_input=Vector2.ZERO
	g.player.touch_input=Vector2.ZERO
	await wait_for(func():return p.qa_pending.is_empty())
	var ok:bool=p.qa_ready and g.player.global_position.distance_to(target)<.85
	check("actual server movement "+str(target),ok)
	return ok
func visit(note:String,touch:bool)->bool:
	var target:Vector3=Routes.CENTERS[Field.REGION]+Field.RECORDS[note].at
	var current:Vector3=g.player.global_position
	if not await walk(Vector3(current.x,0,400),touch):return false
	if not await walk(Vector3(target.x,0,400),touch):return false
	if not await walk(target,touch):return false
	var revision:int=p.qa_revision
	check("authored prompt "+note,g.nearby_prompt().contains(Field.RECORDS[note].name))
	g.interact()
	var observed:=await wait_for(func():return p.qa_pending.is_empty() and p.qa_revision>revision)
	check("observed "+note,observed and note in p.qa_companion_state.get("observations",[]))
	check("field description shown "+note,g.hud.dialog_panel.visible)
	if g.hud.dialog_panel.visible:g.interact()
	return observed
func claim(id:String)->bool:
	var revision:int=p.qa_revision
	check("eligible prompt "+id,p.qa_companion_action().get("target")==id)
	g.interact()
	var result:=await wait_for(func():return p.qa_pending.is_empty() and p.qa_revision>revision)
	check("earned "+id,result and id in p.qa_companion_state.get("owned",[]))
	check("repeat denied by interface "+id,p.qa_companion_action().is_empty())
	return result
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
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.options.touch="on"
	g.options.readable_text=true
	g.options.reduced_motion=true
	g.apply_options()
	# Local forged history must never grant shared proof.
	for note in Field.RECORDS:g.deep_progress.observe(note)
	var before:Dictionary=g.flags.duplicate(true)
	var local_before:Dictionary=g.deep_progress.snapshot()
	p=g.shared_presence
	check("private begin",p.qa_begin(fixture))
	var ready:=await wait_for(func():return p.qa_ready and not p.qa_companion_state.is_empty())
	check("authenticated negotiated empty state",ready and p.qa_companions_enabled and p.qa_companion_state.get("owned",[])==[] and p.qa_companion_state.get("observations",[])==[])
	if not ready:quit(1);return
	check("accessibility configured",g.hud.access_motion and g.hud.access_readable)
	var group:Node=g.world.region_stream.live[Field.REGION].root
	check("forged local sightings absent",not group.has_node("SurveyChorlings"))
	if eligible:
		var order:=["spring","silt_measure","root_span","stone_vista","shell_imprint","waterline","fungal_bank","reed_notch","survey_post","weathered_mark"]
		for i in order.size():
			var note:String=order[i]
			if not await visit(note,i%2==1):break
			if note=="waterline":
				if await walk(Vector3(g.player.global_position.x,0,400)) and await walk(Vector3(755,0,400)) and await walk(Vector3(755,0,409)):
					await claim("chorling:gleamcoil")
				await walk(Vector3(755,0,400))
			elif note=="weathered_mark":await claim("chorling:wayroot")
		check("all ten real notes",p.qa_companion_state.get("observations",[]).size()==10)
		check("both companions owned",p.qa_companion_state.get("owned",[])==["chorling:gleamcoil","chorling:wayroot"])
		g.underroot_sync_companion_views()
		var sightings:Node=group.get_node_or_null("SurveyChorlings")
		check("owned sightings exactly two",is_instance_valid(sightings) and sightings.get_child_count()==2 and sightings.get_meta("owned",[]).size()==2)
	else:
		check("real field prompt",g.nearby_prompt().contains("Shell Imprint"))
		g.interact()
		check("actual E action submits",p.qa_pending=="underroot_companion")
		var observed:=await wait_for(func():return p.qa_revision==1 and p.qa_pending.is_empty())
		check("server observation committed",observed and "shell_imprint" in p.qa_companion_state.get("observations",[]))
		if g.hud.dialog_panel.visible:g.interact()
		check("local journal cannot grant companion",p.qa_companion_action().is_empty() and p.qa_companion_state.get("owned",[])==[])
		check("direct forged befriend request submitted",p._qa_request({"type":"underroot_companion","revision":p.qa_revision,"requestId":"forged_claim","operation":"befriend","target":"chorling:gleamcoil"}))
		var denied:=await wait_for(func():return p.qa_pending.is_empty())
		check("server denies forged ownership",denied and p.qa_last_result.get("code")=="notes_required" and p.qa_revision==1)
	check("local state unchanged",g.deep_progress.snapshot()==local_before and g.flags==before)
	check("local save prohibited",not g.save_game())
	var persisted:Dictionary=p.qa_companion_state.duplicate(true)
	var rev:int=p.qa_revision
	p.qa_end()
	await process_frame
	check("disconnect clears companion state",p.qa_companion_state.is_empty() and not p.qa_companions_enabled)
	check("reconnect same authenticated character",p.qa_begin(fixture))
	var again:=await wait_for(func():return p.qa_ready and not p.qa_companion_state.is_empty())
	check("reconnect restores exact receipts",again and p.qa_revision==rev and p.qa_companion_state==persisted)
	p.qa_end()
	await process_frame
	check("second disconnect clears state",p.qa_companion_state.is_empty())
	print("NATIVE_COMPANION_PAIR %d checks, %d failures" % [checks,failures])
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
