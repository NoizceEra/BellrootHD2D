extends RefCounted
## Chorling hear / show-map abilities (backlog #45 remainder).
## The Chorling who chose to walk with you can be asked, now and
## then, what it hears nearby — and it will point at the map
## toward the kind of place its senses trust at this chapter.
## Pure logic, text only: no gates, no rewards, no mystery
## answered, nobody caged or owned.
##
## Cooldown state is SESSION-ONLY by design: it lives in a plain
## Dictionary the caller keeps in memory (game.gd holds one var),
## never in flags, so there is no save-format change at all and
## existing saves are untouched. A cooldown is pacing, not
## progress — persisting it would need a wall-clock timestamp in
## the save for no player benefit, and a fresh session simply
## starts ready, like the combat act_cd on chorling.gd nodes.
## Chapter stage reuses chorling_guide.gd read-only.

const Guide := preload("res://scripts/chorling_guide.gd")

## One ability per Chorling: what it listens for, what it points
## at on the map, and how long it rests between asks (seconds).
const ABILITIES := {
	"drizzlet": {"name": "Drizzlet", "ability": "Gutter Listening",
		"sense": "presses an ear to the nearest drip",
		"hear_focus": "running water, however small, and where it is going",
		"map_focus": "wet pawprint", "cooldown": 40.0},
	"puffernote": {"name": "Puffernote", "ability": "Wind Reading",
		"sense": "turns slowly until its fur settles",
		"hear_focus": "which way the air is travelling and what it carried",
		"map_focus": "feather-light arrow", "cooldown": 35.0},
	"mossbell": {"name": "Mossbell", "ability": "Soft-Ground Sense",
		"sense": "pats the ground twice and waits",
		"hear_focus": "tired places, soft ground, and where resting is safe",
		"map_focus": "mossy thumbprint", "cooldown": 45.0},
	"hushcap": {"name": "Hushcap", "ability": "Quiet Listening",
		"sense": "goes very still on the quiet side of the road",
		"hear_focus": "footsteps, shy voices, and sounds arriving early",
		"map_focus": "pale spore-dot", "cooldown": 50.0},
	"cindersong": {"name": "Cindersong", "ability": "Hearth Hearing",
		"sense": "cocks its head toward the warmest sound",
		"hear_focus": "kettles, hearths, and somebody glad to see travellers",
		"map_focus": "ember-bright dot", "cooldown": 35.0},
	"knockroot": {"name": "Knockroot", "ability": "Timber Knocking",
		"sense": "knocks twice and listens to the answer",
		"hear_focus": "hollow wood, true beams, and doors that open kindly",
		"map_focus": "knocked ring", "cooldown": 45.0},
	"thundersnoot": {"name": "Thundersnoot", "ability": "Weather Sniffing",
		"sense": "points its nose at the sky and considers",
		"hear_focus": "weather thinking about itself, near or far",
		"map_focus": "small storm curl", "cooldown": 55.0},
	"glimmermoth": {"name": "Glimmermoth", "ability": "Lamp Counting",
		"sense": "drifts up and counts the lights",
		"hear_focus": "lamps, lit windows, and paths somebody tends",
		"map_focus": "glowing wing-mark", "cooldown": 40.0},
	"lilychime": {"name": "Lilychime", "ability": "Stillwater Chime",
		"sense": "hums one soft note and listens for the reply",
		"hear_focus": "still water, true words, and calm worth trusting",
		"map_focus": "ringed ripple", "cooldown": 50.0},
}

## What there is to hear nearby, by chapter stage 1-5.
const HEAR_NEAR := {
	1: "lane sounds first — kettle steam, hedge gossip, a gate somebody oiled recently",
	2: "fen and skyway sounds — reedlight water below, timber creaks above, weather arriving early",
	3: "city sounds — hearing-room murmurs, petition queues, and the Northwatch road opening north",
	4: "under-Tree sounds — lamp oil, root-song, and quiet rooms where somebody tended the light",
	5: "open-road sounds — waystation canvas, a bridge that held, and lanterns kept for whoever follows",
}

