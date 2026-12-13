extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Road=preload("res://scripts/underroot/plains_roadwork.gd")
const Watch=preload("res://scripts/underroot/plains_watch.gd")
const Items=preload("res://scripts/items.gd")
const Store=preload("res://scripts/save_store.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func press(label:String)->bool:
	for b in g.hud.windows.find_children("*","Button",true,false):
		if b.text==label and not b.disabled:
			b.pressed.emit()
			return true
	return false
func visit(pos:Vector3)->void:
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
	g.dungeon._move(pos)
	await physics_frame
	await process_frame
	g.interact()
	await process_frame
func inspect(region:String)->void:
	var base:=Road.center(region)
	var points:Array=Road.SITES[region]
	var tea:=Items.count(g.flags,"budbell_tea")
	var broth:=Items.count(g.flags,"lantern_broth")
	await visit(base+points[0])
	check(g.hud.windows.mode=="plains_roadwork","actual bench UI")
	check(press("Accept inspection") and Road.stage(g.flags,region)==1,"accept")
	await visit(base+points[2])
	check(Road.stage(g.flags,region)==1,"out of order denied")
	for i in [1,2]:
		await visit(base+points[i])
		check(Road.stage(g.flags,region)==i+1,"inspection "+str(i))
	await visit(base+points[0])
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"fault")
	check(not g.plains_road_inspect() and Road.stage(g.flags,region)==3 and Items.count(g.flags,"budbell_tea")==tea,"supply rollback")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
	check(press("File inspection") and Road.stage(g.flags,region)==4,"file")
	check(Items.count(g.flags,"budbell_tea")==tea+2 and Items.count(g.flags,"lantern_broth")==broth+1,"supplies")
	check(not g.plains_road_inspect(),"no replay")
	g.hud.close_menus()
func craft(id:String)->void:
	var r:Dictionary=Road.RECIPES[id]
	var p:=Watch.profile(id)
	g.dungeon._move(p.home+(p.start-p.home).normalized()*2.0)
	await physics_frame
	await process_frame
	var foe:Node=g.plains_watch_actors.get(id)
	check(is_instance_valid(foe),"live enemy")
	if not is_instance_valid(foe):return
	foe.take_damage(99999,"wind",g.player)
	check(id in Watch.cleared(g.flags),"death callback receipt")
	await create_timer(.7).timeout
	await visit(Road.center(r.region)+Road.SITES[r.region][0])
	var bag:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"craft fault")
	check(not g.plains_road_craft(id) and g.flags.bag==bag and g.flags.coins==coins and not id in Road.state(g.flags).made,"craft rollback")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
	check(press("Craft "+r.name),"real craft button")
	check(id in Road.state(g.flags).made and Items.count(g.flags,r.material)==int(bag.get(r.material,0))-1 and Items.count(g.flags,r.item)==int(bag.get(r.item,0))+1 and g.flags.coins==coins-r.price,"exact exchange")
	check(not g.plains_road_craft(id),"no replay")
	g.hud.close_menus()
	check(g.town.use(r.item) and g.flags.gear[Items.ITEMS[r.item].slot]==r.item,"real equip")
func _run()->void:
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("underroot-wave03.json")
	g.new_game("bow")
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share"}
	g.player.level=24
	g.player.refresh_stats()
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
	check(g.plains_watch_enabled(),"isolated profile")
	check(g.world.region_stream.registry.enable_underroot_preview(),"registry")
	g.dungeon._move(F.VAULT_EXIT)
	await physics_frame
	check(g.plains_travel(true),"entry")
	await visit(F.CENTER+F.SITES.fox_scout)
	g.hud.dialog_panel.hide()
	await inspect(F.ID)
	await craft("rushclaw_grazer")
	await craft("thistlebeard_bison")
	for id in ["owl_liaison","automaton_watch","fox_keeper"]:await visit(F.CENTER+F.SITES[id])
	g.hud.dialog_panel.hide()
	g.dungeon._move(W.FRONTIER_EXIT)
	await physics_frame
	check(g.windgrass_travel(true),"windgrass travel")
	await inspect(W.ID)
	await craft("prairie_dustcloak")
	check(g.save_game() and g.load_game(),"reload")
	check(Road.stage(g.flags,F.ID)==4 and Road.stage(g.flags,W.ID)==4 and Road.state(g.flags).made.size()==3,"durable roadwork")
	check(g.flags.gear.get("boots")=="boots_1" and g.flags.gear.get("cloak")=="cloak_1" and g.flags.gear.get("charm")=="gale_thread","equipped gear persists")
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("PLAINS_ROADWORK %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
