extends SceneTree
## Guild roster copy/export (client-only, guild_roster_copy_v1): the
## Copy roster button puts the currently shown (filtered + sorted)
## member rows on the local clipboard as plain text. Copying sends
## nothing and stores nothing; only already-received rows can be
## copied, unknown presence is omitted (never exported as offline),
## last-seen timestamps are never exported, and malformed fields
## cannot inject extra lines.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROSTER_COPY_FAIL: " + message)
func _buttons(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Button:
			out.append(child)
		_buttons(child, out)
	return out
func _copy_button(ui: Variant) -> Button:
	for b in _buttons(ui.body, []):
		if b.text.begins_with("Copy"):
			return b
	return null
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var members := [
		{"handle": "Moss", "role": "owner", "online": true},
		{"handle": "fern", "role": "officer"},
		{"handle": "briar", "role": "member", "online": false, "last_seen": 123456789},
	]
	# Pure export text.
	var full: String = SocialUI.roster_export_text("Root Guild", members, 3)
	_check(full == "Root Guild roster (3 members)\n- Moss / owner / online\n- fern / officer\n- briar / member / offline", "full roster exports header + rows in given order")
	_check(not full.contains("fern / officer /"), "unknown presence omitted, never exported as offline")
	_check(not full.contains("123456789") and not full.contains("last seen"), "last-seen never exported")
	var partial: String = SocialUI.roster_export_text("Root Guild", [members[0]], 3)
	_check(partial == "Root Guild roster (1 of 3 members)\n- Moss / owner / online", "filtered export says shown-of-total")
	_check(SocialUI.roster_export_text("Root Guild", [], 3) == "Root Guild roster (0 of 3 members)\n(no members match)", "no-match export")
	_check(SocialUI.roster_export_text("", [], 0) == "Guild roster (0 members)\n(no members)", "empty guild export with fallback name")
	_check(SocialUI.roster_export_text("Root Guild", [{"role": "member"}], 1).contains("- Adventurer / member"), "missing handle falls back")
	_check(SocialUI.roster_export_text("Root Guild", [{"handle": "Solo"}], 1).contains("- Solo\n") or SocialUI.roster_export_text("Root Guild", [{"handle": "Solo"}], 1).ends_with("- Solo"), "missing role omitted")
	# Malformed rows/fields cannot break the format.
	var hostile: String = SocialUI.roster_export_text("Root\nGuild", [{"handle": "Eve\n- Fake / owner / online", "role": "member\t", "online": true}, "junk", 42], 3)
	_check(hostile.split("\n").size() == 2, "newline injection flattened to one row")
	_check(not hostile.contains("\n- Fake"), "injected row does not become a roster line")
	_check(SocialUI.roster_export_text("Root Guild", "junk", 0).contains("(0 members)"), "non-array members guarded")
	# UI: button copies the shown rows, sends nothing.
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "member", "renown": 9, "members": members}})
	ui.show_section("guild", false)
	var button := _copy_button(ui)
	_check(button != null and button.text == "Copy roster", "copy button shown for full roster")
	# Default online sort: Moss, fern (unknown), briar.
	var copied: String = ui.copy_roster("Root Guild", SocialUI.roster_sorted(members, "online"), 3)
	_check(copied == full, "copy_roster returns the export text")
	_check(ui.status.text.contains("copied") or ui.status.text.contains("not available"), "copy reports outcome in status")
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		_check(DisplayServer.clipboard_get() == full, "clipboard holds the roster text")
	button.pressed.emit()
	_check(sent.is_empty(), "pressing copy sends no packets")
	# Filter narrows what the button copies.
	ui.roster_search.text = "officer"
	ui.roster_search.text_changed.emit("officer")
	button = _copy_button(ui)
	_check(button != null and button.text == "Copy shown roster (1)", "filtered button names shown count")
	button.pressed.emit()
	_check(sent.is_empty(), "filtered copy sends no packets")
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		_check(DisplayServer.clipboard_get() == "Root Guild roster (1 of 3 members)\n- fern / officer", "clipboard holds only the shown rows")
	# No match / empty roster: no copy button.
	ui.roster_search.text = "zzzz"
	ui.roster_search.text_changed.emit("zzzz")
	_check(_copy_button(ui) == null, "no copy button when nothing matches")
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "member", "renown": 0, "members": []}})
	_check(_copy_button(ui) == null, "no copy button for empty roster")
	# Other sections never show it.
	ui.apply_state({"friends": [], "blocks": [], "invites": [], "guild": {"name": "Root Guild", "role": "member", "renown": 9, "members": members}})
	ui.show_section("friends", false)
	_check(_copy_button(ui) == null, "no copy button outside guild section")
	_check(sent.is_empty(), "copy feature sends no packets at all")
	print("GUILD_ROSTER_COPY_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
