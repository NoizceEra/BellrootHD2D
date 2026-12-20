extends Node3D
## Small quiet corners, never physics, rewards, seating state or travel authority.
const Model=preload("res://scripts/lebellia_environment.gd")
const P:=preload("res://scripts/underroot/props.gd")
const PROFILES:={
 "chimecross":{"at":Vector3(-16.7,0,11.3),"title":"Seedcup Corner","palette":["805c3b","b4bd77","e6b16a","f2dba8"],"style":"tea"},
 "lebellia":{"at":Vector3(420-43,0,36),"title":"Chorus Reading Garden","palette":["806c61","427d77","d9b86b","e4c6d8"],"style":"reading"},
 "willowmere":{"at":Vector3(-100-5.5,0,-75+15.4),"title":"Lilywatch Nook","palette":["776044","6aa788","d7c797","c8a7d7"],"style":"pond"},
 "cloudgrove":{"at":Vector3(30-4.4,0,-170+35.4),"title":"Driftwatch Terrace","palette":["617698","9bc4dd","efc57b","d3bde9"],"style":"wind"},
 "underroot":{"at":Vector3(16,0,-9),"title":"Lanternrest Nook","palette":["594b42","5d9a8e","d9a55e","a5dbc6"],"style":"glow"}
}
var anchors:Array[Node3D]=[]
var bases:Array[Vector3]=[]
var region:=""
var clock:=0.0
var accumulator:=0.0
var viewer:Node3D
var hud:Node
var lite_mode:=false
var mats:Array[StandardMaterial3D]=[]

static func attach(parent:Node3D,id:String,lite:bool,player:Node3D=null,options:Node=null)->Node3D:
	if parent==null or not PROFILES.has(id):return null
	var node_id:="QuietCorner_"+id
	var old:=parent.get_node_or_null(node_id) as Node3D
	if old!=null:return old
	var n=load("res://scripts/settlement_quiet_corner.gd").new()
	n.name=node_id
	n.region=id
	n.position=PROFILES[id].at
	n.viewer=player
	n.hud=options
	n.lite_mode=lite
	parent.add_child(n)
	n.build()
	n.set_process(is_instance_valid(player))
	return n

func box(at:Vector3,size:Vector3,material_index:int)->MeshInstance3D:
	var n:=P.box(self,at,size,mats[material_index])
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n

func cylinder(at:Vector3,top:float,bottom:float,height:float,material_index:int)->MeshInstance3D:
	var n:=P.cylinder(self,at,top,bottom,height,mats[material_index],8)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	return n

func small_orb(at:Vector3,size:Vector3,material_index:int,moving:bool=false)->MeshInstance3D:
	var shape:=SphereMesh.new()
	shape.radius=.5
	shape.height=1
	shape.radial_segments=6
	shape.rings=3
	var n:=P.mesh(self,shape,at,mats[material_index])
	n.scale=size
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end=40.0 if lite_mode else 62.0
	n.visibility_range_end_margin=6.0
	if moving:
		anchors.append(n)
		bases.append(at)
	return n

func bench(at:Vector3,yaw:float)->void:
	var basis:=Basis(Vector3.UP,yaw)
	box(at+Vector3(0,.36,0),Vector3(1.25,.12,.42),0).rotation.y=yaw
	for side in [-1.0,1.0]:
		box(at+basis*Vector3(side*.46,.16,0),Vector3(.16,.32,.34),0).rotation.y=yaw
	box(at+basis*Vector3(0,.62,-.17),Vector3(1.25,.32,.10),1).rotation.y=yaw

