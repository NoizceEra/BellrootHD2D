extends RefCounted
## Picture-book pages framework + Chapter II set (backlog #44).
## Six narrated pages per chapter II-V (24 slots) read at the
## Chimecross story circle (kit #156, scenery.gd PICTURE_BOOK_PLAN:
## story_circle_rug at (-1.2, 21.2), south of the south wall).
## A page unlocks only when its chapter beat has already happened
## (read-only check of an existing flags.chests beat key written by
## that beat's own slice); reading marks it read with its own
## flags.chests string key, transactionally, like inn_mailbox.gd.
## Chapter II's six pages are written; III-V slots carry their real
## unlock keys and titles but no narration yet (written = false) —
## unwritten pages are never offered, so later waves fill them in
## chapter by chapter. No reward, no gate, no save-format change,
## no mystery answered; every written page ends on a light, and
## Chorlings listen from the open perch, never caged or owned.
const CIRCLE_AT := Vector3(-1.2, 0, 21.2)
const RADIUS := 3.2

const BLANK_LINE := "The big picture book lies open on its stand, pages cream and mostly blank, waiting the way a garden waits in early spring. A frog is painted on one page, a lantern on the other, and between them there is room for every road you have not walked yet. The reading lantern is lit. The cushions are warm from the sun. Somebody has left dewberries in a bowl, for listeners."

