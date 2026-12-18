extends RefCounted
## Chorling chapter guide commentary (backlog #45, partial).
## Chorlings change how they guide as the chapters turn: the same
## road-friend hears different things in Chimecross lanes, over
## Willowmere water, in Lebellia's hearing rooms, under the Tree,
## and out on the Great Plains road. Pure logic, read-only: the
## chapter stage is derived ONLY from existing flags.chests beat
## keys written by earlier slices. No new flags, no save-format
## change, no mystery answered, nobody caged or owned — a Chorling
## chooses to walk with you, and says what it hears along the way.

## Beat keys per chapter stage, copied from the slices that write
## them (pebble_return, lantern_frog_travellers / cloudgrove skyway
## + seal, lebellia hearing + northwatch, underroot lift + lantern
## vault, plains waystation + bridge). Presence of a later key
## outranks earlier ones, so the stage only ever moves forward.
const STAGE_KEYS := {
	1: ["pebble_found", "pebble_returned"],
	2: ["willowmere_kettle_wait", "cloudgrove_stuck_skyway", "cloudgrove_ring_of_ears_seal"],
	3: ["lebellia_hearing_spoke_one", "lebellia_hearing_spoke_many", "lebellia_northwatch_road_open"],
	4: ["lebellia_underroot_lift_descended", "underroot_lantern_vault_seen"],
	5: ["plains_waystation_lantern_seen", "plains_bridge_held"],
}

## What a Chorling hears at each stage — guide flavour, text only.
const HEARD := {
	1: "Home lanes: kettle steam, hedge gossip, and the first bell still warm in the air.",
	2: "Fen water and high wind: reedlight below, skyway creaks above, weather arriving early.",
	3: "City listening: hearing rooms, petition queues, and the Northwatch road opening north.",
	4: "Under the Tree: lamp oil, root-song, and quiet rooms where somebody tended the light.",
	5: "Open grass: waystation canvas, a bridge that held, and lanterns kept for whoever follows.",
}

const FALLBACK := "It tilts its head at the road, listening for the kind part, and walks on beside you."

