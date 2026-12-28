extends RefCounted
## Journal waymarks (wave 18): the resident kindness errands --
## chain-gated asks across seven neighbour modules (count asserted
## by tools/journal_waymarks_smoke.gd; 1633 at wave 85) -- lived
## only in flags.chests string keys. The journal's Story tab
## showed Items.QUESTS alone, so an accepted errand had no
## objective line, no reminder, and no count anywhere a player
## could look. This ledger is the missing read side: it asks
## each module for its own state() verdicts and gathers them
## into journal-ready rows. Pure logic, read-only: it writes no
## flags, adds no save fields, and settles no mystery -- it only
## repeats what neighbours already asked, in their own remind
## words, so the road home stays findable.
const Hinterland := preload("res://scripts/hinterland_residents.gd")
const Lebellia := preload("res://scripts/ch3_lebellia_depth.gd")
const Rootside := preload("res://scripts/ch4_ch5_depth.gd")
const LumenBrass := preload("res://scripts/ch4_lumen_brass_depth.gd")
const AccordAnnexVault := preload("res://scripts/ch4_annex_vault_accord_depth.gd")
const OpenSky := preload("res://scripts/ch5_open_sky_neighbours.gd")
const Ring := preload("res://scripts/ring_resident_depth.gd")

## Display name from a VOICES id ("ring-orrin" -> "Orrin",
## "lebellia-ilex" -> "Ilex"). The errand dictionaries store
## voice ids, not names; the suffix is the neighbour's name in
## every family. Unknown shapes fall back to the id itself.
static func display_name(voice_id: String) -> String:
	var suffix := voice_id.get_slice("-", voice_id.get_slice_count("-") - 1)
	if suffix == "":
		return voice_id
	return suffix.capitalize()

## A normalised, read-only view of the two flag arrays every
## module's state() consults. Malformed or missing arrays (old
## or hand-edited saves) read as empty instead of crashing.
static func _view(flags: Dictionary) -> Dictionary:
	var chests: Variant = flags.get("chests", [])
	var testimonies: Variant = flags.get("testimonies", [])
	return {
		"chests": chests if chests is Array else [],
		"testimonies": testimonies if testimonies is Array else [],
	}

static func _row(family: String, label: String, quest_id: String,
		quest: Dictionary, state: String) -> Dictionary:
	var giver := display_name(str(quest.get("giver", "")))
	var target := display_name(str(quest.get("target", "")))
	var remind := str(quest.get("remind", quest.get("ask", "")))
	var next_step := remind
	if state == "ready":
		next_step = "Return to %s -- they will want to hear how it went, and the kettle is probably already on." % giver
	elif state == "offer":
		next_step = "%s has something to ask, whenever your road passes their door." % giver
	return {
		"family": family, "label": label, "id": quest_id,
		"name": str(quest.get("name", quest.get("title", quest_id))),
		"giver": giver, "target": target, "state": state,
		"remind": remind, "next_step": next_step,
	}

