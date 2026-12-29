extends RefCounted
## Three distinct capital outskirts, individually streamed. Local travel only.
const P=preload("res://scripts/underroot/props.gd")
const H=preload("res://scripts/hero.gd")
const LAYOUT={
 "lebellia_rootwalk":{"name":"Heartroot Walk","centre":Vector3(560,0,0),"palette":["6e925d","9c7a55","d6bc81","64864f"],"hall":"Rootwarden Lodge","person":"Briar","sheet":"rootwarden","line":"These roots carry the life of the capital far beyond its walls."},
 "lebellia_silkterrace":{"name":"Silkweaver Terrace","centre":Vector3(620,0,0),"palette":["829d76","8d6a85","d7c2a4","8b80a9"],"hall":"Silkloom House","person":"Thimble","sheet":"silkweaver","line":"We weave gifts for the travelers who pass through the capital."},
 "lebellia_orchard":{"name":"Crownseed Orchards","centre":Vector3(680,0,0),"palette":["8da064","b08b54","efd49a","74974b"],"hall":"Crownseed Granary","person":"Pippin","sheet":"orchardkeeper","line":"The fruit of the outer gardens feeds the inner kingdom."}
}
const IDS=["lebellia_rootwalk","lebellia_silkterrace","lebellia_orchard"]
const SIZE:=Vector2(48,36)
const CAPITAL_GATE:=Vector3(489.0,0,0)
static func bounds(id:String)->Rect2:
	var c:Vector3=LAYOUT[id].centre
	return Rect2(Vector2(c.x,c.z)-SIZE*.5,SIZE)
# Layout IDs and coordinates are immutable authored constants. Cache only
# rectangles, never the result for a player or a quest/stream state. The
# original ordered has_point predicate decides every inside-fence query.
static var _at_rects: Array[Rect2] = []
static var _at_union := Rect2()
static func _ensure_at_rects()->void:
	if not _at_rects.is_empty():return
	for id in IDS:
		var box:=bounds(id)
		_at_union=box if _at_rects.is_empty() else _at_union.merge(box)
		_at_rects.append(box)
	# Grow outward solely for rejection safety (including float edge rounding).
	_at_union=_at_union.grow(1.0)
static func at(p:Vector3)->String:
	if not is_finite(p.x) or not is_finite(p.z):return ""
	if _at_rects.is_empty():_ensure_at_rects()
	var point:=Vector2(p.x,p.z)
	if not _at_union.has_point(point):return ""
	for i in _at_rects.size():
		if _at_rects[i].has_point(point):return IDS[i]
	return ""
static func gate(id:String,side:int)->Vector3:
	return LAYOUT[id].centre+Vector3(side*20.0,0,0)
static func citizen(id:String)->Vector3:return LAYOUT[id].centre+Vector3(0,0,6)
static func name_of(id:String)->String:return LAYOUT[id].name
static func target(p:Vector3)->Dictionary:
	if p.distance_to(CAPITAL_GATE)<1.5:return {"name":LAYOUT[IDS[0]].name,"to":gate(IDS[0],-1)+Vector3(2.2,0,0)}
	var id:=at(p)
	if id=="":return {}
	var i:=IDS.find(id)
	if p.distance_to(gate(id,-1))<1.5:
		return {"name":"Lebellia","to":CAPITAL_GATE-Vector3(2.2,0,0)} if i==0 else {"name":LAYOUT[IDS[i-1]].name,"to":gate(IDS[i-1],1)-Vector3(2.2,0,0)}
	if p.distance_to(gate(id,1))<1.5 and i<IDS.size()-1:
		return {"name":LAYOUT[IDS[i+1]].name,"to":gate(IDS[i+1],-1)+Vector3(2.2,0,0)}
	return {}
static func ready(game:Node)->bool:
	if not game.started or not game.player.alive or game.in_combat() or game.dungeon.inside():return false
	var presence:Node=game.shared_presence
	return not is_instance_valid(presence) or not (presence.qa_expedition or presence.home_active() or presence.housing_pending)
static func prompt(game:Node)->String:
	if not ready(game):return ""
	var p:Vector3=game.player.global_position
	var t:=target(p)
	if not t.is_empty():return "[E]  Travel to "+t.name
	var id:=at(p)
	if id!="" and game.world.region_stream.live.has(id) and p.distance_to(citizen(id))<1.25:return "[E]  Speak to "+LAYOUT[id].person
	if id!="":return load("res://scripts/lebellia_ring_community.gd").prompt(game,id,LAYOUT[id].centre)
	return ""
