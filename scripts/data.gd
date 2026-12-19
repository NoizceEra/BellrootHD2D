## All balance numbers live here.

const WEAK_MULT := 1.6
const RESIST_MULT := 0.5
const SHATTER_MULT := 1.5
## Party of two (owner-confirmed 16 Dec 2026): hero + ONE companion
## + Chorling (not counted). Old saves load with one companion;
## the rest wait at home, nothing lost (backlog #46).
const PARTY_SIZE := 1

const COLORS := {
	"fire": Color("ff6a2a"), "ice": Color("7fd8ff"), "lightning": Color("ffe34a"), "earth": Color("b8d65a"),
	"steel": Color("c8d4e8"), "wind": Color("6ae8b0"), "holy": Color("ffe9a8"), "none": Color("d9d2ff"),
}

## Display names for the five Bellkeeper elements.
const ELEMENT_NAMES := {"holy": "Clear", "wind": "Wind", "lightning": "Thunder", "steel": "Echo", "ice": "Frost"}

## One calling per Bellkeeper weapon family.
const CLASSES := {
	"bellstaff": {"name": "Lumi", "title": "Bellstaff Keeper", "role": "Healer", "hp": 110, "resource": "Breath", "element": "holy", "robe": Color("c8b878"),
		"blurb": "Rings healing peals and plants resonance bells.",
		"abilities": [
			{"name": "Chime Strike", "kind": "bolt", "dmg": 16, "cost": 5, "cd": 0.8, "range": 11.0, "tip": "A note of clear light."},
			{"name": "Mending Peal", "kind": "heal", "amount": 45, "cost": 18, "cd": 4.0, "tip": "Heals the most wounded frog."},
			{"name": "Resonance Point", "kind": "resonance", "dmg": 10, "amount": 9, "cost": 28, "cd": 12.0, "radius": 3.2, "ticks": 6, "tip": "Plant a bell that harms foes and mends friends."},
			{"name": "Clear Chorus", "kind": "party_heal", "amount": 32, "cost": 32, "cd": 12.0, "tip": "Heals everyone, revives the fallen."},
		]},
	"bow": {"name": "Fern", "title": "Resonance Bow", "role": "Damage", "hp": 105, "resource": "Focus", "element": "wind", "robe": Color("2a6a44"),
		"blurb": "Longest reach. Shots ricochet between foes.",
		"abilities": [
			{"name": "Ricochet Shot", "kind": "chain", "style": "arrow", "dmg": 15, "cost": 3, "cd": 0.75, "range": 14.0, "jumps": 2, "tip": "Bounces on to a second foe."},
			{"name": "Volley", "kind": "blast", "style": "arrow", "dmg": 15, "cost": 24, "cd": 9.0, "range": 13.0, "radius": 3.0, "delay": 0.4, "ticks": 4, "tip": "Rain of arrows."},
			{"name": "Piercing Gale", "kind": "chain", "style": "arrow", "dmg": 34, "cost": 20, "cd": 6.0, "range": 14.0, "jumps": 4, "tip": "Sings through a line of foes."},
			{"name": "Tumble", "kind": "dash", "distance": 4.0, "cost": 8, "cd": 3.0, "tip": "Roll forward."},
		]},
	"blades": {"name": "Zappa", "title": "Clapper Blades", "role": "Damage", "hp": 115, "resource": "Tempo", "element": "lightning", "robe": Color("5c368c"),
		"blurb": "Fast and close. A perfect dodge charges your next skill.",
		"abilities": [
			{"name": "Twin Clap", "kind": "strike", "dmg": 15, "cost": 3, "cd": 0.45, "range": 2.4, "tip": "Two quick cuts."},
			{"name": "Clapper Flurry", "kind": "nova", "dmg": 28, "cost": 18, "cd": 6.0, "radius": 2.9, "tip": "Spin through nearby foes."},
			{"name": "Thunder Rush", "kind": "charge", "dmg": 30, "cost": 18, "cd": 7.0, "range": 8.0, "status": "stun", "dur": 1.2, "tip": "Flash to a foe and jolt it."},
			{"name": "Quickstep", "kind": "dash", "distance": 4.0, "cost": 8, "cd": 2.5, "tip": "Blink forward."},
		]},
	"hammer": {"name": "Bram", "title": "Chime Hammer", "role": "Tank", "hp": 170, "resource": "Stamina", "element": "steel", "robe": Color("96283e"),
		"blurb": "Shockwaves, broken armour and unshakable guard.",
		"abilities": [
			{"name": "Toll", "kind": "strike", "dmg": 24, "cost": 5, "cd": 1.0, "range": 2.5, "tip": "A heavy ringing blow."},
			{"name": "Shockwave", "kind": "nova", "dmg": 28, "cost": 20, "cd": 7.0, "radius": 3.5, "status": "stun", "dur": 1.2, "tip": "The ground rings around you."},
			{"name": "Sunder", "kind": "strike", "dmg": 36, "cost": 16, "cd": 6.0, "range": 2.6, "status": "break", "dur": 6.0, "tip": "Breaks armour: the foe takes 30% more."},
			{"name": "Bulwark", "kind": "shield", "amount": 70, "cost": 22, "cd": 12.0, "taunt": 7.0, "tip": "Shield up and taunt nearby foes."},
		]},
	"windhook": {"name": "Pip", "title": "Windhook", "role": "Control", "hp": 125, "resource": "Gust", "element": "ice", "robe": Color("26789c"),
		"blurb": "Yanks foes together and leaps into the middle.",
		"abilities": [
			{"name": "Hook Lash", "kind": "strike", "dmg": 17, "cost": 4, "cd": 0.7, "range": 3.6, "tip": "A long swipe of the hook."},
			{"name": "Gale Yank", "kind": "pull", "dmg": 20, "cost": 18, "cd": 7.0, "radius": 6.5, "status": "slow", "dur": 3.0, "tip": "Drags small foes to your feet."},
			{"name": "Skyfall", "kind": "leap", "dmg": 36, "distance": 5.0, "cost": 22, "cd": 8.0, "radius": 2.8, "status": "stun", "dur": 1.2, "tip": "Launch forward and crash down."},
			{"name": "Updraft", "kind": "shield", "amount": 45, "cost": 18, "cd": 10.0, "tip": "Wind turns blows aside."},
		]},
}

