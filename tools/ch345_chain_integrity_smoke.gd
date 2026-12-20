extends SceneTree
## Cross-chapter chain integrity (QA, Ember cover): the Ch II
## hinterland residents, the wayside voices, and the six
## resident-depth errand modules -- Ch III Lebellia wards, the
## Crownland ring residents, Ch IV Lumenwater/Brass, Ch IV
## Accord/Annex/Vault, Ch IV/V refuge + plains frontier
## (ch4_ch5_depth) and Ch V Open Sky neighbours -- each
## have a per-module smoke that plays that module alone on fresh
## flags. Nobody checked the modules against each other, or on
## one shared save, which is how a real campaign meets them:
##
## - quest ids unique across all five modules and Items.QUESTS
##   (a collision would alias journal/save state across chapters);
## - resident voice wiring disjoint across modules and every
##   wired voice real in Lore.VOICES (two modules claiming one
##   voice would double-record testimony / shadow errands);
## - flags.chests state keys disjoint across modules;
## - every "after" chain prerequisite exists in its own module,
##   is personal (the giver's own first errand, or the errand
##   that first brought the player to the giver), and the chain
##   graph is acyclic -- no orphan or circular gating;
## - giver/target are wired residents of the same module with a
##   real voice, rewards are real non-story materials (so a
##   reward can never mint a new top-level save field);
## - behaviourally: all errands play to completion through the
##   real converse() on ONE shared flags dict, in forward and
##   reverse module order, each conversation advancing exactly
##   the one errand it should (plus chain unlocks it causes),
##   rewards paid exactly once, and a post-completion round of
##   talks changing nothing. Reverse order matters: modules
##   whose quest_of_giver() takes no flags return a giver's
##   first errand forever, so a second ask added there would
##   be silently unreachable -- this playthrough is the guard.
##
## Wayside pattern differs again and is checked as it is: nine
## camp residents in three destination rings, no testimony and
## no locked state -- every errand offers at once, completion
## needs a visit_<destination> key that ANY talk with that
## person writes (so a pre-visit makes an errand ready the
## moment it is accepted, accepting an errand can ready its
## ring predecessor, and a delivery talk also accepts the
## destination resident's own errand), plus limited-stock
## supply stalls
## keyed wayside_buy_*. Its interact() takes the game node and
## reads the player position, so the shared save is driven
## through a mock game standing at each resident's spot.
## Frontier cover is locked by family: every plains-*, ring-*
## and hinterland-* voice in Lore.VOICES must be wired by a
## module this smoke plays, so a new frontier/ring voice
## cannot land unwired or double-wired unnoticed.
##
## Hinterland pattern differs and is checked as it is, not forced
## into the Ch III-V shape: first errands offer before testimony
## and complete by reading a record place (remember()), testimony
## is heard after the first errand, and the second ask (#354) is
## gated on that first errand plus testimony, keyed ch2hr_ by
## giver room. Its converse() takes the game node, so the shared
## save is driven through a mock game wrapping the same flags
## dict. The second-ask ring is a visiting permutation, not a
## gating cycle: each second ask gates only on its own giver.
##
## Tools-only; no save-format change, no mystery answered.
## Run: godot --headless --path . --script res://tools/ch345_chain_integrity_smoke.gd
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Hinterland = preload("res://scripts/hinterland_residents.gd")
const HinterlandSites = preload("res://scripts/hinterland_sites.gd")
const Wayside = preload("res://scripts/wayside_voices.gd")
const WaysideData = preload("res://scripts/hinterland_data.gd")

# Mock game for hinterland converse(game, room): wraps the very
# flags dict the Ch III-V modules play on, so one shared save is
# exercised across all chapters. Solo (no shared presence).
class HinterlandGame:
	extends Node
	var shared_presence: Node
	var flags: Dictionary
	var spoken := ""
	func save_game() -> bool: return true
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message
	func record_testimony(id: String) -> bool:
		if id in flags.testimonies: return false
		flags.testimonies.append(id); return true
# Duck-typed: wayside reads only global_position/alive, and a
# real Node3D has no global transform during SceneTree _init.
class WaysidePlayer:
	extends RefCounted
	var alive := true
	var global_position := Vector3.ZERO

# Mock game for wayside interact(game): same shared flags dict,
# solo, out of combat, player teleported to each resident's spot.
class WaysideGame:
	extends Node
	var shared_presence: Node
	var flags: Dictionary
	var player := WaysidePlayer.new()
	var spoken := ""
	var save_ok := true
	func in_combat() -> bool: return false
	func save_game() -> bool: return save_ok
	func _deny(message: String) -> bool: spoken = message; return false
	func say(message: String) -> void: spoken = message

# [label, module, quest floor, resident floor] -- floors are the
# exact counts on main at wave 19 (2026-12-19), tightened from the
# original seeding values after later ask tiers landed (Ch III
# fourth asks #386: 24->48, Ch IV third asks #365: 16->24 and
# 18->27, ring third asks #383: 40->60; Ch V third asks are the
# 27 already locked by #385, which fixed the 18 failures this
# smoke reported when that tier was still uncovered). A floor
# below the real count would let a whole tier drop silently
# while another module's growth masked it in the total.
const MODULES := [
	["ch3-wards", preload("res://scripts/ch3_lebellia_depth.gd"), 132, 12],
	["ch4-lumen-brass", preload("res://scripts/ch4_lumen_brass_depth.gd"), 56, 8],
	["ch4-accord-annex-vault", preload("res://scripts/ch4_annex_vault_accord_depth.gd"), 63, 9],
	["ch45-refuge-plains", preload("res://scripts/ch4_ch5_depth.gd"), 147, 21],
	["ch5-open-sky", preload("res://scripts/ch5_open_sky_neighbours.gd"), 135, 9],
	["crownland-ring", preload("res://scripts/ring_resident_depth.gd"), 340, 20],
]
var checks := 0
var failures := 0
var covered_errands := 0
var covered_residents := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH345_CHAIN_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	for source in m.VOICE_BY_SOURCE:
		if m.VOICE_BY_SOURCE[source] == voice_id:
			return source
	return ""

# Ch V neighbours keep second asks in a separate SECOND_QUESTS
# table with second_state()/ask2 keys (#357), unlike the single
# QUESTS-with-after pattern of Ch III/IV. These accessors unify
# both patterns so neither can drift out of cross-chapter cover.
func second_quests(m) -> Dictionary:
	var v = m.get("SECOND_QUESTS")
	return v if v is Dictionary else {}

# Ch V neighbours likewise keep third asks in THIRD_QUESTS with
# third_state()/ask3 keys, gated on the second ask completing.
func third_quests(m) -> Dictionary:
	var v = m.get("THIRD_QUESTS")
	return v if v is Dictionary else {}

# Fourth asks (wave 20): Ch V neighbours keep them in
# FOURTH_QUESTS with fourth_state()/ask4 keys, gated on the
# third ask completing; Ch IV fourth asks ride the single
# QUESTS-with-after pattern and need no accessor.
func fourth_quests(m) -> Dictionary:
	var v = m.get("FOURTH_QUESTS")
	return v if v is Dictionary else {}

# Fifth asks (wave 22): open-sky neighbours keep them in
# FIFTH_QUESTS with fifth_state()/ask5 keys, gated on the
# fourth ask completing.
func fifth_quests(m) -> Dictionary:
	var v = m.get("FIFTH_QUESTS")
	return v if v is Dictionary else {}

# Sixth asks (wave 24): open-sky neighbours keep them in
# SIXTH_QUESTS with sixth_state()/ask6 keys, gated on the
# fifth ask completing. Ring fifth asks ride FIFTH_QUESTS.
func sixth_quests(m) -> Dictionary:
	var v = m.get("SIXTH_QUESTS")
	return v if v is Dictionary else {}

