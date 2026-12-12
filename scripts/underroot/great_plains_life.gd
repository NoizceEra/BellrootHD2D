extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
const W=preload("res://scripts/underroot/windgrass_region.gd")
static func build(n:Node3D,lite:bool)->void:
	var timber:=P.material(Color("#674631"))
	var cloth:=P.material(Color("#e3bc80"))
	for x in [-28.0,20.0]:
		P.box(n,Vector3(x,1.9,-17),Vector3(6,.16,3.4),cloth)
		for dx in [-2.6,2.6]:P.cylinder(n,Vector3(x+dx,.9,-17),.12,.18,1.8,timber)
		P.box(n,Vector3(x,.45,-17),Vector3(4,.9,1.1),timber)
		for i in 3:
			P.cylinder(n,Vector3(x-2+i*.9,.45,-20),.36,.42,.9,timber)
			P.box(n,Vector3(x-2+i*.9,.4,-21.5),Vector3(.8,.8,.8),timber)
	var residents:Array=[
		["fox_rowan_courier_cap_wand","Road provisions",Vector3(-28,0,-14)],
		["owl_archivist","Watch messenger",Vector3(20,0,-14)],
		["turtle_talla","Interior envoy",Vector3(-32,0,9)],
		["fox_rowan","Fox trail worker",Vector3(20,0,16)],
		["owl_archivist","Signal archivist",Vector3(9,0,-18)],
		["fox_rowan_woodland_flowers_sword","Lantern keeper",Vector3(34,0,14)]]
	for i in (3 if lite else residents.size()):
		var r:Array=residents[i]
		W.actor(n,r[2],r[0],r[1])