## Page slots in reading order. unlock: a flags.chests beat key, an
## Array of keys (any one unlocks, e.g. tie/free), or "" when the
## beat does not exist yet. lines: narration, one entry per breath.
const PAGES := [
	# --- Chapter II: Willowmere water, Cloudgrove wind (written) ---
	{"id": "ch2_kettle", "chapter": 2, "title": "The Kettle That Waited",
		"unlock": "willowmere_kettle_wait", "written": true, "lines": [
		"Once there was a Bellkeeper who stepped off a ferry in a hurry, the way travellers do.",
		"An old turtle was making tea that was not ready, in a pot that was not warm, and she pointed at the reed mat beside her.",
		"\"Sit,\" she said. \"The tea will be ready when it is ready. That is the whole recipe.\"",
		"So the Bellkeeper sat, and the kettle ticked, and the water considered, and the waiting turned out not to be empty at all.",
		"When the tea finally sang, it tasted of reed honey and rain that fell somewhere kind.",
		"\"Now you have arrived properly,\" said the turtle, and she lit the landing lantern in broad daylight, so the next one would know."]},
	{"id": "ch2_tide_letter", "chapter": 2, "title": "A Letter the Tide Brought",
		"unlock": "willowmere_tide_letter", "written": true, "lines": [
		"In Willowmere, some history is written down and some of it is carried mouth to mouth, frog to turtle, the way you carry a full cup.",
		"Bracken keeps both kinds, and will tell you plainly which is which, because both of them are honest and they are not the same.",
		"A letter can ride the tide a long way and arrive with its ink smudged and its meaning intact.",
		"A whisper can cross the whole marsh and arrive changed, and still be worth hearing, if you know it travelled.",
		"So the Bellkeeper learned to write down two things: what happened, and how it felt.",
		"And that night the quay lantern came up gold over the water, and every story in the marsh, written or whispered, had a light to come home to."]},
	{"id": "ch2_quiet_chorus", "chapter": 2, "title": "The Quiet Chorus",
		"unlock": "willowmere_quiet_chorus", "written": true, "lines": [
		"At dusk below the Shellsong Cairn, the turtles gathered, and Cantor Lull raised one slow hand.",
		"The choir that answered was almost not a sound: shells hummed into cupped palms, a kettle lid breathed across, little bells wrapped round in soft moss.",
		"Beside the Bellkeeper, Hushcap went very still, the way a held breath is still.",
		"\"We keep the quiet,\" said Cantor Lull, not unkindly, \"so the loud things remember their manners.\"",
		"Nobody explained the quiet, and nobody needed to. It settled over the cairn like mist that had somewhere kind to be.",
		"Then somebody lit the cairn lantern for the walk home, and the almost-song walked with them all the way."]},
	{"id": "ch2_owl", "chapter": 2, "title": "The Owl Who Said It Plainly",
		"unlock": "cloudgrove_owl_confession", "written": true, "lines": [
		"High in Cloudgrove, where the wind arrives early, the oldest owl at Netters' Rest had something to say.",
		"\"We protected the frogs once, and I am proud of that,\" she said. \"But when the quiet came, some of us were told to keep silent, and we kept silent.\"",
		"\"I have carried that like a stone in my shoe,\" she said. \"Does a thing said out loud, late, still count as said?\"",
		"\"Then it counts,\" said the Bellkeeper, because there was no wrong answer, only a true one.",
		"\"Late is still a time,\" said the owl, wonderingly, and she told the others, because some of them were still carrying stones.",
		"And she turned the perch lantern up a notch, so the light reached the next perch, and the next, for whoever was coming home late."]},
	{"id": "ch2_glasswater", "chapter": 2, "title": "Two Shelves at Glasswater",
		"unlock": "witness_glasswater_spoken", "written": true, "lines": [
		"At Glasswater Shore, Neri pinned two sketches side by side above the mirror pool, and Venn held a third up to the light.",
		"\"The reflection showed a knot in the post,\" said Neri. \"The post has no knot. I drew both.\"",
		"\"Flawed water,\" said Venn, \"or flawed glass in my eyes, which amounts to the same confession.\"",
		"\"I keep records of what somebody saw,\" said Neri. \"Not of what was there. Those are different shelves.\"",
		"So they labelled a third shelf, SEEN, NOT SETTLED, and underlined nothing at all.",
		"And Venn hung the harbour lantern where its light doubled in the pool — one flame above the water, one below, neither pretending to be the other."]},
	{"id": "ch2_ribbons", "chapter": 2, "title": "The Ribbon Post",
		"unlock": ["cloudgrove_aftermath_tie", "cloudgrove_aftermath_free"],
		"written": true, "lines": [
		"After the great choosing in Cloudgrove, somebody turned the landing notice board into a ribbon post, and the ribbons were all new.",
		"Some neighbours grumbled, the way neighbours do, and said so daily, and were loved anyway.",
		"Work went on in the bright air: carts and canvas, nets and knots, everyone mending the sky in their own way.",
		"Old Fenwick, who had voted the other way, was nevertheless the one who hung a lantern on the post that morning.",
		"\"So friends can find us,\" he grumbled, and then, quieter, \"whoever they turn out to be.\"",
		"And the ribbons stirred in the updraft, and the lantern faced outward over the cloud sea, and Cloudgrove kept its light where the road could see it."]},
	# --- Chapter III: Lebellia (slots; narration in later waves) ---
	{"id": "ch3_petition", "chapter": 3, "title": "The Petition Queue",
		"unlock": "lebellia_talla_petition_heard", "written": false, "lines": []},
	{"id": "ch3_hearing", "chapter": 3, "title": "The Hearing Room",
		"unlock": "lebellia_hearing_spoke_many", "written": false, "lines": []},
	{"id": "ch3_ledger", "chapter": 3, "title": "A Leaf from the Ledger",
		"unlock": "lebellia_ledger_leaf_read", "written": false, "lines": []},
	{"id": "ch3_rat_post", "chapter": 3, "title": "The Rat Post",
		"unlock": "lebellia_rat_post_seal_found", "written": false, "lines": []},
	{"id": "ch3_rook", "chapter": 3, "title": "Rook",
		"unlock": "lebellia_rook_met", "written": false, "lines": []},
	{"id": "ch3_northwatch", "chapter": 3, "title": "The Northwatch Road",
		"unlock": "lebellia_northwatch_road_open", "written": false, "lines": []},
	# --- Chapter IV: Underroot (slots; narration in later waves) ---
	{"id": "ch4_lift", "chapter": 4, "title": "Down the Lift",
		"unlock": "lebellia_underroot_lift_descended", "written": false, "lines": []},
	{"id": "ch4_hushbell", "chapter": 4, "title": "The Hushbell",
		"unlock": "underroot_hushbell_seen", "written": false, "lines": []},
	{"id": "ch4_two_schools", "chapter": 4, "title": "Two Schools",
		"unlock": "underroot_two_schools_heard", "written": false, "lines": []},
	{"id": "ch4_chalk_hand", "chapter": 4, "title": "The Chalk Hand",
		"unlock": "underroot_chalk_hand_seen", "written": false, "lines": []},
	{"id": "ch4_lantern_vault", "chapter": 4, "title": "The Lantern Vault",
		"unlock": "underroot_lantern_vault_seen", "written": false, "lines": []},
	{"id": "ch4_unaa", "chapter": 4, "title": "Unaa Wakes",
		"unlock": "underroot_unaa_wakes_heard", "written": false, "lines": []},
	# --- Chapter V: the Plains road (slots; narration in later waves) ---
	{"id": "ch5_waystation", "chapter": 5, "title": "The Waystation Lantern",
		"unlock": "plains_waystation_lantern_seen", "written": false, "lines": []},
	{"id": "ch5_court", "chapter": 5, "title": "Proof at Court",
		"unlock": "plains_court_proof_seen", "written": false, "lines": []},
	{"id": "ch5_rowan", "chapter": 5, "title": "Rowan",
		"unlock": "plains_rowan_companion_seen", "written": false, "lines": []},
	{"id": "ch5_bridge", "chapter": 5, "title": "The Bridge That Held",
		"unlock": "plains_bridge_held", "written": false, "lines": []},
	{"id": "ch5_road_home", "chapter": 5, "title": "The Road Home",
		"unlock": "", "written": false, "lines": []},
	{"id": "ch5_last_page", "chapter": 5, "title": "The Last Page (For Now)",
		"unlock": "", "written": false, "lines": []},
]

