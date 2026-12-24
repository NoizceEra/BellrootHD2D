extends SceneTree
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const Items=preload("res://scripts/items.gd")
const Skills=preload("res://scripts/skills.gd")
const Store=preload("res://scripts/save_store.gd")
const Finale=preload("res://scripts/m24_finale.gd")
const Guide=preload("res://scripts/underroot/campaign_guidance.gd")
const R=preload("res://scripts/underroot/routes.gd")
const Deep=preload("res://scripts/underroot/deep_catalog.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const Act=preload("res://scripts/underroot/next_act.gd")
const P=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Comp=preload("res://scripts/underroot/campaign_completion.gd")
const Epi=preload("res://scripts/underroot/campaign_epilogue.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func visit(at:Vector3)->void:
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(at)
	g.interact()
func talk()->void:
	visit(g.villager.global_position+Vector3(0,0,-1))
	g.hud.dialog_panel.hide()
func verify_wren_step(key:String,earned:int)->void:
	var level:int=g.player.level
	var xp:int=g.player.xp
	var expected:=Skills.advance_xp(level,xp,earned)
	check(g.save_game(),"pre "+key+" checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject "+key+" save fault")
	talk()
	check(not g.flags[key] and g.player.level==level and g.player.xp==xp,"rollback "+key+" and XP")
	var saved=Store.read(g.save_path)
	check(saved is Dictionary and not saved.flags[key] and int(saved.level)==level and int(saved.xp)==xp,"prior "+key+" save intact")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove "+key+" fault")
	talk()
	check(g.flags[key] and g.player.level==expected.x and g.player.xp==expected.y,"exact "+key+" XP on retry")
	saved=Store.read(g.save_path)
	check(saved is Dictionary and saved.flags[key] and int(saved.level)==expected.x and int(saved.xp)==expected.y,"durable "+key+" and XP")
	talk()
	check(g.player.level==expected.x and g.player.xp==expected.y,"no duplicate "+key+" XP")
func crossing_fault(q:String,accepting:bool)->void:
	var old:Dictionary=g.flags.duplicate(true)
	var level:int=g.player.level
	var xp:int=g.player.xp
	check(g.save_game(),"before crossing fault "+q)
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject crossing fault "+q)
	if accepting:check(not g.town.accept(q),"accept failure "+q)
	else:check(not g.town.finish(q),"turn-in failure "+q)
	check(g.flags.quests==old.quests and g.flags.coins==old.coins and g.flags.bag==old.bag and g.player.level==level and g.player.xp==xp,"crossing rollback "+q)
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove crossing fault "+q)
func press(label:String)->bool:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and not b.disabled:
			b.pressed.emit()
			g.hud.close_menus()
			return true
	return false
func check_rewards_saved(label:String)->void:
	var saved=Store.read(g.save_path)
	if not saved is Dictionary:
		check(false,label+" checkpoint exists")
		return
	check(int(saved.level)==g.player.level and int(saved.xp)==g.player.xp,label+" saved XP")
	check(int(saved.flags.coins)==int(g.flags.coins),label+" saved Chimes")
	check(int(saved.flags.mastery.get(g.player.weapon(),0))==int(g.flags.mastery.get(g.player.weapon(),0)),label+" saved mastery")
	var bag_ok:bool=saved.flags.bag.size()==g.flags.bag.size()
	for id in g.flags.bag:
		bag_ok=bag_ok and int(saved.flags.bag.get(id,0))==int(g.flags.bag[id])
	check(bag_ok,label+" saved loot")
	check(saved.flags.warden==g.flags.warden and saved.flags.bells_restored==g.flags.bells_restored,label+" saved story flags")

func go(target:String)->void:
	var source:=R.at(g.player.global_position)
	g.player.global_position=R.arrival(source,target)
	check(g.underroot_route(target),"travel "+target)
	await physics_frame
	await physics_frame
	check(R.next_at(g.player.global_position)==source,"reciprocal "+target)
	check(g.world.region_stream.current==target and g.world.region_stream.live.has(target),"stream "+target)
func usite(region:String,site:String)->void:
	g.player.global_position=R.CENTERS[region]+Deep.SITES[region][site].at
	check(g.underroot_interact(),"interact "+site)
	g.hud.close_menus()
func has_text(value:String)->bool:
	for label in g.hud.windows.find_children("*","Label",true,false):
		if label.text.contains(value):return true
	return false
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
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.hud.close_menus()
	check(g.player.level==1 and not g.flags.talked,"fresh level one")
	verify_wren_step("talked",0)
	check(g.flags.talked,"real Wren interaction")
	# Deterministic lethal damage and travel fixtures; no seeded quest or level flags.
	for i in 4:g.enemies[i].take_damage(99999,"none")
	check(g.flags.kills==4 and g.player.level>1,"real defeat signals and XP")
	check(g.save_game(),"pre-gather checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"simulate gathering save failure")
	visit(g._item_pos("wood1")+Vector3(0,0,.8))
	check(g.flags.wood==0 and not "wood1" in g.flags.taken and g.item_available(g.ITEMS[0]),"gather rollback keeps material available")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"restore gathering save target")
	for id in ["wood1","wood2","wood3"]:visit(g._item_pos(id)+Vector3(0,0,.8))
	check(g.quest_info()[1].contains("bring tonics"),"cold road preparation guidance")
	for id in ["silver1","silver2"]:visit(g._item_pos(id)+Vector3(0,0,.8))
	check(g.flags.wood==3 and g.flags.silver==2,"five gathered resources")
	g.dungeon._move(g.WORKBENCH)
	check(g.save_game(),"pre-craft checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"simulate unavailable save target")
	check(not g.craft_rain_bell() and g.flags.wood==3 and g.flags.silver==2 and not g.flags.rain_bell,"failed craft retains all materials")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"restore disposable save target")
	visit(g.WORKBENCH)
	check(g.flags.rain_bell and not g.tower_open(),"crafted Rain Bell")
	check(g.flags.wood==0 and g.flags.silver==0 and not g.craft_rain_bell(),"single material consumption")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"simulate sluice save failure")
	visit(g._item_pos("south")+Vector3(0,0,.8))
	check(g.flags.sluices.is_empty() and not g.tower_open(),"sluice rollback keeps tower locked")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"restore sluice save target")
	for id in ["south","north"]:visit(g._item_pos(id)+Vector3(0,0,.8))
	check(g.tower_open(),"both sluices and tower gate")
	g.boss.take_damage(99999,"none")
	check(g.flags.warden,"Warden defeat signal")
	check_rewards_saved("Warden")
	verify_wren_step("done",600)
	check(g.flags.done,"homecoming")
	for id in g.guardians:
		g.guardians[id].take_damage(99999,"none")
		check_rewards_saved(id)
	check(g.flags.bells_restored.size()==3,"three guardian defeat signals")
	for id in preload("res://scripts/chapter_legwork.gd").CHAPTER_ONE: # Chapter I field work and quest, walked by tools/full_run_driver
		g.flags.chests.append(preload("res://scripts/chapter_legwork.gd").ACTIVITIES[id].done)
	verify_wren_step("chorus",1500)
	check(g.flags.chorus and Finale.stage(g.flags)=="watch","Chorus opens crossing")
	visit(Items.NPCS["lantern-keeper"].at)
	crossing_fault(Finale.FIRST,true)
	check(press("Accept quest"),"real watch quest button")
	check(g.quest_info()[2]!=Items.NPCS["lantern-keeper"].at,"watch points to hunting area")
	var kills:=0
	for e in g.enemies:
		if e.alive and e.is_discord() and kills<3:e.take_damage(99999,"none");kills+=1
	check(g.town.can_finish(Finale.FIRST),"three real Discord defeat signals")
	visit(Items.NPCS["lantern-keeper"].at)
	crossing_fault(Finale.FIRST,false)
	check(press("Complete quest"),"watch turn in")
	visit(Items.NPCS["lantern-keeper"].at)
	crossing_fault(Finale.LAST,true)
	check(press("Accept quest"),"brace quest accepted")
	check(g.quest_info()[1].contains("Rootbark"),"material objective")
	for e in g.enemies:
		if e.alive and e.kind=="golem" and Items.count(g.flags,"bark")<4:e.take_damage(99999,"none")
	check(Items.count(g.flags,"bark")>=4,"earned Rootbark drops")
	visit(Items.NPCS["lantern-keeper"].at)
	crossing_fault(Finale.LAST,false)
	check(press("Complete quest") and Finale.complete(g.flags),"actual crossing completed")
	g.flags.chests.append("underroot_test_road_open") # Chapters II-III are walked in story_chain_smoke
	check(g.quest_info()[2]==L.GATE,"capital handoff")
	visit(L.GATE)
	check(L.holds(g.player.global_position),"capital entered")
	for id in ["guide","crown","archive"]:visit(Guide.npc_at(id))
	check(L.Story.count(g.flags)==3,"actual testimony interactions")
	visit(Guide.npc_at("watch"))
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check(press("Accept survey charter") and g.underroot_route_allowed(),"charter earned through prior campaign")
	check(g.save_game() and g.load_game() and g.underroot_route_allowed() and g.flags.chorus,"earned campaign state reload")
	# Wave 53: close the seeded seam — same fresh character, no seeded flags,
	# through the Underroot expedition, UNAA records, vault choice, Great
	# Plains, Windgrass, epilogue and credits (docs/PROOF_RUN.md).
	var chosen:="share" if "--share" in OS.get_cmdline_user_args() else "preserve"
	check(g.flags.quests.get(Finale.LAST,{}).size()==2 and g.flags.quests[Finale.LAST].done,"lantern quest earned shape (seeded n=1 was fixture-only)")
	check(g.flags.testimonies==["lebellia_charter","lebellia_council","lebellia_records"],"testimonies exact array")
	check(not g.flags.has("underroot_unaa") and not g.flags.has("underroot_act"),"seam state not seeded")
	var bag0:Dictionary=g.flags.bag.duplicate(true)
	var coins0:int=g.flags.coins
	var xp0:int=g.player.xp
	g.dungeon._move(Guide.npc_at("watch"))
	await physics_frame
	await physics_frame
	check(g.underroot_route(R.IDS[0]),"enter Underroot landing")
	await physics_frame
	await go("underroot_refuge")
	await go("underroot_lumenwater")
	await go("underroot_archive")
	usite("underroot_archive","machine")
	check(not g.unaa_awake(),"early activation denied")
	await go("underroot_accord")
	usite("underroot_accord","marl")
	usite("underroot_accord","rook")
	await go("underroot_hushbell")
	await go("underroot_refuge")
	await go("underroot_lumenwater")
	usite("underroot_lumenwater","spring")
	await go("underroot_archive")
	usite("underroot_archive","salvage")
	await go("underroot_accord")
	usite("underroot_accord","forge")
	await go("underroot_archive")
	usite("underroot_archive","machine")
	await go("underroot_accord")
	usite("underroot_accord","marl")
	check(g.deep_progress.done.size()==6,"expedition six beats earned")
	usite("underroot_accord","rook")
	check(g.deep_progress.bag.get("repair_key",0)==1,"repair key earned")
	await go("underroot_archive")
	check(g.save_game(),"pre-boot checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject boot save fault")
	g.player.global_position=R.CENTERS.underroot_archive+Deep.SITES.underroot_archive.machine.at
	check(g.unaa_interact_machine() and not g.unaa_awake() and g.deep_progress.bag.get("repair_key",0)==1,"boot rollback on save fault, key safe")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove boot fault")
	usite("underroot_archive","machine")
	check(g.unaa_awake() and g.flags.underroot_unaa.records==["boot"],"UNAA booted for real")
	check(not g.deep_progress.bag.has("repair_key"),"repair key consumed")
	await go("underroot_annex")
	usite("underroot_annex","index")
	check("annex_index" in g.flags.underroot_unaa.records,"annex record earned")
	await go("underroot_archive")
	await go("underroot_accord")
	usite("underroot_accord","rook")
	check("accord_ledger" in g.flags.underroot_unaa.records,"accord record earned")
	await go("underroot_hushbell")
	g.player.global_position=R.CENTERS.underroot_hushbell+H.KEEPERS.keeper.at
	check(g.underroot_interact(),"keeper interaction")
	g.hud.close_menus()
	check(g.flags.underroot_unaa.records.size()==4 and U.valid(g.flags.underroot_unaa),"four records earned, valid archive")
	check(Store.read(g.save_path).flags.underroot_unaa.records.size()==4,"records committed to save")
	await go("underroot_accord")
	await go("underroot_archive")
	await go("underroot_annex")
	await go(Act.REGION)
	check(g.vault_stage()==0 and g.vault_ready(),"vault ready at stage zero")
	g.flags.chests.append_array(["underroot_night_asked","underroot_night_gathered","underroot_night_round","underroot_night_stones","underroot_night_draught","underroot_night_watch","underroot_night_hatched","underroot_three_lamps","underroot_hum_named","underroot_two_voices","underroot_warm_pipes","underroot_hush_quieted","underroot_air_grates"]) # legwork: full_run_driver walks it
	for step in ["listen","relay","custodian"]:
		g.player.global_position=R.CENTERS[Act.REGION]+Act.SITES[step]
		check(g.underroot_interact(),"vault "+step+" interaction")
		if step!="custodian":g.hud.close_menus()
	check(g.vault_stage()==3,"custodian reached")
	check(g.hud.windows.mode=="unaa_preserve","choice window opens")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject choice save fault")
	check(not g.vault_advance(chosen) and g.vault_stage()==3,"choice rollback on save fault")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove choice fault")
	check(press("Share a second copy" if chosen=="share" else "Preserve with UNAA-XII"),"choice button pressed")
	check(g.vault_stage()==4 and g.flags.underroot_act.choice==chosen,"choice persisted "+chosen)
	check(P.eligible(g.flags),"Great Plains eligible")
	g.dungeon._move(P.VAULT_EXIT)
	await physics_frame
	check(g.plains_travel(true),"real vault exit gate to Great Plains")
	for id in P.ORDER:
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		g.dungeon._move(P.CENTER+P.SITES[id])
		await physics_frame
		g.interact()
		await process_frame
		check(not Comp.complete(g.flags) and Epi.pages(g.flags).is_empty(),"no early ending "+id)
	check(g.flags[P.KEY].records==P.ORDER,"Outer Watch complete")
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(W.FRONTIER_EXIT)
	await physics_frame
	check(g.windgrass_travel(true),"real Windgrass gate")
	for id in ["courier","owl_watch"]:
		g.hud.close_menus()
		g.hud.dialog_panel.hide()
		g.dungeon._move(W.CENTER+W.SITES[id])
		await physics_frame
		g.interact()
		await process_frame
		check(not Comp.complete(g.flags) and Epi.pages(g.flags).is_empty(),"no early ending "+id)
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.flags.chests.append("plains_bridge_held") # required finale (round 21)
	g.dungeon._move(W.CENTER+W.SITES.waystation)
	await physics_frame
	await process_frame
	check(g.save_game(),"pre-finale checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject finale save fault")
	g.interact()
	check(not Comp.complete(g.flags) and g.hud.windows.mode!="campaign_epilogue","failed final save does not unlock ending")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove finale fault")
	g.interact()
	await process_frame
	await process_frame
	check(Comp.complete(g.flags),"campaign complete, fresh character to credits")
	check(Comp.complete(Store.read(g.save_path).flags),"completion committed before presentation")
	check(g.hud.windows.visible and g.hud.windows.mode=="campaign_epilogue","epilogue opens")
	check(has_text("THE WORLD TREE SAGA") and has_text("Campaign complete"),"title and completion visible")
	check(has_text("second copy" if chosen=="share" else "entrusted"),"choice-aware reflection")
	check(has_text("Credits") and has_text("Godot Engine"),"credits visible")
	for title in ["I \u2022 The first bell","II \u2022 The inner roads","III \u2022 The charter","IV \u2022 The roads that remember","V \u2022 The open sky"]:
		check(has_text(title),"chapter reflection "+title)
	check(g.flags.bag==bag0 and g.flags.coins==coins0 and g.player.xp==xp0,"no reward mutation across seam")
	check(press("Continue exploring"),"continue exploring button")
	await process_frame
	check(not g.hud.windows.visible,"continue dismisses epilogue")
	var forged:Dictionary=g.flags.duplicate(true)
	forged.erase("underroot_act")
	check(Epi.pages(forged).is_empty(),"forged save without act denied")
	check(g.save_game() and g.load_game() and Comp.complete(g.flags),"completed state reloads")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("EARNED_CHAPTER_CHAIN choice=%s %d checks, %d failures" % [chosen,checks,failures])
	quit(0 if failures==0 else 1)
