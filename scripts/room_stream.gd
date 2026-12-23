extends RefCounted
## On-demand room scene ownership. Coordinates and stable room IDs never change.
const Rooms:=preload("res://scripts/interiors.gd")
const Bark:=preload("res://scripts/bark_caverns.gd")
const KEEP_ROOMS:=2
const StaticBatch:=preload("res://scripts/static_batch.gd")
var world: Node3D
var live: Dictionary={}
var recent: Array[String]=[]
var loads:=0
var unloads:=0
var peak_build_usec:=0
var eager:=false
var current:=""
func setup(w: Node3D)->void:
	world=w
	eager="--qa-eager-rooms" in OS.get_cmdline_user_args()
func ensure(id: String)->void:
	if not Rooms.LIST.has(id):
		return
	recent.erase(id)
	recent.append(id)
	if live.has(id):
		return
	var started:=Time.get_ticks_usec()
	var first:=world.get_child_count()
	Rooms._room(world,id)
	var nodes:=world.get_children().slice(first)
	var group:=Node3D.new()
	group.name="Interior_"+id
	world.add_child(group)
	for n in nodes:
		n.reparent(group,true)
	StaticBatch.merge(group)
	StaticBatch.join_room_props(group)
	world.shadow_cull.register(group)
	world.shadow_cull.invalidate()
	live[id]=group
	if id=="bellkeeper_cottage":
		refresh_home()
	loads+=1
	peak_build_usec=maxi(peak_build_usec,Time.get_ticks_usec()-started)
func _furniture_material(color:Color)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.9
	return mat
func refresh_home()->void:
	if not live.has("bellkeeper_cottage") or not is_instance_valid(world.game):
		return
	var group: Node3D = live["bellkeeper_cottage"]
	var old := group.get_node_or_null("Furnishings")
	if old != null:
		group.remove_child(old)
		old.queue_free()
	var decor := Node3D.new()
	decor.name = "Furnishings"
	group.add_child(decor)
	var c := Rooms.centre("bellkeeper_cottage")
	var ren:=preload("res://scripts/renaissance_journeys.gd")
	var flags:Dictionary=world.game.flags
	var installed:=ren.placed(flags)
	var before := world.get_child_count()
	var offsets:Dictionary={"lantern":[Vector3(-3.8,0,1.8),Vector3(-4.8,0,0)],"planter":[Vector3(4.8,0,2),Vector3(4.8,0,.1)],"relic":[Vector3(0,0,-3.7),Vector3(2,0,-3.7)],"rug":[Vector3(0,0,2.5),Vector3(0,0,.8)],"archive":[Vector3(4.6,0,-3.3),Vector3(4.6,0,-1.8)],"chime":[Vector3(-1.8,0,-3.7),Vector3(-3.1,0,-3.7)],"kite":[Vector3(1.6,0,-3.9),Vector3(3.2,0,-3.9)],"songboard":[Vector3(-5.2,0,0.6),Vector3(-5.2,0,2.6)],"warmstone":[Vector3(-2.4,0,2.8),Vector3(-3.4,0,-1.2)],"ribbon":[Vector3(5.2,0,-.8),Vector3(5.2,0,1.0)]}
	for id in installed:
		var pos:Vector3=c+offsets[id][ren.layout_slot(flags,id)]
		match id:
			"lantern":
				world._cyl(pos+Vector3(0,.55,0),.26,.32,1.1,world._glow(Color("ffc875"),1.1),8)
			"planter":
				world._box(pos+Vector3(0,.25,0),Vector3(.8,.5,.8),world.mats.wood)
				world._cyl(pos+Vector3(0,.85,0),.36,.14,.7,world._glow(Color("85d39a"),.7),8)
			"relic":
				world._box(pos+Vector3(0,.65,0),Vector3(.9,1.3,.7),world.mats.stone)
				world._cyl(pos+Vector3(0,1.55,0),.22,.48,.5,world._glow(Color("a8cfff"),1.0),10)
			"rug":
				world._box(pos+Vector3(0,.035,0),Vector3(2.8,.06,1.5),_furniture_material(Color("486b65")))
				world._box(pos+Vector3(0,.07,0),Vector3(2.4,.025,1.1),_furniture_material(Color("b9ad78")))
			"archive":
				world._box(pos+Vector3(0,.8,0),Vector3(1.05,1.6,.42),world.mats.wood)
				for j in 3:
					world._box(pos+Vector3(0,.3+j*.48,-.26),Vector3(.8,.28,.17),_furniture_material(Color(["a78052","6e9c8c","bd8979"][j])))
			"chime":
				world._box(pos+Vector3(0,1.7,0),Vector3(.8,.13,.18),world.mats.wood)
				for j in 3:
					world._cyl(pos+Vector3((j-1)*.24,1.39-j*.07,0),.07,.11,.35+j*.12,world._glow(Color("efd18b"),.45),6)
			"kite":
				world._box(pos+Vector3(0,1.9,0),Vector3(.75,.75,.05),_furniture_material(Color("b8403a")))
				for j in 3:
					world._box(pos+Vector3(j*.12,1.35-j*.28,0),Vector3(.16,.07,.05),_furniture_material(Color("f4d35e")))
			"songboard":
				world._box(pos+Vector3(0,1.4,0),Vector3(.1,.8,1.1),world.mats.wood)
				for j in 3:
					world._box(pos+Vector3(.07,1.62-j*.22,0),Vector3(.02,.05,.85),_furniture_material(Color("e8ddb8")))
			"warmstone":
				world._box(pos+Vector3(0,.2,0),Vector3(.8,.4,.6),world.mats.wood)
				world._cyl(pos+Vector3(0,.54,0),.2,.3,.28,world._glow(Color("ff9a5c"),.8),8)
			"ribbon":
				world._box(pos+Vector3(0,1.6,0),Vector3(.1,.14,.7),world.mats.wood)
				world._box(pos+Vector3(-.08,1.32,.1),Vector3(.03,.5,.12),_furniture_material(Color("7ab8d8")))
	for node in world.get_children().slice(before):
		node.reparent(decor,true)
