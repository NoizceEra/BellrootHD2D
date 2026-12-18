extends RefCounted
## Chapter I beat I-09 coda (story bible SCRIPT_PROLOGUE_CH1): after the
## M24 lantern crossing is braced, Mina has trained a successor to tend
## the lamps, and the old resonance mark on the bell frame is
## acknowledged, never explained. State lives only in a flags.chests
## string key, so existing saves load unchanged. Before the crossing is
## complete there is no prompt at all, so Mina's normal talk and her M24
## quests are never shadowed; after the moment, the reread prompt only
## appears right at her lamps, leaving her ordinary talk at the usual
## distance. No reward, no gate, no mystery answered. It ends on a light.
const M24 := preload("res://scripts/m24_finale.gd")
const SEEN := "mina_resonance_mark"
## Mina's home spot from items.gd NPCS "lantern-keeper"; she walks a
## short lamp round around it (town.gd WALKS).
const MINA_AT := Vector3(3.0, 0, 1.4)
const RADIUS := 2.3
## Reread radius: closer than town talk reach, so stepping up to the
## lamps rereads the moment and standing back talks to Mina as usual.
const AGAIN_RADIUS := 1.1

const AFTER_LINE := "Mina is trimming the crossing lanterns one by one, though the road is safe now and dusk is hours off. \"Habit,\" she says, not sorry at all. \"I've trained Pip's cousin to tend the lamps. Next time you're away, nobody has to wait for a hero.\" She nods up at the bell frame, where the old resonance mark sits in the wood like a word in a language nobody here speaks. \"Wren looks at that mark sometimes. I don't ask. Some things you just keep lit around.\" Then she strikes the match anyway, early, and the first lantern comes up gold against the afternoon. \"There,\" Mina says. \"Now the road home is lit, whoever is walking it.\""
const AGAIN_LINE := "Mina's lanterns are lit early again, every one trimmed and steady, and Pip's cousin is learning the order of them by heart. The old mark on the bell frame keeps its own counsel. Mina just keeps the light around it, and the crossing glows like it is expecting somebody beloved."

static func stage(flags: Dictionary) -> String:
	if SEEN in flags.get("chests", []):
		return "again"
	if M24.complete(flags):
		return "waiting"
	return "before"

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(MINA_AT) <= radius

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"waiting":
			if _near(game, RADIUS):
				return "[E]  Mina, after the crossing"
		"again":
			if _near(game, AGAIN_RADIUS):
				return "[E]  Mina's lanterns"
	return ""

static func _commit(game: Node) -> bool:
	if SEEN in game.flags.chests:
		return true
	game.flags.chests.append(SEEN)
	if game.save_game():
		return true
	game.flags.chests.erase(SEEN)
	game._deny("Mina's lanterns could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"waiting":
			if _near(game, RADIUS):
				if _commit(game):
					game.sfx.play("quest")
					game.hud.show_dialog("Mina, Lantern Keeper", AFTER_LINE)
				return true
		"again":
			if _near(game, AGAIN_RADIUS):
				game.hud.show_dialog("Mina, Lantern Keeper", AGAIN_LINE)
				return true
	return false
