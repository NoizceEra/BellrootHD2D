extends Node3D
## Room-owned scenic ecology and two optional one-time material nodes.
const B=preload("res://scripts/bark_caverns.gd")
const P=preload("res://scripts/underroot/props.gd")
const PROFILES := {
 "seedroot_burrow":["wood","Rootbark shelf","bark","Rainwick tuft","wickthread"],
 "bramble_archive":["wood","Seed husk","bark","Woven fibre","wickthread"],
 "wickbun_nest":["wood","Shed root fragment","bark","Fallen thread","wickthread"],
 "starweft_crypt":["sky","Skyglass seam","driftglass","Silk tuft","kite_silk"],
 "starweft_orrery":["sky","Driftglass chip","driftglass","Dewdrift seed","sky_dew"],
 "starpip_nest":["sky","Shed silk","kite_silk","Fallen seed","sky_dew"],
 "shellsong_grotto":["fen","Amber deposit","lantern_amber","Rainwick tuft","wickthread"],
 "shellsong_cistern":["fen","Amber seam","lantern_amber","Mist drop","mist"],
 "inknewt_nest":["fen","Shed amber","lantern_amber","Fallen fibre","wickthread"]
}
var world:Node3D
var id:=""
var anchors:Array[Node3D]=[]
var origins:Array[Vector3]=[]
var resource_meshes:Array[Node3D]=[]
var timer:=0.0
var clock:=0.0
static func spot(c:Vector3,i:int)->Vector3:
	return c+Vector3(-1.85 if i==0 else 1.85,0,1.0)
static func key(room:String,i:int)->String:return "bark_harvest_%s_%d"%[room,i]
static func item(room:String,i:int)->String:return PROFILES[room][2+i*2]
static func resource_name(room:String,i:int)->String:return PROFILES[room][1+i*2]
static func gather(game:Node,room:String,i:int,c:Vector3)->bool:
	if not PROFILES.has(room) or i<0 or i>1 or not game.player.alive:return false
	if game.player.global_position.distance_to(spot(c,i))>1.05:return false
	var presence:Node=game.shared_presence
	if game.in_combat() or (is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active())):
		game._deny("Gather in solo play outside combat.")
		return true
	if not B.cleared(game.flags,room):
		game.say("Clear the chamber before gathering.")
		return true
	if key(room,i) in game.flags.chests:
		game.say("Nothing remains to gather here.")
		return true
	var old:Dictionary=game.flags.duplicate(true)
	game.flags.chests.append(key(room,i))
	B.Items.add(game.flags,item(room,i),1)
	if not game.save_game():
		game.flags=old
		game._deny("Gathering could not be saved.")
		return true
	game.say("Found "+B.Items.ITEMS[item(room,i)].name+".")
	return true
static func attach(parent:Node3D,room:String,c:Vector3,lite:bool)->Node3D:
	var n=load("res://scripts/bark_room_ecology.gd").new()
	n.name="BarkEcology_"+room
	n.world=parent
	n.id=room
	n.position=c
	parent.add_child(n)
	n.build(lite)
	return n
## One mesh for same-material cylinders [centre, top, bottom, height, sides, z tilt]:
## static ecology joins into a single draw per material (C04.8); motes stay separate
## because they animate, patches stay separate because harvest hides them singly.
func _joined(parent:Node3D,parts:Array,mat:Material,node_name:String)->void:
	var st:=SurfaceTool.new()
	for part in parts:
		var shape:=CylinderMesh.new()
		shape.top_radius=part[1];shape.bottom_radius=part[2];shape.height=part[3]
		shape.radial_segments=part[4];shape.rings=0
		st.append_from(shape,0,Transform3D(Basis(Vector3.BACK,part[5]),part[0]))
	var n:=P.mesh(parent,st.commit(),Vector3.ZERO,mat)
	n.name=node_name
func build(lite:bool)->void:
	var theme:String=PROFILES[id][0]
	var base:=P.material(Color(B.ROOMS[id].palette[0]))
	var light:=P.material(Color(B.ROOMS[id].palette[1]),.16)
	var base_parts:Array=[]
	var light_parts:Array=[]
	# Place ornamental clusters against the back wall, away from portal/foe/harvest positions.
	for j in (2 if lite else 4):
		var x:float=-4.4+j*(8.8/3.0) if not lite else -4.4+j*8.8
		var at:=Vector3(x,0,-3.75)
		match theme:
			"wood":
				for k in 2:
					base_parts.append([at+Vector3(k*.22,.23,0),.035,.13,.46,6,0.0])
					light_parts.append([at+Vector3(k*.22,.49,0),.16,.07,.12,7,0.0])
			"sky":
				light_parts.append([at+Vector3(0,.36,0),.02,.26,.72,5,.18])
				base_parts.append([at+Vector3(.3,.14,0),.03,.14,.28,5,0.0])
			"fen":
				base_parts.append([at+Vector3(0,.16,0),.28,.34,.32,9,0.0])
				light_parts.append([at+Vector3(0,.36,0),.11,.24,.15,9,0.0])
		var mote:=P.cylinder(self,at+Vector3(.25,.90,0),.035,.055,.07,light,6)
		anchors.append(mote)
		origins.append(mote.position)
	_joined(self,base_parts,base,"ClusterBase")
	_joined(self,light_parts,light,"ClusterLight")
	for i in 2:
		var patch:=Node3D.new()
		patch.name="Resource_"+str(i)
		patch.position=spot(Vector3.ZERO,i)
		add_child(patch)
		_joined(patch,[[Vector3(0,.09,0),.27,.34,.18,8,0.0]],base,"PatchBase")
		var patch_light:Array=[]
		for j in 3:
			var x:float=(j-1)*.16
			patch_light.append([Vector3(x,.29+j*.035,0),.04,.11,.20+j*.07,6,0.0])
		_joined(patch,patch_light,light,"PatchLight")
		resource_meshes.append(patch)
		var label:=Label3D.new()
		label.text=resource_name(id,i)
		label.position=Vector3(0,.72,0)
		label.font_size=26
		label.pixel_size=.005
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.visibility_range_end=4.0
		patch.add_child(label)
	for n in find_children("*","MeshInstance3D",true,false):
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func tick(seconds:float,reduced:bool,flags:Dictionary)->void:
	for i in anchors.size():
		var phase:=seconds*.6+i*1.4
		anchors[i].position=origins[i] if reduced else origins[i]+Vector3(.055*sin(phase),.075*cos(phase),0)
	for i in resource_meshes.size():resource_meshes[i].visible=not key(id,i) in flags.get("chests",[])
func _process(delta:float)->void:
	if not is_instance_valid(world):return
	var game:Variant=world.get("game")
	if not is_instance_valid(game) or not is_instance_valid(game.player):return
	clock+=delta
	timer+=delta
	if timer<.2:return
	timer=0
	if global_position.distance_squared_to(game.player.global_position)>225:return
	var hud:Variant=game.get("hud")
	tick(clock,is_instance_valid(hud) and bool(hud.get("access_motion")),game.flags)
