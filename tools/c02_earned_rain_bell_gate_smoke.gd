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
func open_sluice(id:String,at:Vector3)->bool:
	if not check(await walk(at,true),"walk to "+id+" sluice"):return false
	if not check(g.nearby_item().get("id","")==id and g.nearby_prompt().contains("sluice"),"sluice interaction "+id):return false
	g.interact()
	await process_frame
	return check(id in g.flags.sluices,"durable sluice "+id)
func recover()->void:
	var end:=Time.get_ticks_msec()+11000
	while g.player.alive and Time.get_ticks_msec()<end:
		combat_tick()
		if not g.in_combat() and g.player.hp>=g.player.max_hp*.98 and g.player.mana>=g.player.max_mana*.95:break
		await create_timer(.2).timeout
func opening()->bool:
	if not check(g.load_game() and g.flags.rain_bell and not g.flags.warden,"load the earned Rain Bell from the same fresh chain"):return false
	if g.world.arrival.locked():g.world.arrival.finish()
	# The published route can be legitimately reached at different levels.
	if not check(g.player.alive and g.flags.sluices.is_empty() and not g.tower_open(),"initial water route is locked, regardless of earned level"):return false
	if not check(g.flags.wood==0 and g.flags.silver==0 and "wood1" in g.flags.taken and "wood2" in g.flags.taken and "wood3" in g.flags.taken and "silver1" in g.flags.taken and "silver2" in g.flags.taken,"actual earned materials were consumed exactly once"):return false
	if not await route([Vector3(-8,0,1.2),Vector3(-1,0,1.2),Vector3(5,0,1.2),Vector3(13,0,1.2),Vector3(22,0,1.2),Vector3(22,0,12),Vector3(22,0,24),Vector3(22,0,36),Vector3(37,0,36)],true):return false
	if not await route([Vector3(36.5,0,39),Vector3(41,0,39),Vector3(48,0,38.8)],true):return false
	if not await open_sluice("south",Vector3(52,0,38.8)):return false
	if not check(not g.tower_open() and g.quest_info()[2]==g._item_pos("north"),"one sluice cannot unlock tower"):return false
	if not await route([Vector3(52,0,36),Vector3(64,0,36)],true):return false
	if not await route([Vector3(67,0,39),Vector3(78,0,39),Vector3(80,0,24),Vector3(80,0,12),Vector3(80,0,0),Vector3(80,0,-12),Vector3(87,0,-17)],true):return false
	if not await open_sluice("north",Vector3(92,0,-17.4)):return false
	if not check(g.tower_open() and g.flags.sluices.size()==2 and g.quest_info()[0]=="The Bell Tower","second sluice opens the intended tower route"):return false
	if not await route([Vector3(84,0,-18),Vector3(80,0,-28),Vector3(80,0,-36),Vector3(65,0,-36),Vector3(50,0,-36),Vector3(35,0,-36),Vector3(23,0,-36),Vector3(23,0,-24),Vector3(23,0,-12),Vector3(23,0,1.2),Vector3(38,0,1.2)],true):return false
	await recover()
	if not check(await walk(Vector3(46,0,1.2),true),"walk through the now-open tower gate"):return false
	var earned_level: int = g.player.level
	var earned_xp: int = g.player.xp
	if not check(g.save_game() and g.load_game() and g.flags.rain_bell and g.tower_open() and g.flags.sluices.size()==2 and g.flags.wood==0 and g.flags.silver==0 and g.player.level==earned_level and g.player.xp==earned_xp,"entered route and earned progression survive a normal reload"):return false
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
	deadline=Time.get_ticks_msec()+240000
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
	print("C02_FRESH_RAIN_BELL_GATE %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
