extends Node3D
## Cosmetic local fauna. One bounded group per streamed settlement.
const P:=preload("res://scripts/underroot/props.gd")
const CENTRES:={"lebellia":Vector3(420,0,0),"willowmere":Vector3(-100,0,-75),"cloudgrove":Vector3(30,0,-170),"underroot":Vector3.ZERO}
const ORIGINS:={
 "lebellia":[Vector3(-17,0,19),Vector3(17,0,19),Vector3(-38,0,18)],
 "willowmere":[Vector3(-12,.2,9),Vector3(12,.2,11),Vector3(-14,.2,12)],
 "cloudgrove":[Vector3(-54,1.2,-3),Vector3(26,1.3,1),Vector3(74,1.3,1)],
 "underroot":[Vector3(-17,.2,10),Vector3(-3,.2,10.5),Vector3(17,.2,10)]
}
var region:=""
var viewer:Node3D
var hud:Node
var clock:=0.0
var accumulator:=0.0
var actors:Array[Node3D]=[]

static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	if not ORIGINS.has(id):return null
	var name_id:="RegionalFauna_"+id
	var found:=parent.get_node_or_null(name_id) as Node3D
	if found!=null:return found
	var group=load("res://scripts/settlement_fauna.gd").new()
	group.name=name_id
	group.region=id
	group.position=CENTRES[id]
	group.viewer=player
	group.hud=options
	parent.add_child(group)
	group.populate(lite)
	group.set_process(is_instance_valid(player))
	return group

func _sphere(parent:Node3D,at:Vector3,size:Vector3,mat:Material)->MeshInstance3D:
	var mesh:=SphereMesh.new()
	mesh.radius=.5
	mesh.height=1
	mesh.radial_segments=6
	mesh.rings=3
	var node:=P.mesh(parent,mesh,at,mat)
	node.scale=size
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func populate(lite:bool)->void:
	var palette:Dictionary={
		"lebellia":[Color("b49b70"),Color("e1bf77"),Color("5d7778")],
		"willowmere":[Color("57756a"),Color("b9dab7"),Color("c5a96c")],
		"cloudgrove":[Color("8bb5d5"),Color("d8c9f1"),Color("f2dfa2")],
		"underroot":[Color("42565b"),Color("7fd8be"),Color("dca764")]
	}
	var colors:Array=palette[region]
	var body:=P.material(colors[0])
	var wing:=P.material(colors[1],.4 if region=="underroot" else 0.0)
	var accent:=P.material(colors[2])
	for i in (2 if lite else 3):
		var a:=Node3D.new()
		a.name="Critter_%02d"%i
		add_child(a)
		actors.append(a)
		a.position=ORIGINS[region][i]
		match region:
			"lebellia":
				# Courtyard finch: distinct body, head, beak and angled tail.
				_sphere(a,Vector3(0,.14,0),Vector3(.23,.27,.35),body)
				_sphere(a,Vector3(0,.29,.12),Vector3(.19,.19,.19),accent)
				var beak:=P.box(a,Vector3(0,.28,.24),Vector3(.075,.055,.12),accent)
				beak.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_sphere(a,Vector3(0,.18,-.22),Vector3(.13,.10,.27),wing)
				for side in [-1,1]:_sphere(a,Vector3(side*.10,.15,0),Vector3(.13,.12,.27),wing)
			"willowmere":
				# Pond skater: narrow body and six long water-touching legs.
				_sphere(a,Vector3(0,.08,0),Vector3(.10,.10,.27),body)
				for side in [-1,1]:
					for z in [-.10,0.0,.10]:
						var leg:=P.box(a,Vector3(side*.15,.035,z),Vector3(.29,.018,.024),accent)
						leg.rotation.y=side*z*2
						leg.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"cloudgrove":
				# Drift moth: four broad wing lobes and a slender body.
				_sphere(a,Vector3.ZERO,Vector3(.10,.12,.30),accent)
				for side in [-1,1]:
					_sphere(a,Vector3(side*.20,0,.07),Vector3(.37,.075,.25),wing)
					_sphere(a,Vector3(side*.14,0,-.13),Vector3(.25,.055,.22),body)
			"underroot":
				# Lantern beetle: glowing dorsal spots, hard shell and short antennae.
				_sphere(a,Vector3(0,.10,0),Vector3(.30,.21,.35),body)
				_sphere(a,Vector3(0,.12,.17),Vector3(.13,.12,.14),body)
				for side in [-1,1]:
					_sphere(a,Vector3(side*.07,.19,-.03),Vector3(.10,.045,.15),wing)
					var antenna:=P.box(a,Vector3(side*.07,.18,.23),Vector3(.025,.12,.025),accent)
					antenna.rotation.z=side*.3
					antenna.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Critters are <0.4 m and only animate within 25 m of the viewer
	# (_process gate), so range-cull every part well past legibility:
	# 48 m standard / 32 m Lite (+6 margin), shadow already off.
	# Named script root is never StaticBatch-merged, so the range
	# cannot block batching (settlement attach precedent, #252).
	for m in find_children("*","MeshInstance3D",true,false):
		m.visibility_range_end=32.0 if lite else 48.0
		m.visibility_range_end_margin=6.0

static func position_at(id:String,index:int,seconds:float,reduced:bool)->Vector3:
	var origin:Vector3=ORIGINS[id][index]
	if reduced:return origin
	var phase:=seconds*.55+float(index)*2.1
	var radius:=.40 if id=="willowmere" else .55
	return origin+Vector3(cos(phase)*radius,(.15*sin(phase*2) if id=="cloudgrove" else 0.0),sin(phase)*radius*.65)

func tick(seconds:float,reduced:bool)->void:
	for i in actors.size():
		actors[i].position=position_at(region,i,seconds,reduced)
		actors[i].rotation.y=0.0 if reduced else seconds*.55+float(i)*2.1

func _process(delta:float)->void:
	if not is_instance_valid(viewer):return
	clock+=delta
	accumulator+=delta
	if accumulator<.12:return
	accumulator=0.0
	var reduced:bool=is_instance_valid(hud) and bool(hud.get("access_motion"))
	for i in actors.size():
		var actor:=actors[i]
		if not reduced and actor.global_position.distance_squared_to(viewer.global_position)>625.0:continue
		actor.position=position_at(region,i,clock,reduced)
		actor.rotation.y=0.0 if reduced else clock*.55+float(i)*2.1
