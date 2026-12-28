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
## Speed (wave 38 QA): a full snapshot recomputes every errand
## state, and tier state() recurses down the whole ask chain
## scanning flags.chests each level, so before+after snapshots
## per talk grew quadratically with ask tiers (~16m45s at wave
## 37). snapshot() is now incremental: a dependency index maps
## each chest key / testimony to the errands whose state can
## read it (own ask/met/done keys, the transitive after-chain,
## giver testimony; hinterland room keys; wayside ask/done/
## destination-visit), and only errands depending on keys
## appended since the last snapshot are recomputed -- through
## the same real state functions, so before/after dicts, check
## counts and failure labels are identical. Every 128th
## snapshot also recomputes in full and fails the smoke if the
## incremental result diverged, so an unmodelled dependency in
## a future module cannot silently weaken cross-talk cover.
## Merged quest tables, tier dispatch and voice->source maps
## are cached for the same reason; they are read-only here.
##
## Coin faucet ceiling (wave 31 audit): one-time errand issuance
## is 324,313 chimes across these modules + hinterland + wayside
## (324,353 with the 40 starting balance) and 57,380 across
## Items.QUESTS, against mostly one-time sinks. The ceilings
## below freeze that total: a future errand wave must raise one
## consciously in the same PR, with the sink that pays for it,
## instead of minting silently. Per-errand cap 711 = today's max (wave 85 conscious
## raise from 702: open-sky sixty-third pays 703-711).
## Wave 58 conscious raise: +6,417 (18 one-time asks, max 468
## each, materials consumed on delivery) -> 330,770 incl. start;
## no repeatable faucet added, sinks unchanged (one-time shop/
## lodge/bank spends absorb one-time issuance).
## Wave 67 conscious raise: +4,905 errand issuance (9 one-time
## open-sky asks, 541-549 each) -> 381,773 incl. start, and
## +3,120 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 570 each) -> 72,180; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 59 conscious raise: +4,257 errand issuance (9 one-time
## open-sky asks, max 477 each) -> 335,027 incl. start, and
## +2,800 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 530 each) -> 60,180; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 60 conscious raise: +6,660 (18 one-time asks, max 486
## each, materials consumed on delivery) -> 341,687 incl. start;
## no repeatable faucet added, sinks unchanged (one-time shop/
## lodge/bank spends absorb one-time issuance).
## Wave 61 conscious raise: +4,419 errand issuance (9 one-time
## open-sky asks, max 495 each) -> 346,106 incl. start, and
## +2,880 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 540 each) -> 63,060; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 62 conscious raise: +6,903 (18 one-time asks, max 504
## each, materials consumed on delivery) -> 353,009 incl. start;
## no repeatable faucet added, sinks unchanged (one-time shop/
## lodge/bank spends absorb one-time issuance).
## Wave 63 conscious raise: +4,581 errand issuance (9 one-time
## open-sky asks, max 513 each) -> 357,590 incl. start, and
## +2,960 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 550 each) -> 66,020; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 64 conscious raise: +7,146 (18 one-time asks, max 522
## each, materials consumed on delivery) -> 364,736 incl. start;
## no repeatable faucet added, sinks unchanged (one-time shop/
## lodge/bank spends absorb one-time issuance).
## Wave 65 conscious raise: +4,743 errand issuance (9 one-time
## open-sky asks, 523-531 each) -> 369,479 incl. start, and
## +3,040 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 560 each) -> 69,060; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 66 conscious raise: +7,389 (18 one-time asks, max 540
## each, materials consumed on delivery) -> 376,868 incl. start;
## no repeatable faucet added, sinks unchanged (one-time shop/
## lodge/bank spends absorb one-time issuance).
## Wave 68 conscious raise: +7,632 (18 one-time asks: open-sky
## 550-558 = 4,986; hinterland 290-298 = 2,646; materials
## consumed on delivery) -> 389,405 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 77 conscious raise: +5,715 errand issuance (9 one-time
## open-sky asks, 631-639 each) -> 449,318 incl. start, and
## +3,520 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 620 each) -> 88,980; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 69 conscious raise: +5,067 errand issuance (9 one-time
## open-sky asks, 559-567 each) -> 394,472 incl. start, and
## +3,200 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 580 each) -> 75,380; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 70 conscious raise: +7,875 (18 one-time asks: open-sky
## 568-576 = 5,148; hinterland 299-307 = 2,727; materials
## consumed on delivery) -> 402,347 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 71 conscious raise: +5,229 errand issuance (9 one-time
## open-sky asks, 577-585 each) -> 407,576 incl. start, and
## +3,280 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 590 each) -> 78,660; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 72 conscious raise: +8,118 (18 one-time asks: open-sky
## 586-594 = 5,310; hinterland 308-316 = 2,808; materials
## consumed on delivery) -> 415,694 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 73 conscious raise: +5,391 errand issuance (9 one-time
## open-sky asks, 595-603 each) -> 421,085 incl. start, and
## +3,360 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 600 each) -> 82,020; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 74 conscious raise: +8,361 (18 one-time asks: open-sky
## 604-612 = 5,472; hinterland 317-325 = 2,889; materials
## consumed on delivery) -> 429,446 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 75 conscious raise: +5,553 errand issuance (9 one-time
## open-sky asks, 613-621 each) -> 434,999 incl. start, and
## +3,440 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 610 each) -> 85,460; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 76 conscious raise: +8,604 (18 one-time asks: open-sky
## 622-630 = 5,634; hinterland 326-334 = 2,970; materials
## consumed on delivery) -> 443,603 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 78 conscious raise: +8,847 (18 one-time asks: open-sky
## 640-648 = 5,796; hinterland 335-343 = 3,051; materials
## consumed on delivery) -> 458,165 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 79 conscious raise: +5,877 errand issuance (9 one-time
## open-sky asks, 649-657 each) -> 464,042 incl. start, and
## +3,600 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 630 each) -> 92,580; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 80 conscious raise: +9,090 (18 one-time asks: open-sky
## 658-666 = 5,958; hinterland 344-352 = 3,132; materials
## consumed on delivery) -> 473,132 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 81 conscious raise: +6,039 errand issuance (9 one-time
## open-sky asks, 667-675 each) -> 479,171 incl. start, and
## +3,680 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 640 each) -> 96,260; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 82 conscious raise: +9,333 (18 one-time asks: open-sky
## 676-684 = 6,120; hinterland 353-361 = 3,213; materials
## consumed on delivery) -> 488,504 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 83 conscious raise: +6,201 errand issuance (9 one-time
## open-sky asks, 685-693 each) -> 494,705 incl. start, and
## +3,760 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 650 each) -> 100,020; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
## Wave 84 conscious raise: +9,576 (18 one-time asks: open-sky
## 694-702 = 6,282; hinterland 362-370 = 3,294; materials
## consumed on delivery) -> 504,281 incl. start; no repeatable
## faucet added, sinks unchanged (one-time shop/lodge/bank
## spends absorb one-time issuance).
## Wave 85 conscious raise: +6,363 errand issuance (9 one-time
## open-sky asks, 703-711 each) -> 510,644 incl. start, and
## +3,840 Items.QUESTS issuance (8 one-time core/keeper asks,
## max 660 each) -> 103,860; materials consumed on delivery, no
## repeatable faucet added, sinks unchanged.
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
	["ch4-accord-annex-vault", preload("res://scripts/ch4_annex_vault_accord_depth.gd"), 72, 9],
	["ch45-refuge-plains", preload("res://scripts/ch4_ch5_depth.gd"), 147, 21],
	["ch5-open-sky", preload("res://scripts/ch5_open_sky_neighbours.gd"), 567, 9],
	["crownland-ring", preload("res://scripts/ring_resident_depth.gd"), 380, 20],
]
var checks := 0
var failures := 0
var covered_errands := 0
var covered_residents := 0
# Speed caches (wave 38): read-only tables built once, plus the
# incremental snapshot state. See the header note.
var _quests_cache := {}
var _tier_cache := {}
var _source_cache := {}
var _snap_refs := {}
var _chest_dependents := {}
var _testimony_dependents := {}
var _snap_flags = null
var _snap_chests_ref = null
var _snap_testimonies_ref = null
var _snap_states := {}
var _snap_chests := -1
var _snap_testimonies := -1
var _snap_calls := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH345_CHAIN_FAIL " + label)
		print("FAIL ", label)

func source_of(m, voice_id: String) -> String:
	if not _source_cache.has(m):
		var by_voice := {}
		for source in m.VOICE_BY_SOURCE:
			by_voice[m.VOICE_BY_SOURCE[source]] = source
		_source_cache[m] = by_voice
	return _source_cache[m].get(voice_id, "")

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

# Eighteenth asks (wave 38 ring): EIGHTEENTH_QUESTS with
# eighteenth_state()/ask18 keys, gated on the seventeenth
# completing. (Wave 38 open-sky sixteenth rides
# sixteenth_quests.)
func eighteenth_quests(m) -> Dictionary:
	var v = m.get("EIGHTEENTH_QUESTS")
	return v if v is Dictionary else {}

# Nineteenth asks (wave 39 ring): NINETEENTH_QUESTS with
# nineteenth_state()/ask19 keys, gated on the eighteenth
# completing. (Wave 39 open-sky seventeenth rides
# seventeenth_quests.)
func nineteenth_quests(m) -> Dictionary:
	var v = m.get("NINETEENTH_QUESTS")
	return v if v is Dictionary else {}

