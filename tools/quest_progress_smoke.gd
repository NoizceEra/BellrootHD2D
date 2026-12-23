extends SceneTree
## Wave 47/48: quest kill + bring progress is announced. Each tick says "Quest:
## name n/count"; the final kill says "Quest ready ... return to giver"
## (notice board for bounties) with toast+sfx; over-kills stay silent.
const QuestProgress := preload("res://scripts/quest_progress_line.gd")
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("QUEST_PROGRESS_FAIL: " + message)
func _initialize() -> void:
	_check(QuestProgress.line("Clear the Skyway", 0, 5, "Captain Hale") == "", "no progress silent")
	_check(QuestProgress.line("Clear the Skyway", 2, 5, "Captain Hale") == "Quest: Clear the Skyway  2/5", "mid progress tick")
	_check(QuestProgress.line("Clear the Skyway", 5, 5, "Captain Hale") == "Quest ready: Clear the Skyway  5/5 — return to Captain Hale", "ready names giver")
	_check(QuestProgress.line("Bounty: Discords", 3, 3, "") == "Quest ready: Bounty: Discords  3/3 — return to the notice board", "bounty returns to board")
	_check(QuestProgress.line("Clear the Skyway", 6, 5, "Captain Hale") == "", "over-kill silent")
	_check(QuestProgress.line("Anchor", 1, 1, "Aurel").begins_with("Quest ready:"), "count one goes straight to ready")
	_check(QuestProgress.line("Broken", 1, 0, "") == "", "zero count silent")
	var town := FileAccess.get_file_as_string("res://scripts/town.gd")
	_check(town.contains('const QuestProgress := preload("res://scripts/quest_progress_line.gd")'), "town preloads helper")
	var kill := town.substr(town.find("func on_kill"), 2600)
	_check(kill.contains("QuestProgress.line(d.name, n, int(d.count), giver)"), "on_kill announces tick")
	_check(kill.contains("game.say(line)"), "tick goes to log/chat dock")
	_check(kill.contains("if n == int(d.count):"), "toast only on ready transition")
	_check(kill.contains("game.hud.toast(line)"), "ready toasts")
	_check(kill.contains('game.sfx.play("quest")'), "ready chimes")
	_check(kill.contains('Items.NPCS.has(d.giver)'), "giver name guarded")
	# Wave 48: bring ticks are before/after transitions on the bag count.
	_check(QuestProgress.tick("Stock the Stall", 2, 3, 5, "Bramble") == "Quest: Stock the Stall  3/5", "bring mid tick")
	_check(QuestProgress.tick("Stock the Stall", 4, 6, 5, "Bramble") == "Quest ready: Stock the Stall  5/5 — return to Bramble", "x2 drop lands on ready once")
	_check(QuestProgress.tick("Stock the Stall", 5, 6, 5, "Bramble") == "", "already ready silent")
	_check(QuestProgress.tick("Stock the Stall", 3, 3, 5, "Bramble") == "", "no gain silent")
	_check(QuestProgress.tick("Stock the Stall", 3, 1, 5, "Bramble") == "", "progress drop silent")
	_check(QuestProgress.tick("Stock the Stall", 0, 5, 5, "Bramble").begins_with("Quest ready:"), "accept already-owned ready")
	_check(QuestProgress.tick("Stock the Stall", 0, 0, 5, "Bramble") == "", "accept empty-handed silent")
	_check(QuestProgress.tick("Broken", 0, 1, 0, "") == "", "bring zero count silent")
	var poll := town.substr(town.find("func poll_bring_ticks"), 1100)
	_check(poll.contains("bring_seen[q] = n"), "watcher baselines first sight")
	_check(poll.contains("QuestProgress.tick(d.name, before, n, int(d.count)"), "watcher announces increase")
	_check(poll.contains('if n >= int(d.count):'), "bring toast only on ready")
	_check(town.contains("func reset_bring_seen()"), "watcher reset exists")
	var accept := town.substr(town.find("func accept"), 1100)
	_check(accept.contains("bring_seen[q] = progress(q)"), "accept baselines watcher")
	_check(accept.contains("QuestProgress.tick(d.name, 0, progress(q)"), "accept announces owned stock")
	var hud := FileAccess.get_file_as_string("res://scripts/hud.gd")
	_check(hud.contains("game.town.poll_bring_ticks()"), "hud text poll drives watcher")
	var game := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(game.contains("town.reset_bring_seen()"), "class entry resets watcher")
	print("QUEST_PROGRESS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
