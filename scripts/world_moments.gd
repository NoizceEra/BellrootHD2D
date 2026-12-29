extends RefCounted
## Local optional environmental interactions; never changes regional weather or main quest flags.
## Disputed histories are clues, not definitive cosmology.
const Weather := preload("res://scripts/weather.gd")

const TRAILS := {
	"fogwood": {
		"zone": "Fogwood", "title": "Footsteps That Return",
		"steps": [
			{"name": "The Lantern Without Ash", "at": Vector3(38, 0, -31), "item": "mist",
			 "record": "An unburned lantern bears two travelers' marks. One recalls meeting the keeper at dawn; the other says that same morning never came."},
			{"name": "The Fork of Two Names", "at": Vector3(51, 0, -37), "item": "feather",
			 "record": "A direction board bears yesterday's route under an older name. A scratched reply asks whether the road moved or only the people drawing it."},
			{"name": "The Wayfarer's Return", "at": Vector3(61, 0, -31), "item": "mist",
			 "record": "A worn bootprint points toward Chimecross on both sides of a stone. Wick insists no traveler walked both ways at once; the mist may simply hide two different feet."}
		]
	},
	"roots": {
		"zone": "Weeping Roots", "title": "The Drowned Calendar",
		"steps": [
			{"name": "The Rain-Counting Bowl", "at": Vector3(25, 0, 30), "item": "mist",
			 "record": "A stone bowl measures storms, not seasons. Its latest notch is carved beneath an apparently older wall."},
			{"name": "The Sunken Doorframe", "at": Vector3(42, 0, 37), "item": "bark",
			 "record": "A lintel submerged in rootwater is marked OPEN, though no house stands around it. Morel wonders if the doorway was carried here by a flood."},
			{"name": "The Witness Reed", "at": Vector3(54, 0, 34), "item": "mist",
			 "record": "A reed mat holds two dates written by different hands. Both describe the same spring. Neither says which came first."}
		]
	},
	"amber": {
		"zone": "Amber Fields", "title": "The Kept Seed",
		"steps": [
			{"name": "The Honeyed Seed", "at": Vector3(121, 0, 14), "item": "bark",
			 "record": "A seed sealed in amber bears the field mark of Ilex, a local naturalist. Its skin is unbroken, yet no shoot has taken hold. The mark gives no age or date."},
			{"name": "Bram's Salvage Cut", "at": Vector3(140, 0, 13), "item": "feather",
			 "record": "Bram, a salvage worker, split a fallen branch and found a matching pattern inside the resin. Bram calls it an imprint left by dead wood; Ilex sees a seed that might be waiting."},
			{"name": "The Rootlet Beneath the Resin", "at": Vector3(158, 0, 12), "item": "mist",
			 "record": "A fine rootlet bends toward a mineral seam, but stops at the amber's edge. Ilex describes dormancy. Bram points to mineral staining. Neither has shown that the seed can grow again."}
		]
	},
	"glasswater": {
		"zone": "Glasswater Shore", "title": "The Shore That Keeps Two Faces",
		"steps": [
			{"name": "The Paired Shore Marks", "at": Vector3(178, 0, -28), "item": "mist",
			 "record": "Neri, a local shore archivist, records a landing post reflected twice in the ice: one image shows a bright rope, the other a frayed cord. She cannot say which image was first."},
			{"name": "The Glazier's Sounding", "at": Vector3(206, 0, -20), "item": "feather",
			 "record": "Venn, a glazier who repairs winter panes, notes that a flawed sheet can double a single mark. Neri replies that one of the reflected ropes has a knot that does not exist on the post."},
			{"name": "The Broken Lookout", "at": Vector3(222, 0, -8), "item": "mist",
			 "record": "Two sketches of the same overlook disagree about the shoreline posts. Neri keeps both as witness accounts; Venn refuses to call glass a window into another age. Neither knows why the details differ."}
		]
	},
	"emberdeep": {
		"zone": "Emberdeep", "title": "The Furnace Ledger",
		"steps": [
			{"name": "The Cold Kiln Seal", "at": Vector3(180, 0, 13), "item": "pith",
			 "record": "A sealed kiln holds charcoal but no recent fire. Cinder, a forge mender, says the workers kept their craft alive through the drought; Ashen, a scrap reader, sees only an abandoned furnace."},
			{"name": "The Recast Tool", "at": Vector3(198, 0, 21), "item": "bark",
			 "record": "A repaired tool bears two maker's stamps, one pressed over the other. Cinder calls it a hand-me-down; Ashen says the second mark could be a salvager's inventory code."},
			{"name": "The Buried Workbench", "at": Vector3(221, 0, 13), "item": "pith",
			 "record": "Beneath ash rests a careful plan for cooling the kiln safely. Both witnesses agree that someone adapted to survive here. Neither can date the plan or prove the first maker returned."}
		]
	},
	"starfall": {
		"zone": "Starfall Heights", "title": "The Falling Measure",
		"steps": [
			{"name": "The Tilted Sky Dial", "at": Vector3(239, 0, -27), "item": "spark",
			 "record": "Lyra, a sky surveyor, notes a bright object followed a crooked path behind the ridgeline. Fen, a chart maker, says the lens may have bent its image. No fragment has been identified."},
			{"name": "The Unmatched Shadow", "at": Vector3(259, 0, -22), "item": "feather",
			 "record": "Two sketches mark different shadows beneath the same evening light. Lyra suspects an object passed overhead; Fen suspects a drifting cloud or a faulty time mark."},
			{"name": "The Quiet Crater Rim", "at": Vector3(280, 0, -10), "item": "spark",
			 "record": "A shallow basin holds ordinary stone dust but no confirmed fallen object. The expedition can preserve both survey records; neither witness has established what crossed the sky."}
		]
	},
	"silent_root": {
		"zone": "The Silent Root", "title": "The Interval Without an Echo",
		"steps": [
			{"name": "The Bell Without Tone", "at": Vector3(239, 0, 14), "item": "mist",
			 "record": "Nima, a local listening keeper, hangs a small bell at the rootline. It moves but gives no tone. Nima suspects the chamber swallows sound; Kell asks whether the clapper is worn."},
			{"name": "The Quiet Measuring Rod", "at": Vector3(259, 0, 19), "item": "bark",
			 "record": "Kell, a resonance technician, measured a tremor at the stone floor but none on the suspended rod. Nima heard a deep vibration through the roots. Their measurements cannot be directly compared."},
			{"name": "The Unanswered Chime", "at": Vector3(280, 0, 12), "item": "mist",
			 "record": "A final test leaves two records: a faint mark on Kell's instrument and silence in Nima's listening bowl. No observation proves the Bell has stopped, or explains what silence means here."}
		]
	}
}
const EVENTS := {
	"home": {
		"name": "Lantern-Mending Circle", "zone": "Chimecross", "at": Vector3(2.0, 0, 10.0),
		"item": "feather", "cost": 2, "xp": 35, "resonance": 4,
		"record": "Neighbors patch wind-torn lantern ribbons together. Different hands tie different knots, but the square grows brighter."
	},
	"cloudgrove": {
		"name": "Sky-Kite Gathering", "zone": "Cloudgrove", "at": Vector3(25, 0, -168),
		"item": "kite_silk", "cost": 2, "xp": 45, "resonance": 4,
		"record": "Windwrights share sky-kites: some with tethers to the Tree, others without. Every kite still needs someone to catch it."
	}
}