## Species companions (backlog #46, story bible COMPANIONS.md):
## separate from CLASSES so they never become playable callings.
## Kit numbers are the bible's PROPOSED ~60% values, pending the
## C03.7 balance harness. Element "earth" stands in for the
## bible's water (no water colour/weakness table exists yet).
const COMPANIONS := {
	"orra": {"name": "Orra", "title": "Reedwarden", "role": "Shield and slow", "hp": 140, "resource": "Calm", "element": "earth", "robe": Color("5a7a4a"), "sheet": "turtle_orra_work", "home": Vector3(130.5, 0, -32.5), "gate": "orra_ask_promised",
		"blurb": "Plants reed barriers, slows enemies, heals gently. Calm and protective, never flashy.",
		"abilities": [
			{"name": "Reed Tap", "kind": "bolt", "dmg": 9, "cost": 4, "cd": 1.0, "range": 8.0, "tip": "A flick of a reed. Never flashy."},
			{"name": "Reed Wall", "kind": "ward", "amount": 40, "cost": 20, "cd": 14.0, "tip": "A low wall of reeds rises and takes a hit for someone."},
			{"name": "Tangle", "kind": "nova", "dmg": 10, "cost": 18, "cd": 9.0, "radius": 3.0, "status": "slow", "dur": 2.5, "tip": "Reeds catch at the enemy's feet."},
			{"name": "Tide Mend", "kind": "heal", "amount": 20, "cost": 22, "cd": 8.0, "tip": "Calm water; a gentle heal on the most wounded friend."},
		]},
	# Rook the Tunneller (backlog #48): joins after the Reading Hall
	# leaf is put back (lebellia_rook_met, #31). Bible kit mapped to
	# existing kinds: Snare's root is a brief stun stand-in (no root
	# status yet), Deep Pocket's spare gear is a small party shield;
	# numbers PROPOSED ~60%, pending the C03.7 harness. Sheet is the
	# baked russet rat atlas (capital_pixel, via rat_model).
	"rook": {"name": "Rook", "title": "Tunneller", "role": "Trap and move", "hp": 115, "resource": "Nerve", "element": "steel", "robe": Color("6a5a48"), "sheet": "roam_var_rat_russet", "home": Vector3(370, 0, -48), "gate": "lebellia_rook_met",
		"blurb": "Apprentice archivist, third shelf, going straight. Snares, burrow-steps, and always has a spare copy.",
		"abilities": [
			{"name": "Survey Tap", "kind": "strike", "dmg": 9, "cost": 4, "cd": 0.6, "range": 2.6, "tip": "A surveyor's tap: measured, twice-checked."},
			{"name": "Snare", "kind": "strike", "dmg": 5, "cost": 16, "cd": 10.0, "range": 2.6, "status": "stun", "dur": 1.0, "tip": "A cord, a peg, a labelled gap in the foe's plans."},
			{"name": "Burrow-step", "kind": "dash", "distance": 4.5, "cost": 12, "cd": 6.0, "tip": "Under, along, and up where the record says the ground is thin."},
			{"name": "Deep Pocket", "kind": "party_shield", "amount": 24, "cost": 20, "cd": 14.0, "tip": "A spare strap, a stopper, and a second copy of everything."},
		]},
	# Rowan the Road Scout: third species companion, joins the one
	# party-of-two slot after he says goodbye and hello east of the
	# Outer Watch post (plains_rowan_companion_seen, #43 — the beat
	# that left mechanical recruitment for later). Kit drawn from
	# that beat: waymark shot, road lantern held high, windward
	# step, the post bell's two rings. Numbers PROPOSED ~60% like
	# Orra/Rook, pending the C03.7 harness. Sheet is the baked fox
	# atlas in art/heroes. Home is 4.5 m east of the #43 site so the
	# story again-prompt (radius 1.1) never shadows recruiting.
	"rowan": {"name": "Rowan", "title": "Road Scout", "role": "Guard and warn", "hp": 120, "resource": "Nerve", "element": "wind", "robe": Color("8a5a34"), "sheet": "fox_rowan", "home": Vector3(1300, 0, 413), "gate": "plains_rowan_companion_seen",
		"blurb": "Sedge's apprentice, walking one promise to its end. Guards the road eastward, lantern lit in bright sky.",
		"abilities": [
			{"name": "Waymark Shot", "kind": "bolt", "dmg": 9, "cost": 4, "cd": 1.0, "range": 8.0, "tip": "A scout's shot: placed, not hurried."},
			{"name": "Lantern Held High", "kind": "party_shield", "amount": 22, "cost": 20, "cd": 14.0, "tip": "For being seen by. Kindly. From far away."},
			{"name": "Windward Step", "kind": "dash", "distance": 5.0, "cost": 12, "cd": 6.0, "tip": "Half a step behind, and to the windward side."},
			{"name": "Two Rings", "kind": "nova", "dmg": 10, "cost": 18, "cd": 9.0, "radius": 3.0, "status": "slow", "dur": 2.5, "tip": "Two rings after dark if the road feels wrong."},
		]},
	# Marl the Springkeeper (backlog #50): fourth species companion,
	# joins the one party-of-two slot after her ask-to-walk promise
	# at the Rootside Refuge hearth (rootside_marl_ask_promised,
	# #34 — the beat that left mechanical recruitment for later).
	# Bible kit mapped to existing kinds: Warm Spring's healing
	# over time is a gentle heal, Still Water's clear is a party
	# shield, Hush the Hearth's calm is a slowing nova; numbers
	# PROPOSED ~60% like Orra/Rook/Rowan, pending the C03.7
	# harness. Element "earth" stands in for water (as Orra).
	# Sheet is the baked salamander atlas in art/heroes. Home is
	# 4 m east of the hearth site so the story again-prompt
	# (radius 1.1) never shadows recruiting.
	"marl": {"name": "Marl", "title": "Springkeeper", "role": "Gentle healing", "hp": 125, "resource": "Warmth", "element": "earth", "robe": Color("c87a6a"), "sheet": "salamander_marl", "home": Vector3(405, 0, -63), "gate": "rootside_marl_ask_promised",
		"blurb": "Refuge-keeper and engineer. Keeps the hearth, the ledger, and both pages travelling.",
		"abilities": [
			{"name": "Springwater Flick", "kind": "bolt", "dmg": 8, "cost": 4, "cd": 1.0, "range": 8.0, "tip": "Warm water, aimed kindly."},
			{"name": "Still Water", "kind": "party_shield", "amount": 22, "cost": 20, "cd": 14.0, "tip": "Hands warm. Breathing slower. Nothing festers."},
			{"name": "Hush the Hearth", "kind": "nova", "dmg": 6, "cost": 16, "cd": 9.0, "radius": 3.0, "status": "slow", "dur": 2.5, "tip": "A short calm, banked like coals."},
			{"name": "Warm Spring", "kind": "heal", "amount": 24, "cost": 20, "cd": 8.0, "tip": "Soup, steam, and a kept page. Mends the most wounded friend."},
		]},
	# Vega the Starwright (backlog #51): fifth and last species
	# companion, the young owl wayfinder of Cloudgrove, joins the
	# one party-of-two slot after her ask-to-walk at the archive
	# roost (cloudgrove_owl_wayfinder_ask, #22 — the beat that left
	# mechanical recruitment for later). Bible kit mapped to
	# existing kinds: Mark's vulnerability is a break bolt,
	# Starlight's reveal is a party shield (no reveal kind yet;
	# never a key, per bible guardrail 6), Wayfind is a dash;
	# numbers PROPOSED ~60% like the others, pending C03.7.
	# Name PROPOSED: the bible leaves the owl "to be named from
	# the existing roster" and the roost beat never names her.
	# Sheet is the baked owl wayfinder atlas in art/heroes. Home
	# is 4 m east of the roost site so the story again-prompt
	# (radius 1.1) never shadows recruiting.
	"vega": {"name": "Vega", "title": "Starwright", "role": "Mark and reveal", "hp": 110, "resource": "Wonder", "element": "holy", "robe": Color("4a5a8a"), "sheet": "owl_wayfinder", "home": Vector3(11, 0, -179.4), "gate": "cloudgrove_owl_wayfinder_ask",
		"blurb": "Young wayfinder of Cloudgrove, chart tube and all. Knows every skyway knot; learning the ground roads true.",
		"abilities": [
			{"name": "Mark", "kind": "bolt", "dmg": 8, "cost": 4, "cd": 1.0, "range": 8.0, "status": "break", "dur": 3.0, "tip": "A chalk star, exactly where it matters."},
			{"name": "Starlight", "kind": "party_shield", "amount": 22, "cost": 20, "cd": 14.0, "tip": "Light enough to see what is near. Never a key."},
			{"name": "Wayfind", "kind": "dash", "distance": 5.0, "cost": 12, "cd": 6.0, "tip": "Which clouds lie about the wind, known."},
			{"name": "Chart of Small Hours", "kind": "nova", "dmg": 10, "cost": 18, "cd": 9.0, "radius": 3.0, "status": "slow", "dur": 2.5, "tip": "Every road-name, read aloud at once."},
		]},
}

