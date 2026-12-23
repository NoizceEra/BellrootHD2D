extends RefCounted
## Chapter II-A story beats in Lilyglass Fen: the Quiet Chorus, Lilychime's memory and the tide-letter bottle.
## State lives in flags.chests as string keys so older saves are untouched.
const QUAY:=Vector3(-100,0,-110)
const TOUCH:=2.0
const CHORUS:="willow_chorus_heard"
const MEMORY:="willow_lily_memory"
const BOTTLE:="willow_bottle_sent"
const SPOTS:Array=[
	{"id":"quiet_chorus","title":"The Quiet Chorus","at":Vector3(-42,0,-144),"key":CHORUS,
		"first":"The choir of turtles sings the marsh to sleep. It is lovely: low and even, one slow breath after another. Hushcap goes very still beside you and will not sing back. Cantor Lull smiles. \"A quiet marsh is a safe marsh.\"",
		"again":"The choir is singing again. Hushcap stays close and says nothing. Cantor Lull nods to you without breaking the song."},
	{"id":"lilychime_memory","title":"Lilychime's Memory","at":Vector3(-101,0,-124),"key":MEMORY,"needs":"lilychime",
		"first":"Lilychime hums and the water shows you a picture: a few small frogs and one lantern, crossing the reeds a very long time ago. You cannot see their faces. You cannot tell where they came from. The picture fades and Lilychime hums on.",
		"again":"Lilychime hums the same picture again: a lantern, some frogs, the reeds. It is still hazy."},
	{"id":"tide_bottle","title":"Pell's Bottle","at":QUAY+Vector3(6.5,0,-2.0),"key":BOTTLE,
		"first":"Pell hands you a small bottle with a slip of paper. You write only your name. The bottle bobs away on the slow tide, toward the clouds, carrying it. It is the first time the owls will read it.",
		"again":"Pell says your bottle went up with the post for Cloudgrove. \"Slow road. They will read it twice.\"",
		"locked":"Pell shakes the empty bottle. \"Not yet. Hear what the marsh sings first, and meet its small singer.\""}]
static func spot(id:String)->Dictionary:
	for s in SPOTS:
		if s.id==id:return s
	return {}
static func seen(flags:Dictionary,id:String)->bool:
	return String(spot(id).get("key","")) in flags.chests
static func ready(flags:Dictionary,id:String)->bool:
	if id=="tide_bottle":
		return CHORUS in flags.chests and "lilychime" in flags.chorlings
	var need:String=String(spot(id).get("needs",""))
	return need=="" or need in flags.chorlings
static func near(p:Vector3)->String:
	for s in SPOTS:
		if p.distance_to(s.at)<TOUCH:return String(s.id)
	return ""
static func prompt(p:Vector3)->String:
	var id:=near(p)
	return "" if id=="" else "[E]  "+String(spot(id).title)
## Returns the line to show and records the beat on first sight.
static func visit(flags:Dictionary,id:String)->String:
	var s:=spot(id)
	if s.is_empty():return ""
	if not ready(flags,id):
		return String(s.get("locked","Lilychime is not with you yet. Win its trust first."))
	if seen(flags,id):
		return String(s.again)
	flags.chests.append(String(s.key))
	return String(s.first)
