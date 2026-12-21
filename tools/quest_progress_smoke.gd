extends SceneTree
## Wave 47: quest kill progress is announced. Each tick says "Quest:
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
	var kill := town.substr(town.find("func on_kill"), 1200)
	_check(kill.contains("QuestProgress.line(d.name, n, int(d.count), giver)"), "on_kill announces tick")
	_check(kill.contains("game.say(line)"), "tick goes to log/chat dock")
	_check(kill.contains("if n == int(d.count):"), "toast only on ready transition")
	_check(kill.contains("game.hud.toast(line)"), "ready toasts")
	_check(kill.contains('game.sfx.play("quest")'), "ready chimes")
	_check(kill.contains('Items.NPCS.has(d.giver)'), "giver name guarded")
	print("QUEST_PROGRESS_SMOKE checks=%d failures=%d" % [checks, failures])
	quit(1 if failures > 0 else 0)
