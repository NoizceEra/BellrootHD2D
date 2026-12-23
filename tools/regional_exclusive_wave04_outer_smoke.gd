extends SceneTree

const Main := preload("res://main.tscn")
const Profiles := preload("res://scripts/region_exclusive_wave04_outer.gd")
const Lebellia := preload("res://scripts/lebellia.gd")
const Plains := preload("res://scripts/underroot/great_plains_story.gd")
const Routes := preload("res://scripts/underroot/routes.gd")
const Deep := preload("res://scripts/underroot/deep_catalog.gd")
const Wave3 := preload("res://scripts/region_exclusive_wave03_outer.gd")
const Prior := preload("res://scripts/region_exclusive_outer.gd")
const Traffic := preload("res://scripts/lebellia_civic_life.gd")
var game:Node
var failures:=0
var checks:=0

func _initialize()->void:
	call_deferred("_run")

func check(label:String,pass_condition:bool)->void:
	checks+=1
	if not pass_condition:failures+=1
	print(("PASS " if pass_condition else "FAIL ")+label)

func walk(destination:Vector3,radius:float=.4)->bool:
	for i in 900:
		var delta:Vector3=destination-game.player.global_position
		if Vector2(delta.x,delta.z).length()<=radius:
			game.player.forced_input=Vector2.ZERO
			return true
		game.player.forced_input=Vector2(delta.x,delta.z).normalized()
		await physics_frame
	game.player.forced_input=Vector2.ZERO
	return false

func pocket(id:String,stream:String)->void:
	var profile:Dictionary=Profiles.PROFILES[id]
	check(id+" scene streamed",game.world.region_stream.live.has(stream))
	var start:Vector3=profile.start
	var home:Vector3=profile.home
	check(id+" honest zone at start and home",game.zone_at(start)==profile.zone and game.zone_at(home)==profile.zone)
	check(id+" safe start outside hard engagement radius",start.distance_to(home)>profile.aggro+1.0)
	game.dungeon._move(start)
	await physics_frame
	check(id+" grounded at start",absf(game.player.global_position.y)<.4)
	check(id+" normal movement enters pocket",await walk(home,.55))
	# These clearances are measured in the live player collision path.
	check(id+" normal movement steps across warning to first flank",await walk(home+Vector3(0,0,2.0)))
	check(id+" normal movement steps across warning to opposite flank",await walk(home+Vector3(0,0,-2.0)))
	check(id+" normal movement exits pocket",await walk(start))

