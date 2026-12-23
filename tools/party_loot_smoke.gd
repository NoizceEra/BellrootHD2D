extends SceneTree
## Party loot rules (loot_rules_v1 client half): /loot + /roll gating and
## help, valid commands send silently, party_loot_rule/party_loot_roll
## rendering (quiet roster sync vs announced change), and server refusals
## surface friendly with no raw codes. Server half:
## multiplayer/server/test/world_party_loot.test.js (leader-only set,
## round-robin turn advance/wrap/away-skip, server rolls, mute/block
## silence, cooldown/dedupe, no coords/account ids, payouts untouched).
const World = preload("res://scripts/world_presence.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PARTY_LOOT_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := World.new()
	root.add_child(world)
	world._attach_chat()
	await process_frame
	world.peer_id = "me"
	_check(world.chat_ui.lines.any(func(l): return l.contains("/loot round (leader sets sharing)")), "command help lists loot")
	# Without loot_rules_v1 the commands explain themselves, send nothing.
	world._submit_chat("nearby", "/loot round")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party loot rules need a newer")), "gated notice without loot_rules_v1")
	world._submit_chat("nearby", "/roll need")
	_check(world.chat_ui.lines.filter(func(l): return l.contains("Party loot rules need a newer")).size() == 2, "roll gated too")
	world.loot_enabled = true
	world._submit_chat("nearby", "/loot help")
	_check(world.chat_ui.lines.any(func(l): return l.contains("sharing agreement")), "help explains agreement")
	world._submit_chat("nearby", "/loot master")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Use /loot rules, /loot free")), "unknown rule notice")
	world._submit_chat("nearby", "/roll")
	_check(world.chat_ui.lines.any(func(l): return l.contains("/roll need, /roll greed, or /roll pass")), "roll help notice")
	# Valid sends are silent offline (socket closed).
	var before: int = world.chat_ui.lines.size()
	for cmd in ["/loot rules", "/loot free", "/loot round", "/loot needgreed", "/loot next", "/roll need", "/roll greed", "/roll pass"]:
		world._submit_chat("nearby", cmd)
	_check(world.chat_ui.lines.size() == before, "valid loot commands send without notice")
	# Quiet roster sync stores state without a notice; announced change speaks.
	world._receive({"type": "party_loot_rule", "rule": "round_robin", "by_name": "Alice", "turn": {"id": "b", "name": "Bob"}, "announce": false})
	_check(world.party_loot_rule == "round_robin" and world.party_loot_turn_name == "Bob", "sync stores rule + turn")
	_check(not world.chat_ui.lines.any(func(l): return l.contains("Party loot:")), "sync is quiet")
	world._receive({"type": "party_loot_rule", "rule": "round_robin", "by_name": "Alice", "turn": {"id": "c", "name": "Cara"}, "announce": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party loot: round-robin (take turns picking) — next pick: Cara (set by Alice)")), "announced round-robin line")
	world._receive({"type": "party_loot_rule", "rule": "need_greed", "by_name": "Alice", "turn": null, "announce": true})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Party loot: need/greed")), "announced need/greed line")
	_check(world.party_loot_turn_name.is_empty(), "turn cleared outside round-robin")
	world._receive({"type": "party_loot_roll", "id": "b", "name": "Bob", "choice": "need", "roll": 73})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Bob rolls Need: 73")), "roll line")
	world._receive({"type": "party_loot_roll", "id": "c", "name": "Cara", "choice": "pass", "roll": 0})
	_check(world.chat_ui.lines.any(func(l): return l.contains("Cara passes on loot")), "pass line")
	# Wave 75: Need/Greed/Pass buttons show only under need/greed, and a
	# tap takes the exact slash-command path (silent send offline).
	_check(world.chat_ui.loot_roll_bar.visible, "loot buttons show under need/greed")
	var before_tap: int = world.chat_ui.lines.size()
	world.chat_ui.loot_roll_chosen.emit("need")
	_check(world.chat_ui.lines.size() == before_tap, "Need tap sends like /roll need")
	world._receive({"type": "party_loot_rule", "rule": "free_for_all", "by_name": "Alice", "turn": null, "announce": false})
	_check(not world.chat_ui.loot_roll_bar.visible, "loot buttons hide when rule changes")
	# Leaving resets to the default agreement.
	world._receive({"type": "party_left"})
	_check(world.party_loot_rule == "free_for_all" and world.party_loot_turn_name.is_empty(), "leave resets loot state")
	# Server refusals are friendly, never raw codes.
	for code in ["party_loot_unavailable", "party_loot_cooldown", "party_roll_cooldown"]:
		world._receive({"type": "error", "code": code})
		_check(not world.chat_ui.lines.any(func(l): return l.contains(code)), "no raw %s shown" % code)
	_check(world.chat_ui.lines.any(func(l): return l.contains("Only the party leader can set loot rules")), "unavailable notice")
	_check(world.chat_ui.lines.any(func(l): return l.contains("Give rolls a breath")), "roll cooldown notice")
	# Wave 88: roster loot-rule buttons take the exact /loot slash
	# path; gated without loot_rules_v1, unknown choices send nothing.
	world.party_member_count = 2
	world.loot_enabled = false
	var gated_before: int = world.chat_ui.lines.filter(func(l): return l.contains("Party loot rules need a newer")).size()
	world.set_loot_rule("round")
	_check(world.chat_ui.lines.filter(func(l): return l.contains("Party loot rules need a newer")).size() == gated_before + 1, "loot button gated notice without loot_rules_v1")
	world.loot_enabled = true
	before = world.chat_ui.lines.size()
	for choice in ["free", "round", "needgreed", "next", "master"]:
		world.set_loot_rule(choice)
	_check(world.chat_ui.lines.size() == before, "loot button taps send like /loot commands")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud_src.contains("Loot sharing:") and hud_src.contains("Next Pick"), "roster has loot sharing controls")
	_check(hud_src.contains("leader sets Loot sharing Free / Round / Need-Greed"), "help lists loot sharing buttons")
	print("PARTY_LOOT_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