# Seventh asks (story wave 09:30, registered wave 27): open-sky
# neighbours keep them in SEVENTH_QUESTS with seventh_state()/
# ask7 keys, gated on the sixth ask completing.
func seventh_quests(m) -> Dictionary:
	var v = m.get("SEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Eighth asks (wave 28): open-sky neighbours keep them in
# EIGHTH_QUESTS with eighth_state()/ask8 keys, gated on the
# seventh ask completing. Ring seventh asks ride SEVENTH_QUESTS.
func eighth_quests(m) -> Dictionary:
	var v = m.get("EIGHTH_QUESTS")
	return v if v is Dictionary else {}

# Ninth asks (wave 29 open-sky; story 11:30 ring): both keep
# them in NINTH_QUESTS with ninth_state()/ask9 keys, gated on
# the eighth ask completing. Ch IV seventh asks ride the
# single QUESTS-with-after pattern and need no accessor.
func ninth_quests(m) -> Dictionary:
	var v = m.get("NINTH_QUESTS")
	return v if v is Dictionary else {}

# Tenth asks (story 12:30 ring): TENTH_QUESTS with
# tenth_state()/ask10 keys, gated on the ninth ask completing.
# Ch V plains seventh asks ride QUESTS-with-after, no accessor.
func tenth_quests(m) -> Dictionary:
	var v = m.get("TENTH_QUESTS")
	return v if v is Dictionary else {}

# Eleventh asks (wave 31 ring; wave 32 open-sky):
# ELEVENTH_QUESTS with eleventh_state()/ask11 keys, gated on
# the tenth completing.
func eleventh_quests(m) -> Dictionary:
	var v = m.get("ELEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Twelfth asks (wave 32 ring): TWELFTH_QUESTS with
# twelfth_state()/ask12 keys, gated on the eleventh completing.
func twelfth_quests(m) -> Dictionary:
	var v = m.get("TWELFTH_QUESTS")
	return v if v is Dictionary else {}

# Thirteenth asks (wave 33 ring): THIRTEENTH_QUESTS with
# thirteenth_state()/ask13 keys, gated on the twelfth completing.
func thirteenth_quests(m) -> Dictionary:
	var v = m.get("THIRTEENTH_QUESTS")
	return v if v is Dictionary else {}

# Fourteenth asks (wave 34 ring): FOURTEENTH_QUESTS with
# fourteenth_state()/ask14 keys, gated on the thirteenth
# completing. (Wave 34 open-sky twelfth rides twelfth_quests.)
func fourteenth_quests(m) -> Dictionary:
	var v = m.get("FOURTEENTH_QUESTS")
	return v if v is Dictionary else {}

# Fifteenth asks (wave 35 ring): FIFTEENTH_QUESTS with
# fifteenth_state()/ask15 keys, gated on the fourteenth
# completing. (Wave 35 open-sky thirteenth rides
# thirteenth_quests.)
func fifteenth_quests(m) -> Dictionary:
	var v = m.get("FIFTEENTH_QUESTS")
	return v if v is Dictionary else {}

# Sixteenth asks (wave 36 ring): SIXTEENTH_QUESTS with
# sixteenth_state()/ask16 keys, gated on the fifteenth
# completing. (Wave 36 open-sky fourteenth rides
# fourteenth_quests.)
func sixteenth_quests(m) -> Dictionary:
	var v = m.get("SIXTEENTH_QUESTS")
	return v if v is Dictionary else {}

# Seventeenth asks (wave 37 ring): SEVENTEENTH_QUESTS with
# seventeenth_state()/ask17 keys, gated on the sixteenth
# completing. (Wave 37 open-sky fifteenth rides
# fifteenth_quests.)
func seventeenth_quests(m) -> Dictionary:
	var v = m.get("SEVENTEENTH_QUESTS")
	return v if v is Dictionary else {}

func all_quests(m) -> Dictionary:
	var merged: Dictionary = m.QUESTS.duplicate()
	for quest_id in second_quests(m):
		merged[quest_id] = second_quests(m)[quest_id]
	for quest_id in third_quests(m):
		merged[quest_id] = third_quests(m)[quest_id]
	for quest_id in fourth_quests(m):
		merged[quest_id] = fourth_quests(m)[quest_id]
	for quest_id in fifth_quests(m):
		merged[quest_id] = fifth_quests(m)[quest_id]
	for quest_id in sixth_quests(m):
		merged[quest_id] = sixth_quests(m)[quest_id]
	for quest_id in seventh_quests(m):
		merged[quest_id] = seventh_quests(m)[quest_id]
	for quest_id in eighth_quests(m):
		merged[quest_id] = eighth_quests(m)[quest_id]
	for quest_id in ninth_quests(m):
		merged[quest_id] = ninth_quests(m)[quest_id]
	for quest_id in tenth_quests(m):
		merged[quest_id] = tenth_quests(m)[quest_id]
	for quest_id in eleventh_quests(m):
		merged[quest_id] = eleventh_quests(m)[quest_id]
	for quest_id in twelfth_quests(m):
		merged[quest_id] = twelfth_quests(m)[quest_id]
	for quest_id in thirteenth_quests(m):
		merged[quest_id] = thirteenth_quests(m)[quest_id]
	for quest_id in fourteenth_quests(m):
		merged[quest_id] = fourteenth_quests(m)[quest_id]
	for quest_id in fifteenth_quests(m):
		merged[quest_id] = fifteenth_quests(m)[quest_id]
	for quest_id in sixteenth_quests(m):
		merged[quest_id] = sixteenth_quests(m)[quest_id]
	for quest_id in seventeenth_quests(m):
		merged[quest_id] = seventeenth_quests(m)[quest_id]
	return merged

func state_of(m, flags: Dictionary, quest_id: String) -> String:
	if seventeenth_quests(m).has(quest_id):
		return m.seventeenth_state(flags, quest_id)
	if sixteenth_quests(m).has(quest_id):
		return m.sixteenth_state(flags, quest_id)
	if fifteenth_quests(m).has(quest_id):
		return m.fifteenth_state(flags, quest_id)
	if fourteenth_quests(m).has(quest_id):
		return m.fourteenth_state(flags, quest_id)
	if thirteenth_quests(m).has(quest_id):
		return m.thirteenth_state(flags, quest_id)
	if twelfth_quests(m).has(quest_id):
		return m.twelfth_state(flags, quest_id)
	if eleventh_quests(m).has(quest_id):
		return m.eleventh_state(flags, quest_id)
	if tenth_quests(m).has(quest_id):
		return m.tenth_state(flags, quest_id)
	if ninth_quests(m).has(quest_id):
		return m.ninth_state(flags, quest_id)
	if eighth_quests(m).has(quest_id):
		return m.eighth_state(flags, quest_id)
	if seventh_quests(m).has(quest_id):
		return m.seventh_state(flags, quest_id)
	if sixth_quests(m).has(quest_id):
		return m.sixth_state(flags, quest_id)
	if fifth_quests(m).has(quest_id):
		return m.fifth_state(flags, quest_id)
	if fourth_quests(m).has(quest_id):
		return m.fourth_state(flags, quest_id)
	if third_quests(m).has(quest_id):
		return m.third_state(flags, quest_id)
	if second_quests(m).has(quest_id):
		return m.second_state(flags, quest_id)
	return m.state(flags, quest_id)

func keys_of(m, quest_id: String) -> Array:
	if seventeenth_quests(m).has(quest_id):
		return [m.seventeenth_ask_key(quest_id), m.seventeenth_met_key(quest_id),
			m.seventeenth_done_key(quest_id)]
	if sixteenth_quests(m).has(quest_id):
		return [m.sixteenth_ask_key(quest_id), m.sixteenth_met_key(quest_id),
			m.sixteenth_done_key(quest_id)]
	if fifteenth_quests(m).has(quest_id):
		return [m.fifteenth_ask_key(quest_id), m.fifteenth_met_key(quest_id),
			m.fifteenth_done_key(quest_id)]
	if fourteenth_quests(m).has(quest_id):
		return [m.fourteenth_ask_key(quest_id), m.fourteenth_met_key(quest_id),
			m.fourteenth_done_key(quest_id)]
	if thirteenth_quests(m).has(quest_id):
		return [m.thirteenth_ask_key(quest_id), m.thirteenth_met_key(quest_id),
			m.thirteenth_done_key(quest_id)]
	if twelfth_quests(m).has(quest_id):
		return [m.twelfth_ask_key(quest_id), m.twelfth_met_key(quest_id),
			m.twelfth_done_key(quest_id)]
	if eleventh_quests(m).has(quest_id):
		return [m.eleventh_ask_key(quest_id), m.eleventh_met_key(quest_id),
			m.eleventh_done_key(quest_id)]
	if tenth_quests(m).has(quest_id):
		return [m.tenth_ask_key(quest_id), m.tenth_met_key(quest_id),
			m.tenth_done_key(quest_id)]
	if ninth_quests(m).has(quest_id):
		return [m.ninth_ask_key(quest_id), m.ninth_met_key(quest_id),
			m.ninth_done_key(quest_id)]
	if eighth_quests(m).has(quest_id):
		return [m.eighth_ask_key(quest_id), m.eighth_met_key(quest_id),
			m.eighth_done_key(quest_id)]
	if seventh_quests(m).has(quest_id):
		return [m.seventh_ask_key(quest_id), m.seventh_met_key(quest_id),
			m.seventh_done_key(quest_id)]
	if sixth_quests(m).has(quest_id):
		return [m.sixth_ask_key(quest_id), m.sixth_met_key(quest_id),
			m.sixth_done_key(quest_id)]
	if fifth_quests(m).has(quest_id):
		return [m.fifth_ask_key(quest_id), m.fifth_met_key(quest_id),
			m.fifth_done_key(quest_id)]
	if fourth_quests(m).has(quest_id):
		return [m.fourth_ask_key(quest_id), m.fourth_met_key(quest_id),
			m.fourth_done_key(quest_id)]
	if third_quests(m).has(quest_id):
		return [m.third_ask_key(quest_id), m.third_met_key(quest_id),
			m.third_done_key(quest_id)]
	if second_quests(m).has(quest_id):
		return [m.second_ask_key(quest_id), m.second_met_key(quest_id),
			m.second_done_key(quest_id)]
	return [m.ask_key(quest_id), m.met_key(quest_id), m.done_key(quest_id)]

func hinterland_state(flags: Dictionary, quest_id: String) -> String:
	var room := quest_id.split(":")[1]
	if quest_id.begins_with("first:"):
		return Hinterland.state(flags, room)
	if quest_id.begins_with("ninth:"):
		return Hinterland.ninth_state(flags, room)
	if quest_id.begins_with("eighth:"):
		return Hinterland.eighth_state(flags, room)
	if quest_id.begins_with("seventh:"):
		return Hinterland.seventh_state(flags, room)
	if quest_id.begins_with("sixth:"):
		return Hinterland.sixth_state(flags, room)
	if quest_id.begins_with("fifth:"):
		return Hinterland.fifth_state(flags, room)
	if quest_id.begins_with("fourth:"):
		return Hinterland.fourth_state(flags, room)
	if quest_id.begins_with("third:"):
		return Hinterland.third_state(flags, room)
	return Hinterland.second_state(flags, room)

func snapshot(flags: Dictionary) -> Dictionary:
	var states := {}
	for room in Hinterland.RESIDENTS:
		states["ch2-hinterland:first:" + room] = Hinterland.state(flags, room)
		states["ch2-hinterland:second:" + room] = \
			Hinterland.second_state(flags, room)
		states["ch2-hinterland:third:" + room] = \
			Hinterland.third_state(flags, room)
		states["ch2-hinterland:fourth:" + room] = \
			Hinterland.fourth_state(flags, room)
		states["ch2-hinterland:fifth:" + room] = \
			Hinterland.fifth_state(flags, room)
		states["ch2-hinterland:sixth:" + room] = \
			Hinterland.sixth_state(flags, room)
		states["ch2-hinterland:seventh:" + room] = \
			Hinterland.seventh_state(flags, room)
		states["ch2-hinterland:eighth:" + room] = \
			Hinterland.eighth_state(flags, room)
		states["ch2-hinterland:ninth:" + room] = \
			Hinterland.ninth_state(flags, room)
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			states[entry[0] + ":" + quest_id] = state_of(entry[1], flags, quest_id)
	for person in Wayside.PEOPLE:
		states["wayside:" + person] = Wayside.state(flags, person)
	return states

# One conversation that should advance exactly played quest
# from_state -> to_state. The only other permitted transitions
# are chain unlocks (locked -> offer) of errands gated on the
# played errand completing. Anything else is cross-talk: a talk
# pressing a second errand on the player, or state leaking
# between chapters sharing one save.
func assert_transition(before: Dictionary, after: Dictionary,
		played_key: String, from_state: String, to_state: String,
		met_person: String = "") -> void:
	check(before.get(played_key, "") == from_state
		and after.get(played_key, "") == to_state,
		"transition %s %s->%s, got %s->%s" % [played_key, from_state,
			to_state, before.get(played_key, "?"), after.get(played_key, "?")])
	for key in before:
		if key == played_key or before[key] == after[key]:
			continue
		var unlock: bool = before[key] == "locked" and after[key] == "offer" \
			and to_state == "complete"
		# Wayside visit keys: talking to a person readies the one
		# ring errand destined for them, if it was seeking, and
		# accepts that resident's own errand if it was on offer
		# (ready at once when its destination was already visited).
		var met: bool = met_person != "" and key.begins_with("wayside:") \
			and str(Wayside.PEOPLE[key.trim_prefix("wayside:")][1]) == met_person \
			and before[key] == "seeking" and after[key] == "ready"
		var accepted: bool = met_person != "" \
			and key == "wayside:" + met_person \
			and before[key] == "offer" \
			and after[key] in ["seeking", "ready"]
		check(unlock or met or accepted,
			"no cross-talk on %s talk: %s %s->%s" % [
			played_key, key, before[key], after[key]])

func talk(flags: Dictionary, m, source: String, played_key: String,
		from_state: String, to_state: String) -> Dictionary:
	var before := snapshot(flags)
	var result: Dictionary = m.converse(flags, source)
	assert_transition(before, snapshot(flags), played_key, from_state, to_state)
	return result

# One hinterland conversation (or record read) on the shared save,
# held to the same exactly-one-transition rule. The testimony talk
# is played as second: locked->offer; a first completion unlocks
# nothing else, since its second ask still needs testimony.
func talk_hinterland(game: HinterlandGame, room: String, played_key: String,
		from_state: String, to_state: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.converse(game, room), "hinterland converse handles " + room)
	assert_transition(before, snapshot(game.flags), played_key,
		from_state, to_state)

func read_record(game: HinterlandGame, target: String, played_key: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.remember(game, target), "record read lands: " + target)
	assert_transition(before, snapshot(game.flags), played_key,
		"seeking", "ready")

func talk_wayside(game: WaysideGame, person: String, played_key: String,
		from_state: String, to_state: String) -> void:
	game.player.global_position = Wayside.spot(person)
	var before := snapshot(game.flags)
	check(Wayside.action(game) == ["talk", person],
		"wayside spot resolves to talk: " + person)
	check(Wayside.interact(game), "wayside interact handles " + person)
	assert_transition(before, snapshot(game.flags), played_key,
		from_state, to_state, person)

func structural() -> void:
	var quest_owner := {}
	var voice_owner := {}
	var key_owner := {}
	var prefixes := {}
	var total_quests := 0
	var total_residents := 0
	for entry in MODULES:
		var label: String = entry[0]
		var m = entry[1]
		check(all_quests(m).size() >= entry[2],
			"%s quest floor %d, got %d" % [label, entry[2], all_quests(m).size()])
		check(all_quests(m).size() == m.QUESTS.size()
			+ second_quests(m).size() + third_quests(m).size()
			+ fourth_quests(m).size() + fifth_quests(m).size()
			+ sixth_quests(m).size() + seventh_quests(m).size()
			+ eighth_quests(m).size() + ninth_quests(m).size()
			+ tenth_quests(m).size() + eleventh_quests(m).size()
			+ twelfth_quests(m).size() + thirteenth_quests(m).size()
			+ fourteenth_quests(m).size() + fifteenth_quests(m).size()
			+ sixteenth_quests(m).size() + seventeenth_quests(m).size(),
			label + " quest ids disjoint across rounds")
		check(m.VOICE_BY_SOURCE.size() >= entry[3],
			"%s resident floor %d, got %d" % [label, entry[3],
				m.VOICE_BY_SOURCE.size()])
		total_quests += all_quests(m).size()
		total_residents += m.VOICE_BY_SOURCE.size()
		var prefix: String = m.ask_key("").trim_suffix("ask_")
		check(not prefixes.has(prefix),
			"chest-key prefix disjoint: " + label + " " + prefix)
		prefixes[prefix] = label
		for source in m.VOICE_BY_SOURCE:
			var voice: String = m.VOICE_BY_SOURCE[source]
			check(Lore.VOICES.has(voice),
				"wired voice real: %s %s -> %s" % [label, source, voice])
			check(not voice_owner.has(voice),
				"voice wired by one module only: %s (%s vs %s)" % [
					voice, voice_owner.get(voice, "?"), label])
			voice_owner[voice] = label
		for quest_id in all_quests(m):
			var quest: Dictionary = all_quests(m)[quest_id]
			var at: String = label + ":" + quest_id
			check(not quest_owner.has(quest_id),
				"quest id unique across chapters: %s (%s vs %s)" % [
					quest_id, quest_owner.get(quest_id, "?"), label])
			quest_owner[quest_id] = label
			check(not Items.QUESTS.has(quest_id),
				"quest id disjoint from Items.QUESTS: " + at)
			for key in keys_of(m, quest_id):
				check(not key_owner.has(key),
					"chest key disjoint: %s (%s vs %s)" % [
						key, key_owner.get(key, "?"), label])
				key_owner[key] = label
			check(quest.giver != quest.target, "giver != target: " + at)
			for role in ["giver", "target"]:
				check(Lore.VOICES.has(quest[role]),
					"%s voice real: %s %s" % [role, at, quest[role]])
				check(source_of(m, str(quest[role])) != "",
					"%s is a wired resident of its module: %s %s" % [
						role, at, quest[role]])
			check(Items.ITEMS.has(quest.material)
				and not quest.material in Items.STORY_ITEMS
				and int(quest.count) > 0 and int(quest.coins) > 0,
				"reward real, bag-only, positive: " + at)
			for field in ["name", "ask", "remind", "target_line", "done"]:
				check(not str(quest.get(field, "")).is_empty(),
					"field present (%s): %s" % [field, at])
			# Chain gate: prerequisite in-module, personal, acyclic.
			var after := str(quest.get("after", ""))
			if after == "":
				continue
			check(after != quest_id and all_quests(m).has(after),
				"after prerequisite exists in-module: %s -> %s" % [at, after])
			if not all_quests(m).has(after):
				continue
			var pre: Dictionary = all_quests(m)[after]
			check(pre.giver == quest.giver or pre.target == quest.giver,
				"after is personal (own first / kindness received): "
				+ at + " -> " + after)
			var seen := {quest_id: true}
			var cur := after
			var acyclic := true
			while cur != "":
				if seen.has(cur):
					acyclic = false
					break
				seen[cur] = true
				cur = str(all_quests(m)[cur].get("after", ""))
			check(acyclic, "after chain acyclic: " + at)
	# Ch II hinterland: same disjointness ledger, adapted shape.
	check(Hinterland.RESIDENTS.size() >= 9, "hinterland resident floor 9")
	check(Hinterland.SECOND.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one second ask")
	check(Hinterland.THIRD.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one third ask")
	check(Hinterland.FOURTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one fourth ask")
	check(Hinterland.FIFTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one fifth ask")
	check(Hinterland.SIXTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one sixth ask")
	check(Hinterland.SEVENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one seventh ask")
	check(Hinterland.EIGHTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one eighth ask")
	check(Hinterland.NINTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one ninth ask")
	check(Hinterland.VOICES.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one voice")
	for prefix in ["hinterland_", "ch2hr_"]:
		check(not prefixes.has(prefix),
			"chest-key prefix disjoint: ch2-hinterland " + prefix)
		prefixes[prefix] = "ch2-hinterland"
	var record_targets := {}
	var second_targets := {}
	var third_targets := {}
	var fourth_targets := {}
	var fifth_targets := {}
	var sixth_targets := {}
	var seventh_targets := {}
	var eighth_targets := {}
	var ninth_targets := {}
	for room in Hinterland.RESIDENTS:
		var first: Dictionary = Hinterland.RESIDENTS[room]
		var at: String = "ch2-hinterland:" + room
		total_quests += 8
		total_residents += 1
		for quest_id in [room, "hinterland_first_" + room,
				"hinterland_second_" + room,
				"hinterland_third_" + room,
				"hinterland_fourth_" + room,
				"hinterland_fifth_" + room,
				"hinterland_sixth_" + room,
				"hinterland_seventh_" + room,
				"hinterland_eighth_" + room,
				"hinterland_ninth_" + room]:
			check(not quest_owner.has(quest_id),
				"quest id unique across chapters: " + quest_id)
			check(not Items.QUESTS.has(quest_id),
				"quest id disjoint from Items.QUESTS: " + quest_id)
			quest_owner[quest_id] = "ch2-hinterland"
		var voice: String = Hinterland.voice_id(room)
		check(Lore.VOICES.has(voice), "wired voice real: " + at + " " + voice)
		check(not voice_owner.has(voice),
			"voice wired by one module only: " + voice)
		voice_owner[voice] = "ch2-hinterland"
		for key in [Hinterland.accepted(room), Hinterland.resolved(room),
				Hinterland.record(str(first.target)),
				Hinterland.second_ask(room), Hinterland.second_met(room),
				Hinterland.second_done(room), Hinterland.third_ask(room),
				Hinterland.third_met(room), Hinterland.third_done(room),
				Hinterland.fourth_ask(room), Hinterland.fourth_met(room),
				Hinterland.fourth_done(room), Hinterland.fifth_ask(room),
				Hinterland.fifth_met(room), Hinterland.fifth_done(room),
				Hinterland.sixth_ask(room), Hinterland.sixth_met(room),
				Hinterland.sixth_done(room), Hinterland.seventh_ask(room),
				Hinterland.seventh_met(room), Hinterland.seventh_done(room),
				Hinterland.eighth_ask(room), Hinterland.eighth_met(room),
				Hinterland.eighth_done(room), Hinterland.ninth_ask(room),
				Hinterland.ninth_met(room), Hinterland.ninth_done(room)]:
			check(not key_owner.has(key), "chest key disjoint: " + key)
			key_owner[key] = "ch2-hinterland"
		check(first.target != room, "first target != giver: " + at)
		check(HinterlandSites.SITES.has(first.target)
			or HinterlandSites.PASSAGES.has(first.target),
			"first record place real: %s -> %s" % [at, first.target])
		check(not record_targets.has(first.target),
			"record place read by one resident: " + str(first.target))
		record_targets[first.target] = room
		for field in ["name", "role", "art", "title", "ask", "done"]:
			check(not str(first.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(first.material)
			and not first.material in Items.STORY_ITEMS
			and int(first.count) > 0 and int(first.coins) > 0,
			"reward real, bag-only, positive: " + at + ":first")
		check(Hinterland.SECOND.has(room), "second ask exists: " + at)
		if not Hinterland.SECOND.has(room):
			continue
		var second: Dictionary = Hinterland.SECOND[room]
		check(Hinterland.RESIDENTS.has(second.target),
			"second target is a resident: " + at)
		check(second.target != room, "second giver != target: " + at)
		check(second.target != first.target,
			"second pairing does not repeat first: " + at)
		check(not second_targets.has(second.target),
			"second ring visits target once: " + str(second.target))
		second_targets[second.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(second.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(second.material)
			and not second.material in Items.STORY_ITEMS
			and int(second.count) > 0 and int(second.coins) > 0,
			"reward real, bag-only, positive: " + at + ":second")
		var fresh := {"chests": [], "testimonies": []}
		check(Hinterland.state(fresh, room) == "offer",
			"first offers before testimony: " + at)
		check(Hinterland.second_state(fresh, room) == "locked",
			"second locked on fresh save: " + at)
		var first_done := {"chests": [Hinterland.resolved(room)],
			"testimonies": []}
		check(Hinterland.second_state(first_done, room) == "locked",
			"second locked until testimony heard: " + at)
		first_done.testimonies.append(voice)
		check(Hinterland.second_state(first_done, room) == "offer",
			"second offers after first + testimony: " + at)
		check(Hinterland.third_state(first_done, room) == "locked",
			"third locked until second complete: " + at)
		check(Hinterland.THIRD.has(room), "third ask exists: " + at)
		if Hinterland.THIRD.has(room):
			var third: Dictionary = Hinterland.THIRD[room]
			check(Hinterland.RESIDENTS.has(third.target),
				"third target is a resident: " + at)
			check(third.target != room, "third giver != target: " + at)
			check(third.target != first.target,
				"third pairing does not repeat first: " + at)
			check(third.target != second.target,
				"third pairing does not repeat second: " + at)
			check(not third_targets.has(third.target),
				"third ring visits target once: " + str(third.target))
			third_targets[third.target] = room
			for field in ["title", "ask", "remind", "target_line", "done"]:
				check(not str(third.get(field, "")).is_empty(),
					"field present (%s): %s" % [field, at])
			check(Items.ITEMS.has(third.material)
				and not third.material in Items.STORY_ITEMS
				and int(third.count) > 0 and int(third.coins) > 0,
				"reward real, bag-only, positive: " + at + ":third")
			var second_done := {"chests": [Hinterland.resolved(room),
				Hinterland.second_done(room)], "testimonies": [voice]}
			check(Hinterland.third_state(second_done, room) == "offer",
				"third offers after second complete: " + at)
			check(Hinterland.fourth_state(second_done, room) == "locked",
				"fourth locked until third complete: " + at)
		check(Hinterland.FOURTH.has(room), "fourth ask exists: " + at)
		if Hinterland.FOURTH.has(room):
			var fourth: Dictionary = Hinterland.FOURTH[room]
			check(Hinterland.RESIDENTS.has(fourth.target),
				"fourth target is a resident: " + at)
			check(fourth.target != room, "fourth giver != target: " + at)
			check(fourth.target != second.target,
				"fourth pairing does not repeat second: " + at)
			if Hinterland.THIRD.has(room):
				check(fourth.target != Hinterland.THIRD[room].target,
					"fourth pairing does not repeat third: " + at)
			check(not fourth_targets.has(fourth.target),
				"fourth ring visits target once: " + str(fourth.target))
			fourth_targets[fourth.target] = room
			for field in ["title", "ask", "remind", "target_line", "done"]:
				check(not str(fourth.get(field, "")).is_empty(),
					"field present (%s): %s" % [field, at])
			check(Items.ITEMS.has(fourth.material)
				and not fourth.material in Items.STORY_ITEMS
				and int(fourth.count) > 0 and int(fourth.coins) > 0,
				"reward real, bag-only, positive: " + at + ":fourth")
			var third_done := {"chests": [Hinterland.resolved(room),
				Hinterland.second_done(room), Hinterland.third_done(room)],
				"testimonies": [voice]}
			check(Hinterland.fourth_state(third_done, room) == "offer",
				"fourth offers after third complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.FIFTH.has(room), "fifth ask exists: " + at)
		if not Hinterland.FIFTH.has(room):
			continue
		var fifth: Dictionary = Hinterland.FIFTH[room]
		check(Hinterland.RESIDENTS.has(fifth.target),
			"fifth target is a resident: " + at)
		check(fifth.target != room, "fifth giver != target: " + at)
		for earlier in [Hinterland.RESIDENTS[room], Hinterland.SECOND[room],
				Hinterland.THIRD[room], Hinterland.FOURTH[room]]:
			check(fifth.target != earlier.target,
				"fifth pairing does not repeat earlier: " + at)
		check(not fifth_targets.has(fifth.target),
			"fifth ring visits target once: " + str(fifth.target))
		fifth_targets[fifth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(fifth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(fifth.material)
			and not fifth.material in Items.STORY_ITEMS
			and int(fifth.count) > 0 and int(fifth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":fifth")
		var voice: String = Hinterland.voice_id(room)
		var fourth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room)], "testimonies": [voice]}
		check(Hinterland.fifth_state(fourth_done, room) == "offer",
			"fifth offers after fourth complete: " + at)
		var third_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room)],
			"testimonies": [voice]}
		check(Hinterland.fifth_state(third_done, room) == "locked",
			"fifth locked until fourth complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.SIXTH.has(room), "sixth ask exists: " + at)
		if not Hinterland.SIXTH.has(room):
			continue
		var sixth: Dictionary = Hinterland.SIXTH[room]
		check(Hinterland.RESIDENTS.has(sixth.target),
			"sixth target is a resident: " + at)
		check(sixth.target != room, "sixth giver != target: " + at)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room]]:
			check(sixth.target != earlier.target,
				"sixth pairing does not repeat earlier: " + at)
		check(not sixth_targets.has(sixth.target),
			"sixth ring visits target once: " + str(sixth.target))
		sixth_targets[sixth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(sixth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(sixth.material)
			and not sixth.material in Items.STORY_ITEMS
			and int(sixth.count) > 0 and int(sixth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":sixth")
		var voice: String = Hinterland.voice_id(room)
		var fifth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.sixth_state(fifth_done, room) == "offer",
			"sixth offers after fifth complete: " + at)
		var fourth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room)], "testimonies": [voice]}
		check(Hinterland.sixth_state(fourth_done, room) == "locked",
			"sixth locked until fifth complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.SEVENTH.has(room), "seventh ask exists: " + at)
		if not Hinterland.SEVENTH.has(room):
			continue
		var seventh: Dictionary = Hinterland.SEVENTH[room]
		check(Hinterland.RESIDENTS.has(seventh.target),
			"seventh target is a resident: " + at)
		check(seventh.target != room, "seventh giver != target: " + at)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room],
				Hinterland.SIXTH[room]]:
			check(seventh.target != earlier.target,
				"seventh pairing does not repeat earlier: " + at)
		check(not seventh_targets.has(seventh.target),
			"seventh ring visits target once: " + str(seventh.target))
		seventh_targets[seventh.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(seventh.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(seventh.material)
			and not seventh.material in Items.STORY_ITEMS
			and int(seventh.count) > 0 and int(seventh.coins) > 0,
			"reward real, bag-only, positive: " + at + ":seventh")
		var voice: String = Hinterland.voice_id(room)
		var sixth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room)], "testimonies": [voice]}
		check(Hinterland.seventh_state(sixth_done, room) == "offer",
			"seventh offers after sixth complete: " + at)
		var fifth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.seventh_state(fifth_done, room) == "locked",
			"seventh locked until sixth complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.EIGHTH.has(room), "eighth ask exists: " + at)
		if not Hinterland.EIGHTH.has(room):
			continue
		var eighth: Dictionary = Hinterland.EIGHTH[room]
		check(Hinterland.RESIDENTS.has(eighth.target),
			"eighth target is a resident: " + at)
		check(eighth.target != room, "eighth giver != target: " + at)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room],
				Hinterland.SIXTH[room], Hinterland.SEVENTH[room]]:
			check(eighth.target != earlier.target,
				"eighth pairing does not repeat rounds 2-7: " + at)
		check(not eighth_targets.has(eighth.target),
			"eighth ring visits target once: " + str(eighth.target))
		eighth_targets[eighth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(eighth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(eighth.material)
			and not eighth.material in Items.STORY_ITEMS
			and int(eighth.count) > 0 and int(eighth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":eighth")
		var voice: String = Hinterland.voice_id(room)
		var seventh_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.eighth_state(seventh_done, room) == "offer",
			"eighth offers after seventh complete: " + at)
		var sixth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room)], "testimonies": [voice]}
		check(Hinterland.eighth_state(sixth_done, room) == "locked",
			"eighth locked until seventh complete: " + at)

	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.NINTH.has(room), "ninth ask exists: " + at)
		if not Hinterland.NINTH.has(room):
			continue
		var ninth: Dictionary = Hinterland.NINTH[room]
		check(Hinterland.RESIDENTS.has(ninth.target),
			"ninth target is a resident: " + at)
		check(ninth.target != room, "ninth giver != target: " + at)
		for earlier in [Hinterland.SECOND[room], Hinterland.THIRD[room],
				Hinterland.FOURTH[room], Hinterland.FIFTH[room],
				Hinterland.SIXTH[room], Hinterland.SEVENTH[room],
				Hinterland.EIGHTH[room]]:
			check(ninth.target != earlier.target,
				"ninth pairing does not repeat rounds 2-8: " + at)
		check(not ninth_targets.has(ninth.target),
			"ninth ring visits target once: " + str(ninth.target))
		ninth_targets[ninth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(ninth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(ninth.material)
			and not ninth.material in Items.STORY_ITEMS
			and int(ninth.count) > 0 and int(ninth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":ninth")
		var voice: String = Hinterland.voice_id(room)
		var eighth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room)], "testimonies": [voice]}
		check(Hinterland.ninth_state(eighth_done, room) == "offer",
			"ninth offers after eighth complete: " + at)
		var seventh_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.ninth_state(seventh_done, room) == "locked",
			"ninth locked until eighth complete: " + at)
	check(ninth_targets.size() == Hinterland.RESIDENTS.size(),
		"ninth ring covers every resident")
	check(eighth_targets.size() == Hinterland.RESIDENTS.size(),
		"eighth ring covers every resident")
	check(seventh_targets.size() == Hinterland.RESIDENTS.size(),
		"seventh ring covers every resident")
	check(sixth_targets.size() == Hinterland.RESIDENTS.size(),
		"sixth ring covers every resident")
	check(fifth_targets.size() == Hinterland.RESIDENTS.size(),
		"fifth ring covers every resident")
	check(second_targets.size() == Hinterland.RESIDENTS.size(),
		"second ring covers every resident")
	check(third_targets.size() == Hinterland.RESIDENTS.size(),
		"third ring covers every resident")
	check(fourth_targets.size() == Hinterland.RESIDENTS.size(),
		"fourth ring covers every resident")
	check(Hinterland.state({"chests": []}, "no_such_room") == ""
		and Hinterland.second_state({"chests": []}, "no_such_room") == ""
		and Hinterland.third_state({"chests": []}, "no_such_room") == ""
		and Hinterland.fourth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.fifth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.sixth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.seventh_state({"chests": []}, "no_such_room") == ""
		and Hinterland.eighth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.ninth_state({"chests": []}, "no_such_room") == "",
		"unknown hinterland room fails closed")
	# Wayside voices: same disjointness ledger, adapted shape.
	# No voices/testimony and no gating: destination rings are
	# a visiting permutation (each person is exactly one
	# errand's destination), not a chain prerequisite.
	check(Wayside.PEOPLE.size() >= 9, "wayside resident floor 9")
	check(Wayside.REPLIES.size() == Wayside.PEOPLE.size(),
		"every wayside resident has exactly one reply")
	check(not prefixes.has("wayside_"),
		"chest-key prefix disjoint: wayside wayside_")
	prefixes["wayside_"] = "wayside"
	var wayside_names := {}
	var wayside_dests := {}
	for person in Wayside.PEOPLE:
		var row: Array = Wayside.PEOPLE[person]
		var at: String = "wayside:" + person
		total_quests += 1
		total_residents += 1
		check(not quest_owner.has(person),
			"quest id unique across chapters: " + at)
		check(not Items.QUESTS.has(person),
			"quest id disjoint from Items.QUESTS: " + at)
		quest_owner[person] = "wayside"
		check(not wayside_names.has(row[0]),
			"wayside name unique: " + str(row[0]))
		wayside_names[row[0]] = person
		check(Wayside.PEOPLE.has(row[1]) and row[1] != person,
			"wayside destination is another resident: " + at)
		check(not wayside_dests.has(row[1]),
			"wayside ring visits destination once: " + str(row[1]))
		wayside_dests[row[1]] = person
		check(Wayside.REPLIES.has(person)
			and not str(Wayside.REPLIES[person]).is_empty(),
			"wayside reply present: " + at)
		for field in [0, 2, 3]:
			check(not str(row[field]).is_empty(),
				"wayside field present (%d): %s" % [field, at])
		check(Items.ITEMS.has(row[4])
			and not row[4] in Items.STORY_ITEMS
			and int(row[5]) > 0 and int(row[6]) > 0,
			"reward real, bag-only, positive: " + at)
		for key in [Wayside.key("ask", person), Wayside.key("done", person),
				Wayside.key("visit", person)]:
			check(not key_owner.has(key), "chest key disjoint: " + key)
			key_owner[key] = "wayside"
		var spot: Vector3 = Wayside.spot(person)
		check(is_finite(spot.x) and WaysideData.local_only(spot),
			"wayside spot real and local-only reachable: " + at)
		# State machine as implemented: offer at once (no locked
		# state, no testimony), ready only via the destination
		# visit key, complete via the done key.
		check(Wayside.state({"chests": []}, person) == "offer",
			"wayside offers on a fresh save: " + at)
		check(Wayside.state({"chests": [Wayside.key("ask", person)]},
			person) == "seeking", "wayside seeking after accept: " + at)
		check(Wayside.state({"chests": [Wayside.key("ask", person),
			Wayside.key("visit", str(row[1]))]}, person) == "ready",
			"wayside ready after destination visit: " + at)
		check(Wayside.state({"chests": [Wayside.key("done", person)]},
			person) == "complete", "wayside complete via done key: " + at)
		# Destination ring closes back on the giver.
		var cur: String = person
		var ring_seen := {}
		while not ring_seen.has(cur):
			ring_seen[cur] = true
			cur = str(Wayside.PEOPLE[cur][1])
		check(cur == person and ring_seen.size() >= 2,
			"wayside destination ring closes: " + at)
	check(wayside_dests.size() == Wayside.PEOPLE.size(),
		"wayside rings cover every resident")
	check(Wayside.STOCK.size() >= 3, "wayside stock stall floor 3")
	for person in Wayside.STOCK:
		var at: String = "wayside-stock:" + person
		check(Wayside.PEOPLE.has(person), "stock keeper is a resident: " + at)
		var ware: String = Wayside.STOCK[person][0]
		check(Items.ITEMS.has(ware) and not ware in Items.STORY_ITEMS,
			"stock ware real, bag-only: " + at)
		check(Wayside.price(person)
			== maxi(int(Wayside.STOCK[person][1]),
				int(Items.ITEMS[ware].value))
			and Wayside.price(person) > 0,
			"stock price is listed-or-value, positive: " + at)
		for i in Wayside.LIMIT:
			var key: String = Wayside.key("buy", person + "_" + str(i))
			check(not key_owner.has(key), "chest key disjoint: " + key)
			key_owner[key] = "wayside"
	# Frontier/ring voice families fully wired in covered modules.
	for voice in Lore.VOICES:
		if voice.begins_with("plains-") or voice.begins_with("ring-") \
				or voice.begins_with("hinterland-"):
			check(voice_owner.has(voice),
				"frontier/ring/hinterland voice wired in cover: " + voice)
	covered_errands = total_quests
	covered_residents = total_residents
	check(total_quests >= 293,
		"errands across chapters >= 293, got %d" % total_quests)
	check(total_residents >= 97,
		"wired residents across chapters >= 97, got %d" % total_residents)
	# Items.QUESTS chain references resolve and cannot cycle, so
	# the board-quest graph the depth errands share ids-space
	# with is itself sound.
	for quest_id in Items.QUESTS:
		var seen := {quest_id: true}
		var stack: Array = Items.QUESTS[quest_id].get("after", []).duplicate()
		var sound := true
		while not stack.is_empty():
			var cur: String = stack.pop_back()
			if not Items.QUESTS.has(cur):
				sound = false
				break
			if seen.has(cur):
				continue
			seen[cur] = true
			stack.append_array(Items.QUESTS[cur].get("after", []))
		check(sound, "Items.QUESTS after refs resolve: " + quest_id)