## Optional player-funded care work appears where a completed history trail began.
## Uses existing save fields and normal materials; no offline decay or daily check-in.
const FIELDWORK := {
	"fogwood": {
		"name": "Wayfarer's Lantern Care", "zone": "Fogwood", "at": Vector3(38, 0, -31),
		"item": "feather", "cost": 2, "xp": 30, "resonance": 3,
		"record": "Neighbors rehang a trail lantern without erasing either traveler's account. The road feels cared for, not explained."
	},
	"roots": {
		"name": "Witness Reed Garden", "zone": "Weeping Roots", "at": Vector3(25, 0, 30),
		"item": "bark", "cost": 2, "xp": 30, "resonance": 3,
		"record": "Local caretakers shelter the old rain marks with living reeds. The dates remain disputed, but the record will survive another storm."
	}
}

## Optional first sign of a wider marsh culture. Provenance remains uncertain.
const MARSH_RECORD := {
	"name": "The Reedmark Tally", "zone": "Reedmarsh", "at": Vector3(125, 0, -36),
	"item": "bark", "xp": 25,
	"record": "Beneath wet reeds lies a shell-shaped slate marked with flood levels and bloom cycles, but no numbered bell years. A traveling hand has added: 'Count what returns, not only what passes.' No signature survives."
}
const MARSH_RECORD_KEY := "marsh_reedmark_tally"
## A follow-up letter introduces individual turtle voices without premature character art.
const MARSH_REPLY := {
	"name": "Two Hands on One Map", "zone": "Reedmarsh", "at": Vector3(145, 0, -36),
	"item": "mist", "xp": 25,
	"record": "A folded marsh chart bears two signatures. Orra, a turtle ferry guide, maps crossings by the reeds returning after each flood. Hesh, a turtle surveyor, warns that old cycles cannot predict tomorrow's water. Their argument is practical, not a verdict on the Great Bell. Both ask travelers to check the bridge before relying on either chart."
}
const MARSH_REPLY_KEY := "marsh_two_hands_map"
## Small practical follow-up: check today's crossing instead of resolving the old argument.
const MARSH_CROSSING := {
	"name": "Check the Reedmarsh Crossing", "zone": "Reedmarsh", "at": Vector3(158, 0, -36),
	"xp": 35,
	"record": "The approach planks are sound, but the waterline is higher than the older chart predicted. Orra's reed signs mark a usable side path; Hesh's bridge measurements caution against the central span. Both observations help travelers choose a safer crossing today."
}
const MARSH_CROSSING_KEY := "marsh_crossing_checked"

