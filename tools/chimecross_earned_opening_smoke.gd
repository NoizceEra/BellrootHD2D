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
	if g.player.hp<g.player.max_hp*.45 and Items.count(g.flags,"potion_red")>0:g.town.use("potion_red")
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
func opening()->bool:
	if not check(g.player.level==1 and not g.flags.talked and g.flags.kills==0,"fresh character"):return false
	if not await route([Vector3(.6,0,-3),Vector3(2.8,0,-2.0)]):return false
	print("WREN_PROMPT ",g.nearby_prompt()," distance=",g.player.global_position.distance_to(g.villager.global_position)," nearby town=",g.town.nearby())
	if not check(g.nearby_prompt().contains("Elder Wren"),"Wren prompt matches target"):return false
	g.interact()
	await process_frame
	if not check(g.flags.talked and g.hud.dialog_panel.visible,"actual Wren conversation"):return false
	g.interact()
	await process_frame
	if not check(g.quest_info()[0]=="Into the Boughs","opening hunt guidance"):return false
	if not await route([Vector3(.6,0,-3),Vector3(.6,0,1.2),Vector3(5,0,1.2),Vector3(13,0,1.2)],true):return false
	for at in [Vector3(13,0,1.2),Vector3(19,0,1.2),Vector3(23,0,1.2)]:
		if g.flags.kills>=4:break
		if not await walk(at,true):break
		var end:=mini(deadline,Time.get_ticks_msec()+10000)
		while g.player.alive and g.flags.kills<4 and Time.get_ticks_msec()<end:
			combat_tick()
			await create_timer(.18).timeout
	if not check(g.flags.kills>=4 and g.player.level>1 and casts>0 and g.player.alive,"four normal defeats and earned XP"):return false
	if not check(g.quest_info()[0]=="Bellsmithing","earned bellsmithing objective"):return false
	if not await route([Vector3(15,0,1.2),Vector3(15,0,-5.2)],true):return false
	g.interact()
	await process_frame
	if not check(g.flags.wood>=1 and "wood1" in g.flags.taken,"first real gathering interaction"):return false
	var level:int=g.player.level
	var xp:int=g.player.xp
	var kills:int=g.flags.kills
	if not check(g.save_game(),"earned checkpoint written"):return false
	var saved:=Store.read(g.save_path)
	if not check(int(saved.level)==level and int(saved.xp)==xp and saved.flags.kills==kills and saved.flags.wood>=1,"earned progress persisted"):return false
	check(g.load_game() and g.player.level==level and g.player.xp==xp and g.flags.kills==kills and g.flags.wood>=1,"earned progress reloaded")
	print("OPENING_RESULT level=",level," xp=",xp," kills=",kills," casts=",casts," gear=",g.flags.gear)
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
	deadline=Time.get_ticks_msec()+85000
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
	print("CHIMECROSS_EARNED_OPENING %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
