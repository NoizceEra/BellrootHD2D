extends SceneTree
## Mailbox search/filter (client-only, session-only, mail_filter_v1):
## sender/subject/preview substring search plus unread-only over the
## already-received letters in the Mail tab. Filtering sends nothing,
## stores nothing, and never invents presence: letters the server
## withheld (ignored/blocked senders) are absent from the packet and a
## search cannot surface them. Rows keep their mailbox number so
## /mail read N names the same letter under a filter.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MAIL_FILTER_FAIL: " + message)
func _labels(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label or child is Button:
			out.append(child.text)
		_labels(child, out)
	return out
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure matcher.
	var fern := {"id": "a", "from": "Fern", "subject": "Harmony Bell", "preview": "the roots remember", "read": false}
	var bob := {"id": "b", "from": "Bob", "preview": "fen vault tonight", "read": true}
	_check(SocialUI.letter_matches(fern, "fern", false), "sender substring, case-insensitive")
	_check(SocialUI.letter_matches(fern, "harmony", false), "subject substring")
	_check(SocialUI.letter_matches(fern, "ROOTS", false), "preview substring")
	_check(not SocialUI.letter_matches(fern, "clover", false), "non-match excluded")
	_check(SocialUI.letter_matches(fern, "  ", false), "blank query matches all")
	_check(SocialUI.letter_matches(fern, "", true), "unread-only keeps unread")
	_check(not SocialUI.letter_matches(bob, "", true), "unread-only drops read")
	_check(not SocialUI.letter_matches(bob, "bob", true), "unread-only wins over sender match")
	# A letter carries no presence fields; matching never needs any.
	_check(not fern.has("online") and SocialUI.letter_matches(fern, "fern", true), "no-presence letter matches, never labelled offline")
	_check(SocialUI.letter_line(fern, 2).begins_with("2. • Fern — Harmony Bell: the roots remember"), "row keeps mailbox number and unread dot")
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	# Disabled mail explains itself and offers no filter.
	ui.show_section("mail", false)
	var texts := _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("verified account")), "disabled mail state explained")
	_check(not ui.mail_filter_row.visible, "filter row hidden while mail disabled")
	ui.mail_enabled = true
	ui.apply_mail({"unread": 2, "letters": [
		fern,
		bob,
		{"id": "c", "from": "Clover", "preview": "moss cakes at dusk", "read": false}]})
	_check(ui.mail_filter_row.visible, "filter row shown in mail section with letters")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Fern")) and texts.any(func(t): return t.contains("Clover")), "all letters listed unfiltered")
	_check(texts.any(func(t): return t.contains("Letters (3, 2 unread)")), "mailbox count label")
	# Search narrows rows, keeps mailbox numbers, sends nothing.
	ui.mail_search.text = "moss"
	ui.mail_search.text_changed.emit("moss")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.begins_with("3. • Clover")), "search keeps match with original number")
	_check(not texts.any(func(t): return t.contains("Fern")), "search hides non-match")
	_check("Showing 1 of 3 letters" in texts, "showing count label")
	_check(sent.is_empty(), "filtering sends no packets")
	# Withheld sender was never in the packet: searching finds nobody
	# and labels nobody offline/online.
	ui.mail_search.text = "hidden"
	ui.mail_search.text_changed.emit("hidden")
	texts = _labels(ui.body, [])
	_check(not texts.any(func(t): return t.contains("Hidden")), "withheld letter never surfaced by search")
	_check(not texts.any(func(t): return t.to_lower().contains("offline")), "no offline label invented")
	_check(texts.any(func(t): return t.contains("No letters match")), "empty-state label")
	_check("Showing 0 of 3 letters" in texts, "empty showing count label")
	# Unread-only on its own.
	ui.mail_search.text = ""
	ui.mail_search.text_changed.emit("")
	ui.mail_unread_only.set_pressed(true)
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Fern")) and not texts.any(func(t): return t.contains("Bob")), "unread-only hides read letters")
	_check("Showing 2 of 3 letters" in texts, "unread showing count label")
	_check(sent.is_empty(), "unread toggle sends no packets")
	# Clear restores everyone, still sending nothing.
	var clear_button: Button = null
	for child in ui.mail_filter_row.get_children():
		if child is Button and child.text == "Clear":
			clear_button = child
	_check(clear_button != null, "clear button present")
	clear_button.pressed.emit()
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("Bob")) and texts.any(func(t): return t.contains("Clover")), "clear restores all letters")
	_check(ui.mail_search.text.is_empty() and ui.mail_query.is_empty() and not ui.mail_unread, "clear resets query and unread")
	_check(sent.is_empty(), "clear sends no packets")
	# A delete ack drops the cached row.
	ui.apply_mail_deleted("b")
	texts = _labels(ui.body, [])
	_check(not texts.any(func(t): return t.contains("Bob")), "deleted letter leaves the tab")
	# Filter row hides outside the mail section and on an empty mailbox.
	ui.show_section("friends", false)
	_check(not ui.mail_filter_row.visible, "filter row hidden outside mail section")
	ui.show_section("mail", false)
	ui.apply_mail({"unread": 0, "letters": []})
	_check(not ui.mail_filter_row.visible, "filter row hidden on empty mailbox")
	texts = _labels(ui.body, [])
	_check(texts.any(func(t): return t.contains("mailbox is empty")), "empty mailbox label")
	print("MAIL_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
