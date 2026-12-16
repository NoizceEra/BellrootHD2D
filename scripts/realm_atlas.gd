extends RefCounted
const H=preload("res://scripts/hinterland_data.gd")
## Local cartography sourced from authored world geometry. No travel or discovery authority.
const CLOUD_DISTRICTS := [["Seed-pod Landing", 24.0, -160.0, 12.0, 10.0, "settled"], ["Market", 16.0, -184.0, 28.0, 18.0, "settled"], ["Palace Court", 19.0, -204.0, 22.0, 14.0, "settled"], ["Netters’ Rest", -6.0, -184.0, 16.0, 18.0, "settled"], ["Wind Garden", 50.0, -184.0, 16.0, 18.0, "settled"], ["Dewdrift Nursery", -28.0, -181.0, 16.0, 14.0, "settled"], ["Cloudbell Overlook", 72.0, -181.0, 16.0, 14.0, "settled"], ["Kitefen Terraces", 21.0, -144.0, 18.0, 13.0, "settled"], ["Zephyr Observatory", 19.0, -226.0, 22.0, 14.0, "settled"], ["Skyroot Memory Archive",-3.0,-230.0,16.0,14.0,"settled"], ["Forgotten Citadel",-3.0,-248.0,16.0,12.0,"settled"], ["Crown Grove",18.0,-246.0,24.0,16.0,"settled"], ["Driftglass Quay", 94.0, -181.0, 16.0, 14.0, "settled"], ["Silverwind Gardens", 118.0, -184.0, 22.0, 22.0, "settled"], ["Larkglass Reach",148.0,-182.0,20.0,20.0,"settled"], ["Grand Academy",150.0,-156.0,16.0,12.0,"settled"], ["Lenswright Laboratory",132.0,-156.0,12.0,12.0,"settled"], ["Windscript Scriptorium",172.0,-156.0,12.0,12.0,"settled"], ["Hall of the Five Orders",150.0,-138.0,16.0,10.0,"settled"], ["Astral Proving Grounds",132.0,-138.0,12.0,10.0,"settled"], ["Grandmaster Sanctum",172.0,-138.0,12.0,10.0,"settled"], ["Palace of the Eternal Scholars",190.0,-138.0,16.0,10.0,"settled"], ["Forbidden Library",190.0,-156.0,16.0,12.0,"settled"], ["Aerie Commons",212.0,-156.0,16.0,12.0,"settled"], ["Windwright Exchange",212.0,-138.0,16.0,10.0,"settled"], ["Celestial Harbor",234.0,-156.0,24.0,12.0,"settled"], ["Hanging Gardens",234.0,-138.0,24.0,12.0,"settled"], ["Royal Aerie",264.0,-156.0,20.0,12.0,"settled"], ["Festival of the Winds",264.0,-138.0,20.0,12.0,"settled"], ["Silkwind Row",290.0,-156.0,20.0,12.0,"settled"], ["West Wilds", -8.0, -212.0, 22.0, 22.0, "wild"], ["East Wilds", 46.0, -212.0, 22.0, 22.0, "wild"], ["Nursery Wilds", -30.0, -208.0, 18.0, 16.0, "wild"], ["Galecrest Verge", 46.0, -244.0, 26.0, 24.0, "wild"]]
const WILLOW_DISTRICTS := [["Reedgate", -120.0, -93.0, 40, 36, "settled"], ["Lilyglass Fen", -124.0, -161.0, 48, 42, "wild"], ["Sedgewater Gardens", -70, -137, 18, 16, "settled"], ["Lilygate Row", -152.0, -86.0, 24, 22, "settled"], ["Lantern Quay", -112.0, -118.0, 24, 16, "settled"], ["Dewfall Garden", -76.0, -86.0, 22, 20, "settled"]]
const HOME_DISTRICTS := [
 ["Chimecross village",-20.7,-16.4,24.8,30.4,"settled"],
 ["Rimeshelf",-24,-50,32,25,"wild"],
 ["Orchard Boughs",8,-20,34,40,"wild"],
 ["Fogwood",8,-50,68,30,"wild"],
 ["Weeping Roots",-24,25,100,25,"wild"],
 ["Bell Tower",42,-20,34,40,"wild"]
]
static func districts(id:String)->Array:
	var rows:Array=(HOME_DISTRICTS if id=="chimecross" else CLOUD_DISTRICTS if id=="cloudgrove" else WILLOW_DISTRICTS).duplicate(true)
	var more:Array=H.HOME if id=="chimecross" else H.SKY if id=="cloudgrove" else H.FEN
	var offset:=Vector2.ZERO if id=="chimecross" else Vector2(30,-170) if id=="cloudgrove" else Vector2(-100,-140)
	for row in more:
		var r:Rect2=row[1]
		rows.append([row[0],r.position.x+offset.x,r.position.y+offset.y,r.size.x,r.size.y,"wild"])
	return rows
static func realm(p:Vector3)->String:
	if H.home_holds(p):return "chimecross"
	if H.fen_holds(Vector2(p.x+100,p.z+140)):return "willowmere"
	if (absf(p.x+100)<=20.8 and p.z>=-93.8 and p.z<=-56.2) or (absf(p.x+100)<=24.8 and p.z>=-161.8 and p.z<=-118.2) or Rect2(-76.6,-131.8,7.2,5.6).has_point(Vector2(p.x,p.z)) or Rect2(-70.6,-137.6,19.2,17.2).has_point(Vector2(p.x,p.z)) or (absf(p.x+140)<=12.1 and absf(p.z+75)<=11.1) or (p.x>=-128.6 and p.x<=-119.4 and absf(p.z+75)<=2.1) or (absf(p.x+100)<=12.1 and p.z>=-118.3 and p.z<=-101.9) or (absf(p.x+65)<=11.1 and absf(p.z+76)<=10.1) or (p.x>=-80.0 and p.x<=-75.8 and absf(p.z+76)<=2.1):return "willowmere"
	if p.x>-70 and p.z<-110:return "cloudgrove"
	if p.x>=-24 and p.x<76 and p.z>=-50 and p.z<=50:return "chimecross"
	return ""
static func bounds(id:String)->Rect2:
	match id:
		"cloudgrove":return Rect2(-36,-248,348,124)
		"willowmere":return Rect2(-158,-166,138,114)
		"chimecross":return Rect2(-88,-54,168,108)
	return Rect2()
static func fit(id:String,viewport:Vector2)->Rect2:
	var b:=bounds(id)
	var scale_factor:=minf(viewport.x/b.size.x,viewport.y/b.size.y)
	var extent:=b.size*scale_factor
	return Rect2((viewport-extent)/2,extent)
static func project(id:String,p:Vector3,viewport:Vector2)->Vector2:
	var b:=bounds(id)
	var f:=fit(id,viewport)
	return f.position+(Vector2(p.x,p.z)-b.position)/b.size*f.size
