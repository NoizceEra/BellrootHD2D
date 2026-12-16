extends RefCounted
## The three marsh reflections of the Lilyglass Fen annex: Moonreed Pools, Shellsong
## Marsh and Tideglass Grove (east of the landing). Each centrepiece may be examined
## once; recording all three completes "Three Reflections" for a small reward.
const Items=preload("res://scripts/items.gd")
const MOON:=Vector3(-61,0,-147)
const SHELL:=Vector3(-38,0,-147)
const TIDE:=Vector3(-38,0,-129)
const TOUCH:=2.8
const COMPLETE:="marsh_three_reflections"
const REWARD:=140
const BROTH:=2
const SPOTS:Array=[
	{"id":"moonreed_mirror","title":"Moonreed Mirror","at":MOON,"line":"The basin holds a pale disc of water and a crescent of stones. Moon-reed plumes lean in and the reflection answers: the fen remembers every lantern that ever crossed it."},
	{"id":"shellsong_cairn","title":"Shellsong Cairn","at":SHELL,"line":"Stacked shells spiral up the cairn and the horn at its crown hums when the fog moves. The marsh keeps its songs in shells, not in books."},
	{"id":"tideglass_mirror","title":"Tideglass Mirror","at":TIDE,"line":"A slab of tideglass stands in the still pool. It mirrors the grove twice over - once in glass, once in water - and both copies are a little greener than the trees."},
]
static func key(id:String)->String:return "marsh_"+id
static func seen(flags:Dictionary,id:String)->bool:return key(id) in flags.chests
static func complete(flags:Dictionary)->bool:return COMPLETE in flags.chests
static func count(flags:Dictionary)->int:
	var n:=0
	for s in SPOTS:
		if seen(flags,s.id):n+=1
	return n
static func all_seen(flags:Dictionary)->bool:return count(flags)==SPOTS.size()
static func spot(id:String)->Dictionary:
	for s in SPOTS:
		if s.id==id:return s
	return {}
static func looks(flags:Dictionary,id:String)->String:return String(spot(id).get("line",""))
## Records one reflection. Returns 0 for an unknown or already-seen spot, 1 for a new
## record and 2 when that record completes the set (reward granted in the same call).
static func reflect(flags:Dictionary,id:String)->int:
	if spot(id).is_empty() or seen(flags,id):return 0
	flags.chests.append(key(id))
	if not complete(flags) and all_seen(flags):
		flags.chests.append(COMPLETE)
		flags.coins=int(flags.get("coins",0))+REWARD
		Items.add(flags,"lantern_broth",BROTH)
		return 2
	return 1
