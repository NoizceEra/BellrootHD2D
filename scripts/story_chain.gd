extends RefCounted
## The main story in order (owner, 22 Dec 2026): frogs (Chimecross) ->
## turtles (Willowmere) -> owls (Cloudgrove) -> rats (Lebellia) ->
## salamanders (Underroot) -> foxes (Great Plains). This module owns the two
## gates the game did not have (Cloudgrove, Lebellia and the survey charter
## to Underroot), the objective that leads between them, and the turtles'
## handoff to the owls. The Great Plains keep their own existing gate.
## Old saves: anyone who has already reached a region keeps it, judged only
## from data they already have. Nothing here adds a save field; progress is
## flags.chests string keys. See docs/story/STORY_CHAIN.md.
const M24 := preload("res://scripts/m24_finale.gd")
const Pebble := preload("res://scripts/pebble_return.gd")
const Arrival := preload("res://scripts/willowmere_arrival.gd")
const Chorus := preload("res://scripts/willowmere_chorus.gd")
const Activities := preload("res://scripts/willowmere_main.gd")
const Post := preload("res://scripts/cloudgrove_post_road.gd")
const Skyway := preload("res://scripts/cloudgrove_skyway.gd")
const Seal := preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Items := preload("res://scripts/items.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")
const City := preload("res://scripts/lebellia.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
const Hearing := preload("res://scripts/lebellia_hearing.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
const Legwork := preload("res://scripts/chapter_legwork.gd")
const RatPost := preload("res://scripts/lebellia_rat_post.gd")
const Rook := preload("res://scripts/lebellia_rook.gd")
const Northwatch := preload("res://scripts/lebellia_northwatch.gd")
const Lift := preload("res://scripts/lebellia_underroot_lift.gd")

const SENT := "story_turtles_sent_to_owls"
## Town tasks that are steps of the main quest; every other task is a side quest.
const MAIN_QUESTS := ["m24_watch", "m24_lantern", "cg_watch", "cg_chimes", "cg_anchor"]
const CHOIR_OLD := "willow_chorus_heard"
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
	# TownArrival writes false for old/unfinished tours. Only a completed
	# intro or actual regional progress is evidence of a previous visit.
	if past_lebellia(flags) or _visited(flags, "Cloudgrove") or flags.get("cloudgrove_intro_seen", false) == true:
		return true
	if str(flags.get("sky", "")) != "" or int(flags.get("sky_rep", 0)) > 0 or _any_prefix(flags, CLOUD_PREFIXES):
		return true
	var quests: Variant = flags.get("quests", {})
	return quests is Dictionary and quests.keys().any(func(q): return str(q).begins_with("cg_"))

# ---- Chapter II-A, Willowmere ------------------------------------------------------------------------------------

## First unfinished core beat, or "" when the turtles have sent you on.
## Reedlight for the Row, Lilychime, Orra as a companion and the deep marsh
## stay optional.
static func willow_step(flags: Dictionary) -> String:
	var chests := _chests(flags)
	if not Pebble.RETURNED in chests:
		return "pebble"
	if not Arrival.KETTLE in chests:
		return "kettle"
	if not Arrival.TIDE in chests:
		return "tide"
	# Already sent on by the turtles: the later activities are never asked.
	if SENT in chests:
		return "" if Chorus.CHOIR in chests or CHOIR_OLD in chests else "choir"
	if not Activities.LETTERS in chests:
		return "letters"
	if not Activities.CROSSING in chests:
		return "crossing"
	if not (Chorus.CHOIR in chests or CHOIR_OLD in chests):
		return "choir"
	if not Activities.COUNT in chests:
		return "waits"
	for id in ["reeds", "mere"]:
		if not Legwork.done(flags, id):
			return id
	return "send"

static func cloudgrove_open(flags: Dictionary) -> bool:
	return past_cloudgrove(flags) or (M24.complete(flags) and willow_step(flags) == "")

# ---- Chapter II-B, Cloudgrove ------------------------------------------------------------------------------------

static func cloud_step(flags: Dictionary) -> String:
	if not Skyway.skyway_done(flags):
		return "post"
	if not str(flags.get("sky", "")) in ["tie", "free"]:
		return "choice"
	if not Skyway.owl_done(flags):
		if not Legwork.done(flags, "perches"):
			return "perches"
		return "owl"
	if not Seal.seal_done(flags):
		for id in ["feathers", "roost"]:
			if not Legwork.done(flags, id):
				return id
		return "seal"
	if Seal.wayfinder_done(flags):
		return ""
	return "wayfinder" if Legwork.done(flags, "skylamps") else "skylamps"

static func lebellia_open(flags: Dictionary) -> bool:
	return past_lebellia(flags) or (M24.complete(flags) and cloud_step(flags) == "")

## Whether a Cloudgrove story beat may start yet. Order applies to players
## still on the main path; older saves already beyond it play in any order.
static func beat_ready(flags: Dictionary, beat: String) -> bool:
	if past_lebellia(flags):
		return true
	var order := ["post", "choice", "perches", "owl", "feathers", "roost", "seal", "skylamps", "wayfinder"]
	var step := cloud_step(flags)
	return step == "" or order.find(beat) <= order.find(step)

# ---- Chapter III, Lebellia ---------------------------------------------------------------------------------------

const CITY_ORDER := ["testimonies", "petition", "counts", "hearing", "ledger", "letter", "record", "tubes", "tunnels", "rounds", "marks", "rook", "survey", "bells", "gatehold", "northwatch", "lift"]
const STATE_KEYS := ["underroot_charter", "underroot_unaa", "underroot_act", "underroot_expedition", "underroot_roads", "underroot_plains", "underroot_windgrass"]

## Already below the Tree, or holding anything only earned on the way down.
static func past_underroot(flags: Dictionary) -> bool:
	return STATE_KEYS.any(func(k): return flags.has(k)) or Lift.done(flags) \
		or _any_prefix(flags, ["underroot_", "plains_", "rootside_"])

static func city_step(flags: Dictionary) -> String:
	var chests := _chests(flags)
	if City.Story.count(flags) < City.Story.VOICES.size():
		return "testimonies"
	if not Petition.heard(flags):
		return "petition"
	if Hearing.spoke(flags) == "":
		return "hearing" if Legwork.done(flags, "counts") else "counts"
	if not Ledger.LEAF_READ in chests:
		return "ledger"
	if not Ledger.LETTER_READ in chests:
		return "letter"
	if not RatPost.done(flags):
		for id in ["record", "tubes"]:
			if not Legwork.done(flags, id):
				return id
		return "tunnels"
	if not Rook.done(flags):
		for id in ["rounds", "marks"]:
			if not Legwork.done(flags, id):
				return id
		return "rook"
	if not Northwatch.done(flags):
		for id in ["survey", "bells", "gatehold"]:
			if not Legwork.done(flags, id):
				return id
		return "northwatch"
	return "" if Lift.done(flags) else "lift"

static func underroot_open(flags: Dictionary) -> bool:
	return past_underroot(flags) or (lebellia_open(flags) and city_step(flags) == "")

static func city_ready(flags: Dictionary, beat: String) -> bool:
	if past_underroot(flags):
		return true
	var step := city_step(flags)
	return step == "" or CITY_ORDER.find(beat) <= CITY_ORDER.find(step)

static func city_line(flags: Dictionary) -> String:
	match city_step(flags):
		"testimonies":
			return "Hear the guide, the council and the archive in Lebellia."
		"petition":
			return "Steward Talla is waiting at the petition desk."
		"counts", "record", "tubes", "rounds", "marks", "survey", "bells", "gatehold":
			return Legwork.next_line(flags, city_step(flags))
		"hearing":
			return "The council hearing is called. Speak at either lectern."
		"ledger":
			return "Archivist Luma has a gap in a ledger. Visit the Reading Hall."
		"letter":
			return "A letter from Wren is waiting with Luma."
		"tunnels":
			return "Post with no sender is piling up at the post-tunnel hatch."
		"rook":
			return "Someone is busy at Luma's disagreement shelves."
		"northwatch":
			return "Be at the Northwatch gate when the lower road opens."
		"lift":
			return "Ride the survey lift below Northwatch."
	return ""

## A beat asked for out of order: name what comes first.
static func city_wait(flags: Dictionary) -> String:
	return "Not yet. " + city_line(flags)

static func underroot_lock(flags: Dictionary) -> String:
	if not lebellia_open(flags):
		return lebellia_lock(flags)
	return "Scout Mica keeps the charter rolled. \"Finish your business upstairs first.\" " + city_line(flags)

static func _city_objective(game: Node) -> Array:
	var flags: Dictionary = game.flags
	var title := "III - The Charter of Open Roads"
	var step := city_step(flags)
	if not City.holds(game.player.global_position):
		return [title, city_line(flags) + " (Lebellia wayfarer gate, Chimecross.)", City.GATE]
	match step:
		"testimonies":
			for id in ["guide", "crown", "archive"]:
				if not City.Story.VOICES[id] in flags.get("testimonies", []):
					var row: Dictionary = City.npc(id)
					return [title, "Hear the %s testimony (%d/3 recorded)." % [str(row.role), City.Story.count(flags)], City.at(float(row.x), float(row.z))]
		"petition":
			return [title, city_line(flags), Petition.AT]
		"counts", "record", "tubes", "rounds", "marks", "survey", "bells", "gatehold":
			return [title, city_line(flags), Legwork.target(flags, step)]
		"hearing":
			return [title, city_line(flags), (Hearing.ONE_AT + Hearing.MANY_AT) * 0.5]
		"ledger", "letter":
			return [title, city_line(flags), Ledger.AT]
		"tunnels":
			return [title, city_line(flags), RatPost.AT]
		"rook":
			return [title, city_line(flags), Rook.AT]
		"northwatch":
			return [title, city_line(flags), Northwatch.AT]
		"lift":
			return [title, city_line(flags), Lift.AT]
	return []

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
			"tide":
				return "Ask Bracken in Willowmere about the tide-letters."
			"choir":
				return "Ride the Fen skiff and hear the dusk choir below the Shellsong Cairn."
			"letters", "crossing", "waits":
				return Activities.next_line(flags, willow_step(flags))
			"reeds", "mere":
				return Legwork.next_line(flags, willow_step(flags))
			"send":
				return "Bracken in Willowmere is waiting for a word."
	match cloud_step(flags):
		"post":
			return "The owls have gone quiet. Ride the seed-pod to Cloudgrove."
		"choice":
			return "In Cloudgrove, help Hale and Pip, then answer Regent Aurel."
		"perches", "feathers", "roost", "skylamps":
			return Legwork.next_line(flags, cloud_step(flags))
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
		return [] if underroot_open(flags) else _city_objective(game)
	var at: Vector3 = game.player.global_position
	if not cloudgrove_open(flags):
		var step := willow_step(flags)
		var title := "II - The Turtles' Road"
		if step == "pebble":
			var pebble: Array = Pebble.objective(flags)
			return pebble # Pebble keeps its own title and line
		var willow: GDScript = load("res://scripts/willowmere.gd")
		if not willow.holds(at):
			return [title, next_line(flags), willow.FERRY]
		match step:
			"kettle":
				return [title, next_line(flags), Arrival.KETTLE_AT]
			"tide", "send":
				return [title, next_line(flags), Arrival.BOTTLE_AT]
			"choir":
				return [title, next_line(flags), Chorus.CHOIR_AT]
			"letters", "crossing", "waits":
				return [title, next_line(flags), Activities.target(flags, step)]
			"reeds", "mere":
				return [title, next_line(flags), Legwork.target(flags, step)]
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
		"perches", "feathers", "roost", "skylamps":
			return [cloud_title, next_line(flags), Legwork.target(flags, cloud_step(flags))]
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
	game.hud.show_dialog("Bracken, Market Memory", SEND_LINE + Activities.echo(game.flags))
	return true
