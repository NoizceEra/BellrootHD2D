extends RefCounted
## Main story chapter V. Existing validated records are the sole authority.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const C=preload("res://scripts/underroot/campaign_completion.gd")
const TITLE:="Chapter V — The Great Plains"
const PEOPLE={
	"fox_scout":"Rowan • Road Scout",
	"owl_liaison":"Owl Liaison",
	"automaton_watch":"Outer Watch Automaton",
	"fox_keeper":"Sable • Lantern Keeper",
	"courier":"Aster • Road Courier",
	"owl_watch":"Owl Signal Keeper",
	"waystation":"Waystation Automaton"}
const TASKS={
	"fox_scout":"First contact at the Outer Watch",
	"owl_liaison":"Hear why the watch spans both worlds",
	"automaton_watch":"Compare UNAA-XII's route record",
	"fox_keeper":"Receive the eastern lantern-road briefing",
	"courier":"Carry the western report",
	"owl_watch":"Compare the western and eastern signals",
	"waystation":"Confirm the waystation and conclude the saga"}
static func records(flags:Dictionary)->Array:
	var out:Array=[]
	var f:Variant=flags.get(F.KEY)
	var w:Variant=flags.get(W.KEY)
	if F.valid(f,flags):out.append_array(f.records)
	if W.valid(w,flags):out.append_array(w.records)
	return out
static func speaker(id:String)->String:return PEOPLE.get(id,"Outer Watch")
static func task(id:String)->String:return TASKS.get(id,"Follow the lantern road")
static func count(flags:Dictionary)->int:return records(flags).size()
static func next_id(flags:Dictionary)->String:
	var order:Array=F.ORDER+W.ORDER
	var done:=count(flags)
	return str(order[done]) if F.eligible(flags) and done<order.size() else ""
static func blocked_line(flags:Dictionary)->String:
	var id:=next_id(flags)
	return "Before we continue, "+task(id).to_lower()+". Follow your journal marker." if id!="" else "The lantern road is open."