## A companion id resolves in COMPANIONS, a calling in CLASSES.
static func companion_def(id: String) -> Dictionary:
	return COMPANIONS.get(id, CLASSES.get(id, {}))

## Foragers swarm, Wardens guard, Drummers harry, Flyers dart.
## Discords are creatures the broken song has twisted; each follows its own unstable rule.
## Health and damage multipliers by level. Past 10 they bend upward so fights do not get easier.
static func foe_hp_mult(level: int, guardian := false) -> float:
	return (1.0 + 0.32 * (level - 1)) * (1.0 + (0.01 if guardian else 0.04) * maxi(0, level - 10))

static func foe_dmg_mult(level: int) -> float:
	return (1.0 + 0.14 * (level - 1)) * (1.0 + 0.03 * maxi(0, level - 10))

const ENEMIES := {
	"flourpuffmarmot": {"name": "Flourpuff Marmot", "element": "earth", "weak": "wind", "hp": 43, "dmg": 7, "speed": 1.35, "xp": 12, "size": 1.08, "fly": 0.0, "wild": true, "feet_padding": 17.25, "rule": "Its cheeks swell before a fixed sneeze. Sidestep the flour and strike while it rubs its nose."},
	"pealbud": {"name": "Pealbud", "element": "earth", "weak": "wind", "hp": 62, "dmg": 7, "speed": 2.1, "xp": 28, "size": 1.18, "fly": 0.0, "wild": true, "feet_padding": 20.2, "rule": "Its bell sends sound in a cross. The diagonals stay quiet."},
	"rainwick": {"name": "Rainwick Sprout", "element": "ice", "weak": "lightning", "hp": 77, "dmg": 7, "speed": 1.85, "xp": 33, "size": 1.17, "fly": 0.0, "wild": true, "feet_padding": 21.3, "rule": "Its leaf pours rain into two lanes. The strip between them is dry."},
	"echoburl": {"name": "Echo Burl", "element": "none", "weak": "fire", "hp": 102, "dmg": 9, "speed": 1.8, "xp": 43, "size": 1.39, "fly": 0.0, "wild": true, "feet_padding": 22.1, "rule": "Its antlers ring almost all the way around. Get behind it."},
	"kilnback": {"name": "Kilnback Salamander", "element": "fire", "weak": "ice", "hp": 116, "dmg": 10, "speed": 2.45, "xp": 52, "size": 1.46, "fly": 0.0, "wild": true, "feet_padding": 26.3, "rule": "Its back plates glow before it breathes fire. Slip around the fan."},
	"starspool": {"name": "Starspool Spider", "element": "wind", "weak": "holy", "hp": 103, "dmg": 9, "speed": 2.50, "xp": 51, "size": 1.52, "fly": 0.0, "wild": true, "feet_padding": 18.4, "rule": "Spins a ring of silk. Step into the clear centre or outside the web."},
	"hushbloom": {"name": "Hushbloom Mimic", "element": "none", "weak": "fire", "hp": 120, "dmg": 8, "speed": 1.85, "xp": 54, "size": 1.46, "fly": 0.0, "wild": true, "feet_padding": 18.0, "rule": "Marks two places for pollen bursts. Move sideways out of both circles."},
	"lanternsnail": {"name": "Lantern Snail", "element": "earth", "weak": "lightning", "hp": 118, "dmg": 10, "speed": 1.5, "xp": 48, "size": 1.5, "fly": 0.0, "wild": true, "rule": "Pulls into its shell. Leave the amber ring before it opens."},
	"rimehare": {"name": "Rimeback Hare", "element": "ice", "weak": "fire", "hp": 85, "dmg": 9, "speed": 3.25, "xp": 46, "size": 1.31, "fly": 0.0, "wild": true, "rule": "Pins a burst of frost to your last position. Keep moving."},
	"cloudray": {"name": "Kitefin Ray", "element": "wind", "weak": "lightning", "hp": 92, "dmg": 9, "speed": 2.55, "xp": 44, "size": 1.49, "fly": 0.55, "wild": true, "rule": "A marked wind lane shows where it will strike. Sidestep."},
	"imp": {"name": "Pith Forager", "element": "fire", "weak": "ice", "hp": 70, "dmg": 8, "speed": 2.6, "xp": 30, "size": 1.0, "fly": 0.0},
	"golem": {"name": "Root Warden", "element": "earth", "weak": "lightning", "hp": 150, "dmg": 13, "speed": 1.6, "xp": 50, "size": 1.35, "fly": 0.0},
	"beetle": {"name": "Storm Drummer", "element": "lightning", "weak": "steel", "hp": 90, "dmg": 9, "speed": 2.8, "xp": 40, "size": 1.0, "fly": 0.0},
	"bat": {"name": "Gale Flutterer", "element": "none", "weak": "wind", "hp": 50, "dmg": 7, "speed": 3.6, "xp": 28, "size": 0.85, "fly": 0.6},
	"wisp": {"name": "Mist Echo", "element": "ice", "weak": "holy", "hp": 70, "dmg": 9, "speed": 2.2, "xp": 36, "size": 0.95, "fly": 0.35},
	"snarl": {"name": "Snarl", "discord": true, "element": "earth", "weak": "steel", "hp": 130, "dmg": 11, "speed": 2.4, "xp": 60, "size": 1.15, "fly": 0.0, "rule": "Burrows and bursts up beside you."},
	"shrill": {"name": "Shrill", "discord": true, "element": "none", "weak": "wind", "hp": 100, "dmg": 9, "speed": 2.9, "xp": 62, "size": 1.05, "fly": 0.55, "rule": "Its screech slows every frog nearby."},
	"knell": {"name": "Knell", "discord": true, "element": "none", "weak": "holy", "hp": 190, "dmg": 12, "speed": 1.5, "xp": 75, "size": 1.4, "fly": 0.0, "rule": "Its toll wears down anyone who stands close."},
	"boss": {"name": "The Parched Warden", "guardian": true, "element": "earth", "weak": "ice", "hp": 1200, "dmg": 18, "speed": 1.7, "xp": 400, "size": 2.4, "fly": 0.0},
	"fogwarden": {"name": "The Veiled Chime", "guardian": true, "element": "none", "weak": "holy", "hp": 1100, "dmg": 18, "speed": 1.9, "xp": 600, "size": 2.3, "fly": 0.0},
	"rimewarden": {"name": "The Frozen Peal", "guardian": true, "element": "ice", "weak": "steel", "hp": 1200, "dmg": 19, "speed": 1.5, "xp": 650, "size": 2.4, "fly": 0.0},
	"stormwarden": {"name": "The Thunder Toll", "guardian": true, "element": "lightning", "weak": "wind", "hp": 1400, "dmg": 20, "speed": 2.0, "xp": 800, "size": 2.5, "fly": 0.0},
}

