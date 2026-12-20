extends SceneTree
## chat_filter_v1 (client-only, session-only): channel tabs over
## already-received chat lines. Filtering sends nothing, stores nothing;
## system notices always stay visible; unknown filters fall back to All.
const ChatUI = preload("res://scripts/world_chat_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHAT_FILTER_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	_check(ChatUI.channel_visible("world", "all"), "all shows world")
	_check(ChatUI.channel_visible("guild", "guild"), "matching channel shown")
	_check(not ChatUI.channel_visible("world", "guild"), "other channel hidden")
	_check(ChatUI.channel_visible("system", "whisper"), "system notices always visible")
	_check(not ChatUI.channel_visible("emote", "party"), "emote hidden under party tab")
	var ui: Variant = ChatUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.submitted.connect(func(channel: String, message: String): sent.append([channel, message]))
	ui.add_message("Fern", "hello grove", "world")
	ui.add_message("Moss", "near the roots", "nearby")
	ui.add_message("Briar", "party plan", "party")
	ui.add_message("Fern", "guild tea at dusk", "guild")
	ui.add_message("Moss", "psst", "whisper")
	ui.show_notice("Use /who to see who is around")
	_check(ui.lines.size() == 6, "all tab shows every line")
	_check(ui.filter_count.text == "", "no count label on all tab")
	ui.set_chat_filter("guild")
	_check(ui.lines.size() == 2, "guild tab narrows to guild + system")
	_check(ui.lines.any(func(l): return l.contains("guild tea")), "guild line kept")
	_check(ui.lines.any(func(l): return l.contains("/who")), "system notice kept under filter")
	_check(not ui.lines.any(func(l): return l.contains("hello grove")), "world line hidden")
	_check(ui.filter_count.text == "Showing 2 of 6", "showing count label")
	_check(sent.is_empty(), "filtering sends no packets")
	ui.add_message("Fern", "more guild tea", "guild")
	ui.add_message("Moss", "world again", "world")
	_check(ui.lines.size() == 3, "matching arrival shows under tab")
	_check(not ui.lines.any(func(l): return l.contains("world again")), "non-matching arrival held for All")
	ui.set_chat_filter("nearby")
	_check(ui.lines.size() == 2, "nearby tab shows nearby + system")
	ui.entries.clear()
	ui._render_lines()
	_check(ui.log.text.contains("try the All tab"), "empty filtered state is friendly")
	ui.add_message("Fern", "back again", "world")
	ui.set_chat_filter("nonsense")
	_check(ui.chat_filter == "all" and ui.lines.size() == 1, "unknown filter falls back to all")
	ui.filter_tabs.item_selected.emit(5)
	_check(ui.chat_filter == "whisper", "tab widget selects whisper")
	_check(sent.is_empty(), "tab selection sends no packets")
	for i in 70:
		ui.add_message("Fern", "line %d" % i, "world")
	_check(ui.entries.size() == 60, "entry cap holds at 60")
	print("CHAT_FILTER_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
