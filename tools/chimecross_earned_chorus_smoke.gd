extends SceneTree
## Ordinary movement and casts from a new character; no positional fixtures,
## gifted gear, seeded flags, forced damage, refills or resurrection.
const Main=preload("res://main.tscn")
const Data=preload("res://scripts/data.gd")
const Store=preload("res://scripts/save_store.gd")
const Items=preload("res://scripts/items.gd")
var g:Node
var checks:=0
var failures:=0
var casts:=0
var approach_casts:Dictionary={}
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
		for slot in [0,1]:
			if g.cast_slot(slot):
				casts+=1
				if foe.is_guardian():approach_casts[foe.kind]=int(approach_casts.get(foe.kind,0))+1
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
func recover()->void:
	var end:=Time.get_ticks_msec()+11000
	while g.player.alive and Time.get_ticks_msec()<end:
		combat_tick()
		if not g.in_combat() and g.player.hp>=g.player.max_hp*.98:break
		await create_timer(.2).timeout
func fight(id:String)->bool:
	var foe:Node=g.guardians[id]
	var center:Vector3=foe.home
	var end:=mini(deadline,Time.get_ticks_msec()+65000)
	var count:=casts
	print("APPROACH_CASTS ",id," ",approach_casts.get(id,0))
	while g.player.alive and foe.alive and Time.get_ticks_msec()<end:
		g.target=foe
		for slot in [0,1,2,4]:
			if g.cast_slot(slot):casts+=1
		if g.player.hp<g.player.max_hp*.45 and Items.count(g.flags,"stew")>0:g.town.use("stew")
		elif g.player.hp<g.player.max_hp*.68 and Items.count(g.flags,"potion_red")>0:g.town.use("potion_red")
		if g.player.mana<g.player.max_mana*.25 and Items.count(g.flags,"potion_blue")>0:g.town.use("potion_blue")
		var t:=Time.get_ticks_msec()*.0008
		var destination:=center+Vector3(cos(t)*6.0,0,5.0+sin(t)*3.0) if id!="stormwarden" else center+Vector3(cos(t)*6.0,0,sin(t)*6.0)
		var v:Vector3=destination-g.player.global_position
		g.player.touch_input=Vector2(v.x,v.z).normalized() if v.length()>1.0 else Vector2.ZERO
		await physics_frame
	stop()
	print("GUARDIAN ",id," hp=",g.player.hp," level=",g.player.level," casts=",casts-count," foe_hp=",foe.hp)
	if not check(g.player.alive and not foe.alive and id in g.flags.bells_restored and casts-count+int(approach_casts.get(id,0))>0,"normal guardian defeat "+id):return false
	var saved=Store.read(g.save_path)
	return check(saved is Dictionary and id in saved.flags.bells_restored and int(saved.level)==g.player.level and int(saved.xp)==g.player.xp and int(saved.flags.coins)==g.flags.coins,"immediate durable guardian rewards "+id)
func opening()->bool:
	if not check(g.load_game() and g.flags.warden and g.flags.done and not g.flags.chorus,"resume earned Homecoming"):return false
	if g.world.arrival.locked():g.world.arrival.finish()
	if g.flags.bells_restored.is_empty():
		if not await route([Vector3(.6,0,-3),Vector3(.6,0,1.2),Vector3(-4.5,0,1.2),Vector3(-7,0,5.8)],true):return false
		for id in ["head_1","ring_1"]:
			if Items.count(g.flags,id)>0:check(g.town.use(id),"equip earned "+id)
		while g.flags.coins>=30 and Items.count(g.flags,"potion_red")<10:
			if not g.town.buy("potion_red","bramble"):break
		check(Items.count(g.flags,"potion_red")>=6,"earned supplies")
		if not await route([Vector3(-6,0,1.2),Vector3(-4.5,0,1.2),Vector3(-4.5,0,-7),Vector3(-9,0,-7),Vector3(-9,0,-20),Vector3(-12,0,-28),Vector3(-12,0,-34),Vector3(-10,0,-39),Vector3(-3,0,-40)],true):return false
		await recover()
		if not await fight("rimewarden"):return false
	if not "fogwarden" in g.flags.bells_restored:
		if not await route([Vector3(-3,0,-36),Vector3(5,0,-36),Vector3(11,0,-36),Vector3(22,0,-36),Vector3(35,0,-36),Vector3(50,0,-36),Vector3(62,0,-36),Vector3(65,0,-38)],true):return false
		await recover()
		if not await fight("fogwarden"):return false
	if not "stormwarden" in g.flags.bells_restored:
		if not await route([Vector3(65,0,-36),Vector3(50,0,-36),Vector3(35,0,-36),Vector3(23,0,-36),Vector3(23,0,-24),Vector3(23,0,-12),Vector3(23,0,1.2),Vector3(13,0,1.2),Vector3(5,0,1.2),Vector3(-1,0,1.2),Vector3(-6,0,1.2),Vector3(-7,0,5.8)],true):return false
		for id in ["gloves_1","amulet_1","w_bow1","a_medium1"]:
			if Items.count(g.flags,id)>0:check(g.town.use(id),"equip earned "+id)
		for spec in [["potion_red",16],["stew",5],["tonic",2]]:
			while g.flags.coins>=int(Items.ITEMS[spec[0]].value)+5 and Items.count(g.flags,spec[0])<int(spec[1]):
				if not g.town.buy(spec[0],"bramble"):break
		check(Items.count(g.flags,"potion_red")>=10 and Items.count(g.flags,"stew")>=2,"earned Storm Crown preparation")
		await recover()
		if not await route([Vector3(-6,0,1.2),Vector3(-1,0,1.2),Vector3(5,0,1.2),Vector3(13,0,1.2),Vector3(22,0,1.2),Vector3(22,0,12),Vector3(22,0,24),Vector3(22,0,36),Vector3(36.5,0,36),Vector3(36.5,0,39),Vector3(48,0,38.8),Vector3(52,0,36),Vector3(64,0,36),Vector3(67,0,39),Vector3(78,0,39),Vector3(85,0,36)],true):return false
		await recover()
		if Items.count(g.flags,"tonic")>0:g.town.use("tonic")
		if not await walk(Vector3(94,0,36),true):return false
		# Do not stand still waiting for recovery inside an active boss encounter.
		if not await fight("stormwarden"):return false
	if not check(g.flags.bells_restored.size()==3 and g.quest_info()[0]=="The Chorus","three bells restored"):return false
	if not await route([Vector3(94,0,36),Vector3(80,0,39),Vector3(67,0,39),Vector3(64,0,36),Vector3(52,0,36),Vector3(48,0,39),Vector3(36.5,0,39),Vector3(36.5,0,36),Vector3(22,0,36),Vector3(22,0,24),Vector3(22,0,12),Vector3(22,0,1.2),Vector3(13,0,1.2),Vector3(5,0,1.2),Vector3(.6,0,1.2),Vector3(.6,0,-3),Vector3(2.8,0,-2.0)],true):return false
	if not check(g.nearby_prompt().contains("Elder Wren"),"Chorus prompt"):return false
	g.interact()
	await process_frame
	check(g.flags.chorus and g.quest_info()[0]=="The Last Lantern Watch","Chorus and crossing handoff")
	g.hud.dialog_panel.hide()
	check(g.save_game() and g.load_game() and g.flags.chorus and g.flags.bells_restored.size()==3,"Chorus persists")
	print("CHORUS_RESULT level=",g.player.level," xp=",g.player.xp," casts=",casts," gear=",g.flags.gear)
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
	deadline=Time.get_ticks_msec()+300000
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
	print("CHIMECROSS_EARNED_CHORUS %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
