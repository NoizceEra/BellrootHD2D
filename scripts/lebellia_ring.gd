extends RefCounted
## Cardinal and diagonal crownlands. Gated, local-only maps, no server authority.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const IDS=["crown_north","crown_northeast","crown_southeast","crown_south","crown_southwest","crown_west","crown_northwest"]
const CYCLE=["crown_north","crown_northeast","lebellia_rootwalk","crown_southeast","crown_south","crown_southwest","crown_west","crown_northwest"]
const DATA={
	"crown_north":["Northwatch Highlands",Vector3(420,0,-110),"6f8c78","8d9bb5","Watchglass Tower","Aster","owl_wayfinder","Survey the boughs before the morning mist rolls in."],
	"crown_northeast":["Silvervine Cascades",Vector3(520,0,-110),"619389","a7ced0","Cascade Pavilion","Dewdrop","gatherer","Silvervine carries water to the city gardens."],
	"crown_southeast":["Goldenbough Fields",Vector3(520,0,230),"a6a05f","d7ac67","Harvest Granary","Marigold","farmer","Our harvest feeds the kitchens of the capital."],
	"crown_south":["Deepbark Hollow",Vector3(420,0,230),"706552","a78c70","Surveyor Station","Umber","npc_underroot_fen","The old survey charts describe roots reaching beneath the kingdom."],
	"crown_southwest":["Mossveil Grove",Vector3(320,0,230),"688355","b7ba83","Mossveil Sanctuary","Fernlet","turtle_talla","Some creatures only emerge when the bells are quiet."],
	"crown_west":["Amberway Crossing",Vector3(320,0,0),"9e9162","bd8c54","Caravan House","Saffron","merchant","Every road carries a story from another kingdom."],
	"crown_northwest":["Moonquill Woods",Vector3(320,0,-110),"7b809d","b1a4cc","Moonquill Scriptorium","Quill","owl_archivist","The old trees remember more than any written book."]
}
const SIZE=Vector2(48,36)
const CITY_GATES={"crown_north":Vector3(432,0,-63),"crown_west":Vector3(351,0,4),"crown_south":Vector3(432,0,63)}
const ROOTWALK_NORTH=Vector3(560,0,-13)
const ROOTWALK_SOUTH=Vector3(560,0,13)
const BRIDGE=Vector3(432,0,236)
const DUNGEON_DOORS={"crown_north":Vector3(430,0,-119),"crown_northeast":Vector3(530,0,-119),"crown_west":Vector3(330,0,-9),"crown_south":Vector3(430,0,221)}
const DUNGEON_NAMES={"crown_north":"Frostbell Spire","crown_northeast":"Silvervine Cistern","crown_west":"Amberdeep Reliquary","crown_south":"The Severed Root"}
static func bounds(id:String)->Rect2:
	var c:Vector3=DATA[id][1]
	return Rect2(Vector2(c.x,c.z)-SIZE/2,SIZE)
static func at(p:Vector3)->String:
	if not p.is_finite():return ""
	for id in IDS:
		if bounds(id).has_point(Vector2(p.x,p.z)):return id
	return ""
static func name_of(id:String)->String:return DATA[id][0]
static func gate(id:String,side:int)->Vector3:
	if id=="lebellia_rootwalk":return ROOTWALK_NORTH if side<0 else ROOTWALK_SOUTH
	return DATA[id][1]+Vector3(side*20,0,0)
static func citizen(id:String)->Vector3:return DATA[id][1]+Vector3(-4,0,6)
static func inner_gate(id:String)->Vector3:return DATA[id][1]+Vector3(0,0,13)
static func arrival(id:String,side:int)->Vector3:
	if id=="lebellia_rootwalk":return gate(id,side)+Vector3(0,0,-side*2.4)
	return gate(id,side)+Vector3(-side*2.4,0,0)
