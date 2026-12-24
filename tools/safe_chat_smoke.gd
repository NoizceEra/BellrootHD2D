extends SceneTree
## All-ages chat (client half): Say buttons appear only with server phrases,
## send the id as /say, and /freechat toggles. Server half:
## multiplayer/server/test/safety_filter.test.js.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SAFE_CHAT_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	var ui = world.chat_ui
	_check(not ui.phrase_button.visible, "Say hidden without server phrases")
	world.chat_phrases = {"hello": "Hello!", "thanks": "Thank you!"}
	ui.set_phrases(world.chat_phrases)
	_check(ui.phrase_button.visible and ui.phrase_grid.get_child_count() == 2, "Say shows one button per phrase")
	var picked: Array = []
	ui.phrase_chosen.connect(func(id: String): picked.append(id))
	ui.phrase_grid.get_child(1).pressed.emit()
	_check(picked == ["thanks"], "button sends the phrase id")
	var before: int = ui.lines.size()
	world._submit_chat("nearby", "/say hello")
	_check(ui.lines.size() == before, "/say with a known id sends without notice")
	world._submit_chat("nearby", "/say nonsense")
	_check(ui.lines.any(func(l): return l.contains("/say hello")), "unknown phrase lists the set")
	world._submit_chat("nearby", "/freechat")
	_check(not world.free_chat, "bare /freechat changes nothing")
	world._submit_chat("nearby", "/freechat on")
	_check(world.free_chat, "/freechat on opts in")
	world._submit_chat("nearby", "/freechat off")
	_check(not world.free_chat, "/freechat off opts out")
	ui.set_phrases({})
	_check(not ui.phrase_button.visible, "Say hides again")
	print("SAFE_CHAT_CHECK %d/%d" % [checks - failures, checks])
	quit(1 if failures else 0)
