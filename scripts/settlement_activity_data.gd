extends RefCounted
## Extra background residents, never interactive or authoritative.
## [sheet, occupation, lite, ax, az, bx, bz].
const ROUTES := {
 "lebellia":[
 ["owl_archivist","owl_archivist",true,-20,-19,-17,-19],
 ["turtle_talla","turtle_talla",true,20,-19,17,-19],
 ["merchant","merchant",true,-39,19,-36,19],
 ["turtle_bracken","turtle_bracken",false,39,19,36,19],
 ["lebellia_guard_owl","royal_watch",false,-20,53,-17,53],
 ["lebellia_guard_rat","royal_watch",false,20,53,17,53]],
 "willowmere":[
 ["turtle_talla","turtle_talla",true,-6,-6,-6,-3],
 ["owl_archivist","owl_archivist",true,6,-6,6,-3],
 ["turtle_bracken","merchant",false,-17,2,-17,4],
 ["turtle_talla","gatherer",false,17,2,17,4]],
 "cloudgrove":[
 ["owl_archivist","owl_archivist",true,-6,-26,-4,-26],
 ["gatherer","gatherer",true,-7,32,-7,34],
 ["merchant","merchant",true,70,0,73,0],
 ["owl_archivist","owl_archivist",false,5,-46,6,-46],
 ["farmer","farmer",false,-54,-2,-51,-2],
 ["gatherer","gatherer",false,44,0,45,0]]
}
static func records(region:String,lite:bool)->Array:
	var result:Array=[]
	for row in ROUTES.get(region,[]):
		if not lite or bool(row[2]):result.append(row)
	return result

static func points(row:Array)->Array[Vector3]:
	return [Vector3(float(row[3]),0,float(row[4])),Vector3(float(row[5]),0,float(row[6]))]

static func clear(region:String,row:Array,layout:Dictionary)->bool:
	if region in ["lebellia","willowmere"] and layout.is_empty():return false
	var line:=points(row)
	for i in 17:
		var v:=line[0].lerp(line[1],float(i)/16.0)
		var p:=Vector2(v.x,v.z)
		match region:
			"lebellia":
				if absf(p.x)>=70.75 or absf(p.y)>=64.75 or p.length()<8.0 or absf(p.x)<=4.5 or absf(p.y)<=4.5:return false
				for b in layout.get("buildings",[]):
					if absf(p.x-float(b.x))<=float(b.w)*.5+1.25 and absf(p.y-float(b.z))<=float(b.d)*.5+1.25:return false
				for npc in layout.get("npcs",[]):
					if p.distance_to(Vector2(float(npc.x),float(npc.z)))<3.25:return false
			"willowmere":
				if absf(p.x)>=19.0 or absf(p.y)>=17.0:return false
				for ob in layout.get("objects",[]):
					if not ob.get("solid",false):continue
					var at:Array=ob.position
					var size:Array=ob.size
					if absf(p.x-float(at[0]))<=float(size[0])*.5+.7 and absf(p.y-float(at[2]))<=float(size[2])*.5+.7:return false
				for site in [Vector2(-12,3.8),Vector2(12,3.8),Vector2(0,-12),Vector2(0,15),Vector2(4.6,11)]:
					if p.distance_to(site)<2.5:return false
			"cloudgrove":
				var on_land:=false
				for r in [Rect2(-11,-34,22,14),Rect2(-9,26,18,13),Rect2(-11,-56,22,14),Rect2(64,-11,16,14),Rect2(-58,-11,16,14),Rect2(42,-11,16,14)]:
					if r.grow(-.7).has_point(p):on_land=true
				if not on_land:return false
				for r in [Rect2(-4.8,-33.4,9.6,5.0),Rect2(-3.4,27.7,6.8,4.6),Rect2(-4.4,-53.8,8.8,5.6),Rect2(68.2,-10.3,7.6,4.6),Rect2(-53.8,-10.3,7.6,4.6),Rect2(46.45,-10.3,7.1,4.6),Rect2(46.1,-4.2,7.8,5.4)]:
					if r.has_point(p):return false
	return true
