extends SceneTree
## Controlled chamber fixture; real AI windup, geometry and damage.
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const A=preload("res://scripts/underroot/next_act.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const L=preload("res://scripts/lebellia.gd")
const Patterns=preload("res://scripts/underroot/attack_patterns.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->bool:
	checks+=1
	print(("PASS " if ok else "FAIL ")+msg)
	if not ok:failures+=1
	return ok
func _initialize()->void:call_deferred("_run")
func label_for(name_:String)->Label3D:
	for n in g.combat.find_children("*","Label3D",true,false):
		if n.text.begins_with(name_+" | "):return n
	return null
func foe_for(id:String)->Node:
	for n in g.enemies:
		if n.alive and n.get_meta("deep_foe","")==id:return n
	return null
func trial(foe:Node,id:String,phase:bool,dodge:bool)->bool:
	var spec:=Patterns.spec(id,phase)
	foe.set_physics_process(false)
	foe.global_position=foe.home
	foe.hp=foe.max_hp*.45 if phase else foe.max_hp
	foe.statuses.clear()
	foe.winding=0.0
	foe.slam_cd=0.0
	g.player.global_position=foe.home+Vector3(0,0,2.2)
	g.player.hp=g.player.max_hp
	g.player.shield=0
	g.player.statuses.clear()
	g.target=foe
	foe.target=g.player
	await physics_frame
	foe.set_physics_process(true)
	var end:=Time.get_ticks_msec()+2500
	while not is_instance_valid(label_for(spec.name)) and Time.get_ticks_msec()<end:
		await physics_frame
	var cue:=label_for(spec.name)
	if not check(is_instance_valid(cue),"actual AI tell "+spec.name):return false
	foe.set_physics_process(false)
	check(foe.winding>0.0 and cue.visible and cue.is_inside_tree(),"windup and visible label "+spec.name)
	var advice:="SIDESTEP" if spec.shape=="line" else ("CENTER / OUT" if spec.shape=="ring" else "STEP OUT")
	check(cue.text.ends_with(advice) and cue.outline_size>=8,"readable counter "+spec.name)
	check(cue.no_depth_test and cue.render_priority>=2 and cue.global_position.y>=2.7,"elevated unobscured text "+spec.name)
	var capture:=OS.get_environment("BELLROOT_QA_CAPTURE_DIR")
	if not dodge and not capture.is_empty() and DirAccess.dir_exists_absolute(capture):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture.path_join(id+("_phase2" if phase else "")+".png"))

	var hp:float=g.player.hp
	var origin:Vector3=foe.global_position if spec.shape=="ring" else g.player.global_position
	var axis:Vector3=Vector3.FORWARD
	if dodge:
		# Move via input before the scheduled impact.
		var dest:Vector3=g.player.global_position+Vector3(3.5,0,0)
		if spec.shape=="ring":dest=foe.global_position
		var until:=Time.get_ticks_msec()+900
		while g.player.global_position.distance_to(dest)>.45 and Time.get_ticks_msec()<until:
			var d:Vector3=dest-g.player.global_position
			g.player.forced_input=Vector2(d.x,d.z).normalized()
			await physics_frame
		g.player.forced_input=Vector2.ZERO
		check(not Patterns.contains(spec,origin,axis,g.player.global_position),"walk out of warning "+spec.name)
	await create_timer(spec.delay+.25).timeout
	check(not is_instance_valid(cue),"warning expires "+spec.name)
	check(g.player.hp>=hp-.01 if dodge else g.player.hp<hp,"safe dodge" if dodge else "actual hit "+spec.name)
	await create_timer(.2).timeout
	return true
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.options.reduced_motion=true
	g.options.readable_text=true
	g.apply_options()
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check(g.accept_underroot_charter(),"eligible charter fixture")
	g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
	g.player.level=22
	g.player.refresh_stats()
	check(g.world.region_stream.registry.enable_underroot_preview(),"preview registry")
	g.world.region_stream.ensure("underroot_annex")
	g.dungeon._move(R.port("underroot_annex","east"))
	await physics_frame
	g.interact()
	await physics_frame
	await process_frame
	check(R.at(g.player.global_position)==A.REGION,"real Vault entrance")
	for i in A.ENCOUNTERS.size():
		var id:String=A.ENCOUNTERS[i]
		var foe:=foe_for(id)
		if not check(is_instance_valid(foe),"authored encounter "+id):break
		if not await trial(foe,id,false,false):break
		if not await trial(foe,id,false,true):break
		if id=="vault_custodian":
			if not await trial(foe,id,true,false):break
			if not await trial(foe,id,true,true):break
		# Deterministic defeat only to advance chamber fixture, not balance proof.
		foe.take_damage(99999,"none")
		var step:String=["listen","relay","custodian"][i]
		g.player.global_position=R.CENTERS[A.REGION]+A.SITES[step]
		check(g.vault_advance(step),"advance tested chamber "+step)
		await physics_frame
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("VAULT_WARNING %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