## Reedmarsh chapter aftermath: small, finite repairs, no recurring attendance obligation.
const MARSH_CARE := {
	"name": "Mark the Safe Passage", "zone": "Reedmarsh", "at": Vector3(164, 0, -36),
	"materials": {"bark": 1, "mist": 1}, "stages": 3, "xp": 20, "resonance": 2,
	"record": "Orra offers reed markers while Hesh checks each plank. They disagree about the old waterline, yet everyone can see a safer approach today."
}

static func marsh_care_count(flags: Dictionary) -> int:
	return maxi(0, mini(int(MARSH_CARE.stages), int(flags.get("community_gatherings", {}).get("marsh_care", 0))))

static func marsh_care_unlocked(flags: Dictionary) -> bool:
	return crossing_checked(flags)

static func near_marsh_care(position: Vector3, flags: Dictionary, reach: float = 1.9) -> bool:
	return marsh_care_unlocked(flags) and position.distance_to(MARSH_CARE.at) <= reach

static func marsh_care_available(flags: Dictionary) -> bool:
	if not marsh_care_unlocked(flags) or marsh_care_count(flags) >= int(MARSH_CARE.stages):
		return false
	for item in MARSH_CARE.materials:
		if int(flags.get("bag", {}).get(item, 0)) < int(MARSH_CARE.materials[item]):
			return false
	return true

static func contribute_marsh_care(flags: Dictionary) -> Dictionary:
	if not marsh_care_available(flags):
		return {}
	for item in MARSH_CARE.materials:
		flags.bag[item] = int(flags.bag[item]) - int(MARSH_CARE.materials[item])
		if flags.bag[item] <= 0:
			flags.bag.erase(item)
	if not flags.has("community_gatherings"):
		flags.community_gatherings = {}
	flags.community_gatherings["marsh_care"] = marsh_care_count(flags) + 1
	return MARSH_CARE

static func marsh_record_claimed(flags: Dictionary) -> bool:
	return MARSH_RECORD_KEY in flags.get("chests", [])

static func near_marsh_record(position: Vector3, flags: Dictionary, reach: float = 1.65) -> bool:
	return not marsh_record_claimed(flags) and position.distance_to(MARSH_RECORD.at) <= reach

