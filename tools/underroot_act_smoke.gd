extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const A=preload("res://scripts/underroot/next_act.gd")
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
	g.player.global_position=R.arrival(source,target)
	check("travel "+target,g.underroot_route(target))
	await physics_frame
	await physics_frame
	check("reciprocal "+target,R.next_at(g.player.global_position)==source)
	check("stream "+target,g.world.region_stream.current==target and g.world.region_stream.live.has(target))
	check("unload "+source,not g.world.region_stream.live.has(source))
func site(id:String)->void:
	g.player.global_position=R.CENTERS[A.REGION]+A.SITES[id]
func resolve_encounter(id:String)->void:
	var enemies:Array=g.enemies.filter(func(e):return e.alive and e.get_meta("deep_foe","")==id)
	check("one active "+id,enemies.size()==1)
	if enemies.size()!=1:return
	var e:Node=enemies[0]
	e.set_physics_process(false)
	e.target=null
	g.player.global_position=e.global_position+Vector3(0,0,1.5)
	var hp:float=e.hp
	g.combat.cast(g.player,g.player.ability(0),e)
	await create_timer(.65).timeout
	check("actual ability "+id,e.hp<hp)
	e.take_damage(1000.0,"none",g.player)
	check("defeat recorded "+id,g.deep_progress.defeated.has(id) and not e.alive)
	await create_timer(.6).timeout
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
	var full:Dictionary={"schema":1,"records":U.ORDER.duplicate()}
	check("full memory",A.ready(full))
	check("partial memory",not A.ready(U.initial()))
	check("locked graph",R.hop("underroot_annex",A.REGION,true,false)=="")
	check("unlocked graph",R.hop("underroot_annex",A.REGION,true,true)==A.REGION)
	for bad in [{},{"schema":true,"stage":1,"choice":""},{"schema":1,"stage":false,"choice":""},{"schema":1,"stage":5,"choice":""},{"schema":1,"stage":1.5,"choice":""},{"schema":1,"stage":1,"choice":"share"},{"schema":1,"stage":4,"choice":""},{"schema":1,"stage":4,"choice":"unknown"},{"schema":1,"stage":2,"choice":{}},{"schema":1,"stage":2,"choice":"","reward":100}]:
		check("malformed state denied",not A.valid(bad,full))
	for choice in A.CHOICES:
		var state:Dictionary={}
		for step in ["listen","relay","custodian",choice]:
			state=A.propose(state,step,full)
			check("valid progression",A.valid(state,full))
			check("replay rejected",A.propose(state,step,full).is_empty())
		check("choice final",state.stage==4 and state.choice==choice)
		check("partial archive cannot authorize act",not A.valid(state,U.initial()))
	if not R.enabled():
		check("default denied",not g.vault_ready() and not g.vault_advance("listen"))
		check("default vault unregistered",not g.world.region_stream.registry.entries.has(A.REGION))
		print("ACT_DEFAULT %d checks, %d failures" % [checks,failures])
		await cleanup(main);quit(0 if failures==0 else 1);return
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	# Synthetic reviewed awakening fixture; Wave IX separately exercises actual quest chain.
	g.flags.underroot_unaa=U.initial()
	check("initial archive saved",g.save_game())
	check("landing",g.underroot_route(R.IDS[0]))
	await physics_frame
	await go("underroot_refuge")
	# Avoid combat on the approach; combat gate is independently tested at Vault.
	await go("underroot_hushbell")
	await go("underroot_accord")
	await go("underroot_archive")
	await go("underroot_annex")
	g.player.global_position=R.port("underroot_annex","east")
	check("vault locked before four records",not g.underroot_route(A.REGION))
	g.player.global_position=R.CENTERS.underroot_annex+Vector3(8,0,-3)
	var original_archive:Dictionary=g.flags.underroot_unaa.duplicate(true)
	var original_bytes:=FileAccess.get_file_as_string(g.save_path)
	check("archive fault setup",DirAccess.make_dir_absolute(g.save_path+".tmp")==OK)
	check("archive failed-write rollback",not g.unaa_record("annex_index") and g.flags.underroot_unaa==original_archive)
	check("archive checkpoint unchanged",FileAccess.get_file_as_string(g.save_path)==original_bytes)
	check("archive fault removed",DirAccess.remove_absolute(g.save_path+".tmp")==OK)
	check("archive retry",g.unaa_record("annex_index"))
	g.flags.underroot_unaa=full
	g.flags.chests.append_array(["underroot_night_asked","underroot_night_gathered","underroot_night_round","underroot_night_stones","underroot_night_draught","underroot_night_watch","underroot_night_hatched","underroot_three_lamps","underroot_hum_named","underroot_two_voices","underroot_warm_pipes","underroot_hush_quieted","underroot_air_grates"]) # legwork: full_run_driver walks it
	check("full fixture saved",g.save_game())
	await go(A.REGION)
	check("stage zero",g.vault_stage()==0)
	var combat:bool="--qa-underroot-deep-combat" in OS.get_cmdline_user_args()
	g.player.hp=1
	g.player.mana=0
	g.player.global_position=R.CENTERS[A.REGION]+A.REST
	check("shelter heals",g.vault_rest() and g.player.hp==g.player.max_hp and g.player.mana==g.player.max_mana)
	site("listen")
	check("remote shelter denied",not g.vault_rest())
	if combat:
		check("listener required",not g.vault_advance("listen"))
		await resolve_encounter("vault_listener")
	check("wrong step denied",not g.vault_advance("relay"))
	site("relay")
	check("out of order denied",not g.vault_advance("relay"))
	site("listen")
	var old_bytes:=FileAccess.get_file_as_string(g.save_path)
	check("fault injection setup",DirAccess.make_dir_absolute(g.save_path+".tmp")==OK)
	check("blocked write rolls back",not g.vault_advance("listen") and not g.flags.has("underroot_act"))
	check("previous checkpoint intact",FileAccess.get_file_as_string(g.save_path)==old_bytes)
	check("remove fault",DirAccess.remove_absolute(g.save_path+".tmp")==OK)
	check("listen actual interaction",g.underroot_interact() and g.vault_stage()==1)
	g.hud.close_menus()
	check("repeat listen rejected",not g.vault_advance("listen"))
	g.player.global_position=R.CENTERS[A.REGION]+Vector3(-10,0,0)
	var start:Vector3=g.player.global_position
	g.player.forced_input=Vector2.RIGHT
	for i in 180:await physics_frame
	g.player.forced_input=Vector2.ZERO
	check("walk through actual partition",g.player.global_position.x>start.x+5.0)
	# Retreat and re-enter after the first chamber; keep the stage and spawn only its successor.
	await go("underroot_annex")
	await go(A.REGION)
	check("first chamber persists",g.vault_stage()==1)
	site("relay")
	if combat:
		check("relay required",not g.vault_advance("relay"))
		await resolve_encounter("vault_relay")
	site("relay")
	check("relay actual interaction",g.underroot_interact() and g.vault_stage()==2)
	g.hud.close_menus()
	var foes:Array=g.enemies.filter(func(e):return e.get_meta("deep_foe","")=="vault_custodian")
	check("boss spawn gate",foes.size()==(1 if combat else 0))
	site("custodian")
	if combat:
		check("boss required",not g.vault_advance("custodian"))
		var e:Node=foes[0]
		check("boss stats",e.max_hp==180 and e.hp==180)
		e.set_physics_process(false)
		e.target=null
		var patterns=preload("res://scripts/underroot/attack_patterns.gd")
		var first:=patterns.spec("vault_custodian",false)
		var second:=patterns.spec("vault_custodian",true)
		var centre:Vector3=R.CENTERS[A.REGION]
		var home:Vector3=e.home
		# Opposite sides of an existing partition: the same tell is blocked by real cover.
		e.global_position=centre+Vector3(8,0,5)
		g.player.global_position=centre+Vector3(4,0,5)
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		g.combat.deep_attack(e,g.player.global_position,first)
		var labels:Array=g.combat.find_children("*","Label3D",true,false)
		check("noncolor instruction",labels.any(func(n):return n.text.contains("SIDESTEP")))
		await create_timer(first.delay+.15).timeout
		check("stone cover blocks damage",g.player.hp==g.player.max_hp)
		e.global_position=home
		g.player.global_position=home+Vector3(0,0,1.5)
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		g.combat.deep_attack(e,g.player.global_position,first)
		await create_timer(first.delay+.15).timeout
		check("uncovered sweep hits",g.player.hp<g.player.max_hp)
		e.hp=e.max_hp*.49
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		g.player.global_position=home+Vector3(2,0,0)
		g.hud.access_motion=true
		g.combat.deep_attack(e,home,second)
		check("ring instruction reduced motion",g.combat.find_children("*","Label3D",true,false).any(func(n):return n.text.contains("CENTER / OUT")))
		await create_timer(second.delay+.15).timeout
		check("second phase ring hits",g.player.hp<g.player.max_hp)
		g.player.hp=g.player.max_hp
		g.player.since_hurt=0.0
		g.player.global_position=home
		g.combat.deep_attack(e,home,second)
		await create_timer(second.delay+.15).timeout
		check("second phase center safe",g.player.hp==g.player.max_hp)
		g.hud.access_motion=false
		var skills=preload("res://scripts/skills.gd")
		var original_gear:Dictionary=g.flags.gear.duplicate(true)
		var original_kit:String=g.player.class_id
		for kit in skills.KITS:
			g.flags.gear={"weapon":"w_%s0" % skills.KITS[kit].weapon,"armour":"a_%s0" % skills.KITS[kit].armour}
			g.player.set_class(kit)
			g.player.refresh_stats()
			g.player.mana=g.player.max_mana
			g.player.global_position=home+Vector3(0,0,1.5)
			e.hp=e.max_hp
			e.statuses.clear()
			g.combat.cast(g.player,g.player.ability(0),e)
			await create_timer(.65).timeout
			check("boss damage "+kit,e.hp<e.max_hp and e.alive)
			e.global_position=home
		g.flags.gear=original_gear
		g.player.set_class(original_kit)
		g.player.refresh_stats()
		g.player.mana=g.player.max_mana
		e.hp=e.max_hp
		g.player.global_position=e.global_position+Vector3(0,0,1.8)
		g.combat.cast(g.player,g.player.ability(0),e)
		await create_timer(.6).timeout
		check("existing class damages boss",e.hp<e.max_hp)
		e.take_damage(1000.0,"none",g.player)
		check("actual defeat signal",not e.alive and g.deep_progress.defeated.has("vault_custodian"))
		site("custodian")
		await create_timer(5.0).timeout
	check("resolve custodian",g.underroot_interact() and g.vault_stage()==3)
	check("choice UI",g.hud.windows.mode=="unaa_preserve")
	var before:Dictionary=g.flags.duplicate(true)
	var xp:int=g.player.xp
	var choice:String="share" if "--share" in OS.get_cmdline_user_args() else "preserve"
	var button:Button
	for n in g.hud.windows.find_children("*","Button",true,false):
		if n.text==("Share a second copy" if choice=="share" else "Preserve with UNAA-XII"):button=n
	check("actual button",is_instance_valid(button))
	check("choice fault setup",DirAccess.make_dir_absolute(g.save_path+".tmp")==OK)
	check("choice rollback",not g.vault_advance(choice) and g.vault_stage()==3)
	check("choice fault removed",DirAccess.remove_absolute(g.save_path+".tmp")==OK)
	if is_instance_valid(button):button.pressed.emit()
	check("choice persisted",g.vault_stage()==4 and g.flags.underroot_act.choice==choice)
	check("no rewards",g.flags.bag==before.bag and g.flags.gear==before.gear and g.flags.coins==before.coins and g.player.xp==xp)
	g.hud.close_menus()
	check("replay choice denied",not g.vault_advance("share"))
	check("next act hook",("Great Plains" if g.plains_allowed() else "The Roads That Remember") in g.quest_info()[1]) # with the plains open, the road there is the next step
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=R.CENTERS[A.REGION]+Vector3(10,0,0)
			g.world._follow(1.0)
			for i in 20:await process_frame
			await RenderingServer.frame_post_draw
			check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
			print("ACT_CAPTURE %d checks, %d failures" % [checks,failures])
			await cleanup(main);quit(0 if failures==0 else 1);return
	var loops:=100 if "--endurance" in OS.get_cmdline_user_args() else 5
	for i in loops:
		await go("underroot_annex")
		await go(A.REGION)
		check("no boss respawn",g.enemies.filter(func(e):return e.get_meta("deep_foe","")=="vault_custodian").is_empty())
		if "--endurance" in OS.get_cmdline_user_args():
			check("roundtrip checkpoint",g.save_game())
			var checkpoint:=Store.read(g.save_path)
			check("roundtrip safe save",checkpoint.pos==[L.RETURN.x,L.RETURN.z] and checkpoint.flags.underroot_act.choice==choice)
	check("final checkpoint",g.save_game())
	var saved:=Store.read(g.save_path)
	check("safe mainland save",saved.pos==[L.RETURN.x,L.RETURN.z])
	check("stored choice",saved.flags.underroot_act.choice==choice)
	var bad:Dictionary=saved.duplicate(true)
	bad.flags.underroot_unaa=U.initial()
	check("invalid dependency rejected",not Store.valid(bad))
	check("reload",g.load_game())
	check("durable choice",g.vault_stage()==4 and g.flags.underroot_act.choice==choice)
	g.shared_presence.connecting=true
	check("shared denied",not g.vault_ready() and not g.vault_advance("listen"))
	g.shared_presence.connecting=false
	print("ACT_INTEGRATION %d checks, %d failures; %d round trips" % [checks,failures,loops])
	await cleanup(main);quit(0 if failures==0 else 1)
