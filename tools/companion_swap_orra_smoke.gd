extends SceneTree
## Backlog #46 companion-swap + Orra the Reedwarden: party of two
## (one slot), Orra gated on her promised ask (#18), swap sends the
## current companion home, dismiss at home, ward shields and Tide
## Mend heals the most wounded, save/load keeps her, old bigger
## parties trim to one with nobody lost.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_swap_orra_smoke.gd
const Main = preload("res://main.tscn")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMPANION_SWAP_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(Data.PARTY_SIZE == 1, "party of two: one companion slot")
	var orra_def: Dictionary = Data.COMPANIONS.get("orra", {})
	check(orra_def.get("title", "") == "Reedwarden", "orra is the Reedwarden")
	check(not Data.CLASSES.has("orra"), "orra is not a playable calling")
	var kinds: Array = orra_def.abilities.map(func(a): return a.kind)
	check(kinds == ["bolt", "ward", "nova", "heal"], "reedwarden kit kinds")
	check(orra_def.abilities[2].get("status", "") == "slow", "tangle slows")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("companion_swap.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var orra: Node = null
	var frog: Node = null
	for a in g.allies:
		if a.class_id == "orra":
			orra = a
		elif frog == null:
			frog = a
	check(orra != null, "orra ally exists")
	check(frog != null, "frog ally exists")
	# Before the promise she is offstage: no prompt, no recruit.
	g.dungeon._move(orra.home)
	await process_frame
	check(not orra.visible, "orra hidden before promise")
	check(not g.nearby_prompt().contains("Orra"), "no orra prompt before promise")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not orra.recruited and g.party_count() == 0, "no recruit before promise")
	# Promise made (#18): she waits at the ferry post.
	g.flags.chests.append("orra_ask_promised")
	await process_frame
	check(orra.visible, "orra visible after promise")
	check(g.nearby_prompt().contains("Walk with Orra"), "walk-with prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and g.party_count() == 1, "orra joins, party of two")
	check(g.current_companion() == orra, "orra is the companion")
	# Swap: a frog ally takes the slot, Orra waits at home.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(frog.home)
	check(g.nearby_prompt().contains("Swap:"), "swap prompt at frog")
	g.interact()
	g.hud.dialog_panel.hide()
	check(frog.recruited and not orra.recruited, "swap: frog in, orra out")
	check(orra.global_position.distance_to(orra.home) < 0.1, "orra waits at home")
	check(g.party_count() == 1, "still one companion after swap")
	# Swap back at the ferry, then dismiss at home.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(orra.home)
	check(g.nearby_prompt().contains("Swap: Orra walks"), "swap-back prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and not frog.recruited, "swap back to orra")
	check(frog.global_position.distance_to(frog.home) < 0.1, "frog waits at home")
	# Ward + Tide Mend target the most wounded friend (the hero).
	g.player.hp = g.player.max_hp * 0.4
	g.player.shield = 0.0
	g.combat.cast(orra, orra_def.abilities[1], null, 1.0)
	check(g.player.shield > 0.0, "reed wall shields most wounded")
	var hp_before: float = g.player.hp
	g.combat.cast(orra, orra_def.abilities[3], null, 1.0)
	check(g.player.hp > hp_before, "tide mend heals most wounded")
	g.player.hp = g.player.max_hp
	# Save/load keeps Orra as the one companion.
	check(g.save_game(), "save with orra")
	check(g.load_game(), "load with orra")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "orra", "orra survives save/load")
	# Dismiss at her home.
	orra = g.current_companion()
	g.dungeon._move(orra.home)
	orra.global_position = orra.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.party_count() == 0 and not orra.recruited, "dismissed at home")
	# Old save with a bigger party trims to one, nobody lost.
	var old := FileAccess.open(g.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify({"class": "hammer", "level": 5, "xp": 0, "flags": {"chests": ["orra_ask_promised"]}, "waystones": ["Chimecross"], "builds": {}, "pos": [0, 5], "party": ["priest", "archer", "orra"], "options": {}}))
	old.close()
	check(g.load_game() and g.party_count() == 1, "old bigger party trims to one")
	check(g.allies.size() >= 5, "nobody lost from roster")
	print("companion swap orra smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
