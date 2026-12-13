extends SceneTree
const Main=preload("res://main.tscn")
var checks:=0
var failures:=0
var g:Node
var p:Node
func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:failures+=1;push_error(label)
	else:print("PASS_TRANSCRIPTION "+label)
	return ok
func _initialize()->void:call_deferred("_run")
func wait_for(pred:Callable,ms:=15000)->bool:
	var deadline:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<deadline:
		if pred.call():return true
		await create_timer(.02).timeout
	return false
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var fixture:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("BELLROOT_QA_FIXTURE")))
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
	var flags:Dictionary=g.flags.duplicate(true)
	p=g.shared_presence
	if not check(p.qa_begin(fixture),"connect signed fixture"):quit(1);return
	if not check(await wait_for(func():return p.qa_ready and p.qa_vault_state.get("claimed",false) and p.qa_pending.is_empty()),"claimed Vault snapshot"):quit(1);return
	check(p.qa_transcription_enabled,"negotiated private capability")
	check(not p.qa_transcription_recorded,"no fabricated receipt")
	if not check(p.qa_vault_action().get("operation")=="transcribe","authored site prompt"):quit(1);return
	check(p.qa_vault_interact(),"open choice via interaction")
	await process_frame
	var dlg:AcceptDialog=p.qa_transcription_dialog
	if not check(is_instance_valid(dlg) and dlg.visible,"native choice visible"):quit(1);return
	dlg.get_ok_button().pressed.emit()
	await process_frame
	check(not p.qa_transcription_recorded and p.qa_pending.is_empty(),"cancel never mutates")
	await wait_for(func():return p.qa_pending.is_empty(),2000)
	check(p.qa_vault_interact(),"reopen choice")
	await process_frame
	dlg=p.qa_transcription_dialog
	var chosen:=false
	for b in dlg.find_children("*","Button",true,false):
		if b.text.to_lower()==fixture.choice:
			b.pressed.emit()
			chosen=true
			break
	check(chosen,"real choice button")
	if not check(await wait_for(func():return p.qa_transcription_recorded),"server receipt acknowledged"):quit(1);return
	check(p.qa_last_result.get("replayed")==false,"new durable receipt")
	check(p.qa_vault_action().is_empty(),"choice no longer offered")
	check(g.flags==flags,"solo campaign unchanged")
	p.qa_end()
	await process_frame
	check(not p.qa_expedition and not is_instance_valid(p.qa_transcription_dialog),"disconnect clears UI")
	print("TRANSCRIPTION_NATIVE %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
