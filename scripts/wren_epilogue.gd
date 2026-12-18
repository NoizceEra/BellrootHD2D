extends RefCounted
## Epilogue (backlog #43, bible V-06): Wren reads the hero's letter
## at the mended crossing and lights the second lantern. All game
## long her letters waited in inn mailboxes; this time the letter
## travelled the other way, written on the road and carried home.
## Gated on Rowan's Court proof (#42). The bridge-held line is a
## read-only variant: that key belongs to the bridge slice and is
## never written here. Own state only in flags.chests. Prompt-only
## (foundry kit #140 unplaced; placement is another lane).
const DONE := "epilogue_second_lantern_lit"
const GATE := "plains_court_proof_seen"
const BRIDGE := "plains_bridge_held"
## The mended lantern crossing, east of Elder Wren (2.8,0,-1.4) and
## Mina's lamps (3.0,0,1.4): far enough that neither Wren's talk
## reach nor Mina's lamp prompt is swallowed, near enough that both
## are in sight of the second lantern. Reread radius is small, so
## ordinary talk at the usual distance is untouched afterwards.
const AT := Vector3(6.8, 0, -2.6)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: handing over the letter is a moment, not save state.
static var _shown := false

const INTRO := "Elder Wren is waiting at the mended crossing in the first grey of the morning, where the Rootbark braces still hold the lantern posts steady and Mina's first lantern is already lit, the way it is every night now, in case somebody comes home late. Beside it hangs a second lantern, trimmed and oiled and unlit, and it has plainly been unlit on purpose, the way a chair is left empty on purpose. \"You are home before the kettle,\" Wren says, \"which is showing off.\" Then she sees the letter in your hand — your handwriting, which is worse than hers, and which she knows better than her own anyway — and her whole face changes. \"Oh,\" she says. \"Oh, Bellkeeper. All this way, my letters waited in mailboxes for you. Sit down. Read me yours. No — give it here. I want to hear it in my own voice, so I know it is really in the world.\" Your Chorling settles on the crossing rail, free to leave, choosing not to, and the first lantern burns gold against the dawn."
const LETTER_OPEN := "Wren reads aloud, slowly, the way you read a road you intend to walk again. \"Wren. You told me roads do not stay open by themselves, so here is my report: this one was kept open. The Rain Bell rang and the fields drank. The garden wall opened — not broken, Wren, opened, the way a door opens when somebody on the inside finally trusts the weather. A perfect garden can be a gentle cage, and ours is a garden again, because now anyone may leave it and anyone may come back, and mostly they come back for supper. The Chorlings were never ours and never will be; they walk beside us because the road is interesting and the Dewberries are shared, and that is the whole arrangement and it is enough. I rested at inns. I let people feed me. I lit the mailbox lanterns wherever I found them. That was the whole job. You were right about that too, and I have written it down so you cannot pretend I never said it.\""
const BRIDGE_LINE := " She pauses there, and reads the next line twice. \"And the bridge held. People who came to stop us stayed to hold the rope instead, and the road east is open because rivals decided, at the last moment, to be neighbours.\" Wren looks up at that, over the letter, toward the east road and the brightening sky. \"Neighbours,\" she repeats, tasting it. \"Well. That is the best news a road can carry.\""
const LETTER_CLOSE := " \"I do not know everything the road showed me, and some of it I cannot explain yet. Especially that part, when I see you. But I know the way home now, and I know it is a way, not a wall: it goes both directions, and I will walk it both ways for as long as it lets me. Put the kettle on. I am nearly there. — your Bellkeeper.\" Wren folds the letter once, precisely, and puts it in her pocket, over her heart, like a route map. Then she takes down the second lantern, and strikes the match herself, and lights it beside the first, so the mended crossing carries two lights into the dawn: one for whoever is coming home late, and one for whoever is setting out early, and both of them lit on purpose. \"There,\" she says. \"Now the road knows both directions.\" The sun comes up over Chimecross, over the open garden and the wet fields and the whole listening Tree, and the kettle is on, and the road is still there tomorrow, and so — this is the whole of it, and it is enough — so are you. Go where you like, Bellkeeper. Home will keep the lanterns lit."
const AGAIN := "Both lanterns burn at the mended crossing, first and second, and Wren will read your letter again if you so much as glance at her pocket. \"'I lit the mailbox lanterns wherever I found them,'\" she quotes, shameless. \"My favourite part. The kettle is on, the garden gate is open, and the road goes both ways. Walk it whichever way you like today, Bellkeeper. We will keep the lights on.\""

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func bridge_held(flags: Dictionary) -> bool:
	return BRIDGE in flags.get("chests", [])

static func letter(flags: Dictionary) -> String:
	var text := LETTER_OPEN
	if bridge_held(flags):
		text += BRIDGE_LINE
	return text + LETTER_CLOSE

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Second Lantern", "Carry your letter home to Elder Wren at the mended crossing in Chimecross.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Wren reads your letter" if _shown else "[E]  A letter for Wren"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Both lanterns lit"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Elder Wren, at the Crossing", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Second Lantern", letter(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Elder Wren, at the Crossing", AGAIN)
		return true
	return false
