extends RefCounted
## Prologue join beat (backlog #2): Drizzlet, the starting companion,
## actually joins when first offered a Dewberry in the Weeping Roots.
## The generic befriend() flow already consumed one Dewberry, appended to
## flags.chorlings, set flags.companion and rolled back on save failure;
## what was missing was the join moment itself. This module only names
## that moment: state is the existing chorlings/companion fields plus one
## flags.chests string key (PR #43 pattern), so no save format changes and
## saves where Drizzlet already walks with you are untouched -- the wild
## Chorling check excludes befriended Chorlings, so the scene can never
## replay or re-charge a Dewberry there. No open mystery is answered;
## Drizzlet chooses, is never caged or owned, and the beat ends on a light.
const ID := "drizzlet"
const KEY := "drizzlet_prologue_joined"
const JOIN_TITLE := "Drizzlet"
const JOIN_LINE := "Drizzlet takes the Dewberry in both paws, very seriously, and then -- instead of eating it all -- breaks it in half and holds your half out until you take it. \"Share,\" Drizzlet says, as if that settles the whole arrangement. Rain that has not fallen yet beads bright on small blue ears. \"You smell like a road that needs company. I know where the water hides, and I am tired of knowing it alone.\" Drizzlet hops up beside you, shakes a spray of droplets into the grey Weeping Roots light, and for a moment every drop catches and holds a little lantern-glow of its own. \"There,\" Drizzlet says, pleased. \"Now the road looks lit. Walk, Bellkeeper. I will keep up.\""
const JOIN_BANNER := "Drizzlet joins you"
const JOIN_BANNER_SUB := "Soaks foes, finds hidden water -- and shares the Dewberry"

## True once the prologue join scene has played and been saved.
static func joined(flags: Dictionary) -> bool:
	return KEY in flags.get("chests", [])

## The one first offer: Drizzlet, not yet befriended, scene not yet seen.
## Any other Chorling, an already-befriended Drizzlet (existing saves),
## or a replayed offer all return false and keep the generic flow.
static func first_join(flags: Dictionary, id: String) -> bool:
	return id == ID and not ID in flags.get("chorlings", []) and not joined(flags)

## Elder Wren's tower-gate counsel. Once Drizzlet has joined she no
## longer sends you to bring a Dewberry to a friend already at your side.
static func wren_tower_line(flags: Dictionary) -> String:
	if ID in flags.get("chorlings", []):
		return "The Warden holds the tower. Your Rain Bell will open the gate. And Drizzlet chose the road with you -- good. Keep that small light close, Bellkeeper; the tower is darker for being lonely."
	return "The Warden holds the tower. Your Rain Bell will open the gate. If you can, bring a dewberry to the Drizzlet in the Weeping Roots first."