## Where each regional bell hangs, and how hard its guardian is.
const GUARDIANS := {
	"fogwarden": {"at": Vector3(65, 0, -43), "level": 6, "bell": "Fog Bell"},
	"rimewarden": {"at": Vector3(-2, 0, -46), "level": 7, "bell": "Rime Bell"},
	"stormwarden": {"at": Vector3(101, 0, 33), "level": 9, "bell": "Storm Bell"},
}

## Every Chorling is won with a Dewberry; you walk with one at a time (Q).
const CHORLINGS := {
	"drizzlet": {"name": "Drizzlet", "spot": Vector3(20, 0, 32), "color": Color("9ad8ff"), "tip": "Soaks foes, finds hidden water"},
	"puffernote": {"name": "Puffernote", "spot": Vector3(30, 0, -13), "color": Color("b8f0d0"), "tip": "You move 20% faster"},
	"mossbell": {"name": "Mossbell", "spot": Vector3(-9, 0, 38), "color": Color("c8e07a"), "tip": "Mends the most wounded frog"},
	"hushcap": {"name": "Hushcap", "spot": Vector3(38, 0, -28), "color": Color("c8b0ff"), "tip": "Creatures notice you later"},
	"cindersong": {"name": "Cindersong", "spot": Vector3(-12, 0, -29), "color": Color("ffb066"), "tip": "Pecks foes with quick sparks of fire"},
	"knockroot": {"name": "Knockroot", "spot": Vector3(52, 0, 27), "color": Color("e0b888"), "tip": "Knocks foes silly and cracks their armour"},
	"thundersnoot": {"name": "Thundersnoot", "spot": Vector3(92, 0, -20), "color": Color("ffe86a"), "tip": "Slow, mighty thunder sneezes"},
	"glimmermoth": {"name": "Glimmermoth", "spot": Vector3(14, 0, -16), "color": Color("e0c8ff"), "tip": "Lights up foes so they take more damage"},
	"lilychime":{"name":"Lilychime","spot":Vector3(-104,0,-122),"color":Color("b3eac5"),"tip":"Restores mana during battle","willow":true},
}