## Every resident errand in the game, one row each, in family
## order. States are the modules' own words: locked / offer /
## seeking / ready / complete.
static func entries(flags: Dictionary) -> Array:
	var view := _view(flags)
	var rows: Array = []
	# Inner Roads hinterland: keyed by resident, thirty-one rounds.
	# Row ids carry the round ("_ask1".."_ask31") so all 279 rows
	# are unique, like every other family; save keys are untouched.
	for id in Hinterland.RESIDENTS:
		var resident: Dictionary = Hinterland.RESIDENTS[id]
		var first := {
			"name": resident.title, "giver": resident.name,
			"target": _hinterland_target(resident.target),
			"remind": resident.ask,
		}
		rows.append(_hinterland_row(id + "_ask1", first, Hinterland.state(view, id)))
	for id in Hinterland.SECOND:
		rows.append(_hinterland_row(id + "_ask2", _hinterland_quest(id, Hinterland.SECOND[id]),
			Hinterland.second_state(view, id)))
	for id in Hinterland.THIRD:
		rows.append(_hinterland_row(id + "_ask3", _hinterland_quest(id, Hinterland.THIRD[id]),
			Hinterland.third_state(view, id)))
	for id in Hinterland.FOURTH:
		rows.append(_hinterland_row(id + "_ask4", _hinterland_quest(id, Hinterland.FOURTH[id]),
			Hinterland.fourth_state(view, id)))
	for id in Hinterland.FIFTH:
		rows.append(_hinterland_row(id + "_ask5", _hinterland_quest(id, Hinterland.FIFTH[id]),
			Hinterland.fifth_state(view, id)))
	for id in Hinterland.SIXTH:
		rows.append(_hinterland_row(id + "_ask6", _hinterland_quest(id, Hinterland.SIXTH[id]),
			Hinterland.sixth_state(view, id)))
	for id in Hinterland.SEVENTH:
		rows.append(_hinterland_row(id + "_ask7", _hinterland_quest(id, Hinterland.SEVENTH[id]),
			Hinterland.seventh_state(view, id)))
	for id in Hinterland.EIGHTH:
		rows.append(_hinterland_row(id + "_ask8", _hinterland_quest(id, Hinterland.EIGHTH[id]),
			Hinterland.eighth_state(view, id)))
	for id in Hinterland.NINTH:
		rows.append(_hinterland_row(id + "_ask9", _hinterland_quest(id, Hinterland.NINTH[id]),
			Hinterland.ninth_state(view, id)))
	for id in Hinterland.TENTH:
		rows.append(_hinterland_row(id + "_ask10", _hinterland_quest(id, Hinterland.TENTH[id]),
			Hinterland.tenth_state(view, id)))
	for id in Hinterland.ELEVENTH:
		rows.append(_hinterland_row(id + "_ask11", _hinterland_quest(id, Hinterland.ELEVENTH[id]),
			Hinterland.eleventh_state(view, id)))
	for id in Hinterland.TWELFTH:
		rows.append(_hinterland_row(id + "_ask12", _hinterland_quest(id, Hinterland.TWELFTH[id]),
			Hinterland.twelfth_state(view, id)))
	for id in Hinterland.THIRTEENTH:
		rows.append(_hinterland_row(id + "_ask13", _hinterland_quest(id, Hinterland.THIRTEENTH[id]),
			Hinterland.thirteenth_state(view, id)))
	for id in Hinterland.FOURTEENTH:
		rows.append(_hinterland_row(id + "_ask14", _hinterland_quest(id, Hinterland.FOURTEENTH[id]),
			Hinterland.fourteenth_state(view, id)))
	for id in Hinterland.FIFTEENTH:
		rows.append(_hinterland_row(id + "_ask15", _hinterland_quest(id, Hinterland.FIFTEENTH[id]),
			Hinterland.fifteenth_state(view, id)))
	for id in Hinterland.SIXTEENTH:
		rows.append(_hinterland_row(id + "_ask16", _hinterland_quest(id, Hinterland.SIXTEENTH[id]),
			Hinterland.sixteenth_state(view, id)))
	for id in Hinterland.SEVENTEENTH:
		rows.append(_hinterland_row(id + "_ask17", _hinterland_quest(id, Hinterland.SEVENTEENTH[id]),
			Hinterland.seventeenth_state(view, id)))
	for id in Hinterland.EIGHTEENTH:
		rows.append(_hinterland_row(id + "_ask18", _hinterland_quest(id, Hinterland.EIGHTEENTH[id]),
			Hinterland.eighteenth_state(view, id)))
	for id in Hinterland.NINETEENTH:
		rows.append(_hinterland_row(id + "_ask19", _hinterland_quest(id, Hinterland.NINETEENTH[id]),
			Hinterland.nineteenth_state(view, id)))
	for id in Hinterland.TWENTIETH:
		rows.append(_hinterland_row(id + "_ask20", _hinterland_quest(id, Hinterland.TWENTIETH[id]),
			Hinterland.twentieth_state(view, id)))
	for id in Hinterland.TWENTY_FIRST:
		rows.append(_hinterland_row(id + "_ask21", _hinterland_quest(id, Hinterland.TWENTY_FIRST[id]),
			Hinterland.twenty_first_state(view, id)))
	for id in Hinterland.TWENTY_SECOND:
		rows.append(_hinterland_row(id + "_ask22", _hinterland_quest(id, Hinterland.TWENTY_SECOND[id]),
			Hinterland.twenty_second_state(view, id)))
	for id in Hinterland.TWENTY_THIRD:
		rows.append(_hinterland_row(id + "_ask23", _hinterland_quest(id, Hinterland.TWENTY_THIRD[id]),
			Hinterland.twenty_third_state(view, id)))
	for id in Hinterland.TWENTY_FOURTH:
		rows.append(_hinterland_row(id + "_ask24", _hinterland_quest(id, Hinterland.TWENTY_FOURTH[id]),
			Hinterland.twenty_fourth_state(view, id)))
	for id in Hinterland.TWENTY_FIFTH:
		rows.append(_hinterland_row(id + "_ask25", _hinterland_quest(id, Hinterland.TWENTY_FIFTH[id]),
			Hinterland.twenty_fifth_state(view, id)))
	for id in Hinterland.TWENTY_SIXTH:
		rows.append(_hinterland_row(id + "_ask26", _hinterland_quest(id, Hinterland.TWENTY_SIXTH[id]),
			Hinterland.twenty_sixth_state(view, id)))
	for id in Hinterland.TWENTY_SEVENTH:
		rows.append(_hinterland_row(id + "_ask27", _hinterland_quest(id, Hinterland.TWENTY_SEVENTH[id]),
			Hinterland.twenty_seventh_state(view, id)))
	for id in Hinterland.TWENTY_EIGHTH:
		rows.append(_hinterland_row(id + "_ask28", _hinterland_quest(id, Hinterland.TWENTY_EIGHTH[id]),
			Hinterland.twenty_eighth_state(view, id)))
	for id in Hinterland.TWENTY_NINTH:
		rows.append(_hinterland_row(id + "_ask29", _hinterland_quest(id, Hinterland.TWENTY_NINTH[id]),
			Hinterland.twenty_ninth_state(view, id)))
	for id in Hinterland.THIRTIETH:
		rows.append(_hinterland_row(id + "_ask30", _hinterland_quest(id, Hinterland.THIRTIETH[id]),
			Hinterland.thirtieth_state(view, id)))
	for id in Hinterland.THIRTY_FIRST:
		rows.append(_hinterland_row(id + "_ask31", _hinterland_quest(id, Hinterland.THIRTY_FIRST[id]),
			Hinterland.thirty_first_state(view, id)))
	# Single-dictionary families (chain-gated inside QUESTS).
	_append_family(rows, view, "lebellia", "Lebellia ward neighbours",
		Lebellia.QUESTS, Lebellia.state)
	_append_family(rows, view, "rootside", "Rootside Refuge neighbours",
		Rootside.QUESTS, Rootside.state)
	_append_family(rows, view, "lumen_brass", "Lumenwater & Brass Archive neighbours",
		LumenBrass.QUESTS, LumenBrass.state)
	_append_family(rows, view, "accord_annex_vault", "Accord, Annex & Vault neighbours",
		AccordAnnexVault.QUESTS, AccordAnnexVault.state)
	# Multi-dictionary families (one dictionary per round).
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.QUESTS, OpenSky.state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SECOND_QUESTS, OpenSky.second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRD_QUESTS, OpenSky.third_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FOURTH_QUESTS, OpenSky.fourth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTH_QUESTS, OpenSky.fifth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTH_QUESTS, OpenSky.sixth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SEVENTH_QUESTS, OpenSky.seventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.EIGHTH_QUESTS, OpenSky.eighth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.NINTH_QUESTS, OpenSky.ninth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TENTH_QUESTS, OpenSky.tenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.ELEVENTH_QUESTS, OpenSky.eleventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWELFTH_QUESTS, OpenSky.twelfth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTEENTH_QUESTS, OpenSky.thirteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FOURTEENTH_QUESTS, OpenSky.fourteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTEENTH_QUESTS, OpenSky.fifteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTEENTH_QUESTS, OpenSky.sixteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SEVENTEENTH_QUESTS, OpenSky.seventeenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.EIGHTEENTH_QUESTS, OpenSky.eighteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.NINETEENTH_QUESTS, OpenSky.nineteenth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTIETH_QUESTS, OpenSky.twentieth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_FIRST_QUESTS, OpenSky.twenty_first_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_SECOND_QUESTS, OpenSky.twenty_second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_THIRD_QUESTS, OpenSky.twenty_third_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_FOURTH_QUESTS, OpenSky.twenty_fourth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_FIFTH_QUESTS, OpenSky.twenty_fifth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_SIXTH_QUESTS, OpenSky.twenty_sixth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_SEVENTH_QUESTS, OpenSky.twenty_seventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_EIGHTH_QUESTS, OpenSky.twenty_eighth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.TWENTY_NINTH_QUESTS, OpenSky.twenty_ninth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTIETH_QUESTS, OpenSky.thirtieth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_FIRST_QUESTS, OpenSky.thirty_first_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_SECOND_QUESTS, OpenSky.thirty_second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_THIRD_QUESTS, OpenSky.thirty_third_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_FOURTH_QUESTS, OpenSky.thirty_fourth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_FIFTH_QUESTS, OpenSky.thirty_fifth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_SIXTH_QUESTS, OpenSky.thirty_sixth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_SEVENTH_QUESTS, OpenSky.thirty_seventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_EIGHTH_QUESTS, OpenSky.thirty_eighth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.THIRTY_NINTH_QUESTS, OpenSky.thirty_ninth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTIETH_QUESTS, OpenSky.fortieth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_FIRST_QUESTS, OpenSky.forty_first_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_SECOND_QUESTS, OpenSky.forty_second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_THIRD_QUESTS, OpenSky.forty_third_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_FOURTH_QUESTS, OpenSky.forty_fourth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_FIFTH_QUESTS, OpenSky.forty_fifth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_SIXTH_QUESTS, OpenSky.forty_sixth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_SEVENTH_QUESTS, OpenSky.forty_seventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_EIGHTH_QUESTS, OpenSky.forty_eighth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FORTY_NINTH_QUESTS, OpenSky.forty_ninth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTIETH_QUESTS, OpenSky.fiftieth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_FIRST_QUESTS, OpenSky.fifty_first_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_SECOND_QUESTS, OpenSky.fifty_second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_THIRD_QUESTS, OpenSky.fifty_third_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_FOURTH_QUESTS, OpenSky.fifty_fourth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_FIFTH_QUESTS, OpenSky.fifty_fifth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_SIXTH_QUESTS, OpenSky.fifty_sixth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_SEVENTH_QUESTS, OpenSky.fifty_seventh_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_EIGHTH_QUESTS, OpenSky.fifty_eighth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.FIFTY_NINTH_QUESTS, OpenSky.fifty_ninth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTIETH_QUESTS, OpenSky.sixtieth_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTY_FIRST_QUESTS, OpenSky.sixty_first_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTY_SECOND_QUESTS, OpenSky.sixty_second_state)
	_append_family(rows, view, "open_sky", "Open-sky neighbours",
		OpenSky.SIXTY_THIRD_QUESTS, OpenSky.sixty_third_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.QUESTS, Ring.state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.SECOND_QUESTS, Ring.second_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.THIRD_QUESTS, Ring.third_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.FOURTH_QUESTS, Ring.fourth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.FIFTH_QUESTS, Ring.fifth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.SIXTH_QUESTS, Ring.sixth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.SEVENTH_QUESTS, Ring.seventh_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.EIGHTH_QUESTS, Ring.eighth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.NINTH_QUESTS, Ring.ninth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.TENTH_QUESTS, Ring.tenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.ELEVENTH_QUESTS, Ring.eleventh_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.TWELFTH_QUESTS, Ring.twelfth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.THIRTEENTH_QUESTS, Ring.thirteenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.FOURTEENTH_QUESTS, Ring.fourteenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.FIFTEENTH_QUESTS, Ring.fifteenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.SIXTEENTH_QUESTS, Ring.sixteenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.SEVENTEENTH_QUESTS, Ring.seventeenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.EIGHTEENTH_QUESTS, Ring.eighteenth_state)
	_append_family(rows, view, "ring", "Crownland ring neighbours",
		Ring.NINETEENTH_QUESTS, Ring.nineteenth_state)
	return rows

