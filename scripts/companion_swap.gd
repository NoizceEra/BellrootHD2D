extends RefCounted
## Companion swap depth (backlog #46 remainder): the swap itself
## already existed -- one slot (Data.PARTY_SIZE), gate-checked by
## game.companion_available(), outgoing companion sent home, prompt
## naming both. What was missing was the moment: the outgoing
## companion vanished home on a toast line, with no farewell, no
## explanation that nobody is lost, and no rollback if the save
## failed. This module only names that moment. State is the existing
## party save field plus one flags.chests string key (the
## drizzlet_prologue pattern), so no save format changes and existing
## saves are untouched: a save that has swapped before simply sees
## the first-swap explanation once, then the short farewell.
## No open mystery is answered; companions choose to wait, are never
## dismissed from the story, and every line ends on a light.
const KEY := "companion_swap_explained"

## True once the first-swap explanation has played and been saved.
static func explained(flags: Dictionary) -> bool:
	return KEY in flags.get("chests", [])

## A swap is exactly: somebody walks, somebody else was walking.
## Recruiting into an empty slot and dismissing at home are not swaps
## and keep their own lines.
static func is_swap(current_id: String, incoming_id: String) -> bool:
	return current_id != "" and incoming_id != "" and current_id != incoming_id

## The outgoing companion's farewell. The first swap also explains
## the arrangement plainly: they wait at home by their own lantern,
## kettle on, and can walk again whenever you come and ask -- nobody
## is lost by swapping. Later swaps keep it short and warm.
static func farewell_line(outgoing: String, incoming: String, first: bool) -> String:
	if first:
		return "%s looks from you to %s, and nods like this was always the plan. \"One road, two walkers -- that is the shape of it, and it is a good shape. I will wait at home by my lantern, kettle on, and mend whatever wants mending. Come and ask whenever you like and I will walk again; nobody is lost by taking turns.\" %s takes the place at your side, and %s lifts the home lantern a little higher as you go, so the road behind you stays lit too." % [outgoing, incoming, incoming, outgoing]
	return "\"My turn to keep the kettle,\" %s says, easy as anything, and steps back toward home. \"Walk well, both of you. I will be by my lantern when the road bends back.\" %s falls in beside you, and the lantern behind you burns steady and small, like a promise kept warm." % [outgoing, incoming]

## Dismissing at home: waiting is a choice with a kettle, not an
## ending. They stay findable, by their lantern, exactly here.
static func waiting_line(name: String) -> String:
	return "%s settles in at home and hangs the lantern where the road can see it. \"I will wait here -- kettle on, ears open. Come back whenever the road wants company again.\" The light stays lit behind you as you go." % name

static func banner_title(incoming: String) -> String:
	return "%s walks with you" % incoming

static func banner_sub(outgoing: String) -> String:
	return "%s waits at home by the lantern -- ask anytime to swap back" % outgoing