# Twentieth asks (wave 42 open-sky): TWENTIETH_QUESTS with
# twentieth_state()/ask20 keys, gated on the nineteenth
# completing. Hinterland tenth asks ride the hand-wired
# ch2-hinterland tiers below.
func twentieth_quests(m) -> Dictionary:
	var v = m.get("TWENTIETH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-first asks (wave 43 open-sky): TWENTY_FIRST_QUESTS
# with twenty_first_state()/ask21 keys, gated on the
# twentieth completing.
func twenty_first_quests(m) -> Dictionary:
	var v = m.get("TWENTY_FIRST_QUESTS")
	return v if v is Dictionary else {}

# Twenty-second asks (wave 44 open-sky): TWENTY_SECOND_QUESTS
# with twenty_second_state()/ask22 keys, gated on the
# twenty-first completing. Hinterland eleventh asks ride
# the hand-wired ch2-hinterland tiers below.
func twenty_second_quests(m) -> Dictionary:
	var v = m.get("TWENTY_SECOND_QUESTS")
	return v if v is Dictionary else {}

# Twenty-third asks (wave 45 open-sky): TWENTY_THIRD_QUESTS
# with twenty_third_state()/ask23 keys, gated on the
# twenty-second completing.
func twenty_third_quests(m) -> Dictionary:
	var v = m.get("TWENTY_THIRD_QUESTS")
	return v if v is Dictionary else {}

# Twenty-fourth asks (wave 46 open-sky): TWENTY_FOURTH_QUESTS
# with twenty_fourth_state()/ask24 keys, gated on the
# twenty-third completing. Hinterland twelfth asks ride
# the hand-wired ch2-hinterland tiers below.
func twenty_fourth_quests(m) -> Dictionary:
	var v = m.get("TWENTY_FOURTH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-fifth asks (wave 47 open-sky): TWENTY_FIFTH_QUESTS
# with twenty_fifth_state()/ask25 keys, gated on the
# twenty-fourth completing.
func twenty_fifth_quests(m) -> Dictionary:
	var v = m.get("TWENTY_FIFTH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-sixth asks (wave 48 open-sky): TWENTY_SIXTH_QUESTS
# with twenty_sixth_state()/ask26 keys, gated on the
# twenty-fifth completing.
func twenty_sixth_quests(m) -> Dictionary:
	var v = m.get("TWENTY_SIXTH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-seventh asks (wave 49 open-sky): TWENTY_SEVENTH_QUESTS
# with twenty_seventh_state()/ask27 keys, gated on the
# twenty-sixth completing.
func twenty_seventh_quests(m) -> Dictionary:
	var v = m.get("TWENTY_SEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-eighth asks (wave 50 open-sky): TWENTY_EIGHTH_QUESTS
# with twenty_eighth_state()/ask28 keys, gated on the
# twenty-seventh completing.
func twenty_eighth_quests(m) -> Dictionary:
	var v = m.get("TWENTY_EIGHTH_QUESTS")
	return v if v is Dictionary else {}

# Twenty-ninth asks (wave 51 open-sky): TWENTY_NINTH_QUESTS
# with twenty_ninth_state()/ask29 keys, gated on the
# twenty-eighth completing.
func twenty_ninth_quests(m) -> Dictionary:
	var v = m.get("TWENTY_NINTH_QUESTS")
	return v if v is Dictionary else {}

# Thirtieth asks (wave 52 open-sky): THIRTIETH_QUESTS
# with thirtieth_state()/ask30 keys, gated on the
# twenty-ninth completing.
func thirtieth_quests(m) -> Dictionary:
	var v = m.get("THIRTIETH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-first asks (wave 53 open-sky): THIRTY_FIRST_QUESTS
# with thirty_first_state()/ask31 keys, gated on the
# thirtieth completing.
func thirty_first_quests(m) -> Dictionary:
	var v = m.get("THIRTY_FIRST_QUESTS")
	return v if v is Dictionary else {}

# Thirty-second asks (wave 54 open-sky): THIRTY_SECOND_QUESTS
# with thirty_second_state()/ask32 keys, gated on the
# thirty-first completing.
func thirty_second_quests(m) -> Dictionary:
	var v = m.get("THIRTY_SECOND_QUESTS")
	return v if v is Dictionary else {}

# Thirty-third asks (wave 55 open-sky): THIRTY_THIRD_QUESTS
# with thirty_third_state()/ask33 keys, gated on the
# thirty-second completing.
func thirty_third_quests(m) -> Dictionary:
	var v = m.get("THIRTY_THIRD_QUESTS")
	return v if v is Dictionary else {}

# Thirty-fourth asks (wave 56 open-sky): THIRTY_FOURTH_QUESTS
# with thirty_fourth_state()/ask34 keys, gated on the
# thirty-third completing.
func thirty_fourth_quests(m) -> Dictionary:
	var v = m.get("THIRTY_FOURTH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-fifth asks (wave 57 open-sky): THIRTY_FIFTH_QUESTS
# with thirty_fifth_state()/ask35 keys, gated on the
# thirty-fourth completing.
func thirty_fifth_quests(m) -> Dictionary:
	var v = m.get("THIRTY_FIFTH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-sixth asks (wave 58 open-sky): THIRTY_SIXTH_QUESTS
# with thirty_sixth_state()/ask36 keys, gated on the
# thirty-fifth completing.
func thirty_sixth_quests(m) -> Dictionary:
	var v = m.get("THIRTY_SIXTH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-seventh asks (wave 59 open-sky): THIRTY_SEVENTH_QUESTS
# with thirty_seventh_state()/ask37 keys, gated on the
# thirty-sixth completing.
func thirty_seventh_quests(m) -> Dictionary:
	var v = m.get("THIRTY_SEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-eighth asks (wave 60 open-sky): THIRTY_EIGHTH_QUESTS
# with thirty_eighth_state()/ask38 keys, gated on the
# thirty-seventh completing.
func thirty_eighth_quests(m) -> Dictionary:
	var v = m.get("THIRTY_EIGHTH_QUESTS")
	return v if v is Dictionary else {}

# Thirty-ninth asks (wave 61 open-sky): THIRTY_NINTH_QUESTS
# with thirty_ninth_state()/ask39 keys, gated on the
# thirty-eighth completing.
func thirty_ninth_quests(m) -> Dictionary:
	var v = m.get("THIRTY_NINTH_QUESTS")
	return v if v is Dictionary else {}

# Fortieth asks (wave 62 open-sky): FORTIETH_QUESTS
# with fortieth_state()/ask40 keys, gated on the
# thirty-ninth completing.
func fortieth_quests(m) -> Dictionary:
	var v = m.get("FORTIETH_QUESTS")
	return v if v is Dictionary else {}

# Forty-first asks (wave 63 open-sky): FORTY_FIRST_QUESTS
# with forty_first_state()/ask41 keys, gated on the
# fortieth completing.
func forty_first_quests(m) -> Dictionary:
	var v = m.get("FORTY_FIRST_QUESTS")
	return v if v is Dictionary else {}

# Forty-second asks (wave 64 open-sky): FORTY_SECOND_QUESTS
# with forty_second_state()/ask42 keys, gated on the
# forty-first completing.
func forty_second_quests(m) -> Dictionary:
	var v = m.get("FORTY_SECOND_QUESTS")
	return v if v is Dictionary else {}

# Forty-third asks (wave 65 open-sky): FORTY_THIRD_QUESTS
# with forty_third_state()/ask43 keys, gated on the
# forty-second completing.
func forty_third_quests(m) -> Dictionary:
	var v = m.get("FORTY_THIRD_QUESTS")
	return v if v is Dictionary else {}

# Forty-fourth asks (wave 66 open-sky): FORTY_FOURTH_QUESTS
# with forty_fourth_state()/ask44 keys, gated on the
# forty-third completing.
func forty_fourth_quests(m) -> Dictionary:
	var v = m.get("FORTY_FOURTH_QUESTS")
	return v if v is Dictionary else {}

# Forty-fifth asks (wave 67 open-sky): FORTY_FIFTH_QUESTS
# with forty_fifth_state()/ask45 keys, gated on the
# forty-fourth completing.
func forty_fifth_quests(m) -> Dictionary:
	var v = m.get("FORTY_FIFTH_QUESTS")
	return v if v is Dictionary else {}

# Forty-sixth asks (wave 68 open-sky): FORTY_SIXTH_QUESTS
# with forty_sixth_state()/ask46 keys, gated on the
# forty-fifth completing.
func forty_sixth_quests(m) -> Dictionary:
	var v = m.get("FORTY_SIXTH_QUESTS")
	return v if v is Dictionary else {}

# Forty-seventh asks (wave 69 open-sky): FORTY_SEVENTH_QUESTS
# with forty_seventh_state()/ask47 keys, gated on the
# forty-sixth completing.
func forty_seventh_quests(m) -> Dictionary:
	var v = m.get("FORTY_SEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Forty-eighth asks (wave 70 open-sky): FORTY_EIGHTH_QUESTS
# with forty_eighth_state()/ask48 keys, gated on the
# forty-seventh completing.
func forty_eighth_quests(m) -> Dictionary:
	var v = m.get("FORTY_EIGHTH_QUESTS")
	return v if v is Dictionary else {}

# Forty-ninth asks (wave 71 open-sky): FORTY_NINTH_QUESTS
# with forty_ninth_state()/ask49 keys, gated on the
# forty-eighth completing.
func forty_ninth_quests(m) -> Dictionary:
	var v = m.get("FORTY_NINTH_QUESTS")
	return v if v is Dictionary else {}

# Fiftieth asks (wave 72 open-sky): FIFTIETH_QUESTS
# with fiftieth_state()/ask50 keys, gated on the
# forty-ninth completing.
func fiftieth_quests(m) -> Dictionary:
	var v = m.get("FIFTIETH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-first asks (wave 73 open-sky): FIFTY_FIRST_QUESTS
# with fifty_first_state()/ask51 keys, gated on the
# fiftieth completing.
func fifty_first_quests(m) -> Dictionary:
	var v = m.get("FIFTY_FIRST_QUESTS")
	return v if v is Dictionary else {}

# Fifty-second asks (wave 74 open-sky): FIFTY_SECOND_QUESTS
# with fifty_second_state()/ask52 keys, gated on the
# fifty-first completing.
func fifty_second_quests(m) -> Dictionary:
	var v = m.get("FIFTY_SECOND_QUESTS")
	return v if v is Dictionary else {}

# Fifty-third asks (wave 75 open-sky): FIFTY_THIRD_QUESTS
# with fifty_third_state()/ask53 keys, gated on the
# fifty-second completing.
func fifty_third_quests(m) -> Dictionary:
	var v = m.get("FIFTY_THIRD_QUESTS")
	return v if v is Dictionary else {}

# Fifty-fourth asks (wave 76 open-sky): FIFTY_FOURTH_QUESTS
# with fifty_fourth_state()/ask54 keys, gated on the
# fifty-third completing.
func fifty_fourth_quests(m) -> Dictionary:
	var v = m.get("FIFTY_FOURTH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-fifth asks (wave 77 open-sky): FIFTY_FIFTH_QUESTS
# with fifty_fifth_state()/ask55 keys, gated on the
# fifty-fourth completing.
func fifty_fifth_quests(m) -> Dictionary:
	var v = m.get("FIFTY_FIFTH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-sixth asks (wave 78 open-sky): FIFTY_SIXTH_QUESTS
# with fifty_sixth_state()/ask56 keys, gated on the
# fifty-fifth completing.
func fifty_sixth_quests(m) -> Dictionary:
	var v = m.get("FIFTY_SIXTH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-seventh asks (wave 79 open-sky): FIFTY_SEVENTH_QUESTS
# with fifty_seventh_state()/ask57 keys, gated on the
# fifty-sixth completing.
func fifty_seventh_quests(m) -> Dictionary:
	var v = m.get("FIFTY_SEVENTH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-eighth asks (wave 80 open-sky): FIFTY_EIGHTH_QUESTS
# with fifty_eighth_state()/ask58 keys, gated on the
# fifty-seventh completing.
func fifty_eighth_quests(m) -> Dictionary:
	var v = m.get("FIFTY_EIGHTH_QUESTS")
	return v if v is Dictionary else {}

# Fifty-ninth asks (wave 81 open-sky): FIFTY_NINTH_QUESTS
# with fifty_ninth_state()/ask59 keys, gated on the
# fifty-eighth completing.
func fifty_ninth_quests(m) -> Dictionary:
	var v = m.get("FIFTY_NINTH_QUESTS")
	return v if v is Dictionary else {}

# Sixtieth asks (wave 82 open-sky): SIXTIETH_QUESTS
# with sixtieth_state()/ask60 keys, gated on the
# fifty-ninth completing.
func sixtieth_quests(m) -> Dictionary:
	var v = m.get("SIXTIETH_QUESTS")
	return v if v is Dictionary else {}

# Sixty-first asks (wave 83 open-sky): SIXTY_FIRST_QUESTS
# with sixty_first_state()/ask61 keys, gated on the
# sixtieth completing.
func sixty_first_quests(m) -> Dictionary:
	var v = m.get("SIXTY_FIRST_QUESTS")
	return v if v is Dictionary else {}

# Sixty-second asks (wave 84 open-sky): SIXTY_SECOND_QUESTS
# with sixty_second_state()/ask62 keys, gated on the
# sixty-first completing.
func sixty_second_quests(m) -> Dictionary:
	var v = m.get("SIXTY_SECOND_QUESTS")
	return v if v is Dictionary else {}

# Sixty-third asks (wave 85 open-sky): SIXTY_THIRD_QUESTS
# with sixty_third_state()/ask63 keys, gated on the
# sixty-second completing.
func sixty_third_quests(m) -> Dictionary:
	var v = m.get("SIXTY_THIRD_QUESTS")
	return v if v is Dictionary else {}

# Ask tiers in registration order: [state/key prefix, table].
# A new tier registers here plus its accessor above, exactly as
# it did in all_quests/state_of/keys_of before the speedup.
func _tier_tables(m) -> Array:
	return [["", m.QUESTS],
		["second_", second_quests(m)], ["third_", third_quests(m)],
		["fourth_", fourth_quests(m)], ["fifth_", fifth_quests(m)],
		["sixth_", sixth_quests(m)], ["seventh_", seventh_quests(m)],
		["eighth_", eighth_quests(m)], ["ninth_", ninth_quests(m)],
		["tenth_", tenth_quests(m)], ["eleventh_", eleventh_quests(m)],
		["twelfth_", twelfth_quests(m)],
		["thirteenth_", thirteenth_quests(m)],
		["fourteenth_", fourteenth_quests(m)],
		["fifteenth_", fifteenth_quests(m)],
		["sixteenth_", sixteenth_quests(m)],
		["seventeenth_", seventeenth_quests(m)],
		["eighteenth_", eighteenth_quests(m)],
		["nineteenth_", nineteenth_quests(m)],
		["twentieth_", twentieth_quests(m)],
		["twenty_first_", twenty_first_quests(m)],
		["twenty_second_", twenty_second_quests(m)],
		["twenty_third_", twenty_third_quests(m)],
		["twenty_fourth_", twenty_fourth_quests(m)],
		["twenty_fifth_", twenty_fifth_quests(m)],
		["twenty_sixth_", twenty_sixth_quests(m)],
		["twenty_seventh_", twenty_seventh_quests(m)],
		["twenty_eighth_", twenty_eighth_quests(m)],
		["twenty_ninth_", twenty_ninth_quests(m)],
		["thirtieth_", thirtieth_quests(m)],
		["thirty_first_", thirty_first_quests(m)],
		["thirty_second_", thirty_second_quests(m)],
		["thirty_third_", thirty_third_quests(m)],
		["thirty_fourth_", thirty_fourth_quests(m)],
		["thirty_fifth_", thirty_fifth_quests(m)],
		["thirty_sixth_", thirty_sixth_quests(m)],
		["thirty_seventh_", thirty_seventh_quests(m)],
		["thirty_eighth_", thirty_eighth_quests(m)],
		["thirty_ninth_", thirty_ninth_quests(m)],
		["fortieth_", fortieth_quests(m)],
		["forty_first_", forty_first_quests(m)],
		["forty_second_", forty_second_quests(m)],
		["forty_third_", forty_third_quests(m)],
		["forty_fourth_", forty_fourth_quests(m)],
		["forty_fifth_", forty_fifth_quests(m)],
		["forty_sixth_", forty_sixth_quests(m)],
		["forty_seventh_", forty_seventh_quests(m)],
		["forty_eighth_", forty_eighth_quests(m)],
		["forty_ninth_", forty_ninth_quests(m)],
		["fiftieth_", fiftieth_quests(m)],
		["fifty_first_", fifty_first_quests(m)],
		["fifty_second_", fifty_second_quests(m)],
		["fifty_third_", fifty_third_quests(m)],
		["fifty_fourth_", fifty_fourth_quests(m)],
		["fifty_fifth_", fifty_fifth_quests(m)],
		["fifty_sixth_", fifty_sixth_quests(m)],
		["fifty_seventh_", fifty_seventh_quests(m)],
		["fifty_eighth_", fifty_eighth_quests(m)],
		["fifty_ninth_", fifty_ninth_quests(m)],
		["sixtieth_", sixtieth_quests(m)],
		["sixty_first_", sixty_first_quests(m)],
		["sixty_second_", sixty_second_quests(m)],
		["sixty_third_", sixty_third_quests(m)]]

func all_quests(m) -> Dictionary:
	if not _quests_cache.has(m):
		var merged: Dictionary = {}
		var tiers := {}
		for tier in _tier_tables(m):
			for quest_id in tier[1]:
				merged[quest_id] = tier[1][quest_id]
				tiers[quest_id] = tier[0]
		_quests_cache[m] = merged
		_tier_cache[m] = tiers
	return _quests_cache[m]

func _tier_prefix(m, quest_id: String) -> String:
	all_quests(m)
	return _tier_cache[m].get(quest_id, "")

func state_of(m, flags: Dictionary, quest_id: String) -> String:
	return Callable(m, _tier_prefix(m, quest_id) + "state").call(
		flags, quest_id)

func keys_of(m, quest_id: String) -> Array:
	var prefix := _tier_prefix(m, quest_id)
	return [Callable(m, prefix + "ask_key").call(quest_id),
		Callable(m, prefix + "met_key").call(quest_id),
		Callable(m, prefix + "done_key").call(quest_id)]

func hinterland_state(flags: Dictionary, quest_id: String) -> String:
	var room := quest_id.split(":")[1]
	if quest_id.begins_with("first:"):
		return Hinterland.state(flags, room)
	if quest_id.begins_with("thirty_first:"):
		return Hinterland.thirty_first_state(flags, room)
	if quest_id.begins_with("thirtieth:"):
		return Hinterland.thirtieth_state(flags, room)
	if quest_id.begins_with("twenty_ninth:"):
		return Hinterland.twenty_ninth_state(flags, room)
	if quest_id.begins_with("twenty_eighth:"):
		return Hinterland.twenty_eighth_state(flags, room)
	if quest_id.begins_with("twenty_seventh:"):
		return Hinterland.twenty_seventh_state(flags, room)
	if quest_id.begins_with("twenty_sixth:"):
		return Hinterland.twenty_sixth_state(flags, room)
	if quest_id.begins_with("twenty_fifth:"):
		return Hinterland.twenty_fifth_state(flags, room)
	if quest_id.begins_with("twenty_fourth:"):
		return Hinterland.twenty_fourth_state(flags, room)
	if quest_id.begins_with("twenty_third:"):
		return Hinterland.twenty_third_state(flags, room)
	if quest_id.begins_with("twenty_second:"):
		return Hinterland.twenty_second_state(flags, room)
	if quest_id.begins_with("twenty_first:"):
		return Hinterland.twenty_first_state(flags, room)
	if quest_id.begins_with("twentieth:"):
		return Hinterland.twentieth_state(flags, room)
	if quest_id.begins_with("nineteenth:"):
		return Hinterland.nineteenth_state(flags, room)
	if quest_id.begins_with("eighteenth:"):
		return Hinterland.eighteenth_state(flags, room)
	if quest_id.begins_with("seventeenth:"):
		return Hinterland.seventeenth_state(flags, room)
	if quest_id.begins_with("sixteenth:"):
		return Hinterland.sixteenth_state(flags, room)
	if quest_id.begins_with("fifteenth:"):
		return Hinterland.fifteenth_state(flags, room)
	if quest_id.begins_with("fourteenth:"):
		return Hinterland.fourteenth_state(flags, room)
	if quest_id.begins_with("thirteenth:"):
		return Hinterland.thirteenth_state(flags, room)
	if quest_id.begins_with("twelfth:"):
		return Hinterland.twelfth_state(flags, room)
	if quest_id.begins_with("eleventh:"):
		return Hinterland.eleventh_state(flags, room)
	if quest_id.begins_with("tenth:"):
		return Hinterland.tenth_state(flags, room)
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

func _add_dependent(index: Dictionary, key: String,
		snap_key: String) -> void:
	if not index.has(key):
		index[key] = []
	if snap_key not in index[key]:
		index[key].append(snap_key)

# Snapshot keys in the original snapshot order, each mapped to
# [label, module, quest_id] for recompute, plus the dependency
# index described in the header. Dependencies over-approximate
# state()'s reads (whole after-chain, all hinterland tiers of a
# room): extra recomputes are harmless, missing ones are caught
# by the periodic full-snapshot verify in snapshot().
func _build_snapshot_index() -> void:
	if not _snap_refs.is_empty():
		return
	for room in Hinterland.RESIDENTS:
		var room_keys := [Hinterland.accepted(room),
			Hinterland.resolved(room),
			Hinterland.record(str(Hinterland.RESIDENTS[room].target)),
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
			Hinterland.ninth_met(room), Hinterland.ninth_done(room),
			Hinterland.tenth_ask(room), Hinterland.tenth_met(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_ask(room),
			Hinterland.eleventh_met(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_ask(room), Hinterland.twelfth_met(room),
			Hinterland.twelfth_done(room), Hinterland.thirteenth_ask(room),
			Hinterland.thirteenth_met(room), Hinterland.thirteenth_done(room),
			Hinterland.fourteenth_ask(room), Hinterland.fourteenth_met(room),
			Hinterland.fourteenth_done(room),
			Hinterland.fifteenth_ask(room), Hinterland.fifteenth_met(room),
			Hinterland.fifteenth_done(room),
			Hinterland.sixteenth_ask(room), Hinterland.sixteenth_met(room),
			Hinterland.sixteenth_done(room),
			Hinterland.seventeenth_ask(room), Hinterland.seventeenth_met(room),
			Hinterland.seventeenth_done(room),
			Hinterland.eighteenth_ask(room), Hinterland.eighteenth_met(room),
			Hinterland.eighteenth_done(room),
			Hinterland.nineteenth_ask(room), Hinterland.nineteenth_met(room),
			Hinterland.nineteenth_done(room),
			Hinterland.twentieth_ask(room), Hinterland.twentieth_met(room),
			Hinterland.twentieth_done(room),
			Hinterland.twenty_first_ask(room), Hinterland.twenty_first_met(room),
			Hinterland.twenty_first_done(room),
			Hinterland.twenty_second_ask(room), Hinterland.twenty_second_met(room),
			Hinterland.twenty_second_done(room),
			Hinterland.twenty_third_ask(room), Hinterland.twenty_third_met(room),
			Hinterland.twenty_third_done(room),
			Hinterland.twenty_fourth_ask(room), Hinterland.twenty_fourth_met(room),
			Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fifth_ask(room), Hinterland.twenty_fifth_met(room),
			Hinterland.twenty_fifth_done(room),
			Hinterland.twenty_sixth_ask(room), Hinterland.twenty_sixth_met(room),
			Hinterland.twenty_sixth_done(room),
			Hinterland.twenty_seventh_ask(room), Hinterland.twenty_seventh_met(room),
			Hinterland.twenty_seventh_done(room),
			Hinterland.twenty_eighth_ask(room), Hinterland.twenty_eighth_met(room),
			Hinterland.twenty_eighth_done(room),
			Hinterland.twenty_ninth_ask(room), Hinterland.twenty_ninth_met(room),
			Hinterland.twenty_ninth_done(room),
			Hinterland.thirtieth_ask(room), Hinterland.thirtieth_met(room),
			Hinterland.thirtieth_done(room),
			Hinterland.thirty_first_ask(room), Hinterland.thirty_first_met(room),
			Hinterland.thirty_first_done(room)]
		for tier in ["first", "second", "third", "fourth", "fifth",
				"sixth", "seventh", "eighth", "ninth", "tenth", "eleventh",
				"twelfth", "thirteenth", "fourteenth", "fifteenth", "sixteenth",
				"seventeenth", "eighteenth", "nineteenth", "twentieth",
				"twenty_first", "twenty_second", "twenty_third", "twenty_fourth",
				"twenty_fifth", "twenty_sixth", "twenty_seventh", "twenty_eighth", "twenty_ninth", "thirtieth", "thirty_first"]:
			var snap_key: String = "ch2-hinterland:" + tier + ":" + room
			_snap_refs[snap_key] = ["ch2-hinterland", Hinterland,
				tier + ":" + room]
			for key in room_keys:
				_add_dependent(_chest_dependents, key, snap_key)
			_add_dependent(_testimony_dependents,
				Hinterland.voice_id(room), snap_key)
	for entry in MODULES:
		var quests: Dictionary = all_quests(entry[1])
		for quest_id in quests:
			var snap_key: String = entry[0] + ":" + quest_id
			_snap_refs[snap_key] = [entry[0], entry[1], quest_id]
			var seen := {}
			var cur: String = quest_id
			while cur != "" and quests.has(cur) and not seen.has(cur):
				seen[cur] = true
				for key in keys_of(entry[1], cur):
					_add_dependent(_chest_dependents, key, snap_key)
				_add_dependent(_testimony_dependents,
					str(quests[cur].giver), snap_key)
				cur = str(quests[cur].get("after", ""))
	for person in Wayside.PEOPLE:
		var snap_key: String = "wayside:" + person
		_snap_refs[snap_key] = ["wayside", Wayside, person]
		for key in [Wayside.key("ask", person),
				Wayside.key("done", person),
				Wayside.key("visit", str(Wayside.PEOPLE[person][1]))]:
			_add_dependent(_chest_dependents, key, snap_key)

func _state_of_snap_key(flags: Dictionary, snap_key: String) -> String:
	var ref: Array = _snap_refs[snap_key]
	if ref[0] == "ch2-hinterland":
		return hinterland_state(flags, ref[2])
	if ref[0] == "wayside":
		return Wayside.state(flags, ref[2])
	return state_of(ref[1], flags, ref[2])

func _full_snapshot(flags: Dictionary) -> Dictionary:
	_build_snapshot_index()
	var states := {}
	for snap_key in _snap_refs:
		states[snap_key] = _state_of_snap_key(flags, snap_key)
	return states

# Current errand states on flags, updating the incremental
# cache from chest/testimony keys appended since the last call.
# Returns the cache itself: callers must not mutate it, and must
# duplicate() anything kept across a talk (snapshot() does).
# A different flags dict, swapped chests/testimonies arrays, or
# shrinking either array forces a full recompute, so save
# rollback and fresh playthroughs stay exact.
func _current_states(flags: Dictionary) -> Dictionary:
	_build_snapshot_index()
	var chests: Array = flags.get("chests", [])
	var testimonies: Array = flags.get("testimonies", [])
	if not is_same(flags, _snap_flags) \
			or not is_same(chests, _snap_chests_ref) \
			or not is_same(testimonies, _snap_testimonies_ref) \
			or chests.size() < _snap_chests \
			or testimonies.size() < _snap_testimonies:
		_snap_states = _full_snapshot(flags)
	else:
		var affected := {}
		for i in range(_snap_chests, chests.size()):
			for snap_key in _chest_dependents.get(str(chests[i]), []):
				affected[snap_key] = true
		for i in range(_snap_testimonies, testimonies.size()):
			for snap_key in _testimony_dependents.get(
					str(testimonies[i]), []):
				affected[snap_key] = true
		for snap_key in affected:
			_snap_states[snap_key] = _state_of_snap_key(flags, snap_key)
	_snap_flags = flags
	_snap_chests_ref = chests
	_snap_testimonies_ref = testimonies
	_snap_chests = chests.size()
	_snap_testimonies = testimonies.size()
	return _snap_states

func snapshot(flags: Dictionary) -> Dictionary:
	var states := _current_states(flags)
	_snap_calls += 1
	if _snap_calls % 128 == 0 and _full_snapshot(flags) != states:
		failures += 1
		push_error("CH345_CHAIN_FAIL incremental snapshot diverged")
		print("FAIL incremental snapshot diverged from full snapshot")
	return states.duplicate()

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
	assert_transition(before, _current_states(flags), played_key, from_state, to_state)
	return result

# One hinterland conversation (or record read) on the shared save,
# held to the same exactly-one-transition rule. The testimony talk
# is played as second: locked->offer; a first completion unlocks
# nothing else, since its second ask still needs testimony.
func talk_hinterland(game: HinterlandGame, room: String, played_key: String,
		from_state: String, to_state: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.converse(game, room), "hinterland converse handles " + room)
	assert_transition(before, _current_states(game.flags), played_key,
		from_state, to_state)

func read_record(game: HinterlandGame, target: String, played_key: String) -> void:
	var before := snapshot(game.flags)
	check(Hinterland.remember(game, target), "record read lands: " + target)
	assert_transition(before, _current_states(game.flags), played_key,
		"seeking", "ready")

func talk_wayside(game: WaysideGame, person: String, played_key: String,
		from_state: String, to_state: String) -> void:
	game.player.global_position = Wayside.spot(person)
	var before := snapshot(game.flags)
	check(Wayside.action(game) == ["talk", person],
		"wayside spot resolves to talk: " + person)
	check(Wayside.interact(game), "wayside interact handles " + person)
	assert_transition(before, _current_states(game.flags), played_key,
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
			+ sixteenth_quests(m).size() + seventeenth_quests(m).size()
			+ eighteenth_quests(m).size() + nineteenth_quests(m).size()
			+ twentieth_quests(m).size()
			+ twenty_first_quests(m).size()
			+ twenty_second_quests(m).size()
			+ twenty_third_quests(m).size()
			+ twenty_fourth_quests(m).size()
			+ twenty_fifth_quests(m).size()
			+ twenty_sixth_quests(m).size()
			+ twenty_seventh_quests(m).size()
			+ twenty_eighth_quests(m).size()
			+ twenty_ninth_quests(m).size()
			+ thirtieth_quests(m).size()
			+ thirty_first_quests(m).size()
			+ thirty_second_quests(m).size()
			+ thirty_third_quests(m).size()
			+ thirty_fourth_quests(m).size()
			+ thirty_fifth_quests(m).size()
			+ thirty_sixth_quests(m).size()
			+ thirty_seventh_quests(m).size()
			+ thirty_eighth_quests(m).size()
			+ thirty_ninth_quests(m).size()
			+ fortieth_quests(m).size()
			+ forty_first_quests(m).size()
			+ forty_second_quests(m).size()
			+ forty_third_quests(m).size()
			+ forty_fourth_quests(m).size()
			+ forty_fifth_quests(m).size()
			+ forty_sixth_quests(m).size()
			+ forty_seventh_quests(m).size()
			+ forty_eighth_quests(m).size()
			+ forty_ninth_quests(m).size()
			+ fiftieth_quests(m).size()
			+ fifty_first_quests(m).size()
			+ fifty_second_quests(m).size()
			+ fifty_third_quests(m).size()
			+ fifty_fourth_quests(m).size()
			+ fifty_fifth_quests(m).size()
			+ fifty_sixth_quests(m).size()
			+ fifty_seventh_quests(m).size()
			+ fifty_eighth_quests(m).size()
			+ fifty_ninth_quests(m).size()
			+ sixtieth_quests(m).size()
			+ sixty_first_quests(m).size()
			+ sixty_second_quests(m).size()
			+ sixty_third_quests(m).size(),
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
			check(int(quest.coins) <= 711,
				"errand coin cap 711: %s pays %d" % [at, int(quest.coins)])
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
	# Items.QUESTS issuance ceiling (see header): core/keeper asks
	# are not played above, so sum their table directly.
	var items_coins := 0
	for quest_id in Items.QUESTS:
		items_coins += int(Items.QUESTS[quest_id].coins)
		check(int(Items.QUESTS[quest_id].coins) <= 711,
			"errand coin cap 711: items:%s" % quest_id)
	check(items_coins <= 103860,
		"Items.QUESTS coin issuance ceiling 103860, got %d -- raise consciously with a sink" % items_coins)
	# Recurring coin sink (wave 40): the four craft-only rarity-2
	# consumables are stocked at Cog's tinker shop at list value.
	# Buy > sell even at max goodwill discount (floored at sell+1),
	# so no buy/sell or craft/sell mint. Expected drain is modest
	# (~5-15k a playthrough); it names the sink, it does not balance
	# the faucet on its own. Do not raise value to fatten it: value
	# drives sell price and would open a craft-and-sell loop.
	for sink_id in ["ember_salve", "windwake_draught", "rootguard_decoction", "stormsong_reserve"]:
		var sink_item: Dictionary = Items.ITEMS[sink_id]
		check(sink_id in Items.SHOPS.tinker and sink_item.kind == "use" and int(sink_item.rarity) == 2
			and Items.sell_price(sink_id) < int(sink_item.value),
			"coin sink stocked at tinker, no arbitrage: " + sink_id)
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
	check(Hinterland.TENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one tenth ask")
	check(Hinterland.ELEVENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one eleventh ask")
	check(Hinterland.TWELFTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twelfth ask")
	check(Hinterland.THIRTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one thirteenth ask")
	check(Hinterland.FOURTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one fourteenth ask")
	check(Hinterland.FIFTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one fifteenth ask")
	check(Hinterland.SIXTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one sixteenth ask")
	check(Hinterland.SEVENTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one seventeenth ask")
	check(Hinterland.EIGHTEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one eighteenth ask")
	check(Hinterland.NINETEENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one nineteenth ask")
	check(Hinterland.TWENTIETH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twentieth ask")
	check(Hinterland.TWENTY_FIRST.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-first ask")
	check(Hinterland.TWENTY_SECOND.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-second ask")
	check(Hinterland.TWENTY_THIRD.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-third ask")
	check(Hinterland.TWENTY_FOURTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-fourth ask")
	check(Hinterland.TWENTY_FIFTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-fifth ask")
	check(Hinterland.TWENTY_SIXTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-sixth ask")
	check(Hinterland.TWENTY_SEVENTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-seventh ask")
	check(Hinterland.TWENTY_EIGHTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-eighth ask")
	check(Hinterland.TWENTY_NINTH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one twenty-ninth ask")
	check(Hinterland.THIRTIETH.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one thirtieth ask")
	check(Hinterland.THIRTY_FIRST.size() == Hinterland.RESIDENTS.size(),
		"every hinterland resident has exactly one thirty-first ask")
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
	var tenth_targets := {}
	var eleventh_targets := {}
	var twelfth_targets := {}
	var thirteenth_targets := {}
	var fourteenth_targets := {}
	var fifteenth_targets := {}
	var sixteenth_targets := {}
	var seventeenth_targets := {}
	var eighteenth_targets := {}
	var nineteenth_targets := {}
	var twentieth_targets := {}
	var twenty_first_targets := {}
	var twenty_second_targets := {}
	var twenty_third_targets := {}
	var twenty_fourth_targets := {}
	var twenty_fifth_targets := {}
	var twenty_sixth_targets := {}
	var twenty_seventh_targets := {}
	var twenty_eighth_targets := {}
	var twenty_ninth_targets := {}
	var thirtieth_targets := {}
	var thirty_first_targets := {}
	for room in Hinterland.RESIDENTS:
		var first: Dictionary = Hinterland.RESIDENTS[room]
		var at: String = "ch2-hinterland:" + room
		total_quests += 30
		total_residents += 1
		for quest_id in [room, "hinterland_first_" + room,
				"hinterland_second_" + room,
				"hinterland_third_" + room,
				"hinterland_fourth_" + room,
				"hinterland_fifth_" + room,
				"hinterland_sixth_" + room,
				"hinterland_seventh_" + room,
				"hinterland_eighth_" + room,
				"hinterland_ninth_" + room,
				"hinterland_tenth_" + room,
				"hinterland_eleventh_" + room,
				"hinterland_twelfth_" + room,
				"hinterland_thirteenth_" + room,
				"hinterland_fourteenth_" + room,
				"hinterland_fifteenth_" + room,
				"hinterland_sixteenth_" + room,
				"hinterland_seventeenth_" + room,
				"hinterland_eighteenth_" + room,
				"hinterland_nineteenth_" + room,
				"hinterland_twentieth_" + room,
				"hinterland_twenty_first_" + room,
				"hinterland_twenty_second_" + room,
				"hinterland_twenty_third_" + room,
				"hinterland_twenty_fourth_" + room,
				"hinterland_twenty_fifth_" + room,
				"hinterland_twenty_sixth_" + room,
				"hinterland_twenty_seventh_" + room,
				"hinterland_twenty_eighth_" + room,
				"hinterland_twenty_ninth_" + room,
				"hinterland_thirtieth_" + room,
				"hinterland_thirty_first_" + room]:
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
				Hinterland.ninth_met(room), Hinterland.ninth_done(room),
				Hinterland.tenth_ask(room), Hinterland.tenth_met(room),
				Hinterland.tenth_done(room), Hinterland.eleventh_ask(room),
				Hinterland.eleventh_met(room), Hinterland.eleventh_done(room),
				Hinterland.twelfth_ask(room), Hinterland.twelfth_met(room),
				Hinterland.twelfth_done(room), Hinterland.thirteenth_ask(room),
				Hinterland.thirteenth_met(room), Hinterland.thirteenth_done(room),
			Hinterland.fourteenth_ask(room), Hinterland.fourteenth_met(room),
				Hinterland.fourteenth_done(room),
				Hinterland.fifteenth_ask(room), Hinterland.fifteenth_met(room),
				Hinterland.fifteenth_done(room),
				Hinterland.sixteenth_ask(room), Hinterland.sixteenth_met(room),
				Hinterland.sixteenth_done(room),
				Hinterland.seventeenth_ask(room), Hinterland.seventeenth_met(room),
				Hinterland.seventeenth_done(room),
				Hinterland.eighteenth_ask(room), Hinterland.eighteenth_met(room),
				Hinterland.eighteenth_done(room),
				Hinterland.nineteenth_ask(room), Hinterland.nineteenth_met(room),
				Hinterland.nineteenth_done(room),
				Hinterland.twentieth_ask(room), Hinterland.twentieth_met(room),
				Hinterland.twentieth_done(room),
				Hinterland.twenty_first_ask(room), Hinterland.twenty_first_met(room),
				Hinterland.twenty_first_done(room),
				Hinterland.twenty_second_ask(room), Hinterland.twenty_second_met(room),
				Hinterland.twenty_second_done(room),
				Hinterland.twenty_third_ask(room), Hinterland.twenty_third_met(room),
				Hinterland.twenty_third_done(room),
				Hinterland.twenty_fourth_ask(room), Hinterland.twenty_fourth_met(room),
				Hinterland.twenty_fourth_done(room),
				Hinterland.twenty_fifth_ask(room), Hinterland.twenty_fifth_met(room),
				Hinterland.twenty_fifth_done(room),
				Hinterland.twenty_sixth_ask(room), Hinterland.twenty_sixth_met(room),
				Hinterland.twenty_sixth_done(room),
				Hinterland.twenty_seventh_ask(room), Hinterland.twenty_seventh_met(room),
				Hinterland.twenty_seventh_done(room)]:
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

	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TENTH.has(room), "tenth ask exists: " + at)
		if not Hinterland.TENTH.has(room):
			continue
		var tenth: Dictionary = Hinterland.TENTH[room]
		check(Hinterland.RESIDENTS.has(tenth.target),
			"tenth target is a resident: " + at)
		check(tenth.target != room, "tenth giver != target: " + at)
		# Second visits: rounds 2-9 covered every door exactly
		# once, so the tenth returns to the second ask's door
		# and never repeats the ninth.
		check(tenth.target == Hinterland.SECOND[room].target,
			"tenth pairing returns to second-ask door: " + at)
		check(tenth.target != Hinterland.NINTH[room].target,
			"tenth pairing does not repeat ninth: " + at)
		check(not tenth_targets.has(tenth.target),
			"tenth ring visits target once: " + str(tenth.target))
		tenth_targets[tenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(tenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(tenth.material)
			and not tenth.material in Items.STORY_ITEMS
			and int(tenth.count) > 0 and int(tenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":tenth")
		var voice: String = Hinterland.voice_id(room)
		var ninth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.tenth_state(ninth_done, room) == "offer",
			"tenth offers after ninth complete: " + at)
		var eighth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room)], "testimonies": [voice]}
		check(Hinterland.tenth_state(eighth_done, room) == "locked",
			"tenth locked until ninth complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.ELEVENTH.has(room), "eleventh ask exists: " + at)
		if not Hinterland.ELEVENTH.has(room):
			continue
		var eleventh: Dictionary = Hinterland.ELEVENTH[room]
		check(Hinterland.RESIDENTS.has(eleventh.target),
			"eleventh target is a resident: " + at)
		check(eleventh.target != room, "eleventh giver != target: " + at)
		# Second visits continue: the eleventh returns to the
		# third ask's door and never repeats the tenth.
		check(eleventh.target == Hinterland.THIRD[room].target,
			"eleventh pairing returns to third-ask door: " + at)
		check(eleventh.target != Hinterland.TENTH[room].target,
			"eleventh pairing does not repeat tenth: " + at)
		check(not eleventh_targets.has(eleventh.target),
			"eleventh ring visits target once: " + str(eleventh.target))
		eleventh_targets[eleventh.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(eleventh.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(eleventh.material)
			and not eleventh.material in Items.STORY_ITEMS
			and int(eleventh.count) > 0 and int(eleventh.coins) > 0,
			"reward real, bag-only, positive: " + at + ":eleventh")
		var voice: String = Hinterland.voice_id(room)
		var tenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.eleventh_state(tenth_done, room) == "offer",
			"eleventh offers after tenth complete: " + at)
		var ninth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.eleventh_state(ninth_done, room) == "locked",
			"eleventh locked until tenth complete: " + at)
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.FOURTEENTH.has(room), "fourteenth ask exists: " + at)
		if not Hinterland.FOURTEENTH.has(room):
			continue
		var fourteenth: Dictionary = Hinterland.FOURTEENTH[room]
		check(Hinterland.RESIDENTS.has(fourteenth.target),
			"fourteenth target is a resident: " + at)
		check(fourteenth.target != room, "fourteenth giver != target: " + at)
		# Second visits continue: the fourteenth returns to the
		# sixth ask's door and never repeats the thirteenth.
		check(fourteenth.target == Hinterland.SIXTH[room].target,
			"fourteenth pairing returns to sixth-ask door: " + at)
		check(fourteenth.target != Hinterland.THIRTEENTH[room].target,
			"fourteenth pairing does not repeat thirteenth: " + at)
		check(not fourteenth_targets.has(fourteenth.target),
			"fourteenth ring visits target once: " + str(fourteenth.target))
		fourteenth_targets[fourteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(fourteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(fourteenth.material)
			and not fourteenth.material in Items.STORY_ITEMS
			and int(fourteenth.count) > 0 and int(fourteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":fourteenth")
		var voice: String = Hinterland.voice_id(room)
		var thirteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.thirteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.fourteenth_state(thirteenth_done, room) == "offer",
			"fourteenth offers after thirteenth complete: " + at)
		var twelfth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.fourteenth_state(twelfth_done, room) == "locked",
			"fourteenth locked until thirteenth complete: " + at)
	check(fourteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"fourteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.FIFTEENTH.has(room), "fifteenth ask exists: " + at)
		if not Hinterland.FIFTEENTH.has(room):
			continue
		var fifteenth: Dictionary = Hinterland.FIFTEENTH[room]
		check(Hinterland.RESIDENTS.has(fifteenth.target),
			"fifteenth target is a resident: " + at)
		check(fifteenth.target != room, "fifteenth giver != target: " + at)
		# Second visits continue: the fifteenth returns to the
		# seventh ask's door and never repeats the fourteenth.
		check(fifteenth.target == Hinterland.SEVENTH[room].target,
			"fifteenth pairing returns to seventh-ask door: " + at)
		check(fifteenth.target != Hinterland.FOURTEENTH[room].target,
			"fifteenth pairing does not repeat fourteenth: " + at)
		check(not fifteenth_targets.has(fifteenth.target),
			"fifteenth ring visits target once: " + str(fifteenth.target))
		fifteenth_targets[fifteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(fifteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(fifteenth.material)
			and not fifteenth.material in Items.STORY_ITEMS
			and int(fifteenth.count) > 0 and int(fifteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":fifteenth")
		var voice: String = Hinterland.voice_id(room)
		var fourteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.thirteenth_done(room),
			Hinterland.fourteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.fifteenth_state(fourteenth_done, room) == "offer",
			"fifteenth offers after fourteenth complete: " + at)
		var thirteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.thirteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.fifteenth_state(thirteenth_done, room) == "locked",
			"fifteenth locked until fourteenth complete: " + at)
	check(fifteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"fifteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.SIXTEENTH.has(room), "sixteenth ask exists: " + at)
		if not Hinterland.SIXTEENTH.has(room):
			continue
		var sixteenth: Dictionary = Hinterland.SIXTEENTH[room]
		check(Hinterland.RESIDENTS.has(sixteenth.target),
			"sixteenth target is a resident: " + at)
		check(sixteenth.target != room, "sixteenth giver != target: " + at)
		# Second visits continue: the sixteenth returns to the
		# eighth ask's door and never repeats the fifteenth.
		check(sixteenth.target == Hinterland.EIGHTH[room].target,
			"sixteenth pairing returns to eighth-ask door: " + at)
		check(sixteenth.target != Hinterland.FIFTEENTH[room].target,
			"sixteenth pairing does not repeat fifteenth: " + at)
		check(not sixteenth_targets.has(sixteenth.target),
			"sixteenth ring visits target once: " + str(sixteenth.target))
		sixteenth_targets[sixteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(sixteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(sixteenth.material)
			and not sixteenth.material in Items.STORY_ITEMS
			and int(sixteenth.count) > 0 and int(sixteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":sixteenth")
		var voice: String = Hinterland.voice_id(room)
		var fifteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.eighth_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.fourteenth_done(room),
			Hinterland.fifteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.sixteenth_state(fifteenth_done, room) == "offer",
			"sixteenth offers after fifteenth complete: " + at)
		var fourteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.eighth_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.fourteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.sixteenth_state(fourteenth_done, room) == "locked",
			"sixteenth locked until fifteenth complete: " + at)
	check(sixteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"sixteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.SEVENTEENTH.has(room), "seventeenth ask exists: " + at)
		if not Hinterland.SEVENTEENTH.has(room):
			continue
		var seventeenth: Dictionary = Hinterland.SEVENTEENTH[room]
		check(Hinterland.RESIDENTS.has(seventeenth.target),
			"seventeenth target is a resident: " + at)
		check(seventeenth.target != room, "seventeenth giver != target: " + at)
		# Second visits continue: the seventeenth returns to the
		# ninth ask's door and never repeats the sixteenth.
		check(seventeenth.target == Hinterland.NINTH[room].target,
			"seventeenth pairing returns to ninth-ask door: " + at)
		check(seventeenth.target != Hinterland.SIXTEENTH[room].target,
			"seventeenth pairing does not repeat sixteenth: " + at)
		check(not seventeenth_targets.has(seventeenth.target),
			"seventeenth ring visits target once: " + str(seventeenth.target))
		seventeenth_targets[seventeenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(seventeenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(seventeenth.material)
			and not seventeenth.material in Items.STORY_ITEMS
			and int(seventeenth.count) > 0 and int(seventeenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":seventeenth")
		var voice: String = Hinterland.voice_id(room)
		var sixteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.ninth_done(room),
			Hinterland.ninth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.fifteenth_done(room),
			Hinterland.sixteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.seventeenth_state(sixteenth_done, room) == "offer",
			"seventeenth offers after sixteenth complete: " + at)
		var fifteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.ninth_done(room),
			Hinterland.ninth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.fifteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.seventeenth_state(fifteenth_done, room) == "locked",
			"seventeenth locked until sixteenth complete: " + at)
	check(seventeenth_targets.size() == Hinterland.RESIDENTS.size(),
		"seventeenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.EIGHTEENTH.has(room), "eighteenth ask exists: " + at)
		if not Hinterland.EIGHTEENTH.has(room):
			continue
		var eighteenth: Dictionary = Hinterland.EIGHTEENTH[room]
		check(Hinterland.RESIDENTS.has(eighteenth.target),
			"eighteenth target is a resident: " + at)
		check(eighteenth.target != room, "eighteenth giver != target: " + at)
		# Second visits continue: the eighteenth returns to the
		# tenth ask's door and never repeats the seventeenth.
		check(eighteenth.target == Hinterland.TENTH[room].target,
			"eighteenth pairing returns to tenth-ask door: " + at)
		check(eighteenth.target != Hinterland.SEVENTEENTH[room].target,
			"eighteenth pairing does not repeat seventeenth: " + at)
		check(not eighteenth_targets.has(eighteenth.target),
			"eighteenth ring visits target once: " + str(eighteenth.target))
		eighteenth_targets[eighteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(eighteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(eighteenth.material)
			and not eighteenth.material in Items.STORY_ITEMS
			and int(eighteenth.count) > 0 and int(eighteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":eighteenth")
		var voice: String = Hinterland.voice_id(room)
		var seventeenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.sixteenth_done(room),
			Hinterland.seventeenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.eighteenth_state(seventeenth_done, room) == "offer",
			"eighteenth offers after seventeenth complete: " + at)
		var sixteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.sixteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.eighteenth_state(sixteenth_done, room) == "locked",
			"eighteenth locked until seventeenth complete: " + at)
	check(eighteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"eighteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.NINETEENTH.has(room), "nineteenth ask exists: " + at)
		if not Hinterland.NINETEENTH.has(room):
			continue
		var nineteenth: Dictionary = Hinterland.NINETEENTH[room]
		check(Hinterland.RESIDENTS.has(nineteenth.target),
			"nineteenth target is a resident: " + at)
		check(nineteenth.target != room, "nineteenth giver != target: " + at)
		# Third visits continue: the nineteenth returns to the
		# eleventh ask's door and never repeats the eighteenth.
		check(nineteenth.target == Hinterland.ELEVENTH[room].target,
			"nineteenth pairing returns to eleventh-ask door: " + at)
		check(nineteenth.target != Hinterland.EIGHTEENTH[room].target,
			"nineteenth pairing does not repeat eighteenth: " + at)
		check(not nineteenth_targets.has(nineteenth.target),
			"nineteenth ring visits target once: " + str(nineteenth.target))
		nineteenth_targets[nineteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(nineteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(nineteenth.material)
			and not nineteenth.material in Items.STORY_ITEMS
			and int(nineteenth.count) > 0 and int(nineteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":nineteenth")
		var voice: String = Hinterland.voice_id(room)
		var eighteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.seventeenth_done(room),
			Hinterland.eighteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.nineteenth_state(eighteenth_done, room) == "offer",
			"nineteenth offers after eighteenth complete: " + at)
		var seventeenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room), Hinterland.seventeenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.nineteenth_state(seventeenth_done, room) == "locked",
			"nineteenth locked until eighteenth complete: " + at)
	check(nineteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"nineteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTIETH.has(room), "twentieth ask exists: " + at)
		if not Hinterland.TWENTIETH.has(room):
			continue
		var twentieth: Dictionary = Hinterland.TWENTIETH[room]
		check(Hinterland.RESIDENTS.has(twentieth.target),
			"twentieth target is a resident: " + at)
		check(twentieth.target != room, "twentieth giver != target: " + at)
		# Third visits continue: the twentieth returns to the
		# twelfth ask's door and never repeats the nineteenth.
		check(twentieth.target == Hinterland.TWELFTH[room].target,
			"twentieth pairing returns to twelfth-ask door: " + at)
		check(twentieth.target != Hinterland.NINETEENTH[room].target,
			"twentieth pairing does not repeat nineteenth: " + at)
		check(not twentieth_targets.has(twentieth.target),
			"twentieth ring visits target once: " + str(twentieth.target))
		twentieth_targets[twentieth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twentieth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twentieth.material)
			and not twentieth.material in Items.STORY_ITEMS
			and int(twentieth.count) > 0 and int(twentieth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twentieth")
		var voice: String = Hinterland.voice_id(room)
		var nineteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twelfth_done(room),
			Hinterland.twelfth_done(room), Hinterland.eighteenth_done(room),
			Hinterland.nineteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twentieth_state(nineteenth_done, room) == "offer",
			"twentieth offers after nineteenth complete: " + at)
		var eighteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twelfth_done(room),
			Hinterland.twelfth_done(room), Hinterland.eighteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twentieth_state(eighteenth_done, room) == "locked",
			"twentieth locked until nineteenth complete: " + at)
	check(twentieth_targets.size() == Hinterland.RESIDENTS.size(),
		"twentieth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_FIRST.has(room), "twenty-first ask exists: " + at)
		if not Hinterland.TWENTY_FIRST.has(room):
			continue
		var twenty_first: Dictionary = Hinterland.TWENTY_FIRST[room]
		check(Hinterland.RESIDENTS.has(twenty_first.target),
			"twenty-first target is a resident: " + at)
		check(twenty_first.target != room, "twenty-first giver != target: " + at)
		# Third visits continue: the twenty-first returns to the
		# thirteenth ask's door and never repeats the twentieth.
		check(twenty_first.target == Hinterland.THIRTEENTH[room].target,
			"twenty-first pairing returns to thirteenth-ask door: " + at)
		check(twenty_first.target != Hinterland.TWENTIETH[room].target,
			"twenty-first pairing does not repeat twentieth: " + at)
		check(not twenty_first_targets.has(twenty_first.target),
			"twenty-first ring visits target once: " + str(twenty_first.target))
		twenty_first_targets[twenty_first.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_first.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_first.material)
			and not twenty_first.material in Items.STORY_ITEMS
			and int(twenty_first.count) > 0 and int(twenty_first.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_first")
		var voice: String = Hinterland.voice_id(room)
		var twentieth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.thirteenth_done(room),
			Hinterland.thirteenth_done(room), Hinterland.nineteenth_done(room),
			Hinterland.twentieth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_first_state(twentieth_done_flags, room) == "offer",
			"twenty-first offers after twentieth complete: " + at)
		var nineteenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.thirteenth_done(room),
			Hinterland.thirteenth_done(room), Hinterland.nineteenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_first_state(nineteenth_done, room) == "locked",
			"twenty-first locked until twentieth complete: " + at)
	check(twenty_first_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_first ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_SECOND.has(room), "twenty-second ask exists: " + at)
		if not Hinterland.TWENTY_SECOND.has(room):
			continue
		var twenty_second: Dictionary = Hinterland.TWENTY_SECOND[room]
		check(Hinterland.RESIDENTS.has(twenty_second.target),
			"twenty-second target is a resident: " + at)
		check(twenty_second.target != room, "twenty-second giver != target: " + at)
		# Third visits continue: the twenty-second returns to the
		# fourteenth ask's door and never repeats the twenty-first.
		check(twenty_second.target == Hinterland.FOURTEENTH[room].target,
			"twenty-second pairing returns to fourteenth-ask door: " + at)
		check(twenty_second.target != Hinterland.TWENTY_FIRST[room].target,
			"twenty-second pairing does not repeat twenty-first: " + at)
		check(not twenty_second_targets.has(twenty_second.target),
			"twenty-second ring visits target once: " + str(twenty_second.target))
		twenty_second_targets[twenty_second.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_second.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_second.material)
			and not twenty_second.material in Items.STORY_ITEMS
			and int(twenty_second.count) > 0 and int(twenty_second.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_second")
		var voice: String = Hinterland.voice_id(room)
		var twenty_first_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.fourteenth_done(room),
			Hinterland.fourteenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_first_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_second_state(twenty_first_done_flags, room) == "offer",
			"twenty-second offers after twenty-first complete: " + at)
		var twentieth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.fourteenth_done(room),
			Hinterland.fourteenth_done(room), Hinterland.twentieth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_second_state(twentieth_done, room) == "locked",
			"twenty-second locked until twenty-first complete: " + at)
	check(twenty_second_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_second ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_THIRD.has(room), "twenty-third ask exists: " + at)
		if not Hinterland.TWENTY_THIRD.has(room):
			continue
		var twenty_third: Dictionary = Hinterland.TWENTY_THIRD[room]
		check(Hinterland.RESIDENTS.has(twenty_third.target),
			"twenty-second target is a resident: " + at)
		check(twenty_third.target != room, "twenty-second giver != target: " + at)
		# Third visits continue: the twenty-second returns to the
		# fifteenth ask's door and never repeats the twenty-first.
		check(twenty_third.target == Hinterland.FIFTEENTH[room].target,
			"twenty-second pairing returns to fifteenth-ask door: " + at)
		check(twenty_third.target != Hinterland.TWENTY_SECOND[room].target,
			"twenty-second pairing does not repeat twenty-first: " + at)
		check(not twenty_third_targets.has(twenty_third.target),
			"twenty-second ring visits target once: " + str(twenty_third.target))
		twenty_third_targets[twenty_third.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_third.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_third.material)
			and not twenty_third.material in Items.STORY_ITEMS
			and int(twenty_third.count) > 0 and int(twenty_third.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_third")
		var voice: String = Hinterland.voice_id(room)
		var twenty_second_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.fifteenth_done(room),
			Hinterland.fifteenth_done(room), Hinterland.twenty_first_done(room),
			Hinterland.twenty_first_done(room), Hinterland.twenty_second_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_third_state(twenty_second_done_flags, room) == "offer",
			"twenty-second offers after twenty-first complete: " + at)
		var twenty_first_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.fifteenth_done(room),
			Hinterland.fifteenth_done(room), Hinterland.twenty_first_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_third_state(twenty_first_done, room) == "locked",
			"twenty-second locked until twenty-first complete: " + at)
	check(twenty_third_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_third ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_FOURTH.has(room), "twenty-fourth ask exists: " + at)
		if not Hinterland.TWENTY_FOURTH.has(room):
			continue
		var twenty_fourth: Dictionary = Hinterland.TWENTY_FOURTH[room]
		check(Hinterland.RESIDENTS.has(twenty_fourth.target),
			"twenty-fourth target is a resident: " + at)
		check(twenty_fourth.target != room, "twenty-fourth giver != target: " + at)
		# Third visits continue: the twenty-third returns to the
		# sixteenth ask's door and never repeats the twenty-second.
		check(twenty_fourth.target == Hinterland.SIXTEENTH[room].target,
			"twenty-fourth pairing returns to sixteenth-ask door: " + at)
		check(twenty_fourth.target != Hinterland.TWENTY_THIRD[room].target,
			"twenty-fourth pairing does not repeat twenty-third: " + at)
		check(not twenty_fourth_targets.has(twenty_fourth.target),
			"twenty-fourth ring visits target once: " + str(twenty_fourth.target))
		twenty_fourth_targets[twenty_fourth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_fourth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_fourth.material)
			and not twenty_fourth.material in Items.STORY_ITEMS
			and int(twenty_fourth.count) > 0 and int(twenty_fourth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_fourth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_third_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.sixteenth_done(room),
			Hinterland.sixteenth_done(room), Hinterland.twenty_second_done(room),
			Hinterland.twenty_second_done(room), Hinterland.twenty_third_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_fourth_state(twenty_third_done_flags, room) == "offer",
			"twenty-fourth offers after twenty-third complete: " + at)
		var twenty_second_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.sixteenth_done(room),
			Hinterland.sixteenth_done(room), Hinterland.twenty_second_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_fourth_state(twenty_second_done, room) == "locked",
			"twenty-fourth locked until twenty-third complete: " + at)
	check(twenty_fourth_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_fourth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_FIFTH.has(room), "twenty-fourth ask exists: " + at)
		if not Hinterland.TWENTY_FIFTH.has(room):
			continue
		var twenty_fifth: Dictionary = Hinterland.TWENTY_FIFTH[room]
		check(Hinterland.RESIDENTS.has(twenty_fifth.target),
			"twenty-fourth target is a resident: " + at)
		check(twenty_fifth.target != room, "twenty-fourth giver != target: " + at)
		# Third visits continue: the twenty-third returns to the
		# seventeenth ask's door and never repeats the twenty-second.
		check(twenty_fifth.target == Hinterland.SEVENTEENTH[room].target,
			"twenty-fourth pairing returns to seventeenth-ask door: " + at)
		check(twenty_fifth.target != Hinterland.TWENTY_FOURTH[room].target,
			"twenty-fourth pairing does not repeat twenty-third: " + at)
		check(not twenty_fifth_targets.has(twenty_fifth.target),
			"twenty-fourth ring visits target once: " + str(twenty_fifth.target))
		twenty_fifth_targets[twenty_fifth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_fifth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_fifth.material)
			and not twenty_fifth.material in Items.STORY_ITEMS
			and int(twenty_fifth.count) > 0 and int(twenty_fifth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_fifth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_fourth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.seventeenth_done(room),
			Hinterland.seventeenth_done(room), Hinterland.twenty_third_done(room),
			Hinterland.twenty_third_done(room), Hinterland.twenty_fourth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_fifth_state(twenty_fourth_done_flags, room) == "offer",
			"twenty-fourth offers after twenty-third complete: " + at)
		var twenty_third_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.seventeenth_done(room),
			Hinterland.seventeenth_done(room), Hinterland.twenty_third_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_fifth_state(twenty_third_done, room) == "locked",
			"twenty-fourth locked until twenty-third complete: " + at)
	check(twenty_fifth_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_fifth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_SIXTH.has(room), "twenty-sixth ask exists: " + at)
		if not Hinterland.TWENTY_SIXTH.has(room):
			continue
		var twenty_sixth: Dictionary = Hinterland.TWENTY_SIXTH[room]
		check(Hinterland.RESIDENTS.has(twenty_sixth.target),
			"twenty-sixth target is a resident: " + at)
		check(twenty_sixth.target != room, "twenty-sixth giver != target: " + at)
		# Third visits continue: the twenty-sixth returns to the
		# eighteenth ask's door and never repeats the twenty-fifth.
		check(twenty_sixth.target == Hinterland.EIGHTEENTH[room].target,
			"twenty-sixth pairing returns to eighteenth-ask door: " + at)
		check(twenty_sixth.target != Hinterland.TWENTY_FIFTH[room].target,
			"twenty-sixth pairing does not repeat twenty-fifth: " + at)
		check(not twenty_sixth_targets.has(twenty_sixth.target),
			"twenty-sixth ring visits target once: " + str(twenty_sixth.target))
		twenty_sixth_targets[twenty_sixth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_sixth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_sixth.material)
			and not twenty_sixth.material in Items.STORY_ITEMS
			and int(twenty_sixth.count) > 0 and int(twenty_sixth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_sixth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_fifth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eighteenth_done(room),
			Hinterland.eighteenth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_fifth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_sixth_state(twenty_fifth_done_flags, room) == "offer",
			"twenty-sixth offers after twenty-fifth complete: " + at)
		var twenty_fourth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eighteenth_done(room),
			Hinterland.eighteenth_done(room), Hinterland.twenty_fourth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_sixth_state(twenty_fourth_done, room) == "locked",
			"twenty-sixth locked until twenty-fifth complete: " + at)
	check(twenty_sixth_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_sixth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_SEVENTH.has(room), "twenty-seventh ask exists: " + at)
		if not Hinterland.TWENTY_SEVENTH.has(room):
			continue
		var twenty_seventh: Dictionary = Hinterland.TWENTY_SEVENTH[room]
		check(Hinterland.RESIDENTS.has(twenty_seventh.target),
			"twenty-seventh target is a resident: " + at)
		check(twenty_seventh.target != room, "twenty-seventh giver != target: " + at)
		# Third visits continue: the twenty-seventh returns to the
		# eighteenth ask's door and never repeats the twenty-sixth.
		check(twenty_seventh.target == Hinterland.NINETEENTH[room].target,
			"twenty-seventh pairing returns to nineteenth-ask door: " + at)
		check(twenty_seventh.target != Hinterland.TWENTY_SIXTH[room].target,
			"twenty-seventh pairing does not repeat twenty-sixth: " + at)
		check(not twenty_seventh_targets.has(twenty_seventh.target),
			"twenty-seventh ring visits target once: " + str(twenty_seventh.target))
		twenty_seventh_targets[twenty_seventh.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_seventh.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_seventh.material)
			and not twenty_seventh.material in Items.STORY_ITEMS
			and int(twenty_seventh.count) > 0 and int(twenty_seventh.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_seventh")
		var voice: String = Hinterland.voice_id(room)
		var twenty_sixth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eighteenth_done(room),
			Hinterland.eighteenth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_sixth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_seventh_state(twenty_sixth_done_flags, room) == "offer",
			"twenty-seventh offers after twenty-sixth complete: " + at)
		var twenty_fifth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.eighteenth_done(room),
			Hinterland.eighteenth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fifth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_seventh_state(twenty_fifth_done, room) == "locked",
			"twenty-seventh locked until twenty-sixth complete: " + at)
	check(twenty_seventh_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_seventh ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_EIGHTH.has(room), "twenty-eighth ask exists: " + at)
		if not Hinterland.TWENTY_EIGHTH.has(room):
			continue
		var twenty_eighth: Dictionary = Hinterland.TWENTY_EIGHTH[room]
		check(Hinterland.RESIDENTS.has(twenty_eighth.target),
			"twenty-eighth target is a resident: " + at)
		check(twenty_eighth.target != room, "twenty-eighth giver != target: " + at)
		# Third visits continue: the twenty-eighth returns to the
		# twentieth ask's door and never repeats the twenty-seventh.
		check(twenty_eighth.target == Hinterland.TWENTIETH[room].target,
			"twenty-eighth pairing returns to twentieth-ask door: " + at)
		check(twenty_eighth.target != Hinterland.TWENTY_SIXTH[room].target,
			"twenty-eighth pairing does not repeat twenty-seventh: " + at)
		check(not twenty_eighth_targets.has(twenty_eighth.target),
			"twenty-eighth ring visits target once: " + str(twenty_eighth.target))
		twenty_eighth_targets[twenty_eighth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_eighth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_eighth.material)
			and not twenty_eighth.material in Items.STORY_ITEMS
			and int(twenty_eighth.count) > 0 and int(twenty_eighth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_eighth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_seventh_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_seventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_eighth_state(twenty_seventh_done_flags, room) == "offer",
			"twenty-eighth offers after twenty-seventh complete: " + at)
		var twenty_sixth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_sixth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_eighth_state(twenty_sixth_done, room) == "locked",
			"twenty-eighth locked until twenty-seventh complete: " + at)
	check(twenty_eighth_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_eighth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWENTY_NINTH.has(room), "twenty-ninth ask exists: " + at)
		if not Hinterland.TWENTY_NINTH.has(room):
			continue
		var twenty_ninth: Dictionary = Hinterland.TWENTY_NINTH[room]
		check(Hinterland.RESIDENTS.has(twenty_ninth.target),
			"twenty-ninth target is a resident: " + at)
		check(twenty_ninth.target != room, "twenty-ninth giver != target: " + at)
		# Third visits continue: the twenty-ninth returns to the
		# twenty-first ask's door and never repeats the twenty-eighth.
		check(twenty_ninth.target == Hinterland.TWENTY_FIRST[room].target,
			"twenty-ninth pairing returns to twenty-first-ask door: " + at)
		check(twenty_ninth.target != Hinterland.TWENTY_EIGHTH[room].target,
			"twenty-ninth pairing does not repeat twenty-eighth: " + at)
		check(not twenty_ninth_targets.has(twenty_ninth.target),
			"twenty-ninth ring visits target once: " + str(twenty_ninth.target))
		twenty_ninth_targets[twenty_ninth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twenty_ninth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twenty_ninth.material)
			and not twenty_ninth.material in Items.STORY_ITEMS
			and int(twenty_ninth.count) > 0 and int(twenty_ninth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twenty_ninth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_eighth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_eighth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_ninth_state(twenty_eighth_done_flags, room) == "offer",
			"twenty-ninth offers after twenty-eighth complete: " + at)
		var twenty_seventh_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_seventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twenty_ninth_state(twenty_seventh_done, room) == "locked",
			"twenty-ninth locked until twenty-eighth complete: " + at)
	check(twenty_ninth_targets.size() == Hinterland.RESIDENTS.size(),
		"twenty_ninth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.THIRTIETH.has(room), "thirtieth ask exists: " + at)
		if not Hinterland.THIRTIETH.has(room):
			continue
		var thirtieth: Dictionary = Hinterland.THIRTIETH[room]
		check(Hinterland.RESIDENTS.has(thirtieth.target),
			"thirtieth target is a resident: " + at)
		check(thirtieth.target != room, "thirtieth giver != target: " + at)
		# Third visits continue: the thirtieth returns to the
		# twenty-second ask's door and never repeats the twenty-ninth.
		check(thirtieth.target == Hinterland.TWENTY_SECOND[room].target,
			"thirtieth pairing returns to twenty-second-ask door: " + at)
		check(thirtieth.target != Hinterland.TWENTY_NINTH[room].target,
			"thirtieth pairing does not repeat twenty-ninth: " + at)
		check(not thirtieth_targets.has(thirtieth.target),
			"thirtieth ring visits target once: " + str(thirtieth.target))
		thirtieth_targets[thirtieth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(thirtieth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(thirtieth.material)
			and not thirtieth.material in Items.STORY_ITEMS
			and int(thirtieth.count) > 0 and int(thirtieth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":thirtieth")
		var voice: String = Hinterland.voice_id(room)
		var twenty_ninth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_ninth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirtieth_state(twenty_ninth_done_flags, room) == "offer",
			"thirtieth offers after twenty-ninth complete: " + at)
		var twenty_eighth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_eighth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirtieth_state(twenty_eighth_done, room) == "locked",
			"thirtieth locked until twenty-ninth complete: " + at)
	check(thirtieth_targets.size() == Hinterland.RESIDENTS.size(),
		"thirtieth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.THIRTY_FIRST.has(room), "thirty_first ask exists: " + at)
		if not Hinterland.THIRTY_FIRST.has(room):
			continue
		var thirty_first: Dictionary = Hinterland.THIRTY_FIRST[room]
		check(Hinterland.RESIDENTS.has(thirty_first.target),
			"thirty_first target is a resident: " + at)
		check(thirty_first.target != room, "thirty_first giver != target: " + at)
		# Third visits continue: the thirty_first returns to the
		# twenty-third ask's door and never repeats the thirtieth.
		check(thirty_first.target == Hinterland.TWENTY_THIRD[room].target,
			"thirty_first pairing returns to twenty-third-ask door: " + at)
		check(thirty_first.target != Hinterland.THIRTIETH[room].target,
			"thirty_first pairing does not repeat thirtieth: " + at)
		check(not thirty_first_targets.has(thirty_first.target),
			"thirty_first ring visits target once: " + str(thirty_first.target))
		thirty_first_targets[thirty_first.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(thirty_first.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(thirty_first.material)
			and not thirty_first.material in Items.STORY_ITEMS
			and int(thirty_first.count) > 0 and int(thirty_first.coins) > 0,
			"reward real, bag-only, positive: " + at + ":thirty_first")
		var voice: String = Hinterland.voice_id(room)
		var thirtieth_done_flags := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.thirtieth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirty_first_state(thirtieth_done_flags, room) == "offer",
			"thirty_first offers after thirtieth complete: " + at)
		var twenty_ninth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.tenth_done(room),
			Hinterland.tenth_done(room), Hinterland.twentieth_done(room),
			Hinterland.twentieth_done(room), Hinterland.twenty_fourth_done(room),
			Hinterland.twenty_fourth_done(room), Hinterland.twenty_ninth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirty_first_state(twenty_ninth_done, room) == "locked",
			"thirty_first locked until thirtieth complete: " + at)
	check(thirty_first_targets.size() == Hinterland.RESIDENTS.size(),
		"thirty_first ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.THIRTEENTH.has(room), "thirteenth ask exists: " + at)
		if not Hinterland.THIRTEENTH.has(room):
			continue
		var thirteenth: Dictionary = Hinterland.THIRTEENTH[room]
		check(Hinterland.RESIDENTS.has(thirteenth.target),
			"thirteenth target is a resident: " + at)
		check(thirteenth.target != room, "thirteenth giver != target: " + at)
		# Second visits continue: the thirteenth returns to the
		# fifth ask's door and never repeats the twelfth.
		check(thirteenth.target == Hinterland.FIFTH[room].target,
			"thirteenth pairing returns to fifth-ask door: " + at)
		check(thirteenth.target != Hinterland.TWELFTH[room].target,
			"thirteenth pairing does not repeat twelfth: " + at)
		check(not thirteenth_targets.has(thirteenth.target),
			"thirteenth ring visits target once: " + str(thirteenth.target))
		thirteenth_targets[thirteenth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(thirteenth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(thirteenth.material)
			and not thirteenth.material in Items.STORY_ITEMS
			and int(thirteenth.count) > 0 and int(thirteenth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":thirteenth")
		var voice: String = Hinterland.voice_id(room)
		var twelfth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room),
			Hinterland.twelfth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirteenth_state(twelfth_done, room) == "offer",
			"thirteenth offers after twelfth complete: " + at)
		var eleventh_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room),
			Hinterland.eleventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.thirteenth_state(eleventh_done, room) == "locked",
			"thirteenth locked until twelfth complete: " + at)
	check(thirteenth_targets.size() == Hinterland.RESIDENTS.size(),
		"thirteenth ring covers every resident")
	for room in Hinterland.RESIDENTS:
		var at: String = "ch2-hinterland:" + room
		check(Hinterland.TWELFTH.has(room), "twelfth ask exists: " + at)
		if not Hinterland.TWELFTH.has(room):
			continue
		var twelfth: Dictionary = Hinterland.TWELFTH[room]
		check(Hinterland.RESIDENTS.has(twelfth.target),
			"twelfth target is a resident: " + at)
		check(twelfth.target != room, "twelfth giver != target: " + at)
		# Second visits continue: the twelfth returns to the
		# fourth ask's door and never repeats the eleventh.
		check(twelfth.target == Hinterland.FOURTH[room].target,
			"twelfth pairing returns to fourth-ask door: " + at)
		check(twelfth.target != Hinterland.ELEVENTH[room].target,
			"twelfth pairing does not repeat eleventh: " + at)
		check(not twelfth_targets.has(twelfth.target),
			"twelfth ring visits target once: " + str(twelfth.target))
		twelfth_targets[twelfth.target] = room
		for field in ["title", "ask", "remind", "target_line", "done"]:
			check(not str(twelfth.get(field, "")).is_empty(),
				"field present (%s): %s" % [field, at])
		check(Items.ITEMS.has(twelfth.material)
			and not twelfth.material in Items.STORY_ITEMS
			and int(twelfth.count) > 0 and int(twelfth.coins) > 0,
			"reward real, bag-only, positive: " + at + ":twelfth")
		var voice: String = Hinterland.voice_id(room)
		var eleventh_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room), Hinterland.eleventh_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twelfth_state(eleventh_done, room) == "offer",
			"twelfth offers after eleventh complete: " + at)
		var tenth_done := {"chests": [Hinterland.resolved(room),
			Hinterland.second_done(room), Hinterland.third_done(room),
			Hinterland.fourth_done(room), Hinterland.fifth_done(room),
			Hinterland.sixth_done(room), Hinterland.seventh_done(room),
			Hinterland.eighth_done(room), Hinterland.ninth_done(room),
			Hinterland.tenth_done(room)],
			"testimonies": [voice]}
		check(Hinterland.twelfth_state(tenth_done, room) == "locked",
			"twelfth locked until eleventh complete: " + at)
	check(twelfth_targets.size() == Hinterland.RESIDENTS.size(),
		"twelfth ring covers every resident")
	check(eleventh_targets.size() == Hinterland.RESIDENTS.size(),
		"eleventh ring covers every resident")
	check(tenth_targets.size() == Hinterland.RESIDENTS.size(),
		"tenth ring covers every resident")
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
		and Hinterland.ninth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.tenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.eleventh_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twelfth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.thirteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.fourteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.fifteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.sixteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.seventeenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.eighteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.nineteenth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twentieth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_first_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_second_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_third_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_fourth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_fifth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_sixth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_seventh_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_eighth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.twenty_ninth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.thirtieth_state({"chests": []}, "no_such_room") == ""
		and Hinterland.thirty_first_state({"chests": []}, "no_such_room") == "",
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
	var states := _current_states(flags)
	for room in Hinterland.RESIDENTS:
		check(states["ch2-hinterland:first:" + room] == "offer",
			"%s hinterland first offers: %s" % [order_label, room])
		check(states["ch2-hinterland:second:" + room] == "locked",
			"%s hinterland second locked: %s" % [order_label, room])
		check(states["ch2-hinterland:third:" + room] == "locked",
			"%s hinterland third locked: %s" % [order_label, room])
		check(states["ch2-hinterland:fourth:" + room] == "locked",
			"%s hinterland fourth locked: %s" % [order_label, room])
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			check(states[entry[0] + ":" + quest_id] == "locked",
				"%s locked before testimony: %s:%s" % [
					order_label, entry[0], quest_id])
	# Wayside errands have no testimony gate: they offer at once
	# and record no testimony of their own.
	for person in Wayside.PEOPLE:
		check(states["wayside:" + person] == "offer",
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
		refs.append(["ch2-hinterland", Hinterland, "tenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "eleventh:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twelfth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "thirteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "fourteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "fifteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "sixteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "seventeenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "eighteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "nineteenth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twentieth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_first:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_second:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_third:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_fourth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_fifth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_sixth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_seventh:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_eighth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "twenty_ninth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "thirtieth:" + room])
		refs.append(["ch2-hinterland", Hinterland, "thirty_first:" + room])
	for person in Wayside.PEOPLE:
		refs.append(["wayside", Wayside, person])
	states = _current_states(flags)
	for entry in MODULES:
		for quest_id in all_quests(entry[1]):
			refs.append([entry[0], entry[1], quest_id])
			var gated := str(all_quests(entry[1])[quest_id].get("after", "")) != ""
			check(states[entry[0] + ":" + quest_id]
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
			states = _current_states(flags)
			if ref[0] == "ch2-hinterland":
				if states[ref[0] + ":" + quest_id] != "offer":
					continue
				var room: String = quest_id.split(":")[1]
				var hkey: String = ref[0] + ":" + quest_id
				var hquest: Dictionary = Hinterland.RESIDENTS[room] \
					if quest_id.begins_with("first:") \
					else Hinterland.THIRTY_FIRST[room] \
					if quest_id.begins_with("thirty_first:") \
					else Hinterland.THIRTIETH[room] \
					if quest_id.begins_with("thirtieth:") \
					else Hinterland.TWENTY_NINTH[room] \
					if quest_id.begins_with("twenty_ninth:") \
					else Hinterland.TWENTY_EIGHTH[room] \
					if quest_id.begins_with("twenty_eighth:") \
					else Hinterland.TWENTY_SEVENTH[room] \
					if quest_id.begins_with("twenty_seventh:") \
					else Hinterland.TWENTY_SIXTH[room] \
					if quest_id.begins_with("twenty_sixth:") \
					else Hinterland.TWENTY_FIFTH[room] \
					if quest_id.begins_with("twenty_fifth:") \
					else Hinterland.TWENTY_FOURTH[room] \
					if quest_id.begins_with("twenty_fourth:") \
					else Hinterland.TWENTY_THIRD[room] \
					if quest_id.begins_with("twenty_third:") \
					else Hinterland.TWENTY_SECOND[room] \
					if quest_id.begins_with("twenty_second:") \
					else Hinterland.TWENTY_FIRST[room] \
					if quest_id.begins_with("twenty_first:") \
					else Hinterland.TWENTIETH[room] \
					if quest_id.begins_with("twentieth:") \
					else Hinterland.NINETEENTH[room] \
					if quest_id.begins_with("nineteenth:") \
					else Hinterland.EIGHTEENTH[room] \
					if quest_id.begins_with("eighteenth:") \
					else Hinterland.SEVENTEENTH[room] \
					if quest_id.begins_with("seventeenth:") \
					else Hinterland.SIXTEENTH[room] \
					if quest_id.begins_with("sixteenth:") \
					else Hinterland.FIFTEENTH[room] \
					if quest_id.begins_with("fifteenth:") \
					else Hinterland.FOURTEENTH[room] \
					if quest_id.begins_with("fourteenth:") \
					else Hinterland.THIRTEENTH[room] \
					if quest_id.begins_with("thirteenth:") \
					else Hinterland.TWELFTH[room] \
					if quest_id.begins_with("twelfth:") \
					else Hinterland.ELEVENTH[room] \
					if quest_id.begins_with("eleventh:") \
					else Hinterland.TENTH[room] \
					if quest_id.begins_with("tenth:") \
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
				var wstate: String = states["wayside:" + quest_id]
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
					wstate = _current_states(flags)["wayside:" + quest_id]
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
			if states[ref[0] + ":" + quest_id] != "offer":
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
	check(expected_coins <= 510644,
		"%s errand coin issuance ceiling 510644 (incl. 40 start), got %d -- raise consciously with a sink" % [
			order_label, expected_coins])
	states = _current_states(flags)
	for ref in refs:
		var end_state: String = states[ref[0] + ":" + ref[2]]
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