## First-round hinterland asks send you to a place to read its
## record; later rounds send you to a neighbour. Both read well.
static func _hinterland_target(target: String) -> String:
	if Hinterland.RESIDENTS.has(target):
		return str(Hinterland.RESIDENTS[target].name)
	return target.replace("_", " ").capitalize()

static func _hinterland_quest(id: String, quest: Dictionary) -> Dictionary:
	return {
		"name": quest.title, "giver": Hinterland.RESIDENTS[id].name,
		"target": _hinterland_target(quest.target),
		"remind": quest.remind,
	}

static func _hinterland_row(id: String, quest: Dictionary, state: String) -> Dictionary:
	var row := _row("hinterland", "Inner Roads neighbours", id, quest, state)
	# Hinterland names are already display names, not voice ids.
	row.giver = str(quest.giver)
	row.target = str(quest.target)
	if state == "ready":
		row.next_step = "Return to %s -- they will want to hear how it went, and the kettle is probably already on." % row.giver
	elif state == "offer":
		row.next_step = "%s has something to ask, whenever your road passes their door." % row.giver
	return row

static func _append_family(rows: Array, view: Dictionary, family: String,
		label: String, quests: Dictionary, state_fn: Callable) -> void:
	for quest_id in quests:
		rows.append(_row(family, label, quest_id, quests[quest_id],
			str(state_fn.call(view, quest_id))))