## One warm, specific line per Chorling per chapter stage (1-5).
const LINES := {
	"drizzlet": {
		1: "Drizzlet shakes lane-puddle water off its ears: every gutter in Chimecross is a small river that knows the way home.",
		2: "Over Willowmere, Drizzlet reads the fen like a letter: still water means rest here, ripples mean somebody kind passed recently.",
		3: "In Lebellia, Drizzlet listens to the drains and cisterns and reports the city is thirsty in the polite places and generous in the hidden ones.",
		4: "Under the Tree, Drizzlet finds drip-water singing in the dark and follows it the way you follow a friend's humming.",
		5: "On the Plains, Drizzlet hoards one shining drop for the driest mile and spends it exactly where the grass needed persuading.",
	},
	"puffernote": {
		1: "Puffernote races the hedge-gap breeze and loses on purpose, so you can see which way the lane wind is leaning.",
		2: "Above Cloudgrove, Puffernote surfs the skyway updrafts and points its whole body at the safest gust, like a cheerful arrow.",
		3: "Puffernote slips through Lebellia's hearing-room doorways ahead of you, carrying the smell of rain into rooms that needed airing.",
		4: "Below, where the air forgets to move, Puffernote makes a small weather of its own and fans the lamp flames upright.",
		5: "The Plains wind is a long story and Puffernote reads it at speed, returning with grass-seed in its fur and the road's mood.",
	},
	"mossbell": {
		1: "Mossbell pats the lane-side moss like checking a forehead: soft, cool, nobody here needs mending except maybe the fence.",
		2: "In the fen, Mossbell knows which hummocks hold a frog and which only pretend, and taps the honest ones twice.",
		3: "Mossbell rests in Lebellia's window boxes between hearings, a green pause that reminds the whole queue to breathe.",
		4: "Under the Tree, Mossbell glows faintly over the root-wounds and hums until the bark stops sounding tired.",
		5: "On the long road east, Mossbell keeps a cool patch of shade ready at every halt, sized exactly for tired feet.",
	},
	"hushcap": {
		1: "Hushcap walks the quiet side of the lane, where the hedge shadows keep secrets and the pebbles stay unstartled.",
		2: "Through fen mist and Cloudgrove cloud alike, Hushcap hears footsteps half a minute early and steers you by the soft ground.",
		3: "In the hearing rooms, Hushcap sits where the shy speakers can see it, and somehow their voices arrive steadier.",
		4: "Below, Hushcap loves the hush between lamps and guards it gently, so the dark stays restful instead of empty.",
		5: "On the Plains, Hushcap listens past the wind for night sounds and finds mostly crickets, which it reports as good news.",
	},
	"cindersong": {
		1: "Cindersong warms its feet on the bakery wall in Chimecross and sings one bright note for every loaf that comes out right.",
		2: "Over cold fen water, Cindersong carries a coal-bright spark from reedlight to reedlight, keeping the route cheerful.",
		3: "In Lebellia, Cindersong perches near the petition braziers and turns long waits into short ones with unreasonable optimism.",
		4: "Under the Tree, Cindersong tends the smallest flames first, the ones nobody else notices, until the vault feels inhabited.",
		5: "At the waystation, Cindersong lights the kettle before anyone asks and takes full credit in song, as is traditional.",
	},
	"knockroot": {
		1: "Knockroot knocks twice on every gatepost in the lane: hollow means gossip, solid means soup, both worth stopping for.",
		2: "On the skyway timbers, Knockroot taps each beam and nods at the true ones, a small inspector with strong opinions.",
		3: "Knockroot tests Lebellia's hearing-room benches, finds the wobbly one, and sits on it so nobody else has to.",
		4: "Below, Knockroot knocks on root and stone alike and listens for the hollow places where a road might be resting.",
		5: "At the bridge, Knockroot gives the great timbers an approving thump, the way you thank a friend who held.",
	},
	"thundersnoot": {
		1: "Thundersnoot sneezes at lane dust and startles exactly one pigeon, then apologises to it with enormous dignity.",
		2: "High over Cloudgrove, Thundersnoot feels storms thinking about themselves and points its nose at the polite distance.",
		3: "In Lebellia, Thundersnoot holds its sneezes through the whole hearing and releases one small, respectful rumble outside.",
		4: "Under the Tree, Thundersnoot's rumbles roll through the root halls and come back softer, like the dark answering kindly.",
		5: "On the Plains, Thundersnoot reads thunderheads the way sailors read flags and always knows which way the weather will walk.",
	},
	"glimmermoth": {
		1: "Glimmermoth dusts the lane lamps with light and checks each one twice, a tiny lamplighter with a route of its own.",
		2: "Over Willowmere, Glimmermoth matches its glow to the reedlights so the fen path reads like a sentence you can follow.",
		3: "In Lebellia's archive dusk, Glimmermoth hovers over the page you need and pretends it was just passing.",
		4: "Below, Glimmermoth is a moving lantern with opinions, brightening exactly where the footing turns uncertain.",
		5: "On the night road east, Glimmermoth flies a little ahead, one small light answering the waystation lanterns.",
	},
	"lilychime": {
		1: "Lilychime hums at the lane pond until the water rings clear, then looks pleased, as if the pond had agreed with it.",
		2: "In Lilyglass Fen, Lilychime chimes over still water and the whole marsh seems to remember being listened to.",
		3: "In Lebellia, Lilychime rings softly when a true thing is said in the hearing, and stays tactfully silent otherwise.",
		4: "Under the Tree, Lilychime finds the underground pools and tunes its chime to their slow, patient dripping.",
		5: "On the Plains, Lilychime saves its clearest note for the driest evenings, and the camp always sleeps better for it.",
	},
}

## Current chapter stage 1-5 from existing beat keys only.
## Empty or malformed flags read as stage 1; never crashes, never
## writes anything back.
static func chapter_stage(flags: Dictionary) -> int:
	var chests: Variant = flags.get("chests", [])
	if not (chests is Array):
		return 1
	var stage := 1
	for candidate in STAGE_KEYS:
		for key in STAGE_KEYS[candidate]:
			if key in chests:
				stage = maxi(stage, int(candidate))
	return stage

## Commentary for one Chorling at one stage. Unknown ids and
## out-of-range stages fall back gracefully.
static func guide_line(chorling_id: String, stage: int) -> String:
	if not LINES.has(chorling_id):
		return FALLBACK
	var by_stage: Dictionary = LINES[chorling_id]
	return str(by_stage.get(clampi(stage, 1, 5), FALLBACK))

## What a Chorling hears at this stage (guide flavour, text only).
static func heard_hint(stage: int) -> String:
	return str(HEARD.get(clampi(stage, 1, 5), HEARD[1]))
