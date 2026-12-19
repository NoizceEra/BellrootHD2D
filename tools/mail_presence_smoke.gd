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
	_check(world._parse_mail_command("/guild roster") == {"action": "roster"}, "guild roster parses")
	_check(world._parse_mail_command("/roster") == {"action": "roster"}, "roster alias parses")
	_check(world._parse_mail_command("/mail send Fern").action == "usage", "send without text is usage")
	_check(world._parse_mail_command("/mail read x").action == "usage", "read without number is usage")
	_check(world._parse_mail_command("/mail frobnicate").action == "usage", "unknown mail verb is usage")
	_check(world._parse_mail_command("hello roots").is_empty(), "ordinary chat untouched")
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
	print("MAIL_PRESENCE_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