## Errands in hand: ready to report back first, then still
## seeking. This is the journal's objective list.
static func active(flags: Dictionary) -> Array:
	var ready: Array = []
	var seeking: Array = []
	for row in entries(flags):
		if row.state == "ready":
			ready.append(row)
		elif row.state == "seeking":
			seeking.append(row)
	ready.append_array(seeking)
	return ready

## Neighbours whose next ask is open but not yet taken. Named
## gently in the journal so a finished kindness points at the
## next door; locked errands stay unlisted and unspoiled.
static func offers(flags: Dictionary) -> Array:
	var open: Array = []
	for row in entries(flags):
		if row.state == "offer":
			open.append(row)
	return open

## Per-family tallies for the journal ledger lines.
static func family_rows(flags: Dictionary) -> Array:
	var order: Array = []
	var by_family := {}
	for row in entries(flags):
		if not by_family.has(row.family):
			by_family[row.family] = {
				"family": row.family, "label": row.label, "total": 0,
				"complete": 0, "seeking": 0, "ready": 0, "offer": 0,
			}
			order.append(row.family)
		var tally: Dictionary = by_family[row.family]
		tally.total += 1
		if tally.has(row.state):
			tally[row.state] += 1
	var rows: Array = []
	for family in order:
		rows.append(by_family[family])
	return rows

## Whole-ledger totals plus one warm headline for the journal.
static func summary(flags: Dictionary) -> Dictionary:
	var totals := {"total": 0, "complete": 0, "seeking": 0, "ready": 0, "offer": 0}
	for row in entries(flags):
		totals.total += 1
		if totals.has(row.state):
			totals[row.state] += 1
	var headline := "No kindness errands yet. Listen to a neighbour's story first; asks follow listening, the way lamplight follows dusk."
	if totals.complete == totals.total and totals.total > 0:
		headline = "Every neighbour's ask carried home. The whole road is lit behind you, and somebody has left a lantern on ahead, just in case."
	elif totals.ready > 0:
		headline = "%d errand(s) ready to report back -- somebody is keeping a kettle warm for the news." % totals.ready
	elif totals.seeking > 0:
		headline = "%d kindness(es) in your pocket, on their way to the right doors." % totals.seeking
	elif totals.offer > 0:
		headline = "A neighbour has something to ask, whenever your road passes their door."
	elif totals.complete > 0:
		headline = "%d kindness(es) carried home so far. The road remembers, kindly." % totals.complete
	totals.headline = headline
	return totals
