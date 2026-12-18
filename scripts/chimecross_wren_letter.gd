extends RefCounted
## Chapter V, the letter beat (backlog #44, bible V-06): Wren
## reads the hero's letter at the mended crossing and lights a
## second lantern. The word sent back from the Plains — Sedge
## alive, his lantern lit, gone further east; Rowan walking the
## road as guard — travelled home faster than the hero did, by
## rat post and Chorling relay, and Wren has kept it unopened
## for the crossing, because some letters are read where the
## road can hear them. Gated on Rowan's goodbye-and-hello (#43).
## Own state only in flags.chests. Prompt-only, precedent
## #27-#43. No mystery answered; ends on a light.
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

const INTRO := "Elder Wren is standing at the mended crossing with a letter in both hands, unopened, which tells you before anything else that she has been saving it. The crossing lantern burns beside her though the sky is bright — Mina's doing, or the village's; Chimecross lights it now the way other villages lock a gate. \"Your letter arrived three days before you did,\" Wren says. \"Rat post to Lebellia, owl relay to the boughs, and the last mile by Chorling, who charged one dewberry and considered it a bargain. I have kept it shut.\" She looks at the crossing, at the mended rail, at the road running out of the village the way it always has and somehow no longer does. \"Some letters are read at a table. This one is read where the road can hear it. Stand with me, Bellkeeper.\" Your Chorling, who may or may not have carried the last mile and is saying nothing, settles on the rail between the two of you, exactly where a witness belongs."
const MAIN := "Wren breaks the seal with her thumbnail, precisely, the way she does everything, and reads your own words back to you in her own voice, which makes them sound braver than you remember writing them. The open sky. The watch posts answering one another again. Rowan, who said goodbye and hello in the same breath and walks the road now as its guard. And then the part she has clearly been waiting three days to reach, and reads twice, the second time slower: Sedge is alive. His lantern is still lit at the eastern waystation, half-full and tended, his note pinned under a stone against the wind. He went out, not down. He has gone further east, and the road east is watched, and lit, and promised. Wren folds the letter along its creases — exactly along them — and is quiet for a moment, and the quiet is not grief, which is how you know the letter did its work. \"Out, not down,\" she says. \"He always did walk like a sentence that refused to end.\" Then she takes a second lantern from the crossing post, where it has hung unlit longer than anyone in Chimecross will admit, and fills it, and trims it, and lights it with her own hands, and hangs it beside the first. Two lights at the mended crossing now, one for the road home and one for the road out, and neither one apologising for the other. \"There,\" Wren says. \"If he ever walks back, he will not have to guess which village kept the light. And if he doesn't — \" she looks east, where the road goes, where your Chorling is already looking, small lights stirring in the grass beyond the rail, \" — then it burns for whoever is still out there, being listened for. Kindly. From far away.\" She puts the letter in her pocket, over her heart, like a thing filed under beginnings. \"Now,\" she says, precise and affectionate and entirely herself, \"tell me about the milestone bell. Flat in the morning, true by noon. Somebody should finally believe him.\""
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
			game.hud.show_dialog("The Second Lantern", MAIN)
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Elder Wren", AGAIN)
		return true
	return false
