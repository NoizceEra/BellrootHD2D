extends RefCounted
## Study-only arts, appended after frontier IDs.
const FIRST:=51
const END_INDEX:=54
const LEVELS:=[8,12,16]
const ROOMS:=["cloudgrove_academy","cloudgrove_laboratory","cloudgrove_scriptorium"]
const PLACES:=["Grand Academy of Wisdom","Lenswright Laboratory","Windscript Scriptorium"]
const ARTS:=[
	{"name":"Skyward Aegis","kind":"shield","amount":42,"cost":24,"cd":16.0,"scales":"spirit","tip":"A personal barrier. Spirit and Guard talents strengthen it."},
	{"name":"Aether Lens","kind":"blast","dmg":25,"cost":24,"cd":13.0,"range":9.0,"radius":2.7,"delay":.5,"status":"slow","dur":2.0,"scales":"spirit","tip":"Focus a delayed field of slowing wind. Build for area damage or control."},
	{"name":"Quillwind Step","kind":"dash","distance":4.5,"cost":18,"cd":12.0,"scales":"agility","tip":"A short evasive movement art. Flow talents and the Guarded modifier support survival."}
]
const LORE:=[
	"Early skyward wardens taught that shelter was a shared duty, long before the branch drifted. Their surviving diagrams disagree about the first flight.",
	"Lenswrights recorded wind currents alongside the missing year. Their instruments measure motion, not the cause of the kingdom's separation.",
	"Traveling scribes kept copies of rival maps. Their stepping art was taught to messengers who carried both versions safely across the bridges."
]
static func includes(i:int)->bool:
	return i>=FIRST and i<END_INDEX
static func skill(i:int)->Dictionary:
	return ARTS[i-FIRST] if includes(i) else {}
static func lesson(room:String)->int:
	var i:=ROOMS.find(room)
	return FIRST+i if i>=0 else -1
static func grant(build:Dictionary,level:int,i:int,points:int)->bool:
	if not includes(i) or level<LEVELS[i-FIRST] or points<1 or str(i) in build.get("learned",[]):return false
	if not build.has("learned"):build.learned=[]
	build.learned.append(str(i))
	return true
