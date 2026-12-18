extends RefCounted
## Chapter II hook (story bible CHAPTERS II-11, backlog #25): two travellers
## at the Reedgate landing remember a lantern frog heading down — the first
## soft Sedge-shaped clue of Chapter II (CLUE_LEDGER: Sedge ~ in II). Nobody
## names the frog, nobody explains the lantern, and the travellers disagree
## kindly about the year. Optional beat after the kettle welcome: no gate,
## no reward, no objective, ends on a light. State only in flags.chests.
const HEARD := "lantern_frog_travellers_heard"
const KETTLE := "willowmere_kettle_wait"
## East of the Reedgate landing (-100,0,-60), clear of the kettle mat
## (-103.6,0,-62.4) and the return-ferry prompt zone.
const AT := Vector3(-95.5, 0, -57.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

const LINE := "Two travellers are sharing the landing bench and one pair of dry socks between them, arguing the way old friends argue — to keep the story warm. \"I'm telling you, it was a frog,\" says the one with the socks. \"A frog with a lantern, heading down the lower road like it had an appointment.\" \"It was a lantern,\" says the other, \"and something frog-shaped was kind enough to carry it. There's a difference, and the difference is the whole story.\" They both look at you, delighted to have a witness. \"Years ago,\" says the first. \"Last spring,\" says the second, at the same time. \"Either way,\" they agree, \"it went down, not out. Frogs around here are particular about that.\" The sockless one lights the bench lantern and hangs it where the lower road can see it. \"In case it's coming back up,\" she says. \"Or in case somebody else is heading down.\""
const AGAIN := "The bench lantern still hangs where the lower road can see it. The travellers have moved on, or are only out of sight — with a story like theirs, the difference is the whole story."

static func heard(flags: Dictionary) -> bool:
	return HEARD in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return KETTLE in flags.get("chests", [])

static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not heard(game.flags):
		if _near(game, RADIUS):
			return "[E]  Two travellers on the landing bench"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Down, not out"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not heard(game.flags) and _near(game, RADIUS):
		game.flags.chests.append(HEARD)
		if game.save_game():
			game.sfx.play("quest")
			game.hud.show_dialog("Two Travellers", LINE)
		else:
			game.flags.chests.erase(HEARD)
			game._deny("The travellers' story could not be saved. Please try again.")
		return true
	if heard(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Two Travellers", AGAIN)
		return true
	return false
