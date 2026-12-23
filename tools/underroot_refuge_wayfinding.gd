extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const F=preload("res://scripts/underroot/refuge.gd")
const L=preload("res://scripts/lebellia.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
var scratch:=""
var capture:=false
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
	else:print("PASS_REFUGE "+label)
func _initialize()->void:call_deferred("_run")
func walk(target:Vector3)->void:
	var reached:=false
	for tick in range(240):
		var delta:Vector3=target-g.player.global_position
		if Vector2(delta.x,delta.z).length()<.32:
			reached=true
			break
		g.player.forced_input=Vector2(delta.x,delta.z).limit_length(1.0)
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	await physics_frame
	check("actual walking reaches "+str(target),reached)
func frame(name:String)->void:
	if not capture:return
	g.world._follow(1.0)
	for i in range(4):await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	check("render "+name,im!=null and not im.is_empty() and im.save_png(scratch.path_join(name+".png"))==OK)
func _run()->void:
	scratch=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not R.enabled():quit(2);return
	capture="--capture" in OS.get_cmdline_user_args()
	var mobile:bool="--mobile" in OS.get_cmdline_user_args()
	if mobile:root.size=Vector2i(926,428)
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	if mobile:
		g.options.touch="on"
		g.options.readable_text=true
		g.options.reduced_motion=true
		g.apply_options()
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	var entry:=L.at(float(desk.x),float(desk.z))
	g.dungeon._move(entry)
	await physics_frame
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter consent",g.accept_underroot_charter())
	check("enter Landing",g.underroot_route(R.IDS[0]))
	g.player.global_position=R.port(R.IDS[0],"east")
	check("enter Refuge",g.underroot_route(R.IDS[1]))
	await physics_frame
	await process_frame
	var centre:Vector3=R.CENTERS.underroot_refuge
	var initial:Dictionary=g.flags.duplicate(true)
	check("unique stream",g.world.region_stream.live.size()==1 and g.world.region_stream.live.has("underroot_refuge"))
	check("west return prompt",g.nearby_prompt().contains("Lower Survey Landing"))
	check("touch settings applied",not mobile or (g.hud.touch.active and g.hud.access_readable and g.hud.access_motion))
	# A fixture places the player at the road approach; subsequent movements
	# into and out of both interiors use the normal player physics path.
	g.dungeon._move(centre+Vector3(-10,0,0))
	await physics_frame
	check("no centred arrival banner over landmark",g.hud.banner_time<=0.0)
	await walk(centre+F.SERVICE_POINTS.rest)
	check("hearth contextual prompt",g.nearby_prompt().contains("Rest at the hearth"))
	await frame("rest-interior")
	g.player.hp=maxf(1.0,g.player.max_hp*.5)
	g.interact()
	check("real hearth interaction",is_equal_approx(g.player.hp,g.player.max_hp))
	check("checkpoint in rest interior",g.save_game())
	var saved:=Store.read(g.save_path)
	check("safe fallback checkpoint",saved.pos==[L.RETURN.x,L.RETURN.z])
	await walk(centre+Vector3(-10,0,0))
	await walk(centre+Vector3(0,0,0))
	g.refuge_shift=0
	g.refuge_shift_timer=0
	await walk(centre+Life.PEOPLE.provisions.day)
	check("merchant contextual prompt",g.nearby_prompt().contains("Tiller Moss"))
	await frame("provisions")
	g.interact()
	await process_frame
	await process_frame
	check("real merchant window",g.hud.windows.visible and g.hud.windows.mode=="underroot_provisions")
	if mobile:
		var bar:ScrollBar=g.hud.windows.scroll_box.get_h_scroll_bar()
		check("mobile merchant no horizontal overflow",bar.max_value-bar.page<=2.0)
		for b in g.hud.windows.find_children("*","Button",true,false):
			if b.is_visible_in_tree():check("touch target "+b.text,b.custom_minimum_size.y>=44)
	await frame("merchant-menu")
	g.hud.close_menus()
	await walk(centre+Vector3(0,0,0))
	await walk(centre+Vector3(10,0,0))
	await walk(centre+F.SERVICE_POINTS.archive)
	check("archive contextual prompt",g.nearby_prompt().contains("Read the survey archive"))
	await frame("archive-interior")
	g.interact()
	await process_frame
	check("archive opens journal",g.hud.windows.visible and g.hud.windows.mode=="journal")
	g.hud.close_menus()
	check("checkpoint in archive",g.save_game())
	check("archive checkpoint safe",Store.read(g.save_path).pos==[L.RETURN.x,L.RETURN.z])
	await walk(centre+Vector3(10,0,0))
	await walk(R.port("underroot_refuge","east"))
	check("east gate prompt",g.nearby_prompt().contains("Hushbell"))
	g.interact()
	await physics_frame
	check("east gate actual transfer",R.at(g.player.global_position)=="underroot_hushbell")
	g.interact()
	await physics_frame
	check("reciprocal gate transfer",R.at(g.player.global_position)=="underroot_refuge")
	check("no reward leakage",g.flags.coins==initial.coins and g.flags.bag==initial.bag)
	check("actual interior save reload",g.load_game())
	await physics_frame
	check("no save trap, charter retained",R.at(g.player.global_position)=="" and g.underroot_route_allowed())
	print("REFUGE_WAYFINDING %d checks, %d failures" % [checks,failures])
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
