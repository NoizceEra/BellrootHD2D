extends SceneTree

const Main := preload("res://main.tscn")
const Paths := preload("res://scripts/paths.gd")
const Skills := preload("res://scripts/skills.gd")
const Outer=preload("res://scripts/outer_mastery_arts.gd")
const Icon=preload("res://scripts/skill_art.gd")
const Store=preload("res://scripts/save_store.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Floor = preload("res://scripts/underroot/landing.gd")
const Props = preload("res://scripts/underroot/props.gd")

var checks := 0
var failures := 0
var casts := 0
var branches := 0
var kinds := {}
var g: Node
var foe: Node
var arena := Vector3.ZERO

func check(label: String, ok: bool) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _reset_trial(a: Dictionary) -> void:
	g.player.cooldowns = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	g.player.mana = g.player.max_mana
	g.player.shield = 0.0
	g.player.hp = maxf(1.0, g.player.max_hp * 0.25) if a.kind in ["heal", "party_heal", "resonance"] else g.player.max_hp
	g.player.statuses.clear()
	g.player.since_hurt=0.0
	var distance:float=float(a.get("distance",1.5)) if a.kind=="leap" else 1.5
	g.player.global_position = arena + Vector3(0.0, 0.0, distance)
	foe.global_position = arena
	g.player.face(foe.global_position - g.player.global_position)
	foe.hp = foe.max_hp
	foe.statuses.clear()
	foe.alive = true
	g.target = foe

func _cast_and_observe(id: String) -> void:
	var a: Dictionary = g.player.ability(4)
	var label := "%s %s" % [id, a.get("kind", "missing")]
	check("resolved " + label, not a.is_empty())
	if a.is_empty():
		return
	_reset_trial(a)
	var hp_before: float = g.player.hp
	var shield_before: float = g.player.shield
	var foe_hp_before: float = foe.hp
	var pos_before: Vector3 = g.player.global_position
	var mana_before: float = g.player.mana
	var casted:bool=g.cast_slot(4)
	check("real cast " + label, casted)
	check("resource and cooldown " + label, casted and is_equal_approx(g.player.mana,mana_before-float(a.cost)) and g.player.cooldowns[4]>0.0)
	# Let every delayed hit settle before resetting the fixture for another art.
	var duration:float=0.45
	if a.kind=="resonance":duration=float(a.ticks)+.3
	elif a.kind=="blast":duration=float(a.delay)+float(a.get("ticks",1))*.85+.4
	elif a.kind=="bolt":duration=.6
	await create_timer(duration).timeout
	var observed := false
	match a.kind:
		"heal", "party_heal":
			observed = g.player.hp > hp_before
		"shield", "party_shield":
			observed = g.player.shield > shield_before
		"dash":
			observed = g.player.global_position.distance_to(pos_before) > 0.5
		"resonance":
			# Resonance is authored as both a healing bell and an offensive field.
			observed = g.player.hp > hp_before and foe.hp < foe_hp_before
		"leap":
			observed = g.player.global_position.distance_to(pos_before) > 0.5 and foe.hp < foe_hp_before
		_:
			observed = foe.hp < foe_hp_before
	check("appropriate effect " + label, observed)

	casts += 1
	kinds[a.kind] = int(kinds.get(a.kind, 0)) + 1

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		push_error("BELLROOT_QA_SAVE_ROOT must name an existing scratch directory")
		quit(2)
		return
	var main: Node = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	g.options.reduced_motion=true
	g.apply_options()
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():
		g.world.arrival.finish()
	g.world.arrival.story_available = false
	# Artificial floor and one authored foe isolate effect observations from
	# existing world encounters. This is not a live match or balance proof.
	arena = Vector3(2100,0,500)
	var isolated:=Node3D.new()
	main.add_child(isolated)
	Floor.solid(isolated,arena+Vector3(0,-.5,0),Vector3(40,1,40),Props.material(Color("#6b8b6f")))
	g.player.global_position=arena+Vector3(0,0,1.5)
	await physics_frame
	foe = Enemy.new()
	foe.game = g
	main.add_child(foe)
	foe.init_deep("brass_revenant", arena)
	foe.set_physics_process(false)
	foe.max_hp = 10000000.0
	foe.hp = foe.max_hp
	foe.collision_layer = 0
	foe.collision_mask = 0
	g.enemies.append(foe)
	check("isolated authored foe", foe.get_meta("deep_foe", "") == "brass_revenant")
	var old_scale := Engine.time_scale
	Engine.time_scale = 5.0
	check("cap 100",Skills.LEVEL_CAP==100)
	for kit in Skills.KITS:
		g.player.builds={}
		g.flags.gear={"weapon":"w_%s0" % Skills.KITS[kit].weapon,"armour":"a_%s0" % Skills.KITS[kit].armour}
		g.player.set_class(kit)
		var build:Dictionary=g.player.build()
		for i in range(Outer.FIRST,Outer.END_INDEX):
			var id:=str(i)
			var required:int=Skills.unlock_level(id)
			g.player.level=required-1
			check("locked below "+kit+"/"+id,not Skills.equip(build,g.player.level,id,4))
			check("no borrowing mastery "+kit+"/"+id,not Skills.can_learn(build,100,kit+":"+id) and not Skills.knows(build,kit+":"+id))
			g.player.level=required
			g.player.refresh_stats()
			check("equipped "+kit+"/"+id,Skills.equip(build,g.player.level,id,4))
			check("skill icon available",ResourceLoader.exists(Icon.path(kit,id)))
			await _cast_and_observe(kit+"/"+id)
		branches+=1
	Engine.time_scale=old_scale
	check("all five callings",branches==5)
	check("all 25 mastery arts",casts==25)
	# Old IDs and pre-50 budgets stay stable.
	for l in [1,16,40,49,50]:
		check("old growth "+str(l),Skills.growth_level(l)==float(l))
		check("old attribute budget "+str(l),Skills.attr_points(Skills.blank(),l)==5+2*(l-1))
	check("level100 growth",Skills.growth_level(100)==75)
	check("level100 attribute budget",Skills.attr_points(Skills.blank(),100)==153)
	var build:=Skills.blank()
	g.player.level=100
	for id in ["power","precision","execute","disciplined_force","wide_pressure","vigor","ward","second_wind","deep_wells","field_aid","focus","haste","fleet","far_signal","quick_footwork"]:
		for rank in Skills.TALENTS[id].max:
			check("legal prerequisite "+id,Skills.add_talent(build,100,id))
	var samples:Dictionary={
		"fracture_sense":["bow","44","dmg",1.05],
		"echo_reach":["bow","48","jumps",1],
		"steadfast_song":["hammer","44","amount",1.06],
		"traveller_mercy":["bellstaff","44","amount",1.06],
		"measured_breath":["bellstaff","44","cost",.96],
		"wayfarer_step":["bow","45","distance",1.05]}
	for id in samples:
		var sample:Array=samples[id]
		var row:Dictionary=Skills.TALENTS[id]
		var before:Dictionary=Skills.effective(sample[0],build,sample[1])
		check("talent level gate "+id,not Skills.can_talent(build,int(row.level)-1,id))
		check("talent purchase "+id,Skills.add_talent(build,int(row.level),id))
		var after:Dictionary=Skills.effective(sample[0],build,sample[1])
		var key:String=sample[2]
		var expected:float=float(before[key])+1 if key=="jumps" else float(before[key])*float(sample[3])
		check("actual talent effect "+id,absf(float(after[key])-expected)<=(1.0 if key=="cost" else .01))
		check("second point "+id,Skills.add_talent(build,100,id))
		check("rank cap "+id,not Skills.can_talent(build,100,id))
	g.target=null
	g.enemies.erase(foe)
	foe.queue_free()
	await process_frame
	g.player.builds={}
	g.player.set_class("bellstaff")
	# Actual player XP, exact boundary and persistence.
	g.player.level=49
	g.player.xp=0
	check("XP level49",g.player.xp_needed()==3000)
	g.player.gain_xp(3000)
	check("50 reached",g.player.level==50 and g.player.xp==0)
	check("XP level50",g.player.xp_needed()==3060)
	g.player.gain_xp(3060)
	check("51 reached",g.player.level==51 and g.player.xp==0 and g.player.xp_needed()==3180)
	g.player.level=99
	g.player.xp=0
	check("XP level99",g.player.xp_needed()==8940)
	g.player.gain_xp(10000)
	check("100 cap",g.player.level==100 and g.player.xp==0)
	g.player.gain_xp(1000000)
	check("no cap overflow",g.player.level==100 and g.player.xp==0)
	check("mastery equip at cap",Skills.equip(g.player.build(),100,"48",4))
	g.player.global_position=Vector3.ZERO
	check("save cap",g.save_game())
	check("actual cap reload",g.load_game() and g.player.level==100 and g.player.xp==0 and g.player.build().loadout[4]=="48")
	var saved:Dictionary=Store.read(g.save_path)
	saved.level=101
	check("overcap save rejected",not Store.valid(saved))
	var type_parts: Array[String] = []
	var type_names: Array = kinds.keys()
	type_names.sort()
	for kind in type_names:
		type_parts.append("%s=%d" % [kind, kinds[kind]])

	g.set_process(false)
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	print("OUTER_MASTERY_TYPES " + " ".join(type_parts))
	print("REDUCED_MASTERY callings=%d casts=%d checks=%d failures=%d" % [branches, casts, checks, failures])
	quit(0 if failures == 0 else 1)
