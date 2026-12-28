extends RefCounted
## Chapter V, companion beat (backlog #43): Rowan says goodbye
## and hello. Having shown the hero the Court's proof (#42), the
## fox scout formally leaves the Outer Watch post — the bell
## handed to the next watcher, the lantern left lit — and joins
## the hero's road as companion-to-be, for his own reason: Sedge
## taught him a road is a promise, and he means to walk one to
## its end, eastward, guarding the Bellkeeper toward Sedge.
## Person first, never a unit: this beat is the story; the
## mechanical recruitment it promised now lives in data.gd
## COMPANIONS (Rowan waits east of this site once DONE is set,
## one party-of-two slot, swaps with Orra/Rook).
## Gated on the Court proof. Own state only in flags.chests.
## Prompt-only, precedent #27-#42. No mystery answered.
const Completion := preload("res://scripts/underroot/campaign_completion.gd")
const DONE := "plains_rowan_companion_seen"
const GATE := "plains_court_proof_seen"
## East of the watch post where the road bends away: 7.8 m from
## the Court proof site (1290,0,410, radius 2.2 / again 1.1) and
## 13.5 m from the fox_scout site (1286,0,406, radius 1.8), so
## no prompt radius overlaps another; checked after the Court
## prompt in game.gd, so its again-variant is never shadowed.
const AT := Vector3(1296, 0, 415)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing Rowan out is a moment, not save state.
static var _shown := false

const INTRO := "Rowan is standing east of the Outer Watch post with his pack already on, which is how you know before he says a word. The post bell hangs quiet. The watch lantern burns though the sky is bright, the way he left it after the letter. A younger fox — all elbows and earnestness — is trying very hard to look like a watcher and mostly looking like somebody's little brother. \"Bellkeeper,\" Rowan says. \"Walk with me a moment. There's a thing I have to say twice, once in each direction, and I'd rather say it where the road can hear both.\" Your Chorling, who has opinions about everyone, climbs down and inspects Rowan's boots with the solemnity of a magistrate, then climbs back up and settles, which in Chorling is a verdict."
const MAIN := "\"Goodbye first,\" Rowan says, and turns to the post, and does it properly, the way Sedge taught him everything: out loud, and to the thing itself. \"Goodbye, post. Goodbye, rail and kettle and the third stair that complains. Goodbye, road I walked in circles so other people's roads could be straight. You kept me honest. Keep the next one honest too.\" He unhooks the post bell's rope and puts it in the young fox's paws, and closes the paws around it gently, the way you hand someone a bird. \"Two rings after dark if the road feels wrong,\" he says. \"One if it's only weather. And if something rings back — \" he glances at you, just once, \" — you light the lantern and you write it down and you don't go looking. Somebody's listening kindly. Let them.\" The young fox nods so hard his cap slips. Rowan straightens it for him without comment, which tells you everything about the kind of scout he is. Then he turns east, to you, and the goodbye becomes the other thing. \"Hello,\" he says, and grins, and is suddenly not a post or a watch or a pair of ears on a road, just a fox with a pack and a reason. \"Hello, Bellkeeper. I'm Rowan. Sedge's apprentice, though he'd box my ears for saying it like a title. Here's my reason, and it's mine, not the Court's and not the road's: Sedge taught me a road is a promise. I've kept other people's promises half my life — sealed letters, safe crossings, bells rung on time. I want to walk one promise to its end and see what's there. His goes east. Yours goes east. So I'll guard your road eastward, toward Sedge, toward whatever's listening, and when we find him I intend to ask him why he never once said the road would ask this much.\" He says it lightly, and means every word of it, which is the whole of Rowan. Your Chorling chirps once, approving, and Rowan bows to the Chorling first — scouts know who actually decides — and then to you. \"Party of two, then,\" he says. \"Plus management.\" And he takes the lantern down from the post rail — not the watch lantern, that stays lit for the next watcher, burning in the bright sky — but his own road lantern, and lights it, and holds it up so the light falls on the road ahead of all three of you. \"For being seen by,\" he says. \"Kindly. From far away. Now — east.\""
const AGAIN := "Rowan walks a half-step behind and to the windward side, the way scouts do, road lantern lit though the sky is bright. \"Post's in good paws,\" he says. \"Road's ours now. East, Bellkeeper — Sedge is somewhere on it, and so is whoever's listening, and I mean to meet both standing up.\" Your Chorling rides tall, management satisfied, and the light goes ahead of you down the windgrass road."

## Replaying an unseen optional companion beat on a completed legacy save
## must not undo the reunion described by the ending.
static func main_text(flags: Dictionary) -> String:
	if not Completion.complete(flags):
		return MAIN
	return MAIN.replace("His goes east. Yours goes east.", "His road brought him home. Yours goes east.").replace("toward Sedge, toward whatever's listening, and when we find him I intend to ask him", "toward whatever's listening, and next time we see Sedge I intend to ask him")

static func again_text(flags: Dictionary) -> String:
	if not Completion.complete(flags):
		return AGAIN
	return AGAIN.replace("Sedge is somewhere on it, and so is whoever's listening, and I mean to meet both standing up.", "Sedge knows his way home now. Whoever's listening is still out there, and I mean to meet them standing up.")

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["Goodbye and Hello", "Rowan is packed and waiting east of the Outer Watch post.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Hear Rowan out" if _shown else "[E]  Rowan's pack is on"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  East, then"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Rowan, Road Scout", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Goodbye and Hello", main_text(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Rowan, Road Scout", again_text(game.flags))
		return true
	return false
