extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
const L=preload("res://scripts/lebellia.gd")
var checks:=0
var failures:=0
var g:Node
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	g.player.global_position=R.arrival(source,target)
	check("travel "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
	check("resident "+target,g.world.region_stream.current==target and g.world.region_stream.live.has(target))
	check("unloaded "+source,not g.world.region_stream.live.has(source))
func finish(main:Node)->void:
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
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
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	check("unknown port safe",not R.port("unknown","west").is_finite() and not R.port(R.IDS[0],"invalid").is_finite())
	check("unknown policy denied",not g.underroot_region_allowed("unknown"))
	if not R.enabled():
		check("default rest denied",not g.underroot_rest())
		for id in R.IDS:
			g.world.region_stream.ensure(id)
			check("default build denied "+id,not g.world.region_stream.live.has(id))
		print("FOUNDATION_DEFAULT %d checks, %d failures" % [checks,failures])
		await finish(main);return
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("entry",g.underroot_route(R.IDS[0]))
	await physics_frame
	for id in ["underroot_annex","underroot_vault"]:
		g.world.region_stream.ensure(id)
		check("direct locked build denied "+id,not g.world.region_stream.live.has(id))
		g.world.region_stream.update(R.CENTERS[id])
		check("direct locked stream denied "+id,not g.world.region_stream.live.has(id))
	g.dungeon._move(R.port(R.IDS[0],"west"))
	await go("underroot_refuge")
	var region:="underroot_refuge"
	var centre:Vector3=R.CENTERS[region]
	var group:Node=g.world.region_stream.live[region].root
	check("two interiors",group.find_children("WalkIn_*","Node3D",true,false).size()==2)
	check("remote rest denied",not g.underroot_rest())
	var before:Dictionary=g.flags.duplicate(true)
	for service in ["rest","archive"]:
		var pos:Vector3=Refuge.SERVICE_POINTS[service]
		g.player.global_position=centre+Vector3(pos.x,0,-2)
		g.player.forced_input=Vector2.UP
		for i in 60:
			await physics_frame
			if Refuge.at_service(service,g.player.global_position-centre):break
		g.player.forced_input=Vector2.ZERO
		check("walk inside "+service,Refuge.at_service(service,g.player.global_position-centre))
		if service=="rest":
			g.player.hp=1
			g.player.mana=1
			check("actual rest interaction",g.underroot_interact())
			check("rest restores vitals",g.player.hp==g.player.max_hp and g.player.mana==g.player.max_mana)
			g.player.alive=false
			check("dead cannot rest",not g.underroot_rest())
			g.player.alive=true
		else:
			check("archive dialogue",g.underroot_interact())
			g.hud.close_menus()
		g.player.forced_input=Vector2.DOWN
		for i in 90:
			await physics_frame
			if g.player.global_position.z>centre.z-3:break
		g.player.forced_input=Vector2.ZERO
		check("walk out "+service,g.player.global_position.z>centre.z-3)
	check("no economy mutation",g.flags.bag==before.bag and g.flags.coins==before.coins and g.flags.gear==before.gear)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=centre+Vector3(-5,0,-4)
			g.world._follow(1.0)
			for i in 15:await process_frame
			await RenderingServer.frame_post_draw
			check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
			print("FOUNDATION_CAPTURE %d checks, %d failures" % [checks,failures])
			await finish(main);return
	g.flags.underroot_unaa=U.initial()
	g.world.region_stream.ensure("underroot_annex")
	check("partial archive permits annex",g.world.region_stream.live.has("underroot_annex"))
	g.world.region_stream.ensure("underroot_vault")
	check("partial archive blocks vault",not g.world.region_stream.live.has("underroot_vault"))
	g.flags.underroot_unaa={"schema":1,"records":U.ORDER.duplicate()}
	g.world.region_stream.ensure("underroot_vault")
	check("full archive permits vault",g.world.region_stream.live.has("underroot_vault"))
	g.flags.underroot_unaa=U.initial()
	g.world.region_stream.eager=true
	g.world.region_stream.update(g.player.global_position)
	check("revoked vault evicted even eager",not g.world.region_stream.live.has("underroot_vault"))
	g.flags.erase("underroot_unaa")
	g.world.region_stream.update(g.player.global_position)
	check("revoked annex evicted even eager",not g.world.region_stream.live.has("underroot_annex"))
	g.world.region_stream.eager=false
	g.shared_presence.connecting=true
	check("shared rest denied",not g.underroot_rest())
	g.world.region_stream.update(g.player.global_position)
	check("shared transition evicts preview",not g.world.region_stream.live.has(region))
	check("safe fallback",g.underroot_interact() and R.at(g.player.global_position)=="")
	g.shared_presence.connecting=false
	print("FOUNDATION_INTEGRATION %d checks, %d failures" % [checks,failures])
	await finish(main)
