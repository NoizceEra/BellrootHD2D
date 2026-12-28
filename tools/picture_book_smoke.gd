extends SceneTree
## Picture-book pages framework + Ch II-V sets (backlog #44): 24 pages
## (6 per chapter II-V, all written), pages unlock only on their
## existing beat keys, reading marks read once transactionally (with
## rollback on save fault), reread works, locked pages are never
## offered, no new top-level flags, no mystery terms in any narration.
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
	var written_per_chapter := {}
	var total_written := 0
	for page in Book.PAGES:
		var tag := "ch" + str(page.chapter) + " " + str(page.id)
		check(page.written, tag + " page written")
		check(page.lines.size() == 6, tag + " six lines")
		check(str(page.unlock) != "" or page.unlock is Array,
			tag + " unlock key")
		var last := str(page.lines[page.lines.size() - 1]).to_lower()
		check("lantern" in last or "lamp" in last or "light" in last
			or "lit" in last, tag + " ends on a light")
		for line in page.lines:
			check(str(line) != "", tag + " no blank line")
		written_per_chapter[page.chapter] = \
			int(written_per_chapter.get(page.chapter, 0)) + 1
		total_written += 1
	for chapter in [2, 3, 4, 5]:
		check(int(written_per_chapter.get(chapter, 0)) == 6,
			"ch" + str(chapter) + " set complete")
	check(total_written == 24, "all 24 pages written")

	# No mystery terms anywhere in written narration or framing text.
	var all_text := Book.BLANK_LINE + " " + Book.COMPLETE_LINE
	for page in Book.PAGES:
		all_text += " " + Book.narration(page)
	for term in ["XII", "Listener", "wall builder", "energy source",
			"Chorling origin", "made the Bell", "crack in the Bell",
			"who sent the", "sender was", "caged Chorling",
			"owned Chorling", "Sedge is dead", "Sedge died"]:
		check(not term in all_text, "no mystery term: " + term)

	# Unlock logic: locked without the beat, unlocked with it,
	# any-of for the tie/free page, locked pages never offered.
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
		"plains_rowan_companion_seen", "chimecross_wren_letter_seen"]}
	check(str(Book.next_unread(all_beats).id) == "ch4_lift",
		"ch4/ch5 beats offer ch4 lift first in reading order")

	# C02.4: legacy letter-only saves may have never witnessed the optional bridge scene.
	var last_page := Book.page_by_id("ch5_last_page")
	var letter_page := Book.page_by_id("ch5_road_home")
	var letter_flags := {"chests": ["chimecross_wren_letter_seen"]}
	var bridge_flags := {"chests": ["chimecross_wren_letter_seen", "plains_bridge_held"]}
	check(Book.narration(letter_page).contains("I met Rowan beyond the Tree.")
		and Book.narration(letter_page).contains("I found Sedge's lantern still lit"),
		"archive letter uses earned first-person lines")
	check(not Book.narration(last_page, letter_flags).contains("whose far beacon is lit"),
		"legacy letter-only closing page does not claim the bridge held")
	check(Book.narration(last_page, bridge_flags).contains("whose far beacon is lit"),
		"bridge witness receives the earned beacon line")
	check(not Book.narration(last_page, letter_flags).contains("whose far beacon is lit"),
		"rendering the witnessed variant did not mutate the shared page")
	check(Book.narration(last_page, {}) == Book.narration(last_page, letter_flags),
		"unknown flag context remains conservative")
	check(letter_flags.chests.size() == 1 and bridge_flags.chests.size() == 2,
		"presentation leaves progression untouched")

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
	# Ch IV/V gating: each page locked pre-beat, unlocked by its own
	# real beat key alone, ordered after every Ch III page. The final
	# two Ch V pages share the Wren-letter key: road home is offered
	# first, the last page only once road home is read.
	var ch45_keys := {
		"ch4_lift": "lebellia_underroot_lift_descended",
		"ch4_hushbell": "underroot_hushbell_seen",
		"ch4_two_schools": "underroot_two_schools_heard",
		"ch4_chalk_hand": "underroot_chalk_hand_seen",
		"ch4_lantern_vault": "underroot_lantern_vault_seen",
		"ch4_unaa": "underroot_unaa_wakes_heard",
		"ch5_waystation": "plains_waystation_lantern_seen",
		"ch5_court": "plains_court_proof_seen",
		"ch5_rowan": "plains_rowan_companion_seen",
		"ch5_bridge": "plains_bridge_held",
		"ch5_road_home": "chimecross_wren_letter_seen",
		"ch5_last_page": "chimecross_wren_letter_seen"}
	check(order.find("ch4_lift") > order.find("ch3_northwatch"),
		"ch4 ordered after ch3")
	check(order.find("ch5_waystation") > order.find("ch4_unaa"),
		"ch5 ordered after ch4")
	check(order.find("ch5_last_page") == order.size() - 1,
		"last page is last in reading order")
	for page_id in ch45_keys:
		var page: Dictionary = Book.page_by_id(page_id)
		check(str(page.unlock) == ch45_keys[page_id],
			"ch4/ch5 real unlock key " + page_id)
		check(not Book.is_unlocked(page, empty),
			"ch4/ch5 locked pre-beat " + page_id)
		check(Book.is_unlocked(page, {"chests": [ch45_keys[page_id]]}),
			"ch4/ch5 unlocked by beat " + page_id)
		if page_id != "ch5_last_page":
			check(str(Book.next_unread(
				{"chests": [ch45_keys[page_id]]}).id) == page_id,
				"ch4/ch5 offered alone " + page_id)
	var wren_only := {"chests": ["chimecross_wren_letter_seen"]}
	check(str(Book.next_unread(wren_only).id) == "ch5_road_home",
		"wren beat offers road home before last page")
	wren_only.chests.append(Book.read_key("ch5_road_home"))
	check(str(Book.next_unread(wren_only).id) == "ch5_last_page",
		"last page offered after road home read")
	wren_only.chests.append(Book.read_key("ch5_last_page"))
	check(Book.next_unread(wren_only).is_empty(),
		"book caught up after last page")
	# All Ch IV/V beats at once: reading order walks lift -> hushbell,
	# and reading every page in order exhausts the book exactly once.
	var ch45_all := {"chests": []}
	for key in ch45_keys.values():
		if not key in ch45_all.chests:
			ch45_all.chests.append(key)
	check(str(Book.next_unread(ch45_all).id) == "ch4_lift",
		"ch4/ch5 reading order starts at lift")
	var walked: Array = []
	while not Book.next_unread(ch45_all).is_empty():
		var nxt: Dictionary = Book.next_unread(ch45_all)
		walked.append(str(nxt.id))
		ch45_all.chests.append(Book.read_key(str(nxt.id)))
	check(walked.size() == 12, "ch4/ch5 walk reads 12 pages")
	check(walked[0] == "ch4_lift" and walked[5] == "ch4_unaa"
		and walked[6] == "ch5_waystation"
		and walked[11] == "ch5_last_page",
		"ch4/ch5 walk order lift..unaa..waystation..last page")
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

	# Ch IV/V in-game: unlock Unaa before the lift; reading order
	# still offers the lift first. A save fault rolls the read back.
	g.flags.chests.append("underroot_unaa_wakes_heard")
	g.flags.chests.append("lebellia_underroot_lift_descended")
	check(str(Book.next_unread(g.flags).id) == "ch4_lift",
		"ch4 lift before unaa in game")
	check(g.save_game(), "ch4 pre-read checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK,
		"inject ch4 save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Book.read_key("ch4_lift") in g.flags.chests,
		"ch4 read rolled back on save fault")
	saved = Store.read(g.save_path)
	check(saved is Dictionary
		and not Book.read_key("ch4_lift") in saved.flags.chests,
		"ch4 prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK,
		"remove ch4 save fault")
	g.interact()
	check(Book.read_key("ch4_lift") in g.flags.chests, "ch4 lift read marked")
	check(g.hud.dialog_name.text.contains("Down the Lift"),
		"ch4 lift title shown")
	check(g.hud.dialog_label.text == Book.narration(
		Book.page_by_id("ch4_lift")), "ch4 lift narration shown")
	g.hud.dialog_panel.hide()
	check(str(Book.next_unread(g.flags).id) == "ch4_unaa",
		"ch4 locked middle pages skipped in game")
	g.interact()
	check(Book.read_key("ch4_unaa") in g.flags.chests, "ch4 unaa read marked")
	check(g.hud.dialog_name.text.contains("Unaa"), "ch4 unaa title shown")
	g.hud.dialog_panel.hide()

	# Ch V finale in-game: the Wren beat offers road home, then the
	# last page; reread then shows the last page and commits nothing.
	g.flags.chests.append("chimecross_wren_letter_seen")
	check(str(Book.next_unread(g.flags).id) == "ch5_road_home",
		"ch5 road home offered in game")
	g.interact()
	check(Book.read_key("ch5_road_home") in g.flags.chests,
		"ch5 road home read marked")
	check(g.hud.dialog_name.text.contains("Road Home"),
		"ch5 road home title shown")
	g.hud.dialog_panel.hide()
	check(str(Book.next_unread(g.flags).id) == "ch5_last_page",
		"ch5 last page next in game")
	g.interact()
	check(Book.read_key("ch5_last_page") in g.flags.chests,
		"ch5 last page read marked")
	check(g.hud.dialog_name.text.contains("Last Page"),
		"ch5 last page title shown")
	check(not g.hud.dialog_label.text.contains("whose far beacon is lit"),
		"actual legacy last-page HUD has no false bridge claim")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Book.read_key("ch5_last_page")) == 1,
		"no duplicate last-page read key")
	saved = Store.read(g.save_path)
	check(saved is Dictionary
		and Book.read_key("ch5_last_page") in saved.flags.chests,
		"ch5 last page read durable in save")
	var chest_count_v: int = g.flags.chests.size()
	g.interact()
	check(g.hud.dialog_name.text.contains("Last Page"),
		"reread shows last page")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.size() == chest_count_v,
		"ch5 reread commits nothing")
	# Same read key, later earned bridge scene: rereading updates presentation only.
	g.flags.chests.append("plains_bridge_held")
	g.flags.chests.append(Book.read_key("ch5_bridge"))
	var bridge_read_count: int = g.flags.chests.size()
	g.interact()
	check(g.hud.dialog_label.text.contains("whose far beacon is lit"),
		"actual last-page reread reflects earned bridge witness")
	check(g.flags.chests.size() == bridge_read_count,
		"bridge variant does not add progression or read keys")
	g.hud.dialog_panel.hide()
	g.flags.chests.erase("plains_bridge_held")
	g.flags.chests.erase(Book.read_key("ch5_bridge"))


	# Completion beat: 23/24 read is not complete; reading the last
	# page in game appends the coda, prompt reports completion, and
	# rereading keeps the coda without committing anything new.
	g.flags.chests.erase(Book.read_key("ch5_last_page"))
	for page in Book.PAGES:
		if str(page.id) != "ch5_last_page" \
				and not Book.read_key(str(page.id)) in g.flags.chests:
			g.flags.chests.append(Book.read_key(str(page.id)))
	g.flags.chests.append("chimecross_wren_letter_seen")
	check(Book.read_count(g.flags) == 23, "read_count 23 of 24")
	check(not Book.all_read(g.flags), "not all read at 23")
	check(str(Book.next_unread(g.flags).id) == "ch5_last_page",
		"last page is next unread")
	check(g.nearby_prompt().contains("23/24 read"),
		"prompt shows reading progress")
	g.interact()
	check(Book.read_count(g.flags) == 24, "read_count 24 of 24")
	check(Book.all_read(g.flags), "all read after last page")
	check(g.hud.dialog_label.text.contains(Book.COMPLETE_LINE),
		"completion coda shown on final page")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("every page read"),
		"prompt reports completion")
	var done_count: int = g.flags.chests.size()
	g.interact()
	check(g.hud.dialog_label.text.contains(Book.COMPLETE_LINE),
		"reread keeps completion coda")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.size() == done_count,
		"completion reread commits nothing")
	check(Book.read_count({"chests": "broken"}) == 0,
		"malformed chests count zero")
	check(not Book.all_read({"chests": []}),
		"fresh flags not all read")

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
