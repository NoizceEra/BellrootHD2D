extends SceneTree
## Picture-book pages framework + Ch II-III sets (backlog #44): 24 slots
## (6 per chapter II-V), Ch II-III pages unlock only on their existing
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
	var ch3_written := 0
	for page in Book.PAGES:
		if page.chapter == 2:
			check(page.written, "ch2 page written " + str(page.id))
			check(page.lines.size() >= 4, "ch2 narration lines " + str(page.id))
			check(str(page.unlock) != "" or page.unlock is Array,
				"ch2 unlock key " + str(page.id))
			ch2_written += 1
		elif page.chapter == 3:
			check(page.written, "ch3 page written " + str(page.id))
			check(page.lines.size() == 6, "ch3 six lines " + str(page.id))
			check(str(page.unlock) != "", "ch3 unlock key " + str(page.id))
			var last := str(page.lines[page.lines.size() - 1]).to_lower()
			check("lantern" in last or "lamp" in last or "light" in last
				or "lit" in last, "ch3 ends on a light " + str(page.id))
			ch3_written += 1
		else:
			check(not page.written, "later slot unwritten " + str(page.id))
			check(page.lines.is_empty(), "later slot no lines " + str(page.id))
	check(ch2_written == 6, "ch2 set complete")
	check(ch3_written == 6, "ch3 set complete")

	# No mystery terms anywhere in written narration or framing text.
	var all_text := Book.BLANK_LINE
	for page in Book.PAGES:
		all_text += " " + Book.narration(page)
	for term in ["XII", "Listener", "wall builder", "energy source",
			"Chorling origin", "made the Bell", "crack in the Bell",
			"who sent the", "sender was", "caged Chorling",
			"owned Chorling", "Sedge is dead", "Sedge died"]:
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
	var all_beats := {"chests": ["underroot_hushbell_seen",
		"plains_bridge_held", "lebellia_underroot_lift_descended",
		"underroot_two_schools_heard", "underroot_chalk_hand_seen",
		"underroot_lantern_vault_seen", "underroot_unaa_wakes_heard",
		"plains_waystation_lantern_seen", "plains_court_proof_seen",
		"plains_rowan_companion_seen"]}
	check(Book.next_unread(all_beats).is_empty(),
		"unwritten ch4/ch5 pages never offered")

	# Ch III gating: each page locked pre-beat, unlocked by its own
	# key alone, and ordered after every Ch II page.
	var ch3_keys := {
		"ch3_petition": "lebellia_talla_petition_heard",
		"ch3_hearing": "lebellia_hearing_spoke_many",
		"ch3_ledger": "lebellia_ledger_leaf_read",
		"ch3_rat_post": "lebellia_rat_post_seal_found",
		"ch3_rook": "lebellia_rook_met",
		"ch3_northwatch": "lebellia_northwatch_road_open"}
	var order: Array = []
	for page in Book.PAGES:
		order.append(str(page.id))
	check(order.find("ch3_petition") > order.find("ch2_ribbons"),
		"ch3 ordered after ch2")
	for page_id in ch3_keys:
		var page: Dictionary = Book.page_by_id(page_id)
		if page_id == "ch3_hearing":
			check(page.unlock == ["lebellia_hearing_spoke_one",
				"lebellia_hearing_spoke_many"], "ch3 hearing any-side unlock")
			check(Book.is_unlocked(page,
				{"chests": ["lebellia_hearing_spoke_one"]}),
				"ch3 hearing unlocked spoke_one side too")
		else:
			check(str(page.unlock) == ch3_keys[page_id],
				"ch3 real unlock key " + page_id)
		check(not Book.is_unlocked(page, empty), "ch3 locked pre-beat " + page_id)
		check(Book.is_unlocked(page, {"chests": [ch3_keys[page_id]]}),
			"ch3 unlocked by beat " + page_id)
		check(str(Book.next_unread({"chests": [ch3_keys[page_id]]}).id) == page_id,
			"ch3 offered alone " + page_id)
	# All Ch III beats at once: reading order starts at petition,
	# and a read petition advances to the hearing page.
	var ch3_all := {"chests": ch3_keys.values()}
	check(str(Book.next_unread(ch3_all).id) == "ch3_petition",
		"ch3 reading order starts petition")
	ch3_all.chests.append(Book.read_key("ch3_petition"))
	check(str(Book.next_unread(ch3_all).id) == "ch3_hearing",
		"ch3 read marking advances order")
	check(Book.is_read(Book.page_by_id("ch3_petition"), ch3_all),
		"ch3 petition marked read")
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

	# Ch III in-game: unlock rook before petition; reading order
	# still offers petition first, then rook (locked pages skipped).
	g.flags.chests.append("lebellia_rook_met")
	g.flags.chests.append("lebellia_talla_petition_heard")
	check(str(Book.next_unread(g.flags).id) == "ch3_petition",
		"ch3 petition before rook in game")
	g.interact()
	check(Book.read_key("ch3_petition") in g.flags.chests,
		"ch3 petition read marked")
	check(g.hud.dialog_name.text.contains("Petition"),
		"ch3 petition title shown")
	g.hud.dialog_panel.hide()
	check(str(Book.next_unread(g.flags).id) == "ch3_rook",
		"ch3 locked hearing/ledger/rat-post skipped")
	g.interact()
	check(Book.read_key("ch3_rook") in g.flags.chests, "ch3 rook read marked")
	check(g.hud.dialog_name.text.contains("Rook"), "ch3 rook title shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary
		and Book.read_key("ch3_rook") in saved.flags.chests,
		"ch3 read durable in save")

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