func _run()->void:
	var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():quit(2);return
	if FileAccess.file_exists(folder.path_join("underroot-wave03.json")):quit(2);return
	var scene:=Main.instantiate()
	root.add_child(scene)
	await process_frame
	game=scene.game
	game.save_path=folder.path_join("underroot-wave03.json")
	game.new_game("bow")
	game.started=true
	game.hud.close_menus()
	if scene.arrival.locked():scene.arrival.finish()
	scene.arrival.story_available=false
	game.dungeon._move(Lebellia.GATE)
	await physics_frame
	check("actual Wayfarer Gate leads to Lebellia",Lebellia.interact(game))
	await physics_frame
	check("actually arrives at gate",game.player.global_position.distance_to(Lebellia.ARRIVAL)<1.0)
	var capital:Dictionary=Profiles.PROFILES.hedge_herald
	var home:Vector3=capital.home
	for npc in Lebellia.layout().npcs:
		check("bounded shot excludes Lebellia service "+str(npc.id),home.distance_to(Lebellia.at(npc.x,npc.z))>capital.aggro+capital.radius+3.25)
	for route:Array in Traffic.ROUTES:
		var a:=Lebellia.at(float(route[6]),float(route[7]))
		var b:=Lebellia.at(float(route[8]),float(route[9]))
		check("bounded shot excludes civic route "+str(route[0]),home.distance_to(Geometry3D.get_closest_point_to_segment(home,a,b))>capital.aggro+capital.radius)
	check("Herald does not share Spoutling pocket",capital.home.distance_to(Prior.PROFILES.spoutling_gargoyle.home)>capital.aggro+capital.radius+12.0)
	check("Herald does not share Marchbox pocket",capital.home.distance_to(Wave3.PROFILES.marchbox.home)>capital.aggro+capital.radius+12.0)
	await pocket("hedge_herald","lebellia")
	game.flags.quests["m24_lantern"]={"n":1,"done":true}
	game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=Lebellia.npc("watch")
	game.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
	await physics_frame
	game.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("accept actual charter at Watch Desk",game.accept_underroot_charter())
	check("enter real Lower Survey Landing",game.underroot_route("underroot_landing"))
	var chain := ["underroot_landing","underroot_refuge","underroot_hushbell","underroot_accord"]
	for i in range(1,chain.size()):
		game.dungeon._move(Routes.gate(chain[i-1],true))
		await physics_frame
		check("real east port leads to "+chain[i],game.underroot_route(chain[i]))
		await physics_frame
	var borewyrm:Dictionary=Profiles.PROFILES.veinlight_borewyrm
	var accord:Vector3=Routes.CENTERS.underroot_accord
	for point in Deep.SITES.underroot_accord.values():
		check("Borewyrm excludes story landmark "+point.name,borewyrm.home.distance_to(accord+point.at)>borewyrm.aggro+borewyrm.radius+1.8)
	for side in Routes.LINKS.underroot_accord:
		check("Borewyrm excludes route gate "+side,borewyrm.home.distance_to(Routes.port("underroot_accord",side))>maxf(borewyrm.aggro,borewyrm.radius)+1.8)
	check("Borewyrm excludes mandatory east-west crossing",borewyrm.home.z-borewyrm.radius>accord.z+1.85)
	check("Borewyrm stays away from earlier Brass Archive and Lumenwater encounters",borewyrm.home.distance_to(Wave3.PROFILES.fossilfern_titan.home)>50.0 and borewyrm.home.distance_to(Routes.CENTERS.underroot_lumenwater+Vector3(14,0,-10))>50.0)
	await pocket("veinlight_borewyrm","underroot_accord")
	game.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	game.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	check("existing eligibility accepted",game.plains_allowed())
	game.dungeon._move(Plains.VAULT_EXIT)
	await physics_frame
	check("actual Lantern Vault exit leads to Great Plains",game.plains_travel(true))
	await physics_frame
	check("actually arrives on west road",game.player.global_position.distance_to(Plains.ARRIVAL)<1.0)
	var outer:Dictionary=Profiles.PROFILES.prairie_dustcloak
	for site_id in Plains.ORDER:
		var site:Vector3=Plains.CENTER+Plains.SITES[site_id]
		check("bounded strip avoids canonical site "+str(site_id),outer.home.distance_to(site)>outer.aggro+outer.radius+Plains.SITE_RADIUS)
	for actor in [Vector3(-28,0,-14),Vector3(20,0,-14),Vector3(-32,0,9),Vector3(20,0,16),Vector3(9,0,-18),Vector3(34,0,14)]:
		check("bounded strip avoids cosmetic settler "+str(actor),outer.home.distance_to(Plains.CENTER+actor)>outer.aggro+outer.radius)
	check("bounded strip cannot reach road",outer.home.z-outer.aggro-outer.radius>Plains.CENTER.z+7.1)
	check("Dustcloak does not share Rushclaw pocket",outer.home.distance_to(Prior.PROFILES.rushclaw_grazer.home)>outer.aggro+outer.radius+12.0)
	check("Dustcloak does not share Thistlebeard pocket",outer.home.distance_to(Wave3.PROFILES.thistlebeard_bison.home)>outer.aggro+outer.radius+12.0)
	await pocket("prairie_dustcloak",Plains.ID)
	print("WAVE04_OUTER_PLACEMENTS: %d checks, %d failures" % [checks,failures])
	game.sfx.music_on=false
	scene.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
