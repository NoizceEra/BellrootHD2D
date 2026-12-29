extends RefCounted
## Main-quest legwork for Chapters III to V (docs/story/PACING.md): road
## notices and post rounds in Lebellia, the old survey, the refuge lamps and
## two voices under the roots, and the watch relay on the plains. Cozy: nothing fails or times out.
## State is flags.chests string keys only. A save that is already past the
## beat that follows an activity is never asked to do it.
## The three "accounts" (record, names, posts) ask three people who disagree
## and then let the player choose what gets written down. No choice is right;
## each is stored as <done key>_<choice> and echoed later.
## Names and lines approved by the owner 2026-12-23, except the activities added after that:
## gauges, ropes, orchard, reeds, mere, feathers, skylamps, tubes, marks, grates
## and horns (their titles, notes and lines) are PROPOSED for owner review.
## The quests with scenes (table_*, night_*, scout_*) were approved 2026-12-23.
const RADIUS := 1.8
const Markers := preload("res://scripts/field_markers.gd")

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
const GAUGES := "chimecross_rain_gauges"
const ROPES := "chimecross_bell_ropes"
const ORCHARD := "chimecross_orchard_watch"
const REEDS := "willowmere_reed_knots"
const MERE := "willowmere_marker_lamps"
const FEATHERS := "cloudgrove_feather_trail"
const SKYLAMPS := "cloudgrove_landing_lanterns"
const TUBES := "lebellia_post_tubes"
const MARKS := "lebellia_chalk_marks"
const GRATES := "underroot_air_grates"
const HORNS := "plains_watch_horns"
const PLAINS_OWED := ["tracks", "beacons", "picket", "horns", "scout_ask", "scout_signs", "scout_whistle", "scout_hold", "scout_found", "scout_book", "scout_fire", "scout_lamp", "scout_fires", "scout_tally", "scout_edge"]
## Chapter I: asked between the rain's return and Wren's chorus.
const CHAPTER_ONE := ["gauges", "ropes", "orchard", "table_ask", "table_memories", "table_lay", "table_seat", "table_supper"]
const HOLD_LEVELS_UNDER := 2
const HOLD_LEVEL_MAX := 60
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
	"gauges": {"done": GAUGES, "ordered": true, "kind": "trail", "title": "The old rain gauges", "ask": "Wren's old rain gauges stand around Chimecross. Read them in turn", "spots": [
		{"at": Vector3(20, 0, 8), "prompt": "[E]  Read the first gauge", "speaker": "First rain gauge", "line": "Dry. Scratched into the side: MARK THE DAYS. Somebody did, for a very long row of days."},
		{"at": Vector3(34, 0, 18), "prompt": "[E]  Read the next gauge", "speaker": "Second rain gauge", "line": "A frog has moved in. It looks at you, then at the sky, then at you."},
		{"at": Vector3(16, 0, 26), "prompt": "[E]  Read the next gauge", "speaker": "Third rain gauge", "line": "The tally stops halfway down a week. Beside it, small: \"gone to help with the wheel.\""},
		{"at": Vector3(2, 0, 8), "prompt": "[E]  Read the next gauge", "speaker": "Fourth rain gauge", "line": "Two handwritings here, one neat, one not. They take turns, day by day."},
		{"at": Vector3(-9, 0, -10), "prompt": "[E]  Read the last gauge", "speaker": "Last rain gauge", "line": "A thumb of clean rain sits at the bottom. You write today's line under the others."},
	]},
	"ropes": {"done": ROPES, "ordered": false, "kind": "weave", "title": "The five bell ropes", "ask": "The little practice bells have fallen out of step. Set all five swinging", "clue": {"at": Vector3(2, 0, -2), "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[4, 0, 1], [0, 1, 2], [1, 2, 3], [2, 3, 4], [3, 4, 0]], "solve": [0, 1, 2, 3, 4], "spots": [
		{"at": Vector3(12, 0, -5), "prompt": "[E]  Pull the plum rope", "speaker": "Plum rope", "line": "Ding. The bells beside it wake or settle."},
		{"at": Vector3(16, 0, -17), "prompt": "[E]  Pull the straw rope", "speaker": "Straw rope", "line": "Dong, and two neighbours answer."},
		{"at": Vector3(16, 0, -22), "prompt": "[E]  Pull the moss rope", "speaker": "Moss rope", "line": "A soft note. The string overhead shivers."},
		{"at": Vector3(6, 0, -24), "prompt": "[E]  Pull the sky rope", "speaker": "Sky rope", "line": "A bright note goes off across the pond."},
		{"at": Vector3(0, 0, -11), "prompt": "[E]  Pull the chalk rope", "speaker": "Chalk rope", "line": "A small cough of a note, but it counts."},
	]},
	"orchard": {"done": ORCHARD, "ordered": false, "kind": "hold", "title": "The orchard watch", "ask": "Discords are picking at the orchard. Stand watch there", "spots": [
		{"at": Vector3(30, 0, -31), "prompt": "[E]  Stand watch in the orchard", "speaker": "The orchard", "line": "The boughs stop shaking. Someone has left a basket with two warm buns and no name.", "waves": [["imp", "imp"], ["bat", "imp", "bat"], ["wisp", "bat", "imp"]]},
	]},
	"reeds": {"done": REEDS, "ordered": true, "kind": "trail", "title": "Knots in the reeds", "ask": "Bracken's runners tie knots to show the dry way. Follow them", "spots": [
		{"at": Vector3(-117, 0, -73), "prompt": "[E]  Look at the first knot", "speaker": "A reed knot", "line": "One loop: all well. It has been retied many times."},
		{"at": Vector3(-107, 0, -88), "prompt": "[E]  Look at the next knot", "speaker": "A reed knot", "line": "Two loops: watch your step. You watch your step."},
		{"at": Vector3(-93, 0, -88), "prompt": "[E]  Look at the next knot", "speaker": "A reed knot", "line": "A loop with a shell in it. A child's work, very tight, very proud."},
		{"at": Vector3(-84, 0, -71), "prompt": "[E]  Look at the next knot", "speaker": "A reed knot", "line": "Undone and left trailing. You tie it again the way the others were."},
		{"at": Vector3(-64, 0, -76), "prompt": "[E]  Look at the last knot", "speaker": "A long knot", "line": "Seven loops, one for each letter Bracken counted. Room has been left for an eighth."},
	]},
	"mere": {"done": MERE, "ordered": false, "kind": "weave", "title": "The marker lamps", "ask": "The marsh lamps are half asleep. Get all five lit", "clue": {"at": Vector3(-104, 0, -70), "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[0, 1], [0, 1, 2], [1, 2, 3], [2, 3, 4], [3, 4]], "solve": [0, 3], "spots": [
		{"at": Vector3(-112, 0, -77), "prompt": "[E]  Touch the heron lamp", "speaker": "Heron lamp", "line": "It hisses, thinks about it, and changes."},
		{"at": Vector3(-102, 0, -88), "prompt": "[E]  Touch the newt lamp", "speaker": "Newt lamp", "line": "A green flicker runs along the water."},
		{"at": Vector3(-94, 0, -80), "prompt": "[E]  Touch the pike lamp", "speaker": "Pike lamp", "line": "The glass clicks as it turns."},
		{"at": Vector3(-92, 0, -66), "prompt": "[E]  Touch the snail lamp", "speaker": "Snail lamp", "line": "It takes its time about changing."},
		{"at": Vector3(-110, 0, -59), "prompt": "[E]  Touch the dragonfly lamp", "speaker": "Dragonfly lamp", "line": "A blue spark, then steady."},
	]},
	"feathers": {"done": FEATHERS, "ordered": true, "kind": "trail", "title": "A trail of feathers", "ask": "Loose feathers run across the grove. See where they lead", "spots": [
		{"at": Vector3(43, 0, -168), "prompt": "[E]  Pick up the feather", "speaker": "A barred feather", "line": "Soft and new. Somebody is moulting, or worried."},
		{"at": Vector3(65, 0, -180), "prompt": "[E]  Follow the feathers", "speaker": "A second feather", "line": "Caught on a rope, pointing the way the wind did not go."},
		{"at": Vector3(83, 0, -168), "prompt": "[E]  Follow the feathers", "speaker": "An ink-tipped feather", "line": "Its end is blue with ink. Someone has been writing with their own."},
		{"at": Vector3(58, 0, -169), "prompt": "[E]  Follow the feathers", "speaker": "A folded note", "line": "A practice line, crossed out nine times: \"Dear friends below, we did not mean to\""},
		{"at": Vector3(15, 0, -168), "prompt": "[E]  Follow the feathers", "speaker": "A quiet corner", "line": "A cushion, a cold cup, a stack of blank paper. You leave the cup washed."},
	]},
	"skylamps": {"done": SKYLAMPS, "ordered": false, "kind": "weave", "title": "The landing lanterns", "ask": "Night post cannot land. Light all five landing lanterns", "clue": {"at": Vector3(20, 0, -172), "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[0, 2], [1, 3], [2, 3, 4], [0, 3], [4, 1, 0]], "solve": [0, 3, 4], "spots": [
		{"at": Vector3(10, 0, -180), "prompt": "[E]  Turn the first lantern", "speaker": "First lantern", "line": "The shutter swings, and somewhere else another one does too."},
		{"at": Vector3(28, 0, -184), "prompt": "[E]  Turn the second lantern", "speaker": "Second lantern", "line": "Click. A rope pulls tight overhead."},
		{"at": Vector3(44, 0, -177), "prompt": "[E]  Turn the third lantern", "speaker": "Third lantern", "line": "Warm light, or none. Either way it moved something."},
		{"at": Vector3(52, 0, -172), "prompt": "[E]  Turn the fourth lantern", "speaker": "Fourth lantern", "line": "An owl hoots once, approving or not."},
		{"at": Vector3(37, 0, -159), "prompt": "[E]  Turn the fifth lantern", "speaker": "Fifth lantern", "line": "The pulley squeaks all the way up."},
	]},
	"tubes": {"done": TUBES, "ordered": false, "kind": "weave", "title": "The post tubes", "ask": "The pneumatic post is jammed. Get air through all five tubes", "clue": {"at": Vector3(440, 0, 4), "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[0, 1, 3], [1, 2], [2, 0], [3, 2, 4], [4, 0]], "solve": [0, 2, 4], "spots": [
		{"at": Vector3(432, 0, 8), "prompt": "[E]  Turn the first valve", "speaker": "First valve", "line": "Fwump. A parcel moves somewhere overhead."},
		{"at": Vector3(456, 0, 6), "prompt": "[E]  Turn the second valve", "speaker": "Second valve", "line": "A long sigh of air."},
		{"at": Vector3(456, 0, 36), "prompt": "[E]  Turn the third valve", "speaker": "Third valve", "line": "Something rattles, then thinks better of it."},
		{"at": Vector3(408, 0, 50), "prompt": "[E]  Turn the fourth valve", "speaker": "Fourth valve", "line": "A rat looks out of the pipe end and goes back in."},
		{"at": Vector3(392, 0, 3), "prompt": "[E]  Turn the fifth valve", "speaker": "Fifth valve", "line": "The whole line hums."},
	]},
	"marks": {"done": MARKS, "ordered": true, "kind": "trail", "title": "Small chalk marks", "ask": "Rook chalks low on walls. Follow the marks to where Rook waits", "spots": [
		{"at": Vector3(462, 0, -20), "prompt": "[E]  Find the first mark", "speaker": "A chalk mark", "line": "An arrow at ankle height, and a drawing of a biscuit."},
		{"at": Vector3(420, 0, -51), "prompt": "[E]  Find the next mark", "speaker": "A chalk mark", "line": "NOT THIS WAY, and under it, later: ALL RIGHT, THIS WAY."},
		{"at": Vector3(371, 0, -39), "prompt": "[E]  Find the next mark", "speaker": "A chalk mark", "line": "A tiny map of the street, with every loose stone on it."},
		{"at": Vector3(365, 0, 40), "prompt": "[E]  Find the next mark", "speaker": "A chalk mark", "line": "Two stick figures, one tall with a bell, one small with a spade."},
		{"at": Vector3(404, 0, 52), "prompt": "[E]  Find the last mark", "speaker": "A last mark", "line": "\"If you got this far you will do,\" it says. It is signed with a whiskered R."},
	]},
	"grates": {"done": GRATES, "ordered": false, "kind": "weave", "title": "The warm-air grates", "ask": "The air under the roots has gone stale. Open all five grates", "clue": {"at": Vector3(749, 0, 297), "region": "underroot_refuge", "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[0, 2], [1, 3], [2, 3, 4], [0, 3], [4, 1, 0]], "solve": [0, 3, 4], "spots": [
		{"at": Vector3(736, 0, 304), "region": "underroot_refuge", "prompt": "[E]  Turn the moss grate", "speaker": "Moss grate", "line": "It grinds round. A draught starts up, or stops."},
		{"at": Vector3(654, 0, 302), "region": "underroot_landing", "prompt": "[E]  Turn the clay grate", "speaker": "Clay grate", "line": "Warm air smelling of bread."},
		{"at": Vector3(748, 0, 398), "region": "underroot_lumenwater", "prompt": "[E]  Turn the slate grate", "speaker": "Slate grate", "line": "Mist curls off the water."},
		{"at": Vector3(848, 0, 300), "region": "underroot_hushbell", "prompt": "[E]  Turn the iron grate", "speaker": "Iron grate", "line": "It booms once, very politely."},
		{"at": Vector3(946, 0, 300), "region": "underroot_accord", "prompt": "[E]  Turn the root grate", "speaker": "Root grate", "line": "The leaves on the shelf stir."},
	]},
	"horns": {"done": HORNS, "ordered": false, "kind": "weave", "title": "The watch horns", "ask": "The five watch horns must sound together before the crossing", "clue": {"at": Vector3(1300, 0, 390), "prompt": "[E]  Read the chalked note", "speaker": "A chalked note", "line": "Each one you touch also turns some of the others. Get them all going at once; nothing can go wrong for good."}, "flips": [[0, 1, 3], [1, 2], [2, 0], [3, 2, 4], [4, 0]], "solve": [0, 2, 4], "spots": [
		{"at": Vector3(1270, 0, 398), "prompt": "[E]  Turn the reed horn", "speaker": "Reed horn", "line": "A low note rolls over the grass."},
		{"at": Vector3(1290, 0, 426), "prompt": "[E]  Turn the shell horn", "speaker": "Shell horn", "line": "It answers from the far side."},
		{"at": Vector3(1326, 0, 404), "prompt": "[E]  Turn the tin horn", "speaker": "Tin horn", "line": "Sharp and cheerful."},
		{"at": Vector3(1338, 0, 378), "prompt": "[E]  Turn the wood horn", "speaker": "Wood horn", "line": "Deep, like a sleepy cow."},
		{"at": Vector3(1302, 0, 374), "prompt": "[E]  Turn the clay horn", "speaker": "Clay horn", "line": "A small round hoot."},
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
	"table_ask": {"done": "chimecross_table_asked", "ordered": false, "title": "The long table", "ask": "Mina has something to ask about the first supper after rain", "spots": [
		{"at": Vector3(2, 0, -2), "prompt": "[E]  Ask Mina about the long table", "speaker": "Mina, Lantern Keeper", "line": "\"Ask Tansy, Copper and Reed what they remember. Each of them swears they know the important part.\"", "pages": [["Mina, Lantern Keeper", "\"There you are. Stand still a moment, I need somebody who isn't already carrying something.\""], ["Mina, Lantern Keeper", "\"After a dry spell ends, Chimecross eats outside. One long table. Everybody.\""], ["Mina, Lantern Keeper", "\"It hasn't been done since I was small enough to sit under it.\""], ["Mina, Lantern Keeper", "\"I remember feet. A great many feet, and somebody's bread falling past my nose.\""], ["Mina, Lantern Keeper", "\"That is not enough to run a supper on.\""], ["Mina, Lantern Keeper", "\"Wren would know. Wren says the village should remember it without being told.\""], ["Mina, Lantern Keeper", "\"Which is very wise, and no help with the chairs.\""], ["Mina, Lantern Keeper", "\"Ask Tansy, Copper and Reed what they remember. Each of them swears they know the important part.\""]]},
	]},
	"table_memories": {"done": "chimecross_table_memories", "ordered": false, "title": "Three memories", "ask": "Gather what Tansy, Copper and Reed remember of the supper", "spots": [
		{"at": Vector3(20, 0, 8), "prompt": "[E]  Hear what Tansy remembers", "speaker": "Tansy, Bellsmith", "line": "\"Ring it hot, not cold. Write that down, or don't, but don't let Copper ring it.\"", "pages": [["Tansy, Bellsmith", "\"The long table? It starts with a bell. Not the big one.\""], ["Tansy, Bellsmith", "Tansy rummages under the bench and comes up with a hand bell the colour of an old penny."], ["Tansy, Bellsmith", "\"This one. My teacher rang it once, and only once, when the food was still too hot to eat.\""], ["Tansy, Bellsmith", "\"So you'd sit, and you'd wait, and you'd have to talk to whoever was next to you.\""], ["Tansy, Bellsmith", "\"That was the whole trick of it. Folk who had not spoken since spring, stuck beside a cooling pie.\""], ["Tansy, Bellsmith", "\"I've polished it every year. Never said why. Nobody asked a bellsmith why they polish a bell.\""], ["Tansy, Bellsmith", "\"Ring it hot, not cold. Write that down, or don't, but don't let Copper ring it.\""]]},
		{"at": Vector3(16, 0, 26), "prompt": "[E]  Hear what Copper remembers", "speaker": "Copper, Market Runner", "line": "Copper is already shifting from foot to foot. \"There. Done. I've got eleven errands and you've got bread to think about.\"", "pages": [["Copper, Market Runner", "\"Right. Important part. Listen, because I only stand still for important parts.\""], ["Copper, Market Runner", "\"Bread goes round to the left. Never across. You never reach over somebody.\""], ["Copper, Market Runner", "\"And you don't take the heel. The heel goes to the end of the table.\""], ["Copper, Market Runner", "\"Why? I was five. I thought it was because the end of the table had done something wrong.\""], ["Copper, Market Runner", "\"My gran sat me on the bench and said no. The end is where the latest come.\""], ["Copper, Market Runner", "\"Somebody running in from the far field. Somebody who had one more thing to do. They get the heel, because it stays good longest.\""], ["Copper, Market Runner", "Copper is already shifting from foot to foot. \"There. Done. I've got eleven errands and you've got bread to think about.\""]]},
		{"at": Vector3(-9, 0, -10), "prompt": "[E]  Hear what Reed remembers", "speaker": "Reed, Chorling Tamer", "line": "\"Wren used to lay one place more than there were people,\" Reed adds. \"Ask about that carefully. Or don't ask.\"", "pages": [["Reed, Chorling Tamer", "\"Softly, please. The little ones have only just settled.\""], ["Reed, Chorling Tamer", "\"The supper? I remember the Chorlings got there first. They always did.\""], ["Reed, Chorling Tamer", "\"They'd line up along the bench before a single plate was out, very solemn.\""], ["Reed, Chorling Tamer", "\"Somebody would hum, and they would try to hum it back, and get it wrong, and try again.\""], ["Reed, Chorling Tamer", "\"There was no proper song. It was whatever the person at the middle of the table started.\""], ["Reed, Chorling Tamer", "\"One year it was a washing song. Very rude words. Everyone sang it beautifully.\""], ["Reed, Chorling Tamer", "Your Chorling leans against your boot and tries a note, to see if this is the moment. Not yet."], ["Reed, Chorling Tamer", "\"Wren used to lay one place more than there were people,\" Reed adds. \"Ask about that carefully. Or don't ask.\""]]},
	]},
	"table_lay": {"done": "chimecross_table_laid", "ordered": false, "title": "Laying the table", "ask": "Lay the long table in the order of Copper's gran's saying", "kind": "puzzle", "clue": {"at": Vector3(2, 0, -2), "prompt": "[E]  Read what Mina scribbled", "speaker": "Mina, Lantern Keeper", "line": "\"Gran's saying, as near as Copper has it: Somewhere to sit, then light to see, then bread to share, and the bell when all is hot.\""}, "order": [3, 2, 1, 0], "spots": [
		{"at": Vector3(34, 0, 18), "prompt": "[E]  Set down the hand bell", "speaker": "Tansy, Bellsmith", "line": "You set the little bell at the middle, where an arm can find it."},
		{"at": Vector3(16, 0, 26), "prompt": "[E]  Set out the bread", "speaker": "Copper, Market Runner", "line": "Round loaves, heels and all, leaning against one another."},
		{"at": Vector3(20, 0, 8), "prompt": "[E]  Stand the lanterns", "speaker": "Mina, Lantern Keeper", "line": "Mina hands up lanterns. You space them so nobody eats in the dark."},
		{"at": Vector3(2, 0, 8), "prompt": "[E]  Pull up the benches", "speaker": "Reed, Chorling Tamer", "line": "The benches go last. Two Chorlings are sitting on one before it touches the ground."},
	]},
	"table_seat": {"done": "chimecross_table_place", "ordered": false, "title": "The place more", "ask": "Someone remembers one place more. Hear two views of it", "decide": "Tell Mina how to lay the extra place", "spots": [
		{"at": Vector3(20, 0, 8), "prompt": "[E]  Ask Tansy about the extra place", "speaker": "Tansy, Bellsmith", "line": "\"A plate that's waiting says: we counted you. I like that. I like a thing that's counted.\"", "pages": [["Tansy, Bellsmith", "\"One place more. Yes.\""], ["Tansy, Bellsmith", "\"My teacher said it was for whoever was still on the road. You lay it so they're not late.\""], ["Tansy, Bellsmith", "\"A plate that's waiting says: we counted you. I like that. I like a thing that's counted.\""]]},
		{"at": Vector3(-9, 0, -10), "prompt": "[E]  Ask Reed about the extra place", "speaker": "Reed, Chorling Tamer", "line": "\"A place for anybody gets sat in. Nearly always by a child who has lost their own.\"", "pages": [["Reed, Chorling Tamer", "\"Mine says different. It was for anyone hungry who turned up. No name on it.\""], ["Reed, Chorling Tamer", "\"A place kept for one person stays empty if they don't come. That's a long evening to look at it.\""], ["Reed, Chorling Tamer", "\"A place for anybody gets sat in. Nearly always by a child who has lost their own.\""]]},
	], "choices": [
		{"id": "road", "at": Vector3(2, 0, 8), "prompt": "[E]  Lay it for whoever is still on the road", "speaker": "Mina, Lantern Keeper", "line": "You lay a plate and turn the cup upside down, to keep it clean until it is wanted."},
		{"id": "open", "at": Vector3(2, 0, -2), "prompt": "[E]  Lay it for anyone who turns up hungry", "speaker": "Mina, Lantern Keeper", "line": "You lay a plate and put the heel of a loaf on it, where anyone can see it is allowed."},
	]},
	"table_supper": {"done": "chimecross_table_supper", "ordered": false, "title": "The first supper", "ask": "The table is laid. Sit down with everyone", "spots": [
		{"at": Vector3(2, 0, 8), "prompt": "[E]  Sit down to supper", "speaker": "Narrator", "line": "\"Keep laying it,\" Wren says, when the bread has gone round. \"Don't make it a solemn thing. Just keep laying it.\"", "pages": [["Narrator", "The pies are far too hot. Tansy rings the little bell once."], ["Narrator", "Nobody can eat, so there is nothing for it but talk."], ["Narrator", "Copper tells the whole bench about a goose. Mina corrects the goose. Reed stops two Chorlings climbing into the jam."], ["Elder Wren", "Wren arrives when the steam has thinned, and stands a long moment looking at the far end."], ["Elder Wren", "\"Who laid that?\""], ["Mina, Lantern Keeper", "\"We did. All of us, mostly the Bellkeeper.\""], ["Elder Wren", "Wren sits down beside the place more, not in it."], ["Elder Wren", "\"I laid one of those for a long while. For one person. Then there was a year I couldn't, and then it was easier not to have the supper at all.\""], ["Elder Wren", "\"Nobody made me say why. That was kind. It was also how it got forgotten.\""], ["Narrator", "Someone at the middle of the table starts a song. It is the washing song."], ["Elder Wren", "Wren closes their eyes. By the second verse, one finger is keeping time on the table."], ["Elder Wren", "\"Keep laying it,\" Wren says, when the bread has gone round. \"Don't make it a solemn thing. Just keep laying it.\""]]},
	]},
	"night_ask": {"done": "underroot_night_asked", "ordered": false, "title": "The night shift", "ask": "A nurse in the refuge needs a pair of hands tonight", "spots": [
		{"at": Vector3(741, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Speak with Nurse Saffra", "speaker": "Nurse Saffra", "line": "\"The slate matters most. I can't remember the order of things, and I'm not guessing with eggs.\"", "pages": [["Nurse Saffra", "\"Close the door gently. No, there isn't one. Just walk as if there were.\""], ["Nurse Saffra", "A salamander with rolled sleeves sits beside a low shelf of eggs, each in its own nest of felt."], ["Nurse Saffra", "\"Seven of them. Seven, and the night rota has one name on it, and it's mine, and it has been mine since the last moon.\""], ["Nurse Saffra", "\"I'm not complaining. I'm falling asleep, which is different, and worse.\""], ["Nurse Saffra", "\"We used to have a proper shift. Somebody to warm, somebody to turn, somebody to sit and hum.\""], ["Nurse Saffra", "\"Then everyone had one more urgent thing. You know how urgent things are. They don't stop to be born.\""], ["Nurse Saffra", "\"Will you help me put a night together? Just one. If there's one, there can be another.\""], ["Nurse Saffra", "\"Fetch the deep blanket from the landing, the river stones from the water, and the old rota slate from the Accord hall.\""], ["Nurse Saffra", "\"The slate matters most. I can't remember the order of things, and I'm not guessing with eggs.\""]]},
	]},
	"night_gather": {"done": "underroot_night_gathered", "ordered": false, "title": "What a night needs", "ask": "Fetch the blanket, the river stones and the old rota slate", "spots": [
		{"at": Vector3(650, 0, 306), "region": "underroot_landing", "prompt": "[E]  Ask for the deep blanket", "speaker": "Ollen, pipe-fitter", "line": "\"Tell Saffra I'll take the small hours if she asks me to my face. She never asks. She just looks tired at people.\"", "pages": [["Ollen, pipe-fitter", "\"The blanket? It's been propping the landing hatch for a year. Don't look at me like that. It's a very good hatch prop.\""], ["Ollen, pipe-fitter", "Ollen shakes it out. A small cloud of grit, one button and a pressed flower come free."], ["Ollen, pipe-fitter", "\"My mother stitched the corner. See, where it goes a different colour. Ran out of the grey.\""], ["Ollen, pipe-fitter", "\"Tell Saffra I'll take the small hours if she asks me to my face. She never asks. She just looks tired at people.\""]]},
		{"at": Vector3(762, 0, 392), "region": "underroot_lumenwater", "prompt": "[E]  Gather river stones", "speaker": "An apprentice", "line": "\"If I lend it to the eggs, do I get it back?\" You nod. The apprentice considers the nod for a long moment, then hands it over.", "pages": [["An apprentice", "\"Smooth ones only. The sharp ones think they're important.\""], ["An apprentice", "An apprentice kneels in the shallows with you, turning stones over and discarding most of them."], ["An apprentice", "\"These came out of me, this one.\" A stone the size of a fist. \"Well. I found it. When I was small. It's been warm ever since I decided it was.\""], ["An apprentice", "\"If I lend it to the eggs, do I get it back?\" You nod. The apprentice considers the nod for a long moment, then hands it over."]]},
		{"at": Vector3(940, 0, 305), "region": "underroot_accord", "prompt": "[E]  Find the rota slate", "speaker": "The rota slate", "line": "Down one edge, in careful small letters: \"If you are the only one, wake somebody. This is not failing. This is the rota.\"", "pages": [["The rota slate", "The slate hangs behind a stack of ledgers, wiped and written over so often that its face is soft."], ["The rota slate", "Old names show faintly under newer ones. Beside each: WARM, TURN, HUM, SIT."], ["The rota slate", "Down one edge, in careful small letters: \"If you are the only one, wake somebody. This is not failing. This is the rota.\""]]},
	]},
	"night_round": {"done": "underroot_night_round", "ordered": true, "title": "Knocking on doors", "ask": "Ask around for the night, in the order written on the slate", "kind": "trail", "spots": [
		{"at": Vector3(658, 0, 294), "region": "underroot_landing", "prompt": "[E]  Ask for someone to warm", "speaker": "Ollen, pipe-fitter", "line": "\"Fine. First watch. But somebody tells her it was my idea.\"", "pages": [["Ollen, pipe-fitter", "\"Warm? I fix warm. I'm warm professionally.\" Ollen hears themselves and sighs."], ["Ollen, pipe-fitter", "\"Fine. First watch. But somebody tells her it was my idea.\""]]},
		{"at": Vector3(740, 0, 405), "region": "underroot_lumenwater", "prompt": "[E]  Ask for someone to turn", "speaker": "A grandmother", "line": "She is already looking for her shawl.", "pages": [["A grandmother", "\"Turning eggs. A quarter at a time, always the same way, and you mark the top with chalk so you know.\""], ["A grandmother", "\"I did it for years. Then people stopped asking, and I took it they had somebody better.\""], ["A grandmother", "She is already looking for her shawl."]]},
		{"at": Vector3(841, 0, 294), "region": "underroot_hushbell", "prompt": "[E]  Ask for someone to hum", "speaker": "Fen, a rat runner", "line": "You say it will do. Fen looks enormously pleased and starts rehearsing under their breath.", "pages": [["Fen, a rat runner", "\"I'm not from down here,\" says the runner. \"I only know upstairs songs. Counting songs. One about a lost glove.\""], ["Fen, a rat runner", "\"Will that do? It's a long glove song. It has nine verses and the glove is never found.\""], ["Fen, a rat runner", "You say it will do. Fen looks enormously pleased and starts rehearsing under their breath."]]},
		{"at": Vector3(940, 0, 305), "region": "underroot_accord", "prompt": "[E]  Ask for someone to sit", "speaker": "An apprentice", "line": "\"Oh,\" says the apprentice. \"I'm very good at that. Nobody's ever wanted it before.\"", "pages": [["An apprentice", "\"Sit? Just sit?\""], ["An apprentice", "\"I can't warm, I drop things. I can't turn, I lose count. I definitely can't hum.\""], ["An apprentice", "You point at the word on the slate. SIT."], ["An apprentice", "\"Oh,\" says the apprentice. \"I'm very good at that. Nobody's ever wanted it before.\""]]},
	]},
	"night_stones": {"done": "underroot_night_stones", "ordered": false, "title": "Stones in the felt", "ask": "Bed the four stones as the slate says", "kind": "puzzle", "clue": {"at": Vector3(762, 0, 392), "region": "underroot_lumenwater", "prompt": "[E]  Read the slate's small print", "speaker": "The rota slate", "line": "\"Flat before round. Round before speckled. A borrowed stone goes in last, so it is first out.\""}, "order": [1, 0, 2, 3], "spots": [
		{"at": Vector3(741, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Bed the round stone", "speaker": "Nurse Saffra", "line": "Round stone, under the middle egg. Saffra watches your hands, not the egg."},
		{"at": Vector3(746, 0, 308), "region": "underroot_refuge", "prompt": "[E]  Bed the flat stone", "speaker": "Nurse Saffra", "line": "Flat stone, along the back. It takes the chill off the wall."},
		{"at": Vector3(762, 0, 310), "region": "underroot_refuge", "prompt": "[E]  Bed the speckled stone", "speaker": "Nurse Saffra", "line": "Speckled stone, by the littlest egg. The egg settles toward it."},
		{"at": Vector3(650, 0, 306), "region": "underroot_landing", "prompt": "[E]  Bed the apprentice's stone", "speaker": "Nurse Saffra", "line": "The apprentice's stone goes where it can be seen, so it can be asked for back."},
	]},
	"night_draught": {"done": "underroot_night_draught", "ordered": false, "title": "The draught", "ask": "Something cold is creeping along the passage. Turn it back", "kind": "hold", "spots": [
		{"at": Vector3(856, 0, 308), "region": "underroot_hushbell", "prompt": "[E]  Stand in the draught", "speaker": "Narrator", "line": "The cold gives up and goes back where it came from. Behind you, Fen has not missed a single verse.", "waves": [["snarl", "shrill"], ["knell", "shrill", "snarl"]]},
	]},
	"night_watch": {"done": "underroot_night_watch", "ordered": false, "title": "The small hours", "ask": "Saffra will not sleep. Hear two views of it", "decide": "Tell Saffra how the small hours will go", "spots": [
		{"at": Vector3(658, 0, 294), "region": "underroot_landing", "prompt": "[E]  Ask Ollen about Saffra", "speaker": "Ollen, pipe-fitter", "line": "\"She'll be cross. She'll be cross and rested, which is a kind of cross I can live with.\"", "pages": [["Ollen, pipe-fitter", "\"Make her sleep. Properly. Far end of the refuge, blanket over her head, nobody wakes her for anything short of a crack in a shell.\""], ["Ollen, pipe-fitter", "\"She'll be cross. She'll be cross and rested, which is a kind of cross I can live with.\""]]},
		{"at": Vector3(740, 0, 405), "region": "underroot_lumenwater", "prompt": "[E]  Ask the grandmother about Saffra", "speaker": "A grandmother", "line": "\"Let her nod in the chair where she can hear them. She'll drop off when she believes us, not before.\"", "pages": [["A grandmother", "\"She won't sleep if you send her off. She'll lie there listening, the worst rest there is.\""], ["A grandmother", "\"Let her nod in the chair where she can hear them. She'll drop off when she believes us, not before.\""]]},
	], "choices": [
		{"id": "far", "at": Vector3(741, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Send her to the far end to sleep", "speaker": "Nurse Saffra", "line": "\"All right,\" says Saffra, and argues for quite a while on the way there, and is asleep before the end of a sentence."},
		{"id": "chair", "at": Vector3(746, 0, 308), "region": "underroot_refuge", "prompt": "[E]  Give her the chair beside the shelf", "speaker": "Nurse Saffra", "line": "\"I'll just rest my eyes,\" says Saffra, in the chair, one hand on the felt. You all agree that this is what she is doing."},
	]},
	"night_hatch": {"done": "underroot_night_hatched", "ordered": false, "title": "Toward morning", "ask": "Sit out the last of the night", "spots": [
		{"at": Vector3(741, 0, 294), "region": "underroot_refuge", "prompt": "[E]  Sit with the eggs", "speaker": "Narrator", "line": "The apprentice writes five names. Then, after some thought, adds yours at the bottom, with SIT beside it.", "pages": [["Narrator", "Down here nobody sees the morning. The pipes change their note, and that is morning."], ["Narrator", "Ollen is asleep upright. The grandmother turns the last egg a quarter and marks it."], ["Fen, a rat runner", "\"Verse nine,\" whispers Fen. \"Still no glove.\""], ["Narrator", "One egg rocks. Everyone stops breathing, politely."], ["An apprentice", "\"I saw it,\" says the apprentice, who has been sitting, and watching, and doing nothing else for hours. \"I saw it first.\""], ["Narrator", "A very small nose comes out, followed by a great deal of indignation."], ["Nurse Saffra", "\"Well, hello,\" says Saffra, in a voice none of you has heard from her."], ["Nurse Saffra", "She holds the new one to the felt and looks along the shelf, then along the row of people."], ["Nurse Saffra", "\"Write them down,\" she says. \"On the slate. All of them. So that tomorrow I know who to wake.\""], ["Narrator", "The apprentice writes five names. Then, after some thought, adds yours at the bottom, with SIT beside it."]]},
	]},
	"scout_ask": {"done": "plains_scout_asked", "ordered": false, "title": "One bowl still full", "ask": "The watch cook is holding a bowl for someone", "spots": [
		{"at": Vector3(1300, 0, 416), "prompt": "[E]  Speak with the watch cook", "speaker": "Teasel, watch cook", "line": "\"Start where the round starts. And if you find them looking at a beetle, you needn't tell me how long they'd been at it.\"", "pages": [["Teasel, watch cook", "\"Sit, eat, don't look at that bowl.\""], ["Teasel, watch cook", "A fox in a floury apron puts a lid on a full bowl and then, a moment later, takes it off to check it."], ["Teasel, watch cook", "\"Burdock. Youngest on the rounds. Due in at dusk, and it's well past what I'd call dusk.\""], ["Teasel, watch cook", "\"Now. A scout being late is nothing. Scouts are late. They find a beetle.\""], ["Teasel, watch cook", "\"If I ring the alarm for a beetle, the whole watch turns out, and Burdock never lives it down, and next time they hurry home past something they should have looked at.\""], ["Teasel, watch cook", "\"So it isn't an alarm. It's just you, going for a walk, in the direction of my supper getting cold.\""], ["Teasel, watch cook", "\"Every scout leaves signs. Knotted grass, a turned stone. Ours are taught young.\""], ["Teasel, watch cook", "\"Start where the round starts. And if you find them looking at a beetle, you needn't tell me how long they'd been at it.\""]]},
	]},
	"scout_signs": {"done": "plains_scout_signs", "ordered": true, "title": "Signs in the grass", "ask": "Follow the signs a scout would leave", "kind": "trail", "spots": [
		{"at": Vector3(1268, 0, 378), "prompt": "[E]  Look at the knotted grass", "speaker": "Narrator", "line": "Someone has practised this knot a great many times.", "pages": [["Narrator", "Three blades tied together, tidy and tight. A scout's knot: ALL WELL, GOING ON."], ["Narrator", "Someone has practised this knot a great many times."]]},
		{"at": Vector3(1296, 0, 424), "prompt": "[E]  Look at the turned stone", "speaker": "Narrator", "line": "So there was a beetle.", "pages": [["Narrator", "A flat stone, dark side up, set on the path: STOPPED HERE. SAW SOMETHING."], ["Narrator", "Beside it, scratched small: a shape with a great many legs."], ["Narrator", "So there was a beetle."]]},
		{"at": Vector3(1342, 0, 422), "prompt": "[E]  Look at the bent reed", "speaker": "Narrator", "line": "Under it, not a sign at all, a paw print going off fast, and a second one, deeper. Somebody turned in a hurry.", "pages": [["Narrator", "A reed folded over toward the far lamps: CHANGED ROUTE."], ["Narrator", "Under it, not a sign at all, a paw print going off fast, and a second one, deeper. Somebody turned in a hurry."]]},
		{"at": Vector3(1322, 0, 376), "prompt": "[E]  Look at the ring of pebbles", "speaker": "Narrator", "line": "A scout who scratches out YET is a scout who is being brave at you.", "pages": [["Narrator", "A ring of pebbles with one missing: NEED NOTHING YET."], ["Narrator", "The last word has been scratched out and left out. NEED NOTHING."], ["Narrator", "A scout who scratches out YET is a scout who is being brave at you."]]},
	]},
	"scout_whistle": {"done": "plains_scout_whistle", "ordered": false, "title": "The watch whistle", "ask": "Sound the four call stones the way the watch song goes", "kind": "puzzle", "clue": {"at": Vector3(1300, 0, 416), "prompt": "[E]  Ask how the call goes", "speaker": "Teasel, watch cook", "line": "\"It's a children's one. Buzz before low, low before round, and high goes last, so it can carry.\""}, "order": [2, 0, 3, 1], "spots": [
		{"at": Vector3(1262, 0, 386), "prompt": "[E]  Blow the low stone", "speaker": "Narrator", "line": "A low hoot goes out over the grass."},
		{"at": Vector3(1342, 0, 398), "prompt": "[E]  Blow the high stone", "speaker": "Narrator", "line": "A high pipe, sharp enough to wake a cricket."},
		{"at": Vector3(1282, 0, 376), "prompt": "[E]  Blow the split stone", "speaker": "Narrator", "line": "It buzzes like a cross bee. That is what it is meant to do."},
		{"at": Vector3(1322, 0, 422), "prompt": "[E]  Blow the round stone", "speaker": "Narrator", "line": "A soft round note. Far off, very faintly, something whistles back."},
	]},
	"scout_hold": {"done": "plains_scout_hold", "ordered": false, "title": "Between you and the whistle", "ask": "Discords sit between you and the answering whistle. Clear the way", "kind": "hold", "spots": [
		{"at": Vector3(1306, 0, 382), "prompt": "[E]  Clear the way through", "speaker": "Narrator", "line": "The grass lies open. The whistle comes again, closer, and a little wobbly.", "waves": [["shrill", "snarl"], ["knell", "shrill", "shrill"], ["snarl", "knell"]]},
	]},
	"scout_found": {"done": "plains_scout_found", "ordered": false, "title": "Burdock", "ask": "Go to the answering whistle", "spots": [
		{"at": Vector3(1262, 0, 386), "prompt": "[E]  Look behind the leaning post", "speaker": "Burdock, young scout", "line": "\"Oh,\" says Burdock, in a much smaller voice. \"Oh. All right. Help me up.\"", "pages": [["Burdock, young scout", "\"I'm not lost,\" says somebody, immediately, from behind the post."], ["Narrator", "A young fox sits with one ankle stretched out in front of them and a cart lamp in their lap."], ["Burdock, young scout", "\"I'm positioned. I'm positioned here on purpose, since I can't position anywhere else.\""], ["Burdock, young scout", "\"There was a family with a cart, going round by the foxes. Their lamp went out. I gave them mine and took theirs to mend.\""], ["Burdock, young scout", "\"Then there was a beetle. I want to be honest about the beetle.\""], ["Burdock, young scout", "\"Then it got dark, because I didn't have a lamp, because I'd given it away, and I found a hole with my foot.\""], ["Burdock, young scout", "\"I could have blown the alarm. But then everybody comes. And everybody knows.\""], ["Narrator", "You sit down beside them. After a while Burdock stops being positioned and leans."], ["Burdock, young scout", "\"Was Teasel worried?\" You think of the lid going on the bowl, and off again."], ["Burdock, young scout", "\"Oh,\" says Burdock, in a much smaller voice. \"Oh. All right. Help me up.\""]]},
	]},
	"scout_book": {"done": "plains_scout_book", "ordered": false, "title": "What goes in the book", "ask": "The watch book wants a line about tonight. Hear two views", "decide": "Tell the watch what to write", "spots": [
		{"at": Vector3(1318, 0, 376), "prompt": "[E]  Ask the post keeper", "speaker": "The post keeper", "line": "\"Not to shame anyone. So the next young one reads that somebody else sat in the dark not wanting to make a fuss, and that the watch would have come.\"", "pages": [["The post keeper", "\"Write it all. Late, lamp given away, ankle, no alarm.\""], ["The post keeper", "\"Not to shame anyone. So the next young one reads that somebody else sat in the dark not wanting to make a fuss, and that the watch would have come.\""]]},
		{"at": Vector3(1276, 0, 420), "prompt": "[E]  Ask Rowan", "speaker": "Rowan", "line": "\"The rest belongs to Burdock. They can tell it when it's funny. It will be funny in about a week.\"", "pages": [["Rowan", "\"Write what the next watch needs: a family passed with a poor lamp. Check the track.\""], ["Rowan", "\"The rest belongs to Burdock. They can tell it when it's funny. It will be funny in about a week.\""]]},
	], "choices": [
		{"id": "whole", "at": Vector3(1296, 0, 424), "prompt": "[E]  Write the whole night down", "speaker": "The watch book", "line": "Burdock takes the pen and writes it in their own paw, beetle included, and underlines NEXT TIME BLOW THE ALARM."},
		{"id": "brief", "at": Vector3(1342, 0, 422), "prompt": "[E]  Write only what the watch needs", "speaker": "The watch book", "line": "Rowan writes one line about the cart and leaves the space below it empty. Burdock looks at the space for a long time."},
	]},
	"scout_fire": {"done": "plains_scout_fire", "ordered": false, "title": "The bowl", "ask": "Bring Burdock back to the fire", "spots": [
		{"at": Vector3(1300, 0, 416), "prompt": "[E]  Come in to the fire", "speaker": "Narrator", "line": "Burdock is asleep before the last one. The bowl is empty.", "pages": [["Narrator", "Teasel does not look up as you come in. Teasel is very busy with a perfectly clean pot."], ["Teasel, watch cook", "\"Oh, you're back, are you. I hadn't noticed the time.\""], ["Narrator", "The bowl is in Burdock's lap before they have finished sitting down. It is still warm. It has been warmed more than once."], ["Burdock, young scout", "\"I gave a family my lamp,\" says Burdock, into the bowl."], ["Teasel, watch cook", "Teasel's ladle stops. \"Good,\" says Teasel. \"That's what it's for.\""], ["Rowan", "\"Next time you give away a light,\" says Rowan, \"you take someone's arm.\""], ["Narrator", "Someone starts the whistle song, badly. By the second time round, the far posts answer, one after another, out across the dark."], ["Narrator", "Burdock is asleep before the last one. The bowl is empty."]]},
	]},
	"scout_lamp": {"done": "plains_scout_lamp", "ordered": false, "title": "The borrowed lamp", "ask": "Morning. Burdock has something to ask", "spots": [
		{"at": Vector3(1300, 0, 416), "prompt": "[E]  Hear Burdock out", "speaker": "Burdock, young scout", "line": "\"Ask politely at each. Say what you're carrying before you say what you want.\"", "pages": [["Burdock, young scout", "\"I mended it.\" Burdock holds up the cart lamp. It has a new wick and a lot of extra string."], ["Burdock, young scout", "\"It's theirs. They've got mine. That's not how a lamp is supposed to stay.\""], ["Burdock, young scout", "\"And I can't walk that far on this foot, and Teasel says if I try they'll sit on me.\""], ["Teasel, watch cook", "\"I will, too.\""], ["Rowan", "\"They went round by the foxes,\" says Rowan. \"That's not one place. There's more than one fire out there, and they don't all keep the same manners. One council, mind, and one set of rules under it.\""], ["Rowan", "\"Ask politely at each. Say what you're carrying before you say what you want.\""]]},
	]},
	"scout_fires": {"done": "plains_scout_fires", "ordered": false, "title": "Other fires", "ask": "Ask at three fox fires which way the cart went", "spots": [
		{"at": Vector3(1282, 0, 376), "prompt": "[E]  Ask at the fire by the targets", "speaker": "A fox stringing a bow", "line": "\"They passed at first light. I had them in sight as far as the dry wash.\"", "pages": [["A fox stringing a bow", "The fox does not look up from the bowstring until it is exactly as they want it."], ["A fox stringing a bow", "\"A cart. Squeaks on the left side. One lamp that isn't theirs. Yes.\""], ["A fox stringing a bow", "\"We don't walk folk to places. We watch that nothing gets to them on the way. From over there. It's politer.\""], ["A fox stringing a bow", "\"They passed at first light. I had them in sight as far as the dry wash.\""]]},
		{"at": Vector3(1342, 0, 398), "prompt": "[E]  Ask at the fire with no smoke", "speaker": "A quick-pawed fox", "line": "\"Huh. They went past the leaning stone. I may have left them some bread. Don't spread that around.\"", "pages": [["A quick-pawed fox", "\"Before you ask: whatever's missing, I didn't, and if I did, I was looking after it.\""], ["A quick-pawed fox", "You hold up the lamp and say what it is first. The fox's ears come round."], ["A quick-pawed fox", "\"You're giving a lamp back. To people who aren't chasing you for it.\" The fox thinks about this for some time."], ["A quick-pawed fox", "\"Huh. They went past the leaning stone. I may have left them some bread. Don't spread that around.\""]]},
		{"at": Vector3(1322, 0, 422), "prompt": "[E]  Ask at the fire with the old tracker", "speaker": "An old hunter", "line": "\"Never minded. A counted fox is a missed fox, if it doesn't come home.\"", "pages": [["An old hunter", "\"Carts,\" says the old hunter. \"Everything leaves writing. A cart writes very large.\""], ["An old hunter", "\"We don't all share a supper. We do share a council, and its first rule: read each other's ground, and leave nobody out on it.\""], ["An old hunter", "\"Somebody else reads it, too. Look up, when you're following. Owls have been counting us longer than we've been counting days.\""], ["An old hunter", "\"Never minded. A counted fox is a missed fox, if it doesn't come home.\""]]},
	]},
	"scout_tally": {"done": "plains_scout_tally", "ordered": true, "title": "A tally on the posts", "ask": "The old posts carry small marks. Follow them after the cart", "kind": "trail", "spots": [
		{"at": Vector3(1268, 0, 378), "prompt": "[E]  Read the marks on the first post", "speaker": "Narrator", "line": "Beside each group, a little pointed ear.", "pages": [["Narrator", "Small neat strokes, high up, where a perching bird would reach. Five and a bar. Five and a bar."], ["Narrator", "Beside each group, a little pointed ear."]]},
		{"at": Vector3(1296, 0, 424), "prompt": "[E]  Read the marks on the second post", "speaker": "Narrator", "line": "Where one did not, somebody has waited a long while before drawing a small closed eye.", "pages": [["Narrator", "Going out on the left, coming back on the right. Most groups match."], ["Narrator", "Where one did not, somebody has waited a long while before drawing a small closed eye."]]},
		{"at": Vector3(1342, 0, 422), "prompt": "[E]  Read the marks on the third post", "speaker": "Narrator", "line": "Whoever kept this tally kept it through more seasons than one owl could.", "pages": [["Narrator", "The oldest marks are nearly worn away. There are more of them than there are of the new ones, by a great deal."], ["Narrator", "Whoever kept this tally kept it through more seasons than one owl could."]]},
		{"at": Vector3(1326, 0, 404), "prompt": "[E]  Read the marks on the last post", "speaker": "Narrator", "line": "Somewhere above, very high, something turns its head and goes on watching.", "pages": [["Narrator", "Today's line: one cart, three small, two tall, one lamp. The ink is still tacky."], ["Narrator", "Somewhere above, very high, something turns its head and goes on watching."]]},
	]},
	"scout_edge": {"done": "plains_scout_edge", "ordered": false, "title": "Where the posts stop", "ask": "Find the cart at the far end of the posts", "spots": [
		{"at": Vector3(1338, 0, 378), "prompt": "[E]  Go to the last post", "speaker": "The cart family's mother", "line": "Then you turn round, because someone is waiting to hear that they got here.", "pages": [["The cart family's mother", "\"Is that your lamp? No. It's ours. Look what's been done to it.\""], ["The cart family's mother", "She turns the lamp over, counting knots, and hands you Burdock's, trimmed and full."], ["The cart family's mother", "\"Tell the young one we got here. That's all anybody who lends a light wants to know.\""], ["Narrator", "The children are asleep in the cart. Past the wheel, the last post stands with nothing beyond it to point at."], ["The cart family's mother", "\"We stop here. Folk do.\""], ["Narrator", "The grass goes on. It goes on further than the posts, and further than the watch maps, which end in a tidy line."], ["The cart family's mother", "\"My mother said the land has an edge. My mother's mother said it has a door.\" She shrugs and pulls up the blanket."], ["Narrator", "Far out, something might be a light. It might be a low star. You watch it long enough to be unsure."], ["Narrator", "Then you turn round, because someone is waiting to hear that they got here."]]},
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
	if kind(id) == "weave":
		return "%s (%d of %d)." % [ACTIVITIES[id].ask, count(flags, id), ACTIVITIES[id].spots.size()]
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

## "trail", "puzzle", "weave", "hold", or "" for the talk-and-read activities.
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
	if flags.get("done", false) and not flags.get("chorus", false):
		for one in CHAPTER_ONE:
			if not done(flags, one):
				return one
	var willow: String = chain.willow_step(flags)
	if load("res://scripts/m24_finale.gd").complete(flags) and not chain.past_cloudgrove(flags) and ACTIVITIES.has(willow):
		return willow
	if game.vault_ready():
		var stage: int = game.vault_stage()
		var owed: Array = [["lamps"], ["night_ask", "night_gather", "night_round", "night_stones", "night_draught", "night_watch", "night_hatch", "valves", "names"], ["hushers", "grates", "voices"], ["hushers", "grates", "voices"]][stage] if stage >= 0 and stage < 4 else []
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

## Conservative spatial prefilter for _spot's per-frame prompt call.
## Only authored coordinates are indexed; live quest/choice state is never cached.
## Four-metre cells plus the radius-derived neighbour span cover the
## inclusive interaction radius even at negative coordinates and cell boundaries.
const PROMPT_CELL_SIZE := 4.0
static var _prompt_cells: Dictionary = {}

static func _prompt_cell(position: Vector3) -> Vector2i:
	return Vector2i(floori(position.x / PROMPT_CELL_SIZE), floori(position.z / PROMPT_CELL_SIZE))

static func _mark_prompt_site(position: Vector3) -> void:
	var cell := _prompt_cell(position)
	var span := ceili(RADIUS / PROMPT_CELL_SIZE)
	for dx in range(-span, span + 1):
		for dz in range(-span, span + 1):
			var key := cell + Vector2i(dx, dz)
			if not _prompt_cells.has(key):
				_prompt_cells[key] = []
			_prompt_cells[key].append(position)

static func _near_legwork_site(position: Vector3) -> bool:
	if not position.is_finite():
		return false
	# The index covers all sites, not an interaction grant. The exact 3D
	# prefilter only rejects when no site can match; open-spot order and gates remain below.
	if _prompt_cells.is_empty():
		for activity in ACTIVITIES.values():
			for row in activity.spots:
				_mark_prompt_site(row.at)
			if activity.has("clue"):
				_mark_prompt_site(activity.clue.at)
			for row in activity.get("choices", []):
				_mark_prompt_site(row.at)
	var cell := _prompt_cell(position)
	if not _prompt_cells.has(cell):
		return false
	for at in _prompt_cells[cell]:
		if position.distance_to(at) <= RADIUS:
			return true
	return false

## [activity id, spot row] in reach right now, or [].
static func _spot(game: Node) -> Array:
	if not is_instance_valid(game.player) or not _near_legwork_site(game.player.global_position):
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
	if kind(id) == "weave":
		return open + ACTIVITIES[id].spots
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
	if kind(id) == "weave":
		return _turn(game, id, row)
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
	if row.has("pages"):
		var scene: Array = row.pages.duplicate(true)
		var echo := echo_line(game.flags, id, row)
		if echo != "":
			scene[-1][1] += echo
		# Saved when the last page is closed, if the step is still owed.
		game.hud.show_scene(scene, func():
			if current(game) == id and row in open_spots(game.flags, id):
				_record(game, id, row))
		return true
	if _record(game, id, row):
		game.hud.show_dialog(row.speaker, str(row.line) + echo_line(game.flags, id, row))
	return true

## Writes one spot's progress. False, with a notice, if it could not be saved.
static func _record(game: Node, id: String, row: Dictionary) -> bool:
	var activity: Dictionary = ACTIVITIES[id]
	var added := []
	if row.has("id"):
		added = ["%s_%s" % [activity.done, row.id], activity.done]
	else:
		added = [key(id, activity.spots.find(row))]
		if count(game.flags, id) + 1 >= activity.spots.size() and not activity.has("choices"):
			added.append(activity.done)
	game.flags.chests.append_array(added)
	if not game.save_game():
		for k in added:
			game.flags.chests.erase(k)
		game._deny("That could not be saved. Please try again.")
		return false
	if kind(id) == "hold":
		clear(game)
	game.sfx.play("quest")
	refresh(game)
	return true

## Lamps, ropes and valves that turn their neighbours. Nothing is ever lost:
## every press can be pressed again.
static func _turn(game: Node, id: String, row: Dictionary) -> bool:
	var activity: Dictionary = ACTIVITIES[id]
	var chests: Array = game.flags.chests
	var before := chests.duplicate()
	for i in activity.flips[activity.spots.find(row)]:
		if key(id, i) in chests:
			chests.erase(key(id, i))
		else:
			chests.append(key(id, i))
	var lit := count(game.flags, id)
	if lit == activity.spots.size():
		chests.append(activity.done)
	if not game.save_game():
		chests.assign(before)
		game._deny("That could not be saved. Please try again.")
		return true
	game.sfx.play("quest")
	if done(game.flags, id):
		game.hud.show_dialog(str(row.speaker), "%s All %d together. That is it." % [row.line, lit])
	else:
		game.hud.toast("%s %d of %d going." % [row.line, lit, activity.spots.size()])
	refresh(game)
	return true

static func next_spot(flags: Dictionary, id: String) -> Dictionary:
	var open := open_spots(flags, id)
	if kind(id) == "weave":
		return ACTIVITIES[id].clue
	return ACTIVITIES[id].spots[0] if open.is_empty() else open[0]

## A later spot remembers what the player filed earlier. Cosmetic only.
## [activity and spot that speaks, activity remembered, line per choice]
const ECHOES := [
	["scout_fire", 0, "scout_book", {"whole": " The watch book lies open by the fire, at a page with a small drawing of a beetle.", "brief": " Much later, half asleep, Burdock asks for the pen."}],
	["night_hatch", 0, "night_watch", {"far": " From the far end comes one enormous snore.", "chair": " Saffra's hand has not left the felt all night."}],
	["table_supper", 0, "table_seat", {"road": " Before leaving, Wren turns the upturned cup the right way up, and leaves it so.", "open": " A very small frog is already sitting at the place more, eating the heel. Wren passes them the jam."}],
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
	if id.begins_with("night_") or id in ["lamps", "valves", "names", "hushers", "grates", "voices"]:
		return "Not yet. " + next_line(game.flags, id)
	return ""

## Posts stand only at the activity owed right now. No collision.
static func refresh(game: Node) -> void:
	if not is_instance_valid(game.world):
		return
	var props: GDScript = load("res://scripts/underroot/story_kit_props.gd")
	props.beyond_in_sight = load("res://scripts/underroot/campaign_completion.gd").complete(game.flags)
	if game.is_inside_tree():
		for far in game.get_tree().get_nodes_in_group("beyond_the_ending"):
			far.visible = props.beyond_in_sight
	var id := current(game) if is_instance_valid(game.player) else ""
	var signature := "" if id == "" else "%s%d%s" % [id, count(game.flags, id), "?" if deciding(game.flags, id) else ""]
	if kind(id) == "weave" if id != "" else false:
		for i in ACTIVITIES[id].spots.size():
			signature += "1" if key(id, i) in _chests(game.flags) else "0"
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
		var note: bool = ACTIVITIES[id].has("clue") and row == ACTIVITIES[id].clue
		var lit := true
		if kind(id) == "weave" and not note:
			lit = key(id, ACTIVITIES[id].spots.find(row)) in _chests(game.flags)
		Markers.build(root, row.at, "note" if note else kind(id), lit)
