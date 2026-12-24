extends RefCounted
## Side quest "The Nine Days" (Lebellia; writing approved by the owner 2026-12-23). Steward
## Talla's petition tells of a caravan stuck nine days at a closed gate. The
## hero may find what the tunnels and the road-keepers wrote down about it.
## Always optional: it gates nothing and pays no coin. It pays off in the
## council's road record (if finished before the hearing), on the Northwatch
## board and in the epilogue. State only in flags.chests.
const Petition := preload("res://scripts/lebellia_petition.gd")
const ASKED := "lebellia_side_nine_days_asked"
const WAYBILL := "lebellia_side_nine_days_waybill"
const GATELOG := "lebellia_side_nine_days_gatelog"
const DONE := "lebellia_side_nine_days_done"
## Each spot stands clear of the main-quest prompt it neighbours.
const TALLA_AT := Vector3(427, 0, -29.5)
const WAYBILL_AT := Vector3(407, 0, 40)
const GATELOG_AT := Vector3(384.5, 0, -52)
const RADIUS := 1.4

const TITLE := "The Nine Days"
const ASK_LINE := "Talla does not look up from the box. \"I have told that story forty-two times,\" she says, \"and I only know the Lebellia end of it. The tunnels carried their waybill. The road-keepers wrote a gate log. I never asked for either.\" She squares a blank page. \"I was afraid it would turn out to be somebody's fault. Would you look?\""
const WAYBILL_LINE := "Wicket's oldest tray, bottom of the stack. A caravan waybill in turtle handwriting, the date in Willowmere's count: \"Medicine for one mother, to travel with all care.\" Under it, in another hand: \"Gate shut. Carried it round by the post tunnel instead. Narrow. Took turns.\" Wicket reads it twice. \"We never filed that,\" she says. \"Nobody asked the night run to be a road.\""
const GATELOG_LINE := "Pell turns the old gate log back, page by page. Nine entries, one a day, in Lebellia's count. \"Gate closed. Travellers waiting. Took them soup.\" On the sixth: \"Lent the small lantern.\" On the ninth: \"Heard a baby. Opened early and wrote it down as late.\" Pell is quiet for a while. \"That's my grandmother's hand,\" she says."
const DONE_LINE := "Talla reads the waybill, then the log, then both again, matching them line by line across two calendars with one finger. \"Nine of hers. Eight of theirs,\" she says at last. \"The medicine arrived. People took them soup.\" She does not withdraw the petition. She adds one page to it, in small exact letters: \"Also: somebody came round by the narrow way.\""

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func done(flags: Dictionary) -> bool:
	return DONE in _chests(flags)

## "" hidden, then ask, waybill, gatelog, report, done.
static func stage(flags: Dictionary) -> String:
	var chests := _chests(flags)
	if not Petition.HEARD in chests:
		return ""
	if DONE in chests:
		return "done"
	if not ASKED in chests:
		return "ask"
	if not WAYBILL in chests:
		return "waybill"
	if not GATELOG in chests:
		return "gatelog"
	return "report"

## Journal line for the Side Quests section, "" when there is nothing to show.
static func journal_line(flags: Dictionary) -> String:
	match stage(flags):
		"ask":
			return "Steward Talla has a favour to ask beside the petition desk."
		"waybill":
			return "Look for the caravan's waybill near the post-tunnel hatch."
		"gatelog":
			return "Ask after the old gate log at the Northwatch lower-road gate."
		"report":
			return "Take both records back to Steward Talla."
		"done":
			return "Finished. Both counts of the nine days are on file."
	return ""

static func _spot(flags: Dictionary) -> Array:
	match stage(flags):
		"ask":
			return [TALLA_AT, ASKED, ASK_LINE, "Steward Talla", "[E]  Side quest: The Nine Days"]
		"waybill":
			return [WAYBILL_AT, WAYBILL, WAYBILL_LINE, "An Old Waybill", "[E]  The bottom tray"]
		"gatelog":
			return [GATELOG_AT, GATELOG, GATELOG_LINE, "The Gate Log", "[E]  The old gate log"]
		"report":
			return [TALLA_AT, DONE, DONE_LINE, "Steward Talla", "[E]  Show Talla both records"]
	return []

static func _ready_spot(game: Node) -> Array:
	var spot := _spot(game.flags)
	if spot.is_empty() or not is_instance_valid(game.player) or game.player.global_position.distance_to(spot[0]) > RADIUS:
		return []
	return spot

static func prompt(game: Node) -> String:
	var spot := _ready_spot(game)
	return "" if spot.is_empty() else str(spot[4])

static func interact(game: Node) -> bool:
	var spot := _ready_spot(game)
	if spot.is_empty():
		return false
	game.flags.chests.append(spot[1])
	if not game.save_game():
		game.flags.chests.erase(spot[1])
		game._deny("That could not be saved. Please try again.")
		return true
	game.sfx.play("quest")
	game.hud.show_dialog(spot[3], spot[2])
	return true
