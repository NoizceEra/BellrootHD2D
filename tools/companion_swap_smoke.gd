extends SceneTree
## Companion swap depth (backlog #46 remainder): the mechanical swap
## already existed (one slot, gate-checked, outgoing sent home); this
## covers the missing moment -- farewell/waiting dialogue, a
## journal-free banner, the first-swap explanation recorded once in
## flags.chests, and transactional rollback when the save fails.
## Party-full gate: a gated companion cannot be swapped in before
## their gate key, and can once it is present. Both companions are
## preserved across swaps; no new top-level flags appear.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/companion_swap_smoke.gd
const Main = preload("res://main.tscn")
const Swap = preload("res://scripts/companion_swap.gd")
const Data = preload("res://scripts/data.gd")
const Store = preload("res://scripts/save_store.gd")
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

	# Module predicates and lines.
	check(Swap.is_swap("orra", "rook"), "orra->rook is a swap")
	check(not Swap.is_swap("", "rook"), "empty slot recruit is not a swap")
	check(not Swap.is_swap("orra", "orra"), "same companion is not a swap")
	check(not Swap.explained({"chests": []}), "unexplained before first swap")
	check(Swap.explained({"chests": [Swap.KEY]}), "explained after key")
	var first_line := Swap.farewell_line("Orra", "Rook", true)
	var later_line := Swap.farewell_line("Rook", "Orra", false)
	check(first_line.length() > 80 and first_line.contains("nobody is lost"),
		"first farewell explains nobody is lost")
	check(later_line.length() > 40 and later_line != first_line,
		"later farewell is its own shorter line")
	check(Swap.waiting_line("Rook").contains("lantern"), "waiting line ends on a light")
	check(Swap.banner_title("Rook").contains("Rook")
		and Swap.banner_sub("Orra").contains("Orra"), "banner names both companions")

	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("companion_swap_depth.json")
	g.new_game("bellstaff")
	g.started = true
	# Rook waits in Lebellia; reaching him means the capital arrival
	# film already played (else it locks input on teleport).
	g.flags["lebellia_intro_seen"] = true
	check(g.save_game(), "initial save")
	var orra: Node = null
	var rook: Node = null
	for a in g.allies:
		if a.class_id == "orra":
			orra = a
		elif a.class_id == "rook":
			rook = a
	check(orra != null and rook != null, "orra and rook allies exist")
	var roster_size: int = g.allies.size()

	# Fill the one slot with Orra (her gate promised).
	g.flags.chests.append("orra_ask_promised")
	for e in g.enemies:
		e.target = null
	g.dungeon._move(orra.home)
	await process_frame
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and g.party_count() == Data.PARTY_SIZE, "party full with orra")

	# Party-full gate: Rook cannot swap in before his gate key.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	await process_frame
	check(not g.nearby_prompt().contains("Rook"), "no rook swap prompt before gate")
	g.interact()
	g.hud.dialog_panel.hide()
	check(orra.recruited and not rook.recruited and g.party_count() == 1,
		"no swap before gate key, orra keeps walking")
	check(not Swap.KEY in g.flags.chests, "no explanation key before a swap")

	# Gate present: swap shows farewell dialogue + banner, once-keyed.
	g.flags.chests.append("lebellia_rook_met")
	await process_frame
	var flag_keys_before: Array = g.flags.keys()
	flag_keys_before.sort()
	check(g.nearby_prompt().contains("Swap: Rook walks"), "swap prompt once gate present")
	g.interact()
	check(rook.recruited and not orra.recruited and g.party_count() == 1,
		"swap: rook walks, orra waits")
	check(orra.global_position.distance_to(orra.home) < 0.1, "orra waits at home")
	check(g.hud.dialog_panel.visible and g.hud.dialog_name.text == "Orra"
		and g.hud.dialog_label.text == Swap.farewell_line("Orra", "Rook", true),
		"first-swap farewell dialogue shown")
	check(g.hud.banner_title.text == Swap.banner_title("Rook")
		and g.hud.banner_sub.text == Swap.banner_sub("Orra"), "swap banner shown")
	check(g.flags.chests.count(Swap.KEY) == 1, "explanation key recorded once")
	var flag_keys_after: Array = g.flags.keys()
	flag_keys_after.sort()
	check(flag_keys_after == flag_keys_before, "no new top-level flags")
	check(g.allies.size() == roster_size, "both companions preserved in roster")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and saved.party == ["rook"]
		and Swap.KEY in saved.flags.chests, "swap durable in save")
	g.hud.dialog_panel.hide()

	# Swap back: short farewell from Rook, key not duplicated.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(orra.home)
	check(g.nearby_prompt().contains("Swap: Orra walks"), "swap-back prompt")
	g.interact()
	check(orra.recruited and not rook.recruited and g.party_count() == 1,
		"swap back: orra walks, rook waits")
	check(rook.global_position.distance_to(rook.home) < 0.1, "rook waits at home")
	check(g.hud.dialog_panel.visible and g.hud.dialog_name.text == "Rook"
		and g.hud.dialog_label.text == Swap.farewell_line("Rook", "Orra", false),
		"later-swap farewell dialogue shown")
	check(g.flags.chests.count(Swap.KEY) == 1, "explanation key still once")
	g.hud.dialog_panel.hide()

	# Rollback: a save fault undoes the swap; nobody half-moves.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	check(orra.recruited and not rook.recruited and g.party_count() == 1,
		"failed save rolls swap back")
	check(not g.hud.dialog_panel.visible, "no farewell on rolled-back swap")
	saved = Store.read(g.save_path)
	check(saved is Dictionary and saved.party == ["orra"], "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(rook.recruited and not orra.recruited, "swap succeeds on retry")
	g.hud.dialog_panel.hide()

	# Dismiss at home: waiting dialogue + banner, companion preserved.
	for e in g.enemies:
		e.target = null
	g.dungeon._move(rook.home)
	rook.global_position = rook.home
	check(g.nearby_prompt().contains("waits here"), "dismiss prompt at home")
	g.interact()
	check(g.party_count() == 0 and not rook.recruited, "dismissed at home")
	check(g.hud.dialog_panel.visible and g.hud.dialog_name.text == "Rook"
		and g.hud.dialog_label.text == Swap.waiting_line("Rook"),
		"waiting dialogue shown")
	check(g.allies.size() == roster_size, "nobody lost after dismiss")
	g.hud.dialog_panel.hide()

	print("companion swap smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
