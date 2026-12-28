extends RefCounted
## Picture-book pages framework + Chapter II-V sets (backlog #44).
## Six narrated pages per chapter II-V (24 slots) read at the
## Chimecross story circle (kit #156, scenery.gd PICTURE_BOOK_PLAN:
## story_circle_rug at (-1.2, 21.2), south of the south wall).
## A page unlocks only when its chapter beat has already happened
## (read-only check of an existing flags.chests beat key written by
## that beat's own slice); reading marks it read with its own
## flags.chests string key, transactionally, like inn_mailbox.gd.
## All twenty-four pages are written, six per chapter II-V. The final
## two Chapter V pages share the Wren-letter beat key (the road home
## and the closing page it makes possible), so they are offered in
## reading order after that beat and never before it. The closing page
## reflects the bridge beacon only after its own optional event key.
## No reward, no
## gate, no save-format change,
## no mystery answered; every written page ends on a light, and
## Chorlings listen from the open perch, never caged or owned.
const CIRCLE_AT := Vector3(-1.2, 0, 21.2)
const RADIUS := 3.2

## Shown once every written page has been read: the book closes
## warm, not finished — the road is still being written.
const COMPLETE_LINE := "That is every page the book holds, for now — twenty-four roads' worth of kettles and petitions, lifts and lanterns, read aloud at the story circle where they belong. The Chorling hums three notes from the open perch, and somebody refills the dewberry bowl without being asked. The reading lantern stays lit a while longer than it needs to. Some books you finish. This one you keep company with, until the next page is written."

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
	# --- Chapter III: Lebellia calendars, ledgers, rat post (written) ---
	{"id": "ch3_petition", "chapter": 3, "title": "The Petition Queue",
		"unlock": "lebellia_talla_petition_heard", "written": true, "lines": [
		"In Lebellia, Steward Talla fed petitions into the drop-slot box one at a time, squaring each page against the desk edge before it fell.",
		"\"One calendar,\" she said. \"For every branch. That is the whole of my petition, and I have written it forty-one times.\"",
		"Once, a caravan had counted the days one honest way and the road-keepers another, and waited nine days at a gate already closed, in the rain.",
		"\"Nobody was wicked, Bellkeeper,\" said Talla. \"That is the worst of it. Nobody was wicked, and it still happened.\"",
		"So the Bellkeeper signed the witness line — not for, not against, just: heard, in full — and Talla read the signature twice.",
		"Then she lit the queue-rope lantern though the council steps were bright, \"for whoever is still deciding whether to come and ask.\""]},
	{"id": "ch3_hearing", "chapter": 3, "title": "The Hearing Room",
		"unlock": ["lebellia_hearing_spoke_one", "lebellia_hearing_spoke_many"], "written": true, "lines": [
		"The council benches were fuller than the hour deserved, and Warden Bellin rang the little lectern bell once — not for silence; for attention.",
		"\"Steward Talla's petition is heard,\" said Bellin. \"It is a good argument. It deserves a good answer, not a loud one.\"",
		"The Bellkeeper spoke as conscience kept its count — for one calendar or for many, the roads themselves had already given their evidence.",
		"\"The charter stays open,\" said Bellin. \"Cooperation is a promise, not a rule. We will keep the promise the slow way.\"",
		"\"The slow way had better include better gate notices,\" said Talla, closing her petition book like something sleeping. \"It will. You may write them.\"",
		"And somebody — nobody later agreed who — lit the hearing-room lanterns early, so the record could be read by anyone coming in out of the dusk."]},
	{"id": "ch3_ledger", "chapter": 3, "title": "A Leaf from the Ledger",
		"unlock": "lebellia_ledger_leaf_read", "written": true, "lines": [
		"Archivist Luma kept the Rootsong Reading Hall the way other people keep gardens: everything labelled, nothing weeded out for disagreeing.",
		"\"This is the archive of disagreements,\" she said, where two honest accounts of the same road stand spine to spine, and neither is underlined.",
		"One leaf was gone from its ledger — Sedge's last survey, a clean pale gap like a tooth the book was still expecting back.",
		"It was found between two accounts that agreed on nothing except the weather: ford stones sound, orchard wall propped, a milestone bell flat in the morning and true by noon.",
		"\"Alive, east, and still arguing with a milestone bell,\" said Luma. \"That is a trace, not an ending.\"",
		"And she shelved the leaf under the reading lamp and lit it early, though the hall was bright, \"for whoever comes in next, looking for somebody.\""]},
	{"id": "ch3_rat_post", "chapter": 3, "title": "The Rat Post",
		"unlock": "lebellia_rat_post_seal_found", "written": true, "lines": [
		"Below the Wayfarer Posthouse, post-runner Wicket sorted Lebellia's letters at a speed that suggested the letters were helping.",
		"\"We sort by smell first,\" she said, \"then by bell-tone. Address is third. Anybody can read an address.\"",
		"Except for one tray, every morning: letters with no sender at all, no smell of anywhere, no bell in the paper.",
		"Under the tray lay one more, its wax still warm, sealed with a ring of small ears, every ear tilted the same way — a mark the Bellkeeper had seen before, and that was all anyone could honestly say.",
		"\"Post is post,\" said Wicket, and set it on its shelf, the one that was no street she ran.",
		"Then she trimmed her tunnel lamp up bright, so whatever shelf that was, it would be lit when they came for it."]},
	{"id": "ch3_rook", "chapter": 3, "title": "Rook",
		"unlock": "lebellia_rook_met", "written": true, "lines": [
		"A young rat stood on a stool by the disagreement shelves, sliding a leaf back into a ledger with the care of someone defusing a compliment.",
		"\"This is not what it looks like,\" said Rook. \"Well. It is exactly what it looks like, only backwards. I'm putting it back.\"",
		"He had borrowed it a year ago, without the asking part, and Luma had known the whole time — she had left the gap labelled, with his name on the label.",
		"\"She trusts me with the disagreements,\" he said, half proud, half bewildered, and wrote the return in the day-book: one leaf, returned late, sorry.",
		"\"Someday I want to walk the roads I keep filing,\" he said. \"When that day comes, Bellkeeper — if you're walking one, ask me. I'll bring the day-book.\"",
		"And Luma set the reading lamp down beside him and lit it early, \"for the apprentice, so he can see the shelf he's mending.\""]},
	{"id": "ch3_northwatch", "chapter": 3, "title": "The Northwatch Road",
		"unlock": "lebellia_northwatch_road_open", "written": true, "lines": [
		"The lower-road gate below Northwatch had stood shut so long the road-keepers oiled its hinges out of habit, the way you water a plant you are not sure is yours.",
		"\"Charter stays open, gate notices get written proper, and this road opens today,\" said Pell, whose sash had more pockets than the charter had clauses.",
		"Steward Talla had written the notices herself: both calendars, side by side, same size letters. She had measured.",
		"Pell lifted the bar, and the gate swung out over the lower road with a sound like a book deciding to be read.",
		"Then, one by one, the watch-post lanterns answered each other down the road — near post, bend, far rise — a dotted line of small warm answers going down into the morning.",
		"And the lanterns stayed lit a while longer than they needed to, because some mornings deserve it."]},
	# --- Chapter IV: Underroot (written) ---
	{"id": "ch4_lift", "chapter": 4, "title": "Down the Lift",
		"unlock": "lebellia_underroot_lift_descended", "written": true, "lines": [
		"Past the Northwatch gate, the lower road handed the Bellkeeper over to a survey platform, a brass-railed lift, and a drop going down past root and stone.",
		"Below were lamps in row on row, warm and amber, and nobody up here had lit them.",
		"\"Mind the rail,\" said Tender Sallow, oiling the counterweight chain, unhurried as geology. \"We tend the lift. The lamps tend themselves.\"",
		"The Chorling leaned out over the rail — free as ever, and listening — and hummed one soft note down into the dark, and far below, very faintly, something hummed it back.",
		"Down went the lift, past root-walls beaded with condensation and old survey marks in three different hands, and the Bellkeeper stood a while in the lamplit quiet, listening before acting.",
		"Then Sallow cranked the lift back up toward the morning, and the watch-post lanterns along the lower road were still lit behind them, answering each other all the way home."]},
	{"id": "ch4_hushbell", "chapter": 4, "title": "The Hushbell",
		"unlock": "underroot_hushbell_seen", "written": true, "lines": [
		"Southwest of the lift, somebody kept a row of lanterns on a low stone shelf, each one trimmed, each labelled in pencil — not with names, but with tea.",
		"\"Two sugars, no fuss,\" said one label. \"Weak, and don't apologise for it,\" said another.",
		"Above the shelf hung a bell with no rope, and when the road-wind moved through it, it did not ring. It hushed, and the whole bend of road went still.",
		"\"Hushbell,\" said the Lantern Keeper, softly. \"Rings the other way. Most folks walk straight through it talking. You stopped.\"",
		"Then she showed the lantern kept apart on its own bracket, with no tea label at all: Sedge's, oil standing exactly half-full, trimmed every week for a walk back that was expected, never mourned.",
		"And she lit Sedge's lantern early, though the road was bright enough — \"for the walk back, whenever that walk comes\" — and its light stood patient at the end of the shelf."]},
	{"id": "ch4_two_schools", "chapter": 4, "title": "Two Schools",
		"unlock": "underroot_two_schools_heard", "written": true, "lines": [
		"East of the lift, two salamanders were having the oldest argument in the Underroot, at a bench worn smooth by it.",
		"\"Springs,\" said the springkeeper, calm as deep water. \"The Tree breathes warm through the roots, and the lamps borrow it.\"",
		"\"Machines,\" said the Maker, cheerful as a struck bell. \"Old ones, kind ones, ticking under the stone. We oil what we can reach and thank what we can't.\"",
		"Marl passed with the kettle and did not slow down. \"Careful,\" she said. \"Whichever you pick, the other one feeds you soup.\"",
		"So the Bellkeeper felt the slow pulse in the warm pipe, and then the faint regular ticking three steps further, and the Chorling hummed one note at each and held both, untroubled.",
		"And when the bench lamp guttered, springkeeper and Maker reached for it together — one with the oil, one with the trimmer — and lit it between them, and the light belonged to neither and warmed both."]},
	{"id": "ch4_chalk_hand", "chapter": 4, "title": "The Chalk Hand",
		"unlock": "underroot_chalk_hand_seen", "written": true, "lines": [
		"Past the argument bench, the refuge lamps ran in a row toward the deep road — and tonight the row had gaps in it.",
		"Not broken lamps. Dark ones, trimmed and full and simply not lit: every third post at first, and then, further on, every second.",
		"On each dark switch-post was a small hand, chalked white, fingers spread, neat as a signature.",
		"\"You've met the Hollow Hand,\" said Marl, coming down the row with her kettle. \"Folk who reckon whatever keeps this place warm ought to belong to somebody. To them, ideally.\"",
		"\"Leave the mark,\" she said. \"A mark you can see is a mark you can watch.\" And she handed the Bellkeeper the lamplighter's pole.",
		"Together they relit the nearest lamp — her oil, the Bellkeeper's reach, the Chorling humming one steady note until the flame took — and one light stood lit beside the chalk hand, which was a beginning."]},
	{"id": "ch4_lantern_vault", "chapter": 4, "title": "The Lantern Vault",
		"unlock": "underroot_lantern_vault_seen", "written": true, "lines": [
		"Past the survey fork, the downward road levelled out at a door of root and brass, and generations of somebodies had kept two rows of lanterns before it.",
		"The left row burned exactly as it was found: old glass, old oil, not one lamp moved.",
		"The right row was the same row copied, lamp for lamp, in newer brass, and a traveller's tag hung from each copy: take the pattern, leave the light.",
		"\"Preserve, and nothing is lost and nobody new learns,\" said Marl, setting the kettle down in the exact middle. \"Share, and everybody learns, and something always smudges in the copying. Both rows are lit, love. Both keepers were right.\"",
		"Above the lintel, worn smooth by hands, the old carving read: a route is not a place. A route is a promise.",
		"And Marl trimmed the nearest lamp of each row — one wick left exactly as found, one copied fresh — and both flames stood up together in the still air, and neither light apologised for the other."]},
	{"id": "ch4_unaa", "chapter": 4, "title": "Unaa Wakes",
		"unlock": "underroot_unaa_wakes_heard", "written": true, "lines": [
		"Past Hob's bend, where the deep road narrowed between root-walls, a listening grille of green brass was set into the wall at Chorling height.",
		"The Chorling stopped before it, unprompted and free to leave, and hummed one note, then the note again a breath lower, the way it hums at lanterns it trusts.",
		"The grille ticked. Somewhere behind the root-wall, something very old and very patient cleared a throat it may not have.",
		"\"Observation preserved,\" said the voice, gentle and precise as a librarian shelving rain. \"Interpretation unresolved. Shall we continue?\"",
		"It asked about the lamps on the row above — which ones were dark, in what order, and whether anybody had written it down — and it offered a third note, like a question it was in no hurry to have answered.",
		"And behind the grille a small lamp kindled, not to see by but to be seen by, a light answering a light, and for a while nobody in the archive was in any hurry at all."]},
	# --- Chapter V: the Plains road (written) ---
	{"id": "ch5_waystation", "chapter": 5, "title": "The Waystation Lantern",
		"unlock": "plains_waystation_lantern_seen", "written": true, "lines": [
		"The eastern waystation was mostly wind: canvas, crates, a bench shelter, and grass running east in long green weather.",
		"At the shrine beside the road, a lantern was burning in full daylight, trimmed and tended, with oil flasks set ready in a row.",
		"The Bellkeeper knew that flame the way you know a handwriting: half-full, amber and patient. Sedge's lantern, still lit, all the way out here under the open sky.",
		"Pinned beside it, under a stone against the wind, was a note in a surveyor's square hand: \"Route surveyed. Out, not down. Lantern lit for whoever follows. If you are reading this, the road held.\"",
		"The Chorling circled the shrine once, slowly, and somewhere in the grass other small lights answered, circling too, unowned and unbothered.",
		"So the Bellkeeper added one drop of oil — no more; half-full is how Sedge likes it — and trimmed the wick, and the lantern flame stood up in the wind and did not go out."]},
	{"id": "ch5_court", "chapter": 5, "title": "Proof at Court",
		"unlock": "plains_court_proof_seen", "written": true, "lines": [
		"Rowan the fox scout was waiting where the Outer Watch road bends, satchel open, holding a letter the way you hold something that has already decided to be important.",
		"The letter had no sender anyone could name. It had a seal: a ring of small ears in pale wax, every ear turned the same way, listening — a mark the Bellkeeper had seen before, and that was all anyone could honestly say.",
		"\"I carry them sometimes,\" said Rowan. \"Sealed. Unopened. That's the whole of my part, and I keep it whole.\"",
		"\"For the fox who rang twice,\" said the front of the letter, and Rowan told how the post bell had rung twice after dark, and from past the windgrass, clear as a spoon on a cup, a bell had rung back.",
		"\"That is proof somebody heard me,\" he said. \"It is not proof of anything else, and I won't pretend it is.\"",
		"Then he put the letter back in his satchel, unopened, and lit the watch lantern though the sky was still bright, because some lights are not for seeing by, but for being seen by, kindly, from far away."]},
	{"id": "ch5_rowan", "chapter": 5, "title": "Rowan",
		"unlock": "plains_rowan_companion_seen", "written": true, "lines": [
		"Rowan was standing east of the Outer Watch post with his pack already on, which is how the Bellkeeper knew before he said a word.",
		"\"Walk with me a moment,\" he said. \"There's a thing I have to say twice, once in each direction, and I'd rather say it where the road can hear both.\"",
		"\"Goodbye first,\" he said to the post, properly, out loud, the way Sedge taught him everything. \"Goodbye, rail and kettle and the third stair that complains. You kept me honest. Keep the next one honest too.\"",
		"He put the post bell's rope in the young fox's paws and closed the paws around it gently, the way you hand someone a bird, and straightened the young fox's cap without comment.",
		"\"Hello,\" he said then, turning east, and grinned. \"Sedge taught me a road is a promise. I want to walk one promise to its end. Party of two, then — plus management.\"",
		"And he lit his own road lantern and held it up so the light fell on the road ahead of all three of them — \"for being seen by, kindly, from far away. Now: east.\""]},
	{"id": "ch5_bridge", "chapter": 5, "title": "The Bridge That Held",
		"unlock": "plains_bridge_held", "written": true, "lines": [
		"East of the Outer Watch, where the windgrass gave up and the ground fell away into a gorge full of slow cloud, the road kept going, on a bridge.",
		"Long and pale and patient it crossed toward a horizon wearing weathers of its own, and the far beacon was dark, and the Discords came drifting in against the wind to hush the crossing.",
		"First came a singer of the Quiet Chorus, with moss in her cuffs and a quiet bell wrapped in green felt, and where her note landed, the Discords forgot which way was down.",
		"Then a Hollow Hand engineer, chalk on her gloves and a sandwich in her other hand, minded the old switches she had marked that morning. \"A switch you have chalked,\" she said, \"is a switch you have promised to mind.\"",
		"Last, at the hour when the sky was deciding, Rowan walked to the dark far beacon carrying a sealed letter, and rang the bridge bell twice — and from far past the gorge, a bell rang back, twice, same notes, same pause.",
		"And Rowan lit the far beacon with hands that only shook a little, and the Discords went unharmed into the grey morning, and the bridge held, and its light went ahead down the long bright deck."]},
	{"id": "ch5_road_home", "chapter": 5, "title": "The Road Home",
		"unlock": "chimecross_wren_letter_seen", "written": true, "lines": [
		"Elder Wren was standing at the mended crossing with a letter in both hands, unopened, which told the Bellkeeper she had been saving it.",
		"\"Your letter arrived before you did,\" she said. \"Rat post, owl relay, and the last mile by Chorling, who charged one dewberry and considered it a bargain. Some letters are read where the road can hear them.\"",
		"She read the Bellkeeper's own words aloud: \"I met Rowan beyond the Tree. I heard Rowan hand the watch to the next keeper.\"",
		"And then, twice, the second time slower: \"I found Sedge's lantern still lit at the eastern waystation. His note said: Out, not down.\"",
		"\"Out, not down,\" said Wren, and folded the letter exactly along its creases, like a thing filed under beginnings.",
		"Then she filled and trimmed and lit a second lantern with her own hands and hung it beside the first — one light for the road home, one for the road out, and neither apologising for the other."]},
	{"id": "ch5_last_page", "chapter": 5, "title": "The Last Page (For Now)",
		"unlock": "chimecross_wren_letter_seen", "written": true, "lines": [
		"This is the last page of the picture book, for now, and it is not an ending. Endings are for roads that stop, and this one has not.",
		"Behind the Bellkeeper: a kettle that waited, an owl who said it plainly, a petition heard in full, a lift going down and a voice that preserves first and understands at leisure.",
		"Ahead: grass running east, a lantern half-full at a waystation, a fox with a pack and a reason, and the promise of a light on the far side of the bridge.",
		"Some questions in this book are still questions, and the book is not ashamed of them. A page can hold a question the way a shelf holds a lantern: trimmed, labelled, and ready.",
		"The Chorling settles on the open perch beside the story circle — nobody's, everyone's friend, free to come and free to go — and hums three notes now, where once it hummed two.",
		"And the reading lantern is lit, and the cushions are warm, and there are dewberries in a bowl for listeners, and the next page, whenever it is written, already has a light to be written by."]},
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

