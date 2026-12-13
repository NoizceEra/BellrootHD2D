extends SceneTree

const Main := preload("res://main.tscn")
const Paths := preload("res://scripts/paths.gd")
const Skills := preload("res://scripts/skills.gd")
const Outer=preload("res://scripts/frontier_techniques.gd")
const Traits=preload("res://scripts/calling_traits.gd")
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
	var kits:Array=Skills.KITS.keys()
	for j in kits.size():
		var kit:String=kits[j]
		var other:String=kits[(j+1)%kits.size()]
		var third:String=kits[(j+2)%kits.size()]
		g.player.builds={}
		g.flags.gear={"weapon":"w_%s0" % Skills.KITS[kit].weapon,"armour":"a_%s0" % Skills.KITS[kit].armour}
		g.player.set_class(kit)
		var build:Dictionary=g.player.build()
		for i in range(Outer.FIRST,Outer.END_INDEX):
			var id:=str(i)
			var required:int=Skills.unlock_level(id)
			var borrow:=other+":"+id
			g.player.level=required-1
			check("own locked before level "+kit+id,not Skills.equip(build,g.player.level,id,4))
			check("borrow locked before level",not Skills.can_learn(build,g.player.level,borrow,kit))
			g.player.level=required
			g.player.refresh_stats()
			check("own unlock",Skills.equip(build,required,id,4))
			check("own icon",ResourceLoader.exists(Icon.path(kit,id)))
			await _cast_and_observe(kit+"/"+id)
			check("foreign not known before learning",not Skills.knows(build,borrow))
			check("foreign equip denied",not Skills.equip(build,required,borrow,4))
			check("own qualified duplicate denied",not Skills.can_learn(build,required,kit+":"+id,kit))
			check("unknown source denied",not Skills.can_learn(build,required,"invalid:"+id,kit))
			var before_points:=Skills.points(build,required)
			check("one-point learn",Skills.learn(build,required,borrow,kit))
			check("one point charged",Skills.points(build,required)==before_points-1)
			check("duplicate learn rejected",not Skills.learn(build,required,borrow,kit))
			var own:Dictionary=Skills.effective(other,Skills.blank(),id)
			var foreign:Dictionary=Skills.effective(kit,build,borrow)
			check("borrow cost tradeoff",foreign.cost==roundi(float(own.cost)*1.1))
			check("borrow cd tradeoff",is_equal_approx(float(foreign.cd),float(own.cd)*1.2))
			check("borrow icon",ResourceLoader.exists(Icon.path(kit,borrow)))
			check("learned skill equipped",Skills.equip(build,required,borrow,4))
			await _cast_and_observe(kit+"/"+borrow)
		check("two borrowed only",Skills.frontier_borrowed_count(build)==2)
		check("third borrow rejected",not Skills.can_learn(build,100,third+":49",kit))
		check("old exclusive mastery still locked",not Skills.can_learn(build,100,other+":44",kit))
		check("old ordinary learn still works",Skills.can_learn(build,100,other+":0",kit))
		# Each late entry requires both actual path selections and two points maximum.
		var first:Dictionary=Paths.LIST[kit][0]
		check("first attributes",Skills.add_attr(build,90,first.attr,maxi(0,Paths.NEED-Skills.attr(build,first.attr))))
		check("first advancement",Paths.take(kit,build,90,first.id))
		for entry in Traits.all_for(kit):
			if int(entry.level)<70:continue
			check("second path required",not Skills.can_talent(build,100,entry.id,kit))
		var second:Dictionary=first.then[0]
		check("second attributes",Skills.add_attr(build,90,second.attr,maxi(0,Paths.NEED2-Skills.attr(build,second.attr))))
		check("second advancement",Paths.take(kit,build,90,second.id))
		for entry in Traits.all_for(kit):
			if int(entry.level)<70:continue
			var id:String=entry.id
			check("entry below required level denied",not Skills.can_talent(build,int(entry.level)-1,id,kit))
			check("other calling denied",not Skills.can_talent(build,100,id,other))
			var before:=build.duplicate(true)
			check("entry first point",Skills.add_talent(build,int(entry.level),id,kit))
			check("entry second point",Skills.add_talent(build,100,id,kit))
			check("entry cap",not Skills.can_talent(build,100,id,kit))
			var effect_found:=false
			for idx in [0,1,2,3,4,5,24,25,44,45,46,47,48,49,50]:
				var a:Dictionary=Skills.effective(kit,before,str(idx))
				var b:Dictionary=Skills.effective(kit,build,str(idx))
				for key in ["dmg","amount","dur","distance","radius","cost","cd"]:
					if a.has(key) and not is_equal_approx(float(a[key]),float(b[key])):effect_found=true
			check("entry changes real combat property "+id,effect_found)
		check("new rank",Skills.rank_up(build,90,other+":50"))
		g.player.level=90
		g.player.global_position=Vector3.ZERO
		check("save cross-training",g.save_game())
		check("load cross-training",g.load_game() and g.player.build().loadout[4]==other+":50" and Skills.frontier_borrowed_count(g.player.build())==2 and g.player.build().ranks.get(other+":50")==1)
		g.player.level=89
		check("cannot cast underlevel borrowed",g.player.ability(4).is_empty())
		g.player.level=90
		g.player.global_position=Vector3.ZERO
		check("respec",g.respec())
		check("respec refunds borrowed points",Skills.frontier_borrowed_count(g.player.build())==0 and Skills.spent(g.player.build())==0 and not (other+":50" in g.player.build().loadout))
		check("permanent path retained",g.player.build().get("path")==first.id and g.player.build().get("path2")==first.then[0].id)
		branches+=1
	Engine.time_scale=old_scale
	check("all 10 own and 10 foreign casts",casts==20 and branches==5)
	g.target=null
	g.enemies.erase(foe)
	foe.queue_free()
	await process_frame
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
	print("FRONTIER_TRAINING callings=%d casts=%d checks=%d failures=%d" % [branches, casts, checks, failures])
	quit(0 if failures == 0 else 1)
