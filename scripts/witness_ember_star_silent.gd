extends RefCounted
## Chapter II witness-region speaking scenes, second set (story bible
## CHAPTERS II-08..10, backlog #24): Emberdeep (Cinder + Ashen, craft that
## survived a forgotten drought), Starfall Heights (Lyra + Fen, objects no
## known maker made — origin never answered), Silent Root (Nima + Kell, a
## bell that may move without sound — no sound claim settled). Each pair
## speaks to each other, two honest records, neither settled. Scenes sit at
## the witness props placed by foundry #74. Optional beats: no gate, no
## reward, any order, every scene ends on a light. State only in
## flags.chests string keys.
const EMBER := "witness_emberdeep_spoken"
const STAR := "witness_starfall_spoken"
const SILENT := "witness_silent_root_spoken"
## Emberdeep craft yard: forge-heart (186,0,14), bellows bench (191,0,17.5).
const EMBER_AT := Vector3(188.5, 0, 16)
## Starfall: fallen shard (250,0,-15), telescope (244,0,-24).
const STAR_AT := Vector3(247, 0, -19.5)
## Silent Root clearing: hushed bell (248,0,14), listening bench (252.5,0,17.5).
const SILENT_AT := Vector3(250.5, 0, 16.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

const EMBER_LINE := "Cinder is banking the forge-heart for the night shift, and Ashen is reading the old iron the way other people read letters. \"This hinge was mended during the dry years,\" Ashen says. \"You can tell. The mend is better than the hinge.\" \"Everyone says that,\" says Cinder. \"Nobody can say whose hands. The kiln book has a page for every firing and a blank where the names should be.\" Ashen turns the hinge over. \"Maker's stamp, or a salvage tally. I've argued both sides before breakfast.\" \"Then write both,\" says Cinder, and sets a basket of embers by the bench where the next shift will find it warm. \"The craft survived. That's the part we can hand on lit.\""
const EMBER_AGAIN := "The forge-heart ticks as it cools, banked and patient, and the basket of embers waits by the bench for hands whose names the kiln book will hold this time."
const STAR_LINE := "Lyra has the telescope trained on nothing at all, which she insists is the honest setting, and Fen is ruling a fresh chart with a very wide margin. \"The shard in the hollow,\" Fen says. \"No tool marks. I've checked with three lenses and one borrowed opinion.\" \"And the light I saw bend behind the ridge,\" says Lyra, \"had an angle and no source I could swear to. Record the angle. Leave the rest of the page for weather.\" Fen writes, in his smallest hand: SEEN FROM HERE. MAKER NOT SEEN. \"Room for a cloud,\" he says, satisfied, and hangs the chart lantern where its light falls on the margin, not the middle."
const STAR_AGAIN := "The chart still hangs by the telescope, its wide margin lit: SEEN FROM HERE. MAKER NOT SEEN. Above the hollow the sky is doing nothing at all, beautifully."
const SILENT_LINE := "Nima and Kell are sitting on the listening bench the way they clearly sit every evening, one with her eyes closed, one with two instruments and a thermos. \"It moved,\" Nima says, as the moss-muffled bell sways in its root arch. \"And I heard nothing. I am not saying nothing happened.\" \"One needle trembled,\" says Kell. \"The other minded its own business. Neither of them gets a vote on what it means.\" They sit a while longer, companionably unconvinced by each other, and then Nima lights the bench lantern — not to see the bell by, she says, but so the path home is easy to find in the hush."
const SILENT_AGAIN := "The bell sways a little in its moss, or the roots do. The bench lantern is lit for the path home, and the hush keeps its own counsel."

static func ember_done(flags: Dictionary) -> bool:
	return EMBER in flags.get("chests", [])

static func star_done(flags: Dictionary) -> bool:
	return STAR in flags.get("chests", [])

static func silent_done(flags: Dictionary) -> bool:
	return SILENT in flags.get("chests", [])

static func heard_count(flags: Dictionary) -> int:
	return int(ember_done(flags)) + int(star_done(flags)) + int(silent_done(flags))

static func stage(flags: Dictionary) -> String:
	match heard_count(flags):
		3: return "all_heard"
		0: return "unheard"
		_: return "partly_heard"

## Optional witness beats carry no quest objective: they never outrank the
## main road. Kept for symmetry with the other story bundles.
static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not ember_done(game.flags):
		if _near(game, EMBER_AT, RADIUS):
			return "[E]  Cinder and Ashen at the forge-heart"
	elif _near(game, EMBER_AT, AGAIN_RADIUS):
		return "[E]  Banked and patient"
	if not star_done(game.flags):
		if _near(game, STAR_AT, RADIUS):
			return "[E]  Lyra and Fen by the fallen shard"
	elif _near(game, STAR_AT, AGAIN_RADIUS):
		return "[E]  Seen from here"
	if not silent_done(game.flags):
		if _near(game, SILENT_AT, RADIUS):
			return "[E]  Nima and Kell on the listening bench"
	elif _near(game, SILENT_AT, AGAIN_RADIUS):
		return "[E]  The hush keeps its counsel"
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

static func _scene(game: Node, at: Vector3, key: String, title: String, line: String, again: String) -> bool:
	if not key in game.flags.chests and _near(game, at, RADIUS):
		if _commit(game, key, "The %s witness scene could not be saved. Please try again." % title):
			game.sfx.play("quest")
			game.hud.show_dialog(title + " Witnesses", line)
		return true
	if key in game.flags.chests and _near(game, at, AGAIN_RADIUS):
		game.hud.show_dialog(title + " Witnesses", again)
		return true
	return false

static func interact(game: Node) -> bool:
	if _scene(game, EMBER_AT, EMBER, "Emberdeep", EMBER_LINE, EMBER_AGAIN):
		return true
	if _scene(game, STAR_AT, STAR, "Starfall Heights", STAR_LINE, STAR_AGAIN):
		return true
	if _scene(game, SILENT_AT, SILENT, "Silent Root", SILENT_LINE, SILENT_AGAIN):
		return true
	return false
