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
const PERCHES := "cloudgrove_perches_rung"
const ROOST := "cloudgrove_roost_cleared"
const BELLS := "lebellia_street_bells"
const GATEHOLD := "lebellia_night_yard"
const VALVES := "underroot_warm_pipes"
const HUSHERS := "underroot_hush_quieted"
const TRACKS := "plains_tracks_followed"
const BEACONS := "plains_field_lamps"
const PICKET := "plains_windbreak_cleared"
const PLAINS_OWED := ["tracks", "beacons", "picket"]
const HOLD_LEVELS_UNDER := 4
const HOLD_LEVEL_MAX := 20
const HOLD_OFFSETS := [Vector3(-4, 0, -2), Vector3(4, 0, 2), Vector3(-2, 0, 4)]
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
	"perches": {"done": PERCHES, "ordered": false, "kind": "puzzle", "title": "The four perches", "ask": "Ring the four owl perches in the order of the rhyme", "clue": {"at": Vector3(30, 0, -175), "prompt": "[E]  Read the posted rhyme", "speaker": "A posted rhyme", "line": "Start where the sun wakes, rest where it sleeps. The warm side sings before the cold side."}, "order": [0, 1, 2, 3], "spots": [
		{"at": Vector3(60, 0, -195), "prompt": "[E]  Ring the east perch", "speaker": "East perch", "line": "A clear note. Somewhere an owl turns its head."},
		{"at": Vector3(34, 0, -166), "prompt": "[E]  Ring the south perch", "speaker": "South perch", "line": "A warm, round note. The ropes hum with it."},
		{"at": Vector3(28, 0, -196), "prompt": "[E]  Ring the north perch", "speaker": "North perch", "line": "A thin cold note that goes a long way."},
		{"at": Vector3(0, 0, -196), "prompt": "[E]  Ring the west perch", "speaker": "West perch", "line": "A low note, the kind that ends a day."},
	]},
	"roost": {"done": ROOST, "ordered": false, "kind": "hold", "title": "The crowded roost", "ask": "Mist and wind have settled on the old roost. Clear it, then look inside", "spots": [
		{"at": Vector3(6, 0, -194), "prompt": "[E]  Clear the old roost", "speaker": "The old roost", "line": "Under the last nest, a bundle of letters, dry and unopened. The owls will sort them. They look glad to have something to sort.", "waves": [["bat", "bat"], ["wisp", "wisp", "bat"]]},
	]},
	"bells": {"done": BELLS, "ordered": false, "kind": "puzzle", "title": "The street bells", "ask": "The street bells are out of order. Ring them as the rhyme says", "clue": {"at": Vector3(400, 0, 18), "prompt": "[E]  Read the posted rhyme", "speaker": "A posted rhyme", "line": "Silver has the last word. Glass speaks just before copper. Wood is never first."}, "order": [0, 1, 2, 3], "spots": [
		{"at": Vector3(384, 0, -18), "prompt": "[E]  Ring the glass bell", "speaker": "Glass bell", "line": "Tink. A shutter opens to see who did that."},
		{"at": Vector3(412, 0, 16), "prompt": "[E]  Ring the copper bell", "speaker": "Copper bell", "line": "Bong. Two clerks stop walking to listen."},
		{"at": Vector3(444, 0, -18), "prompt": "[E]  Ring the wooden bell", "speaker": "Wooden bell", "line": "Tock. It is not much of a bell, and it knows."},
		{"at": Vector3(468, 0, 34), "prompt": "[E]  Ring the silver bell", "speaker": "Silver bell", "line": "Ting. The whole street seems to agree that is the end."},
	]},
	"gatehold": {"done": GATEHOLD, "ordered": false, "kind": "hold", "title": "The night yard", "ask": "Discords are worrying the night yard. Quiet them, then check the yard", "spots": [
		{"at": Vector3(380, 0, 34), "prompt": "[E]  Hold the night yard", "speaker": "The night yard", "line": "The yard is still. A post rat peeks out, counts the parcels, counts them again, and sighs with relief.", "waves": [["shrill", "shrill"], ["snarl", "shrill"], ["knell", "snarl"]]},
	]},
	"valves": {"done": VALVES, "ordered": false, "kind": "puzzle", "title": "The warm pipes", "ask": "The nursery pipes are cold. Turn the three wheels as the rhyme says", "clue": {"at": Vector3(746, 0, 308), "region": "underroot_refuge", "prompt": "[E]  Read the posted rhyme", "speaker": "A posted rhyme", "line": "Blue turns just after white. Red is never turned first."}, "order": [0, 1, 2], "spots": [
		{"at": Vector3(650, 0, 306), "region": "underroot_landing", "prompt": "[E]  Turn the white wheel", "speaker": "White wheel", "line": "It squeaks, then gives. Water begins to knock along the pipe."},
		{"at": Vector3(762, 0, 392), "region": "underroot_lumenwater", "prompt": "[E]  Turn the blue wheel", "speaker": "Blue wheel", "line": "The knocking turns into a long, contented rush."},
		{"at": Vector3(762, 0, 310), "region": "underroot_refuge", "prompt": "[E]  Turn the red wheel", "speaker": "Red wheel", "line": "Warmth creeps up the nursery wall. Somebody small says ooh."},
	]},
	"hushers": {"done": HUSHERS, "ordered": false, "kind": "hold", "title": "Quiet in the bell room", "ask": "Something is hushing the Hushbell chamber. Quiet it, then listen", "spots": [
		{"at": Vector3(856, 0, 308), "region": "underroot_hushbell", "prompt": "[E]  Stand in the hush", "speaker": "The hush", "line": "The last one goes. Sound comes back in pieces: a drip, a footstep, your own breath. Your Chorling tries one note, pleased with it.", "waves": [["shrill", "knell"], ["snarl", "snarl"], ["knell", "shrill", "snarl"]]},
	]},
	"tracks": {"done": TRACKS, "ordered": true, "kind": "trail", "title": "Small wheel tracks", "ask": "Small wheel tracks cross the plain. Follow them", "spots": [
		{"at": Vector3(1268, 0, 378), "prompt": "[E]  Look at the wheel tracks", "speaker": "Wheel tracks", "line": "Two thin ruts and a dotted line of spilled oats. Someone pushed a cart here in a hurry."},
		{"at": Vector3(1296, 0, 424), "prompt": "[E]  Follow the tracks", "speaker": "A dropped mitten", "line": "A mitten, one thumb darned in another colour. You keep it dry in your bag."},
		{"at": Vector3(1318, 0, 376), "prompt": "[E]  Follow the tracks", "speaker": "A cold fire ring", "line": "Three stones for seats. One is very small. The ash is from last night."},
		{"at": Vector3(1342, 0, 422), "prompt": "[E]  Follow the tracks", "speaker": "A tipped cart", "line": "The cart lies on its side. Its lamp is gone, so someone left walking, with a light."},
		{"at": Vector3(1276, 0, 420), "prompt": "[E]  Follow the tracks", "speaker": "A lamp on a post", "line": "The lamp, hung where it can be seen. Under it, chalk: WE ARE FINE. WENT ROUND BY THE FOXES."},
	]},
	"beacons": {"done": BEACONS, "ordered": false, "kind": "puzzle", "title": "The four field lamps", "ask": "Light the four field lamps in the order of the rhyme", "clue": {"at": Vector3(1300, 0, 416), "prompt": "[E]  Read the posted rhyme", "speaker": "A posted rhyme", "line": "Tall wakes before cracked. Moss wakes last. Red is never first, and cracked comes straight after red."}, "order": [0, 1, 2, 3], "spots": [
		{"at": Vector3(1262, 0, 386), "prompt": "[E]  Light the tall lamp", "speaker": "Tall lamp", "line": "It stands up out of the grass and holds its flame very straight."},
		{"at": Vector3(1342, 0, 398), "prompt": "[E]  Light the red lamp", "speaker": "Red lamp", "line": "Rosy light. A moth arrives at once, as if it had been waiting."},
		{"at": Vector3(1282, 0, 376), "prompt": "[E]  Light the cracked lamp", "speaker": "Cracked lamp", "line": "The crack throws a bright stripe across the field. It works."},
		{"at": Vector3(1322, 0, 422), "prompt": "[E]  Light the mossy lamp", "speaker": "Mossy lamp", "line": "It takes three tries. Then the moss glows green all round the edge."},
	]},
	"picket": {"done": PICKET, "ordered": false, "kind": "hold", "title": "The windbreak", "ask": "Discords are gathering by the windbreak. Clear them before the crossing", "spots": [
		{"at": Vector3(1306, 0, 382), "prompt": "[E]  Clear the windbreak", "speaker": "The windbreak", "line": "The grass stands up again. From the watch, far off, one long flash: they saw, and they are not worried now.", "waves": [["shrill", "shrill"], ["snarl", "snarl", "shrill"], ["knell", "knell", "shrill"]]},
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
	if kind(id) == "hold":
		return str(ACTIVITIES[id].ask) + "."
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

## "trail", "puzzle", "hold", or "" for the talk-and-read activities.
static func kind(id: String) -> String:
	return str(ACTIVITIES[id].get("kind", ""))

## In-memory only, like the bridge: an unfinished fight is simply fought again.
static var _hold := ""
static var _wave := 0
static var _foes: Array = []

static func foes_left() -> int:
	var left := 0
	for foe in _foes:
		if is_instance_valid(foe) and foe.alive:
			left += 1
	return left

static func clear(game: Node) -> void:
	_hold = ""
	_wave = 0
	for foe in _foes:
		if is_instance_valid(foe):
			game.enemies.erase(foe)
			if game.target == foe:
				game.target = null
			foe.queue_free()
	_foes.clear()

## Where a knockout in a half-finished hold wakes the hero, else Vector3.INF.
static func wake_point(game: Node) -> Vector3:
	if _hold == "" or done(game.flags, _hold):
		return Vector3.INF
	var at: Vector3 = ACTIVITIES[_hold].spots[0].at
	return at if game.player.global_position.distance_to(at) <= 30.0 else Vector3.INF

## Sends the next wave. False once every wave has been sent and quieted.
static func _send_wave(game: Node, id: String) -> bool:
	if _hold != id:
		clear(game)
		_hold = id
	var row: Dictionary = ACTIVITIES[id].spots[0]
	if _wave >= row.waves.size():
		return false
	var level := clampi(game.player.level - HOLD_LEVELS_UNDER, 1, HOLD_LEVEL_MAX)
	for i in row.waves[_wave].size():
		var foe: Node3D = game._spawn(row.waves[_wave][i], row.at + HOLD_OFFSETS[i], level)
		foe.set_meta("field_wave", true)
		_foes.append(foe)
	_wave += 1
	game.hud.toast("%s: wave %d of %d." % [ACTIVITIES[id].title, _wave, row.waves.size()])
	return true

## The activity owed right now, or "".
static func current(game: Node) -> String:
	var flags: Dictionary = game.flags
	var chain: GDScript = load("res://scripts/story_chain.gd")
	if game.vault_ready():
		var stage: int = game.vault_stage()
		var owed: Array = [["lamps"], ["valves", "names"], ["hushers", "voices"], ["hushers", "voices"]][stage] if stage >= 0 and stage < 4 else []
		for step_id in owed:
			if not done(flags, step_id):
				return step_id
	if load("res://scripts/plains_bridge_defence.gd").required_now(flags) and plains_owed(flags) != "":
		return plains_owed(flags)
	var step: String = chain.city_step(flags)
	if chain.lebellia_open(flags) and not chain.past_underroot(flags) and ACTIVITIES.has(step):
		return step
	var cloud: String = chain.cloud_step(flags)
	if chain.cloudgrove_open(flags) and not chain.past_lebellia(flags) and ACTIVITIES.has(cloud):
		return cloud
	return ""

## What the plains still ask for before the crossing, or "".
static func plains_owed(flags: Dictionary) -> String:
	if not done(flags, "relay"):
		return "relay" if done(flags, "posts") else "posts"
	for id in PLAINS_OWED:
		if not done(flags, id):
			return id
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
	var open := [ACTIVITIES[id].clue] if ACTIVITIES[id].has("clue") else []
	for i in ACTIVITIES[id].spots.size():
		if not key(id, i) in _chests(flags):
			open.append(ACTIVITIES[id].spots[i])
			if ACTIVITIES[id].ordered:
				break
	return open

static func prompt(game: Node) -> String:
	var spot := _spot(game)
	if spot.is_empty():
		return ""
	if kind(spot[0]) == "hold" and _hold == spot[0]:
		if foes_left() > 0:
			return ""
		return "[E]  Stand ready" if _wave < spot[1].waves.size() else "[E]  Catch your breath"
	return str(spot[1].prompt)

static func interact(game: Node) -> bool:
	var spot := _spot(game)
	if spot.is_empty():
		return false
	var id: String = spot[0]
	var activity: Dictionary = ACTIVITIES[id]
	var row: Dictionary = spot[1]
	if ACTIVITIES[id].has("clue") and row == activity.clue:
		game.hud.show_dialog(str(row.speaker), str(row.line))
		return true
	if kind(id) == "hold" and (_hold == id and foes_left() > 0 or _send_wave(game, id)):
		return true
	if kind(id) == "puzzle" and activity.spots.find(row) != activity.order[count(game.flags, id)]:
		var lost: Array = []
		for i in activity.spots.size():
			if key(id, i) in _chests(game.flags):
				lost.append(key(id, i))
		for k in lost:
			game.flags.chests.erase(k)
		if not game.save_game():
			game.flags.chests.append_array(lost)
			game._deny("That could not be saved. Please try again.")
			return true
		game.hud.show_dialog(str(row.speaker), "A sour little echo, and everything goes quiet. Back to the start; the rhyme is still posted.")
		refresh(game)
		return true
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
	if kind(id) == "hold":
		clear(game)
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
	if id in ["lamps", "valves", "names", "hushers", "voices"]:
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
		preload("res://scripts/side_tales.gd")._marker(root, row.at, Color("9fd8ff") if ACTIVITIES[id].has("clue") and row == ACTIVITIES[id].clue else Color("f4b860"), 1.1, "")
