extends SceneTree

const Main := preload("res://main.tscn")
const Paths := preload("res://scripts/paths.gd")
const Skills := preload("res://scripts/skills.gd")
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
	for kit in Skills.KITS:
		for first in Paths.LIST[kit]:
			var rows: Array = [first]
			rows.append_array(first.then)
			for row in rows:
				g.player.builds = {}
				g.flags.gear = {"weapon": "w_%s0" % Skills.KITS[kit].weapon, "armour": "a_%s0" % Skills.KITS[kit].armour}
				g.player.set_class(kit)
				g.player.level = Paths.LEVEL
				var build: Dictionary = g.player.build()
				check("first attributes " + row.id, Skills.add_attr(build, g.player.level, first.attr, Paths.NEED))
				check("first advancement " + row.id, Paths.take(kit, build, g.player.level, first.id))
				if row.id != first.id:
					g.player.level=Paths.LEVEL2
					check("second attributes " + row.id, Skills.add_attr(build, g.player.level, row.attr, maxi(0, Paths.NEED2 - Skills.attr(build, row.attr))))
					check("second advancement " + row.id, Paths.take(kit, build, g.player.level, row.id))
				g.player.refresh_stats()
				for id in Paths.skill_ids(kit, row.id):
					check("granted " + id, id in build.granted)
					check("equipped " + id, Skills.equip(build, g.player.level, id, 4))
					await _cast_and_observe(id)
				branches += 1
				print("SIGNATURE_BRANCH ",kit,"/",row.id," casts=",casts," failures=",failures)
	Engine.time_scale = old_scale
	check("all 45 advancement branches", branches == 45)
	check("all 180 granted signature arts", casts == 180)
	var type_parts: Array[String] = []
	var type_names: Array = kinds.keys()
	type_names.sort()
	for kind in type_names:
		type_parts.append("%s=%d" % [kind, kinds[kind]])

	g.enemies.erase(foe)
	# Deliberately retain target through free to exercise the actual HUD guard.
	foe.queue_free()
	await process_frame
	await process_frame
	g.hud.refresh(0.0)
	check("freed target cleared and panel hidden",g.target==null and not g.hud.target_panel.visible)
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
	print("SIGNATURE_TYPES " + " ".join(type_parts))
	print("SIGNATURE_COMBAT branches=%d casts=%d checks=%d failures=%d" % [branches, casts, checks, failures])
	quit(0 if failures == 0 else 1)
