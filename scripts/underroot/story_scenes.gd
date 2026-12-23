extends RefCounted
## The Chapter IV scenes live inside the Underroot regions (owner round 21).
## A journal marker for one of them points at the next step on the way there.
const Routes := preload("res://scripts/underroot/routes.gd")
const Guidance := preload("res://scripts/underroot/campaign_guidance.gd")
const City := preload("res://scripts/lebellia.gd")

## [] means "not reachable yet": the caller falls through to the charter goal.
static func routed(game: Node, objective: Array) -> Array:
	var target := Routes.at(objective[2])
	if target == "" or not Routes.enabled():
		return objective
	if not game.underroot_route_allowed():
		return []
	var pos: Vector3 = game.player.global_position
	var here := Routes.at(pos)
	if here == target:
		return objective
	var out := objective.duplicate()
	out[1] = "%s (Underroot: %s.)" % [objective[1], Routes.NAMES[target]]
	if here == "":
		out[2] = Guidance.npc_at("watch") if City.holds(pos) else City.GATE
		return out
	var next := Routes.hop(here, target, game.unaa_awake(), game.vault_ready())
	for side in Routes.LINKS[here]:
		if Routes.LINKS[here][side] == next:
			out[2] = Routes.port(here, side)
	return out

## The scenes are asked before the region's own talk and travel, which would
## otherwise swallow the key press.
const SCENES := [
	preload("res://scripts/rootside_marl_records.gd"), preload("res://scripts/underroot_hushbell.gd"),
	preload("res://scripts/underroot_two_schools.gd"), preload("res://scripts/underroot_chalk_hand.gd"),
	preload("res://scripts/underroot_survey_note.gd"), preload("res://scripts/underroot_lantern_vault.gd"),
	preload("res://scripts/underroot_hob_wickerby.gd"), preload("res://scripts/underroot_unaa_wakes.gd"),
	preload("res://scripts/underroot_lift_up.gd"),
]

static func prompt(game: Node) -> String:
	for scene in SCENES:
		var line: String = scene.prompt(game)
		if line != "":
			return line
	return ""

static func interact(game: Node) -> bool:
	for scene in SCENES:
		if scene.interact(game):
			return true
	return false

## A companion waiting in the refuge must not be hidden by the refuge's prompts.
static func ally_near(game: Node) -> bool:
	for a in game.allies:
		if a.global_position.distance_to(game.player.global_position) < 1.8 and game.companion_available(a) \
				and (not a.recruited or game.player.global_position.distance_to(a.home) <= 2.0):
			return true
	return false