static func target(p:Vector3)->Dictionary:
	for id in CITY_GATES:
		if p.distance_to(CITY_GATES[id])<1.45:return {"name":name_of(id),"to":inner_gate(id)-Vector3(0,0,2.4)}
	var id:=at(p)
	if id=="":
		if p.distance_to(ROOTWALK_NORTH)<1.45:id="lebellia_rootwalk"
		elif p.distance_to(ROOTWALK_SOUTH)<1.45:id="lebellia_rootwalk"
		else:return {}
	var i:=CYCLE.find(id)
	for side in [-1,1]:
		if p.distance_to(gate(id,side))<1.45:
			var next:String=CYCLE[posmod(i+side,CYCLE.size())]
			return {"name":"Heartroot Walk" if next=="lebellia_rootwalk" else name_of(next),"to":arrival(next,-side)}
	if CITY_GATES.has(id) and p.distance_to(inner_gate(id))<1.45:
		var dest:Vector3=CITY_GATES[id]
		var v:Vector3=(Vector3(420,0,0)-dest).normalized()
		return {"name":"Lebellia","to":dest+v*2.4}
	return {}
static func prompt(game:Node)->String:
	if not load("res://scripts/lebellia_outskirts.gd").ready(game):return ""
	var p:Vector3=game.player.global_position
	var t:=target(p)
	if not t.is_empty():return "[E]  Travel to "+t.name
	if p.distance_to(BRIDGE)<1.4:
		if int(game.flags.dungeons.get("severedroot",0))==0:return "Survey seal - conquer The Severed Root"
		return "[E]  Descend to Lower Survey Landing" if game.underroot_route_allowed() else "[E]  Consult the Northwatch survey desk"
	var id:=at(p)
	if id!="" and p.distance_to(citizen(id))<1.2:return "[E]  Speak to "+DATA[id][5]
	if id!="":return load("res://scripts/lebellia_ring_community.gd").prompt(game,id,DATA[id][1])
	return ""
static func interact(game:Node)->bool:
	if not load("res://scripts/lebellia_outskirts.gd").ready(game):return false
	var p:Vector3=game.player.global_position
	var t:=target(p)
	if not t.is_empty():
		load("res://scripts/lebellia.gd").move(game,t.to)
		return true
	if p.distance_to(BRIDGE)<1.4:
		if int(game.flags.dungeons.get("severedroot",0))==0:game.say("The survey seal is dormant.")
		elif game.underroot_route_allowed():game.underroot_route("underroot_landing")
		else:
			var l=load("res://scripts/lebellia.gd")
			var desk:Dictionary=l.npc("watch")
			l.move(game,l.at(desk.x,desk.z))
		return true
	var id:=at(p)
	if id!="" and p.distance_to(citizen(id))<1.2:
		game.say(DATA[id][5]+": "+DATA[id][7])
		return true
	if id!="":return load("res://scripts/lebellia_ring_community.gd").interact(game,id,DATA[id][1])
	return false
static func city_markers(world:Node)->void:
	var n:=Node3D.new();n.name="CrownlandGates";world.add_child(n)
	var o=load("res://scripts/lebellia_outskirts.gd")
	for id in CITY_GATES:o.marker(n,CITY_GATES[id],name_of(id))
static func rootwalk_markers(root:Node3D)->void:
	var o=load("res://scripts/lebellia_outskirts.gd")
	o.marker(root,ROOTWALK_NORTH,name_of("crown_northeast"))
	o.marker(root,ROOTWALK_SOUTH,name_of("crown_southeast"))
