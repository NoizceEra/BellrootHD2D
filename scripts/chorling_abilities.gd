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
		"map_focus": "wet pawprint", "cooldown": 40.0, "marker_color": "5ab8e8"},
	"puffernote": {"name": "Puffernote", "ability": "Wind Reading",
		"sense": "turns slowly until its fur settles",
		"hear_focus": "which way the air is travelling and what it carried",
		"map_focus": "feather-light arrow", "cooldown": 35.0, "marker_color": "f2e6b8"},
	"mossbell": {"name": "Mossbell", "ability": "Soft-Ground Sense",
		"sense": "pats the ground twice and waits",
		"hear_focus": "tired places, soft ground, and where resting is safe",
		"map_focus": "mossy thumbprint", "cooldown": 45.0, "marker_color": "8fd47a"},
	"hushcap": {"name": "Hushcap", "ability": "Quiet Listening",
		"sense": "goes very still on the quiet side of the road",
		"hear_focus": "footsteps, shy voices, and sounds arriving early",
		"map_focus": "pale spore-dot", "cooldown": 50.0, "marker_color": "d8c8f0"},
	"cindersong": {"name": "Cindersong", "ability": "Hearth Hearing",
		"sense": "cocks its head toward the warmest sound",
		"hear_focus": "kettles, hearths, and somebody glad to see travellers",
		"map_focus": "ember-bright dot", "cooldown": 35.0, "marker_color": "ff9a4a"},
	"knockroot": {"name": "Knockroot", "ability": "Timber Knocking",
		"sense": "knocks twice and listens to the answer",
		"hear_focus": "hollow wood, true beams, and doors that open kindly",
		"map_focus": "knocked ring", "cooldown": 45.0, "marker_color": "c98a5a"},
	"thundersnoot": {"name": "Thundersnoot", "ability": "Weather Sniffing",
		"sense": "points its nose at the sky and considers",
		"hear_focus": "weather thinking about itself, near or far",
		"map_focus": "small storm curl", "cooldown": 55.0, "marker_color": "ffe14a"},
	"glimmermoth": {"name": "Glimmermoth", "ability": "Lamp Counting",
		"sense": "drifts up and counts the lights",
		"hear_focus": "lamps, lit windows, and paths somebody tends",
		"map_focus": "glowing wing-mark", "cooldown": 40.0, "marker_color": "b8f0ff"},
	"lilychime": {"name": "Lilychime", "ability": "Stillwater Chime",
		"sense": "hums one soft note and listens for the reply",
		"hear_focus": "still water, true words, and calm worth trusting",
		"map_focus": "ringed ripple", "cooldown": 50.0, "marker_color": "f0a8c8"},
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

## Where the map marker lands per stage: a real world spot matching
## MAP_POINTS, so the big map (scripts/minimap.gd) can draw the
## Chorling's mark there (edge-clamped when it is off the current
## chart) and the banner can give a compass readout. Session-only:
## the marker dict lives in memory, never in the save.
## underroot_point is the schematic survey-chart position (0-1)
## for stages whose spot is under the Tree, else (-1,-1).
const MAP_MARKERS := {
	1: {"at": Vector3(-3.4, 0, 5.2), "label": "Chimecross home lanes",
		"underroot_point": Vector2(-1, -1)},
	2: {"at": Vector3(-100, 0, -75), "label": "Willowmere crossing",
		"underroot_point": Vector2(-1, -1)},
	3: {"at": Vector3(420, 0, 0), "label": "Lebellia hearing rooms",
		"underroot_point": Vector2(-1, -1)},
	4: {"at": Vector3(650, 0, 300), "label": "lamplit way down",
		"underroot_point": Vector2(0.13, 0.23)},
	5: {"at": Vector3(1471, 0, 411), "label": "Plains waystation",
		"underroot_point": Vector2(-1, -1)},
}
## How long the drawn mark stays on the map (seconds, session).
const MARKER_TTL := 180.0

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

## The map marker this Chorling leaves at this stage, or {} for an
## unknown Chorling. Pure data for the map UI to draw.
static func marker_for(chorling_id: String, stage: int, now: float) -> Dictionary:
	if not ABILITIES.has(chorling_id):
		return {}
	var a: Dictionary = ABILITIES[chorling_id]
	var spot: Dictionary = MAP_MARKERS[clampi(stage, 1, 5)]
	return {"chorling": chorling_id, "name": a["name"],
		"mark": a["map_focus"], "color": a["marker_color"],
		"at": spot["at"], "label": spot["label"],
		"stage": clampi(stage, 1, 5),
		"underroot_point": spot["underroot_point"],
		"expires": now + MARKER_TTL}

## Is this session marker still worth drawing? Junk reads as no.
static func marker_active(marker: Dictionary, now: float) -> bool:
	if marker.is_empty():
		return false
	var at: Variant = marker.get("at")
	var expires: Variant = marker.get("expires")
	if not at is Vector3 or not (at as Vector3).is_finite():
		return false
	if not (expires is float or expires is int):
		return false
	return float(expires) > now and str(marker.get("label", "")) != ""

## Eight-wind compass word for a horizontal offset (north = -z).
static func compass_word(delta: Vector3) -> String:
	if Vector2(delta.x, delta.z).length() < 3.0:
		return "right here"
	var winds := ["north", "north-east", "east", "south-east",
		"south", "south-west", "west", "north-west"]
	var angle := atan2(delta.x, -delta.z)  # 0 = north, clockwise
	var idx := int(round(angle / (PI / 4.0))) % 8
	return winds[(idx + 8) % 8]

## Banner readout pairing the drawn mark with direction + distance
## from where the player stands, so the hint works even when the
## mark is edge-clamped on a chart of somewhere else.
static func compass_line(marker: Dictionary, from: Vector3) -> String:
	if marker.is_empty() or not marker.get("at") is Vector3:
		return ""
	var delta: Vector3 = (marker["at"] as Vector3) - from
	var paces := int(round(Vector2(delta.x, delta.z).length()))
	if paces < 3:
		return "The %s is right here — %s." % [marker["mark"], marker["label"]]
	return "The %s sits %s, about %d paces off — %s." % [
		marker["mark"], compass_word(delta), paces, marker["label"]]

## Ask the companion. Pure: takes the session state and the
## caller's flags (read-only, for chapter stage via the guide),
## returns {ok, hear, map, heard, remaining, state, marker} where state
## is a NEW Dictionary — the input state and flags are never
## mutated, and nothing is written to any save.
static func use(state: Dictionary, chorling_id: String, flags: Dictionary, now: float) -> Dictionary:
	if not has_ability(chorling_id):
		return {"ok": false, "hear": FALLBACK_HEAR, "map": FALLBACK_MAP,
			"heard": "", "remaining": 0.0, "state": state.duplicate(),
			"marker": {}}
	var wait := remaining(state, chorling_id, now)
	if wait > 0.0:
		var a: Dictionary = ABILITIES[chorling_id]
		return {"ok": false,
			"hear": "%s is still listening to the last thing it heard. Give it a moment." % a["name"],
			"map": "", "heard": "", "remaining": wait,
			"state": state.duplicate(), "marker": {}}
	var stage := Guide.chapter_stage(flags)
	var next_state := state.duplicate()
	next_state[chorling_id] = now + cooldown_seconds(chorling_id)
	return {"ok": true, "hear": hear_line(chorling_id, stage),
		"map": map_hint(chorling_id, stage),
		"heard": Guide.heard_hint(stage), "remaining": 0.0,
		"state": next_state, "marker": marker_for(chorling_id, stage, now)}
