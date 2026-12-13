extends RefCounted
const E=preload("res://scripts/underroot/exterior_story.gd")
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const W=preload("res://scripts/underroot/windgrass_region.gd")
static func tree(n:Node3D,at:Vector3,wood:Material,leaf:Material,light:Material)->void:
	P.cylinder(n,at+Vector3(0,2,0),.34,.65,4,wood,8)
	P.cylinder(n,at+Vector3(0,4.1,0),.9,2.2,2.8,leaf,8)
	P.cylinder(n,at+Vector3(-.65,5.1,.25),.55,1.45,1.8,light,8)
static func cottage(n:Node3D,at:Vector3,wood:Material,wall:Material,roof:Material,title:String)->void:
	# Solid structure placed outside authored traversal and interaction lanes.
	L.solid(n,at+Vector3(0,1.5,0),Vector3(7,3,5),wall)
	for side in [-1,1]:
		var slope:=P.box(n,at+Vector3(side*1.85,3.6,0),Vector3(4.4,.36,5.9),roof)
		slope.rotation.z=side*deg_to_rad(-23.0)
	P.box(n,at+Vector3(0,1.1,-2.53),Vector3(1.35,2.2,.12),wood)
	for x in [-2,2]:
		P.box(n,at+Vector3(x,1.9,-2.57),Vector3(.85,.8,.13),P.material(Color("#ffd08a"),.45))
	H.label(n,at+Vector3(0,4.8,0),title)
static func build(id:String,lite:bool)->Node3D:
	var r:=E.region(id)
	if r.is_empty():return null
	var forest:=id=="briarwood_commons"
	var n:=Node3D.new()
	n.name=id
	var floor_mat:=P.material(Color("#6e8b4c" if forest else "#9a9a76"))
	var dark:=P.material(Color("#48613e" if forest else "#77786b"))
	var leaf:=P.material(Color("#416c42"))
	var leaf_light:=P.material(Color("#8dac64"))
	var wood:=P.material(Color("#735039"))
	var wall:=P.material(Color("#c4b18a" if forest else "#b5b6ad"))
	var roof:=P.material(Color("#8f5142" if forest else "#536d85"))
	var trail:=P.material(Color("#b9a275"))
	var stone:=P.material(Color("#8b8a80"))
	L.solid(n,Vector3(0,-.35,0),Vector3(100,.7,60),floor_mat)
	for side in [-1,1]:
		L.solid(n,Vector3(0,1.2,side*30.35),Vector3(100,2.4,.7),dark)
		L.solid(n,Vector3(side*50.35,1.2,0),Vector3(.7,2.4,60),dark)
	P.box(n,Vector3(0,.035,0),Vector3(99,.07,4.8),trail)
	H.label(n,E.vector(r.arrival)+Vector3.UP*2.3,"Return west")
	H.label(n,E.vector(r.exit)+Vector3.UP*2.3,"Eastern road" if forest else "Beyond the surveyed ridge")
	for x in [-36,-13,14,38]:P.lantern(n,Vector3(x,0,3.7),lite)
	# Three distinct buildings, each has a named occupational purpose.
	if forest:
		cottage(n,Vector3(-26,0,17),wood,wall,roof,"Seed Store")
		cottage(n,Vector3(0,0,-18),wood,wall,roof,"Trail Map House")
		cottage(n,Vector3(26,0,17),wood,wall,roof,"Lantern Workshop")
		for i in (16 if lite else 32):
			var x:float=-45.0+float((i*13)%90)
			var z:float=(-1.0 if i%2==0 else 1.0)*(23.0+float(i%4))
			tree(n,Vector3(x,0,z),wood,leaf,leaf_light)
	else:
		cottage(n,Vector3(-25,0,17),wood,wall,roof,"Raven Road Archive")
		cottage(n,Vector3(27,0,17),wood,wall,roof,"Envoy Lodge")
		for x in [2.0,8.0]:
			for z in [-18,-15]:P.cylinder(n,Vector3(x,2.7,z),.25,.4,5.4,wood)
		P.box(n,Vector3(5,5.4,-16.5),Vector3(7,.35,4.8),wood)
		P.box(n,Vector3(5,7,-16.5),Vector3(7.4,.35,5.2),roof)
		H.label(n,Vector3(5,8.2,-16.5),"Falcon Lookout")
		for i in (10 if lite else 18):
			var x:float=-44.0+float((i*11)%88)
			var z:float=(-1.0 if i%2==0 else 1.0)*(24.0+float(i%3))
			P.cylinder(n,Vector3(x,.65,z),1.2,2.6,1.3,stone,7)
	for x in [-30,30]:
		for i in 3:
			P.box(n,Vector3(x+i*.85,.4,-15),Vector3(.75,.8,.75),wood)
			P.cylinder(n,Vector3(x+i*.85,.45,-17),.35,.42,.9,wood)
	# Main witnesses are fixed interaction anchors; decorative actors are separate.
	for site in r.sites:
		var at:=E.vector(site.at)
		if site.kind=="witness":W.actor(n,at,site.sheet,site.title)
		else:
			P.cylinder(n,at+Vector3(0,.6,0),.25,.4,1.2,stone)
			P.box(n,at+Vector3(0,1.4,0),Vector3(1.15,.55,.2),wood)
			H.label(n,at+Vector3.UP*2.05,site.title)
	var sprites:Array=["woodland_squirrel","fox_rowan","woodland_squirrel"] if forest else ["woodland_raven","woodland_falcon","owl_archivist"]
	for i in (3 if lite else 6):
		var x:float=-38+float(i)*13
		var z:float=11.8 if i%2==0 else -12.0
		W.actor(n,Vector3(x,0,z),sprites[i%3],["Traveler","Craft worker","Watch resident"][i%3])
	load("res://scripts/underroot/exterior_service_props.gd").build(n,id,lite)
	return n
