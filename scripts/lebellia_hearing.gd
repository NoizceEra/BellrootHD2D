extends RefCounted
## Chapter III council hearing (story bible III-05, backlog #28): the
## hero's reopened crossings are the evidence, Warden Bellin decides,
## and the charter stays open — roads can stay open without everyone
## agreeing. The hero may speak for one calendar or for many; the
## decision is the same either way and only a cosmetic echo differs
## (bible: "the hearing changes only a cosmetic echo"). Gated on having
## witnessed Talla's petition (#27). Evidence lines name only what this
## save actually did. No reward, no objective, ends on a light; the
## Northwatch lower-road opening scene is backlog #32, not claimed here.
## State only in flags.chests. Charter kit props (#83) placed in
## lebellia_charter_props.gd; these spots flank the placed lectern.
const PETITION := "lebellia_talla_petition_heard"
const SPOKE_ONE := "lebellia_hearing_spoke_one"
const SPOKE_MANY := "lebellia_hearing_spoke_many"
## Two lecterns south of Steward Talla's council spot (420,0,-33),
## clear of her talk prompt and of the petition desk (424.5,0,-29.5).
const ONE_AT := Vector3(423, 0, -26)
const MANY_AT := Vector3(417, 0, -26)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: the hearing being called to order is a moment.
static var _called := false

const OPEN_LINE := "The council benches are fuller than the hour deserves, and Warden Bellin rings the little lectern bell once — not for silence, exactly; for attention, which is a different and kinder thing. \"Steward Talla's petition is heard,\" Bellin says. \"One calendar for every branch, so that when we tell each other a road is open, we are counting the same days. It is a good argument. It deserves a good answer, not a loud one.\" Bellin looks down the benches to you. \"Bellkeeper. You have walked the roads this charter argues about. The council will hear what the roads themselves have to say — and then you may speak for one calendar, or for many, as your conscience keeps its count.\" Before you answer, a Chorling slips in through the high window, settles on the petition bench, and hums — one low, steady note. The room quiets around it the way water quiets around a stone. In the hush, the shy petitioner at the back, who has not spoken all morning, finally says her piece, and the council hears her in full."
const DECISION := "Bellin rings the lectern bell once more, and the benches settle the way a pond settles. \"The charter stays open,\" Bellin says. \"Not because the petition was wrong — the caravan at the closed gate is entered in the record, and this council will answer for it in road-keeping, where it belongs. But the evidence walks in both directions: roads reopened by people who did not share a calendar, and kept open by people who still do not. Cooperation is a promise, not a rule. We will keep the promise the slow way.\" Talla closes her petition book with great care, like something sleeping. \"The slow way,\" she says, \"had better include better gate notices.\" \"It will,\" says Bellin. \"You may write them.\" And somebody — nobody later agrees who — lights the hearing-room lanterns early, so the record can be read by anyone who comes in out of the dusk."
const ECHO_ONE := "On the one-calendar board by the council door, a clerk has moved a single peg to a new row — not a ruling, just a record that somebody spoke for counting together, and was heard in full. The hearing lanterns burn early for whoever comes in out of the dusk."
const ECHO_MANY := "On the public notice board by the council door, a clerk has pinned the hearing record beside three different calendars, all of them current, none of them underlined. The hearing lanterns burn early for whoever comes in out of the dusk."

static func spoke(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if SPOKE_ONE in chests:
		return "one"
	if SPOKE_MANY in chests:
		return "many"
	return ""

static func available(flags: Dictionary) -> bool:
	return PETITION in flags.get("chests", [])

static func objective(_flags: Dictionary) -> Array:
	return []

## What this save actually did, in the roads' own testimony. Honest
## when empty: the hearing still hears the hero, it just weighs less.
static func evidence(flags: Dictionary) -> Array:
	var chests: Array = flags.get("chests", [])
	var lines: Array = []
	if flags.get("chorus", false):
		lines.append("four local bells in chorus over Chimecross, rung by neighbours who keep frog time")
	if "willowmere_kettle_wait" in chests:
		lines.append("a ferry landing in Willowmere that reopens at kettle speed, by turtle count")
	if "cloudgrove_stuck_skyway" in chests:
		lines.append("a stuck skyway in Cloudgrove, freed by two crews who blamed each other's knots")
	if str(flags.get("sky", "")) in ["tie", "free"]:
		lines.append("a skyway decision the whole grove now lives under, lantern hung by the side that lost the vote")
	var witnesses := 0
	for key in ["witness_amber_fields_spoken", "witness_glasswater_spoken", "witness_emberdeep_spoken", "witness_starfall_spoken", "witness_silent_root_spoken"]:
		if key in chests:
			witnesses += 1
	if "lebellia_side_nine_days_done" in chests:
		lines.append("nine days at a shut gate, read at last in both counts, and a narrow way somebody took round")
	if witnesses > 0:
		lines.append("%d witness region%s where two honest records were kept side by side, neither underlined" % [witnesses, "" if witnesses == 1 else "s"])
	return lines

static func evidence_line(flags: Dictionary) -> String:
	var lines := evidence(flags)
	if lines.is_empty():
		return "Bellin waits, and the benches wait, and the record shows a Bellkeeper who came to listen before walking the roads in question. \"Then the council hears that too,\" Bellin says gently. \"Listening first is also evidence, of a kind.\""
	return "Bellin reads the road record aloud, slowly, the way you read names you intend to remember: " + "; ".join(lines) + ". \"Roads,\" Bellin says, \"reopened and kept by people counting different days. That is the evidence. Now — speak as your conscience keeps its count.\""

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	var side := spoke(game.flags)
	if side == "":
		if _near(game, ONE_AT, RADIUS):
			return "[E]  Speak for one calendar" if _called else "[E]  The council hearing"
		if _near(game, MANY_AT, RADIUS):
			return "[E]  Speak for many calendars" if _called else "[E]  The council hearing"
	elif _near(game, ONE_AT if side == "one" else MANY_AT, AGAIN_RADIUS):
		return "[E]  The hearing record"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	var side := spoke(game.flags)
	if side == "":
		var at_one := _near(game, ONE_AT, RADIUS)
		if not at_one and not _near(game, MANY_AT, RADIUS):
			return false
		var chain: GDScript = load("res://scripts/story_chain.gd")
		if not chain.city_ready(game.flags, "hearing"):
			game.hud.show_dialog("Warden Bellin", chain.city_wait(game.flags))
			return true
		if not _called:
			_called = true
			game.hud.show_dialog("Warden Bellin", OPEN_LINE + " " + evidence_line(game.flags))
			return true
		var key := SPOKE_ONE if at_one else SPOKE_MANY
		game.flags.chests.append(key)
		if game.save_game():
			_called = false
			game.sfx.play("quest")
			game.hud.show_dialog("Warden Bellin", DECISION)
		else:
			game.flags.chests.erase(key)
			game._deny("The hearing record could not be saved. Please try again.")
		return true
	if _near(game, ONE_AT if side == "one" else MANY_AT, AGAIN_RADIUS):
		game.hud.show_dialog("The Hearing Record", ECHO_ONE if side == "one" else ECHO_MANY)
		return true
	return false