## What the map point means at each stage: a place worth walking
## toward, named plainly. Text only; nothing is unlocked.
const MAP_POINTS := {
	1: "the home lanes of Chimecross, where the road is kindest to start",
	2: "the Willowmere and Cloudgrove crossing, where water and wind agree on the way",
	3: "Lebellia's hearing rooms and the Northwatch road beyond them",
	4: "the lamplit way down under the Tree, where the footing is tended",
	5: "the Plains waystation and the bridge that held, lanterns lit for whoever follows",
}

const FALLBACK_HEAR := "It tilts its head at the road, listening for the kind part, and walks on beside you."
const FALLBACK_MAP := "On the map it points at wherever you are standing, which is its way of saying: start here, together."

static func has_ability(chorling_id: String) -> bool:
	return ABILITIES.has(chorling_id)

static func cooldown_seconds(chorling_id: String) -> float:
	if not ABILITIES.has(chorling_id):
		return 0.0
	return float(ABILITIES[chorling_id]["cooldown"])

## Seconds until this Chorling is ready to be asked again.
## state: session Dictionary of chorling_id -> ready-at time
## (same clock as `now`, seconds). Missing/junk entries are ready.
static func remaining(state: Dictionary, chorling_id: String, now: float) -> float:
	var ready_at: Variant = state.get(chorling_id, 0.0)
	if not (ready_at is float or ready_at is int):
		return 0.0
	return maxf(0.0, float(ready_at) - now)

static func is_ready(state: Dictionary, chorling_id: String, now: float) -> bool:
	return has_ability(chorling_id) and remaining(state, chorling_id, now) <= 0.0

## What this Chorling hears nearby at this chapter stage.
static func hear_line(chorling_id: String, stage: int) -> String:
	if not ABILITIES.has(chorling_id):
		return FALLBACK_HEAR
	var a: Dictionary = ABILITIES[chorling_id]
	return "%s %s, listening for %s. Nearby: %s." % [
		a["name"], a["sense"], a["hear_focus"],
		HEAR_NEAR[clampi(stage, 1, 5)]]

## What this Chorling points at on the map at this stage.
static func map_hint(chorling_id: String, stage: int) -> String:
	if not ABILITIES.has(chorling_id):
		return FALLBACK_MAP
	var a: Dictionary = ABILITIES[chorling_id]
	return "On the map, %s leaves a %s toward %s." % [
		a["name"], a["map_focus"], MAP_POINTS[clampi(stage, 1, 5)]]

## Ask the companion. Pure: takes the session state and the
## caller's flags (read-only, for chapter stage via the guide),
## returns {ok, hear, map, heard, remaining, state} where state
## is a NEW Dictionary — the input state and flags are never
## mutated, and nothing is written to any save.
static func use(state: Dictionary, chorling_id: String, flags: Dictionary, now: float) -> Dictionary:
	if not has_ability(chorling_id):
		return {"ok": false, "hear": FALLBACK_HEAR, "map": FALLBACK_MAP,
			"heard": "", "remaining": 0.0, "state": state.duplicate()}
	var wait := remaining(state, chorling_id, now)
	if wait > 0.0:
		var a: Dictionary = ABILITIES[chorling_id]
		return {"ok": false,
			"hear": "%s is still listening to the last thing it heard. Give it a moment." % a["name"],
			"map": "", "heard": "", "remaining": wait,
			"state": state.duplicate()}
	var stage := Guide.chapter_stage(flags)
	var next_state := state.duplicate()
	next_state[chorling_id] = now + cooldown_seconds(chorling_id)
	return {"ok": true, "hear": hear_line(chorling_id, stage),
		"map": map_hint(chorling_id, stage),
		"heard": Guide.heard_hint(stage), "remaining": 0.0,
		"state": next_state}
