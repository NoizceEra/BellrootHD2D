extends RefCounted
## The main story in order (owner, 22 Dec 2026): frogs (Chimecross) ->
## turtles (Willowmere) -> owls (Cloudgrove) -> rats (Lebellia) ->
## salamanders (Underroot) -> foxes (Great Plains). This module owns the two
## gates the game did not have (Cloudgrove and Lebellia), the objective that
## leads between them, and the turtles' handoff to the owls. Underroot and
## the Great Plains keep their own existing gates.
## Old saves: anyone who has already reached a region keeps it, judged only
## from data they already have. Nothing here adds a save field; progress is
## flags.chests string keys. See docs/story/STORY_CHAIN.md.
const M24 := preload("res://scripts/m24_finale.gd")
const Pebble := preload("res://scripts/pebble_return.gd")
const Arrival := preload("res://scripts/willowmere_arrival.gd")
const Chorus := preload("res://scripts/willowmere_chorus.gd")
const Row := preload("res://scripts/willowmere_row.gd")
const Post := preload("res://scripts/cloudgrove_post_road.gd")
const Skyway := preload("res://scripts/cloudgrove_skyway.gd")
const Seal := preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Items := preload("res://scripts/items.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")

const SENT := "story_turtles_sent_to_owls"
const CHOIR_OLD := "willow_chorus_heard"
const REED_DOOR := Vector3(-145, 0, -79.1)
const HERON_DOOR := Vector3(-135, 0, -79.1)
const SEND_LINE := "Bracken counts the bottles in the net, then counts them again. \"Seven letters gone up to the owls since the new moon,\" he says. \"Not one answer. We tell the owls everything, Bellkeeper, and they have gone quiet.\" He presses a green bottle stopper into your hand. \"You walk faster than a turtle. Take the seed-pod from Chimecross and ask them why.\""
## Chest-key prefixes that can only be earned in or beyond Lebellia.
const CITY_PREFIXES := ["lebellia_", "underroot_", "plains_", "rootside_"]
const CLOUD_PREFIXES := ["cloudgrove_", "cg2b_"]

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func _visited(flags: Dictionary, region: String) -> bool:
	var seen: Variant = flags.get("discovered_regions", [])
	return seen is Array and region in seen

static func _any_prefix(flags: Dictionary, prefixes: Array) -> bool:
	return _chests(flags).any(func(key): return prefixes.any(func(p): return str(key).begins_with(p)))

## Already in or past Chapter III.
static func past_lebellia(flags: Dictionary) -> bool:
	if _visited(flags, "Lebellia") or _any_prefix(flags, CITY_PREFIXES):
		return true
	if ["underroot_charter", "underroot_unaa", "underroot_act"].any(func(k): return flags.has(k)):
		return true
	var heard: Variant = flags.get("testimonies", [])
	return heard is Array and heard.any(func(t): return str(t).begins_with("lebellia_"))

## Already been to Cloudgrove (or further).
static func past_cloudgrove(flags: Dictionary) -> bool:
	if past_lebellia(flags) or _visited(flags, "Cloudgrove") or flags.has("cloudgrove_intro_seen"):
		return true
	if str(flags.get("sky", "")) != "" or int(flags.get("sky_rep", 0)) > 0 or _any_prefix(flags, CLOUD_PREFIXES):
		return true
	var quests: Variant = flags.get("quests", {})
	return quests is Dictionary and quests.keys().any(func(q): return str(q).begins_with("cg_"))

# ---- Chapter II-A, Willowmere ------------------------------------------------------------------------------------

## First unfinished core beat, or "" when the turtles have sent you on.
## Lilychime, Orra as a companion and the deep marsh stay optional.
static func willow_step(flags: Dictionary) -> String:
	var chests := _chests(flags)
	if not Pebble.RETURNED in chests:
		return "pebble"
	if not Arrival.KETTLE in chests:
		return "kettle"
	if not Row.COMPLETE in chests:
		return "row"
	if not Arrival.TIDE in chests:
		return "tide"
	if not (Chorus.CHOIR in chests or CHOIR_OLD in chests):
		return "choir"
	return "" if SENT in chests else "send"

static func cloudgrove_open(flags: Dictionary) -> bool:
	return past_cloudgrove(flags) or (M24.complete(flags) and willow_step(flags) == "")

# ---- Chapter II-B, Cloudgrove ------------------------------------------------------------------------------------

static func cloud_step(flags: Dictionary) -> String:
	if not Skyway.skyway_done(flags):
		return "post"
	if not str(flags.get("sky", "")) in ["tie", "free"]:
		return "choice"
	if not Skyway.owl_done(flags):
		return "owl"
	if not Seal.seal_done(flags):
		return "seal"
	return "" if Seal.wayfinder_done(flags) else "wayfinder"

static func lebellia_open(flags: Dictionary) -> bool:
	return past_lebellia(flags) or (M24.complete(flags) and cloud_step(flags) == "")

## Whether a Cloudgrove story beat may start yet. Order applies to players
## still on the main path; older saves already beyond it play in any order.
static func beat_ready(flags: Dictionary, beat: String) -> bool:
	if past_lebellia(flags):
		return true
	var order := ["post", "choice", "owl", "seal", "wayfinder"]
	var step := cloud_step(flags)
	return step == "" or order.find(beat) <= order.find(step)

# ---- What to say -------------------------------------------------------------------------------------------------

