extends SceneTree
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const Items=preload("res://scripts/items.gd")
const Skills=preload("res://scripts/skills.gd")
const Store=preload("res://scripts/save_store.gd")
const Finale=preload("res://scripts/m24_finale.gd")
const Guide=preload("res://scripts/underroot/campaign_guidance.gd")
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
	check(g.save_game(),"before crossing fault "+q)
	# A successful checkpoint may update the gear album. Compare against the
	# committed checkpoint, not an earlier in-memory snapshot.
	var old:Dictionary=g.flags.duplicate(true)
	var level:int=g.player.level
	var xp:int=g.player.xp
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject crossing fault "+q)
	if accepting:check(not g.town.accept(q),"accept failure "+q)
	else:check(not g.town.finish(q),"turn-in failure "+q)
	check(g.flags==old and g.player.level==level and g.player.xp==xp,"crossing rollback "+q)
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
	check(g.quest_info()[2]==L.GATE,"capital handoff")
	visit(L.GATE)
	check(L.holds(g.player.global_position),"capital entered")
	for id in ["guide","crown","archive"]:visit(Guide.npc_at(id))
	check(L.Story.count(g.flags)==3,"actual testimony interactions")
	visit(Guide.npc_at("watch"))
	check(press("Accept survey charter") and g.underroot_route_allowed(),"charter earned through prior campaign")
	check(g.save_game() and g.load_game() and g.underroot_route_allowed() and g.flags.chorus,"earned campaign state reload")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("EARNED_CHAPTER_CHAIN %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