func update(pos: Vector3)->void:
	var id:=Rooms.at(pos)
	if id==current and (id=="" or live.has(id)):
		return
	current=id
	if id!="":
		ensure(id)
	if is_instance_valid(world.game):
		Bark.sync(world.game,id,Rooms.centre(id) if id!="" else Vector3.ZERO)
		preload("res://scripts/astral_proving.gd").sync(world.game,id,Rooms.centre(id) if id!="" else Vector3.ZERO)
		preload("res://scripts/grandmaster_trial.gd").sync(world.game,id,Rooms.centre(id) if id!="" else Vector3.ZERO)
		preload("res://scripts/eternal_trial.gd").sync(world.game,id,Rooms.centre(id) if id!="" else Vector3.ZERO)
		preload("res://scripts/cloudgrove_forgotten.gd").sync(world.game,id,Rooms.centre(id) if id!="" else Vector3.ZERO)
	if eager:
		return
	while recent.size()>KEEP_ROOMS:
		var old: String=recent.pop_front()
		var group: Node=live[old]
		world.remove_child(group)
		group.queue_free()
		live.erase(old)
		unloads+=1
## Drop unused interiors before preparing a distant destination.
func trim_for_travel()->void:
	if eager:return
	for old in live.keys():
		if old==current:continue
		var group:Node=live[old]
		world.remove_child(group)
		group.queue_free()
		live.erase(old)
		recent.erase(old)
		unloads+=1

func stats()->Dictionary:
	var count:=0
	for group in live.values():
		count+=group.get_child_count()
	return {"registered_rooms":Rooms.LIST.size(),"active_rooms":live.size(),"room_nodes":count,"loads":loads,"unloads":unloads,"peak_build_usec":peak_build_usec,"current":current}
