extends RefCounted
const Polish=preload("res://scripts/underroot/frontier_polish.gd")
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const Hero=preload("res://scripts/hero.gd")
static func actor(n:Node3D,at:Vector3,sheet:String,title:String)->void:
	var a:=Sprite3D.new()
	a.position=at+Vector3.UP
	a.texture=Hero.sheet_frame(sheet,0,0)
	a.pixel_size=.0125
	a.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	n.add_child(a)
	H.label(n,at+Vector3.UP*2.4,title)
static func build(lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="WindgrassReach"
	var ground:=Polish.ground(Color("#a0a257"),"wheat")
	var grass:=P.material(Color("#687e41"))
	var wheat:=P.material(Color("#d3b46c"))
	var trail:=Polish.ground(Color("#b08a5a"),"road")
	var wood:=P.material(Color("#674631"))
	var canvas:=P.material(Color("#e4c99b"))
	var stone:=P.material(Color("#858376"))
	var brass:=P.material(Color("#a77c48"))
	var iron:=P.material(Color("#4e6b70"))
	L.solid(n,Vector3(0,-.35,0),Vector3(100,.7,60),ground)
	for side in [-1,1]:
		L.solid(n,Vector3(0,1.2,side*30.35),Vector3(100,2.4,.7),grass)
		L.solid(n,Vector3(side*50.35,1.2,0),Vector3(.7,2.4,60),grass)
	var road:Array[Vector3]=[Vector3(-49,0,0),Vector3(-30,0,2),Vector3(-15,0,-2),Vector3(0,0,1),Vector3(17,0,-1),Vector3(33,0,2),Vector3(49,0,0)]
	for i in road.size()-1:
		var a:Vector3=road[i]
		var b:Vector3=road[i+1]
		var mesh:=P.box(n,(a+b)*.5+Vector3.UP*.045,Vector3(a.distance_to(b),.09,4.5),trail)
		mesh.rotation.y=-atan2(b.z-a.z,b.x-a.x)
	H.label(n,Vector3(-45,2.3,0),"Return to Outer Watch")
	H.label(n,Vector3(45,2.3,0),"Eastern horizon")
	for x in [-38,-13,11,37]:P.lantern(n,Vector3(x,0,3.8),lite)
	# Open-sided courier station, supply crates, barrels and a route board.
	P.box(n,Vector3(-22,1.9,14),Vector3(8,.22,5),canvas)
	for x in [-25.5,-18.5]:
		for z in [12,16]:
			P.cylinder(n,Vector3(x,.9,z),.13,.18,1.8,wood)
	P.box(n,Vector3(-22,.5,15),Vector3(4,1,1.4),wood)
	for i in 4:
		P.box(n,Vector3(-28+i*.9,.45,14.8),Vector3(.8,.9,.8),wood)
		P.cylinder(n,Vector3(-26+i*.9,.45,17),.38,.42,.9,wood)
	H.label(n,Vector3(-22,2.8,14),"Fox Courier Station")
	actor(n,Vector3(-22,0,7),"fox_rowan_festival_circlet_crook","Aster • Road Courier")
	# Tall lookout with crossed braces and a clear approach.
	for x in [1.5,6.5]:
		for z in [-18,-15]:
			P.cylinder(n,Vector3(x,2.25,z),.22,.33,4.5,wood)
	P.box(n,Vector3(4,4.5,-16.5),Vector3(6,.3,4.5),wood)
	P.box(n,Vector3(4,6.3,-16.5),Vector3(6.5,.35,5),canvas)
	P.lantern(n,Vector3(4,4.65,-16.5),true)
	H.label(n,Vector3(4,7.4,-16.5),"Owl Signal Tower")
	actor(n,Vector3(4,0,-8),"owl_archivist","Watch Liaison")
	# Brass-and-stone waystation: the automaton is a stationary survey contact.
	P.box(n,Vector3(28,.35,13),Vector3(7,.7,5),stone)
	for x in [25,31]:
		P.cylinder(n,Vector3(x,1.8,13),.38,.62,3.6,iron)
	P.box(n,Vector3(28,3.6,13),Vector3(8,.45,3),brass)
	P.cylinder(n,Vector3(28,.7,5),.48,.65,1.4,iron)
	P.box(n,Vector3(28,1.6,5),Vector3(1.2,.7,.85),brass)
	P.box(n,Vector3(28,1.7,4.54),Vector3(.7,.14,.08),P.material(Color("#8ee5d5"),.8))
	H.label(n,Vector3(28,2.8,5),"Waystation Automaton")
	H.label(n,Vector3(28,5,13),"Eastern Waystation")
	Polish.cover(n,"wheat",lite,50.0,30.0)

	load("res://scripts/underroot/exterior_service_props.gd").build(n,"great_plains_windgrass",lite)
	load("res://scripts/underroot/plains_settlement.gd").build(n,"great_plains_windgrass",lite)
	load("res://scripts/underroot/plains_watch.gd").build(n,"great_plains_windgrass")
	load("res://scripts/underroot/plains_roadwork.gd").build(n,"great_plains_windgrass")
	load("res://scripts/underroot/story_kit_props.gd").dress_plains(n,"windgrass",lite)
	preload("res://scripts/ch5_open_sky_neighbours.gd").decorate(n,"great_plains_windgrass")
	return n
