extends SceneTree
## Chapter V epilogue memory (backlog #45): pages() remembers the
## bridge held (#41) and Wren's second lantern (#44) only when
## their existing flags.chests keys are present; every valid completion
## shows the approved reunion, malformed chests never crash, no state is
## written, no mystery is answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_epilogue_lanterns_smoke.gd
const Main = preload("res://main.tscn")
const P = preload("res://scripts/underroot/great_plains_story.gd")
const W = preload("res://scripts/underroot/windgrass_story.gd")
const C = preload("res://scripts/underroot/campaign_completion.gd")
const E = preload("res://scripts/underroot/campaign_epilogue.gd")
const Bridge = preload("res://scripts/plains_bridge_defence.gd")
const Rowan = preload("res://scripts/plains_rowan_companion.gd")
const Letter = preload("res://scripts/chimecross_wren_letter.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_EPILOGUE_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(E.BRIDGE_HELD == Bridge.DONE, "bridge key matches #41")
	check(E.SECOND_LANTERN == Letter.DONE, "lantern key matches #44")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_epilogue.json")
	g.new_game("bellstaff")
	g.started = true
	# Completed-campaign fixture (same shape as campaign_epilogue_smoke).
	g.flags.quests["m24_lantern"] = {"n": 1, "done": true}
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.underroot_charter = {"schema": "underroot-charter-v1", "accepted": true}
	g.flags.underroot_unaa = {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "annex_index"]}
	g.flags.underroot_act = {"schema": 1, "stage": 4, "choice": "preserve"}
	g.flags[P.KEY] = {"schema": 1, "records": P.ORDER.duplicate()}
	g.flags[W.KEY] = {"schema": 1, "records": W.ORDER.duplicate()}
	check(C.complete(g.flags), "fixture completes campaign")
	var base: Dictionary = E.pages(g.flags)
	check(not base.is_empty(), "base pages present")
	check(not base.journey[4].line.contains("long bridge"), "no bridge memory without key")
	check(not base.closing.contains("second lantern"), "no lantern memory without key")
	check(base.closing.begins_with("The western and eastern lanterns agree."), "same final route confirmation")
	check(base.closing.contains("Wren meets him at the crossing"), "approved reunion even without optional keys")
	check(base.closing.contains("I helped the watch join the western and eastern roads."), "letter reports validated completion")
	check(not base.closing.contains("I found Sedge's lantern"), "no invented optional lantern visit")
	check(not base.closing.contains("I heard Rowan hand the watch"), "no invented optional companion beat")
	check(Rowan.main_text(g.flags).contains("next time we see Sedge") and not Rowan.main_text(g.flags).contains("when we find him"), "late Rowan intro acknowledges reunion")
	check(Rowan.again_text(g.flags).contains("Sedge knows his way home now."), "late Rowan reread acknowledges reunion")
	# Bridge only.
	g.flags.chests.append(Bridge.DONE)
	var bridged: Dictionary = E.pages(g.flags)
	check(bridged.journey[4].line.contains("held it until dawn"), "bridge remembered")
	check(bridged.journey[4].line.contains("Quiet Chorus"), "cabals named as allies")
	check(not bridged.closing.contains("second lantern"), "lantern still absent")
	# Both beats.
	g.flags.chests.append(Letter.GATE)
	g.flags.chests.append(Letter.DONE)
	var both: Dictionary = E.pages(g.flags)
	check(both.closing.contains("second lantern beside the first"), "second lantern remembered")
	check(both.closing.contains("I found Sedge's lantern") and both.closing.contains("I heard Rowan hand the watch"), "letter acknowledges earned optional beats")
	check(both.closing.count("Wren meets him at the crossing") == 1, "reunion once")
	check(not both.closing.contains("gone further east"), "no superseded separation")
	check(both.closing.contains("road home, one for the road out"), "two-lantern promise kept")
	check(both.journey[4].line.contains("held it until dawn"), "bridge still remembered")
	check(both.credits == base.credits and both.heading == base.heading, "credits/heading untouched")
	# Idempotent + read-only: pages() writes nothing.
	var snapshot: String = JSON.stringify(g.flags)
	var again: Dictionary = E.pages(g.flags)
	check(again.closing == both.closing and JSON.stringify(g.flags) == snapshot, "read-only, idempotent")
	# Malformed chests never crash and fall back to base text.
	var forged: Dictionary = g.flags.duplicate(true)
	forged["chests"] = "plains_bridge_held"
	var safe: Dictionary = E.pages(forged)
	check(not safe.is_empty() and not safe.journey[4].line.contains("long bridge"), "malformed chests safe")
	check(safe.closing == base.closing, "malformed keys retain reunion and omit optional echoes")
	var partial: Dictionary = g.flags.duplicate(true)
	partial[W.KEY].records.pop_back()
	check(E.pages(partial).is_empty(), "no reunion before final report")
	check(not Letter.letter_words(partial).contains("I helped the watch join"), "partial record no survey claim")
	check(Rowan.main_text(partial).contains("when we find him") and Rowan.again_text(partial).contains("Sedge is somewhere on it"), "pre-finale Rowan still seeks Sedge")
	var share: Dictionary = g.flags.duplicate(true)
	share.underroot_act.choice = "share"
	var shared := E.pages(share)
	check(not shared.is_empty() and shared.choice.contains("second copy") and shared.closing.contains("Wren meets him at the crossing"), "Share ending preserves choice and reunion")
	check(both.choice.contains("entrusted"), "Preserve choice retained")
	# No mystery answered, nobody villainised.
	var all_text: String = both.journey[4].line + " " + both.closing
	for banned in ["who built", "the Unrung is", "maker was", "villain"]:
		check(not all_text.contains(banned), "no mystery answered: " + banned)
	check(g.save_game(), "save with beat keys")
	print("CH5_EPILOGUE_LANTERNS checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
