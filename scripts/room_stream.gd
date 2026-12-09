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
	loads+=1
	peak_build_usec=maxi(peak_build_usec,Time.get_ticks_usec()-started)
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
