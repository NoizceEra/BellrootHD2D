extends RefCounted
## First Great Plains chapter. Authored in local coordinates; the region coordinator
## places this root at the Great Plains global center (1300, 0, 400).
const Polish=preload("res://scripts/underroot/frontier_polish.gd")
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const Hero=preload("res://scripts/hero.gd")

static func _sprite(parent:Node3D,at:Vector3,sheet:String,title:String,scale_factor:float=1.0)->Sprite3D:
	var actor:=Sprite3D.new()
	actor.name=title.replace(" ","")
	actor.position=at+Vector3.UP*1.05
	actor.texture=Hero.sheet_frame(sheet,0,0)
	actor.pixel_size=.0125*scale_factor
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	parent.add_child(actor)
	H.label(parent,at+Vector3.UP*2.45,title)
	return actor

static func _trail_piece(parent:Node3D,a:Vector3,b:Vector3,mat:Material,width:float=3.8)->void:
	var midpoint:=(a+b)*.5
	var length:=Vector2(b.x-a.x,b.z-a.z).length()
	var piece:=P.box(parent,midpoint+Vector3.UP*.045,Vector3(length,.09,width),mat)
	piece.rotation.y=-atan2(b.z-a.z,b.x-a.x)

static func _grass_clump(parent:Node3D,at:Vector3,mat:Material)->void:
	for i in 3:
		var blade:=P.box(parent,at+Vector3(float(i-1)*.16,.36,0),Vector3(.10,.72,.10),mat)
		blade.rotation.z=deg_to_rad(float(i-1)*8.0)