static func interact(game:Node)->bool:
	if not ready(game):return false
	var p:Vector3=game.player.global_position
	var t:=target(p)
	if not t.is_empty():
		# Existing capital movement owns disconnect, save and rollback.
		load("res://scripts/lebellia.gd").move(game,t.to)
		return true
	var id:=at(p)
	if id!="" and game.world.region_stream.live.has(id) and p.distance_to(citizen(id))<1.25:
		game.say(LAYOUT[id].person+": "+LAYOUT[id].line)
		return true
	if id!="":return load("res://scripts/lebellia_ring_community.gd").interact(game,id,LAYOUT[id].centre)
	return false
static func label(parent:Node3D,at:Vector3,value:String)->void:
	var l:=Label3D.new();l.text=value;l.position=at+Vector3(0,2.5,0);l.font_size=32;l.pixel_size=.006
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.visibility_range_end=13
	parent.add_child(l)
static func marker(parent:Node3D,pos:Vector3,value:String)->void:
	var stone:=P.material(Color("a99676"))
	var gold:=P.material(Color("e5c983"))
	for z in [-1.0,1.0]:P.cylinder(parent,pos+Vector3(0,1.4,z),.11,.18,2.8,stone,8)
	P.box(parent,pos+Vector3(0,2.8,0),Vector3(.35,.28,2.4),gold)
	P.box(parent,pos+Vector3(0,.035,0),Vector3(1.7,.07,2.1),gold)
	# Pennants, a hanging lantern and planted bases. Emissive only, no light.
	var cloth:=P.material(Color("b9584c"));var wood:=P.material(Color("6b4a36"))
	var leaf:=P.material(Color("6f9a4c"));var glow:=P.material(Color("ffd27d"),1.0)
	P.box(parent,pos+Vector3(0,2.52,0),Vector3(.04,.3,.04),wood)
	P.box(parent,pos+Vector3(0,2.26,0),Vector3(.24,.28,.24),glow)
	P.box(parent,pos+Vector3(0,2.43,0),Vector3(.32,.06,.32),wood)
	for z in [-1.0,1.0]:
		P.box(parent,pos+Vector3(0,2.3,z*1.27),Vector3(.05,.8,.34),cloth)
		P.box(parent,pos+Vector3(0,2.72,z*1.24),Vector3(.09,.07,.46),wood)
		P.box(parent,pos+Vector3(0,.2,z*1.45),Vector3(.62,.4,.62),stone)
		P.cylinder(parent,pos+Vector3(0,.55,z*1.45),.14,.36,.36,leaf,7)
		P.cylinder(parent,pos+Vector3(0,.8,z*1.45),.04,.14,.16,cloth,6)
	label(parent,pos+Vector3(0,.7,0),value)
static func capital_marker(world:Node)->void:
	var n:=Node3D.new();n.name="CapitalOutskirtsGate";world.add_child(n)
	marker(n,CAPITAL_GATE,"Heartroot Walk")
	preload("res://scripts/static_batch.gd").merge(n)
static func hall(world:Node,root:Node3D,id:String,c:Vector3,mats:Array)->void:
	var data:Dictionary=LAYOUT[id]
	var b:=Node3D.new();b.name="UniqueHall";b.position=c+Vector3(0,0,-10)
	root.add_child(b)
	P.box(b,Vector3(0,1.65,0),Vector3(9.0,3.3,6.0),mats[1])
	world._collider(c+Vector3(0,1.65,-10),Vector3(9.0,3.3,6.0))
	var gold:Material=mats[2]
	P.box(b,Vector3(0,.20,0),Vector3(9,.4,6),gold)
	match id:
		"lebellia_rootwalk":
			var roof:=PrismMesh.new();roof.size=Vector3(6,2.8,9)
			P.mesh(b,roof,Vector3(0,4.7,0),mats[3]).rotation.y=PI/2
			for x in [-3.4,3.4]:
				P.cylinder(b,Vector3(x,4.3,-1.5),.65,.85,2.0,mats[1],8)
				P.cylinder(b,Vector3(x,5.8,-1.5),.06,1.0,1.0,mats[3],8)
		"lebellia_silkterrace":
			for j in 5:
				var a:float=-PI*.5+(j+.5)*PI/5
				var rib:=P.box(b,Vector3(sin(a)*3.7,3.45+cos(a)*2,0),Vector3(1.8,.16,6),mats[3])
				rib.rotation.z=-a
			P.box(b,Vector3(0,5.5,0),Vector3(.25,.18,6),gold)
		"lebellia_orchard":
			for x in [-2.7,0,2.7]:
				var r:=PrismMesh.new();r.size=Vector3(6,2.0,2.6)
				P.mesh(b,r,Vector3(x,4.3,0),mats[3]).rotation.y=PI/2
			P.cylinder(b,Vector3(3.4,4.4,-1.4),.58,.64,2.2,mats[1],8)
			P.cylinder(b,Vector3(3.4,5.85,-1.4),.07,.82,.7,gold,8)
	label(b,Vector3(0,.5,3.3),data.hall)
