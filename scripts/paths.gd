extends RefCounted
const AdvancedArts := preload("res://scripts/advanced_arts.gd")
## Advanced classes. First advancement at level 16 (three per calling), second at 40 (two per first).
## The choice is permanent; only a paid reclass starts another.
## LIST originated in the class generator; hand-authored companion skills below are not generated.
## A build holds "path", "path2" and "granted" (signature ability ids).

const LEVEL := 16
const LEVEL2 := 40
const NEED := 20       # attribute points asked by a first advancement
const NEED2 := 45      # and by a second
## Signature skills follow a calling's six ordinary ones: 6..8 first tier, 9..14 second.
const FIRST := 6
const SECOND := 9
## The second skill on each branch mirrors 6..14 at 15..23. Never renumber saved abilities.
const COMPANION_FIRST := 15
const COMPANION_SECOND := 18
## New abilities append after the original 0..23 persistent skill IDs.
const EXTRA_BASE_FIRST := 24
const EXTRA_ADVANCEMENT_FIRST := 26
const END_INDEX := 44

const LIST := {
	"bellstaff": [
		{
			"id": "choirsage",
			"name": "Choirsage",
			"attr": "spirit",
			"role": "Great healer",
			"bonus": {"cost": 0.12, "haste": 0.06},
			"regalia": "mantle~9fe8c8",
			"skill": {"name": "Hymn of Renewal", "kind": "party_heal", "amount": 60, "cost": 40, "cd": 18.0, "tip": "A vast mending song for the whole party."},
			"then": [
				{"id": "seraph_cantor", "name": "Seraph Cantor", "attr": "spirit", "role": "Miracle healer", "bonus": {"cost": 0.08, "haste": 0.06}, "regalia": "wings~fff0b0", "skill": {"name": "Ascending Chorus", "kind": "party_heal", "amount": 105, "cost": 60, "cd": 26.0, "tip": "The song that raises the whole pond."}},
				{"id": "tidal_oracle", "name": "Tidal Oracle", "attr": "vigor", "role": "Standing wellspring", "bonus": {"hp": 0.1, "cost": 0.06}, "regalia": "halo~7ad8ff", "skill": {"name": "Wellspring Bell", "kind": "resonance", "dmg": 22, "amount": 24, "cost": 55, "cd": 24.0, "radius": 4.6, "ticks": 8, "tip": "A great bell that mends and punishes for a long while."}},
			]},
		{
			"id": "dawnwarden",
			"name": "Dawnwarden",
			"attr": "vigor",
			"role": "Protector",
			"bonus": {"hp": 0.15, "ward": 0.08},
			"regalia": "cape~ffd05a",
			"skill": {"name": "Aegis Peal", "kind": "party_shield", "amount": 70, "cost": 36, "cd": 18.0, "tip": "A dome of sound shields every frog."},
			"then": [
				{"id": "sunbulwark", "name": "Sunbulwark", "attr": "vigor", "role": "Unbreakable", "bonus": {"hp": 0.1, "ward": 0.08}, "regalia": "crown~ffc43a", "skill": {"name": "Sunwall", "kind": "party_shield", "amount": 125, "cost": 55, "cd": 26.0, "tip": "A wall of dawn around every frog."}},
				{"id": "lightsworn", "name": "Lightsworn", "attr": "might", "role": "Holy warrior", "bonus": {"power": 0.12, "ward": 0.05}, "regalia": "halo~ffe27a", "skill": {"name": "Judgement Ring", "kind": "nova", "dmg": 95, "cost": 48, "cd": 16.0, "radius": 4.4, "status": "stun", "dur": 1.5, "tip": "Dawn breaks outward and stuns."}},
			]},
		{
			"id": "starchime",
			"name": "Starchime",
			"attr": "agility",
			"role": "Battle caster",
			"bonus": {"power": 0.12, "crit": 0.08},
			"regalia": "cape~7a8aff",
			"skill": {"name": "Falling Stars", "kind": "chain", "dmg": 34, "cost": 28, "cd": 9.0, "range": 11.0, "jumps": 5, "tip": "Light leaps from foe to foe."},
			"then": [
				{"id": "comet_herald", "name": "Comet Herald", "attr": "agility", "role": "Burst caster", "bonus": {"crit": 0.1, "power": 0.08}, "regalia": "crown~9ab4ff", "skill": {"name": "Comet Call", "kind": "blast", "dmg": 130, "cost": 52, "cd": 18.0, "range": 12.0, "radius": 3.6, "delay": 0.8, "status": "stun", "dur": 1.2, "tip": "A star comes down."}},
				{"id": "nova_weaver", "name": "Nova Weaver", "attr": "spirit", "role": "Storm of light", "bonus": {"power": 0.12, "cost": 0.06}, "regalia": "halo~c49cff", "skill": {"name": "Constellation", "kind": "chain", "dmg": 62, "cost": 48, "cd": 14.0, "range": 12.0, "jumps": 9, "tip": "Every foe becomes a point of light."}},
			]},
	],
	"bow": [
		{
			"id": "gloamstalker",
			"name": "Gloamstalker",
			"attr": "agility",
			"role": "Hunter",
			"bonus": {"crit": 0.12, "speed": 0.06},
			"regalia": "cape~4a6a52",
			"skill": {"name": "Dusk Mark", "kind": "bolt", "style": "arrow", "dmg": 70, "cost": 24, "cd": 10.0, "range": 15.0, "status": "break", "dur": 6.0, "tip": "A hunting shot that lays the quarry open."},
			"then": [
				{"id": "nightfeather", "name": "Nightfeather", "attr": "agility", "role": "Deadeye", "bonus": {"crit": 0.12, "power": 0.06}, "regalia": "veil~5a4a8a", "skill": {"name": "Last Light", "kind": "bolt", "style": "arrow", "dmg": 170, "cost": 50, "cd": 18.0, "range": 17.0, "status": "break", "dur": 6.0, "tip": "The one shot that ends the hunt."}},
				{"id": "thornwarden", "name": "Thornwarden", "attr": "vigor", "role": "Trapper", "bonus": {"hp": 0.1, "ward": 0.06}, "regalia": "antlers~8ac858", "skill": {"name": "Bramble Field", "kind": "blast", "style": "arrow", "dmg": 30, "cost": 45, "cd": 18.0, "range": 13.0, "radius": 4.2, "delay": 0.3, "ticks": 5, "status": "slow", "dur": 3.0, "tip": "Thorns rain and hold everything fast."}},
			]},
		{
			"id": "skysplitter",
			"name": "Skysplitter",
			"attr": "might",
			"role": "Siege archer",
			"bonus": {"power": 0.15, "hp": 0.06},
			"regalia": "banner~e8a040",
			"skill": {"name": "Thunderfall Shot", "kind": "blast", "style": "arrow", "dmg": 66, "cost": 32, "cd": 13.0, "range": 13.0, "radius": 3.0, "delay": 0.7, "status": "stun", "dur": 1.2, "tip": "One great arrow, and the ground jumps."},
			"then": [
				{"id": "heavenpiercer", "name": "Heavenpiercer", "attr": "might", "role": "Colossus slayer", "bonus": {"power": 0.12, "crit": 0.06}, "regalia": "crown~ffb050", "skill": {"name": "Sky Lance", "kind": "chain", "style": "arrow", "dmg": 105, "cost": 52, "cd": 15.0, "range": 16.0, "jumps": 6, "tip": "A shot that goes through everything."}},
				{"id": "stormfletcher", "name": "Stormfletcher", "attr": "agility", "role": "Arrow storm", "bonus": {"haste": 0.08, "crit": 0.06}, "regalia": "wings~ffe34a", "skill": {"name": "Monsoon Volley", "kind": "blast", "style": "arrow", "dmg": 40, "cost": 55, "cd": 18.0, "range": 14.0, "radius": 4.6, "delay": 0.4, "ticks": 6, "tip": "The sky empties its quiver."}},
			]},
		{
			"id": "echowarden",
			"name": "Echowarden",
			"attr": "spirit",
			"role": "Support archer",
			"bonus": {"cost": 0.12, "haste": 0.08},
			"regalia": "mantle~6ad0c0",
			"skill": {"name": "Singing Quiver", "kind": "resonance", "dmg": 13, "amount": 12, "cost": 32, "cd": 15.0, "radius": 3.6, "ticks": 6, "tip": "Arrows ring on, harming foes and mending friends."},
			"then": [
				{"id": "harmonist", "name": "Grove Harmonist", "attr": "spirit", "role": "Field healer", "bonus": {"cost": 0.08, "hp": 0.06}, "regalia": "antlers~ffe0a0", "skill": {"name": "Green Refrain", "kind": "party_heal", "amount": 90, "cost": 52, "cd": 22.0, "tip": "A woodland answer that mends all."}},
				{"id": "windchanter", "name": "Windchanter", "attr": "agility", "role": "Gale archer", "bonus": {"speed": 0.08, "haste": 0.08}, "regalia": "wings~a0f0ff", "skill": {"name": "Tailwind Barrage", "kind": "chain", "style": "arrow", "dmg": 55, "cost": 40, "cd": 11.0, "range": 15.0, "jumps": 7, "tip": "Arrows ride the wind between foes."}},
			]},
	],
	"blades": [
		{
			"id": "mistleaper",
			"name": "Mistleaper",
			"attr": "agility",
			"role": "Trickster",
			"bonus": {"speed": 0.12, "haste": 0.08},
			"regalia": "cape~a8d8e8",
			"skill": {"name": "Mist Hop", "kind": "leap", "dmg": 44, "distance": 7.0, "cost": 20, "cd": 7.0, "radius": 2.6, "status": "slow", "dur": 3.0, "tip": "Vanish into mist and burst out ahead."},
			"then": [
				{"id": "veilwalker", "name": "Veilwalker", "attr": "agility", "role": "Untouchable", "bonus": {"speed": 0.08, "crit": 0.08}, "regalia": "veil~d0e8f0", "skill": {"name": "Thousand Reflections", "kind": "nova", "dmg": 105, "cost": 44, "cd": 14.0, "radius": 4.4, "status": "slow", "dur": 3.0, "tip": "A crowd of mist-frogs cuts at once."}},
				{"id": "phantom_tide", "name": "Phantom Tide", "attr": "spirit", "role": "Mist mage", "bonus": {"cost": 0.08, "ward": 0.08}, "regalia": "halo~8af0e0", "skill": {"name": "Drowning Fog", "kind": "pull", "dmg": 80, "cost": 46, "cd": 16.0, "radius": 8.0, "status": "freeze", "dur": 2.0, "tip": "Fog drags them in and freezes them."}},
			]},
		{
			"id": "hushfang",
			"name": "Hushfang",
			"attr": "might",
			"role": "Assassin",
			"bonus": {"crit": 0.12, "power": 0.08},
			"regalia": "cape~7a2a3a",
			"skill": {"name": "Silent Knell", "kind": "charge", "dmg": 78, "cost": 30, "cd": 12.0, "range": 9.0, "status": "break", "dur": 5.0, "tip": "One strike nobody hears coming."},
			"then": [
				{"id": "deathbell", "name": "Deathbell", "attr": "might", "role": "Executioner", "bonus": {"power": 0.12, "crit": 0.06}, "regalia": "veil~c0304a", "skill": {"name": "Final Toll", "kind": "charge", "dmg": 185, "cost": 55, "cd": 18.0, "range": 10.0, "status": "break", "dur": 6.0, "tip": "The bell rings once for them."}},
				{"id": "shadowclapper", "name": "Shadow Clapper", "attr": "agility", "role": "Relentless", "bonus": {"haste": 0.1, "speed": 0.06}, "regalia": "crown~6a50a0", "skill": {"name": "Cut the Echo", "kind": "strike", "dmg": 95, "cost": 30, "cd": 7.0, "range": 3.0, "status": "stun", "dur": 1.0, "tip": "A flurry too fast to count."}},
			]},
		{
			"id": "stormdancer",
			"name": "Stormdancer",
			"attr": "spirit",
			"role": "Storm adept",
			"bonus": {"cost": 0.1, "power": 0.1},
			"regalia": "mantle~ffe34a",
			"skill": {"name": "Tempest Waltz", "kind": "chain", "dmg": 36, "cost": 28, "cd": 9.0, "range": 9.0, "jumps": 6, "tip": "Lightning dances through the whole pack."},
			"then": [
				{"id": "thunder_regent", "name": "Thunder Regent", "attr": "spirit", "role": "Storm lord", "bonus": {"power": 0.12, "cost": 0.06}, "regalia": "crown~fff060", "skill": {"name": "Crown of Lightning", "kind": "blast", "dmg": 48, "cost": 55, "cd": 18.0, "range": 11.0, "radius": 4.2, "delay": 0.4, "ticks": 5, "status": "stun", "dur": 0.6, "tip": "The storm obeys."}},
				{"id": "sparkblade", "name": "Sparkblade", "attr": "might", "role": "Charged fighter", "bonus": {"power": 0.08, "ward": 0.08}, "regalia": "wings~ffd030", "skill": {"name": "Ball Lightning", "kind": "nova", "dmg": 110, "cost": 44, "cd": 13.0, "radius": 4.2, "status": "stun", "dur": 1.2, "tip": "Burst like a struck bell."}},
			]},
	],
	"hammer": [
		{
			"id": "great_toller",
			"name": "Great Toller",
			"attr": "vigor",
			"role": "Bastion",
			"bonus": {"hp": 0.15, "ward": 0.08},
			"regalia": "mantle~b0b8d0",
			"skill": {"name": "The Great Toll", "kind": "shield", "amount": 130, "cost": 34, "cd": 18.0, "taunt": 9.0, "tip": "A towering guard that draws every eye."},
			"then": [
				{"id": "belfry_colossus", "name": "Belfry Colossus", "attr": "vigor", "role": "Living tower", "bonus": {"hp": 0.12, "ward": 0.08}, "regalia": "crown~d0d8f0", "skill": {"name": "Tower Stance", "kind": "shield", "amount": 260, "cost": 50, "cd": 26.0, "taunt": 12.0, "tip": "Nothing gets past."}},
				{"id": "oathkeeper", "name": "Oathkeeper", "attr": "spirit", "role": "Guardian of friends", "bonus": {"ward": 0.06, "cost": 0.08}, "regalia": "halo~f0e0b0", "skill": {"name": "Shared Oath", "kind": "party_shield", "amount": 115, "cost": 52, "cd": 24.0, "tip": "Your guard becomes everyone's."}},
			]},
		{
			"id": "knellbreaker",
			"name": "Knellbreaker",
			"attr": "might",
			"role": "Breaker",
			"bonus": {"power": 0.15, "crit": 0.06},
			"regalia": "banner~d04040",
			"skill": {"name": "Doomstroke", "kind": "strike", "dmg": 90, "cost": 34, "cd": 12.0, "range": 2.8, "status": "stun", "dur": 1.5, "tip": "Everything behind one swing."},
			"then": [
				{"id": "worldringer", "name": "Worldringer", "attr": "might", "role": "Earthshaker", "bonus": {"power": 0.14, "hp": 0.05}, "regalia": "antlers~ff7040", "skill": {"name": "World's End Toll", "kind": "nova", "dmg": 135, "cost": 60, "cd": 20.0, "radius": 5.2, "status": "stun", "dur": 2.0, "tip": "The ground itself rings."}},
				{"id": "ironclapper", "name": "Iron Clapper", "attr": "vigor", "role": "Armoured brawler", "bonus": {"hp": 0.08, "power": 0.08}, "regalia": "crown~a05050", "skill": {"name": "Anvil Drop", "kind": "leap", "dmg": 120, "distance": 6.0, "cost": 45, "cd": 14.0, "radius": 3.4, "status": "break", "dur": 6.0, "tip": "Heavy things fall hard."}},
			]},
		{
			"id": "hearthringer",
			"name": "Hearthringer",
			"attr": "spirit",
			"role": "War chanter",
			"bonus": {"cost": 0.1, "hp": 0.08},
			"regalia": "banner~ff9a5a",
			"skill": {"name": "Hearthsong", "kind": "party_heal", "amount": 48, "cost": 36, "cd": 17.0, "tip": "A warm toll that puts the party back on its feet."},
			"then": [
				{"id": "emberchoir", "name": "Ember Choir", "attr": "spirit", "role": "Battle healer", "bonus": {"cost": 0.08, "haste": 0.06}, "regalia": "halo~ff8a3a", "skill": {"name": "Bonfire Hymn", "kind": "party_heal", "amount": 92, "cost": 55, "cd": 22.0, "tip": "Warmth enough for everyone."}},
				{"id": "warbanner", "name": "War Banner", "attr": "might", "role": "Frontline captain", "bonus": {"power": 0.1, "ward": 0.06}, "regalia": "crown~ffa860", "skill": {"name": "Rallying Peal", "kind": "resonance", "dmg": 34, "amount": 16, "cost": 50, "cd": 20.0, "radius": 4.4, "ticks": 7, "tip": "Plant the standard and hold."}},
			]},
	],
	"windhook": [
		{
			"id": "galebinder",
			"name": "Galebinder",
			"attr": "spirit",
			"role": "Force wielder",
			"bonus": {"haste": 0.1, "cost": 0.08},
			"regalia": "mantle~8ac8ff",
			"skill": {"name": "Eye of the Gale", "kind": "pull", "dmg": 46, "cost": 32, "cd": 12.0, "radius": 8.5, "status": "stun", "dur": 1.5, "tip": "The wind drags everything in and holds it."},
			"then": [
				{"id": "maelstrom", "name": "Maelstrom Sovereign", "attr": "spirit", "role": "Master of force", "bonus": {"cost": 0.08, "power": 0.1}, "regalia": "crown~60a0ff", "skill": {"name": "Maelstrom", "kind": "pull", "dmg": 105, "cost": 55, "cd": 18.0, "radius": 10.0, "status": "stun", "dur": 2.2, "tip": "Everything comes to you."}},
				{"id": "frostweaver", "name": "Frostweaver", "attr": "vigor", "role": "Winter warden", "bonus": {"hp": 0.08, "ward": 0.08}, "regalia": "antlers~c8f0ff", "skill": {"name": "Stillwinter", "kind": "blast", "vfx": "stillwinter", "dmg": 32, "cost": 52, "cd": 20.0, "range": 11.0, "radius": 4.6, "delay": 0.4, "ticks": 5, "status": "freeze", "dur": 1.2, "tip": "The air stops moving."}},
			]},
		{
			"id": "skyreaver",
			"name": "Skyreaver",
			"attr": "might",
			"role": "Diver",
			"bonus": {"power": 0.12, "ward": 0.06},
			"regalia": "cape~e06a50",
			"skill": {"name": "Meteor Hook", "kind": "leap", "dmg": 74, "distance": 7.0, "cost": 32, "cd": 12.0, "radius": 3.4, "status": "stun", "dur": 1.2, "tip": "Come down like a falling bell."},
			"then": [
				{"id": "heavenfall", "name": "Heavenfall", "attr": "might", "role": "Sky destroyer", "bonus": {"power": 0.12, "hp": 0.06}, "regalia": "wings~ff7a5a", "skill": {"name": "Starfall Plunge", "kind": "leap", "dmg": 160, "distance": 9.0, "cost": 55, "cd": 18.0, "radius": 4.4, "status": "stun", "dur": 1.8, "tip": "The highest jump, the worst landing."}},
				{"id": "chainmaster", "name": "Chainmaster", "attr": "agility", "role": "Duelist", "bonus": {"crit": 0.1, "haste": 0.06}, "regalia": "veil~c08060", "skill": {"name": "Reaping Arc", "kind": "strike", "dmg": 100, "cost": 34, "cd": 8.0, "range": 4.4, "status": "break", "dur": 6.0, "tip": "A long hook that opens them up."}},
			]},
		{
			"id": "zephyr",
			"name": "Zephyr Strider",
			"attr": "agility",
			"role": "Skirmisher",
			"bonus": {"speed": 0.12, "crit": 0.1},
			"regalia": "cape~a0f0c0",
			"skill": {"name": "Razor Wind", "kind": "nova", "dmg": 48, "cost": 24, "cd": 8.0, "radius": 4.0, "status": "slow", "dur": 3.0, "tip": "A ring of cutting air."},
			"then": [
				{"id": "tempest_dancer", "name": "Tempest Dancer", "attr": "agility", "role": "Whirlwind", "bonus": {"speed": 0.08, "haste": 0.08}, "regalia": "wings~c0ffd8", "skill": {"name": "Cyclone Waltz", "kind": "nova", "dmg": 112, "cost": 44, "cd": 13.0, "radius": 5.0, "status": "slow", "dur": 3.0, "tip": "A dance that scatters armies."}},
				{"id": "cloudmonk", "name": "Cloud Monk", "attr": "spirit", "role": "Calm wind", "bonus": {"cost": 0.08, "hp": 0.08}, "regalia": "halo~e8fff4", "skill": {"name": "Breath of Sky", "kind": "heal", "amount": 170, "cost": 48, "cd": 20.0, "tip": "One breath restores you or a friend."}},
			]},
	],
}

