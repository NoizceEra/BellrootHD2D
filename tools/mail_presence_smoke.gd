extends SceneTree
## Offline mail + guild presence (client half): /mail list|send|read|delete
## and /guild roster parsing, mailbox/letter/roster/presence rendering,
## unread notice, and friendly mail error notices (no raw codes).
## Server half: multiplayer/server/test/world_mail.test.js (offline store,
## mute/block silence, caps/expiry, roster last-seen, guildmate broadcast).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MAIL_PRESENCE_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/mail")), "command help lists mail")
	# Parsing: list/send/read/delete/roster, usage, untouched ordinary chat.
	_check(world._parse_mail_command("/mail") == {"action": "list"}, "bare /mail lists")
	_check(world._parse_mail_command("/mail list") == {"action": "list"}, "/mail list")
	_check(world._parse_mail_command("/mail send Fern meet at the roots") == {"action": "send", "handle": "Fern", "text": "meet at the roots"}, "send parses handle + text")
	_check(world._parse_mail_command("/mail read 2") == {"action": "read", "index": 2}, "read parses number")
	_check(world._parse_mail_command("/mail delete 1") == {"action": "delete", "index": 1}, "delete parses number")
	_check(world._parse_mail_command("/mail report 2 harassment") == {"action": "report", "index": 2, "reason": "harassment"}, "report parses number + reason")
	_check(world._parse_mail_command("/mail report 2").action == "usage", "report without reason is usage")
	_check(world._parse_mail_command("/mail report x spam").action == "usage", "report without number is usage")
	_check(world._parse_mail_command("/mail report 1 rude").action == "usage", "report with unknown reason is usage")
	_check(world._parse_mail_command("/guild roster") == {"action": "roster"}, "guild roster parses")
	_check(world._parse_mail_command("/roster") == {"action": "roster"}, "roster alias parses")
	_check(world._parse_mail_command("/mail send Fern").action == "usage", "send without text is usage")
	_check(world._parse_mail_command("/mail read x").action == "usage", "read without number is usage")
	_check(world._parse_mail_command("/mail frobnicate").action == "usage", "unknown mail verb is usage")
	_check(world._parse_mail_command("hello roots").is_empty(), "ordinary chat untouched")
	# /report packet: handle always rides along for the offline
	# fallback; target_id only when an online peer resolved.
	_check(World._report_packet("Fern", "spam", "p9") == {"type": "chat_report", "handle": "Fern", "reason": "spam", "target_id": "p9"}, "report packet carries id + handle online")
	_check(World._report_packet("Fern", "abuse", "") == {"type": "chat_report", "handle": "Fern", "reason": "abuse"}, "report packet is handle-only offline")
	_check(world._parse_mail_command("/wave Fern").is_empty(), "emote untouched")
	# Without mail_v1 the command explains itself instead of sending.
	world._submit_chat("nearby", "/mail list")
	_check(world.chat_ui.lines.any(func(l): return l.contains("verified account")), "mail gated notice without feature")
	# Unread notice on login.
	world.mail_enabled = true
	world._receive({"type": "mail_notice", "unread": 2})
	_check(world.chat_ui.lines.any(func(l): return l.contains("2 unread letters")), "unread notice renders")
	# Mailbox list renders numbered, marks unread, arms read/delete ids.
	world._receive({"type": "mail_list", "letters": [
		{"id": "m1", "from": "Fern", "at": 1000, "read": false, "preview": "the roots are singing"},
		{"id": "m2", "from": "Moss", "at": 2000, "read": true, "preview": "lanterns lit"}]})
	_check(world.mail_ids == ["m1", "m2"], "letter ids armed in list order")
	_check(world.chat_ui.lines.any(func(l): return l.contains("1. • Fern: the roots are singing")), "unread letter marked")
	_check(world.chat_ui.lines.any(func(l): return l.contains("2. Moss: lanterns lit")), "read letter unmarked")
	# Reading renders as a mail line; deleting confirms and disarms the id.
	world._receive({"type": "mail_letter", "id": "m1", "from": "Fern", "text": "the roots are singing tonight", "at": 1000})
	_check(world.chat_ui.lines.any(func(l): return l == "[mail] Fern: the roots are singing tonight"), "letter renders")
	world._receive({"type": "mail_deleted", "id": "m1", "remaining": 1})
	_check(world.mail_ids == ["m2"], "deleted id disarmed")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Letter deleted (1 remaining)")), "delete notice")
	# Empty mailbox and sent ack.
	world._receive({"type": "mail_list", "letters": []})
	_check(world.chat_ui.lines.any(func(l): return l.contains("mailbox is empty")), "empty mailbox notice")
	world._receive({"type": "mail_sent", "handle": "Fern"})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Letter sent to Fern")), "sent ack renders")
	# Read/delete beyond the list is a friendly notice, nothing sent.
	world._submit_chat("nearby", "/mail read 9")
	_check(world.chat_ui.lines.any(func(l): return l.contains("No letter #9")), "out-of-range letter notice")
	# Guild roster: online dot, offline last-seen, roles.
	world._receive({"type": "guild_presence", "name": "Grove Keepers", "members": [
		{"handle": "Fern", "role": "owner", "online": true, "last_seen": null},
		{"handle": "Moss", "role": "member", "online": false, "last_seen": 1766000000000},
		{"handle": "Reed", "role": "member", "online": false, "last_seen": null}]})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Guild — Grove Keepers")), "roster header")
	_check(world.chat_ui.lines.any(func(l): return l.contains("● Fern (owner)")), "online member dotted")
	_check(world.chat_ui.lines.any(func(l): return l.contains("○ Moss (member) (last seen ")), "offline member last-seen")
	_check(world.chat_ui.lines.any(func(l): return l.contains("○ Reed (member)") and not l.contains("Reed (member) (last seen")), "never-seen member plain")
	# Presence broadcasts render as cozy notices.
	world._receive({"type": "guild_presence_event", "handle": "Fern", "online": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Fern joined the shared world")), "login notice")
	world._receive({"type": "guild_presence_event", "handle": "Fern", "online": false})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Fern left the shared world")), "logout notice")
	# Server refusals are friendly, never raw codes.
	for code in ["mail_target_unavailable", "mail_inbox_full", "mail_not_found", "invalid_mail", "guild_required"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw code shown: " + code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("No known player by that name to mail")), "unknown recipient notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("mailbox is full")), "full inbox notice")
	# --- Unread-mail badge: notice shows it, list/read/delete clear it. ---
	_check(world.chat_ui.mail_badge != null, "mail badge exists")
	world._receive({"type": "mail_notice", "unread": 3})
	_check(world.mail_unread == 3 and world.chat_ui.mail_badge.visible and world.chat_ui.mail_badge.text == "✉ 3", "badge shows unread count")
	world._receive({"type": "mail_list", "unread": 2, "letters": [
		{"id": "b1", "from": "Fern", "at": 1000, "read": false, "preview": "one"},
		{"id": "b2", "from": "Moss", "at": 2000, "read": false, "preview": "two"}]})
	_check(world.chat_ui.mail_badge.text == "✉ 2", "badge follows list unread count")
	world._receive({"type": "mail_letter", "id": "b1", "from": "Fern", "text": "one", "at": 1000, "unread": 1})
	_check(world.chat_ui.mail_badge.visible and world.chat_ui.mail_badge.text == "✉ 1", "badge decrements on read")
	world._receive({"type": "mail_deleted", "id": "b2", "remaining": 0, "unread": 0})
	_check(world.mail_unread == 0 and not world.chat_ui.mail_badge.visible, "badge clears at zero")
	# Older server without unread on list: count from letter read flags.
	world._receive({"type": "mail_list", "letters": [
		{"id": "b3", "from": "Fern", "at": 1000, "read": false, "preview": "x"},
		{"id": "b4", "from": "Moss", "at": 2000, "read": true, "preview": "y"}]})
	_check(world.mail_unread == 1 and world.chat_ui.mail_badge.visible, "badge falls back to letter read flags")
	world._receive({"type": "mail_notice", "unread": 0})
	_check(not world.chat_ui.mail_badge.visible, "zero notice hides badge")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("0 unread")), "zero notice stays quiet")
	# --- Guild roster presence dots + last-seen in the social panel. ---
	world._attach_social()
	await process_frame
	var now_ms := int(Time.get_unix_time_from_system() * 1000.0)
	world.social_ui.section = "guild"
	world.social_ui.apply_state({"guild": {"name": "Grove Keepers", "role": "owner", "renown": 10, "members": [
		{"handle": "Fern", "role": "owner", "online": true, "last_seen": null},
		{"handle": "Moss", "role": "member", "online": false, "last_seen": now_ms - 7200000},
		{"handle": "Reed", "role": "member", "online": false, "last_seen": null},
		{"handle": "Wren", "role": "member"}]}, "friends": [], "blocks": [], "invites": []})
	var texts: Array[String] = []
	var stack: Array = [world.social_ui.body]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Label:
			texts.append(node.text)
		stack.append_array(node.get_children())
	_check(texts.any(func(l): return l.contains("1 of 4 online")), "guild online summary")
	_check(texts.has("●") and texts.any(func(l): return l == "Fern / owner / online"), "online guildmate dotted")
	_check(texts.has("○") and texts.any(func(l): return l == "Moss / member / last seen 2h ago"), "offline guildmate last-seen")
	_check(texts.any(func(l): return l == "Reed / member"), "never-seen guildmate plain")
	_check(texts.any(func(l): return l == "Wren / member"), "member without presence data not falsely offline")
	# Friends get dots too; incoming requests stay plain.
	world.social_ui.section = "friends"
	world.social_ui.apply_state({"show_presence": true, "friends": [
		{"handle": "Fern", "status": "friend", "online": true, "region": "chimecross"},
		{"handle": "Moss", "status": "friend", "online": false, "region": null},
		{"handle": "Reed", "status": "incoming", "online": false, "region": null}],
		"blocks": [], "invites": [], "guild": null})
	texts.clear()
	stack = [world.social_ui.body]
	while not stack.is_empty():
		var node2: Node = stack.pop_back()
		if node2 is Label:
			texts.append(node2.text)
		stack.append_array(node2.get_children())
	_check(texts.any(func(l): return l == "Fern / chimecross"), "online friend dotted with region")
	_check(texts.any(func(l): return l == "Moss / offline"), "offline friend dotted")
	_check(texts.any(func(l): return l == "Reed / wants to be friends"), "incoming request plain")
	# Friendly last-seen buckets.
	var SocialUI = preload("res://scripts/world_social_ui.gd")
	_check(SocialUI.last_seen_text(now_ms - 30000, now_ms) == "last seen just now", "last-seen just now")
	_check(SocialUI.last_seen_text(now_ms - 300000, now_ms) == "last seen 5m ago", "last-seen minutes")
	_check(SocialUI.last_seen_text(now_ms - 172800000, now_ms) == "last seen 2d ago", "last-seen days")
	print("MAIL_PRESENCE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