static func read_key(page_id: String) -> String:
	return "picture_page_" + page_id + "_read"

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func page_by_id(page_id: String) -> Dictionary:
	for page in PAGES:
		if page.id == page_id:
			return page
	return {}

static func is_unlocked(page: Dictionary, flags: Dictionary) -> bool:
	var unlock: Variant = page.get("unlock", "")
	var chests := _chests(flags)
	if unlock is Array:
		for key in unlock:
			if key in chests:
				return true
		return false
	return unlock != "" and unlock in chests

static func is_read(page: Dictionary, flags: Dictionary) -> bool:
	return read_key(str(page.id)) in _chests(flags)

## First written, unlocked, unread page in reading order, or {}.
static func next_unread(flags: Dictionary) -> Dictionary:
	for page in PAGES:
		if page.written and is_unlocked(page, flags) and not is_read(page, flags):
			return page
	return {}

## Most recent read page in reading order (for rereading), or {}.
static func latest_read(flags: Dictionary) -> Dictionary:
	var found: Dictionary = {}
	for page in PAGES:
		if page.written and is_read(page, flags):
			found = page
	return found

static func narration(page: Dictionary) -> String:
	var parts: Array = page.get("lines", [])
	return "\n\n".join(PackedStringArray(parts))

static func _near(game: Node) -> bool:
	return is_instance_valid(game.player) \
		and game.player.global_position.distance_to(CIRCLE_AT) <= RADIUS

static func prompt(game: Node) -> String:
	if not _near(game):
		return ""
	if not next_unread(game.flags).is_empty():
		return "[E]  Read a new picture-book page"
	return "[E]  The picture book"

static func _commit(game: Node, page: Dictionary) -> bool:
	var key := read_key(str(page.id))
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("The page could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	if not _near(game):
		return false
	var page := next_unread(game.flags)
	if not page.is_empty():
		if _commit(game, page):
			game.sfx.play("quest")
			game.hud.show_dialog("Picture Book — " + str(page.title), narration(page))
		return true
	var again := latest_read(game.flags)
	if not again.is_empty():
		game.hud.show_dialog("Picture Book — " + str(again.title), narration(again))
	else:
		game.hud.show_dialog("The Picture Book", BLANK_LINE)
	return true