## Murmurs: shy fragments of the broken weather-song, tucked away across the map.
const MURMURS := [
	Vector3(-20, 0, 10), Vector3(-17, 0, -15), Vector3(1, 0, 19), Vector3(-9, 0, 21),
	Vector3(17, 0, 12), Vector3(38, 0, -8), Vector3(12, 0, -12), Vector3(31, 0, 18),
	Vector3(-18, 0, 44), Vector3(4, 0, 40), Vector3(38, 0, 47), Vector3(70, 0, 44),
	Vector3(15, 0, -47), Vector3(41, 0, -23), Vector3(68, 0, -47),
	Vector3(-21, 0, -28), Vector3(-10, 0, -48), Vector3(4, 0, -47),
	Vector3(107, 0, -46), Vector3(85, 0, -3), Vector3(108, 0, 8), Vector3(86, 0, 46),
	Vector3(64, 0, -14), Vector3(46, 0, 14),
]
## Count needed -> reward text and effect.
const MURMUR_REWARDS := {
	6: {"text": "The song steadies you: +20% health", "hp": 0.2},
	12: {"text": "The song quickens you: abilities cost 20% less", "cost": 0.2},
	18: {"text": "The song sharpens you: +15% damage", "power": 0.15},
	24: {"text": "Every Murmur sings with you: skills recharge 15% faster", "haste": 0.15},
}

const MATERIALS := {"wood": "Resonant Wood", "silver": "Cloudsilver", "dew": "Dewberry"}
const RAIN_BELL := {"wood": 3, "silver": 2}
