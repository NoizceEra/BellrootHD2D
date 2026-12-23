extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const L=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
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
	var pos:=R.arrival(source,target)
	check("outbound "+source+" "+target,pos.is_finite())
	if not pos.is_finite():return
	g.player.global_position=pos
	check("travel "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
	check("reciprocal "+target,R.next_at(g.player.global_position)==source)
	check("stream "+target,g.world.region_stream.current==target and g.world.region_stream.live.has(target))
	check("unload "+source,not g.world.region_stream.live.has(source))
func visit(region:String,site:String)->void:
	g.player.global_position=R.CENTERS[region]+C.SITES[region][site].at
	check("interact "+site,g.underroot_interact())
	g.hud.close_menus()
func cleanup(main:Node)->void:
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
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
	check("name and expansion",U.NAME=="UNAA-XII" and U.FULL=="Universal Navigational Adventure Assistant")
	check("initial valid",U.valid(U.initial()))
	for malformed in [{},{"schema":2,"records":["boot"]},{"schema":true,"records":["boot"]},{"schema":1,"records":["boot","boot"]},{"schema":1,"records":["boot","unknown"]},{"schema":1,"records":["accord_ledger"]},{"schema":1,"records":["boot"],"reward":999},{"schema":1,"records":true},{"schema":1,"records":[true]},{"schema":1,"records":["boot",{}]}]:
		check("reject malformed "+str(malformed),not U.valid(malformed))
	check("unknown record denied",U.add(U.initial(),"alien").is_empty())
	check("duplicate record denied",U.add(U.initial(),"boot").is_empty())
	check("invalid arrival",not R.arrival("unknown","underroot_accord").is_finite())
	for from in R.IDS:
		for to in R.IDS:
			var next:=R.hop(from,to,true)
			if from==to:check("same region",next=="")
			else:check("valid first hop",next!="" and next in R.LINKS[from].values())
	check("locked annex",R.hop("underroot_refuge","underroot_annex",false)=="")
	check("sealed external",R.hop("underroot_archive","cloudgrove",true)=="")
	check("short path",R.hop("underroot_refuge","underroot_archive",true)=="underroot_lumenwater")
	check("unknown source",R.hop("unknown","underroot_archive",true)=="")
	if not R.enabled():
		check("default denied",not g.unaa_awake() and not g.unaa_record("boot") and not g.unaa_interact_machine())
		check("annex unregistered",not g.world.region_stream.registry.entries.has("underroot_annex"))
		print("UNAA_DEFAULT %d checks, %d failures" % [checks,failures])
		await cleanup(main);quit(0 if failures==0 else 1);return
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("landing",g.underroot_route(R.IDS[0]))
	await physics_frame
	await go("underroot_refuge")
	var q:Array=g.quest_info()
	check("real cross-map gate target",q[2]==R.port("underroot_refuge","east"))
	await go("underroot_lumenwater")
	await go("underroot_archive")
	var group:Node=g.world.region_stream.live["underroot_archive"].root
	var robot:AnimatedSprite3D=group.find_children("UNAA_XII","AnimatedSprite3D",true,false)[0]
	check("dormant original art",not robot.is_playing() and robot.sprite_frames.get_frame_count("awake")==4)
	g.player.global_position=R.port("underroot_archive","east")
	check("locked annex actual travel",not g.underroot_route("underroot_annex"))
	visit("underroot_archive","machine")
	check("early activation denied",not g.unaa_awake())
	await go("underroot_accord")
	var before:Dictionary=g.flags.duplicate(true)
	var xp:int=g.player.xp
	visit("underroot_accord","marl")
	visit("underroot_accord","rook")
	await go("underroot_hushbell")
	await go("underroot_refuge")
	await go("underroot_lumenwater")
	visit("underroot_lumenwater","spring")
	await go("underroot_archive")
	visit("underroot_archive","salvage")
	await go("underroot_accord")
	visit("underroot_accord","forge")
	await go("underroot_archive")
	visit("underroot_archive","machine")
	await go("underroot_accord")
	visit("underroot_accord","marl")
	check("original six beats",g.deep_progress.done.size()==6)
	if "--craft-key" in OS.get_cmdline_user_args():
		g.player.global_position=R.CENTERS.underroot_accord+C.SITES.underroot_accord.forge.at
		check("craft repair key",g.underroot_craft("repair_key"))
	else:
		visit("underroot_accord","rook")
		check("spare repair key",g.deep_progress.bag.get("repair_key",0)==1)
		visit("underroot_accord","rook")
		check("spare not duplicated",g.deep_progress.bag.repair_key==1)
	await go("underroot_archive")
	visit("underroot_archive","machine")
	check("awake and boot stored",g.unaa_awake() and g.flags.underroot_unaa.records==["boot"])
	check("key consumed",not g.deep_progress.bag.has("repair_key"))
	group=g.world.region_stream.live["underroot_archive"].root
	robot=group.find_children("UNAA_XII","AnimatedSprite3D",true,false)[0]
	check("awake animation",robot.is_playing() and robot.modulate==Color.WHITE)
	check("remote record denied",not g.unaa_record("accord_ledger"))
	g.player.global_position=R.CENTERS.underroot_archive+C.SITES.underroot_archive.machine.at
	check("archive interaction",g.underroot_interact() and g.hud.windows.mode=="unaa_archive")
	check("archive rendered",g.hud.windows.find_children("*","Label",true,false).any(func(n):return "Records preserved" in n.text))
	check("full map actual menu",not g.hud.bigmap.visible)
	g.hud.open_menu("map")
	check("Underroot map opened",g.hud.bigmap.visible and g.hud.atlas_note.text=="Underroot survey chart")
	g.hud._show_map(false)
	g.hud.close_menus()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=R.CENTERS.underroot_archive+Vector3(0,0,-.7)
			g.world._follow(1.0)
			for i in 20:await process_frame
			await RenderingServer.frame_post_draw
			check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
			g.hud.open_menu("map")
			for i in 4:await process_frame
			await RenderingServer.frame_post_draw
			check("map capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture=").replace(".png","-map.png"))==OK)
			print("UNAA_CAPTURE %d checks, %d failures" % [checks,failures])
			await cleanup(main);quit(0 if failures==0 else 1);return
	await go("underroot_annex")
	visit("underroot_annex","index")
	check("annex record", "annex_index" in g.flags.underroot_unaa.records)
	check("repeat denied",not g.unaa_record("annex_index"))
	await go("underroot_archive")
	await go("underroot_accord")
	visit("underroot_accord","rook")
	await go("underroot_hushbell")
	g.player.global_position=R.CENTERS.underroot_hushbell+H.KEEPERS.keeper.at
	check("keeper interaction",g.underroot_interact())
	g.hud.close_menus()
	check("four records",g.flags.underroot_unaa.records.size()==4)
	check("no permanent economy",g.flags.bag==before.bag and g.flags.gear==before.gear and g.flags.coins==before.coins and g.player.xp==xp)
	var saved:=Store.read(g.save_path)
	check("archive committed",saved.flags.underroot_unaa.records.size()==4)
	check("safe checkpoint",saved.pos==[L.RETURN.x,L.RETURN.z])
	var invalid:Dictionary=saved.duplicate(true)
	invalid.flags.underroot_unaa.records.append("bogus")
	check("invalid save denied",not Store.valid(invalid))
	check("reload",g.load_game())
	check("preserved archive",g.unaa_awake() and g.flags.underroot_unaa.records.size()==4)
	check("no temporary bag or quest persistence",g.deep_progress.bag.is_empty() and g.deep_progress.done.is_empty())
	g.shared_presence.connecting=true
	check("shared access denied",not g.unaa_archive_allowed() and not g.unaa_awake())
	g.shared_presence.connecting=false
	print("UNAA_INTEGRATION %d checks, %d failures" % [checks,failures])
	await cleanup(main);quit(0 if failures==0 else 1)
