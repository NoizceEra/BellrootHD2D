extends SceneTree
## Ordinary movement and casts from a new character; no positional fixtures,
## gifted gear, seeded flags, forced damage, refills or resurrection.
const Main=preload("res://main.tscn")
const Store=preload("res://scripts/save_store.gd")
const Items=preload("res://scripts/items.gd")
var g:Node
var checks:=0
var failures:=0
var casts:=0
var deadline:=0
func check(ok:bool,label:String)->bool:
	checks+=1
	print(("PASS " if ok else "FAIL ")+label)
	if not ok:failures+=1
	return ok
func _initialize()->void:call_deferred("_run")
func stop()->void:
	g.player.forced_input=Vector2.ZERO
	g.player.touch_input=Vector2.ZERO
func combat_tick()->void:
	var foe:Node=g.nearest_foe(12.0)
	if is_instance_valid(foe) and foe.alive:
		g.target=foe
		if g.cast_slot(0):casts+=1
		if g.cast_slot(1):casts+=1
	if g.player.hp<g.player.max_hp*.60 and Items.count(g.flags,"potion_red")>0:g.town.use("potion_red")
func walk(at:Vector3,touch:=false)->bool:
	var end:=mini(deadline,Time.get_ticks_msec()+16000)
	while g.player.alive and Time.get_ticks_msec()<end:
		var d:Vector3=at-g.player.global_position
		if d.length()<.55:break
		if g.input_locked():stop();return false
		if g.flags.talked:combat_tick()
		var v:=Vector2(d.x,d.z).normalized()
		g.player.forced_input=Vector2.ZERO if touch else v
		g.player.touch_input=v if touch else Vector2.ZERO
		await physics_frame
	stop()
	print("WALK target=",at," actual=",g.player.global_position," hp=",g.player.hp)
	return g.player.alive and g.player.global_position.distance_to(at)<.85
func route(points:Array,touch:=false)->bool:
	for at in points:
		if not check(await walk(at,touch),"walk "+str(at)):return false
	return true
func gather(id:String,approach:Vector3)->bool:
	if not check(await walk(approach,true),"walk to "+id):return false
	print("GATHER_PROMPT ",g.nearby_prompt())
	if not check(g.nearby_item().get("id","")==id,"correct gathering target "+id):return false
	g.interact()
	await process_frame
	return check(id in g.flags.taken,"earned "+id)
func opening()->bool:
	if not check(g.load_game(),"load earned checkpoint"):return false
	if g.world.arrival.locked():g.world.arrival.finish()
	if OS.get_environment("BELLROOT_QA_PREPARED")=="1":
		if not check(g.player.level>=3 and g.flags.wood==3 and g.flags.silver==1 and not g.flags.rain_bell and Items.count(g.flags,"potion_red")>=3,"resume actual prepared checkpoint"):return false
	else:
		if not check(g.player.level==2 and g.flags.wood==1 and g.flags.kills>=4 and not g.flags.rain_bell,"resume verified earned opening"):return false
		if not await route([Vector3(15,0,1.2),Vector3(24,0,5)],true):return false
		if not await gather("wood2",Vector3(25.5,0,6.1)):return false
		if not await route([Vector3(27,0,1.2),Vector3(34,0,1.2)],true):return false
		if not await gather("wood3",Vector3(35,0,-2.1)):return false
		if not await route([Vector3(31,0,-12),Vector3(23,0,-24),Vector3(22,0,-35)],true):return false
		if not await gather("silver1",Vector3(22,0,-40.1)):return false
		# Return via the orchard and the village bridge instead of crossing the hostile
		# northern approach while supplies are low.
		if not await route([Vector3(22,0,-35),Vector3(23,0,-24),Vector3(23,0,-12),Vector3(22,0,1.2),Vector3(13,0,1.2),Vector3(5,0,1.2),Vector3(-1,0,1.2),Vector3(-6,0,1.2),Vector3(-7.0,0,5.8)],true):return false
		if not check(g.player.global_position.distance_to(g.town.npc_position("bramble"))<4.0,"walk to merchant"):return false
		var bought:=0
		while g.flags.coins>=30 and Items.count(g.flags,"potion_red")<7:
			if not g.town.buy("potion_red","bramble"):break
			bought+=1
		check(bought>0,"buy supplies with earned Chimes")
		var rest_until:=Time.get_ticks_msec()+10000
		while g.player.hp<g.player.max_hp*.98 and not g.in_combat() and Time.get_ticks_msec()<rest_until:
			await create_timer(.3).timeout
		check(g.player.alive and g.player.hp>g.player.max_hp*.85,"natural recovery in village")
	if not await route([Vector3(-4.5,0,1.2),Vector3(-4.5,0,-7),Vector3(-9,0,-7),Vector3(-9,0,-20),Vector3(-12,0,-28),Vector3(-12,0,-34)],true):return false
	if not await gather("silver2",Vector3(-13.2,0,-42)):return false
	if not check(g.can_craft_rain(),"all materials earned"):return false
	if not await route([Vector3(-12,0,-34),Vector3(-9,0,-20),Vector3(-9,0,-7),Vector3(-4.5,0,-7),Vector3(-4.5,0,1.2),Vector3(-8,0,1.2),Vector3(-8,0,-.8)],true):return false
	check(g.nearby_prompt().to_lower().contains("rain bell"),"workbench prompt")
	g.interact()
	await process_frame
	if not check(g.flags.rain_bell and g.flags.wood==0 and g.flags.silver==0,"actual Rain Bell craft"):return false
	check(g.save_game() and g.load_game() and g.flags.rain_bell,"crafted bell survives reload")
	print("BELLSMITH_RESULT level=",g.player.level," xp=",g.player.xp," casts=",casts," gear=",g.flags.gear)
	return failures==0
func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=folder.path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	# Dismiss the opening presentation for this input-driven regression only.
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.hud.close_menus()
	g.options.reduced_motion=true
	g.apply_options()
	Engine.time_scale=3.0
	deadline=Time.get_ticks_msec()+200000
	await opening()
	stop()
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
	print("CHIMECROSS_EARNED_BELLSMITH %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
