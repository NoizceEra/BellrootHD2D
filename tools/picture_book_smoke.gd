extends SceneTree
## Picture-book pages framework + Ch II set (backlog #44): 24 slots
## (6 per chapter II-V), Ch II pages unlock only on their existing
## beat keys, reading marks read once transactionally, reread works,
## locked/unwritten pages are never offered, no new top-level flags,
## no mystery terms in any narration.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/picture_book_smoke.gd
const Main = preload("res://main.tscn")
const Book = preload("res://scripts/picture_book.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PICTURE_BOOK_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# --- Framework shape (pure logic, no scene needed) ---
	check(Book.PAGES.size() == 24, "24 page slots")
	var per_chapter := {}
	var ids := {}
	for page in Book.PAGES:
		per_chapter[page.chapter] = int(per_chapter.get(page.chapter, 0)) + 1
		check(not ids.has(page.id), "unique page id " + str(page.id))
		ids[page.id] = true
		check(str(page.title) != "", "titled slot " + str(page.id))
	for chapter in [2, 3, 4, 5]:
		check(int(per_chapter.get(chapter, 0)) == 6,
			"6 slots chapter " + str(chapter))
	var ch2_written := 0
	for page in Book.PAGES:
		if page.chapter == 2:
			check(page.written, "ch2 page written " + str(page.id))
			check(page.lines.size() >= 4, "ch2 narration lines " + str(page.id))
			check(str(page.unlock) != "" or page.unlock is Array,
				"ch2 unlock key " + str(page.id))
			ch2_written += 1
		else:
			check(not page.written, "later slot unwritten " + str(page.id))
	check(ch2_written == 6, "ch2 set complete")

	# No mystery terms anywhere in written narration or framing text.
	var all_text := Book.BLANK_LINE
	for page in Book.PAGES:
		all_text += " " + Book.narration(page)
	for term in ["XII", "Listener", "wall builder", "energy source",
			"Chorling origin", "made the Bell", "crack in the Bell"]:
		check(not term in all_text, "no mystery term: " + term)

	# Unlock logic: locked without the beat, unlocked with it,
	# any-of for the tie/free page, unwritten never offered.
	var empty := {"chests": []}
	check(Book.next_unread(empty).is_empty(), "nothing unlocked on fresh flags")
	var kettle: Dictionary = Book.page_by_id("ch2_kettle")
	check(not Book.is_unlocked(kettle, empty), "kettle locked pre-beat")
	check(Book.is_unlocked(kettle, {"chests": ["willowmere_kettle_wait"]}),
		"kettle unlocked by beat key")
	var ribbons: Dictionary = Book.page_by_id("ch2_ribbons")
	check(Book.is_unlocked(ribbons, {"chests": ["cloudgrove_aftermath_tie"]}),
		"ribbons unlock on tie")
	check(Book.is_unlocked(ribbons, {"chests": ["cloudgrove_aftermath_free"]}),
		"ribbons unlock on free")
	check(not Book.is_unlocked(ribbons, empty), "ribbons locked pre-choice")
	var all_beats := {"chests": ["lebellia_rook_met", "underroot_hushbell_seen",
		"plains_bridge_held"]}
	check(Book.next_unread(all_beats).is_empty(),
		"unwritten later pages never offered")
	check(Book.next_unread({"chests": "broken"}).is_empty(),
		"malformed chests read as locked")
	check(Book.read_key("ch2_kettle") == "picture_page_ch2_kettle_read",
		"read key pattern")

	# --- In-game flow at the story circle ---
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("picture_book.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	var top_keys_before: Array = g.flags.keys().duplicate()
	top_keys_before.sort()

	g.dungeon._move(Book.CIRCLE_AT)
	check(g.nearby_prompt().contains("picture book"), "blank book prompt")
	g.interact()
	check(g.hud.dialog_panel.visible, "blank pages dialogue shown")
	check(g.hud.dialog_label.text == Book.BLANK_LINE, "blank line pre-unlock")
	g.hud.dialog_panel.hide()
	check(Book.latest_read(g.flags).is_empty(), "nothing read pre-unlock")

	# Unlock two Ch II pages out of order; reading takes reading order.
	g.flags.chests.append("willowmere_quiet_chorus")
	g.flags.chests.append("willowmere_kettle_wait")
	check(g.nearby_prompt().contains("new picture-book page"),
		"new page prompt after beats")
	check(g.save_game(), "pre-read checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK,
		"inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Book.read_key("ch2_kettle") in g.flags.chests,
		"read rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary
		and not Book.read_key("ch2_kettle") in saved.flags.chests,
		"prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK,
		"remove save fault")

	g.interact()
	check(Book.read_key("ch2_kettle") in g.flags.chests, "kettle page read")
	check(g.hud.dialog_name.text.contains("Kettle"), "kettle page title shown")
	check(g.hud.dialog_label.text == Book.narration(kettle),
		"kettle narration shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary
		and Book.read_key("ch2_kettle") in saved.flags.chests,
		"read durable in save")

	# Tide-letter page still locked (beat not done): next is chorus.
	check(str(Book.next_unread(g.flags).id) == "ch2_quiet_chorus",
		"locked tide page skipped in order")
	g.interact()
	check(Book.read_key("ch2_quiet_chorus") in g.flags.chests,
		"chorus page read next")
	g.hud.dialog_panel.hide()
	check(Book.next_unread(g.flags).is_empty(), "caught up after two pages")
	check(g.flags.chests.count(Book.read_key("ch2_kettle")) == 1,
		"no duplicate read key")

	# Reread shows the latest read page, commits nothing new.
	var chest_count: int = g.flags.chests.size()
	g.interact()
	check(g.hud.dialog_name.text.contains("Quiet Chorus"), "reread latest page")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.size() == chest_count, "reread commits nothing")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Existing-save safety: no new top-level flags; legacy-shaped
	# save (no picture keys) loads and the book still works.
	var top_keys_after: Array = g.flags.keys().duplicate()
	top_keys_after.sort()
	check(top_keys_after == top_keys_before, "no new top-level flags")
	for page in Book.PAGES:
		g.flags.chests.erase(Book.read_key(str(page.id)))
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(str(Book.next_unread(g.flags).id) == "ch2_kettle",
		"pages re-offered on legacy save")

	print("picture book smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
