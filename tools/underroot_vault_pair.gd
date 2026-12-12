extends SceneTree

const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const VaultView=preload("res://scripts/underroot/shared_vault_view.gd")

var g:Node
var p:Node
var checks:=0
var failures:=0
var touch_step:=false
var run_deadline:=9223372036854775807

func _initialize()->void:call_deferred("_run")

func check(label:String,ok:bool)->void:
	checks+=1
	if ok:print("PASS_VAULT_PAIR "+label)
	else:
		failures+=1
		push_error(label)

func wait_for(pred:Callable,ms:=12000)->bool:
	var end:=mini(Time.get_ticks_msec()+ms,run_deadline)
	while Time.get_ticks_msec()<end:
		if pred.call():return true
		if not p.qa_expedition:return false
		await create_timer(.02).timeout
	return false

func walk(target:Vector3)->bool:
	touch_step=not touch_step
	var end:=mini(Time.get_ticks_msec()+18000,run_deadline)
	while p.qa_ready and Time.get_ticks_msec()<end:
		var d:Vector3=target-g.player.global_position
		if Vector2(d.x,d.z).length()<.45:break
		var input:=Vector2(d.x,d.z).limit_length(1.0)
		if touch_step:g.player.touch_input=input
		else:g.player.forced_input=input
		await process_frame
	g.player.forced_input=Vector2.ZERO
	g.player.touch_input=Vector2.ZERO
	await wait_for(func():return p.qa_pending.is_empty(),4000)
	var ok:bool=p.qa_ready and g.player.global_position.distance_to(target)<.85
	check("server movement to "+str(target),ok)
	return ok

func corridor_to(target:Vector3)->bool:
	var here:Vector3=g.player.global_position
	if not await walk(Vector3(here.x,0,400)):return false
	if not await walk(Vector3(target.x,0,400)):return false
	return await walk(target)

func refresh_settled(ms:=5000)->bool:
	var old:Dictionary=p.qa_vault_state.duplicate(true)
	var ok:=await wait_for(func():return p.qa_pending.is_empty() and p.qa_vault_state!=old,ms)
	await wait_for(func():return p.qa_pending.is_empty(),2000)
	return ok

func wait_vault_recovered(ms:int=23000)->bool:
	var recovered:bool=await wait_for(func():return p.qa_pending.is_empty() and not bool(p.qa_vault_vitals.get("downed",false)),ms)
	if recovered:
		await wait_for(func():return p.qa_pending.is_empty(),1200)
	return recovered

func strike_stage(stage:int)->bool:
	var spawn:Vector3=R.CENTERS.underroot_vault+VaultView.SPAWNS[VaultView.ENCOUNTERS[stage]]
	if not await corridor_to(spawn):return false
	await wait_for(func():return p.qa_pending.is_empty() and int(p.qa_vault_state.get("stage",-1))==stage and not p.qa_vault_vitals.get("downed",false),5000)
	check("authored foe prompt stage "+str(stage),p.qa_vault_action().get("operation")=="strike" and p.qa_vault_action().get("target")==VaultView.ENCOUNTERS[stage])
	var bit:int=1<<stage
	var landed:bool=false
	var end:int=mini(Time.get_ticks_msec()+10000,run_deadline)
	while p.qa_ready and Time.get_ticks_msec()<end and int(p.qa_vault_state.get("stage",stage))==stage:
		if int(p.qa_vault_state.get("contribution",0))&bit:
			landed=true
			break
		if bool(p.qa_vault_vitals.get("downed",false)):
			if not await wait_vault_recovered():break
			continue
		g.cast_slot(0)
		await create_timer(.08).timeout
		await wait_for(func():return p.qa_pending.is_empty(),1800)
	var own_contribution:bool=landed or (int(p.qa_vault_state.get("contribution",0))&bit)!=0
	check("private damage contribution stage "+str(stage),own_contribution)
	var shared_threshold:int=int(VaultView.MAX_HP[stage])-20
	var pair_ready:bool=own_contribution and await wait_for(func():
		var observed_stage:int=int(p.qa_vault_state.get("stage",stage))
		var observed_hp:int=int(p.qa_vault_state.get("hp",VaultView.MAX_HP[stage]))
		return observed_stage>stage or (observed_stage==stage and observed_hp<=shared_threshold),18000)
	check("both clients damaged stage "+str(stage)+" before finish",pair_ready)
	if not pair_ready:return false
	end=mini(Time.get_ticks_msec()+12000,run_deadline)
	while p.qa_ready and Time.get_ticks_msec()<end and int(p.qa_vault_state.get("stage",stage))==stage:
		if bool(p.qa_vault_vitals.get("downed",false)):
			if not await wait_vault_recovered():break
			continue
		g.cast_slot(0)
		await create_timer(.09).timeout
		await wait_for(func():return p.qa_pending.is_empty(),1800)
	var cleared:=await wait_for(func():return int(p.qa_vault_state.get("stage",stage))>stage,5000)
	check("shared foe defeated stage "+str(stage),cleared)
	return cleared

