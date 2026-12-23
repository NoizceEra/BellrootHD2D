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
	# Wave 95: Guild is a send channel, not just a read filter — touch
	# players pick it instead of typing /g. Nearby stays the default.
	_check(ui.channels.item_count == 4 and ui.channels.get_item_text(3) == "Guild", "send picker offers Guild")
	_check(ui.channels.selected == 1, "Nearby stays the default send channel")
	var sent: Array = []
	ui.submitted.connect(func(c: String, m: String): sent.append([c, m]))
	ui.channels.select(3)
	ui._send("tea at dusk")
	_check(sent == [["guild", "tea at dusk"]], "Guild pick emits guild channel")
	ui.channels.select(1)
	ui._send("hello grove")
	_check(sent.size() == 2 and sent[1] == ["nearby", "hello grove"], "Nearby pick still emits nearby")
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
	# Player-menu report: Report... swaps in a reason picker without
	# emitting; Back returns; a reason pick emits report:<reason> once.
	var menu_labels := func() -> Array:
		var labels: Array = []
		for child in ui.player_menu_box.get_children():
			if child is Button:
				labels.append(child.text)
		return labels
	actions.clear()
	ui.show_player_menu("Fern", Vector2(100, 100))
	_check("Report..." in menu_labels.call(), "player menu has Report entry")
	ui._on_player_action("report")
	_check(ui.player_menu.visible and actions.is_empty(), "Report opens picker, sends nothing yet")
	_check(ui.player_menu_title.text == "Report Fern", "picker title names the player")
	for label in ["Report: Spam", "Report: Harassment", "Report: Abuse", "Report: Other", "Back"]:
		_check(label in menu_labels.call(), "picker has " + label)
	ui._on_player_action("back")
	_check(ui.player_menu.visible and "Invite to Party" in menu_labels.call(), "Back returns to main menu")
	ui._on_player_action("report")
	ui._on_player_action("report:harassment")
	_check(actions == [["report:harassment", "Fern"]], "reason pick emits report:harassment")
	_check(not ui.player_menu.visible, "menu closes after reason pick")
	ui.show_player_menu("Moss", Vector2(100, 100))
	_check(ui.player_menu_mode == "main" and "Report..." in menu_labels.call(), "reopening menu resets to main actions")
	# Player-menu safety: Mute / Block... swaps in a picker without
	# emitting; labels flip with world-layer state; Block needs the
	# in-place confirm; guests (no social) get no Block row.
	actions.clear()
	ui.show_player_menu("Fern", Vector2(100, 100), {"muted": false, "blocked": false, "social": true})
	_check("Mute / Block..." in menu_labels.call(), "player menu has Mute / Block entry")
	ui._on_player_action("safety")
	_check(ui.player_menu.visible and actions.is_empty(), "safety picker opens, sends nothing yet")
	_check(ui.player_menu_title.text == "Mute / Block Fern", "safety title names the player")
	for label in ["Mute", "Block...", "Back"]:
		_check(label in menu_labels.call(), "safety picker has " + label)
	ui._on_player_action("block_confirm")
	_check(ui.player_menu.visible and actions.is_empty() and "Confirm Block" in menu_labels.call(), "Block asks for in-place confirm, sends nothing yet")
	ui._on_player_action("safety")
	_check("Mute" in menu_labels.call(), "confirm Back returns to safety picker")
	ui._on_player_action("mute")
	_check(actions == [["mute", "Fern"]], "mute pick emits mute")
	_check(not ui.player_menu.visible, "menu closes after mute pick")
	ui.show_player_menu("Fern", Vector2(100, 100), {"muted": true, "blocked": true, "social": true})
	ui._on_player_action("safety")
	_check("Unmute" in menu_labels.call() and "Unblock" in menu_labels.call(), "labels flip to Unmute/Unblock when already set")
	ui._on_player_action("unblock")
	_check(actions == [["mute", "Fern"], ["unblock", "Fern"]], "unblock pick emits unblock without confirm")
	# Add Friend row is account-play only, like Block; pick emits friend.
	actions.clear()
	ui.show_player_menu("Fern", Vector2(100, 100), {"muted": false, "blocked": false, "social": true})
	_check("Add Friend" in menu_labels.call() and "Guild Invite" in menu_labels.call(), "account menu has Add Friend + Guild Invite entries")
	ui._on_player_action("friend")
	_check(actions == [["friend", "Fern"]], "friend pick emits friend")
	ui.show_player_menu("Fern", Vector2(100, 100), {"muted": false, "blocked": false, "social": false})
	_check(not ("Add Friend" in menu_labels.call()) and not ("Guild Invite" in menu_labels.call()), "guest menu has no Add Friend / Guild Invite rows")
	ui._on_player_action("safety")
	_check("Mute" in menu_labels.call() and not ("Block..." in menu_labels.call()), "guest menu has Mute but no Block row")
	ui._on_player_action("back")
	_check(ui.player_menu.visible and "Invite to Party" in menu_labels.call(), "safety Back returns to main menu")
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
	_check(presence.contains('action.begins_with("report:")'), "player-menu report handled in presence")
	_check(presence.contains("_send(_report_packet(player_name, report_reason, target_id))"), "menu report sends /report packet by picked id + handle")
	_check(presence.contains('{"type":"chat_mute","target_id":target_id,"muted":want_muted}'), "menu mute falls back to chat_mute by picked id")
	_check(presence.contains('{"type":"social_action","action":"mute" if want_muted else "unmute","handle":player_name}'), "menu mute ignores by handle in account play")
	_check(presence.contains('mute_packet["target_id"] = target_id'), "menu mute carries picked peer id for exact account resolution")
	_check(presence.contains('{"type":"social_action","action":action,"handle":player_name}'), "menu block/unblock sends social_action by handle")
	_check(presence.contains('block_packet["target_id"] = target_id'), "menu block carries picked peer id for exact account resolution")
	_check(presence.contains("target_id.is_empty() and _name_ambiguous(player_name)"), "ambiguous block refuses only without a live peer id")
	_check(presence.contains('{"type":"social_action","action":"friend_request","handle":player_name}'), "menu Add Friend sends friend_request by handle")
	_check(presence.contains('friend_packet["target_id"] = target_id'), "menu Add Friend carries picked peer id for exact account resolution")
	_check(presence.contains('guild_packet["target_id"] = target_id'), "menu Guild Invite carries picked peer id for exact account resolution")
	_check(not presence.contains("Type /accept or /decline"), "no type-to-accept instruction left")
	# Wave 65: first peer seen teaches the click/tap gesture, once ever.
	_check(presence.contains("_maybe_first_peer_hint(str(player_data.get("), "first peer spawn offers click hint")
	_check(presence.contains('game.flags.get("peer_click_hint_seen", false)'), "peer hint gated by seen flag")
	_check(presence.contains('game.flags["peer_click_hint_seen"] = true'), "peer hint marks seen before save")
	_check(presence.contains("to invite, whisper, inspect or trade."), "peer hint names menu actions")
	_check(presence.contains('verb = "Tap"'), "peer hint touch wording")
	_check(presence.contains("chat_ui.show_notice(line)"), "peer hint lands in chat dock")
	# Wave 28 queue #2: HUD log merges into the dock, Enter opens chat,
	# touch starts collapsed, unread shows on the toggle.
	ui.add_system_line("Fern gathered 3 dewberries")
	_check(ui.log.text.contains("Fern gathered 3 dewberries"), "HUD system line renders in dock")
	ui.set_chat_filter("whisper")
	_check(ui.log.text.contains("Fern gathered 3 dewberries"), "system line visible under every filter")
	ui.set_chat_filter("all")
	var touch_ui: Variant = ChatUI.new()
	touch_ui.start_collapsed = true
	root.add_child(touch_ui)
	await process_frame
	_check(not touch_ui.panel.visible, "touch dock starts collapsed")
	touch_ui.add_system_line("A bell rings somewhere")
	_check(touch_ui.unread == 1 and touch_ui.toggle_button.text == "Chat (1)", "collapsed dock counts unread")
	var enter := InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	touch_ui._unhandled_input(enter)
	await process_frame
	_check(touch_ui.panel.visible and touch_ui.entry.has_focus(), "Enter opens chat and focuses entry")
	_check(touch_ui.unread == 0, "opening chat clears unread")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("system_sink.call(text)"), "HUD add_line forwards to dock sink")
	_check(hud_src.contains("lines.append"), "HUD add_line still buffers for solo fallback")
	_check(hud_src.contains("not system_sink.is_valid()"), "HUD label hidden while dock attached")
	_check(presence.contains("game.hud.system_sink = chat_ui.add_system_line"), "presence binds HUD log to dock")
	_check(presence.contains("game.hud.system_sink = Callable()"), "presence unbinds HUD log on detach")
	_check(presence.contains("chat_ui.start_collapsed"), "presence passes touch collapse to dock")
	# Wave 39: typing must not walk the frog; Esc leaves chat; /help is
	# local and unknown slash commands are never broadcast.
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	touch_ui._input(esc)
	_check(not touch_ui.entry.has_focus(), "Esc while typing releases chat focus")
	var player_src := FileAccess.get_file_as_string("res://scripts/player.gd")
	_check(player_src.contains("not game.chat_typing()"), "movement polling gated while chat typing")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(game_src.contains("shared_presence.chat_typing()"), "game exposes chat typing state")
	# Wave 66: a failed autosave warns the player, throttled, both channels.
	_check(game_src.contains("last_save_fail_notice_msec"), "save failure notice has own throttle stamp")
	_check(game_src.contains('hud.toast("Save failed - last checkpoint kept")'), "save failure toasts the player")
	_check(game_src.contains('hud.add_line("Save failed - your last checkpoint is safe.'), "save failure lands in chat dock log")
	_check(game_src.contains('push_warning("Bellroot save could not be committed'), "save failure still warns in console")
	_check(game_src.contains("fail_now_msec - last_save_fail_notice_msec >= 300000"), "save failure notice throttled to 5 minutes")
	_check(presence.contains("chat_ui.entry.has_focus()"), "presence reads chat entry focus")
	_check(presence.contains('message in ["/help", "/commands"]'), "/help handled locally")
	_check(presence.contains("Unknown command"), "unknown slash command answered locally, not broadcast")
	_check(presence.contains('if channel == "guild":'), "guild picker choice intercepted before generic chat")
	_check(presence.contains("/g message (guild chat)"), "/help teaches guild chat")
	print("CHAT_DOCK_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