## Tactical companions complement the signature instead of merely upgrading the same action.
const COMPANIONS := {
	# Bellstaff: sustain, protect, or step into the battle.
	"choirsage": {"name": "Kindling Note", "kind": "heal", "amount": 74, "cost": 22, "cd": 7.0, "tip": "A quick heal for the most wounded frog while your chorus recharges."},
	"seraph_cantor": {"name": "Vigil Bell", "kind": "resonance", "dmg": 15, "amount": 29, "cost": 48, "cd": 19.0, "radius": 4.7, "ticks": 6, "tip": "Set a sustaining bell where the party can fight around it."},
	"tidal_oracle": {"name": "Shelter Current", "kind": "party_shield", "amount": 86, "cost": 38, "cd": 14.0, "tip": "Shield the whole party before the next wave lands."},
	"dawnwarden": {"name": "Radiant Rebuff", "kind": "nova", "scales": "vigor", "dmg": 39, "cost": 23, "cd": 9.0, "radius": 3.6, "status": "slow", "dur": 3.0, "tip": "Slow close enemies so wounded companions can move away."},
	"sunbulwark": {"name": "Rampart Toll", "kind": "pull", "scales": "vigor", "dmg": 61, "cost": 36, "cd": 13.0, "radius": 5.5, "status": "stun", "dur": 1.0, "tip": "Draw nearby foes off your allies into the shelter of your defenses."},
	"lightsworn": {"name": "Votive Step", "kind": "leap", "dmg": 93, "distance": 6.8, "cost": 32, "cd": 11.0, "radius": 3.5, "tip": "Leap into the fray with a burst of light; use Guarded for a landing shield."},
	"starchime": {"name": "Daystar Lance", "kind": "bolt", "scales": "agility", "dmg": 67, "cost": 20, "cd": 5.0, "range": 13.0, "tip": "A fast, focused hit when there is no pack to chain through."},
	"comet_herald": {"name": "Tail of the Comet", "kind": "chain", "scales": "agility", "dmg": 68, "cost": 36, "cd": 11.0, "range": 10.0, "jumps": 4, "tip": "Sweep up survivors after Comet Call with a short, bright chain."},
	"nova_weaver": {"name": "Quiet Zenith", "kind": "blast", "dmg": 29, "cost": 36, "cd": 14.0, "range": 11.5, "radius": 3.7, "delay": 0.35, "ticks": 4, "status": "slow", "dur": 2.0, "tip": "Lay a persistent field where the next pack will walk."},

	# Bow: mark, reposition, then pick the right line of fire.
	"gloamstalker": {"name": "Brushstep", "kind": "dash", "distance": 5.7, "cost": 15, "cd": 7.0, "tip": "Slip away after marking your quarry without spending your big shot."},
	"nightfeather": {"name": "Pinion Volley", "kind": "chain", "style": "arrow", "dmg": 69, "cost": 34, "cd": 10.0, "range": 13.5, "jumps": 4, "tip": "Spend a lighter volley on scattered foes and save Last Light for the leader."},
	"thornwarden": {"name": "Briarweft", "kind": "party_shield", "scales": "vigor", "amount": 80, "cost": 35, "cd": 16.0, "tip": "A woven bramble screen buys the party time to retreat through your trap."},
	"skysplitter": {"name": "Pierce the Wind", "kind": "bolt", "style": "arrow", "scales": "might", "dmg": 81, "cost": 25, "cd": 7.0, "range": 16.0, "tip": "Break armor with a heavy siege arrow.", "status": "break", "dur": 4.0},
	"heavenpiercer": {"name": "Fletched Fault", "kind": "blast", "style": "arrow", "scales": "might", "dmg": 110, "cost": 40, "cd": 13.0, "range": 15.0, "radius": 3.1, "delay": 0.8, "status": "stun", "dur": 1.0, "tip": "A delayed breach charge punches into a tight pack."},
	"stormfletcher": {"name": "Sheltering Flight", "kind": "dash", "distance": 7.2, "cost": 22, "cd": 7.0, "tip": "Move clear of the next target area while your arrow storm works."},
	"echowarden": {"name": "Hedgerow Song", "kind": "heal", "scales": "vigor", "amount": 77, "cost": 25, "cd": 9.0, "tip": "Tend the weakest frog when a full-party effect would go to waste."},
	"harmonist": {"name": "Grove Hearth", "kind": "resonance", "dmg": 12, "amount": 28, "cost": 45, "cd": 18.0, "radius": 4.1, "ticks": 6, "tip": "Plant a healing point that allies can regroup around."},
	"windchanter": {"name": "Crosswind Net", "kind": "blast", "style": "arrow", "dmg": 24, "cost": 35, "cd": 13.0, "range": 14.5, "radius": 3.7, "delay": 0.3, "ticks": 4, "status": "slow", "dur": 2.5, "tip": "Hold a knot of foes at range so the party can keep moving."},

	# Blades: avoid dangerous exchanges, then punish an opening.
	"mistleaper": {"name": "Afterimage", "kind": "dash", "distance": 5.4, "cost": 14, "cd": 7.0, "tip": "After you leap in, keep a separate short escape ready."},
	"veilwalker": {"name": "Broken Mirror", "kind": "strike", "scales": "agility", "dmg": 115, "cost": 30, "cd": 8.0, "range": 2.9, "status": "break", "dur": 4.0, "tip": "Punish one exposed target instead of chasing more area damage."},
	"phantom_tide": {"name": "Night Anchor", "kind": "pull", "scales": "spirit", "dmg": 68, "cost": 34, "cd": 13.0, "radius": 5.6, "status": "slow", "dur": 3.0, "tip": "Gather a loose pack together before the freezing chain."},
	"hushfang": {"name": "Lockjaw Feint", "kind": "strike", "dmg": 48, "cost": 17, "cd": 5.5, "range": 2.8, "status": "stun", "dur": 0.8, "tip": "A cheap interrupt while your opening charge is on cooldown."},
	"deathbell": {"name": "Graveside Step", "kind": "leap", "dmg": 90, "distance": 6.9, "cost": 33, "cd": 12.0, "radius": 3.6, "tip": "Jump over to a second group instead of spending your finishing blow on the first."},
	"shadowclapper": {"name": "Trick Bell", "kind": "chain", "scales": "agility", "dmg": 63, "cost": 32, "cd": 10.0, "range": 10.5, "jumps": 4, "tip": "Catch escaping enemies with a flick of lightning."},
	"stormdancer": {"name": "Charged Lunge", "kind": "charge", "scales": "agility", "dmg": 68, "cost": 23, "cd": 7.5, "range": 7.0, "status": "slow", "dur": 2.0, "tip": "Close the gap when ranged lightning alone won't pin your target."},
	"thunder_regent": {"name": "Far Thunder", "kind": "blast", "dmg": 27, "cost": 40, "cd": 14.0, "range": 11.0, "radius": 4.1, "delay": 0.65, "ticks": 4, "status": "stun", "dur": 0.6, "tip": "Pressure the ground around a distant pack with short interruptions."},
	"sparkblade": {"name": "Insulated Guard", "kind": "shield", "amount": 107, "cost": 28, "cd": 12.0, "tip": "Keep enough protection to stay in melee without burning an attack slot on retreat."},

	# Hammer: make space for party protection, retaliation or ground control.
	"great_toller": {"name": "Gatekeeper's Call", "kind": "pull", "scales": "vigor", "dmg": 43, "cost": 24, "cd": 10.0, "radius": 5.7, "status": "slow", "dur": 2.5, "tip": "Pull threats inward where your party can hit them together."},
	"belfry_colossus": {"name": "Foundation Brace", "kind": "shield", "scales": "vigor", "amount": 136, "cost": 34, "cd": 13.0, "tip": "Take the next heavy hit yourself without spending your area control."},
	"oathkeeper": {"name": "Mend the Oath", "kind": "heal", "scales": "vigor", "amount": 121, "cost": 29, "cd": 10.0, "tip": "Pick the weakest ally up between party shields."},
	"knellbreaker": {"name": "Rattle the Stones", "kind": "blast", "scales": "might", "dmg": 62, "cost": 25, "cd": 9.5, "range": 8.5, "radius": 3.3, "delay": 0.5, "status": "slow", "dur": 2.5, "tip": "Threaten a group beyond the reach of your hammer."},
	"worldringer": {"name": "Landfall", "kind": "leap", "dmg": 118, "distance": 6.9, "cost": 38, "cd": 13.5, "radius": 3.7, "status": "slow", "dur": 3.0, "tip": "Bring the fight to a pack rather than waiting for it to bunch up at your feet."},
	"ironclapper": {"name": "Iron Chorus", "kind": "party_shield", "scales": "vigor", "amount": 97, "cost": 36, "cd": 15.0, "tip": "Protect the party while you use your heavy strike to crack a front line."},
	"hearthringer": {"name": "Bank the Coals", "kind": "shield", "scales": "spirit", "amount": 79, "cost": 22, "cd": 10.0, "tip": "A small, quick ward makes it safer to hold your healing ground."},
	"emberchoir": {"name": "Cinderbreak", "kind": "nova", "scales": "spirit", "dmg": 81, "cost": 34, "cd": 12.0, "radius": 4.1, "status": "break", "dur": 4.0, "tip": "Crack armor close to your hearth so the party can share the opening."},
	"warbanner": {"name": "Rally Point", "kind": "resonance", "scales": "vigor", "dmg": 18, "amount": 29, "cost": 47, "cd": 18.0, "radius": 4.6, "ticks": 5, "tip": "Place the rallying bell where the party can shore up a fight."},

	# Windhook: split control from damage; carry an out for the next wave.
	"galebinder": {"name": "Hook the Squall", "kind": "blast", "dmg": 49, "cost": 24, "cd": 9.0, "range": 11.0, "radius": 3.1, "delay": 0.35, "status": "slow", "dur": 2.5, "tip": "Pin the next pack before it enters the reach of your hook."},
	"maelstrom": {"name": "Sleet Wakes", "kind": "chain", "dmg": 66, "cost": 35, "cd": 11.0, "range": 11.5, "jumps": 5, "status": "slow", "dur": 2.0, "tip": "Run frost through stragglers without needing to pull them first."},
	"frostweaver": {"name": "Rime Mantle", "kind": "party_shield", "scales": "vigor", "amount": 91, "cost": 36, "cd": 16.0, "tip": "Lay a protective mantle over allies while the winter field holds its ground."},
	"skyreaver": {"name": "Hooklash", "kind": "strike", "dmg": 65, "cost": 19, "cd": 6.0, "range": 3.5, "status": "break", "dur": 3.0, "tip": "Make room right after you land instead of spending another jump."},
	"heavenfall": {"name": "Gravity Wake", "kind": "nova", "dmg": 98, "cost": 35, "cd": 11.5, "radius": 4.3, "status": "slow", "dur": 3.0, "tip": "Slow the next ring of enemies after the landing shock has cleared."},
	"chainmaster": {"name": "Dragline", "kind": "pull", "scales": "agility", "dmg": 68, "cost": 32, "cd": 12.0, "radius": 5.6, "status": "stun", "dur": 0.9, "tip": "Pull loose targets into striking reach instead of chasing them individually."},
	"zephyr": {"name": "Leaf on the Wind", "kind": "dash", "distance": 6.2, "cost": 15, "cd": 6.5, "tip": "Leave the edge of the fight quickly after your cutting wind."},
	"tempest_dancer": {"name": "Ribbon Hook", "kind": "leap", "scales": "agility", "dmg": 97, "distance": 7.4, "cost": 36, "cd": 12.0, "radius": 3.6, "tip": "Jump from one pocket of enemies to the next without interrupting the rhythm."},
	"cloudmonk": {"name": "Still Air", "kind": "party_shield", "amount": 103, "cost": 37, "cd": 16.0, "tip": "Stop the next hit on the whole party; keep Breath of Sky for the deepest wound."}
}

