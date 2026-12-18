extends RefCounted
## Chapter I Fogwood clue bundle: three foundry props placed by PR #46
## (scenery.gd _fogwood_wave2) become small, warm oddities to examine.
## Bible guardrails: clues are small oddities, never ambushes; the Court of
## Listeners and the Quiet Chorus are hinted, never explained; no open
## mystery (Bell maker/crack, Listener, Chorling origins) is answered.
## State lives only in flags.chests string keys, so existing saves load
## unchanged. No rewards, no gates: examining is its own quiet beat, and
## every spot ends on a lit lantern.
const LETTER_READ := "fogwood_senderless_letter"
const QUIET_BELL_SEEN := "fogwood_quiet_bell"
const SHRINE_SEEN := "fogwood_veiled_chime_shrine"
## Prop positions from scenery.gd _fogwood_wave2().
const LETTER_POST_AT := Vector3(38.0, 0, -30.8)
const QUIET_BELL_AT := Vector3(63.0, 0, -45.0)
const SHRINE_AT := Vector3(48.0, 0, -47.5)
const RADIUS := 2.4

const LETTER_LINE := "A letter post with one letter in it, dry despite the fog. No sender. No address either, only your name, written carefully, as if the writer had practised it. Inside, one line: \"The road home is kept by those who keep it open.\" The seal is a ring of small ears, pressed in pale wax. You look up. The fog looks back, politely, and says nothing at all. Someone has left the post lantern lit for whoever came to read."
const LETTER_AGAIN := "The letter post stands empty now, but the lantern beside it is lit again, though you do not remember lighting it. Perhaps the fog has a postman. Perhaps the fog is kind. Either way, the light is on."
const QUIET_LINE := "A little bell, wrapped round and round in soft moss, so carefully that it could not ring if it wanted to. Whoever wrapped it was not careless, and was not cruel: the moss is fresh, the knots are gentle, and a cup of dewberry tea sits beside it, still warm. Somebody tends this silence the way you tend a garden. The lantern above it burns steady and low."
const QUIET_HUSHCAP_LINE := "A little bell, wrapped round and round in soft moss, so carefully that it could not ring if it wanted to. Hushcap goes very still beside you, the way a held breath is still, and hums one low note that the moss seems to drink. Then, quite deliberately, Hushcap nudges the warm cup of dewberry tea an inch closer to the bell, as if to say: whoever tends this silence, we need not be unkind about it. The lantern above burns steady and low."
const QUIET_AGAIN := "The moss-wrapped bell keeps its quiet. The tea cup has been washed and set back, ready. Somebody comes here often, and leaves everything tidy, and lights the lantern before they go."
const SHRINE_LINE := "The Veiled Chime's shrine: a bell behind a curtain of fog-coloured cloth, and offerings of buttons, thimbles, and one very good pebble. The old keepers were not monsters, whatever the road songs say. They were sad, and tired, and guarding a sound they were afraid to lose. You leave the curtain as you found it. The shrine lantern is lit, and its light makes the fog look almost like curtains in a kind house."
const SHRINE_AFTER_LINE := "The Veiled Chime's shrine, with the curtain tied back now and the bell breathing fog in and out like a sleeper. Fresh offerings: buttons, thimbles, one very good pebble, and a note in wobbly letters: \"THANK YOU FOR RINGING.\" The shrine lantern burns warm. Whoever kept this bell is, somewhere, a little less sad."
const SHRINE_AGAIN := "Buttons, thimbles, one very good pebble, and a lit lantern. The Fogwood keeps its small kindnesses where the paths can find them."

static func _near(game: Node, at: Vector3) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= RADIUS

static func prompt(game: Node) -> String:
	if _near(game, LETTER_POST_AT):
		return "[E]  The letter post"
	if _near(game, QUIET_BELL_AT):
		return "[E]  A moss-wrapped bell"
	if _near(game, SHRINE_AT):
		return "[E]  The Veiled Chime shrine"
	return ""

static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("That small moment could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	if _near(game, LETTER_POST_AT):
		if LETTER_READ in game.flags.chests:
			game.hud.show_dialog("The Letter Post", LETTER_AGAIN)
		elif _commit(game, LETTER_READ):
			game.hud.show_dialog("A Letter With No Sender", LETTER_LINE)
		return true
	if _near(game, QUIET_BELL_AT):
		if QUIET_BELL_SEEN in game.flags.chests:
			game.hud.show_dialog("The Quiet Bell", QUIET_AGAIN)
		elif _commit(game, QUIET_BELL_SEEN):
			var hushcap: bool = str(game.flags.get("companion", "")) == "hushcap" or "hushcap" in game.flags.get("chorlings", [])
			game.hud.show_dialog("The Quiet Bell", QUIET_HUSHCAP_LINE if hushcap else QUIET_LINE)
		return true
	if _near(game, SHRINE_AT):
		if SHRINE_SEEN in game.flags.chests:
			game.hud.show_dialog("The Veiled Chime Shrine", SHRINE_AGAIN)
		elif _commit(game, SHRINE_SEEN):
			var restored: bool = "fogwarden" in game.flags.get("bells_restored", [])
			game.hud.show_dialog("The Veiled Chime Shrine", SHRINE_AFTER_LINE if restored else SHRINE_LINE)
		return true
	return false