static func build(world:Node,id:String,lite:bool)->void:
	var d:Dictionary=LAYOUT[id]
	var c:Vector3=d.centre
	var root:=Node3D.new();root.name="Outskirts_"+id;world.add_child(root)
	var mats:Array=[]
	for col in d.palette:mats.append(P.material(Color(col)))
	P.box(root,c+Vector3(0,-.55,0),Vector3(48,1.1,36),mats[0])
	P.box(root,c+Vector3(0,.018,0),Vector3(46,.036,4.6),mats[2])
	for x in [-23.8,23.8]:
		P.box(root,c+Vector3(x,.65,0),Vector3(.4,1.3,36),mats[1])
		world._collider(c+Vector3(x,1,0),Vector3(.4,2,36))
	for z in [-17.8,17.8]:
		P.box(root,c+Vector3(0,.65,z),Vector3(48,1.3,.4),mats[1])
		world._collider(c+Vector3(0,1,z),Vector3(48,2,.4))
	hall(world,root,id,c,mats)
	var i:=IDS.find(id)
	marker(root,gate(id,-1),"Lebellia" if i==0 else LAYOUT[IDS[i-1]].name)
	if i<IDS.size()-1:marker(root,gate(id,1),LAYOUT[IDS[i+1]].name)
	# Small domestic workspaces, regional planting, and high root arches.
	for x in [-14.0,-7.0,7.0,14.0]:
		for z in [-10.0,10.0]:
			if absf(x)==14.0:
				preload("res://scripts/lebellia_environment.gd").prop(root,"flower_planter",c+Vector3(x,0,z),.85)
				continue
			P.box(root,c+Vector3(x,.14,z),Vector3(2.3,.28,1.65),mats[1])
			for j in (2 if lite else 4):
				var dx:float=-.66+j*.44
				P.cylinder(root,c+Vector3(x+dx,.50,z),.05,.10,.65,mats[3],6)
				P.cylinder(root,c+Vector3(x+dx,.85,z),.10,.25,.20,mats[2],7)
	# Original Blender worksite meshes in the existing occupation pockets.
	preload("res://scripts/lebellia_environment.gd").outer(root,id,c,lite)

	for x in [-22.6,22.6]:
		var pts:Array[Vector3]=[c+Vector3(x,0,-16),c+Vector3(x+.4,1.3,-11),c+Vector3(x+.6,2.5,-5),c+Vector3(x,2.3,4),c+Vector3(x-.5,1.1,12),c+Vector3(x,0,16)]
		var radii:Array[float]=[.7,.52,.43,.36,.35,.25]
		load("res://scripts/lebellia_landmarks.gd").tube(root,pts,radii,mats[1])
	var actor:=Sprite3D.new();actor.name="OutskirtsCitizen";actor.position=citizen(id)
	actor.texture=load("res://art/capital_outskirts/"+d.sheet+".png")
	actor.pixel_size=H.PIXEL;actor.offset=Vector2(0,H.CELL/2.0-H.FEET)
	actor.billboard=BaseMaterial3D.BILLBOARD_ENABLED;actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	root.add_child(actor)
	preload("res://scripts/capital_species_3d.gd").attach(actor,str(d.sheet))
	label(root,citizen(id),d.person)
	if id=="lebellia_rootwalk":load("res://scripts/lebellia_ring.gd").rootwalk_markers(root)
	load("res://scripts/lebellia_ring_community.gd").build(root,id,c,lite)
	var batch=preload("res://scripts/static_batch.gd")
	batch.merge(root.get_node("UniqueHall"));batch.merge(root)
