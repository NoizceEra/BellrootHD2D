extends RefCounted
## Permanent per-calling research; training is paid again after a respec.
const ID:=54
const LEVEL:=24
const KEY:="academy_research"
const SOURCES:=["driftglass","zephyr","moonweave_reading","sky_rootway"]
const NAMES:=["Driftglass Archive","Zephyr Observatory","Moonweave Reading Room","Suspended Root Gallery"]
const NOTES:=[
	"The disputed ledger records a delivery to the roots after the supposed separation. Eris marks it as evidence, not proof.",
	"Novara's forbidden appendix compares the missing year with an unmarked constellation. The chart cannot establish causation.",
	"Tavian's manuscript preserves a route omitted from later maps. Its author warns that a safe passage may change with the wind.",
	"Rune's copied root inscriptions point toward the boughs and away from them. The ruins preserve a question that the royal histories cannot settle."
]
const FACULTY:={
	"bellstaff":{"professor":"Othriel","title":"Celestial Arcanist","foundation":52,"art":{"name":"Astral Concord","kind":"party_shield","amount":58,"cost":38,"cd":24.0,"scales":"spirit","tip":"Ward your party with a shared celestial chord."}},
	"bow":{"professor":"Novara","title":"Astral Ranger","foundation":52,"art":{"name":"Starline Shot","kind":"bolt","style":"arrow","dmg":54,"cost":25,"cd":12.0,"range":14.0,"status":"slow","dur":3.0,"scales":"agility","tip":"A precise long-range slowing shot."}},
	"blades":{"professor":"Caelum","title":"Windblade Scholar","foundation":53,"art":{"name":"Quillstorm Cut","kind":"strike","dmg":64,"cost":25,"cd":12.0,"range":3.0,"status":"break","dur":2.0,"scales":"might","tip":"A measured strike that exposes enemy defenses."}},
	"hammer":{"professor":"Lyssara","title":"Astral Knight","foundation":51,"art":{"name":"Citadel Vow","kind":"shield","amount":82,"cost":32,"cd":20.0,"scales":"spirit","tip":"A durable personal ward for a defensive build."}},
	"windhook":{"professor":"Rune","title":"Skywarden","foundation":53,"art":{"name":"Rootwind Convergence","kind":"pull","dmg":35,"cost":30,"cd":18.0,"radius":3.2,"scales":"might","tip":"Draw enemies together for follow-up attacks."}}
}
static func skill(cls:String)->Dictionary:
	return FACULTY.get(cls,{}).get("art",{})
static func notes(build:Dictionary)->Array:
	var raw:Variant=build.get(KEY,[])
	var result:Array=[]
	if raw is Array:
		for source in SOURCES:
			if source in raw:result.append(source)
	return result
static func record(build:Dictionary,room:String)->bool:
	if not room in SOURCES or room in notes(build):return false
	var old:=notes(build)
	old.append(room)
	build[KEY]=old
	return true
static func missing(build:Dictionary)->String:
	var result:=PackedStringArray()
	for i in SOURCES.size():
		if not SOURCES[i] in notes(build):result.append(NAMES[i])
	return ", ".join(result)
static func requirements(build:Dictionary,cls:String,level:int,points:int)->String:
	if not FACULTY.has(cls):return "Choose a calling."
	if level<LEVEL:return "Reach level "+str(LEVEL)+"."
	if not str(FACULTY[cls].foundation) in build.get("learned",[]):return "Learn your faculty's foundation art first."
	if not missing(build).is_empty():return "Study the records at "+missing(build)+"."
	if points<1:return "Reserve one skill point."
	return ""
static func grant(build:Dictionary,cls:String,level:int,points:int)->bool:
	if not requirements(build,cls,level,points).is_empty() or str(ID) in build.get("learned",[]):return false
	if not build.has("learned"):build.learned=[]
	build.learned.append(str(ID))
	return true
