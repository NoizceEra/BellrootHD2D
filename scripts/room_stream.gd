extends RefCounted
## On-demand room scene ownership. Coordinates and stable room IDs never change.
const Rooms:=preload("res://scripts/interiors.gd")
const KEEP_ROOMS:=2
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
	live[id]=group
	if id=="bellkeeper_cottage":
		refresh_home()
	loads+=1
	peak_build_usec=maxi(peak_build_usec,Time.get_ticks_usec()-started)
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
	var installed := preload("res://scripts/renaissance_journeys.gd").furnishings(world.game.flags)
	var before := world.get_child_count()
	if "lantern" in installed:
		world._cyl(c+Vector3(-3.8,0.55,1.8),0.26,0.32,1.1,world._glow(Color("ffc875"),1.1),8)
	if "planter" in installed:
		world._box(c+Vector3(4.8,0.25,2.0),Vector3(0.8,0.5,0.8),world.mats.wood)
		world._cyl(c+Vector3(4.8,0.85,2.0),0.36,0.14,0.7,world._glow(Color("85d39a"),0.7),8)
	if "relic" in installed:
		world._box(c+Vector3(0,0.65,-3.7),Vector3(0.9,1.3,0.7),world.mats.stone)
		world._cyl(c+Vector3(0,1.55,-3.7),0.22,0.48,0.5,world._glow(Color("a8cfff"),1.0),10)
	for node in world.get_children().slice(before):
		node.reparent(decor,true)
func update(pos: Vector3)->void:
	var id:=Rooms.at(pos)
	if id==current and (id=="" or live.has(id)):
		return
	current=id
	if id!="":
		ensure(id)
	if eager:
		return
	while recent.size()>KEEP_ROOMS:
		var old: String=recent.pop_front()
		var group: Node=live[old]
		world.remove_child(group)
		group.queue_free()
		live.erase(old)
		unloads+=1
func stats()->Dictionary:
	var count:=0
	for group in live.values():
		count+=group.get_child_count()
	return {"registered_rooms":Rooms.LIST.size(),"active_rooms":live.size(),"room_nodes":count,"loads":loads,"unloads":unloads,"peak_build_usec":peak_build_usec,"current":current}
