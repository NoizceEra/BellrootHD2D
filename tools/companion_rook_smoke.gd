extends SceneTree
## Backlog #48 Rook the Tunneller: second species companion, gated
## on the Reading Hall leaf put back (lebellia_rook_met, #31), waits
## by the hall, swaps with Orra in the one party-of-two slot, Snare
## holds a foe, Deep Pocket shields the party, save/load keeps him.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_rook_smoke.gd
const Main = preload("res://main.tscn")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMPANION_ROOK_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var rook_def: Dictionary = Data.COMPANIONS.get("rook", {})
	check(rook_def.get("title", "") == "Tunneller", "rook is the Tunneller")
	check(not Data.CLASSES.has("rook"), "rook is not a playable calling")
	check(rook_def.get("gate", "") == "lebellia_rook_met", "gated on the leaf put back")
	var kinds: Array = rook_def.abilities.map(func(a): return a.kind)
	check(kinds == ["strike", "strike", "dash", "party_shield"], "tunneller kit kinds")
	check(rook_def.abilities[1].get("status", "") == "stun", "snare holds a foe")
	check(rook_def.abilities[0].dmg <= 10, "survey tap within ~60% guardrail")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("companion_rook.json")
	g.new_game("bellstaff")
	g.started = true
	# Rook waits in Lebellia; reaching his gate means the capital
	# arrival film already played (else it locks input on teleport).
	g.flags["lebellia_intro_seen"] = true
	check(g.save_game(), "initial save")
	var rook: Node = null
	var orra: Node = null
	for a in g.allies:
		if a.class_id == "rook":
			rook = a
		elif a.class_id == "orra":
			orra = a
	check(rook != null, "rook ally exists")
	check(orra != null, "orra ally exists")
	# Before the leaf is put back he is offstage: no prompt, no recruit.
	g.dungeon._move(rook.home)
	await process_frame
	check(not rook.visible, "rook hidden before the leaf")
	check(not g.nearby_prompt().contains("Rook"), "no rook prompt before the leaf")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not rook.recruited and g.party_count() == 0, "no recruit before the leaf")
	# Leaf returned (#31): he waits by the hall and asks to walk.
	g.flags.chests.append("lebellia_rook_met")
	g.flags.chests.append("orra_ask_promised")
	await process_frame
	check(rook.visible, "rook visible after the leaf")
	check(g.nearby_prompt().contains("Walk with Rook"), "walk-with prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rook.recruited and g.party_count() == 1, "rook joins, party of two")
	check(g.current_companion() == rook, "rook is the companion")
	# Swap: Orra takes the slot, Rook waits at the hall.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(orra.home)
	check(g.nearby_prompt().contains("Swap: Orra walks"), "swap prompt at orra")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and not rook.recruited, "swap: orra in, rook out")
	check(rook.global_position.distance_to(rook.home) < 0.1, "rook waits at the hall")
	check(g.party_count() == 1, "still one companion after swap")
	# Swap back, then kit checks.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	rook.global_position = rook.home
	check(g.nearby_prompt().contains("Swap: Rook walks"), "swap-back prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rook.recruited and not orra.recruited, "swap back to rook")
	g.player.shield = 0.0
	g.combat.cast(rook, rook_def.abilities[3], null, 1.0)
	check(g.player.shield > 0.0, "deep pocket shields the party")
	var foe: Node = null
	for e in g.enemies:
		if e.alive:
			foe = e
			break
	check(foe != null, "a foe exists for the snare")
	if foe != null:
		foe.global_position = rook.global_position + Vector3(1.2, 0, 0)
		var foe_hp: float = foe.hp
		g.combat.cast(rook, rook_def.abilities[1], foe, 1.0)
		check(foe.has_status("stun"), "snare holds the foe")
		check(foe.hp < foe_hp, "snare still taps for damage")
	# Save/load keeps Rook as the one companion.
	check(g.save_game(), "save with rook")
	check(g.load_game(), "load with rook")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "rook", "rook survives save/load")
	# Dismiss at his home by the hall.
	rook = g.current_companion()
	check(rook != null, "companion present for dismiss")
	if rook == null:
		print("companion rook smoke: %d checks, failures: %d" % [checks, failures])
		quit(1)
		return
	g.dungeon._move(rook.home)
	rook.global_position = rook.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.party_count() == 0 and not rook.recruited, "dismissed at home")
	print("companion rook smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