static func claim_marsh_record(flags: Dictionary) -> Dictionary:
	if marsh_record_claimed(flags):
		return {}
	if not flags.has("chests"):
		flags.chests = []
	flags.chests.append(MARSH_RECORD_KEY)
	return MARSH_RECORD

static func marsh_reply_claimed(flags: Dictionary) -> bool:
	return MARSH_REPLY_KEY in flags.get("chests", [])

static func near_marsh_reply(position: Vector3, flags: Dictionary, reach: float = 1.65) -> bool:
	return marsh_record_claimed(flags) and not marsh_reply_claimed(flags) and position.distance_to(MARSH_REPLY.at) <= reach

static func claim_marsh_reply(flags: Dictionary) -> Dictionary:
	if not marsh_record_claimed(flags) or marsh_reply_claimed(flags):
		return {}
	if not flags.has("chests"):
		flags.chests = []
	flags.chests.append(MARSH_REPLY_KEY)
	return MARSH_REPLY

static func crossing_checked(flags: Dictionary) -> bool:
	return MARSH_CROSSING_KEY in flags.get("chests", [])

static func near_crossing(position: Vector3, flags: Dictionary, reach: float = 1.7) -> bool:
	return marsh_reply_claimed(flags) and not crossing_checked(flags) and position.distance_to(MARSH_CROSSING.at) <= reach

static func check_crossing(flags: Dictionary) -> Dictionary:
	if not marsh_reply_claimed(flags) or crossing_checked(flags):
		return {}
	if not flags.has("chests"):
		flags.chests = []
	flags.chests.append(MARSH_CROSSING_KEY)
	return MARSH_CROSSING

## First-contact cast are neighbors, not selectable races.
static func marsh_npc_available(flags: Dictionary, npc: String) -> bool:
	match npc:
		"nima": return clue_count(flags, "silent_root") >= 1
		"kell": return clue_count(flags, "silent_root") >= 2
		"lyra": return clue_count(flags, "starfall") >= 1
		"fen": return clue_count(flags, "starfall") >= 2
		"cinder": return clue_count(flags, "emberdeep") >= 1
		"ashen": return clue_count(flags, "emberdeep") >= 2
		"neri": return clue_count(flags, "glasswater") >= 1
		"venn": return clue_count(flags, "glasswater") >= 2
		"ilex": return clue_count(flags, "amber") >= 1
		"bram": return clue_count(flags, "amber") >= 2
		"orra": return marsh_reply_claimed(flags)
		"hesh": return crossing_checked(flags)
	return true

static func marsh_npc_response(flags: Dictionary, npc: String) -> String:
	if npc == "orra" and marsh_npc_available(flags, npc):
		if marsh_care_count(flags) >= 3:
			return "The last reed marker is secure. Thanks for helping Hesh and me give this crossing a safer path."
		return "The side reeds still show our crossing. Thanks for checking it yourself." if crossing_checked(flags) else "Hesh and I disagree about the old chart. Please check the crossing before trusting either of us."
	if npc == "hesh" and marsh_npc_available(flags, npc):
		if marsh_care_count(flags) >= 3:
			return "The crossing has good marks and tested planks now. Orra's local observations remain part of the record."
		return "Orra's reeds helped today. I won't discard my measurements, and I hope she won't discard hers."
	return ""

static func clue_key(region: String, index: int) -> String:
	return "clue_%s_%d" % [region, index]

static func clue_count(flags: Dictionary, region: String) -> int:
	if not TRAILS.has(region):
		return 0
	var n := 0
	for i in TRAILS[region].steps.size():
		if clue_key(region, i) in flags.get("chests", []):
			n += 1
	return n

static func next_clue(flags: Dictionary, region: String) -> Dictionary:
	if not TRAILS.has(region):
		return {}
	var i := clue_count(flags, region)
	if i >= TRAILS[region].steps.size():
		return {}
	return TRAILS[region].steps[i]