## One short sentence naming the next thing on the main path, "" when the
## path is open as far as Lebellia.
static func next_line(flags: Dictionary) -> String:
	if lebellia_open(flags):
		return ""
	if not M24.complete(flags):
		return "Help Mina hold the Chimecross lantern crossing."
	if not cloudgrove_open(flags):
		match willow_step(flags):
			"pebble":
				return "A small turtle is lost by the mill pond. See Pebble home."
			"kettle":
				return "Take the Willowmere ferry and sit by the landing kettle."
			"row":
				return "Help light Lilygate Row in Willowmere."
			"tide":
				return "Ask Bracken in Willowmere about the tide-letters."
			"choir":
				return "Hear the dusk choir below Willowmere's Shellsong Cairn."
			"send":
				return "Bracken in Willowmere is waiting for a word."
	match cloud_step(flags):
		"post":
			return "The owls have gone quiet. Ride the seed-pod to Cloudgrove."
		"choice":
			return "In Cloudgrove, help Hale and Pip, then answer Regent Aurel."
		"owl":
			return "Listen to the old owl at Netters' Rest in Cloudgrove."
		"seal":
			return "Look at the sender-less post on Cloudgrove's seal desk."
		"wayfinder":
			return "Speak with Quillan at the Cloudgrove archive roost."
	return ""

static func wren_line(flags: Dictionary) -> String:
	if not M24.complete(flags):
		return "\"Mina says the lantern crossing is failing,\" Wren says. \"Home first. Then the road.\""
	if not cloudgrove_open(flags):
		return "\"Go slowly to the turtles,\" Wren says. \"They hear things before the rest of us do.\" " + next_line(flags)
	return "\"The turtles sent you up to the owls? Good. Don't hurry them.\" " + next_line(flags)

static func cloudgrove_lock(flags: Dictionary) -> String:
	return "The seed-pod pilot shakes her head. No word has come to send you. " + next_line(flags)

static func lebellia_lock(flags: Dictionary) -> String:
	return "The gate-keeper has no word from the owls yet. " + next_line(flags)

# ---- Objective marker --------------------------------------------------------------------------------------------

static func objective(game: Node) -> Array:
	var flags: Dictionary = game.flags
	if lebellia_open(flags):
		return []
	var at: Vector3 = game.player.global_position
	if not cloudgrove_open(flags):
		var step := willow_step(flags)
		var title := "II - The Turtles' Road"
		if step == "pebble":
			var pebble: Array = Pebble.objective(flags)
			return pebble # Pebble keeps its own title and line
		var willow: GDScript = load("res://scripts/willowmere.gd")
		if not willow.holds(at):
			var line := next_line(flags)
			if game.player.level < willow.LEVEL:
				line += " (Willowmere opens at level %d.)" % willow.LEVEL
			return [title, line, willow.FERRY]
		match step:
			"kettle":
				return [title, next_line(flags), Arrival.KETTLE_AT]
			"row":
				match Row.phase(flags):
					0:
						return [title, "Ask at the Reedsmith Cottage on Lilygate Row.", REED_DOOR]
					1:
						return [title, "Bring 2 Rainwick Thread and 1 Lantern Amber to Heron House.", HERON_DOOR]
				return [title, "Tell the Reedsmith Cottage that Heron House is ready.", REED_DOOR]
			"tide", "send":
				return [title, next_line(flags), Arrival.BOTTLE_AT]
			"choir":
				return [title, next_line(flags), Chorus.CHOIR_AT]
		return []
	var cloud_title := "II - The Owls' Post"
	if not (Cloud.holds(at) and Cloud.walkable(at.x, at.z)):
		var ride := next_line(flags) + " (Skipper Lotte, level %d, %d Chimes.)" % [Cloud.LEVEL, Cloud.FEE]
		return [cloud_title, ride, Items.NPCS.hopper.at]
	match cloud_step(flags):
		"post":
			return Post.objective(flags)
		"choice":
			for quest in ["cg_watch", "cg_chimes", "cg_anchor"]:
				if not flags.quests.get(quest, {}).get("done", false):
					var spec: Dictionary = Items.QUESTS[quest]
					return [cloud_title, str(spec.name) + " - " + str(Items.NPCS[spec.giver].name), Items.NPCS[spec.giver].at]
			return [cloud_title, "Answer Regent Aurel: tie the branch, or fly free.", Items.NPCS.aurel.at]
		"owl":
			return [cloud_title, next_line(flags), Skyway.OWL_AT]
		"seal":
			return [cloud_title, next_line(flags), Seal.SEAL_AT]
		"wayfinder":
			return [cloud_title, next_line(flags), Seal.WAYFINDER_AT]
	return []

# ---- The turtles' handoff ----------------------------------------------------------------------------------------

static func _send_ready(game: Node) -> bool:
	return is_instance_valid(game.player) and willow_step(game.flags) == "send" \
		and game.player.global_position.distance_to(Arrival.BOTTLE_AT) <= Arrival.BOTTLE_RADIUS

static func prompt(game: Node) -> String:
	return "[E]  Bracken is worried" if _send_ready(game) else ""

static func interact(game: Node) -> bool:
	if not _send_ready(game):
		return false
	game.flags.chests.append(SENT)
	if not game.save_game():
		game.flags.chests.erase(SENT)
		game._deny("That could not be saved. Please try again.")
		return true
	game.sfx.play("quest")
	game.hud.show_dialog("Bracken, Market Memory", SEND_LINE)
	return true
