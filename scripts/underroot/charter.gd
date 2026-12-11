extends RefCounted
## Candidate-only, pure charter proposal. The caller owns persistence.
## Not connected to game UI, save writer, registry or shared authority.
const Story=preload("res://scripts/lebellia_story.gd")
const KEY:="underroot_charter"
const SCHEMA:="underroot-charter-v1"

static func state(flags:Dictionary)->String:
	if not flags.has(KEY):
		return "unoffered"
	var row:Variant=flags[KEY]
	if not row is Dictionary:
		return "invalid"
	if row.size()!=2 or row.get("schema")!=SCHEMA or not row.get("accepted") is bool or not row.accepted:
		return "invalid"
	return "accepted"

static func propose(flags:Dictionary,intent:Variant,shared:bool=false)->Dictionary:
	if shared:
		return {"ok":false,"reason":"shared_authority_required"}
	if not intent is String or intent!="accept":
		return {"ok":false,"reason":"explicit_accept_required"}
	var current:=state(flags)
	if current=="invalid":
		return {"ok":false,"reason":"invalid_existing_state"}
	if not Story.underroot_briefing_status(flags).briefing_available:
		return {"ok":false,"reason":"prerequisites_missing"}
	if current=="accepted":
		return {"ok":false,"reason":"already_accepted"}
	var proposed:=flags.duplicate(true)
	proposed[KEY]={"schema":SCHEMA,"accepted":true}
	return {"ok":true,"reason":"proposal_only","flags":proposed}
