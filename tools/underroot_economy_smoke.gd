extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const P=preload("res://scripts/underroot/deep_progress.gd")
const F=preload("res://scripts/underroot/field_notes.gd")
const L=preload("res://scripts/lebellia.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Hollow=preload("res://scripts/underroot/hushbell.gd")
const Act=preload("res://scripts/underroot/next_act.gd")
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
	check("route "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
func visit(region:String,site:String)->void:
	g.player.global_position=R.CENTERS[region]+C.SITES[region][site].at
	check("interact "+site,g.underroot_interact())
	g.hud.close_menus()
func _run()->void:
	# This suite exercises ledger progression, not combat. Combat is separately certified.
	if "--qa-underroot-deep-combat" in OS.get_cmdline_user_args():
		push_error("Run economy smoke without deep combat; use actual combat suites separately")
		quit(2)
		return
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not R.enabled():quit(2);return
	var blank:=P.new()
	for id in P.CARE:
		check("unearned stewardship denied "+id,not blank.steward(id))
		check("unearned replay denied "+id,P.replay({"schema":1,"events":[["steward",id]],"equipped":{}})==null)
	# Old event-only snapshots keep their original resource yields.
	var old:Dictionary={"schema":1,"events":[["visit","underroot_lumenwater","spring"],["visit","underroot_archive","salvage"]],"equipped":{}}
	var prev:=P.replay(old)
	check("old save compatible",prev!=null and prev.bag=={"reed_fibre":3,"lantern_resin":2,"silt_pearl":2,"rootglass":2,"brass_fragment":3,"spring_coil":2})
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
	await go("underroot_hushbell")
	await go("underroot_accord")
	visit("underroot_accord","marl")
	visit("underroot_accord","rook")
	await go("underroot_archive")
	visit("underroot_archive","salvage")
	await go(F.REGION)
	visit(F.REGION,"spring")
	for id in ["root_span","fungal_bank","reed_notch","weathered_mark","waterline"]:
		g.player.global_position=R.CENTERS[F.REGION]+F.RECORDS[id].at
		check("observe "+id,g.underroot_interact() and g.deep_progress.observations.has(id))
		g.hud.close_menus()
	await go("underroot_refuge")
	check("remote care denied",not g.underroot_steward("trail_check"))
	await go("underroot_hushbell")
	await go("underroot_accord")
	visit("underroot_accord","forge")
	check("profession starts",g.deep_progress.profession_count()==1 and g.deep_progress.profession_title()=="Field maker")
	await go("underroot_archive")
	visit("underroot_archive","machine")
	await go("underroot_accord")
	visit("underroot_accord","marl")
	visit("underroot_accord","rook")
	check("six main survey beats",g.deep_progress.done.size()==6 and g.deep_progress.stewardship.is_empty())
	var before_optional:Dictionary=g.deep_progress.snapshot()
	var normal:Dictionary=g.flags.duplicate(true)
	var xp:int=g.player.xp
	await go("underroot_hushbell")
	await go("underroot_refuge")
	var centre:Vector3=R.CENTERS.underroot_refuge
	for id in P.CARE:
		var spec:Dictionary=P.CARE[id]
		g.player.global_position=centre+Life.position_for(spec.resident,g.refuge_shift,g.refuge_shift_timer)
		check("eligible "+id,g.underroot_steward_allowed(id))
		var prior:Dictionary=g.deep_progress.snapshot()
		var balance:Dictionary=g.deep_progress.bag.duplicate()
		if id=="lamp_care":
			var bytes:=FileAccess.get_file_as_string(g.save_path)
			check("fault setup",DirAccess.make_dir_absolute(g.save_path+".tmp")==OK)
			check("failed save rolls back",not g.underroot_steward(id) and g.deep_progress.snapshot()==prior)
			check("checkpoint unchanged",FileAccess.get_file_as_string(g.save_path)==bytes)
			check("remove fault",DirAccess.remove_absolute(g.save_path+".tmp")==OK)
		g.hud.windows.open("journal","",3)
		var button:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Complete "+spec.name:button=n
		check("real care button "+id,is_instance_valid(button) and not button.disabled)
		if is_instance_valid(button):button.pressed.emit()
		check("care completed "+id,g.deep_progress.stewardship.has(id))
		check("one time "+id,not g.underroot_steward(id))
		if spec.has("cost"):check("donation conserved "+id,g.deep_progress.bag[spec.cost]==balance[spec.cost]-1)
		if spec.has("give"):check("supply conserved "+id,g.deep_progress.bag[spec.give]==int(balance.get(spec.give,0))+1)
		g.hud.close_menus()
	check("all optional activities",g.deep_progress.stewardship.size()==6 and g.deep_progress.consistent())
	# Audit individual recipe viability, not simultaneous ownership; use synthetic
	# once-only kill events on a cloned ledger, never grant actual player loot.
	var clone:=P.replay(g.deep_progress.snapshot())
	for foe in C.FOES:check("simulated defeat "+foe,clone.record_defeat(foe))
	for id in C.RECIPES:
		if id in ["accord_lantern","repair_key"]:continue
		# Rootglass Sabre is attainable before optional donations; the game
		# intentionally does not promise every recipe after every spend.
		var copy:=P.replay(before_optional if id=="rootglass_sabre" else clone.snapshot())
		check("attainable recipe "+id,copy.can_craft(id))
		var before:Dictionary=copy.bag.duplicate()
		check("recipe "+id,copy.craft(id) and not copy.craft(id))
		for mat in C.RECIPES[id]:check("exact debit "+id+" "+mat,copy.bag[mat]==before[mat]-C.RECIPES[id][mat])
		check("replay "+id,copy.consistent())
	# Verify a viable multi-recipe profession route, not just single craft affordability.
	var artisan:=P.replay(clone.snapshot())
	for id in ["siltbound_staff","memory_charm","brassward_helm","silt_salve"]:
		check("profession route "+id,artisan.craft(id))
	check("five unique crafts",artisan.profession_count()==5 and artisan.profession_title()=="Survey artisan" and artisan.consistent())
	check("eight materials",C.ITEMS.values().filter(func(x):return x.kind=="material").size()==8)
	check("thirteen recipes",C.RECIPES.size()==13)
	# Actual existing awakening and archive route; no mandatory care gate.
	await go("underroot_hushbell")
	await go("underroot_accord")
	await go("underroot_archive")
	visit("underroot_archive","machine")
	check("seventh beat",g.unaa_awake() and g.deep_progress.main_beats(true,false)==7)
	await go("underroot_accord")
	visit("underroot_accord","rook")
	await go("underroot_hushbell")
	g.player.global_position=R.CENTERS.underroot_hushbell+Hollow.KEEPERS.keeper.at
	check("memorial record",g.underroot_interact() and g.flags.underroot_unaa.records.has("memorial_register"))
	g.hud.close_menus()
	await go("underroot_accord")
	await go("underroot_archive")
	await go("underroot_annex")
	visit("underroot_annex","index")
	check("vault ready",g.vault_ready())
	await go(Act.REGION)
	for step in ["listen","relay","custodian"]:
		g.player.global_position=R.CENTERS[Act.REGION]+Act.SITES[step]
		check("vault step "+step,g.underroot_interact())
		g.hud.close_menus()
	g.player.global_position=R.CENTERS[Act.REGION]+Act.SITES.custodian
	check("preserve choice",g.vault_advance("preserve"))
	g.hud.close_menus()
	check("eight beats",g.deep_progress.main_beats(g.unaa_awake(),g.vault_stage()==4)==8)
	check("normal economy unaffected",g.flags.bag==normal.bag and g.flags.coins==normal.coins and g.flags.gear==normal.gear and g.player.xp==xp)
	var snapshot:Dictionary=g.deep_progress.snapshot()
	check("save",g.save_game())
	check("reload",g.load_game())
	check("persistent care",g.deep_progress.snapshot()==snapshot and g.deep_progress.stewardship.size()==6)
	check("persistent main beats",g.deep_progress.main_beats(g.unaa_awake(),g.vault_stage()==4)==8)
	print("PROGRESSION_ECONOMY %d checks, %d failures" % [checks,failures])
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
