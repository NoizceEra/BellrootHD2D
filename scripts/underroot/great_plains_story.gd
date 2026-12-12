extends RefCounted
## Static story contract for the first Great Plains encounter beyond Underroot.

const Act = preload("res://scripts/underroot/next_act.gd")
const U = preload("res://scripts/underroot/unaa.gd")

const KEY := "underroot_plains"
const ID := "great_plains_frontier"
const NAME := "Great Plains — Outer Watch"
const CENTER := Vector3(1300, 0, 400)
const ARRIVAL := CENTER + Vector3(-39, 0, 0)
const VAULT_EXIT := Vector3(1166, 0, 400)
const SITES := {
	"fox_scout": Vector3(-14, 0, 6),
	"owl_liaison": Vector3(0, 0, -8),
	"automaton_watch": Vector3(14, 0, 6),
	"fox_keeper": Vector3(28, 0, -6),
}
const ORDER := ["fox_scout", "owl_liaison", "automaton_watch", "fox_keeper"]
const RADIUS := 46.0
const SITE_RADIUS := 1.8

static func enabled(args:Array=OS.get_cmdline_user_args())->bool:
	return not OS.has_feature("web") and ["--qa-underroot-charter","--qa-underroot-routes","--qa-great-plains"].all(func(v):return v in args)

static func eligible(flags:Dictionary)->bool:
	return preload("res://scripts/underroot/charter.gd").state(flags)=="accepted" and preload("res://scripts/lebellia_story.gd").underroot_briefing_status(flags).briefing_available and Act.valid(flags.get("underroot_act"),flags.get("underroot_unaa")) and int(flags.underroot_act.stage)==4

static func holds(pos:Vector3)->bool:
	return pos.is_finite() and absf(pos.x-CENTER.x)<=44.7 and absf(pos.z-CENTER.z)<=28.7

static func at_site(pos: Vector3) -> String:
	if not pos.is_finite():
		return ""
	for site_id in ORDER:
		if pos.distance_to(CENTER + SITES[site_id]) <= SITE_RADIUS:
			return site_id
	return ""

static func valid(state: Variant, flags: Dictionary) -> bool:
	if not eligible(flags) or not state is Dictionary or state.size() != 2:
		return false
	if not (state.get("schema") is int or state.get("schema") is float) or state.schema != 1:
		return false
	var records: Variant = state.get("records")
	if not records is Array or records.is_empty() or records.size() > ORDER.size():
		return false
	for index in records.size():
		if not records[index] is String or records[index] != ORDER[index]:
			return false
	return true

# The core campaign ends at first contact. Derived from the existing durable
# record, so there is no new reward, entitlement, or save migration.
static func campaign_complete(flags:Dictionary)->bool:
	var state:Variant=flags.get(KEY)
	return valid(state,flags) and state.records[0]=="fox_scout"

static func propose(flags: Dictionary, site_id: String) -> Dictionary:
	if not eligible(flags) or site_id not in ORDER:
		return {}
	var state: Variant = flags.get(KEY, {})
	if not state is Dictionary or (not state.is_empty() and not valid(state, flags)):
		return {}
	var records: Array = state.get("records", []).duplicate()
	if records.size() >= ORDER.size() or site_id != ORDER[records.size()]:
		return {}
	records.append(site_id)
	return {"schema": 1, "records": records}

static func speech(site_id: String, flags: Dictionary) -> String:
	if not eligible(flags):
		return ""
	match site_id:
		"fox_scout":
			return "Easy, traveler. You have come out beneath the World Tree into the Great Plains. I am Rowan, a road scout. The Lantern Vault has opened a long-forgotten crossing. Welcome to the Outer Watch."
		"owl_liaison":
			return "The owls knew these ways continued beyond the roots. Turtles and owls protect the interior; here, owls, foxes and automatons share the outer watch."
		"automaton_watch":
			return "UNAA-XII can map the safe route. The lanterns guide travellers between the watch posts. UNAA-XII, synchronize our route marker."
		"fox_keeper":
			return "The next lantern road leads east, through the windgrass. Keep to the markers. The old waterway, signal and ledger observations may still be worth comparing."
	return ""

static func objective(flags: Dictionary) -> String:
	if not eligible(flags):
		return "Complete the Lantern Vault and secure the Underroot charter"
	var state: Variant = flags.get(KEY, {})
	if state is Dictionary and valid(state, flags):
		var count: int = state.records.size()
		if count == ORDER.size():
			return "First contact complete — follow the eastern lantern road"
		return "Meet " + _site_name(ORDER[count])
	return "Meet the fox scout beyond the World Tree"

static func goal(flags: Dictionary) -> Vector3:
	if not eligible(flags):
		return VAULT_EXIT
	var state: Variant = flags.get(KEY, {})
	if state is Dictionary and valid(state, flags):
		var count: int = state.records.size()
		return CENTER+Vector3(39,0,0) if count == ORDER.size() else CENTER + SITES[ORDER[count]]
	return CENTER + SITES[ORDER[0]]

static func _site_name(site_id: String) -> String:
	match site_id:
		"fox_scout": return "the fox scout"
		"owl_liaison": return "the owl liaison"
		"automaton_watch": return "the automaton watch"
		"fox_keeper": return "the fox route keeper"
	return "the outer watch"
