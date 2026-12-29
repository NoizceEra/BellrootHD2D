extends SceneTree
## Player titles (titles_v1 client half): /title gating and help, list
## rendering with earned marks + wearing tag, title in who/inspect rows,
## title_event nameplate store, and server refusals surface friendly
## with no raw codes. Server half:
## multiplayer/server/test/world_titles.test.js (allowlist-only ids,
## earned signals, mute/block-skipping broadcast, cooldown).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TITLES_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/title")), "command help lists title")
	# Without titles_v1 the command explains itself, sends nothing.
	world._submit_chat("nearby", "/title")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Player titles need a newer")), "gated notice without titles_v1")
	world.titles_enabled = true
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/title")
	world._submit_chat("nearby", "/title bell friend")
	world._submit_chat("nearby", "/title clear")
	_check(world.chat_ui.lines.size() == before, "valid /title forms send without notice")
	# List rendering: worn title, earned/unearned marks, wearing tag.
	world._receive({"type": "title", "selected": "bell_friend", "title": "Bell Friend", "titles": [
		{"id": "sprout", "label": "Sprout", "requirement": "everyone starts as a sprout", "earned": true},
		{"id": "bell_friend", "label": "Bell Friend", "requirement": "reach level 10", "earned": true},
		{"id": "rootkeeper", "label": "Rootkeeper", "requirement": "reach level 20", "earned": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Your title: Bell Friend")), "worn title line")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Bell Friend — reach level 10 (wearing)")), "wearing tag on earned row")
	_check(world.chat_ui.lines.any(func(l): return l.contains("○ Rootkeeper — reach level 20")), "unearned row marked")
	# Title rides who + inspect rows.
	world._receive({"type": "who", "total": 1, "truncated": false, "players": [
		{"id": "a", "name": "Alice", "title": "Bell Friend", "class_id": "bellstaff", "region": "chimecross", "in_party": false, "self": false}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice, Bell Friend")), "who row shows title")
	world._receive({"type": "inspect", "name": "Alice", "title": "Bell Friend", "class_id": "bell_staff", "level": 12, "region": "chimecross", "companion": "", "in_party": false, "same_party": false, "looking_for_group": false, "self": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Alice, Bell Friend — Bell Staff Lv12")), "inspect card shows title")
	# title_event updates the nameplate store; clear removes it.
	world._receive({"type": "title_event", "id": "a", "name": "Alice", "title": "Rootkeeper"})
	_check(str(world.peer_titles.get("a", "")) == "Rootkeeper", "title_event stored for nameplate")
	world._receive({"type": "title_event", "id": "a", "name": "Alice", "title": ""})
	_check(not world.peer_titles.has("a"), "cleared title removed from store")
	# Server refusals are friendly, never raw codes.
	for code in ["invalid_title", "title_not_earned", "title_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("not earned that title yet")), "title_not_earned notice")
	# Wave 93 picker: Title button gated on titles_v1, list reply fills
	# tappable earned rows + disabled unearned/wearing rows, Clear row.
	world._refresh_title_button()
	_check(world.chat_ui.title_button.visible, "title button shows on titles_v1")
	_check(world.chat_ui.title_panel.visible, "picker opens on list reply")
	_check(world.chat_ui.title_heading.text.contains("Bell Friend"), "picker heading names worn title")
	var rows: Array = world.chat_ui.title_buttons
	_check(rows.size() == 3 and is_instance_valid(world.chat_ui.title_clear) and is_instance_valid(world.chat_ui.title_close), "picker rows: 3 titles + fixed clear + close")
	_check(not rows[0].disabled and rows[0].text.contains("Sprout"), "earned row tappable")
	_check(rows[1].disabled and rows[1].text.contains("(wearing)"), "wearing row marked, not re-tappable")
	_check(rows[2].disabled and rows[2].text.contains("Rootkeeper"), "unearned row disabled with requirement")
	_check(not world.chat_ui.title_clear.disabled and world.chat_ui.title_clear.text == "Clear", "fixed clear tappable while wearing")
	rows[0].pressed.emit()
	_check(world.chat_ui.title_panel.visible, "picking keeps picker open (cooldown retry / reply refresh)")
	world.titles_enabled = false
	world._refresh_title_button()
	_check(not world.chat_ui.title_button.visible, "title button hides without titles_v1")
	print("TITLES_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
