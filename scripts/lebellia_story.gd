extends RefCounted
## Optional capital chapter; existing campaign remains the primary objective.
const M24:=preload("res://scripts/m24_finale.gd")
const Convergence:=preload("res://scripts/story_convergence.gd")
const VOICES:={"guide":"lebellia_charter","crown":"lebellia_council","archive":"lebellia_records"}
const SPEECH:={
 "guide":"Our charter began with a simple promise: a traveler should have a road home. The Heartroot shelters our square. The small bells hung around it are civic instruments, not the Great Bell. Visit the Crown Bastion and Rootsong Archive to learn why the roads matter.",
 "crown":"The council speaks for this city, not the whole Tree. We keep a seat for independent kingdoms, even those that do not agree with our calendar.",
 "archive":"A chart can show where a road goes today without proving where it went a century ago. Bring your recovered observations; we keep the disagreements beside them.",
 "guild":"Adventurers may gather here before setting out. A charter is an invitation to cooperate, not a command to join a guild.",
 "market":"Trade keeps the roads alive. Our Bellmarket uses the same shared stock as the trading post; a different roof does not make new wealth.",
 "artisan":"A useful tool is worth more than a perfect theory. We repair instruments, provisions and wayfarer gear; specialist masterworks still belong to their own workshops.",
 "garden":"A festival is a time to remember the neighbors who kept a road open. The lanterns change with the seasons; no visitor is obliged to attend.",
 "gate":"I can guide you back to Chimecross, or onward along a route you have discovered. Uncharted branches stay uncharted until you find them.",
 "lodge":"Travelers and their Chorlings deserve somewhere quiet to rest. The Hearth Quarter welcomes companions already befriended on your journey.",
 "embassy":"The charter leaves room for kingdoms we have not met. No envoy can promise a route to an uncharted branch.",
 "exchange":"We compare today's manifests, not imagined supplies. The Lantern Caravan still follows its existing Chimecross–Reedmarsh route; this yard prepares future connections.",
 "watch":"Our scouts record what they actually see. A rumor about another age is not a passage through it. Seek the waystones and witnesses first.",
 "commons":"This is the travelers' commons. Sit with strangers, compare stories, and leave with your own questions intact."
}
static func stage(flags:Dictionary)->String:
	if M24.complete(flags):return "After the crossing"
	if flags.get("chorus",false):return "Four bells in chorus"
	if flags.get("done",false):return "The rain returns"
	if flags.get("talked",false):return "A Bellkeeper's first road"
	return "A visitor from Chimecross"
static func welcome(flags:Dictionary)->String:
	if M24.complete(flags):return "Word of the safer crossing has reached our charter desk. Your local work matters here; the greater Fracture remains unresolved."
	if flags.get("chorus",false):return "Four local bells ring again. The council would like to hear what you witnessed, without claiming the Great Bell has been repaired."
	if flags.get("done",false):return "Chimecross has rain again. Bring what you learned to the archive; the other bells still need attention."
	return "Welcome, traveler. Elder Wren's work in Chimecross remains yours to finish. Our city is open to you even before that."
# Read-only witness responses: prior discoveries change the local payoff,
# not the underlying testimony IDs or campaign authorization.
static func witness(id:String,flags:Dictionary)->String:
	var base:String=SPEECH.get(id,"Welcome to the capital.")
	if not VOICES.has(id) and id!="watch":return base
	if not M24.complete(flags):return base
	match id:
		"guide":
			return "Our charter promises a road home. Your repaired lantern crossing has kept that promise for Chimecross. Now hear how the council and archive maintain roads beyond our square."
		"crown":
			return "The council thanks the roadkeepers who made the crossing safe. We can agree on safe passage even when our histories disagree. The independent kingdoms retain their own calendars."
		"archive":
			return "The resonance mark at the crossing differs from its local ledger. We record the observation beside the old account, not in its place. That difference is a question, not proof of what broke the Great Bell."
		"watch":
			if count(flags)==VOICES.size():
				return "Your crossing report and the three charter testimonies are enough for a survey briefing. We have reports of abandoned waymarkers below. We do not yet know why the reports disagree."
			return "The crossing is safe. Before we send anyone beneath the branches, hear the charter, council and archive accounts. A survey must start with evidence."
	return base

static func count(flags:Dictionary)->int:
	var seen:Array=flags.get("testimonies",[])
	var n:=0
	for id in VOICES.values():
		if id in seen:n+=1
	return n
static func record(game:Node,steward:String)->bool:
	if not VOICES.has(steward):return false
	var id:String=VOICES[steward]
	if id in game.flags.testimonies:return false
	game.flags.testimonies.append(id)
	if not game.save_game():
		game.flags.testimonies.erase(id)
		game._deny("Could not save the charter record")
		return false
	game.hud.toast("Charter testimony recorded (%d/3)" % count(game.flags))
	return true
static func sky(flags:Dictionary)->String:
	return M24.sky_acknowledgement(flags)
static func recovered(flags:Dictionary)->Array[Dictionary]:
	return Convergence.notes(flags)

## Read-only briefing status. This is not travel authorization, a quest flag or a reward.
## Malformed/legacy flags fail closed without normalizing or mutating the input save.
static func underroot_briefing_status(flags:Dictionary)->Dictionary:
	var crossing_complete:=false
	var quests:Variant=flags.get("quests",{})
	if quests is Dictionary:
		var final_quest:Variant=quests.get(M24.LAST,{})
		if final_quest is Dictionary and final_quest.get("done",false) is bool:
			crossing_complete=M24.complete(flags)
	var testimony_count:=0
	if flags.get("testimonies",[]) is Array:
		testimony_count=count(flags)
	return {"crossing_complete":crossing_complete,"testimonies_recorded":testimony_count,"testimonies_required":VOICES.size(),"briefing_available":crossing_complete and testimony_count==VOICES.size()}

## Underroot expansion teaser is read-only: no unlock, rewards, or travel entitlement.
static func underroot_brief(flags:Dictionary)->String:
	var status:=underroot_briefing_status(flags)
	if not status.briefing_available:
		return "Our survey desk is closed. Finish the Chimecross crossing and hear the three charter testimonies before asking about the lower roads. Crossing: %s. Charter testimonies: %d/%d." % ["complete" if status.crossing_complete else "not yet complete",status.testimonies_recorded,status.testimonies_required]
	return "Surveyors have reported abandoned waymarkers beneath the inhabited branches. The reports disagree about where they lead. The council is assembling an expedition; no new passage is open yet."
