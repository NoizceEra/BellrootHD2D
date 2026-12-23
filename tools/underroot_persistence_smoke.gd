extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const P=preload("res://scripts/underroot/deep_progress.gd")
const L=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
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
func visit(region:String,site:String)->void:
	g.player.global_position=R.CENTERS[region]+C.SITES[region][site].at
	check("interaction "+site,g.underroot_interact())
	g.hud.close_menus()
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
	var blank:=P.new()
	check("blank replay",P.replay(blank.snapshot())!=null)
	for bad in [{},{"schema":true,"events":[],"equipped":{}},{"schema":1,"events":[["craft","rootglass_sabre"]],"equipped":{}},{"schema":1,"events":[["defeat","unknown"]],"equipped":{}},{"schema":1,"events":[["spare"]],"equipped":{}},{"schema":1,"events":[["consume"]],"equipped":{}},{"schema":1,"events":[["visit","underroot_accord","rook"]],"equipped":{}},{"schema":1,"events":[["defeat","bonewatch"],["defeat","bonewatch"]],"equipped":{}},{"schema":1,"events":[],"equipped":{"weapon":"rootglass_sabre"}},{"schema":1,"events":[["visit",{},"spring"]],"equipped":{}},{"schema":1,"events":[],"equipped":{},"bag":{"coins":100}}]:
		check("invalid journal rejected",P.replay(bad)==null)
	var oversized:Array=[]
	oversized.resize(65)
	check("bounded event count",P.replay({"schema":1,"events":oversized,"equipped":{}})==null)
	if R.enabled():
		g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("charter",g.accept_underroot_charter())
		check("persistence opt-in",g.underroot_persistence_enabled())
		check("landing",g.underroot_route(R.IDS[0]))
		await go("underroot_refuge")
		await go("underroot_hushbell")
		await go("underroot_accord")
		visit("underroot_accord","marl")
		visit("underroot_accord","rook")
		await go("underroot_archive")
		visit("underroot_archive","salvage")
		await go("underroot_lumenwater")
		visit("underroot_lumenwater","spring")
		await go("underroot_refuge")
		await go("underroot_hushbell")
		await go("underroot_accord")
		visit("underroot_accord","forge")
		await go("underroot_archive")
		visit("underroot_archive","machine")
		await go("underroot_accord")
		visit("underroot_accord","marl")
		visit("underroot_accord","rook")
		check("six beats",g.deep_progress.done.size()==6)
		check("spare key owned",g.deep_progress.bag.get("repair_key",0)==1)
		g.player.global_position=R.CENTERS.underroot_accord+C.SITES.underroot_accord.forge.at
		var normal:Dictionary=g.flags.duplicate(true)
		check("craft staff",g.underroot_craft("siltbound_staff"))
		check("equip staff",g.underroot_equip("siltbound_staff"))
		check("replayed conservation",g.deep_progress.consistent())
		check("actual workbench",g.underroot_interact() and g.hud.windows.mode=="underroot_workbench")
		var button:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Preserve expedition checkpoint":button=n
		check("checkpoint button",is_instance_valid(button))
		if is_instance_valid(button):button.pressed.emit()
		g.hud.close_menus()
		var saved:=Store.read(g.save_path)
		check("checkpoint contains journal",saved.flags.has("underroot_expedition"))
		check("safe mainland checkpoint",saved.pos==[L.RETURN.x,L.RETURN.z])
		var recorded:Dictionary=g.deep_progress.snapshot()
		var previous:=FileAccess.get_file_as_string(g.save_path)
		g.deep_progress.bag.rootglass=999
		check("unlogged resource injection rejected",not g.save_game())
		check("previous save preserved",FileAccess.get_file_as_string(g.save_path)==previous)
		g.deep_progress=P.replay(recorded)
		await go("underroot_archive")
		g.player.global_position=R.CENTERS.underroot_archive+C.SITES.underroot_archive.machine.at
		var blocked:String=g.save_path+".tmp"
		check("inject write fault",DirAccess.make_dir_absolute(blocked)==OK)
		check("awakening attempted",g.underroot_interact())
		check("failed awakening rolled back",not g.unaa_awake() and g.deep_progress.snapshot()==recorded and g.deep_progress.bag.get("repair_key",0)==1)
		check("previous file intact",FileAccess.get_file_as_string(g.save_path)==previous)
		DirAccess.remove_absolute(blocked)
		g.hud.close_menus()
		visit("underroot_archive","machine")
		check("atomic awakening",g.unaa_awake() and g.deep_progress.key_used and not g.deep_progress.bag.has("repair_key"))
		saved=Store.read(g.save_path)
		check("boot and consumed key committed",saved.flags.underroot_unaa.records==["boot"] and P.replay(saved.flags.underroot_expedition).key_used)
		var final:Dictionary=g.deep_progress.snapshot()
		check("load actual save",g.load_game())
		check("journal restored",g.deep_progress.snapshot()==final and g.deep_progress.consistent())
		check("quest and gear restored",g.deep_progress.done.size()==6 and g.deep_progress.equipped.weapon=="siltbound_staff")
		check("mainland inactive",not g.underroot_gear_active())
		check("normal economy unchanged",g.flags.bag==normal.bag and g.flags.gear==normal.gear and g.flags.coins==normal.coins)
		g.dungeon._move(L.at(float(desk.x),float(desk.z)))
		await physics_frame
		check("reentry",g.underroot_route(R.IDS[0]))
		check("no farming reset",g.deep_progress.snapshot()==final and g.deep_progress.collected.has("spring"))
		g.shared_presence.connecting=true
		check("shared disabled",not g.underroot_persistence_enabled() and not g.underroot_gear_active())
		g.shared_presence.connecting=false
		var tampered:Dictionary=saved.duplicate(true)
		tampered.flags.underroot_expedition.events.append(["visit","underroot_lumenwater","spring"])
		check("duplicate collection invalid save",not Store.valid(tampered))
		tampered=saved.duplicate(true)
		tampered.flags.erase("underroot_charter")
		check("charter required",not Store.valid(tampered))
	else:
		check("default disabled",not g.underroot_persistence_enabled() and not g.underroot_checkpoint())
	print("PERSISTENCE_INTEGRATION %d checks, %d failures" % [checks,failures])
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