static func build(world:Node,id:String,lite:bool)->void:
	var r:Array=DATA[id]
	var c:Vector3=r[1]
	var root:=Node3D.new();root.name="Crownland_"+id;world.add_child(root)
	var land:=P.material(Color(r[2]));var stone:=P.material(Color("7c6651"));var accent:=P.material(Color(r[3]));var leaf:=P.material(Color("789955"))
	P.box(root,c+Vector3(0,-.55,0),Vector3(48,1.1,36),land)
	P.box(root,c+Vector3(0,.02,0),Vector3(46,.04,4.6),accent)
	P.box(root,c+Vector3(0,.021,7),Vector3(3,.042,14),accent)
	for x in [-23.8,23.8]:
		P.box(root,c+Vector3(x,.65,0),Vector3(.4,1.3,36),stone);world._collider(c+Vector3(x,1,0),Vector3(.4,2,36))
	for z in [-17.8,17.8]:
		P.box(root,c+Vector3(0,.65,z),Vector3(48,1.3,.4),stone);world._collider(c+Vector3(0,1,z),Vector3(48,2,.4))
	var o=load("res://scripts/lebellia_outskirts.gd")
	var i:=CYCLE.find(id)
	for side in [-1,1]:
		var other:String=CYCLE[posmod(i+side,CYCLE.size())]
		o.marker(root,gate(id,side),"Heartroot Walk" if other=="lebellia_rootwalk" else name_of(other))
	if CITY_GATES.has(id):o.marker(root,inner_gate(id),"Lebellia")
	if DUNGEON_DOORS.has(id):o.marker(root,DUNGEON_DOORS[id],DUNGEON_NAMES[id])
	if id=="crown_south":o.marker(root,BRIDGE,"Underroot Survey Seal")
	var hall:=Node3D.new();hall.name="CrownlandHall";hall.position=c+Vector3(0,0,-10);root.add_child(hall)
	P.box(hall,Vector3(0,1.6,0),Vector3(8,3.2,5),stone)
	world._collider(hall.position+Vector3(0,1.6,0),Vector3(8,3.2,5))
	match id:
		"crown_north":
			P.cylinder(hall,Vector3(0,4.3,0),1.7,1.9,2.2,stone,10);P.cylinder(hall,Vector3(0,6,0),.08,2.1,1.2,accent,10)
		"crown_northeast":
			for j in 5:
				var a:float=-PI/2+(j+.5)*PI/5
				var rib:=P.box(hall,Vector3(sin(a)*3.5,3.3+cos(a)*1.8,0),Vector3(1.65,.2,5),accent);rib.rotation.z=-a
		"crown_southeast":
			for x in [-2.6,0,2.6]:
				var roof:=PrismMesh.new();roof.size=Vector3(5,2.2,2.5)
				P.mesh(hall,roof,Vector3(x,4.3,0),accent).rotation.y=PI/2
		"crown_south":
			for j in 3:P.box(hall,Vector3(0,3.5+j*.6,0),Vector3(7-j*1.7,.6,4.7-j*1.1),accent)
		"crown_southwest":
			P.cylinder(hall,Vector3(0,4.0,0),2.7,3.6,1.6,leaf,10);P.cylinder(hall,Vector3(0,5.2,0),.08,2.7,.9,accent,10)
		"crown_west":
			for x in [-2,2]:
				var roof:=PrismMesh.new();roof.size=Vector3(5,2.3,4)
				P.mesh(hall,roof,Vector3(x,4.35,0),accent).rotation.y=PI/2
		"crown_northwest":
			var roof:=PrismMesh.new();roof.size=Vector3(5,2.2,8)
			P.mesh(hall,roof,Vector3(0,4.3,0),accent).rotation.y=PI/2
			for x in [-2.9,2.9]:P.cylinder(hall,Vector3(x,4.8,0),.05,.9,2.4,accent,8)
	o.label(hall,Vector3(0,.5,2.7),r[4])
	for x in [-15,-9,9,15]:
		for z in [-12,10]:
			if DUNGEON_DOORS.has(id) and (c+Vector3(x,0,z)).distance_to(DUNGEON_DOORS[id])<4:continue
			P.cylinder(root,c+Vector3(x,.25,z),.65,.8,.5,stone,8)
			for j in (2 if lite else 4):
				P.cylinder(root,c+Vector3(x-.35+j*.23,.65,z),.045,.08,.6,leaf,6)
				P.cylinder(root,c+Vector3(x-.35+j*.23,1,z),.05,.17,.12,accent,7)
	for x in [-12,12]:
		var points:Array[Vector3]=[c+Vector3(x,0,-16),c+Vector3(x+1,3,-8),c+Vector3(x,5,0),c+Vector3(x-1,3,9),c+Vector3(x,0,16)]
		var rr:Array[float]=[.65,.45,.3,.35,.23]
		load("res://scripts/lebellia_landmarks.gd").tube(root,points,rr,stone)
	# Distinct regional landscape vignettes; avoid the road, gate and citizen coordinates.
	var vignette:=Node3D.new();vignette.name="RegionalVista";vignette.position=c+Vector3(6,0,8);root.add_child(vignette)
	match id:
		"crown_north":
			P.cylinder(vignette,Vector3(0,.35,0),.8,1.0,.7,stone,10)
			P.cylinder(vignette,Vector3(0,1.25,0),.11,.18,1.2,stone,8)
			var scope:=P.cylinder(vignette,Vector3(0,2.0,0),.23,.32,1.65,accent,10);scope.rotation.z=-.87
		"crown_northeast":
			P.box(vignette,Vector3(0,1.2,-.5),Vector3(2.1,2.4,.6),stone)
			for j in (3 if lite else 5):
				var x:float=-.8+j*(.8 if lite else .4)
				P.box(vignette,Vector3(x,1.15,-.12),Vector3(.27,2.25,.09),accent)
			P.cylinder(vignette,Vector3(0,.13,.3),1.35,1.5,.26,stone,12)
			P.cylinder(vignette,Vector3(0,.28,.3),1.13,1.13,.04,accent,12)
		"crown_southeast":
			for x in [-.85,.85]:
				P.box(vignette,Vector3(x,.27,0),Vector3(1.1,.54,.9),stone)
				for j in (3 if lite else 6):
					P.cylinder(vignette,Vector3(x-.33+j*.13,.77,0),.055,.07,.8,accent,6)
			P.box(vignette,Vector3(0,.28,1),Vector3(.7,.56,.7),stone)
		"crown_south":
			for x in [-.7,.7]:
				P.cylinder(vignette,Vector3(x,1.0,0),.18,.31,2.0,stone,7)
				P.box(vignette,Vector3(x,1.65,.23),Vector3(.21,.42,.07),accent)
			P.box(vignette,Vector3(0,2.1,0),Vector3(1.95,.22,.46),stone)
			P.box(vignette,Vector3(0,1.4,0),Vector3(.48,.48,.12),accent)
		"crown_southwest":
			for x in [-.9,.9]:
				P.cylinder(vignette,Vector3(x,.15,0),.62,.73,.30,stone,9)
				for j in (2 if lite else 4):
					var a:float=TAU*j/4.0
					P.cylinder(vignette,Vector3(x+cos(a)*.29,.52,sin(a)*.29),.09,.12,.44,leaf,7)
					P.cylinder(vignette,Vector3(x+cos(a)*.29,.78,sin(a)*.29),.03,.25,.14,accent,8)
		"crown_west":
			P.box(vignette,Vector3(0,.72,0),Vector3(1.75,.72,1.0),stone)
			for x in [-.65,.65]:
				for z in [-.63,.63]:
					var wheel:=P.cylinder(vignette,Vector3(x,.36,z),.36,.36,.14,accent,10);wheel.rotation.x=PI/2
			P.box(vignette,Vector3(0,1.42,0),Vector3(1.82,.15,1.08),accent)
			for x in [-.7,.7]:P.cylinder(vignette,Vector3(x,1.1,0),.05,.07,.65,stone,6)
		"crown_northwest":
			for x in [-.75,.75]:
				P.box(vignette,Vector3(x,.72,0),Vector3(.95,1.44,.65),stone)
				for y in [.28,.71,1.14]:P.box(vignette,Vector3(x,y,.34),Vector3(.87,.12,.08),accent)
			P.box(vignette,Vector3(0,.25,.8),Vector3(.62,.5,.5),stone)
	var actor:=Sprite3D.new();actor.name="CrownlandCitizen";actor.position=citizen(id)
	actor.texture=load("res://art/crownlands/"+id+".png")
	actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET);actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED;actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	root.add_child(actor);o.label(root,citizen(id),r[5])
	preload("res://scripts/capital_species_3d.gd").attach(actor,id)
	load("res://scripts/lebellia_ring_community.gd").build(root,id,c,lite)
