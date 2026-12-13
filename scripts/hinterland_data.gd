extends RefCounted
## Expanded land, no new transport gates. Rectangles share full-length edges.
const HOME := [
 ["Bramblebrook Woods",Rect2(-84,-22,30,44),"557f4c","c9d18c"],
 ["Cloverbell Meadow",Rect2(-54,-22,30,22),"87a45e","e6bd79"],
 ["Oldroot Commons",Rect2(-54,0,30,22),"637d48","d5a5c9"]]
const SKY := [
 ["Aetherfern Basin",Rect2(118,-48,20,26),"8cb6ac","d2d6f4"],
 ["Starweft Wilds",Rect2(138,-48,36,26),"7189b7","e7cf9d"],
 ["Nimbus Crown",Rect2(138,-22,36,30),"8eaec4","c7e6e5"]]
const FEN := [
 ["Moonreed Pools",Rect2(30,-17,18,20),"578e79","b6dcad"],
 ["Shellsong Marsh",Rect2(48,-17,28,20),"668c64","c3d899"],
 ["Tideglass Grove",Rect2(48,3,28,16),"7d9f69","d8b9d4"]]
const SKY_LINK:=Rect2(124,-22,8,10)
const FEN_LINK:=Rect2(24,-13,6,6)
const HOME_FOES := [
 ["pealbud",Vector3(-74,0,-12),2,0],["pealbud",Vector3(-72,0,12),2,0],
 ["rainwick",Vector3(-62,0,0),3,0],["rimehare",Vector3(-42,0,-13),3,1],
 ["pealbud",Vector3(-36,0,-6),2,1],["echoburl",Vector3(-43,0,13),4,2]]
const SKY_FOES := [
 ["cloudray",124,-36,13,0],["starspool",131,-40,14,0],
 ["cloudray",148,-39,14,1],["starspool",165,-32,15,1],
 ["rimehare",151,-7,14,2],["cloudray",166,0,15,2]]
const FEN_FOES := [
 ["rainwick",36,-9,13,0],["lanternsnail",42,-4,14,0],
 ["echoburl",56,-10,14,1],["lanternsnail",68,-9,15,1],
 ["rainwick",56,12,14,2],["hushbloom",68,12,15,2]]
static func home_holds(p:Vector3)->bool:
	for r in HOME:
		if (r[1] as Rect2).has_point(Vector2(p.x,p.z)):return true
	return false
static func fen_holds(p:Vector2)->bool:
	if FEN_LINK.has_point(p):return true
	for r in FEN:
		if (r[1] as Rect2).has_point(p):return true
	return false
static func local_only(p:Vector3)->bool:
	# New terrain has not been admitted by the authoritative multiplayer server.
	return home_holds(p) or (p.x>=139.75 and p.z<-110) or (p.x>=-76.25 and p.x<=-23.5 and p.z>=-162 and p.z<=-118)
