extends RefCounted
## Independent scene ownership for disconnected destinations. Shared mainland
## collision, quest state, actors, doorway geometry and network authority stay resident.
const Cloud:=preload("res://scripts/cloudgrove.gd")
const Zones:=preload("res://scripts/zones.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Lite:=preload("res://scripts/lite.gd")
var world:Node3D
var live:Dictionary={}
var current:=""
var eager:=false
var loads:=0
var unloads:=0
var peak_build_usec:=0
func setup(w:Node3D)->void:
	world=w
	eager="--qa-eager-regions" in OS.get_cmdline_user_args()
func destination(pos:Vector3)->String:
	if Cloud.holds(pos):
		return "cloudgrove"
	if absf(pos.z-110.0)<=18.0:
		for id in Zones.DUNGEONS:
			if absf(pos.x-Zones.arena(id).x)<=23.0:
				return "dungeon:"+id
	var room:=Rooms.at(pos)
	if room!="" and Cloud.holds(Rooms.LIST[room].door):
		return "cloudgrove"
	return ""
func ensure(id:String)->void:
	if live.has(id):
		return
	if id!="cloudgrove" and (not id.begins_with("dungeon:") or not Zones.DUNGEONS.has(id.trim_prefix("dungeon:"))):
		return
	var start:=Time.get_ticks_usec()
	var first:=world.get_child_count()
	var first_lamp: int=world.lamps.size()
	if id=="cloudgrove":
		Cloud.build(world)
	else:
		world.build_arena(id.trim_prefix("dungeon:"))
	var nodes:=world.get_children().slice(first)
	var group:=Node3D.new()
	group.name="Region_"+id.replace(":","_")
	world.add_child(group)
	for n in nodes:
		n.reparent(group,true)
	if Lite.on():
		for n in group.find_children("*","GeometryInstance3D",true,false):
			if n.get_aabb().size.length()<40.0:
				n.visibility_range_end=52.0
	var lights:Array=world.lamps.slice(first_lamp)
	live[id]={"root":group,"lamps":lights}
	if id=="cloudgrove" and is_instance_valid(world.game):
		Cloud.apply(world,str(world.game.flags.get("sky","")))
	loads+=1
	peak_build_usec=maxi(peak_build_usec,Time.get_ticks_usec()-start)
func update(pos:Vector3)->void:
	var id:=destination(pos)
	if id==current and (id=="" or live.has(id)):
		return
	current=id
	if id!="":
		ensure(id)
	if eager:
		return
	for old in live.keys():
		if old==id:
			continue
		var entry:Dictionary=live[old]
		for lamp in entry.lamps:
			world.lamps.erase(lamp)
		var group:Node=entry.root
		world.remove_child(group)
		group.queue_free()
		live.erase(old)
		unloads+=1
func stats()->Dictionary:
	var nodes:=0
	for entry in live.values():
		nodes+=entry.root.get_child_count()
	return {"registered":Zones.DUNGEONS.size()+1,"active":live.size(),"nodes":nodes,"current":current,"loads":loads,"unloads":unloads,"peak_build_usec":peak_build_usec}
