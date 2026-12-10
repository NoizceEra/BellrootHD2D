extends RefCounted
## M24 first-game climax foundation. Everything here is derived from existing solo save state.
## It acknowledges local resolutions without choosing a cosmic answer or final ending.

const WorldMoments := preload("res://scripts/world_moments.gd")

const TITLE := "The Unfinished Chord"
const SUMMARY := "Chimecross's four local bells ring together. That settles a wound at home, not what cracked the greater song."
const OPEN_HOOK := "One note in the restored chorus matches no local bell in the journal. Its source, age and meaning remain unknown."

static func available(flags: Dictionary) -> bool:
	return bool(flags.get("chorus", false))

static func regional_total() -> int:
	return WorldMoments.TRAILS.size()

static func regional_count(flags: Dictionary) -> int:
	var completed := 0
	for id in WorldMoments.TRAILS:
		if WorldMoments.clue_count(flags, id) == WorldMoments.TRAILS[id].steps.size():
			completed += 1
	return completed

## Cloudgrove's decision is a local callback, not evidence for one universal order.
static func cloudgrove_callback(flags: Dictionary) -> String:
	match str(flags.get("sky", "")):
		"tie":
			return "Cloudgrove chose to re-tie its branch. The journal keeps that as Cloudgrove's choice, not a rule for every branch."
		"free":
			return "Cloudgrove chose to remain free. The journal keeps that as Cloudgrove's choice, not an answer for every branch."
	return ""

## Compact, non-spoiler tracking for the HUD and Story page.
static func quest_info(flags: Dictionary) -> Dictionary:
	if not available(flags):
		return {}
	var objective := "Explore freely\nOptional field accounts  %d/%d" % [regional_count(flags), regional_total()]
	if cloudgrove_callback(flags) != "":
		objective += "\nA distant choice is recorded in the Journal"
	return {"title": "Chimecross Rings Again", "objective": objective}

## Optional journal copy. The open hook appears only after Cloudgrove has made its own choice.
static func journal_entry(flags: Dictionary) -> Dictionary:
	if not available(flags):
		return {}
	return {
		"title": TITLE,
		"summary": SUMMARY,
		"progress": "Regional accounts reviewed  %d/%d" % [regional_count(flags), regional_total()],
		"callback": cloudgrove_callback(flags),
		"hook": OPEN_HOOK if cloudgrove_callback(flags) != "" else ""
	}