func playthrough(reverse: bool) -> void:
	var order_label := "reverse" if reverse else "forward"
	var flags := {"chests": [], "testimonies": ["bramble"],
		"bag": {}, "coins": 40}
	var save_keys := flags.keys()
	var game := HinterlandGame.new()
	game.flags = flags
	check(is_same(game.flags, flags),
		order_label + " hinterland mock wraps the shared save")
	var wayside_game := WaysideGame.new()
	wayside_game.flags = flags
	check(is_same(wayside_game.flags, flags),
		order_label + " wayside mock wraps the shared save")
	# Before any testimony, every Ch III-V errand is locked: the
	# after-gate fails closed on a fresh/old save. Hinterland
	# first errands offer instead (testimony follows them), while
	# their second asks stay locked.
	for room in Hinterland.RESIDENTS:
		check(Hinterland.state(flags, room) == "offer",
			"%s hinterland first offers: %s" % [order_label, room])
		check(Hinterland.second_state(flags, room) == "locked",
			"%s hinterland second locked: %s" % [order_label, room])
		check(Hinterland.third_state(flags, room) == "locked",
			"%s hinterland third locked: %s" % [order_label, room])
		check(Hinterland.fourth_state(flags, room) == "locked",
			"%s hinterland fourth locked: %s" % [order_label, room])
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			check(state_of(entry[1], flags, quest_id) == "locked",
				"%s locked before testimony: %s:%s" % [
					order_label, entry[0], quest_id])
	# Wayside errands have no testimony gate: they offer at once
	# and record no testimony of their own.
	for person in Wayside.PEOPLE:
		check(Wayside.state(flags, person) == "offer",
			"%s wayside offers before testimony: %s" % [order_label, person])
	# First talks record each resident's testimony exactly once
	# and accept no errand as a side effect.
	for entry in MODULES:
		for source in entry[1].VOICE_BY_SOURCE:
			var talk_result: Dictionary = entry[1].converse(flags, source)
			check(talk_result.testimony,
				"%s testimony recorded: %s %s" % [order_label, entry[0], source])
	check(flags.chests.is_empty(),
		order_label + " testimony talks accept no errand")
	var resident_total := 0
	for entry in MODULES:
		resident_total += entry[1].VOICE_BY_SOURCE.size()
	check(flags.testimonies.size() == resident_total + 1,
		"%s testimonies = residents + prior, got %d" % [
			order_label, flags.testimonies.size()])
	# With testimonies in, ungated errands offer and chain-gated
	# errands stay locked until their prerequisite completes.
	var refs: Array = []
	for room in Hinterland.RESIDENTS:
		refs.append(["ch2-hinterland", Hinterland, "first:" + room])
		refs.append(["ch2-hinterland", Hinterland, "second:" + room])
		refs.append(["ch2-hinterland", Hinterland, "third:" + room])
		refs.append(["ch2-hinterland", Hinterland, "fourth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "fifth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "sixth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "seventh:" + room])
		refs.append(["ch2-hinterland", Hinterland, "eighth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "ninth:" + room])
	for person in Wayside.PEOPLE:
		refs.append(["wayside", Wayside, person])
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			refs.append([entry[0], entry[1], quest_id])
			var gated := str(all_quests(entry[1])[quest_id].get("after", "")) != ""
			check(state_of(entry[1], flags, quest_id)
				== ("locked" if gated else "offer"),
				"%s initial gate: %s:%s" % [order_label, entry[0], quest_id])
	if reverse:
		refs.reverse()
	# Play every errand end to end on this one save, always
	# taking the first offer in scan order. No progress in a
	# full pass means an orphan/circular/shadowed errand.
	var remaining := refs.size()
	var expected_coins := 40
	var expected_bag := {}
	var guard := 0
	while remaining > 0 and guard <= refs.size() + 1:
		guard += 1
		var progressed := false
		for ref in refs:
			var m = ref[1]
			var quest_id: String = ref[2]
			if ref[0] == "ch2-hinterland":
				if hinterland_state(flags, quest_id) != "offer":
					continue
				var room: String = quest_id.split(":")[1]
				var hkey: String = ref[0] + ":" + quest_id
				var hquest: Dictionary = Hinterland.RESIDENTS[room] \
					if quest_id.begins_with("first:") \
					else Hinterland.NINTH[room] \
					if quest_id.begins_with("ninth:") \
					else Hinterland.EIGHTH[room] \
					if quest_id.begins_with("eighth:") \
					else Hinterland.SEVENTH[room] \
					if quest_id.begins_with("seventh:") \
					else Hinterland.SIXTH[room] \
					if quest_id.begins_with("sixth:") \
					else Hinterland.FIFTH[room] \
					if quest_id.begins_with("fifth:") \
					else Hinterland.FOURTH[room] \
					if quest_id.begins_with("fourth:") \
					else Hinterland.THIRD[room] \
					if quest_id.begins_with("third:") \
					else Hinterland.SECOND[room]
				talk_hinterland(game, room, hkey, "offer", "seeking")
				if quest_id.begins_with("first:"):
					read_record(game, str(hquest.target), hkey)
				else:
					talk_hinterland(game, str(hquest.target), hkey,
						"seeking", "ready")
				var hcoins: int = flags.coins
				var hbag: int = int(flags.bag.get(hquest.material, 0))
				talk_hinterland(game, room, hkey, "ready", "complete")
				check(flags.coins == hcoins + int(hquest.coins),
					"%s coins paid once: %s" % [order_label, hkey])
				check(int(flags.bag.get(hquest.material, 0))
					== hbag + int(hquest.count),
					"%s material paid once: %s" % [order_label, hkey])
				expected_coins += int(hquest.coins)
				expected_bag[hquest.material] = int(
					expected_bag.get(hquest.material, 0)) + int(hquest.count)
				if quest_id.begins_with("first:"):
					# Testimony talk unlocks exactly the second ask.
					talk_hinterland(game, room,
						"ch2-hinterland:second:" + room, "locked", "offer")
					check(Hinterland.voice_id(room) in flags.testimonies,
						"%s hinterland testimony heard: %s" % [
							order_label, room])
				remaining -= 1
				progressed = true
				continue
			if ref[0] == "wayside":
				# A delivery talk may already have accepted this
				# errand, so play from whatever state it is in.
				var wstate: String = Wayside.state(flags, quest_id)
				if wstate == "complete":
					continue
				var wrow: Array = Wayside.PEOPLE[quest_id]
				var wkey: String = "wayside:" + quest_id
				if wstate == "offer":
					# A destination visited earlier (its own accept
					# or completion talk) readies it on accept.
					var pre_visited: bool = Wayside.key("visit",
						str(wrow[1])) in flags.chests
					talk_wayside(wayside_game, quest_id, wkey, "offer",
						"ready" if pre_visited else "seeking")
					wstate = Wayside.state(flags, quest_id)
				if wstate == "seeking":
					talk_wayside(wayside_game, str(wrow[1]), wkey,
						"seeking", "ready")
				var wcoins: int = flags.coins
				var wbag: int = int(flags.bag.get(wrow[4], 0))
				talk_wayside(wayside_game, quest_id, wkey,
					"ready", "complete")
				check(flags.coins == wcoins + int(wrow[6]),
					"%s coins paid once: %s" % [order_label, wkey])
				check(int(flags.bag.get(wrow[4], 0))
					== wbag + int(wrow[5]),
					"%s material paid once: %s" % [order_label, wkey])
				expected_coins += int(wrow[6])
				expected_bag[wrow[4]] = int(
					expected_bag.get(wrow[4], 0)) + int(wrow[5])
				remaining -= 1
				progressed = true
				continue
			if state_of(m, flags, quest_id) != "offer":
				continue
			var quest: Dictionary = all_quests(m)[quest_id]
			var key: String = ref[0] + ":" + quest_id
			talk(flags, m, source_of(m, str(quest.giver)), key,
				"offer", "seeking")
			talk(flags, m, source_of(m, str(quest.target)), key,
				"seeking", "ready")
			var coins_before: int = flags.coins
			var bag_before: int = int(flags.bag.get(quest.material, 0))
			talk(flags, m, source_of(m, str(quest.giver)), key,
				"ready", "complete")
			check(flags.coins == coins_before + int(quest.coins),
				"%s coins paid once: %s" % [order_label, key])
			check(int(flags.bag.get(quest.material, 0))
				== bag_before + int(quest.count),
				"%s material paid once: %s" % [order_label, key])
			expected_coins += int(quest.coins)
			expected_bag[quest.material] = int(
				expected_bag.get(quest.material, 0)) + int(quest.count)
			remaining -= 1
			progressed = true
		if not progressed:
			break
	check(remaining == 0,
		"%s all errands completable on one save, %d stuck" % [
			order_label, remaining])
	for ref in refs:
		var end_state: String = hinterland_state(flags, ref[2]) \
			if ref[0] == "ch2-hinterland" else Wayside.state(flags, ref[2]) \
			if ref[0] == "wayside" else state_of(ref[1], flags, ref[2])
		check(end_state == "complete",
			"%s complete at end: %s:%s" % [order_label, ref[0], ref[2]])
	check(flags.testimonies.size()
		== resident_total + Hinterland.RESIDENTS.size() + 1,
		"%s testimonies = all residents + prior, got %d" % [
			order_label, flags.testimonies.size()])
	for room in Hinterland.RESIDENTS:
		check(flags.testimonies.count(Hinterland.voice_id(room)) == 1,
			"%s hinterland testimony exactly once: %s" % [order_label, room])
	# Save shape: same top-level keys, errand state only in the
	# modules' chest keys, each exactly once, prior testimony kept.
	check(flags.keys() == save_keys, order_label + " no new save fields")
	# Wayside writes ask+done per errand plus one shared visit
	# key per resident: still exactly 3 keys per errand overall.
	check(flags.chests.size() == refs.size() * 3,
		"%s chest keys = 3 per errand, got %d" % [
			order_label, flags.chests.size()])
	var seen_keys := {}
	for key in flags.chests:
		check(not seen_keys.has(key),
			order_label + " chest key written once: " + str(key))
		seen_keys[key] = true
	check("bramble" in flags.testimonies,
		order_label + " prior testimony preserved")
	check(flags.coins == expected_coins and flags.bag == expected_bag,
		order_label + " reward totals exact")
	# A final round of talks with everyone changes nothing:
	# no double reward, no re-recorded testimony, in any chapter.
	for entry in MODULES:
		for source in entry[1].VOICE_BY_SOURCE:
			var talk_result: Dictionary = entry[1].converse(flags, source)
			check(not talk_result.changed and not talk_result.testimony,
				"%s post-complete talk is a no-op: %s %s" % [
					order_label, entry[0], source])
	for room in Hinterland.RESIDENTS:
		var before := snapshot(flags)
		var chests_before: int = flags.chests.size()
		check(Hinterland.converse(game, room),
			"%s hinterland post-complete talk handled: %s" % [
				order_label, room])
		check(snapshot(flags) == before and flags.chests.size() == chests_before,
			"%s hinterland post-complete talk is a no-op: %s" % [
				order_label, room])
	for person in Wayside.PEOPLE:
		var before := snapshot(flags)
		var chests_before: int = flags.chests.size()
		wayside_game.player.global_position = Wayside.spot(person)
		check(Wayside.interact(wayside_game),
			"%s wayside post-complete talk handled: %s" % [
				order_label, person])
		check(snapshot(flags) == before and flags.chests.size() == chests_before,
			"%s wayside post-complete talk is a no-op: %s" % [
				order_label, person])
	check(flags.coins == expected_coins and flags.bag == expected_bag,
		order_label + " no double reward after completion")
	game.free()
	wayside_game.free()

# Ordering edges the atomic playthrough cannot reach: a record
# read before its errand is accepted, and a seeking second ask
# landing on a resident whose own testimony is still unheard
# (the kindness lands first; the next talk hears the testimony --
# deferred, never lost or double-counted).
func hinterland_interleave() -> void:
	var flags := {"chests": [], "testimonies": ["bramble"],
		"bag": {}, "coins": 0}
	var game := HinterlandGame.new()
	game.flags = flags
	check(Hinterland.remember(game, "oldroot_shrine"),
		"interleave record read before accept")
	check(Hinterland.state(flags, "clover_pavilion") == "offer",
		"interleave pre-read errand still offers")
	Hinterland.converse(game, "clover_pavilion")
	check(Hinterland.state(flags, "clover_pavilion") == "ready",
		"interleave pre-read errand ready on accept")
	Hinterland.converse(game, "clover_pavilion")
	check(Hinterland.state(flags, "clover_pavilion") == "complete",
		"interleave pre-read errand completes")
	# Alder (bramble) first + testimony + second ask seeking
	# Cirrus (aether), whose first errand completes unheard.
	Hinterland.converse(game, "bramble_cabin")
	Hinterland.remember(game, "bramble_rootway")
	Hinterland.converse(game, "bramble_cabin")
	Hinterland.converse(game, "aether_windhouse")
	Hinterland.remember(game, "sky_rootway")
	Hinterland.converse(game, "aether_windhouse")
	check(Hinterland.state(flags, "aether_windhouse") == "complete"
		and not Hinterland.voice_id("aether_windhouse") in flags.testimonies,
		"interleave target first complete, testimony unheard")
	Hinterland.converse(game, "bramble_cabin") # testimony
	Hinterland.converse(game, "bramble_cabin") # accept second ask
	check(Hinterland.second_state(flags, "bramble_cabin") == "seeking",
		"interleave second ask seeking its target")
	Hinterland.converse(game, "aether_windhouse")
	check(Hinterland.second_state(flags, "bramble_cabin") == "ready",
		"interleave seeking kindness lands before testimony")
	check(not Hinterland.voice_id("aether_windhouse") in flags.testimonies,
		"interleave testimony deferred, not consumed")
	Hinterland.converse(game, "aether_windhouse")
	check(flags.testimonies.count(
		Hinterland.voice_id("aether_windhouse")) == 1,
		"interleave testimony heard on next talk, once")
	check(Hinterland.second_state(flags, "aether_windhouse") == "offer",
		"interleave target second ask then offers")
	Hinterland.converse(game, "bramble_cabin")
	check(Hinterland.second_state(flags, "bramble_cabin") == "complete",
		"interleave second ask completes")
	check(flags.coins == 20 + 24 + 60 + 44,
		"interleave coins exact, got %d" % flags.coins)
	check(int(flags.bag.get("wickthread", 0)) == 4,
		"interleave materials exact")
	var chests_before: int = flags.chests.size()
	check(not Hinterland.converse(game, "no_such_room")
		and flags.chests.size() == chests_before,
		"interleave unknown room converse is a no-op")
	game.free()

# Wayside ordering edges the atomic playthrough cannot reach:
# a destination visited before its errand is accepted (ready on
# accept), an accept talk readying the ring predecessor that
# was seeking that resident, the limited-stock stall (exact
# price, hard limit, refusal when broke), and save-failure
# rollback leaving the shared flags untouched.
func wayside_interleave() -> void:
	var flags := {"chests": [], "testimonies": ["bramble"],
		"bag": {}, "coins": 1000}
	var game := WaysideGame.new()
	game.flags = flags
	# Visit Clover first (accepting Clover's own errand), then
	# Burr's errand to Clover is ready the moment it is accepted.
	talk_wayside(game, "clover_packing", "wayside:clover_packing",
		"offer", "seeking")
	talk_wayside(game, "bramble_watch", "wayside:bramble_watch",
		"offer", "ready")
	talk_wayside(game, "bramble_watch", "wayside:bramble_watch",
		"ready", "complete")
	check(flags.coins == 1024 and int(flags.bag.get("wickthread", 0)) == 2,
		"wayside interleave pre-visit reward exact")
	check(flags.testimonies == ["bramble"],
		"wayside interleave records no testimony")
	# Pip's errand to Burr likewise readies on accept (Burr was
	# visited above); completing it visits Pip, readying Clover.
	talk_wayside(game, "oldroot_rest", "wayside:oldroot_rest",
		"offer", "ready")
	talk_wayside(game, "oldroot_rest", "wayside:oldroot_rest",
		"ready", "complete")
	check(Wayside.state(flags, "clover_packing") == "ready",
		"wayside interleave ring predecessor readied by visit")
	talk_wayside(game, "clover_packing", "wayside:clover_packing",
		"ready", "complete")
	check(flags.coins == 1024 + 28 + 24
		and int(flags.bag.get("mist", 0)) == 2
		and int(flags.bag.get("bark", 0)) == 2,
		"wayside interleave ring rewards exact")
	# Accepting Astra's errand writes visit_starweft_log, which
	# readies Kestrel's seeking errand to Astra in the same talk.
	talk_wayside(game, "aether_rig", "wayside:aether_rig",
		"offer", "seeking")
	var before := snapshot(flags)
	game.player.global_position = Wayside.spot("starweft_log")
	check(Wayside.interact(game), "wayside interleave accept handled")
	var after := snapshot(flags)
	check(after["wayside:starweft_log"] == "seeking"
		and before["wayside:aether_rig"] == "seeking"
		and after["wayside:aether_rig"] == "ready",
		"wayside interleave accept readies seeking predecessor")
	# Limited stock: exact price each time, hard limit, then
	# the basket refuses without touching coins or bag.
	var price: int = Wayside.price("clover_packing")
	for i in Wayside.LIMIT:
		game.player.global_position = Wayside.stall("clover_packing")
		check(Wayside.action(game) == ["buy", "clover_packing"],
			"wayside stall resolves to buy %d" % i)
		var coins_before: int = flags.coins
		check(Wayside.interact(game), "wayside buy handled %d" % i)
		check(flags.coins == coins_before - price
			and Wayside.stock_used(flags, "clover_packing") == i + 1,
			"wayside buy exact %d" % i)
	check(int(flags.bag.get("bark", 0)) == 2 + Wayside.LIMIT,
		"wayside stock delivered exactly")
	game.player.global_position = Wayside.stall("clover_packing")
	check(Wayside.prompt(game).contains("sold out"),
		"wayside stall prompt sold out at limit")
	var settled: Dictionary = flags.duplicate(true)
	check(Wayside.interact(game) and flags == settled,
		"wayside buy past limit is a no-op")
	# Broke: refusal writes no buy key and spends nothing.
	flags.coins = 0
	game.player.global_position = Wayside.stall("tideglass_rest")
	settled = flags.duplicate(true)
	check(Wayside.interact(game) and flags == settled,
		"wayside buy without chimes is a no-op")
	flags.coins = 1000
	# Save failure rolls the whole talk back.
	game.save_ok = false
	game.player.global_position = Wayside.spot("moonreed_dry")
	settled = flags.duplicate(true)
	# Rollback swaps game.flags for the pre-talk copy; the
	# mutated dict is discarded, so compare and rebind.
	check(Wayside.interact(game) and game.flags == settled,
		"wayside save failure rolls back")
	flags = game.flags
	game.save_ok = true
	talk_wayside(game, "moonreed_dry", "wayside:moonreed_dry",
		"offer", "seeking")
	# Nowhere near a camp: no action, no interaction.
	game.player.global_position = Vector3(500, 0, 500)
	settled = flags.duplicate(true)
	check(Wayside.action(game).is_empty()
		and not Wayside.interact(game) and flags == settled,
		"wayside far from camp is a no-op")
	game.free()

func _init() -> void:
	structural()
	hinterland_interleave()
	wayside_interleave()
	playthrough(false)
	playthrough(true)
	print("CH345_CHAIN_INTEGRITY_SMOKE checks=%d failures=%d errands=%d residents=%d"
		% [checks, failures, covered_errands, covered_residents])
	quit(1 if failures > 0 else 0)