static func find(cls: String, id: String) -> Dictionary:
	for first in LIST[cls]:
		if first.id == id:
			return first
		for second in first.then:
			if second.id == id:
				return second
	return {}

static func tier(cls: String, id: String) -> int:
	for first in LIST[cls]:
		if first.id == id:
			return 1
	return 0 if find(cls, id).is_empty() else 2

## What this build may still choose from.
static func options(cls: String, build: Dictionary) -> Array:
	if build.get("path", "") == "":
		return LIST[cls]
	if build.get("path2", "") == "":
		return find(cls, build.path).then
	return []

static func level_for(cls: String, id: String) -> int:
	return LEVEL if tier(cls, id) == 1 else LEVEL2

static func need_for(cls: String, id: String) -> int:
	return NEED if tier(cls, id) == 1 else NEED2

static func meets(cls: String, build: Dictionary, level: int, id: String) -> bool:
	if not options(cls, build).any(func(p): return p.id == id):
		return false
	return level >= level_for(cls, id) and int(build.get("attrs", {}).get(find(cls, id).attr, 0)) >= need_for(cls, id)

static func skill_index(cls: String, id: String) -> int:
	for i in LIST[cls].size():
		if LIST[cls][i].id == id:
			return FIRST + i
		for j in 2:
			if LIST[cls][i].then[j].id == id:
				return SECOND + i * 2 + j
	return -1

