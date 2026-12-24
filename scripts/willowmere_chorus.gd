extends RefCounted
## Chapter II Willowmere bundle (story bible BEATS_II_V, backlog #16/#17):
## (1) the Quiet Chorus dusk choir at the Shellsong Cairn — Cantor Lull
## named on-screen for the first time, moss-wrapped clappers, and Hushcap
## going still (the Fogwood clue, recognised); (2) the Lilychime memory
## beat at her lily spot, with a journal record line. Neither beat gates
## anything: the marsh reflections, the fen chapter and Chorling befriending
## work exactly as before, in either order. The choir is hinted, never
## explained — no open mystery is answered, nobody is a villain, and both
## beats end on a light. State lives only in flags.chests string keys, so
## existing saves load unchanged; no reward is granted.
const CHOIR := "willowmere_quiet_chorus"
const LILY := "willowmere_lilychime_memory"
## Just south of the Shellsong Cairn (willowmere_marsh SHELL = (-38,0,-147));
## offset so the reflection examine prompt zone is never shadowed at centre.
const CHOIR_AT := Vector3(-38, 0, -143.6)
## Lilychime's spot from data.gd; the memory pool sits just east of her,
## clear of the befriending interaction at her exact position.
const LILY_AT := Vector3(-101.8, 0, -122)
const RADIUS := 2.0
const AGAIN_RADIUS := 1.1

const CHOIR_LINE := "At dusk the turtles gather below the Shellsong Cairn, and an old salamander in a reed-green scarf — Cantor Lull, someone whispers — raises one slow hand. The choir that answers is almost not a sound at all: shells hummed into cupped palms, a kettle lid breathed across, and three little bells whose clappers are wrapped round and round in soft moss, so carefully they could not ring if they wanted to. You have seen that moss before, in the Fogwood. Beside you, Hushcap goes very still, the way a held breath is still. Cantor Lull looks at Hushcap the way you look at a word you used to know. \"We keep the quiet,\" she says, not unkindly, \"so the loud things remember their manners.\" Then she lowers her hand, the almost-song settles like mist, and somebody lights the cairn lantern for the walk home."
const CHOIR_NO_HUSHCAP := "At dusk the turtles gather below the Shellsong Cairn, and an old salamander in a reed-green scarf — Cantor Lull, someone whispers — raises one slow hand. The choir that answers is almost not a sound at all: shells hummed into cupped palms, a kettle lid breathed across, and three little bells whose clappers are wrapped round and round in soft moss, so carefully they could not ring if they wanted to. You have seen that moss before, in the Fogwood. \"We keep the quiet,\" Cantor Lull says, not unkindly, \"so the loud things remember their manners.\" Then she lowers her hand, the almost-song settles like mist, and somebody lights the cairn lantern for the walk home."
const CHOIR_AGAIN := "The dusk choir is gathering again below the cairn, shells and moss-wrapped bells and all. Cantor Lull nods to you like a familiar rest in the music. The cairn lantern is already lit."
const LILY_LINE := "The pool east of the quay holds one white lily that is not quite a lily. Lilychime hums, and the water answers with a memory that is not yours: a Bellkeeper from long ago, sitting exactly here, doing nothing at all on purpose while the fen sang itself back together around her. No lesson, no warning — just the sitting, kept like a pressed flower. Lilychime nudges the lily so it turns its face to the last of the light, and you write it down the way Bracken taught you: what happened, and how it felt, both honest. The lantern on the quay comes up gold behind you."
const LILY_AGAIN := "The white lily turns slowly in the pool, remembering for whoever sits down. Lilychime hums one low note. Your journal already holds both versions: what happened, and how it felt."
const JOURNAL_LINE := "Willowmere, dusk: a choir that keeps the quiet with moss-wrapped bells (Cantor Lull; Hushcap went still), and a lily that kept a Bellkeeper's sitting. What happened, and how it felt — both honest."

static func choir_done(flags: Dictionary) -> bool:
	return CHOIR in flags.get("chests", [])

static func lily_done(flags: Dictionary) -> bool:
	return LILY in flags.get("chests", [])

static func stage(flags: Dictionary) -> String:
	if choir_done(flags) and lily_done(flags):
		return "remembered"
	if choir_done(flags):
		return "lily"
	if lily_done(flags):
		return "choir"
	return "dusk"

static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"dusk", "choir":
			return ["The Quiet at Dusk", "Ride the Lilyglass Fen skiff and hear the dusk choir below the Shellsong Cairn.", CHOIR_AT]
		"lily":
			return ["The Quiet at Dusk", "Sit by Lilychime's lily pool east of the quay.", LILY_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not choir_done(game.flags):
		if _near(game, CHOIR_AT, RADIUS):
			return "[E]  The dusk choir"
	elif _near(game, CHOIR_AT, AGAIN_RADIUS):
		return "[E]  Cantor Lull's choir"
	if not lily_done(game.flags):
		if _near(game, LILY_AT, RADIUS):
			return "[E]  Lilychime's lily pool"
	elif _near(game, LILY_AT, AGAIN_RADIUS):
		return "[E]  The remembering lily"
	return ""

static func _commit(game: Node, key: String, deny: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny(deny)
	return false

static func interact(game: Node) -> bool:
	if not choir_done(game.flags) and _near(game, CHOIR_AT, RADIUS):
		if _commit(game, CHOIR, "The dusk choir could not be saved. Please try again."):
			game.sfx.play("quest")
			var hushcap: bool = str(game.flags.get("companion", "")) == "hushcap" or "hushcap" in game.flags.get("chorlings", [])
			game.hud.show_dialog("Cantor Lull, Quiet Chorus", CHOIR_LINE if hushcap else CHOIR_NO_HUSHCAP)
		return true
	if choir_done(game.flags) and _near(game, CHOIR_AT, AGAIN_RADIUS):
		game.hud.show_dialog("Cantor Lull, Quiet Chorus", CHOIR_AGAIN)
		return true
	if not lily_done(game.flags) and _near(game, LILY_AT, RADIUS):
		if _commit(game, LILY, "The lily memory could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("Lilychime's Memory", LILY_LINE + "\n\nJournal: " + JOURNAL_LINE)
		return true
	if lily_done(game.flags) and _near(game, LILY_AT, AGAIN_RADIUS):
		game.hud.show_dialog("Lilychime's Memory", LILY_AGAIN)
		return true
	return false
