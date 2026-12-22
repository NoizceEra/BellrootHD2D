extends SceneTree
## Proximity emotes (client half): /emotes lists the set, bare and targeted
## emote commands send without a notice, unknown/ambiguous targets get a
## friendly notice, incoming emotes render (targeted ones name the target),
## and server refusals surface friendly. Server half:
## multiplayer/server/test/world_emote.test.js (proximity, allowlist,
## mute/block silence, cooldown/dedupe, never in history).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("EMOTE_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/emotes")), "command help lists emotes")
	world.peer_names = {"a": "Alice", "b": "Bob Bough", "me": "Me"}
	world._submit_chat("nearby", "/emotes")
	_check(world.chat_ui.lines.any(func(l): return l.contains("/wave") and l.contains("/thank")), "/emotes lists the set")
	# Bare and targeted (spaced name, case-insensitive) send silently offline.
	var before: int = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/wave")
	world._submit_chat("nearby", "/bow bob bough")
	world._submit_chat("nearby", "/DANCE")
	_check(world.chat_ui.lines.size() == before, "valid emotes send without notice")
	# Unknown, self and ambiguous targets refuse with a notice, nothing sent.
	world._submit_chat("nearby", "/wave Nobody")
	world._submit_chat("nearby", "/wave Me")
	world.peer_names["a2"] = "Alice"
	world._submit_chat("nearby", "/wave Alice")
	world.peer_names.erase("a2")
	_check(world.chat_ui.lines.filter(func(l): return l.contains("Emote not sent")).size() == 3, "bad targets noticed")
	# Unknown slash text is refused locally (never broadcast, no emote).
	before = world.chat_ui.lines.size()
	world._submit_chat("nearby", "/")
	world._submit_chat("nearby", "/shout hello")
	_check(world.chat_ui.lines.size() == before + 2, "unknown slash commands noticed locally")
	_check(world.chat_ui.lines.filter(func(l): return l.contains("Unknown command")).size() == 2, "unknown command wording")
	# Incoming emotes render; targeted ones name the target.
	world._receive({"type": "emote", "emote": "wave", "id": "a", "name": "Alice", "text": "waves"})
	_check(world.chat_ui.lines.any(func(l): return l == "[emote] Alice: waves"), "incoming emote rendered")
	world._receive({"type": "emote", "emote": "bow", "id": "a", "name": "Alice", "text": "bows", "target_id": "me", "target_name": "Me"})
	_check(world.chat_ui.lines.any(func(l): return l == "[emote] Alice: bows at Me"), "targeted emote names target")
	# Server refusals are friendly, no raw codes.
	world._receive({"type": "error", "code": "emote_target_unavailable"})
	world._receive({"type": "error", "code": "invalid_emote"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("not nearby enough for an emote")), "target refusal notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("try /emotes")), "invalid emote notice")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("emote_target_unavailable") or l.contains("invalid_emote")), "no raw emote codes shown")
	# Emote buttons (wave 78): touch players get the same eight emotes
	# without typing. Bar starts hidden, toggle opens it, a tap sends
	# silently through the slash path and closes the bar.
	var ui = world.chat_ui
	_check(not ui.emote_bar.visible, "emote bar starts hidden")
	_check(ui.emote_buttons.size() == 8, "eight emote buttons")
	_check(ui.EMOTE_WORDS == world.EMOTE_COMMANDS, "button words match emote commands")
	_check(ui.emote_buttons[0].text == "Wave" and ui.emote_buttons[7].text == "Thank", "emote button labels")
	ui.emote_button.pressed.emit()
	_check(ui.emote_bar.visible, "Emote toggle opens bar")
	before = ui.lines.size()
	ui.emote_buttons[0].pressed.emit()
	_check(not ui.emote_bar.visible, "picking an emote closes bar")
	_check(ui.lines.size() == before, "emote button sends without notice")
	ui.emote_button.pressed.emit()
	ui.emote_button.pressed.emit()
	_check(not ui.emote_bar.visible, "Emote toggle closes bar")
	_check(ui.lines.any(func(l): return l.contains("tap Emote beside Chat")), "/emotes mentions the button")
	print("EMOTE_CHAT_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
