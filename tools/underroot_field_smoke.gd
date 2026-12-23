extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const L=preload("res://scripts/lebellia.gd")
const Field=preload("res://scripts/underroot/field_notes.gd")
const P=preload("res://scripts/underroot/attack_patterns.gd")
const Progress=preload("res://scripts/underroot/deep_progress.gd")
const Catalog=preload("res://scripts/underroot/deep_catalog.gd")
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
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not R.enabled():quit(2);return
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.30
	capsule.height=1.2
	for lite in [false,true]:
		var n:=R.build(Field.REGION,lite)
		root.add_child(n)
		await physics_frame
		await physics_frame
		var space:=n.get_world_3d().direct_space_state
		var centre:Vector3=R.CENTERS[Field.REGION]
		var q:=PhysicsShapeQueryParameters3D.new()
		q.shape=capsule
		check("six public sites",Field.PUBLIC.size()==6)
		check("four hidden sites",Field.SECRETS.size()==4)
		for id in Field.RECORDS:
			var at:Vector3=Field.RECORDS[id].at
			check("unique local interaction "+id,Field.nearby(at)==id)
			if id!="spring":
				var marker:=n.get_node_or_null("Field_"+id)
				check("authored site "+id,is_instance_valid(marker) and marker.position==at)
				check("public labels only "+id,marker.find_children("*","Label3D",true,false).size()==(1 if id in Field.PUBLIC else 0))
			for i in 17:
				# From the central crossing, a sampled approach along the existing floor.
				var pos:=Vector3(at.x,0,0).lerp(at,float(i)/16.0)
				q.transform=Transform3D(Basis.IDENTITY,centre+pos+Vector3.UP*.65)
				check("clear approach "+id,space.intersect_shape(q,1).is_empty())
				check("supported approach "+id,not space.intersect_ray(PhysicsRayQueryParameters3D.create(centre+pos+Vector3.UP,centre+pos-Vector3.UP)).is_empty())
		n.queue_free()
		await process_frame
		await physics_frame
	check("remote record absent",Field.nearby(Vector3.INF)=="")
	check("unknown record denied",not Progress.new().observe("fake"))
	for bad in [[["observe","fake"]],[["observe","spring"],["observe","spring"]],[["observe",{}]]]:
		check("malformed history rejected",Progress.replay({"schema":1,"events":bad,"equipped":{}})==null)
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
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("entry",g.underroot_route(R.IDS[0]))
	await go("underroot_refuge")
	await go(Field.REGION)
	var centre:Vector3=R.CENTERS[Field.REGION]
	var normal:Dictionary=g.flags.duplicate(true)
	var xp:int=g.player.xp
	var foes:Array=g.enemies.filter(func(e):return e.has_meta("deep_foe"))
	var combat_enabled:bool="--qa-underroot-deep-combat" in OS.get_cmdline_user_args()
	check("five field archetypes",foes.size()==(5 if combat_enabled else 0))
	for e in foes:
		e.set_physics_process(false)
		e.target=null
	for e in foes:
		var id:String=e.get_meta("deep_foe")
		var spec:=P.spec(id)
		var origin:Vector3=e.global_position
		var hit_at:=Vector3(0,0,1.0) if spec.shape!="ring" else Vector3(2.0,0,0)
		var safe_at:=Vector3(4,0,0) if spec.shape!="ring" else Vector3.ZERO
		if spec.shape=="line":hit_at=Vector3.ZERO
		g.player.global_position=origin+hit_at
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		check("readable frozen hit "+id,P.contains(spec,origin,-hit_at.normalized() if hit_at!=Vector3.ZERO else Vector3.FORWARD,g.player.global_position))
		g.combat.deep_attack(e,origin,spec)
		await create_timer(spec.delay+.12).timeout
		check("actual tell hits "+id,g.player.hp<g.player.max_hp)
		g.player.global_position=origin+safe_at
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		g.combat.deep_attack(e,origin,spec)
		await create_timer(spec.delay+.12).timeout
		check("actual safe counter "+id,is_equal_approx(g.player.hp,g.player.max_hp))
		if id=="lantern_moth":
			# Exercise the real AI decision, not a manually centered warning.
			for offset in [Vector3(2,0,0),Vector3.ZERO,Vector3(3.6,0,0)]:
				e.global_position=origin
				e.target=g.player
				e.slam_cd=0.0
				e.winding=0.0
				g.player.global_position=origin+offset
				g.player.hp=g.player.max_hp
				g.player.since_hurt=99.0
				e._physics_process(.016)
				check("actual moth AI starts ring "+str(offset),e.winding>0.0)
				await create_timer(spec.delay+.12).timeout
				check("actual moth AI ring counter "+str(offset),(g.player.hp<g.player.max_hp)==(offset.x==2.0))
			e.target=null
			e.winding=0.0
		if id=="sporeling":
			g.player.global_position=origin
			g.player.hp=g.player.max_hp
			g.player.since_hurt=0.0
			g.combat.deep_attack(e,origin,spec)
			e.apply_status("stun",spec.delay+1.0)
			await create_timer(spec.delay+.12).timeout
			check("stunned source canceled",is_equal_approx(g.player.hp,g.player.max_hp))
			e.statuses.clear()
			g.combat.deep_attack(e,origin,spec)
			e.global_position=origin+Vector3(5,0,0)
			await create_timer(spec.delay+.12).timeout
			check("displaced source canceled",is_equal_approx(g.player.hp,g.player.max_hp))
			e.global_position=origin
		e.take_damage(10000.0,"none",g.player)
		check("one defeat "+id,g.deep_progress.defeated.has(id) and not g.deep_progress.record_defeat(id))
	for id in Field.RECORDS:
		g.player.global_position=centre+Field.RECORDS[id].at
		g.hud.close_menus()
		check("field prompt "+id,g.nearby_prompt().contains(Field.RECORDS[id].name))
		check("actual observation "+id,g.underroot_interact() and g.deep_progress.observations.has(id))
		g.hud.close_menus()
		var snapshot:Dictionary=g.deep_progress.snapshot()
		check("repeat harmless "+id,g.underroot_interact() and g.deep_progress.snapshot()==snapshot)
		g.hud.close_menus()
	check("ten recorded",g.deep_progress.observations.size()==10 and g.deep_progress.consistent())
	g.underroot_sync_companion_views()
	var region_root:Node3D=g.world.region_stream.live[Field.REGION].root
	var sightings:Node=region_root.get_node_or_null("SurveyChorlings")
	check("both original companion sightings",is_instance_valid(sightings) and sightings.get_child_count()==2 and sightings.has_node("Gleamcoil") and sightings.has_node("Wayroot"))
	g.underroot_sync_companion_views()
	check("no duplicate sightings",region_root.get_node_or_null("SurveyChorlings")==sightings)
	check("no collision bodies in sightings",is_instance_valid(sightings) and sightings.find_children("*","CollisionObject3D",true,false).is_empty())
	check("no shared entitlement",g.flags.bag==normal.bag and g.flags.gear==normal.gear and g.flags.coins==normal.coins and g.player.xp==xp)
	g.hud.windows.open("journal","",1)
	await process_frame
	var labels:Array=g.hud.windows.find_children("*","Label",true,false).map(func(n):return n.text)
	check("journal counts actual",labels.any(func(s):return s.contains("Lumenwater survey 6/6 | Hidden notes 4/4")))
	g.hud.close_menus()
	var snapshot:Dictionary=g.deep_progress.snapshot()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=centre+Vector3(-6,0,3)
			g.world._follow(1.0)
			for i in 20:await process_frame
			await RenderingServer.frame_post_draw
			check("actual field capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
	await go("underroot_refuge")
	await go("underroot_landing")
	g.player.global_position=R.port("underroot_landing","west")
	check("return mainland",g.underroot_route("lebellia"))
	check("save",g.save_game())
	check("reload",g.load_game())
	check("ten notes durable",g.deep_progress.snapshot()==snapshot and g.deep_progress.observations.size()==10)
	print("FIELD_EXPLORATION %d checks, %d failures" % [checks,failures])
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