static func near_clue(position: Vector3, flags: Dictionary, reach: float = 1.65) -> Array:
	for region in TRAILS:
		var steps: Array = TRAILS[region].steps
		# Most frames are nowhere near a trail. Reject from authored geometry
		# before scanning the growing live chests list. Preserve trail order,
		# exact reach and the existing count semantics (including sparse saves).
		for step in steps:
			if not (position.distance_to(step.at) <= reach):
				continue
			var index := clue_count(flags, region)
			if index < steps.size() and position.distance_to(steps[index].at) <= reach:
				return [region, index]
			break
	return []

static func take_clue(flags: Dictionary, region: String, index: int) -> Dictionary:
	if not TRAILS.has(region) or index != clue_count(flags, region) or index >= TRAILS[region].steps.size():
		return {}
	var step: Dictionary = TRAILS[region].steps[index]
	if not flags.has("chests"):
		flags.chests = []
	flags.chests.append(clue_key(region, index))
	return step

## Regional witnesses respond only to evidence the player has actually recovered.
## A completed trail remains a local interpretation, not definitive chronology.
static func witness_response(flags: Dictionary, npc: String) -> String:
	var region := ""
	if npc == "nima" or npc == "kell":
		var found: int = clue_count(flags, "silent_root")
		if found == 0 or (npc == "kell" and found < 2):
			return ""
		if npc == "nima":
			return "My bowl was quiet. I will not declare that the Bell itself has gone silent." if found == 3 else "The clapper moved. I felt its motion more than heard a tone."
		return "I recorded the floor tremor, not an absence of the Bell. Preserve the instrument marks." if found == 3 else "The rod recorded nothing. That is a limitation of the measurement."
	if npc == "lyra" or npc == "fen":
		var found: int = clue_count(flags, "starfall")
		if found == 0 or (npc == "fen" and found < 2):
			return ""
		if npc == "lyra":
			return "I mapped the light, not its maker. Both charts belong in the record." if found == 3 else "The path bent oddly; perhaps my angle was wrong, but I wrote it down."
		return "I have found no confirmed sky fragment. The survey matters without a conclusion." if found == 3 else "A lens, a cloud, an uncertain time mark—those remain possible."
	if npc == "cinder" or npc == "ashen":
		var found: int = clue_count(flags, "emberdeep")
		if found == 0 or (npc == "ashen" and found < 2):
			return ""
		if npc == "cinder":
			return "A careful cooling plan deserves protection, whether its maker survived or not." if found == 3 else "The sealed kiln might be evidence of workers who kept adapting. I cannot date it."
		return "We know the tool was reused; a second stamp does not name its first owner." if found == 3 else "The mark could be a salvage tally. I would not call it a maker's signature yet."
	if npc == "neri" or npc == "venn":
		var found: int = clue_count(flags, "glasswater")
		if found == 0 or (npc == "venn" and found < 2):
			return ""
		if npc == "neri":
			return "I have three incompatible sketches. None deserves to be erased." if found == 3 else "The post reflects twice. I will preserve both observations until we can compare the knot."
		return "The glass could double a post, but not explain every differing knot. I will keep checking." if found == 3 else "I have repaired enough ice panes to distrust their apparent doubles."
	if npc == "ilex" or npc == "bram":
		var found: int = clue_count(flags, "amber")
		if found == 0 or (npc == "bram" and found < 2):
			return ""
		if npc == "ilex":
			return "The rootlet might be dormant, but I have no proof." if found == 3 else "That resin sealed the seed without crushing it. I want a second record before naming it alive."
		return "Three marks still do not make a living root. Preserve the specimen before guessing its age." if found == 3 else "I have split dead branches with the same markings. There may be no seed here to wake."
	if npc == "wick":
		region = "fogwood"
	elif npc == "morel":
		region = "roots"
	else:
		return ""
	var found := clue_count(flags, region)
	if found == 0:
		return ""
	if region == "fogwood":
		if found < 3:
			return "Wick recognizes the mark you found, but asks you to look further down the old path before drawing conclusions."
		return "Wick has heard both versions of the returning footsteps. Neither account proves the road changed; both travelers deserve to be heard."
	if found < 3:
		return "Morel knows the rain-counting marks. There may be another record downstream, and the dates are not yet clear."
	return "Morel has compared the three drowned records. The dates disagree, though floods can move stones as easily as stories."