## How many written pages have been read (0-24).
static func read_count(flags: Dictionary) -> int:
	var n := 0
	for page in PAGES:
		if page.written and is_read(page, flags):
			n += 1
	return n

## True once every written page has been read.
static func all_read(flags: Dictionary) -> bool:
	for page in PAGES:
		if page.written and not is_read(page, flags):
			return false
	return true

## Most recent read page in reading order (for rereading), or {}.
static func latest_read(flags: Dictionary) -> Dictionary:
	var found: Dictionary = {}
	for page in PAGES:
		if page.written and is_read(page, flags):
			found = page
	return found

static func narration(page: Dictionary, flags: Dictionary = {}) -> String:
	var parts: Array = page.get("lines", []).duplicate()
	if page.get("id", "") == "ch5_last_page" and "plains_bridge_held" in _chests(flags):
		parts[2] = "Ahead: grass running east, a lantern half-full at a waystation, a fox with a pack and a reason, and a bridge whose far beacon is lit."
	return "\n\n".join(PackedStringArray(parts))

static func _near(game: Node) -> bool:
	return is_instance_valid(game.player) \
		and game.player.global_position.distance_to(CIRCLE_AT) <= RADIUS

static func prompt(game: Node) -> String:
	if not _near(game):
		return ""
	if not next_unread(game.flags).is_empty():
		return "[E]  Read a new picture-book page (%d/24 read)" \
			% read_count(game.flags)
	if all_read(game.flags):
		return "[E]  The picture book (every page read)"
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
			var text := narration(page, game.flags)
			if all_read(game.flags):
				text += "\n\n" + COMPLETE_LINE
			game.hud.show_dialog("Picture Book — " + str(page.title), text)
		return true
	var again := latest_read(game.flags)
	if not again.is_empty():
		var text := narration(again, game.flags)
		if all_read(game.flags):
			text += "\n\n" + COMPLETE_LINE
		game.hud.show_dialog("Picture Book — " + str(again.title), text)
	else:
		game.hud.show_dialog("The Picture Book", BLANK_LINE)
	return true
