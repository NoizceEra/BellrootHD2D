extends SceneTree
## Quillan the Starwright (id vega) (backlog #51): fifth species companion,
## gated on her ask-to-walk at the Cloudgrove archive roost
## (cloudgrove_owl_wayfinder_ask, #22), waits east of the roost,
## swaps with Orra in the one party-of-two slot, Chart of Small
## Hours slows a foe, Starlight shields the party, Mark breaks,
## save/load keeps her.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_vega_smoke.gd
const Main = preload("res://main.tscn")
const Data = preload("res://scripts/data.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMPANION_VEGA_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var vega_def: Dictionary = Data.COMPANIONS.get("vega", {})
	check(vega_def.get("title", "") == "Starwright", "vega is the Starwright")
	check(not Data.CLASSES.has("vega"), "vega is not a playable calling")
	check(vega_def.get("gate", "") == "cloudgrove_owl_wayfinder_ask", "gated on the ask-to-walk promise")
	var kinds: Array = vega_def.abilities.map(func(a): return a.kind)
	check(kinds == ["bolt", "party_shield", "dash", "nova"], "starwright kit kinds")
	check(vega_def.abilities[3].get("status", "") == "slow", "chart of small hours slows a foe")
	check(vega_def.abilities[0].dmg <= 10, "mark within ~60% guardrail")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("companion_vega.json")
	g.new_game("bellstaff")
	g.started = true
	# Reaching Quillan means every arrival film already played.
	g.flags["lebellia_intro_seen"] = true
	g.flags["chimecross_intro_seen"] = true
	g.flags["cloudgrove_intro_seen"] = true
	check(g.save_game(), "initial save")
	var vega: Node = null
	var orra: Node = null
	for a in g.allies:
		if a.class_id == "vega":
			vega = a
		elif a.class_id == "orra":
			orra = a
	check(vega != null, "vega ally exists")
	check(orra != null, "orra ally exists")
	# Before the promise she is offstage: no prompt, no recruit.
	g.dungeon._move(vega.home)
	await process_frame
	check(not vega.visible, "vega hidden before the promise")
	check(not g.nearby_prompt().contains("Quillan"), "no vega prompt before the promise")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not vega.recruited and g.party_count() == 0, "no recruit before the promise")
	# The ask-to-walk (#22): she waits east of the roost.
	g.flags.chests.append("cloudgrove_owl_wayfinder_ask")
	g.flags.chests.append("orra_ask_promised")
	await process_frame
	check(vega.visible, "vega visible after the promise")
	g.dungeon._move(vega.home)
	check(g.nearby_prompt().contains("Walk with Quillan"), "walk-with prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(vega.recruited and g.party_count() == 1, "vega joins, party of two")
	check(g.current_companion() == vega, "vega is the companion")
	# Swap: Orra takes the slot, Quillan waits east of the roost.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(orra.home)
	check(g.nearby_prompt().contains("Swap: Orra walks"), "swap prompt at orra")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and not vega.recruited, "swap: orra in, vega out")
	check(vega.global_position.distance_to(vega.home) < 0.1, "vega waits east of the roost")
	check(g.party_count() == 1, "still one companion after swap")
	# Swap back, then kit checks.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(vega.home)
	vega.global_position = vega.home
	check(g.nearby_prompt().contains("Swap: Quillan walks"), "swap-back prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(vega.recruited and not orra.recruited, "swap back to vega")
	g.player.shield = 0.0
	g.combat.cast(vega, vega_def.abilities[1], null, 1.0)
	check(g.player.shield > 0.0, "starlight shields the party")
	var foe: Node = null
	for e in g.enemies:
		if e.alive:
			foe = e
			break
	check(foe != null, "a foe exists for the chart")
	if foe != null:
		foe.global_position = vega.global_position + Vector3(1.2, 0, 0)
		var foe_hp: float = foe.hp
		g.combat.cast(vega, vega_def.abilities[3], foe, 1.0)
		check(foe.has_status("slow"), "chart of small hours slows the foe")
		check(foe.hp < foe_hp, "chart still deals damage")
		g.combat.cast(vega, vega_def.abilities[0], foe, 1.0)
		for i in 90:
			await process_frame
			if foe.has_status("break"):
				break
		check(foe.has_status("break"), "mark breaks the foe")
	# Save/load keeps Quillan as the one companion.
	check(g.save_game(), "save with vega")
	check(g.load_game(), "load with vega")
	check(g.party_count() == 1 and g.current_companion() != null and g.current_companion().class_id == "vega", "vega survives save/load")
	# Dismiss at her home east of the roost.
	vega = g.current_companion()
	check(vega != null, "companion present for dismiss")
	if vega == null:
		print("companion vega smoke: %d checks, failures: %d" % [checks, failures])
		quit(1)
		return
	g.dungeon._move(vega.home)
	vega.global_position = vega.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.party_count() == 0 and not vega.recruited, "dismissed at home")
	print("companion vega smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
