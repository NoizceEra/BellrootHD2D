extends SceneTree
## Classic MMORPG chat dock (owner 2026-12-20): bottom-left HUD anchor,
## log visible by default, toggle collapses, mail badge beside toggle.
const ChatUI = preload("res://scripts/world_chat_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CHAT_DOCK_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var ui: Variant = ChatUI.new()
	root.add_child(ui)
	await process_frame
	_check(ui.panel.anchor_left == 0.0 and ui.panel.anchor_top == 1.0, "panel anchored bottom-left")
	_check(ui.panel.offset_left == ChatUI.DOCK_LEFT, "dock left margin")
	_check(ui.panel.offset_bottom == ChatUI.DOCK_BOTTOM, "dock bottom margin")
	_check(ui.panel.offset_right - ui.panel.offset_left == ChatUI.DOCK_WIDTH, "dock width")
	_check(ui.panel.visible, "log visible by default")
	_check(ui.toggle_button.anchor_top == 1.0, "toggle bottom anchored")
	_check(ui.toggle_button.offset_bottom <= ui.panel.offset_top, "toggle above panel")
	_check(ui.mail_badge.offset_left > ui.toggle_button.offset_left, "mail badge beside toggle")
	_check(ui.entry != null and ui.channels != null and ui.filter_tabs != null, "input, channel picker, tabs present")
	ui.add_message("Fern", "hello grove", "nearby")
	_check(ui.log.text.contains("hello grove"), "line renders in dock")
	ui._toggle()
	_check(not ui.panel.visible, "toggle collapses dock")
	ui._toggle()
	_check(ui.panel.visible, "toggle reopens dock")
	var actions: Array = []
	ui.player_action.connect(func(a: String, n: String): actions.append([a, n]))
	ui.show_player_menu("Fern", Vector2(100, 100))
	_check(ui.player_menu.visible, "player menu opens on click/tap")
	ui._on_player_action("invite")
	_check(actions == [["invite", "Fern"]], "invite action emitted")
	ui.show_player_menu("Fern", Vector2(100, 100))
	ui._on_player_action("whisper")
	_check(ui.entry.text == "/w Fern ", "whisper prefills bottom-left chat")
	var answers: Array = []
	ui.invite_responded.connect(func(ok: bool): answers.append(ok))
	ui.show_party_invite("Moss")
	_check(ui.invite_popup.visible and ui.invite_label.text.contains("Moss"), "invite popup shows inviter")
	# Click/tap wiring (wave 27): the world layer must actually call the
	# menu/popup and connect their signals, not leave them as dead UI.
	var presence := FileAccess.get_file_as_string("res://scripts/world_presence.gd")
	_check(presence.contains("chat_ui.show_player_menu("), "peer click opens player menu")
	_check(presence.contains("chat_ui.player_action.connect(_on_player_action)"), "player menu actions connected")
	_check(presence.contains("chat_ui.invite_responded.connect(_on_invite_responded)"), "invite popup answers connected")
	_check(presence.contains("chat_ui.show_party_invite("), "invite arrival shows popup, not chat text")
	_check(not presence.contains("Type /accept or /decline"), "no type-to-accept instruction left")
	print("CHAT_DOCK_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