## A completed trail leaves a quiet, revisitable testimony marker.
## Re-reading a record is always free and never grants another reward.
static func near_recollection(position: Vector3, flags: Dictionary, reach: float = 1.65) -> String:
	for region in TRAILS:
		var steps: Array = TRAILS[region].steps
		if position.distance_to(steps[-1].at) <= reach and clue_count(flags, region) == steps.size():
			return region
	return ""

static func recollection(region: String, flags: Dictionary) -> Dictionary:
	if not TRAILS.has(region):
		return {}
	var steps: Array = TRAILS[region].steps
	if clue_count(flags, region) != steps.size():
		return {}
	return {"title": str(TRAILS[region].title), "record": str(steps[-1].record)}

static func near_event(position: Vector3, reach: float = 1.9) -> String:
	for id in EVENTS:
		if position.distance_to(EVENTS[id].at) <= reach:
			return id
	return ""

static func event_count(flags: Dictionary, id: String) -> int:
	return int(flags.get("community_gatherings", {}).get("village_" + id, 0))

static func event_available(flags: Dictionary, id: String) -> bool:
	return EVENTS.has(id) and int(flags.get("bag", {}).get(EVENTS[id].item, 0)) >= int(EVENTS[id].cost)

static func hold_event(flags: Dictionary, id: String) -> Dictionary:
	if not event_available(flags, id):
		return {}
	var event: Dictionary = EVENTS[id]
	var amount: int = int(event.cost)
	flags.bag[event.item] = int(flags.bag.get(event.item, 0)) - amount
	if flags.bag[event.item] <= 0:
		flags.bag.erase(event.item)
	if not flags.has("community_gatherings"):
		flags.community_gatherings = {}
	var key := "village_" + id
	flags.community_gatherings[key] = event_count(flags, id) + 1
	return event

static func fieldwork_count(flags: Dictionary, region: String) -> int:
	return int(flags.get("community_gatherings", {}).get("field_" + region, 0)) if FIELDWORK.has(region) else 0

static func fieldwork_unlocked(flags: Dictionary, region: String) -> bool:
	return FIELDWORK.has(region) and clue_count(flags, region) == TRAILS[region].steps.size()

static func near_fieldwork(position: Vector3, flags: Dictionary, reach: float = 1.9) -> String:
	for region in FIELDWORK:
		if position.distance_to(FIELDWORK[region].at) <= reach and fieldwork_unlocked(flags, region):
			return region
	return ""

static func fieldwork_available(flags: Dictionary, region: String) -> bool:
	return fieldwork_unlocked(flags, region) and int(flags.get("bag", {}).get(FIELDWORK[region].item, 0)) >= int(FIELDWORK[region].cost)

static func contribute_fieldwork(flags: Dictionary, region: String) -> Dictionary:
	if not fieldwork_available(flags, region):
		return {}
	var site: Dictionary = FIELDWORK[region]
	var amount: int = int(site.cost)
	flags.bag[site.item] = int(flags.bag.get(site.item, 0)) - amount
	if flags.bag[site.item] <= 0:
		flags.bag.erase(site.item)
	if not flags.has("community_gatherings"):
		flags.community_gatherings = {}
	var key := "field_" + region
	flags.community_gatherings[key] = fieldwork_count(flags, region) + 1
	return site

static func valid_sites() -> bool:
	# Geographic conditions are checked separately by the game's collision/walkability tests.
	for region in TRAILS:
		var expected: String = TRAILS[region].zone
		for step in TRAILS[region].steps:
			if Weather.zone_at(step.at) != expected:
				return false
	for e in EVENTS.values():
		if Weather.zone_at(e.at) != e.zone:
			return false
	for e in FIELDWORK.values():
		if Weather.zone_at(e.at) != e.zone:
			return false
	if Weather.zone_at(MARSH_RECORD.at) != MARSH_RECORD.zone or Weather.zone_at(MARSH_REPLY.at) != MARSH_REPLY.zone or Weather.zone_at(MARSH_CROSSING.at) != MARSH_CROSSING.zone or Weather.zone_at(MARSH_CARE.at) != MARSH_CARE.zone:
		return false
	return true
