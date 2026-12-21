extends SceneTree
const Main=preload("res://main.tscn")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Watch=preload("res://scripts/underroot/plains_watch.gd")
const Complete=preload("res://scripts/underroot/campaign_completion.gd")
const Store=preload("res://scripts/save_store.gd")
const Items=preload("res://scripts/items.gd")
const Skills=preload("res://scripts/skills.gd")
var g:Node
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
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
	g.flags.gear={"weapon":"w_bow2","armour":"a_medium2"}
	g.player.refresh_stats()
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
	g.options.reduced_motion=true
	g.apply_options()
	check(g.plains_watch_enabled(),"isolated campaign enabled")
	check(Watch.proposal(g.flags,Watch.IDS[0]).is_empty(),"pre-contact denied")
	check(g.world.region_stream.registry.enable_underroot_preview(),"registry enabled")
	g.dungeon._move(F.VAULT_EXIT)
	await physics_frame
	check(g.plains_travel(true),"real Plains entry")
	await process_frame
	check(g.plains_watch_actors.is_empty(),"no precontact actors")
	g.dungeon._move(F.CENTER+F.SITES.fox_scout)
	await physics_frame
	g.interact()
	g.hud.dialog_panel.hide()
	await process_frame
	await process_frame
	check(g.plains_watch_actors.size()==2,"two bounded frontier encounters")
	check(not Watch.eligible(g.flags,"prairie_dustcloak"),"Windgrass locked")
	var id:String=Watch.IDS[0]
	var row:=Watch.profile(id)
	g.dungeon._move(row.home+Vector3(-2.5,0,0))
	await physics_frame
	var foe:Node=g.plains_watch_actors.get(id)
	check(is_instance_valid(foe) and foe.alive,"real actor")
	if not is_instance_valid(foe):quit(1);return  # missing actor after check = failure, not SKIP
	var bag:Dictionary=g.flags.bag.duplicate(true)
	var coins:int=g.flags.coins
	var level:int=g.player.level
	g.player.xp=Skills.xp_needed(level)-1
	var xp:int=g.player.xp
	check(g.save_game(),"pre-reward checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"inject save failure")
	# Deterministic lethal hit is used only to exercise the actual death callback.
	foe.take_damage(99999,"wind",g.player)
	check(not foe.alive,"real defeat callback")
	check(Watch.cleared(g.flags).is_empty() and g.flags.bag==bag and g.flags.coins==coins,"rollback receipt, material, currency")
	check(g.player.level==level and g.player.xp==xp,"rollback level boundary")
	var saved:=Store.read(g.save_path)
	check(Watch.cleared(saved.flags).is_empty() and int(saved.level)==level and int(saved.xp)==xp,"prior checkpoint intact")
	check(DirAccess.remove_absolute(g.save_path+".tmp")==OK,"remove fault")
	await create_timer(.85).timeout
	var retry:Node=g.plains_watch_actors.get(id)
	check(is_instance_valid(retry) and retry.alive and retry.hp==retry.max_hp,"retry available")
	if not is_instance_valid(retry):quit(1);return  # missing actor after check = failure, not SKIP
	var next:=Skills.advance_xp(level,xp,Watch.XP[id])
	retry.take_damage(99999,"wind",g.player)
	check(id in Watch.cleared(g.flags) and g.player.level==next.x and g.player.xp==next.y,"atomic level-up and receipt")
	check(g.flags.coins==coins+Watch.COINS[id] and Items.count(g.flags,row.material)==int(bag.get(row.material,0))+1,"exact once rewards")
	check(not g.plains_watch_reward(retry),"repeat callback denied")
	var persisted:=Store.read(g.save_path)
	check(int(persisted.level)==next.x and int(persisted.xp)==next.y and id in Watch.cleared(persisted.flags),"level-up durable")
	check(g.load_game(),"recovered load")
	for i in 12:await process_frame
	print("Reload watch actors: ",g.plains_watch_actors.keys()," position ",g.player.global_position," enabled ",g.plains_watch_enabled())
	check(not g.plains_watch_actors.has(id) and g.plains_watch_actors.size()==1,"only unclaimed actor respawns")
	var invalid:Dictionary=g.flags.duplicate(true)
	invalid.erase(F.KEY)
	check(not Watch.valid(g.flags[Watch.KEY],invalid),"orphaned receipts rejected")
	check(Watch.proposal(g.flags,id).is_empty(),"no replay")
	Engine.time_scale=1.0
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	print("PLAINS_WATCH_ROLLBACK %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
