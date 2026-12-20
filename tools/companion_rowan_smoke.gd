extends SceneTree
## Rowan the Road Scout: third species companion, gated on his
## goodbye-and-hello beat east of the Outer Watch post
## (plains_rowan_companion_seen, #43), waits down the east road,
## swaps with Rook in the one party-of-two slot, Two Rings slows
## a foe, Lantern Held High shields the party, save/load keeps him.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_rowan_smoke.gd -- --qa-underroot-charter --qa-underroot-routes --qa-great-plains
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
	var rowan_def: Dictionary = Data.COMPANIONS.get("rowan", {})
	check(rowan_def.get("title", "") == "Road Scout", "rowan is the Road Scout")
	check(not Data.CLASSES.has("rowan"), "rowan is not a playable calling")
	check(rowan_def.get("gate", "") == "plains_rowan_companion_seen", "gated on goodbye and hello")
	var kinds: Array = rowan_def.abilities.map(func(a): return a.kind)
	check(kinds == ["bolt", "party_shield", "dash", "nova"], "road scout kit kinds")
	check(rowan_def.abilities[3].get("status", "") == "slow", "two rings slows a foe")
	check(rowan_def.abilities[0].dmg <= 10, "waymark shot within ~60% guardrail")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started = true
	# Reaching Rowan means every arrival film already played.
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	# Plains eligibility fixture (plains_watch_smoke precedent):
	# reaching Rowan's gate means the charter/act chain is done.
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "share"}
	check(g.plains_allowed(), "plains allowed in fixture")
	check(g.save_game(), "initial save")
	var rowan: Node = null
	var rook: Node = null
	for a in g.allies:
		if a.class_id == "rowan":
			rowan = a
		elif a.class_id == "rook":
			rook = a
	check(rowan != null, "rowan ally exists")
	check(rook != null, "rook ally exists")
	# Before goodbye and hello he is offstage: no prompt, no recruit.
	g.dungeon._move(rowan.home)
	await process_frame
	check(not rowan.visible, "rowan hidden before the beat")
	check(not g.nearby_prompt().contains("Rowan"), "no rowan prompt before the beat")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not rowan.recruited and g.party_count() == 0, "no recruit before the beat")
	# Goodbye and hello (#43): he waits down the east road to walk.
	g.flags.chests.append("plains_rowan_companion_seen")
	g.flags.chests.append("lebellia_rook_met")
	await process_frame
	check(rowan.visible, "rowan visible after the beat")
	g.dungeon._move(rowan.home)
	check(g.nearby_prompt().contains("Walk with Rowan"), "walk-with prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rowan.recruited and g.party_count() == 1, "rowan joins, party of two")
	check(g.current_companion() == rowan, "rowan is the companion")
	# Swap: Rook takes the slot, Rowan waits on the east road.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	check(g.nearby_prompt().contains("Swap: Rook walks"), "swap prompt at rook")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rook.recruited and not rowan.recruited, "swap: rook in, rowan out")
	check(rowan.global_position.distance_to(rowan.home) < 0.1, "rowan waits on the east road")
	check(g.party_count() == 1, "still one companion after swap")
	# Swap back, then kit checks.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rowan.home)
	rowan.global_position = rowan.home
	check(g.nearby_prompt().contains("Swap: Rowan walks"), "swap-back prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(rowan.recruited and not rook.recruited, "swap back to rowan")
	g.player.shield = 0.0
	g.combat.cast(rowan, rowan_def.abilities[1], null, 1.0)
	check(g.player.shield > 0.0, "lantern held high shields the party")
	var foe: Node = null
	for e in g.enemies:
		if e.alive:
			foe = e
			break
	check(foe != null, "a foe exists for two rings")
	if foe != null:
		foe.global_position = rowan.global_position + Vector3(1.2, 0, 0)
		var foe_hp: float = foe.hp
		g.combat.cast(rowan, rowan_def.abilities[3], foe, 1.0)
		check(foe.has_status("slow"), "two rings slows the foe")
		check(foe.hp < foe_hp, "two rings still rings for damage")
	# Save/load keeps Rowan as the one companion.
	check(g.save_game(), "save with rowan")
	check(g.load_game(), "load with rowan")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "rowan", "rowan survives save/load")
	# Dismiss at his home on the east road.
	rowan = g.current_companion()
	check(rowan != null, "companion present for dismiss")
	if rowan == null:
		print("companion rowan smoke: %d checks, failures: %d" % [checks, failures])
		quit(1)
		return
	g.dungeon._move(rowan.home)
	rowan.global_position = rowan.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.party_count() == 0 and not rowan.recruited, "dismissed at home")
	print("companion rowan smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
