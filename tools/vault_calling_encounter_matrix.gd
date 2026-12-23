extends SceneTree
## Controlled pre-combat positions; live combat, shared starting kit and no in-fight fixtures.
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
func foe_for(id:String)->Node:
	for n in g.enemies:
		if n.alive and n.get_meta("deep_foe","")==id:return n
	return null
func trial(foe:Node,id:String,calling:String)->bool:
	# Position fixture before fighting; no foe HP, player HP, mana or cooldown edits.
	var approach:Vector3=foe.home+Vector3(0,0,2.0 if foe.home.z<400 else -2.0)
	g.player.global_position=approach
	await physics_frame
	g.target=null
	g.cycle_target()
	if not check(g.target==foe,"target "+id):return false
	var start_hp:float=g.player.hp
	var min_hp:float=start_hp
	var initial:float=foe.hp
	var casts:=0
	var ticks:=0
	var started:=Time.get_ticks_msec()
	var end:=started+15000
	while foe.alive and g.player.alive and ticks<250 and Time.get_ticks_msec()<end:
		ticks+=1
		g.target=foe
		min_hp=minf(min_hp,g.player.hp)
		var d:Vector3=foe.global_position-g.player.global_position
		g.player.forced_input=Vector2(d.x,d.z).normalized() if d.length()>2.2 else Vector2.ZERO
		if calling in ["hammer","windhook"] and g.player.shield<5:
			if g.cast_slot(3):casts+=1
		if calling=="bellstaff" and g.player.hp<g.player.max_hp*.75:
			if g.cast_slot(1):casts+=1
		if g.cast_slot(0):casts+=1
		if calling!="bellstaff":
			if g.cast_slot(1):casts+=1
		if calling!="windhook":
			if g.cast_slot(2):casts+=1
		await create_timer(.12).timeout
	g.player.forced_input=Vector2.ZERO
	min_hp=minf(min_hp,g.player.hp)
	print("MATRIX ",calling," ",id," casts=",casts," min_hp=",min_hp," end_hp=",g.player.hp," max_hp=",g.player.max_hp," mana=",g.player.mana," foe_hp=",foe.hp," wall_ms=",Time.get_ticks_msec()-started)
	check(casts>0 and foe.hp<initial,"actual damage "+id)
	return check(g.player.alive and not foe.alive and g.deep_progress.defeated.has(id),"actual defeat "+id)
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	var calling:=OS.get_environment("BELLROOT_QA_CALLING")
	if calling not in ["bow","bellstaff","hammer","blades","windhook"]:quit(2);return
	g.new_game(calling)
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
	g.player.level=16
	g.player.refresh_stats()
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
	print("MATRIX_START ",calling," ",g.flags.gear)
	Engine.time_scale=3.0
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
		if not await trial(foe,id,calling):break
		var step:String=["listen","relay","custodian"][i]
		g.player.global_position=R.CENTERS[A.REGION]+A.SITES[step]
		check(g.vault_advance(step),"advance tested chamber "+step)
		await physics_frame
	check(g.vault_stage()==3,"three actual chamber clears")
	if g.vault_stage()==3:
		var choice:="share" if calling in ["bellstaff","blades","windhook"] else "preserve"
		check(g.vault_advance(choice),"actual choice transaction")
		check(g.save_game() and g.load_game() and g.vault_stage()==4 and g.flags.underroot_act.choice==choice,"durable completed Vault")
	Engine.time_scale=1.0
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("VAULT_ENCOUNTER_MATRIX %s %d checks, %d failures" % [calling,checks,failures])
	quit(0 if failures==0 else 1)
