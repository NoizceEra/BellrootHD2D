extends SceneTree
## Presence chat-handler payload hardening (client-only): the mail,
## guild-events, /who and LFG branches of world_presence._receive used
## typed Array/Dictionary assignment and int()/bool() coercion on raw
## packet fields, so a corrupt or version-skewed packet threw SCRIPT
## ERRORs and aborted the notice render halfway (the class #475 fixed
## in the social panel; queued for the presence handler Dec 19).
## Malformed fields normalize to empty/default; well-formed packets
## render exactly as before. Nothing is sent, stored, or disclosed
## differently.
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PRESENCE_PAYLOAD_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure coercion helpers mirror world_social_ui's.
	_check(World._rows([1]) == [1] and World._rows("x").is_empty() and World._rows(null).is_empty(), "_rows keeps arrays, empties the rest")
	_check(World._dict({"a": 1}).size() == 1 and World._dict("x").is_empty(), "_dict keeps dictionaries, empties the rest")
	_check(World._flag(true) and not World._flag(false) and World._flag(1) and not World._flag(0), "_flag passes bools and numbers")
	_check(not World._flag("yes") and not World._flag([]) and World._flag("yes", true), "_flag falls back on wrong types")
	_check(World._num(7) == 7 and World._num(7.9) == 7 and World._num("12") == 12 and World._num(true) == 1, "_num passes numbers and numeric strings")
	_check(World._num("soon") == 0 and World._num([]) == 0 and World._num(null, 5) == 5 and World._num(INF, 3) == 3, "_num falls back on wrong types")
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	var lines: Array = world.chat_ui.lines
	# Mail: string letters, junk rows, wrong-typed unread/read.
	world._receive({"type": "mail_list", "letters": "nope", "unread": []})
	_check(lines.any(func(l): return l.contains("Your mailbox is empty")), "string letters renders empty mailbox")
	world._receive({"type": "mail_list", "unread": "x", "letters": ["junk", {"id": "a", "from": "Ash", "preview": "hi", "read": "yes"}, 42]})
	_check(lines.any(func(l): return l.contains("Mailbox (1)")), "junk letter rows dropped from mailbox count")
	_check(lines.any(func(l): return l.contains("1. • Ash: hi")), "letter numbering matches mail_ids past junk rows")
	_check(world.mail_ids == ["a"], "only dictionary letter ids remembered")
	world._receive({"type": "mail_notice", "unread": {}})
	world._receive({"type": "mail_letter", "unread": [], "from": "Ash", "text": "hello"})
	world._receive({"type": "mail_deleted", "id": "a", "unread": "x", "remaining": []})
	_check(lines.any(func(l): return l.contains("Letter deleted (0 remaining)")), "mail delete ack survives wrong types")
	# Guild presence: string members, wrong-typed last_seen/online.
	world._receive({"type": "guild_presence", "name": "Rootwardens", "members": "nope"})
	world._receive({"type": "guild_presence", "name": "Rootwardens", "members": ["junk", {"handle": "Ash", "role": "member", "online": "yes", "last_seen": []}, {"handle": "Moss", "role": "owner", "online": true}]})
	_check(lines.any(func(l): return l.contains("Ash (member)")), "guild member renders past junk + wrong types")
	_check(lines.any(func(l): return l.contains("Moss (owner)")), "online guild member renders")
	# Guild events board: string events, junk rows, wrong-typed rsvps.
	world._receive({"type": "guild_events", "name": "Rootwardens", "events": "nope"})
	_check(lines.any(func(l): return l.contains("No guild events posted")), "string events renders empty board")
	world._receive({"type": "guild_events", "name": "Rootwardens", "events": ["junk", {"id": "x", "title": "Lantern run", "when": "dusk", "by": "Reed", "rsvps": "Fern", "rsvped": "yes", "can_cancel": []}, {"id": 9, "title": "Root walk", "when": "dawn", "by": "Moss", "rsvps": ["Fern", 7], "rsvped": true}]})
	_check(lines.any(func(l): return l.contains("1. Lantern run — dusk (by Reed)") and l.contains("going: nobody yet")), "event row renders past junk, string rsvps emptied")
	_check(lines.any(func(l): return l.contains("2. Root walk — dawn (by Moss)") and l.contains("going: Fern, 7")), "non-string rsvp names stringified")
	_check(world.guild_event_ids == [0, 9], "board ids normalized in order")
	# /who: string players, junk rows, wrong-typed total/flags.
	world._receive({"type": "who", "players": "nope", "total": []})
	_check(lines.any(func(l): return l.contains("Online in the shared world (0):")), "string who players renders empty list")
	world._receive({"type": "who", "total": "x", "truncated": "yes", "players": ["junk", {"id": "p1", "name": "Ash", "in_party": "yes", "away": [], "self": 1}]})
	_check(lines.any(func(l): return l.contains("● Ash") and l.contains("(you)")), "who row renders past junk + wrong types")
	_check(world.who_names.get("p1", "") == "Ash", "who id remembered for /w")
	# LFG: string seekers, junk rows, wrong-typed level/minutes/total.
	world._receive({"type": "lfg", "players": "nope", "total": []})
	_check(lines.any(func(l): return l.contains("Nobody is looking for a group")), "string lfg players renders empty board")
	world._receive({"type": "lfg", "total": "x", "truncated": [], "self_listed": "yes", "players": ["junk", {"id": "p2", "name": "Ash", "level": [], "minutes_left": {}, "note": "lantern run", "self": "yes"}]})
	_check(lines.any(func(l): return l.contains("● Ash") and l.contains("lantern run") and l.contains("(0 min left)")), "lfg row renders past junk + wrong types")
	_check(world.lfg_names.get("p2", "") == "Ash", "lfg id remembered for /invite")
	# LFG ack chat half + feature gate survive wrong types.
	world._receive({"type": "lfg_ack", "listed": "yes", "minutes_left": [], "hidden": "yes"})
	world._receive({"type": "lfg_ack", "listed": true, "minutes_left": [], "hidden": []})
	_check(lines.any(func(l): return l.contains("listed as looking for a group") and l.contains("for 30 minutes")), "lfg ack renders with default minutes")
	_check(World._feature({"features": ["mail_v1"]}, "mail_v1"), "_feature passes a listed flag")
	_check(not World._feature({"features": "mail_v1"}, "mail_v1"), "_feature never substring-matches a string")
	_check(not World._feature({"features": 5}, "mail_v1") and not World._feature({}, "mail_v1"), "_feature empties wrong-typed features")
	# Well-formed packets render exactly as before.
	world._receive({"type": "mail_list", "unread": 1, "letters": [{"id": "b", "from": "Moss", "preview": "tea?", "read": false}]})
	_check(lines.any(func(l): return l.contains("1. • Moss: tea?")), "well-formed mail list unchanged")
	world._receive({"type": "who", "total": 1, "players": [{"id": "p3", "name": "Fern", "class_id": "root_keeper", "region": "chimecross", "in_party": true}]})
	_check(lines.any(func(l): return l.contains("● Fern — Root Keeper · Chimecross (in a party)")), "well-formed who row unchanged")
	world._receive({"type": "lfg", "total": 1, "self_listed": true, "players": [{"id": "p4", "name": "Reed", "level": 5, "minutes_left": 12, "note": "dungeon"}]})
	_check(lines.any(func(l): return l.contains("● Reed Lv5 — dungeon (12 min left)")), "well-formed lfg row unchanged")
	print("PRESENCE_PAYLOAD_HARDENING_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
