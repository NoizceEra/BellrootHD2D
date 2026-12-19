extends SceneTree
## Marl the Springkeeper (backlog #50): fourth species companion,
## gated on her ask-to-walk promise at the Rootside Refuge hearth
## (rootside_marl_ask_promised, #34), waits east of the hearth,
## swaps with Rook in the one party-of-two slot, Hush the Hearth
## slows a foe, Still Water shields the party, Warm Spring mends,
## save/load keeps her.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_marl_smoke.gd
const Main = preload("res://main.tscn")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMPANION_ROWAN_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var marl_def: Dictionary = Data.COMPANIONS.get("marl", {})
	check(marl_def.get("title", "") == "Springkeeper", "marl is the Springkeeper")
	check(not Data.CLASSES.has("marl"), "marl is not a playable calling")
	check(marl_def.get("gate", "") == "rootside_marl_ask_promised", "gated on the ask-to-walk promise")
	var kinds: Array = marl_def.abilities.map(func(a): return a.kind)
	check(kinds == ["bolt", "party_shield", "nova", "heal"], "springkeeper kit kinds")
	check(marl_def.abilities[2].get("status", "") == "slow", "hush the hearth slows a foe")
	check(marl_def.abilities[0].dmg <= 10, "springwater flick within ~60% guardrail")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("companion_marl.json")
	g.new_game("bellstaff")
	g.started = true
	# Reaching Marl means every arrival film already played.
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	check(g.save_game(), "initial save")
	var marl: Node = null
	var rook: Node = null
	for a in g.allies:
		if a.class_id == "marl":
			marl = a
		elif a.class_id == "rook":
			rook = a
	check(marl != null, "marl ally exists")
	check(rook != null, "rook ally exists")
	# Before the promise she is offstage: no prompt, no recruit.
	g.dungeon._move(marl.home)
	await process_frame
	check(not marl.visible, "marl hidden before the promise")
	check(not g.nearby_prompt().contains("Marl"), "no marl prompt before the promise")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not marl.recruited and g.party_count() == 0, "no recruit before the promise")
	# The ask-to-walk promise (#34): she waits east of the hearth.
	g.flags.chests.append("rootside_marl_ask_promised")
	g.flags.chests.append("lebellia_rook_met")
	await process_frame
	check(marl.visible, "marl visible after the promise")
	g.dungeon._move(marl.home)
	check(g.nearby_prompt().contains("Walk with Marl"), "walk-with prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(marl.recruited and g.party_count() == 1, "marl joins, party of two")
	check(g.current_companion() == marl, "marl is the companion")
	# Swap: Rook takes the slot, Marl waits east of the hearth.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	check(g.nearby_prompt().contains("Swap: Rook walks"), "swap prompt at rook")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rook.recruited and not marl.recruited, "swap: rook in, marl out")
	check(marl.global_position.distance_to(marl.home) < 0.1, "marl waits east of the hearth")
	check(g.party_count() == 1, "still one companion after swap")
	# Swap back, then kit checks.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(marl.home)
	marl.global_position = marl.home
	check(g.nearby_prompt().contains("Swap: Marl walks"), "swap-back prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(marl.recruited and not rook.recruited, "swap back to marl")
	g.player.shield = 0.0
	g.combat.cast(marl, marl_def.abilities[1], null, 1.0)
	check(g.player.shield > 0.0, "still water shields the party")
	g.player.hp = g.player.max_hp * 0.5
	var hp_before: float = g.player.hp
	g.combat.cast(marl, marl_def.abilities[3], null, 1.0)
	check(g.player.hp > hp_before, "warm spring mends the wounded")
	var foe: Node = null
	for e in g.enemies:
		if e.alive:
			foe = e
			break
	check(foe != null, "a foe exists for hush the hearth")
	if foe != null:
		foe.global_position = marl.global_position + Vector3(1.2, 0, 0)
		var foe_hp: float = foe.hp
		g.combat.cast(marl, marl_def.abilities[2], foe, 1.0)
		check(foe.has_status("slow"), "hush the hearth slows the foe")
		check(foe.hp < foe_hp, "hush the hearth still deals damage")
	# Save/load keeps Marl as the one companion.
	check(g.save_game(), "save with marl")
	check(g.load_game(), "load with marl")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "marl", "marl survives save/load")
	# Dismiss at her home east of the hearth.
	marl = g.current_companion()
	check(marl != null, "companion present for dismiss")
	if marl == null:
		print("companion marl smoke: %d checks, failures: %d" % [checks, failures])
		quit(1)
		return
	g.dungeon._move(marl.home)
	marl.global_position = marl.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.party_count() == 0 and not marl.recruited, "dismissed at home")
	print("companion marl smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
