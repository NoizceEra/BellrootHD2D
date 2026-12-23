extends RefCounted
## Main-quest legwork for Chapters III to V (docs/story/PACING.md): road
## notices and post rounds in Lebellia, the old survey, the refuge lamps and
## two voices under the roots, and the watch relay on the plains. Cozy: nothing fails or times out.
## State is flags.chests string keys only. A save that is already past the
## beat that follows an activity is never asked to do it.
## The three "accounts" (record, names, posts) ask three people who disagree
## and then let the player choose what gets written down. No choice is right;
## each is stored as <done key>_<choice> and echoed later.
## All names and lines here are PROPOSED for owner review.
const RADIUS := 1.8

const COUNTS := "lebellia_road_counts"
const ROUNDS := "lebellia_post_rounds"
const SURVEY := "lebellia_survey_walked"
const LAMPS := "underroot_three_lamps"
const VOICES := "underroot_two_voices"
const RELAY := "plains_watch_relay"
const RECORD := "lebellia_record_filed"
const NAMES := "underroot_hum_named"
const POSTS := "plains_posts_compared"
const Routes := preload("res://scripts/underroot/routes.gd")
const Windgrass := preload("res://scripts/underroot/windgrass_story.gd")

## "ordered" spots open one at a time; the others are taken in any order.
const ACTIVITIES := {
	"counts": {"done": COUNTS, "ordered": false, "title": "Three road notices", "spots": [
		{"at": Vector3(466, 0, 18), "prompt": "[E]  Read the east road notice", "speaker": "East road notice", "line": "Carts waved through: forty. Carts turned back: six. Under it, in another hand: \"Turned back to where? Nobody wrote that down.\""},
		{"at": Vector3(432, 0, 50), "prompt": "[E]  Read the south gate notice", "speaker": "South gate notice", "line": "The gate-keeper keeps their own count, a bead for each traveller. \"Open roads, more beads,\" reads the card. \"More beads, later supper. I am not against it. I am hungry.\""},
		{"at": Vector3(372, 0, 22), "prompt": "[E]  Read the west road notice", "speaker": "West road notice", "line": "Most of this board is one long list of people still waiting on the far side. Some names have been waiting long enough to be rewritten, neatly, more than once."},
	]},
	"rounds": {"done": ROUNDS, "ordered": false, "title": "Wicket's rounds", "spots": [
		{"at": Vector3(448, 0, 36), "prompt": "[E]  Leave the food-tunnel bag", "speaker": "Food tunnel", "line": "A baker's apprentice takes the bag without looking. \"Orders, orders, one birthday, orders.\" The birthday one goes in an apron pocket, to be carried up by hand."},
		{"at": Vector3(458, 0, -28), "prompt": "[E]  Leave the calendar-tunnel bag", "speaker": "Calendar tunnel", "line": "The calendar rats sort by date, and argue about which date. \"Both,\" says the eldest, stamping twice. \"A letter should arrive on whichever day you keep.\""},
		{"at": Vector3(362, 0, 46), "prompt": "[E]  Leave the night-watch bag", "speaker": "Night tunnel", "line": "The night sorter holds one envelope to their ear, then sets it on a high shelf with others like it. \"No sender,\" they say. \"We keep them dry. Somebody may want them back.\""},
	]},
	"survey": {"done": SURVEY, "ordered": true, "title": "The borrowed survey", "spots": [
		{"at": Vector3(360, 0, -12), "prompt": "[E]  Check the first survey stone", "speaker": "First survey stone", "line": "Rook's copy puts a mark here, and there it is, under moss. Beside it someone scratched an arrow, east, toward the old bridge footing."},
		{"at": Vector3(448, 0, -50), "prompt": "[E]  Check the bridge footing", "speaker": "Bridge footing", "line": "The footing is real; the bridge is not. The survey notes, very small: \"Road goes on. Ask below.\" Below is crossed out, then written again."},
		{"at": Vector3(400, 0, -44), "prompt": "[E]  Check the last survey stone", "speaker": "Last survey stone", "line": "The last stone points north and down, at Northwatch. Whoever walked this first meant someone to follow them, and left the marks low, at a small person's eye."},
	]},
	"lamps": {"done": LAMPS, "ordered": false, "title": "Three lamps", "spots": [
		{"at": Vector3(741, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Trim the refuge lamp", "speaker": "Refuge lamp", "line": "Someone left a twist of fresh wick under the lamp, and a note: \"Whoever passes. We take turns.\" You take yours."},
		{"at": Vector3(658, 0, 294), "region": "underroot_landing", "prompt": "[E]  Trim the landing lamp", "speaker": "Landing lamp", "line": "The glass is warm already. A salamander's handprint is drying on it. Somebody came by, checked, and hoped you would too."},
		{"at": Vector3(740, 0, 405), "region": "underroot_lumenwater", "prompt": "[E]  Trim the water lamp", "speaker": "Water lamp", "line": "The flame leans toward the water and stays there. On the old post, three kinds of writing give three reasons for it. None is crossed out."},
	]},
	"voices": {"done": VOICES, "ordered": false, "title": "Two voices", "spots": [
		{"at": Vector3(940, 0, 305), "region": "underroot_accord", "prompt": "[E]  Hear the one who would keep it", "speaker": "A salamander archivist", "line": "\"One careful copy,\" they say, drying their hands. \"Every extra one is one more that can be misread, loudly, by someone in a hurry. Keep it whole.\""},
		{"at": Vector3(841, 0, 294), "region": "underroot_hushbell", "prompt": "[E]  Hear the one who would share it", "speaker": "A rat runner", "line": "\"We had one careful copy before,\" says the runner. \"Ask me where it is. No, really, ask, because I would love to know.\""},
	]},
	"relay": {"done": RELAY, "ordered": true, "title": "The watch relay", "spots": [
		{"at": Vector3(1420, 0, 388), "prompt": "[E]  Light the first relay post", "speaker": "First relay post", "line": "Rowan's note on the post: \"Light it and wait until the next one can see you.\" You wait. Far off, something answers with a glint."},
		{"at": Vector3(1450, 0, 414), "prompt": "[E]  Light the second relay post", "speaker": "Second relay post", "line": "The second lamp catches. A fox on the far rise lifts a hand without turning round, as if they have done this for years."},
		{"at": Vector3(1468, 0, 386), "prompt": "[E]  Light the last relay post", "speaker": "Last relay post", "line": "Three lights in a line. \"They'll see that from the bridge,\" says the note, and under it, smaller: \"Someone will.\""},
	]},
	"record": {"done": RECORD, "ordered": false, "title": "Two copies of one night", "ask": "Luma's ledger has one night written two ways. Ask the baker, the sweeper and the night clerk", "decide": "Choose how the night is filed: both accounts, or an honest blank", "spots": [
		{"at": Vector3(452, 0, 22), "prompt": "[E]  Ask the baker about that night", "speaker": "A baker", "line": "\"I was proving dough. I never heard the gate bell, so I'd say it stayed open.\" The baker thinks. \"I also had flour in my ears. Put that in, if you're putting things in.\""},
		{"at": Vector3(424, 0, 44), "prompt": "[E]  Ask the sweeper about that night", "speaker": "A gate sweeper", "line": "\"Shut. I swept right up to it and bumped my broom.\" A pause. \"Unless that was the night before. They stack up, nights. Nobody tells you which one you're in.\""},
		{"at": Vector3(436, 0, -24), "prompt": "[E]  Ask the night clerk about that night", "speaker": "A night clerk", "line": "\"I wrote both. Two tired people, each very sure.\" The clerk rubs an inky thumb. \"I meant to come back and pick one. Then it was morning, and it has been morning ever since.\""},
	], "choices": [
		{"id": "both", "at": Vector3(420, 0, 30), "prompt": "[E]  File both accounts, side by side", "speaker": "The ledger shelf", "line": "You copy both, the same size, with the names under them. Luma reads it over your shoulder. \"Now whoever comes after can be puzzled properly,\" Luma says, pleased."},
		{"id": "blank", "at": Vector3(426, 0, 30), "prompt": "[E]  File a blank line that says why", "speaker": "The ledger shelf", "line": "You rule one clean line and write under it: WE DO NOT KNOW YET. Luma blots it carefully. \"A blank that admits it,\" Luma says. \"I have seen much worse from people who were sure.\""},
	]},
	"names": {"done": NAMES, "ordered": false, "title": "The hum behind the grille", "ask": "The nursery wants one entry for the hum behind the grille. Ask a grandmother, a pipe-fitter and an apprentice", "decide": "Choose what the nursery book calls it", "spots": [
		{"at": Vector3(752, 0, 306), "region": "underroot_refuge", "prompt": "[E]  Ask the grandmother about the hum", "speaker": "A salamander grandmother", "line": "\"It was there when I was small. Or I started hearing it when I was small. Those are two different stories and I only have the one head.\""},
		{"at": Vector3(755, 0, 395), "region": "underroot_lumenwater", "prompt": "[E]  Ask the pipe-fitter about the hum", "speaker": "A rat pipe-fitter", "line": "\"Water in a long pipe. I can show you the pipe.\" The fitter taps it, frowns, taps again. \"Most of the time it's the pipe.\""},
		{"at": Vector3(952, 0, 294), "region": "underroot_accord", "prompt": "[E]  Ask the apprentice about the hum", "speaker": "A young apprentice", "line": "\"If you hum back it changes.\" The apprentice hums. Everyone waits. \"Well, it did yesterday. You can't just expect it of things.\""},
	], "choices": [
		{"id": "song", "at": Vector3(746, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Write it down as \"the pipe song\"", "speaker": "The nursery book", "line": "THE PIPE SONG, you write, and the grandmother adds a little drawing of a pipe with its mouth open. The fitter signs under it. The apprentice hums at the page."},
		{"id": "unnamed", "at": Vector3(754, 0, 297), "region": "underroot_refuge", "prompt": "[E]  Leave it unnamed, with all three accounts", "speaker": "The nursery book", "line": "You write three short accounts and no title. \"It can tell us what it's called when it likes,\" says the grandmother, and leaves the top line wide."},
	]},
	"posts": {"done": POSTS, "ordered": false, "title": "What the far posts saw", "ask": "Three watch posts saw three different answers in the dark. Ask the cook, the post keeper and the young scout", "decide": "Choose what the watch does tonight", "spots": [
		{"at": Vector3(1424, 0, 414), "prompt": "[E]  Ask the cook what they saw", "speaker": "A watch cook", "line": "\"Yellow light, low, out past the second rise. It went up and stayed up while I burned an entire pot. So, a while.\""},
		{"at": Vector3(1452, 0, 388), "prompt": "[E]  Ask the post keeper what they saw", "speaker": "An old post keeper", "line": "\"Two blinks. That is how we say hello.\" The keeper shrugs. \"It is also how a lamp says it is running out of oil. I have been fooled both ways.\""},
		{"at": Vector3(1474, 0, 412), "prompt": "[E]  Ask the young scout what they saw", "speaker": "A young scout", "line": "\"My own lamp, in somebody's window. Probably.\" The scout does not look at you. \"It was blinking when mine wasn't, though.\""},
	], "choices": [
		{"id": "reply", "at": Vector3(1440, 0, 404), "prompt": "[E]  Send a hello back tonight", "speaker": "The supper rota", "line": "REPLY TONIGHT, you chalk. Two long, one short, so nobody mistakes it for an empty lamp. The cook puts an extra bowl out, without discussing it."},
		{"id": "wait", "at": Vector3(1448, 0, 404), "prompt": "[E]  Watch one more night first", "speaker": "The supper rota", "line": "WATCH ONE MORE, you chalk. \"Good,\" says the keeper. \"Anyone friendly will still be there tomorrow. Anyone lost will be glad somebody stayed up.\""},
	]},
}

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func done(flags: Dictionary, id: String) -> bool:
	return ACTIVITIES[id].done in _chests(flags)

static func key(id: String, i: int) -> String:
	return "%s_%d" % [ACTIVITIES[id].done, i + 1]

static func count(flags: Dictionary, id: String) -> int:
	var total := 0
	for i in ACTIVITIES[id].spots.size():
		if key(id, i) in _chests(flags):
			total += 1
	return total

static func deciding(flags: Dictionary, id: String) -> bool:
	return ACTIVITIES[id].has("choices") and not done(flags, id) and count(flags, id) >= ACTIVITIES[id].spots.size()

## The choice id the player filed for an "accounts" activity, or "".
static func choice(flags: Dictionary, id: String) -> String:
	for row in ACTIVITIES[id].get("choices", []):
		if "%s_%s" % [ACTIVITIES[id].done, row.id] in _chests(flags):
			return row.id
	return ""

static func next_line(flags: Dictionary, id: String) -> String:
	var at := "(%d of %d)" % [count(flags, id), ACTIVITIES[id].spots.size()]
	if ACTIVITIES[id].has("ask"):
		return ACTIVITIES[id].decide + "." if deciding(flags, id) else "%s %s." % [ACTIVITIES[id].ask, at]
	match id:
		"counts":
			return "Before the hearing, read the notices on the east, south and west roads " + at + "."
		"rounds":
			return "Carry Wicket's bags to the food, calendar and night tunnels " + at + "."
		"survey":
			return "Walk Rook's borrowed survey, stone by stone " + at + "."
		"lamps":
			return "Before the chamber, take your turn at the refuge, landing and water lamps " + at + "."
		"voices":
			return "Before choosing, hear one who would keep it and one who would share it " + at + "."
		"relay":
			return "Light the watch relay across Windgrass Reach " + at + "."
	return ""

static func target(flags: Dictionary, id: String) -> Vector3:
	return next_spot(flags, id).at

## The activity owed right now, or "".
static func current(game: Node) -> String:
	var flags: Dictionary = game.flags
	var chain: GDScript = load("res://scripts/story_chain.gd")
	if game.vault_ready():
		var stage: int = game.vault_stage()
		if stage == 0 and not done(flags, "lamps"):
			return "lamps"
		if stage == 1 and not done(flags, "names"):
			return "names"
		if (stage == 2 or stage == 3) and not done(flags, "voices"):
			return "voices"
	if load("res://scripts/plains_bridge_defence.gd").required_now(flags) and not done(flags, "relay"):
		return "relay" if done(flags, "posts") else "posts"
	var step: String = chain.city_step(flags)
	if chain.lebellia_open(flags) and not chain.past_underroot(flags) and step in ["counts", "record", "rounds", "survey"]:
		return step
	return ""

## [activity id, spot row] in reach right now, or [].
static func _spot(game: Node) -> Array:
	if not is_instance_valid(game.player):
		return []
	var id := current(game)
	if id == "":
		return []
	for row in open_spots(game.flags, id):
		if game.player.global_position.distance_to(row.at) <= RADIUS:
			return [id, row]
	return []

## Spots that can be used now: unread ones (only the first when ordered), or
## the choices once every account has been heard.
static func open_spots(flags: Dictionary, id: String) -> Array:
	if deciding(flags, id):
		return ACTIVITIES[id].choices
	var open := []
	for i in ACTIVITIES[id].spots.size():
		if not key(id, i) in _chests(flags):
			open.append(ACTIVITIES[id].spots[i])
			if ACTIVITIES[id].ordered:
				break
	return open

static func prompt(game: Node) -> String:
	var spot := _spot(game)
	return "" if spot.is_empty() else str(spot[1].prompt)

static func interact(game: Node) -> bool:
	var spot := _spot(game)
	if spot.is_empty():
		return false
	var id: String = spot[0]
	var activity: Dictionary = ACTIVITIES[id]
	var row: Dictionary = spot[1]
	var added := []
	if row.has("id"):
		added = ["%s_%s" % [activity.done, row.id], activity.done]
	else:
		added = [key(id, activity.spots.find(row))]
		if count(game.flags, id) + 1 >= activity.spots.size() and not activity.has("choices"):
			added.append(activity.done)
	var line := str(row.line) + echo_line(game.flags, id, row)
	game.flags.chests.append_array(added)
	if not game.save_game():
		for k in added:
			game.flags.chests.erase(k)
		game._deny("That could not be saved. Please try again.")
		return true
	game.sfx.play("quest")
	game.hud.show_dialog(row.speaker, line)
	return true

static func next_spot(flags: Dictionary, id: String) -> Dictionary:
	var open := open_spots(flags, id)
	return ACTIVITIES[id].spots[0] if open.is_empty() else open[0]

## A later spot remembers what the player filed earlier. Cosmetic only.
## [activity and spot that speaks, activity remembered, line per choice]
const ECHOES := [
	["voices", 0, "record", {"both": " \"I heard you filed both versions of that night upstairs,\" they add. \"Brave. Untidy, but brave.\"", "blank": " \"I heard you left a line blank upstairs,\" they add. \"I have never managed that. My hand fills things in.\""}],
	["relay", 0, "names", {"song": " Somewhere below, you suppose, a nursery is humming the pipe song at its pipe.", "unnamed": " You think of the wide top line in the nursery book, still waiting."}],
	["relay", 2, "posts", {"reply": " Tonight the rota says to answer, so you flash two long, one short.", "wait": " Tonight the rota says to watch, so you leave your lamp steady and look."}],
]

static func echo_line(flags: Dictionary, id: String, row: Dictionary) -> String:
	for entry in ECHOES:
		if entry[0] == id and ACTIVITIES[id].spots.find(row) == entry[1]:
			return str(entry[3].get(choice(flags, entry[2]), ""))
	return ""

## What UNAA-XII says while lamps or voices are still owed, or "".
static func vault_wait(game: Node) -> String:
	if game.vault_site() == "":
		return ""
	var id := current(game)
	if id == "lamps" or id == "voices":
		return "Not yet. " + next_line(game.flags, id)
	return ""

## Posts stand only at the activity owed right now. No collision.
static func refresh(game: Node) -> void:
	if not is_instance_valid(game.world):
		return
	var id := current(game) if is_instance_valid(game.player) else ""
	var signature := "" if id == "" else "%s%d%s" % [id, count(game.flags, id), "?" if deciding(game.flags, id) else ""]
	var old: Node = game.world.get_node_or_null("Legwork")
	if old != null:
		if old.get_meta("signature") == signature:
			return
		game.world.remove_child(old)
		old.queue_free()
	var root := Node3D.new()
	root.name = "Legwork"
	root.set_meta("signature", signature)
	game.world.add_child(root)
	if id == "":
		return
	for row in open_spots(game.flags, id):
		preload("res://scripts/side_tales.gd")._marker(root, row.at, Color("f4b860"), 1.1, "")
