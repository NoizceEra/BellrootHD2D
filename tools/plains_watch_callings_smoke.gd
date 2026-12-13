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
func walk(at:Vector3,radius:=.5)->bool:
	var until:=Time.get_ticks_msec()+14000
	while g.player.global_position.distance_to(at)>radius and Time.get_ticks_msec()<until:
		var d:Vector3=at-g.player.global_position
		g.player.forced_input=Vector2(d.x,d.z).normalized()
		await physics_frame
	g.player.forced_input=Vector2.ZERO
	return g.player.global_position.distance_to(at)<=radius
func fight(id:String)->void:
	var p:=Watch.profile(id)
	check(await walk(Vector3(p.start.x,0,400)),"main road "+id)
	check(await walk(p.start),"walk to marker "+id)
	var foe:Node=g.plains_watch_actors.get(id)
	check(is_instance_valid(foe) and foe.alive and foe.home==p.home,"native actor "+id)
	if not is_instance_valid(foe):return
	check(foe.take_damage(20,"wind",g.player)==0 and foe.hp==foe.max_hp,"outside damage denied")
	var near:Vector3=p.home+(p.start-p.home).normalized()*1.8
	check(await walk(near),"walk into pocket "+id)
	await create_timer(.6).timeout
	check(foe.winding>0 and is_instance_valid(foe.warning),"real telegraph "+id)
	check(await walk(p.start),"leave pocket")
	await create_timer(.4).timeout
	check(foe.winding==0 and foe.target==null and foe.hp==foe.max_hp,"retreat resets encounter")
	check(await walk(near),"return to pocket")
	var before:int=Items.count(g.flags,p.material)
	var coins:int=g.flags.coins
	var xp:int=g.player.xp
	var level:int=g.player.level
	var wanted:=Skills.advance_xp(level,xp,Watch.XP[id])
	var initial_hp:float=foe.hp
	var started_at:=Time.get_ticks_msec()
	var cast_count:=0
	var until:=Time.get_ticks_msec()+28000
	g.target=foe
	while is_instance_valid(foe) and foe.alive and g.player.alive and Time.get_ticks_msec()<until:
		for slot in ([0,1,2,3] if g.player.class_id in ["bellstaff","hammer"] else [0,1,2]):
			if g.cast_slot(slot):cast_count+=1
		await create_timer(.15).timeout
	check(cast_count>0 and (not is_instance_valid(foe) or foe.hp<initial_hp),"real casts damage "+id)
	print("BALANCE ",g.player.class_id," ",id," hp=",g.player.hp,"/",g.player.max_hp," mana=",g.player.mana," elapsed_ms=",Time.get_ticks_msec()-started_at," casts=",cast_count)
	check(id in Watch.cleared(g.flags),"first clear recorded "+id)
	check(Items.count(g.flags,p.material)==before+1 and g.flags.coins==coins+Watch.COINS[id],"exact material and coin reward")
	check(g.player.level==wanted.x and g.player.xp==wanted.y,"exact XP reward")
	check(id in Watch.cleared(Store.read(g.save_path).flags),"durable reward")
	await create_timer(.7).timeout
	check(not g.plains_watch_actors.has(id),"cleared actor removed")
	check(Watch.proposal(g.flags,id).is_empty(),"duplicate denied")
	check(await walk(p.start),"walk out of pocket")
	# Rest between battles in this combat fixture, not proof of natural-level balance.
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	var calling:=OS.get_environment("BELLROOT_QA_CALLING")
	if calling not in ["bellstaff","bow","blades","hammer","windhook"]:quit(2);return
	g.new_game(calling)
	g.started=true
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"share"}
	g.player.level=16
	# Starter gear only. Level and preceding chapter are deliberate fixtures.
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
	Engine.time_scale=3.0
	await fight("rushclaw_grazer")
	await fight("thistlebeard_bison")
	# Remaining chapter contacts via real interactions with positioning fixture.
	for id in ["owl_liaison","automaton_watch","fox_keeper"]:
		g.dungeon._move(F.CENTER+F.SITES[id])
		await physics_frame
		g.interact()
		g.hud.dialog_panel.hide()
	g.dungeon._move(W.FRONTIER_EXIT)
	await physics_frame
	check(g.windgrass_travel(true),"real Windgrass travel")
	await process_frame
	await process_frame
	check(g.plains_watch_actors.size()==1 and g.plains_watch_actors.has("prairie_dustcloak"),"Windgrass actor only")
	await fight("prairie_dustcloak")
	check(Watch.cleared(g.flags).size()==3,"all three duties recorded")
	check(not Complete.complete(g.flags),"watch duties never complete story")
	check(g.save_game() and g.load_game(),"reload cleared watch")
	await process_frame
	check(Watch.cleared(g.flags).size()==3 and g.plains_watch_actors.is_empty(),"no respawn after reload")
	check(not Watch.valid({"schema":1,"cleared":["rushclaw_grazer","rushclaw_grazer"]},g.flags),"duplicate forged receipt denied")
	check(not Watch.valid({"schema":1,"cleared":["other"]},g.flags),"unknown receipt denied")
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
	print("PLAINS_CALLINGS %s %d checks, %d failures" % [calling,checks,failures])
	quit(0 if failures==0 else 1)
