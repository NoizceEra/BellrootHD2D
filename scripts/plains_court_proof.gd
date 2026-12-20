extends RefCounted
## Chapter V, Court of Listeners proof (backlog #42): Rowan the
## fox scout, Sedge's apprentice and Court-friendly, shows the
## hero a sender-less letter that reached the Outer Watch with a
## ring-of-small-ears seal — the same seal as Fogwood, Cloudgrove
## and the rat post — addressed to the fox who rang the watch
## bell twice after dark, and heard it ring back. The proof is
## of listening, not identity: the Court's road reaches beyond
## the Tree and somebody heard; who sends, and who listens,
## stay unanswered and unshown. Rowan is no villain: he carries sealed letters
## unopened because the road asks it, and says so plainly.
## Gated on Sedge's waystation lantern (#40). Own state only in
## flags.chests. Prompt-only, precedent #27-#40.
const DONE := "plains_court_proof_seen"
const GATE := "plains_waystation_lantern_seen"
## Great Plains CENTER (1300,0,400); Rowan site local (-14,0,6).
## Offset southeast of Rowan so the fox_scout site radius (1.8)
## never swallows this prompt, clear of the road and camp.
const AT := Vector3(1290, 0, 410)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing Rowan out is a moment, not save state.
static var _shown := false

const INTRO := "Rowan is waiting where the Outer Watch road bends, satchel open, a letter in his paws that he is holding the way you hold something that has already decided to be important. \"Bellkeeper,\" he says. \"You read Sedge's note. Good. Then you should see this before the road tells you some other way.\" The letter has no sender. It has a seal: a ring of small ears, pressed in pale wax, every ear turned the same way, listening. You have seen that seal in Fogwood fog, in a Cloudgrove archive, in a rat-post tray under Lebellia. Now it is here, beyond the Tree, under open sky, in a fox scout's honest paws. Your Chorling goes very quiet, the way Hushcap goes quiet, and the windgrass bends all one way, like a held breath."
const PROOF := "\"I carry them sometimes,\" Rowan says, before you can ask, because scouts answer the question behind the question. \"Sealed. Unopened. That's the whole of my part and I keep it whole. Somebody leaves one at a watch post, somebody else collects it at another, and the road between is mine to keep safe. Sedge knew. Sedge said a road is a promise and a sealed letter is a promise with the words left out, and you keep both the same way: by not breaking them to see if they were worth keeping.\" He turns the letter over once. No sender. But on the front, in a careful hand that is nobody's he knows: \"For the fox who rang twice.\" Rowan's ears go flat, then up. \"Last night, past the end of the watch, I rang the post bell twice — my own call, two notes, the one Sedge taught me and nobody out here uses. The road was empty. The sky was empty. And from somewhere past the windgrass, clear as a spoon on a cup, a bell rang back. Twice. Same two notes, same pause between, like whoever rang it had been listening long enough to learn my handwriting. This morning the letter was on the post rail, seal still cool from the night air. I did not see a soul come or go, Bellkeeper, and I am a scout: seeing souls come and go is most of the job.\" \"The Court of Listeners,\" he says, naming it the way you name weather. \"That's what the owls call them, when they call them anything — they talk of a Bench, and one chair at it that nobody sits in, or nobody they've seen. I don't know who sends. I don't know who listens. I only know I rang, and something rang back, and by morning there was a letter with my ringing written on it. That is proof somebody heard me. It is not proof of anything else, and I won't pretend it is. I know the seal, and I know the road it travelled to reach a fox who'd never seen the inside of your Tree — so whatever they are, Bellkeeper, they were never only yours.\" He puts the letter back in the satchel, unopened, and lights the watch lantern though the sky is still bright, because some lights are not for seeing by. They are for being seen by, kindly, from far away."
const AGAIN := "Rowan tips his cap as you pass the bend. \"Road's quiet,\" he says. \"Sealed things travelling, lanterns lit, nobody's promise broken today.\" The watch lantern burns in the bright sky, and the ring of small ears keeps its counsel, and the windgrass bends east, toward Sedge, toward the waystation, toward whoever is listening."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["A Ring of Small Ears", "Rowan is waiting at the Outer Watch bend with a sender-less letter.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Hear Rowan out" if _shown else "[E]  Rowan's letter"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Road's quiet"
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
			game.hud.show_dialog("The Court of Listeners", PROOF)
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Rowan, Road Scout", AGAIN)
		return true
	return false