func build()->void:
	var data:Dictionary=PROFILES[region]
	for i in data.palette.size():
		mats.append(P.material(Color(data.palette[i]),.23 if i==2 else 0.0))
	# One composed Blender model replaces the older primitive furniture.
	var art:=Model.prop(self,"retreat_"+str(data.style),Vector3.ZERO,1.0,0.0,"storybook_retreats")
	if art!=null:
		art.remove_meta("capital_environment_id")
		art.set_meta("storybook_retreat",str(data.style))
		# Retain quiet environmental motion, independent of physical seating.
		var center:=Vector3(0,.92,-.34)
		match data.style:
			"pond":center=Vector3(0,.51,-.37)
			"wind":center=Vector3(0,1.13,-.48)
			"glow":center=Vector3(0,1.08,-.40)
		for i in (1 if lite_mode else 2):
			small_orb(center+Vector3((i-.5)*.26,0,0),Vector3(.045,.055,.045),3,true)
	else:
		# Low ornament only; seating is scenery and never claims an interaction.
		cylinder(Vector3(0,.035,0),1.15,1.15,.07,0)
		bench(Vector3(0,0,.73),PI)
		match data.style:
			"tea":
				cylinder(Vector3(0,.30,-.34),.38,.24,.48,0)
				cylinder(Vector3(0,.57,-.34),.45,.45,.10,1)
				for x in [-.18,.18]:
					cylinder(Vector3(x,.68,-.34),.075,.09,.12,3)
				small_orb(Vector3(0,.72,-.34),Vector3(.18,.19,.18),2)
				for i in (1 if lite_mode else 3):
					small_orb(Vector3(-.35+i*.3,.92,-.4),Vector3(.09,.12,.09),3,true)
			"reading":
				box(Vector3(0,.35,-.38),Vector3(.75,.55,.28),0)
				box(Vector3(0,.67,-.38),Vector3(.86,.10,.5),2)
				for j in (2 if lite_mode else 4):
					box(Vector3(-.26+j*.16,.78,-.38),Vector3(.13,.12,.24),1 if j%2==0 else 3).rotation.y=.1*j
				for x in [-.65,.65]:
					cylinder(Vector3(x,.25,-.65),.19,.15,.5,1)
					small_orb(Vector3(x,.58,-.65),Vector3(.31,.24,.30),3)
				small_orb(Vector3(0,1.0,-.45),Vector3(.07,.07,.07),2,true)
			"pond":
				# A low water-viewing basin with lily-shaped floating ornaments.
				cylinder(Vector3(0,.18,-.42),.53,.58,.28,0)
				cylinder(Vector3(0,.34,-.42),.48,.48,.04,1)
				for j in (2 if lite_mode else 4):
					var angle:=float(j)*TAU/4.0
					small_orb(Vector3(cos(angle)*.23,.39,-.42+sin(angle)*.23),Vector3(.20,.06,.17),3,true)
			"wind":
				# Short, airy wind bell display; not a railing or climbing object.
				for x in [-.45,.45]:cylinder(Vector3(x,.47,-.5),.055,.07,.94,0)
				box(Vector3(0,.98,-.5),Vector3(1.05,.09,.12),2)
				for j in (2 if lite_mode else 3):
					var x:float=-.3+j*.30
					cylinder(Vector3(x,.8,-.5),.018,.018,.26,3)
					var bell:=small_orb(Vector3(x,.62,-.5),Vector3(.14,.22,.14),2,true)
					bell.rotation.z=.04
			"glow":
				# Low mineral lantern and illuminated caps, not an ore node.
				cylinder(Vector3(0,.23,-.4),.24,.34,.46,0)
				box(Vector3(0,.49,-.4),Vector3(.38,.08,.38),2)
				small_orb(Vector3(0,.67,-.4),Vector3(.27,.32,.27),3,true)
				for j in (2 if lite_mode else 4):
					var x:float=-.48+j*.32
					cylinder(Vector3(x,.19,-.67),.04,.06,.30,0)
					small_orb(Vector3(x,.38,-.67),Vector3(.23,.13,.20),1)
	var sign_node:=Label3D.new()
	sign_node.name="CornerName"
	sign_node.text=data.title
	sign_node.font_size=32
	sign_node.pixel_size=.006
	sign_node.position=Vector3(0,1.4,-.55)
	sign_node.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign_node.visibility_range_end=8.0
	sign_node.modulate=Color("f3e8d5")
	add_child(sign_node)

func animate_at(seconds:float,reduced:bool)->void:
	for i in anchors.size():
		var phase:=seconds*.65+i*1.2
		var offset:=Vector3.ZERO
		if not reduced:
			match PROFILES[region].style:
				"wind":offset=Vector3(.045*sin(phase),0,.02*cos(phase))
				"pond":offset=Vector3(.018*cos(phase),.012*sin(phase),.018*sin(phase))
				"tea","reading":offset=Vector3(.035*sin(phase),.05*sin(phase*.7),0)
				"glow":offset=Vector3(0,.025*sin(phase),0)
		anchors[i].position=bases[i]+offset

func _process(delta:float)->void:
	if not is_instance_valid(viewer):return
	clock+=delta
	accumulator+=delta
	if accumulator<.2:return
	accumulator=0
	var reduced:bool=is_instance_valid(hud) and bool(hud.get("access_motion"))
	if reduced or global_position.distance_squared_to(viewer.global_position)<225.0:animate_at(clock,reduced)
