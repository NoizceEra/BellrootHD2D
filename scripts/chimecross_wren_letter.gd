extends RefCounted
## Chapter V, the letter beat (backlog #44, bible V-06): Wren
## reads the hero's letter at the mended crossing and lights a
## second lantern. The word sent back from the Plains — Sedge
## alive, his lantern lit; Rowan walking the
## road as guard — travelled home faster than the hero did, by
## rat post and Chorling relay, and Wren has kept it unopened
## for the crossing, because some letters are read where the
## road can hear them. Gated on Rowan's goodbye-and-hello (#43).
## The reunion is the validated campaign ending, not a reward for this
## optional scene. New connective dialogue is PROPOSED (owner decision
## 2026-12-20 and letter format decision 2026-12-22).
## Own state only in flags.chests. Prompt-only, precedent
## #27-#43. No mystery answered; ends on a light.
const Plains := preload("res://scripts/underroot/great_plains_story.gd")
const Completion := preload("res://scripts/underroot/campaign_completion.gd")
const DONE := "chimecross_wren_letter_seen"
const GATE := "plains_rowan_companion_seen"
## East of Elder Wren (2.8,0,-1.4, talk radius 2.2) at the
## mended crossing rail: 4.7 m from Wren and 6.3 m from Mina
## the lantern-keeper (3.0,0,1.4), so no prompt radius overlaps
## another; checked after the Rowan prompt in game.gd.
const AT := Vector3(7.0, 0, -3.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing the letter read is a moment, not save state.
static var _shown := false

const INTRO := "Elder Wren is standing at the mended crossing with a letter in both hands, unopened, which tells you before anything else that she has been saving it. The crossing lantern burns beside her though the sky is bright — Mina's doing, or the village's; Chimecross lights it now the way other villages lock a gate. \"Your letter arrived before you did,\" Wren says. \"Rat post to Lebellia, owl relay to the boughs, and the last mile by Chorling, who charged one dewberry and considered it a bargain. I have kept it shut.\" She looks at the crossing, at the mended rail, at the road running out of the village the way it always has and somehow no longer does. \"Some letters are read at a table. This one is read where the road can hear it. Stand with me, Bellkeeper.\" Your Chorling, who may or may not have carried the last mile and is saying nothing, settles on the rail between the two of you, exactly where a witness belongs."
## Keep the report first-person, short, and tied to existing earned records.
## Legacy Rowan-complete saves may not carry every optional predecessor key.
## Only an actual validated route earns the completed-survey line.
static func letter_words(flags: Dictionary) -> String:
	var chests: Variant = flags.get("chests", [])
	var keys: Array = chests if chests is Array else []
	var lines: Array[String] = []
	if Plains.first_contact(flags) or GATE in keys:
		lines.append("I met Rowan beyond the Tree.")
	if "plains_waystation_lantern_seen" in keys or GATE in keys:
		lines.append("I found Sedge's lantern still lit at the eastern waystation. His note said: Out, not down.")
	if GATE in keys:
		lines.append("I heard Rowan hand the watch to the next keeper.")
	if Completion.complete(flags):
		lines.append("I helped the watch join the western and eastern roads.")
	lines.append("Keep a light for the next traveller.")
	return "\n".join(lines)

static func main_text(flags: Dictionary) -> String:
	return "Wren breaks the seal with her thumbnail and reads your own words back to you.\n\n\"" + letter_words(flags) + "\"\n\nShe reads the line about Sedge twice, the second time slower. \"Out, not down,\" she says. \"He always did walk like a sentence that refused to end.\" Wren takes a second lantern from the crossing post, fills it, and lights it with her own hands. Two lights now: one for the road home and one for the road out. \"There. A lamp is a promise, not a summons. Whoever walks this road will know we kept it.\" She puts the letter in her pocket, over her heart, like a thing filed under beginnings. \"Now, tell me about the milestone bell. Flat in the morning, true by noon. Somebody should finally believe him.\""

const AGAIN := "Two lanterns burn at the mended crossing now, one for the road home and one for the road out, lit though the sky is bright. Wren passes this way every morning and checks both, the way she checks everything she loves: briefly, precisely, and without making a ceremony of it, which is its own ceremony. \"Out, not down,\" she says, if you are standing there. \"East is a direction, Bellkeeper. Not an ending.\" Your Chorling circles the rail once, slowly, and small lights answer in the grass, hurrying home through the green."
static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Letter Home", "Word travels faster than you do. Elder Wren is waiting at the mended crossing in Chimecross.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Hear the letter read" if _shown else "[E]  Wren has kept it unopened"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Two lanterns"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Elder Wren", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Second Lantern", main_text(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Elder Wren", AGAIN)
		return true
	return false
