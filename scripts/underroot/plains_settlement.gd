extends RefCounted
## Campaign-only walk-in civic services. No progression, currency or online authority.
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const Chapter=preload("res://scripts/underroot/plains_chapter.gd")
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const Hero=preload("res://scripts/hero.gd")
const Lore=preload("res://scripts/lore.gd")
const ROOMS={
	"great_plains_frontier":{"rest":Vector3(-19,0,-10),"archive":Vector3(12,0,-10)},
	"great_plains_windgrass":{"rest":Vector3(-16,0,-12),"archive":Vector3(18,0,-12)}}
const PEOPLE={
	"great_plains_frontier":{
		"briar":{"name":"Briar • Hearth Steward","sheet":"fox_rowan_base","at":Vector3(-24,0,-8),"speech":"We leave a bench for the next traveler. A warm meal and a quiet hearth belong on every long road."},
		"mapkeeper":{"name":"Owl Mapkeeper","sheet":"owl_archivist","at":Vector3(17,0,-8),"speech":"We mark the roads that have been surveyed. An empty space on the map is a question, not an answer."},
		"envoy":{"name":"Turtle Quartermaster","sheet":"turtle_talla","at":Vector3(-8,0,15),"speech":"I carry supplies from the interior. The same patient hands that keep the roots safe help keep these roads supplied."}},
	"great_plains_windgrass":{
		"reed":{"name":"Reed • Shelter Keeper","sheet":"fox_rowan_woodland_flowers_sword","at":Vector3(-21,0,-10),"speech":"Couriers share this shelter when the wind rises. Leave your boots by the mat and take your time."},
		"quill":{"name":"Quill • Report Clerk","sheet":"fox_rowan_festival_circlet_crook","at":Vector3(23,0,-10),"speech":"Aster brings the western reports. I keep them beside the owl observations so the waystation can compare the records."},
		"signal":{"name":"Owl Signal Reader","sheet":"owl_archivist","at":Vector3(9,0,-10),"speech":"A steady light means the post is ready. We record changes, but we do not guess why a signal changes."}}}
static func region(pos:Vector3)->String:
	return F.ID if F.holds(pos) else W.ID if W.holds(pos) else ""
static func center(id:String)->Vector3:return F.CENTER if id==F.ID else W.CENTER
static func eligible(flags:Dictionary,id:String)->bool:
	return F.eligible(flags) if id==F.ID else W.eligible(flags) if id==W.ID else false
static func point(id:String,kind:String)->Vector3:return center(id)+ROOMS[id][kind]+Vector3(0,0,-2.65)
static func nearby(flags:Dictionary,pos:Vector3)->Dictionary:
	var id:=region(pos)
	if not eligible(flags,id):return {}
	for kind in ROOMS[id]:
		if pos.distance_to(point(id,kind))<=1.35:
			return {"kind":kind,"name":"Rest at the hearth" if kind=="rest" else "Read the route archive"}
	for key in PEOPLE[id]:
		var person:Dictionary=PEOPLE[id][key]
		if pos.distance_to(center(id)+person.at)<=1.35:
			## Settlement neighbours carry an oral history; the caller
			## records it in flags.testimonies on first talk (ch45).
			var voice:String="plains-"+key
			return {"kind":"person","key":key,"name":person.name,"speech":person.speech,"voice":voice if Lore.VOICES.has(voice) else ""}
	return {}
static func archive(flags:Dictionary)->String:
	var done:=Chapter.records(flags)
	var next:=Chapter.next_id(flags)
	return "Great Plains reports: %d/7. " % done.size()+("The route is complete." if next=="" else "Next: "+Chapter.task(next)+".")+" The archive reflects your recorded journey; no report is added here. Optional watch duties are listed in Expeditions."
