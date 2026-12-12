extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
var g:Node
var p:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(label:String,ok:bool)->void:
	checks+=1
	if ok:print("PASS_PAIR "+label)
	else:
		failures+=1
		push_error(label)
func wait_for(pred:Callable,ms:=16000)->bool:
	var end:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		if pred.call():return true
		if not p.qa_expedition:return false
		await create_timer(.02).timeout
	return false
func walk(target:Vector3)->bool:
	var end:=Time.get_ticks_msec()+22000
	while p.qa_ready and Time.get_ticks_msec()<end:
		var d:Vector3=target-g.player.global_position
		if Vector2(d.x,d.z).length()<.45:break
		g.player.forced_input=Vector2(d.x,d.z).limit_length(1.0)
		await process_frame
	g.player.forced_input=Vector2.ZERO
	await wait_for(func():return p.qa_pending.is_empty())
	var ok:bool=p.qa_ready and g.player.global_position.distance_to(target)<.75
	check("server movement to "+str(target),ok)
	return ok
func button(label:String)->Button:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():return b
	return null
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var fixture:Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("BELLROOT_QA_FIXTURE")))
	if scratch.is_empty() or not fixture is Dictionary:quit(2);return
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
	p=g.shared_presence
	var origin:Vector3=g.player.global_position
	var old:Dictionary=g.deep_progress.snapshot()
	var normal:Dictionary=g.flags.duplicate(true)
	var health:float=g.player.hp
	check("connect",p.qa_begin(fixture))
	check("selected landing",await wait_for(func():return p.qa_ready) and p.qa_region=="underroot_landing")
	if not p.qa_ready:quit(1);return
	check("mutual landing presence",await wait_for(func():return p.peers.size()==1) and p.peers.values()[0].label_name==fixture.peer)
	check("route from landing",p.qa_travel_at_gate())
	check("refuge handoff",await wait_for(func():return p.qa_region=="underroot_refuge") and g.world.region_stream.live.size()==1)
	check("mutual refuge presence",await wait_for(func():return p.peers.size()==1) and p.peers.values()[0].label_name==fixture.peer)
	var centre:Vector3=R.CENTERS.underroot_refuge
	var group:Node=g.world.region_stream.live.underroot_refuge.root
	check("eight unique residents",group.find_children("Resident_*","Node3D",true,false).size()==8)
	check("three unique wildlife",group.find_children("Wildlife_*","Node3D",true,false).size()==3)
	check("shared accessibility enabled",g.hud.access_motion and g.hud.access_readable)
	await walk(centre+Vector3(-10,0,0))
	await walk(centre+Vector3(-10,0,-7.1))
	check("shared hearth prompt",g.nearby_prompt().contains("Hearth"))
	g.interact()
	check("unsupported shared rest cannot mutate local health",not g.underroot_rest() and g.player.hp==health)
	await walk(centre+Vector3(-10,0,0))
	await walk(centre+Vector3(0,0,0))
	await walk(centre+Vector3(0,0,-3.3))
	check("real provisioner proximity",g.underroot_provisions_allowed())
	g.interact()
	await process_frame
	check("actual merchant menu",g.hud.windows.visible and g.hud.windows.mode=="underroot_provisions")
	var initial:int=p.qa_revision
	var b:=button("Exchange Lantern Resin")
	check("resin button enabled",is_instance_valid(b) and not b.disabled)
	if is_instance_valid(b) and not b.disabled:b.pressed.emit()
	check("resin authoritative",await wait_for(func():return p.qa_revision==initial+1) and p.qa_supplies.get("silt_pearl")==1 and p.qa_supplies.get("lantern_resin")==1)
	await create_timer(.3).timeout
	b=button("Exchange Reed Fibre")
	check("fibre button enabled",is_instance_valid(b) and not b.disabled)
	if is_instance_valid(b) and not b.disabled:b.pressed.emit()
	check("fibre authoritative",await wait_for(func():return p.qa_revision==initial+2) and p.qa_supplies.get("rootglass")==0 and p.qa_supplies.get("reed_fibre")==1)
	await create_timer(.3).timeout
	b=button("Exchange Lantern Resin")
	check("duplicate offer disabled",is_instance_valid(b) and b.disabled)
	check("original regional score loaded",g.sfx.region_key=="root_hearth" and g.sfx.music.stream is AudioStreamOggVorbis)
	g.hud.close_menus()
	await walk(centre+Vector3(0,0,0))
	await walk(R.port("underroot_refuge","west"))
	check("return gate",p.qa_travel_at_gate())
	check("return landing",await wait_for(func():return p.qa_region=="underroot_landing") and not g.world.region_stream.live.has("underroot_refuge"))
	check("both reunited after return",await wait_for(func():return p.peers.size()==1) and p.peers.values()[0].label_name==fixture.peer)
	await create_timer(2.0).timeout
	check("solo ledger unchanged",old==g.deep_progress.snapshot() and normal.bag==g.flags.bag and normal.coins==g.flags.coins)
	p.qa_end()
	await process_frame
	check("safe return to mainland local origin",not p.qa_expedition and g.player.global_position.distance_to(origin)<.5 and g.player.is_physics_processing())
	print("NATIVE_REFUGE_PAIR %d checks, %d failures" % [checks,failures])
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