static func build(lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="GreatPlainsFirstChapter"

	var grass:=Polish.ground(Color("#668a43"),"meadow")
	var grass_light:=P.material(Color("#8eaa58"))
	var grass_dark:=P.material(Color("#486b38"))
	var earth:=Polish.ground(Color("#b98f59"),"road")
	var packed:=P.material(Color("#d0aa70"))
	var timber:=P.material(Color("#664630"))
	var canvas:=P.material(Color("#c77745"))
	var stone:=P.material(Color("#8e8774"))
	var iron:=P.material(Color("#59636a"))
	var leaf:=P.material(Color("#355b37"))

	# Broad physical ground and low, physical perimeter ridges keep traversal safe.
	L.solid(n,Vector3(0,-.38,0),Vector3(88,.76,56),grass)
	for side in [-1,1]:
		L.solid(n,Vector3(0,1.2,side*28.35),Vector3(88,2.4,.7),grass_dark)
		L.solid(n,Vector3(side*44.35,1.2,0),Vector3(.7,2.4,56),grass_dark)

	# A winding, continuously clear west-to-east road.
	var road:Array[Vector3]=[
		Vector3(-43,0,0),Vector3(-32,0,1.5),Vector3(-22,0,5),
		Vector3(-10,0,3),Vector3(1,0,-3.5),Vector3(13,0,1.5),
		Vector3(24,0,-3),Vector3(33,0,-1),Vector3(43,0,0)
	]
	for i in road.size()-1:_trail_piece(n,road[i],road[i+1],earth,4.2)
	H.label(n,Vector3(-39,2.5,0),"Return to Lantern Vault")
	H.label(n,Vector3(39,2.5,0),"East road — Windgrass Reach")

	# Rolling low scenery remains outside the road and authored NPC approaches.
	var hill_count:=10 if lite else 18
	for i in hill_count:
		var side:float=-1.0 if i%2==0 else 1.0
		var x:float=-37.0+float(i%9)*9.1
		var z:float=side*(18.0+float((i*5)%5))
		var hill:=P.cylinder(n,Vector3(x,.18,z),3.4+float(i%3),5.2+float(i%4),.7+float(i%2)*.25,grass_light,12)
		hill.scale.z=.62

	# Distant World Tree silhouette, west of the playable edge and nonblocking.
	var tree:=Node3D.new()
	tree.name="DistantWorldTree"
	tree.position=Vector3(-58,0,-17)
	n.add_child(tree)
	P.cylinder(tree,Vector3(0,10,0),2.8,4.8,20,timber,12)
	for crown in [Vector3(-4,19,0),Vector3(3,21,-1),Vector3(0,24,1)]:
		var canopy:=P.cylinder(tree,crown,6.5,8.5,5.0,leaf,12)
		canopy.scale.z=.72
	H.label(n,Vector3(-42,7,-17),"World Tree")

	# Fox frontier camp: open-front tents, fire ring, supply table, and courier scout.
	for z in [11.5,17.0]:
		var tent:=P.box(n,Vector3(-18,1.25,z),Vector3(4.8,2.5,3.6),canvas)
		tent.rotation.z=deg_to_rad(7.0 if z<14.0 else -7.0)
	P.cylinder(n,Vector3(-12,.13,14),1.1,1.2,.26,stone,12)
	P.cylinder(n,Vector3(-12,.36,14),.42,.58,.48,P.material(Color("#ef9a4a"),.7),8)
	P.box(n,Vector3(-7,.65,15),Vector3(3.0,.18,1.4),timber)
	H.label(n,Vector3(-15,3.5,14),"Fox Frontier Camp")
	_sprite(n,Vector3(-14,0,6),"fox_rowan_courier_cap_wand","Rowan • Road Scout")
	_sprite(n,Vector3(28,0,-6),"fox_rowan_woodland_flowers_sword","Sable • Lantern Keeper")

	# Owl lookout: a raised but non-enterable landmark beside a clear road spur.
	for x in [-1.5,1.5]:P.cylinder(n,Vector3(x,1.9,-15),.28,.42,3.8,timber,8)
	P.box(n,Vector3(0,3.8,-15),Vector3(5.0,.35,4.0),timber)
	P.box(n,Vector3(0,5.0,-15),Vector3(4.2,2.1,.22),canvas)
	H.label(n,Vector3(0,6.5,-15),"Owl Lookout")
	_sprite(n,Vector3(0,0,-8),"owl_archivist","Owl Liaison")

	# Outer automaton watch post and its unmistakable metal sentinel silhouette.
	for x in [10.5,17.5]:P.cylinder(n,Vector3(x,1.8,13),.30,.52,3.6,iron,8)
	P.box(n,Vector3(14,3.5,13),Vector3(8.0,.32,2.6),iron)
	P.box(n,Vector3(14,5.1,13),Vector3(5.6,2.8,.30),timber)
	P.cylinder(n,Vector3(14,.9,6),.62,.78,1.8,iron,8)
	P.box(n,Vector3(14,2.0,6),Vector3(1.25,.65,1.0),iron)
	P.box(n,Vector3(13.55,2.05,5.48),Vector3(.18,.14,.08),P.material(Color("#f2b663"),.9))
	P.box(n,Vector3(14.45,2.05,5.48),Vector3(.18,.14,.08),P.material(Color("#f2b663"),.9))
	H.label(n,Vector3(14,3.1,6),"Outer Automaton")
	H.label(n,Vector3(14,6.8,13),"Outer Watch Post")

	# Lantern-road milestone announces the chapter without narrowing the trail.
	P.cylinder(n,Vector3(28,.75,1),.58,.72,1.5,stone,8)
	P.box(n,Vector3(28,1.65,1),Vector3(1.5,.7,.38),packed)
	P.lantern(n,Vector3(29.8,0,1),lite)
	H.label(n,Vector3(28,2.75,1),"Lantern Road - Great Plains")

	Polish.cover(n,"meadow",lite,44.0,28.0)

	load("res://scripts/underroot/great_plains_life.gd").build(n,lite)
	load("res://scripts/underroot/exterior_service_props.gd").build(n,"great_plains_frontier",lite)
	load("res://scripts/underroot/plains_settlement.gd").build(n,"great_plains_frontier",lite)
	load("res://scripts/underroot/plains_watch.gd").build(n,"great_plains_frontier")
	load("res://scripts/underroot/plains_roadwork.gd").build(n,"great_plains_frontier")
	load("res://scripts/underroot/story_kit_props.gd").dress_plains(n,"great_plains",lite)
	preload("res://scripts/ch5_open_sky_neighbours.gd").decorate(n,"great_plains_frontier")
	return n