func _run()->void:
	run_deadline=Time.get_ticks_msec()+140000
	var fixture_file:=OS.get_environment("BELLROOT_QA_FIXTURE")
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if fixture_file.is_empty() or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(fixture_file))
	if not fixture is Dictionary or str(fixture.get("peer","")).is_empty():quit(2);return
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
	var solo_flags:Dictionary=g.flags.duplicate(true)
	var solo_ledger:Dictionary=g.deep_progress.snapshot()
	p=g.shared_presence
	check("authenticated fixture connects",p.qa_begin(fixture))
	var ready:=await wait_for(func():return p.qa_ready and p.qa_region=="underroot_annex")
	check("fixture begins at Annex east gate",ready and g.player.global_position.distance_to(R.port("underroot_annex","east"))<.9)
	check("authenticated charter and memory admit Vault",ready and p.qa_travel_at_gate())
	check("real east gate enters Vault",await wait_for(func():return p.qa_region=="underroot_vault" and not p.qa_vault_state.is_empty()))
	check("peer handle visible in Vault",await wait_for(func():return p.peers.size()==1) and p.peers.values()[0].label_name==fixture.peer)
	check("consent offered",p.qa_vault_action().get("operation")=="consent")
	g.interact()
	check("consent committed through interact",await wait_for(func():return p.qa_pending.is_empty() and p.qa_vault_state.get("consented",false)))
	check("both clients ready",await wait_for(func():return p.qa_vault_state.get("ready",false),10000))
	check("own private vitals visible",p.qa_vault_vitals.get("max_hp")==100 and is_instance_valid(p.qa_vault_status))
	check("boss actor streamed",is_instance_valid(p.qa_vault_actor) and is_instance_valid(p.qa_vault_actor.actor))
	check("accessibility active",g.hud.access_readable and g.hud.access_motion)
	for stage in 3:
		if not await strike_stage(stage):break
	check("all authored foes cleared",int(p.qa_vault_state.get("stage",0))==3)
	await wait_for(func():return p.qa_pending.is_empty(),3000)
	check("claim offered once",p.qa_vault_action().get("operation")=="claim" and int(p.qa_vault_state.get("contribution",0))!=0)
	g.interact()
	check("private reward claimed",await wait_for(func():return p.qa_pending.is_empty() and p.qa_vault_state.get("claimed",false)) and int(p.qa_vault_state.get("contribution",0))!=0)
	await wait_for(func():return p.qa_pending.is_empty(),2500)
	check("repeat claim absent",p.qa_vault_action().is_empty())
	# Keep the completed expedition present briefly so the paired client can
	# finish its own strictly verified claim before either client reconnects.
	await wait_for(func():return p.qa_pending.is_empty() and p.peers.size()==1,1800)
	await create_timer(.35).timeout
	var claimed:Dictionary=p.qa_vault_state.duplicate(true)
	var claimed_revision:int=p.qa_revision
	p.qa_end()
	await process_frame
	check("disconnect clears private Vault view",p.qa_vault_state.is_empty() and not is_instance_valid(p.qa_vault_actor) and not is_instance_valid(p.qa_vault_status))
	check("reconnect same identity",p.qa_begin(fixture))
	var restored:=await wait_for(func():return p.qa_ready and not p.qa_vault_state.is_empty())
	check("exact claim persists",restored and p.qa_revision==claimed_revision and p.qa_vault_state==claimed)
	if p.qa_region=="underroot_vault":
		await corridor_to(R.port("underroot_vault","west"))
		var return_sent:bool=p.qa_travel_at_gate()
		check("real west gate returns to Annex",return_sent and await wait_for(func():return p.qa_region=="underroot_annex"))
	check("solo save flags ledger unchanged",g.flags==solo_flags and g.deep_progress.snapshot()==solo_ledger and not g.save_game())
	p.qa_end()
	await process_frame
	check("cleanup leaves expedition",not p.qa_expedition and p.qa_vault_state.is_empty() and not is_instance_valid(p.qa_vault_actor) and not is_instance_valid(p.qa_vault_status))
	print("NATIVE_VAULT_PAIR %d checks, %d failures" % [checks,failures])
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
