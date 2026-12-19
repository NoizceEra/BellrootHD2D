extends SceneTree
## Social/LFG/mail payload hardening (client-only): a corrupt or
## version-skewed packet must never abort the panel render halfway —
## typed Array/Dictionary assignment and int()/bool() coercion throw
## SCRIPT ERRORs on wrong-typed values, and the unblock/unignore safety
## controls render below the friend rows. Malformed fields normalize to
## empty/default at the apply_* boundary; well-formed packets render
## exactly as before. Nothing is sent, stored, or disclosed differently.
const SocialUI = preload("res://scripts/world_social_ui.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SOCIAL_PAYLOAD_FAIL: " + message)
func _texts(node: Node, out: Array) -> Array:
	for child in node.get_children():
		if child is Label or child is Button:
			out.append(child.text)
		_texts(child, out)
	return out
func _has(ui: Variant, needle: String) -> bool:
	return _texts(ui.body, []).any(func(t): return t.contains(needle))
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	# Pure coercion helpers.
	_check(SocialUI._rows([1]) == [1] and SocialUI._rows("x").is_empty() and SocialUI._rows(null).is_empty(), "_rows keeps arrays, empties the rest")
	_check(SocialUI._dict_rows([{"a": 1}, "junk", 7]).size() == 1, "_dict_rows drops non-dictionary rows")
	_check(SocialUI._dict({"a": 1}).size() == 1 and SocialUI._dict("x").is_empty(), "_dict keeps dictionaries, empties the rest")
	_check(SocialUI._flag(true) and not SocialUI._flag(false) and SocialUI._flag(1) and not SocialUI._flag(0), "_flag passes bools and numbers")
	_check(not SocialUI._flag("yes") and not SocialUI._flag([]) and SocialUI._flag("yes", true), "_flag falls back on wrong types")
	_check(SocialUI._num(7) == 7 and SocialUI._num(7.9) == 7 and SocialUI._num("12") == 12 and SocialUI._num(true) == 1, "_num passes numbers and numeric strings")
	_check(SocialUI._num("soon") == 0 and SocialUI._num([]) == 0 and SocialUI._num(null, 5) == 5 and SocialUI._num(INF, 3) == 3, "_num falls back on wrong types")
	# Static row renderers survive wrong-typed fields.
	_check(SocialUI.seeker_line({"name": "Ash", "level": "x", "minutes_left": [], "self": "yes"}).contains("Ash"), "seeker_line survives wrong types")
	_check(SocialUI.letter_line({"from": "Ash", "read": "yes"}, 1).contains("Ash"), "letter_line survives wrong types")
	_check(not SocialUI.roster_matches({"handle": "Ash", "online": "yes"}, "", true), "roster online-only never trusts a non-bool online")
	_check(not SocialUI.friend_matches({"handle": "Ash", "online": []}, "", true), "friend online-only never trusts a non-bool online")
	# UI: malformed packets render to completion in every section.
	var ui: Variant = SocialUI.new()
	root.add_child(ui)
	await process_frame
	var sent: Array = []
	ui.requested.connect(func(packet: Dictionary): sent.append(packet))
	ui.ignore_enabled = true
	ui.friend_notes_enabled = true
	ui.lfg_enabled = true
	ui.mail_enabled = true
	ui.guild_motd_enabled = true
	ui.section = "friends"
	ui.apply_state({"friends": "nope", "mutes": {"a": 1}, "blocks": 7, "invites": "x"})
	_check(_has(ui, "FRIENDS (0 online)") and _has(ui, "BLOCKED"), "string friends packet still renders blocked section")
	ui.apply_state({"friends": ["junk", 42, {"handle": "Ash", "status": "friend", "online": false, "last_seen": "soon"}], "mutes": ["Moss"], "blocks": ["Briar"], "invites": []})
	_check(_has(ui, "Ash / offline") and _has(ui, "Unignore Moss") and _has(ui, "Unblock Briar"), "junk friend rows dropped, safety controls render")
	ui.section = "guild"
	ui.apply_state({"guild": {"name": "G", "role": "owner", "renown": "x", "members": "nope", "activity": "nope", "restoration": "nope", "festival": "nope"}, "invites": ["junk", {"name": "H", "guild_id": 5}]})
	_check(_has(ui, "G / owner / Renown 0") and _has(ui, "H invites you."), "string guild fields render with defaults")
	ui.apply_state({"guild": {"name": "G", "role": "owner", "members": ["junk", {"handle": "Ash", "role": "member", "online": false, "last_seen": []}], "activity": ["junk", {"actor_handle": "A", "detail": "d"}], "restoration": ["junk", {"name": "R", "goal": "x"}, {"earned": true}], "festival": {"name": "F", "goal": "x", "end_ms": "x"}}, "invites": []})
	_check(_has(ui, "Ash / member") and _has(ui, "A: d") and _has(ui, "RECENT GUILD ACTIVITY"), "junk guild rows dropped, activity renders")
	ui.section = "homes"
	ui.apply_state({"housing": "nope"})
	_check(_has(ui, "Shared housing is not available"), "string housing renders unavailable")
	ui.apply_state({"housing": {"available": true, "owned": true, "revision": "x", "layout": "nope", "items": ["junk", {"earned": true}, {"id": "lamp", "progress": "x", "goal": null, "earned": true}]}})
	_check(_has(ui, "BELLKEEPER HOMES") and _has(ui, "Lamp / 0 / 0"), "junk housing items render with defaults")
	ui.viewed_home = {"handle": "Ash", "layout": {"lamp": "x", 7: 1}}
	ui.apply_state({"housing": {"available": true, "owned": false}})
	_check(_has(ui, "Ash's cottage"), "viewed home with wrong-typed layout renders")
	ui.section = "group"
	ui.apply_lfg({"players": "nope", "total": "x"})
	_check(_has(ui, "Nobody is looking for a group"), "string LFG players renders empty board")
	ui.apply_lfg({"players": ["junk", {"name": "Ash", "level": "x", "minutes_left": []}], "total": "x"})
	_check(_has(ui, "Ash"), "junk seeker rows dropped, seeker renders")
	ui.section = "mail"
	ui.apply_mail({"letters": "nope"})
	_check(_has(ui, "Your mailbox is empty"), "string letters renders empty mailbox")
	ui.apply_mail({"letters": ["junk", {"from": "Ash", "read": "yes"}]})
	_check(_has(ui, "1. • Ash"), "junk letters dropped, letter keeps mailbox number")
	ui.apply_mail_deleted("x")
	_check(_has(ui, "Ash"), "mail delete ack on hardened state is safe")
	# Well-formed packets render exactly as before.
	ui.section = "friends"
	ui.apply_state({"friends": [{"handle": "Ash", "status": "friend", "online": true, "region": "Fogwood"}], "mutes": [], "blocks": [], "invites": [], "show_presence": true})
	_check(_has(ui, "FRIENDS (1 online)") and _has(ui, "Ash / Fogwood"), "well-formed friends packet unchanged")
	ui.section = "guild"
	ui.apply_state({"guild": {"name": "Root Guild", "role": "member", "renown": 9, "members": [{"handle": "Moss", "role": "owner", "online": true}]}, "invites": []})
	_check(_has(ui, "Root Guild / member / Renown 9") and _has(ui, "Moss / owner / online"), "well-formed guild packet unchanged")
	_check(sent.is_empty(), "hardening sends no packets")
	print("SOCIAL_PAYLOAD_HARDENING_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
