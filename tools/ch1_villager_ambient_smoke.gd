extends SceneTree
## Villager perfect-morning ambient (Prologue P-01 / Ch I, backlog #5):
## six Chimecross villagers show a first-visit morning line, a gentler
## second-visit noticing variant, then settle back to their ordinary
## line. State is flags.chests string keys only (no save-format
## change), committed transactionally with rollback on save fault, no
## reward. Legacy saves without the keys load and start at "first".
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch1_villager_ambient_smoke.gd
const Main = preload("res://main.tscn")
const Morning = preload("res://scripts/villager_morning.gd")
const Items = preload("res://scripts/items.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("VILLAGER_MORNING_FAIL " + label)
		print("FAIL ", label)

func _label_texts(node: Node, out: Array) -> void:
	if node is Label:
		out.append(node.text)
	for child in node.get_children():
		_label_texts(child, out)

func _window_shows(g: Node, needle: String) -> bool:
	var texts: Array = []
	_label_texts(g.hud.windows.body, texts)
	for t in texts:
		if needle in t:
			return true
	return false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("villager_morning.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Every ambient villager is a real Chimecross NPC with both lines.
	check(Morning.LINES.size() == 6, "six villagers")
	for npc in Morning.LINES:
		check(Items.NPCS.has(npc), "npc exists " + npc)
		check(Morning.LINES[npc].first.length() > 40, "first line " + npc)
		check(Morning.LINES[npc].again.length() > 40, "again line " + npc)
		check(Morning.LINES[npc].first != Morning.LINES[npc].again, "variants differ " + npc)
		check(Morning.stage(g.flags, npc) == "first", "starts at first " + npc)
	check(Morning.stage(g.flags, "lantern-keeper") == "", "non-ambient npc untouched")
	check(Morning.stage(g.flags, "no-such-npc") == "", "unknown npc untouched")

	# First visit through the real talk window: line renders under the
	# ordinary line, key commits and is durable.
	g.hud.windows.talk("street-gardener")
	check(Morning.pending("street-gardener") == Morning.LINES["street-gardener"].first, "first line pending")
	check(_window_shows(g, "every bellflower open at once"), "first line rendered in talk window")
	check(_window_shows(g, Items.NPCS["street-gardener"].line), "ordinary line still rendered")
	check(Morning.first_key("street-gardener") in g.flags.chests, "first key committed")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and Morning.first_key("street-gardener") in saved.flags.chests, "first key durable in save")
	g.hud.windows.close()

	# Redraws within a conversation never advance the visit.
	g.hud.windows.talk("street-gardener")
	check(Morning.pending("street-gardener") == Morning.LINES["street-gardener"].again, "second visit variant")
	g.hud.windows.redraw()
	check(Morning.pending("street-gardener") == Morning.LINES["street-gardener"].again, "redraw does not advance visit")
	check(_window_shows(g, "same three bees"), "second line rendered")
	check(Morning.again_key("street-gardener") in g.flags.chests, "again key committed")
	g.hud.windows.close()

	# Third visit: settled, ordinary line alone, no duplicate keys.
	g.hud.windows.talk("street-gardener")
	check(Morning.pending("street-gardener") == "", "third visit settled")
	check(not _window_shows(g, "same three bees"), "no ambient line on third visit")
	check(g.flags.chests.count(Morning.first_key("street-gardener")) == 1, "no duplicate first key")
	check(g.flags.chests.count(Morning.again_key("street-gardener")) == 1, "no duplicate again key")
	g.hud.windows.close()
	check(int(g.flags.coins) == coins, "no coin reward")

	# Save fault: line still shows, key rolls back, retry commits.
	check(g.save_game(), "pre-fault checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	var line: String = Morning.visit(g, "barley")
	check(line == Morning.LINES["barley"].first, "line shows despite save fault")
	check(not Morning.first_key("barley") in g.flags.chests, "key rolled back on save fault")
	saved = Store.read(g.save_path)
	check(saved is Dictionary and not Morning.first_key("barley") in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	check(Morning.visit(g, "barley") == Morning.LINES["barley"].first, "first line offered again after fault")
	check(Morning.first_key("barley") in g.flags.chests, "key committed on retry")

	# Remaining villagers cycle first -> again -> settled independently.
	for npc in ["market-runner", "puddle", "hopper", "ledger"]:
		check(Morning.visit(g, npc) == Morning.LINES[npc].first, "first " + npc)
		check(Morning.visit(g, npc) == Morning.LINES[npc].again, "again " + npc)
		check(Morning.visit(g, npc) == "", "settled " + npc)
	check(Morning.visit(g, "barley") == Morning.LINES["barley"].again, "barley second visit")
	check(Morning.visit(g, "barley") == "", "barley settled")

	# Legacy save without any morning keys loads; visits start at first.
	for npc in Morning.LINES:
		g.flags.chests.erase(Morning.first_key(npc))
		g.flags.chests.erase(Morning.again_key(npc))
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Morning.stage(g.flags, "ledger") == "first", "legacy save starts at first")

	print("villager morning smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