static func room(n:Node3D,id:String,kind:String,lite:bool)->void:
	var root:=Node3D.new()
	root.name="PlainsRoom_"+kind
	n.add_child(root)
	root.position=ROOMS[id][kind]
	var wall:=H.tex("wood",Color("#ad8053"),Vector3(2,2,1))
	var floor_mat:=H.tex("stone",Color("#d4b98b"),Vector3(3,2,1))
	var trim:=P.material(Color("#65442c"))
	var cloth:=P.material(Color("#b66a4b") if kind=="rest" else Color("#71908a"))
	var gold:=P.material(Color("#e7ba6a"),.25)
	P.box(root,Vector3(0,.035,-2.35),Vector3(7.6,.07,4.7),floor_mat)
	P.box(root,Vector3(0,.08,-1.5),Vector3(2.8,.035,2.8),cloth)
	for side in [-1,1]:
		L.solid(root,Vector3(side*3.65,1.1,-2.3),Vector3(.3,2.2,4.6),wall)
		L.solid(root,Vector3(side*2.6,1.05,-.15),Vector3(2.1,2.1,.3),wall)
		P.box(root,Vector3(side*2.55,.10,.9),Vector3(1.8,.12,1.7),floor_mat)
		# Furnishings remain outside the clear center aisle.
		if kind=="rest":
			L.solid(root,Vector3(side*2.55,.32,-2.4),Vector3(1.15,.64,2.6),trim)
			P.box(root,Vector3(side*2.55,.72,-2.4),Vector3(1.09,.16,2.4),cloth)
			P.box(root,Vector3(side*2.55,.86,-3.15),Vector3(.85,.15,.62),floor_mat)
		else:
			L.solid(root,Vector3(side*2.8,.85,-2.6),Vector3(.72,1.7,2.6),trim)
			for row in (2 if lite else 3):
				for slot in 4:
					P.box(root,Vector3(side*2.36,.38+row*.49,-3.45+slot*.52),Vector3(.28,.29,.32),cloth if slot%2 else gold)
	L.solid(root,Vector3(0,1.15,-4.65),Vector3(7.6,2.3,.3),wall)
	P.box(root,Vector3(0,2.25,-.15),Vector3(3.1,.35,.4),trim)
	P.box(root,Vector3(0,.55,-4.05),Vector3(2.0,1.1,.65),trim)
	P.box(root,Vector3(0,1.16,-4.05),Vector3(2.12,.14,.72),gold)
	if kind=="rest":
		P.cylinder(root,Vector3(0,1.38,-4.05),.35,.42,.32,P.material(Color("#ffb462"),.8))
	else:
		for i in 3:P.box(root,Vector3(-.6+i*.6,1.30,-4.05),Vector3(.42,.12,.45),cloth)
	H.label(root,Vector3(0,2.8,.4),"Hearth Hall" if kind=="rest" else "Route Archive")
	H.label(root,Vector3(0,1.7,-3.8),"Rest • HP / MP" if kind=="rest" else "Recorded reports")
	P.lantern(root,Vector3(-3.0,0,.6),true)
	P.lantern(root,Vector3(3.0,0,.6),true)
static func build(n:Node3D,id:String,lite:bool)->void:
	var group:=Node3D.new()
	group.name="PlainsSettlement"
	n.add_child(group)
	for kind in ROOMS[id]:room(group,id,kind,lite)
	for key in PEOPLE[id]:
		var person:Dictionary=PEOPLE[id][key]
		var sprite:=Sprite3D.new()
		sprite.name="Resident_"+key
		sprite.position=person.at+Vector3.UP*1.05
		sprite.texture=Hero.sheet_frame(person.sheet,0,0)
		sprite.pixel_size=.0125
		sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		group.add_child(sprite)
		H.label(group,person.at+Vector3.UP*2.45,person.name)
	# Non-colliding approach markers, identical in both detail modes.
	for kind in ROOMS[id]:
		var at:Vector3=ROOMS[id][kind]
		for i in 3:P.box(group,at+Vector3(0,.055,1.4+i*.75),Vector3(2.8,.045,.4),P.material(Color("#d8b67c")))
static func animate(root:Node3D,id:String,player_at:Vector3,reduced:bool)->void:
	var group:=root.find_child("PlainsSettlement",true,false)
	if not is_instance_valid(group):return
	for key in PEOPLE[id]:
		var sprite:=group.get_node_or_null("Resident_"+key) as Sprite3D
		if not is_instance_valid(sprite):continue
		var delta:=player_at-sprite.global_position
		var direction:=Pixel.dir_from(Vector2(delta.x,delta.z)) if delta.length()<5.0 else 0
		var frame:=0 if reduced else int(Time.get_ticks_msec()/350)%4
		var pose:="%d:%d" % [direction,frame]
		if sprite.get_meta("pose","")!=pose:
			sprite.texture=Hero.sheet_frame(PEOPLE[id][key].sheet,direction,frame)
			sprite.set_meta("pose",pose)