static func skill_id(cls: String, id: String) -> String:
	return "%s:%d" % [cls, skill_index(cls, id)]

static func companion_id(cls: String, id: String) -> String:
	return "%s:%d" % [cls, skill_index(cls, id) + COMPANION_FIRST - FIRST]

static func skill_ids(cls: String, id: String) -> Array[String]:
	var ids: Array[String] = []
	if skill_index(cls, id) >= FIRST:
		ids.append(skill_id(cls, id))
		ids.append(companion_id(cls, id))
		var branch_index: int = skill_index(cls, id) - FIRST
		for art_slot in 2:
			ids.append("%s:%d" % [cls, EXTRA_ADVANCEMENT_FIRST + branch_index * 2 + art_slot])
	return ids

static func earned_skills(cls: String, build: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for slot in ["path", "path2"]:
		var path: String = build.get(slot, "")
		if path != "":
			ids.append_array(skill_ids(cls, path))
	return ids

static func unlock_level(i: int) -> int:
	if i >= EXTRA_ADVANCEMENT_FIRST:
		return LEVEL if i < EXTRA_ADVANCEMENT_FIRST + 6 else LEVEL2
	return LEVEL if (i < SECOND or i >= COMPANION_FIRST and i < COMPANION_SECOND) else LEVEL2

static func skill(cls: String, i: int) -> Dictionary:
	if not LIST.has(cls) or i < FIRST or i >= END_INDEX:
		return {}
	if i >= EXTRA_ADVANCEMENT_FIRST:
		@warning_ignore("integer_division")
		var ordinal: int = (i - EXTRA_ADVANCEMENT_FIRST) / 2
		var branch: Dictionary
		if ordinal < 3:
			branch = LIST[cls][ordinal]
		else:
			@warning_ignore("integer_division")
			branch = LIST[cls][(ordinal - 3) / 2].then[(ordinal - 3) % 2]
		return AdvancedArts.branch_art(cls, branch, (i - EXTRA_ADVANCEMENT_FIRST) % 2, unlock_level(i))
	var companion := i >= COMPANION_FIRST
	var original := i - (COMPANION_FIRST - FIRST) if companion else i
	var path: Dictionary
	if original < SECOND:
		path = LIST[cls][original - FIRST]
	else:
		@warning_ignore("integer_division")
		path = LIST[cls][(original - SECOND) / 2].then[(original - SECOND) % 2]
	return COMPANIONS[path.id] if companion else path.skill

## The highest advancement taken, or {}.
static func current(cls: String, build: Dictionary) -> Dictionary:
	var id: String = build.get("path2", "")
	if id == "":
		id = build.get("path", "")
	return find(cls, id) if id != "" else {}

## Permanent: there is no way back except a reclass.
static func take(cls: String, build: Dictionary, level: int, id: String) -> bool:
	if not meets(cls, build, level, id):
		return false
	build["path" if tier(cls, id) == 1 else "path2"] = id
	if not build.has("granted"):
		build.granted = []
	for granted_id in skill_ids(cls, id):
		if granted_id not in build.granted:
			build.granted.append(granted_id)
	return true

static func bonus(cls: String, build: Dictionary, key: String) -> float:
	var total := 0.0
	for slot in ["path", "path2"]:
		var id: String = build.get(slot, "")
		if id != "":
			total += find(cls, id).get("bonus", {}).get(key, 0.0)
	return total

## The accessories a class wears: its own, and its first advancement's under a second.
static func regalia(cls: String, id: String) -> Array:
	var out: Array = []
	for first in LIST[cls]:
		if first.id == id:
			out = [first.regalia]
		for second in first.then:
			if second.id == id:
				out = [first.regalia, second.regalia]
	return out

static func describe_bonus(p: Dictionary) -> String:
	const WORDS := {"power": "damage", "hp": "health", "ward": "damage resisted", "haste": "faster cooldowns", "cost": "cheaper skills", "speed": "move speed", "crit": "critical chance"}
	var parts: Array = []
	for key in p.bonus:
		parts.append("+%d%% %s" % [roundi(p.bonus[key] * 100.0), WORDS[key]])
	return ", ".join(parts)
