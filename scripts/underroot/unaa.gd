extends RefCounted
## UNAA-XII stores bounded evidence IDs, not arbitrary text or rewards.
const NAME:="UNAA-XII"
const FULL:="Universal Navigational Adventure Assistant"
const BOOT:="Designation: UNAA-XII. Universal Navigational Adventure Assistant. Welcome, traveller. My maps are incomplete. Shall we make them less so?"
const RECORDS:={
	"boot":{"title":"Boot record","source":"Brass Archive / UNAA-XII","observed":"Designation UNAA-XII. Navigation and archival functions available. Memory sectors incomplete. A faint core pulse follows the nearby roots.","uncertainty":"The meaning of XII, maker and age are unknown."},
	"accord_ledger":{"title":"Two copies, one accord","source":"Silt Accord / Rook","observed":"Two treaty copies describe shared flood gates. A maintenance note describes collecting root-mist in a condenser; neither copy names the first witnesses.","uncertainty":"The copies may be later transcriptions; date and original authors remain disputed."},
	"memorial_register":{"title":"Lantern register","source":"Hushbell / Lantern Keeper","observed":"A memorial register pairs lantern maintenance with unnamed travellers. One lamp shattered at the toll; another was recorded relit.","uncertainty":"The record does not establish why the lamps responded differently, or what the spectral residents are."},
	"annex_index":{"title":"The incomplete index","source":"Mnemonic Annex / index stone","observed":"Three repeated navigation marks appear beside an empty destination field. A fragment returns near the index stone despite an unreadable local sector.","uncertainty":"The marks may describe routes, inventory or a damaged instruction. The retrieval mechanism and destination remain unknown."}}
const ORDER:=["boot","accord_ledger","memorial_register","annex_index"]
static func valid(state:Variant)->bool:
	if not state is Dictionary or state.size()!=2:return false
	if not (state.get("schema") is int or state.get("schema") is float):return false
	if state.schema!=1:return false
	var ids:Variant=state.get("records")
	if not ids is Array or ids.is_empty() or ids.size()>ORDER.size() :return false
	if not ids[0] is String or ids[0]!="boot":return false
	for id in ids:
		if not id is String or id not in ORDER or ids.count(id)!=1:return false
	return true
static func initial()->Dictionary:
	return {"schema":1,"records":["boot"]}
static func add(state:Dictionary,id:String)->Dictionary:
	if not valid(state) or id not in ORDER or id in state.records:return {}
	var copy:=state.duplicate(true)
	copy.records.append(id)
	return copy
static func next_record(state:Dictionary)->String:
	if not valid(state):return "boot"
	for id in ORDER:
		if id not in state.records:return id
	return ""
