extends SceneTree
## Frontier testimony wiring: the 12 oral histories added in #296 are
## now hearable in play. Hinterland residents tell theirs once their
## request is complete; Great Plains frontier neighbours tell theirs
## on talk. Both record into the existing flags.testimonies list, so
## the journal's Oral Histories section needs no new format and the
## save format is unchanged. Windgrass neighbours have no voice yet
## and must stay silent on this channel.
## Run: godot --headless --path . --script res://tools/frontier_testimony_wiring_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Residents = preload("res://scripts/hinterland_residents.gd")
var checks := 0
var failures := 0

class MockGame:
	extends Node
	const Lore = preload("res://scripts/lore.gd")
	var flags := {"chests": [], "testimonies": [], "coins": 0, "bag": {}}
	var shared_presence: Node = null
	var said: Array = []
	func say(line: String) -> void:
		said.append(line)
	func _deny(_line: String) -> void:
		pass
	func save_game() -> bool:
		return true
	func record_testimony(id: String) -> bool:
		if not Lore.VOICES.has(id) or id in flags.testimonies:
			return false
		flags.testimonies.append(id)
		return true

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRONTIER_TESTIMONY_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	# Every hinterland resident maps to a real, distinct voice.
	check(Residents.VOICES.size() == Residents.RESIDENTS.size(),
		"voice per resident: %d/%d" % [Residents.VOICES.size(), Residents.RESIDENTS.size()])
	var seen := {}
	for id in Residents.RESIDENTS:
		var voice: String = Residents.voice_id(id)
		check(voice.begins_with("hinterland-"), "prefixed voice: " + id)
		check(Lore.VOICES.has(voice), "voice exists: " + voice)
		check(not seen.has(voice), "voice distinct: " + voice)
		seen[voice] = id
		var account: Array = Lore.voice(voice)
		check(account.size() == 2 and str(account[1]).contains(Residents.RESIDENTS[id].name),
			"account names resident: " + id)
	check(Residents.voice_id("no_such_room") == "", "unknown resident has no voice")

	# Behaviour: complete request -> testimony heard once. The talk
	# after that no longer repeats the resident's done line: since
	# the second asks landed (#354), hearing the oral history is
	# the gate that unlocks the resident's second ask, so that
	# talk offers it (title + ask, ask flag recorded, state
	# seeking) and the testimony is not repeated.
	for id in Residents.RESIDENTS:
		var game := MockGame.new()
		game.flags.chests.append(Residents.resolved(id))
		check(Residents.second_state(game.flags, id) == "locked",
			"second ask locked before testimony: " + id)
		check(Residents.converse(game, id), "converse complete: " + id)
		var voice: String = Residents.voice_id(id)
		check(game.flags.testimonies == [voice], "testimony recorded: " + id)
		check(game.said.size() == 1 and str(game.said[0]).contains(str(Lore.voice(voice)[0])),
			"testimony spoken: " + id)
		check(Residents.second_state(game.flags, id) == "offer",
			"testimony unlocks second ask: " + id)
		check(Residents.converse(game, id), "converse again: " + id)
		check(game.flags.testimonies == [voice], "no duplicate testimony: " + id)
		var second: Dictionary = Residents.SECOND[id]
		check(game.said.size() == 2
			and str(game.said[1]).contains(second.title)
			and str(game.said[1]).contains(second.ask),
			"second ask offered after testimony: " + id)
		check(Residents.second_ask(id) in game.flags.chests
			and Residents.second_state(game.flags, id) == "seeking",
			"second ask recorded seeking: " + id)
		game.free()

	# Behaviour: offer/seeking states never record a testimony early.
	var early := MockGame.new()
	check(Residents.converse(early, "bramble_cabin"), "converse offer")
	check(early.flags.testimonies.is_empty(), "no testimony at offer")
	check(Residents.converse(early, "bramble_cabin"), "converse seeking")
	check(early.flags.testimonies.is_empty(), "no testimony while seeking")
	early.free()

	# Plains wiring: source-level, since plains_settlement preloads the
	# whole Underroot chain (same approach as frontier_lore_depth_smoke).
	var plains_src := FileAccess.get_file_as_string(
		"res://scripts/underroot/plains_settlement.gd")
	check(plains_src.contains('"voice":voice if Lore.VOICES.has(voice) else ""'),
		"plains nearby carries voice only when one exists")
	for key in ["briar", "mapkeeper", "envoy"]:
		check(Lore.VOICES.has("plains-" + key), "plains voice exists: " + key)
	for key in ["reed", "quill", "signal"]:
		check(not Lore.VOICES.has("plains-" + key),
			"windgrass neighbour voiceless for now: " + key)
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	var civic := game_src.find("func plains_civic_interact()")
	check(civic >= 0, "plains civic interact exists")
	if civic >= 0:
		var body := game_src.substr(civic, 700)
		# Unified with Ch IV/V depth: civic talk routes through
		# ch45_talk_line, whose converse records the testimony and
		# speaks the oral history on first talk.
		check(body.contains("ch45_talk_line"), "civic talk records testimony via ch45")
		var depth_src := FileAccess.get_file_as_string("res://scripts/ch4_ch5_depth.gd")
		check(depth_src.contains("flags.testimonies.append(voice_id)"), "ch45 records testimony")
		check(depth_src.contains("Lore.voice(voice_id)[1]"), "ch45 speaks the account")
	print("frontier testimony wiring smoke: %d checks, failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
