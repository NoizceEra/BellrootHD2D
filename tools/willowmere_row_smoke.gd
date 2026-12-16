extends SceneTree
## Lilygate Row: geometry, imported GLBs, residents, quest phases and save rollback.
const Row=preload("res://scripts/willowmere_row.gd")
const Art=preload("res://scripts/willowmere_row_art.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Atlas=preload("res://scripts/realm_atlas.gd")
const Items=preload("res://scripts/items.gd")
class P extends Node3D:
	var alive:=true
class Stream extends RefCounted:
	var live:Dictionary={}
	func update(_p:Vector3)->void:pass
class W extends Node3D:
	var room_stream:=Stream.new()
	var region_stream:=Stream.new()
	var bounds:Array=[]
	func _collider(at:Vector3,size:Vector3)->void:
		bounds.append(Rect2(Vector2(at.x,at.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
class G extends Node:
	var player:=P.new()
	var world:=W.new()
	var shared_presence:Node
	var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":100}
	var saves:=true
	var combat:=false
	var message:=""
	func in_combat()->bool:return combat
	func save_game()->bool:return saves
	func say(v:String)->void:message=v
	func _deny(v:String)->bool:
		message=v
		return false
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var g:=G.new()
	root.add_child(g)
	g.add_child(g.player)
	g.add_child(g.world)
	# Doors, ground and the bridge between Reedgate's west gate and the row.
	for room in [Row.REED,Row.HERON]:
		var door:Vector3=Rooms.LIST[room].door
		g.player.global_position=door
		check(Willow.holds(door),"door ground")
		check(Rooms.action(g)==["enter",room],"door entry")
		g.player.global_position=Rooms.inspect_spot(room)
		check(Rooms.action(g)==["willow_row_visit",room],"row action")
	for x in range(-128,-119):
		check(Willow.holds(Vector3(float(x),0,-75)),"bridge connected")
		check(Willow.row_bridge_holds(Vector3(float(x),0,-75)),"bridge classifier")
	check(not Willow.holds(Vector3(-140,0,-62.5)),"row edge void")
	check(not Willow.holds(Vector3(-140,0,-75.0-13.0)),"north void")
	check(not Willow.holds(Vector3(-155,0,-75)),"west void")
	check(Willow.holds(Vector3(-140,0,-75)),"row ground")
	check(not Willow.reedgate_holds(Vector3(-140,0,-75)),"row is its own ground")
	check(Atlas.realm(Vector3(-140,0,-75))=="willowmere","row district realm")
	check(Atlas.realm(Vector3(-124,0,-75))=="willowmere","bridge realm")
	check(Atlas.WILLOW_DISTRICTS.any(func(r):return r[0]=="Lilygate Row"),"atlas district")
	for sheet in ["turtle_orra_rain","turtle_hesh_work"]:
		check(ResourceLoader.exists("res://art/heroes/"+sheet+".png","Texture2D"),"resident texture "+sheet)
	for lite in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.decorate(host as Node3D,lite)
		check(host.get_child_count()==(6 if lite else 9),"outdoor models")
		check(host.bounds.size()==(6 if lite else 9),"outdoor collisions")
		for i in host.bounds.size():
			var b:Rect2=host.bounds[i]
			check(Rect2(-152,-86,24,22).encloses(b),"island fit")
			for room in [Row.REED,Row.HERON]:
				var door:Vector3=Rooms.LIST[room].door
				check(not b.grow(.3).has_point(Vector2(door.x,door.z)),"door clearance")
			for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
		for node in host.get_children():
			var meshes:=node.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"imported GLB")
		host.free()
	for reed in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.furnish(host as Node3D,Vector3.ZERO,reed)
		check(host.get_child_count()==13,"interior furnishing")
		check(host.bounds.size()==3,"furniture colliders")
		for i in host.bounds.size():
			var b:Rect2=host.bounds[i]
			check(Rect2(-6,-4.5,12,9).encloses(b),"room fit")
			check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"aisle clear")
			for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
		host.free()
	# Reedlight for the Row: optional solo errand with transactional saves.
	g.player.global_position=Rooms.inspect_spot(Row.HERON)
	Rooms.interact(g)
	check(Row.phase(g.flags)==0,"no request yet")
	g.player.global_position=Rooms.inspect_spot(Row.REED)
	g.combat=true
	Rooms.interact(g)
	check(Row.phase(g.flags)==0,"combat gate")
	g.combat=false
	g.saves=false
	Rooms.interact(g)
	check(Row.phase(g.flags)==0,"request rollback")
	g.saves=true
	Rooms.interact(g)
	check(Row.phase(g.flags)==1,"request recorded")
	g.player.global_position=Rooms.inspect_spot(Row.HERON)
	Rooms.interact(g)
	check(Row.phase(g.flags)==1,"materials required")
	Items.add(g.flags,"wickthread",3)
	Items.add(g.flags,"lantern_amber",2)
	g.saves=false
	Rooms.interact(g)
	check(Row.phase(g.flags)==1 and Items.count(g.flags,"wickthread")==3 and Items.count(g.flags,"lantern_amber")==2,"delivery rollback")
	g.saves=true
	Rooms.interact(g)
	check(Row.phase(g.flags)==2 and Items.count(g.flags,"wickthread")==1 and Items.count(g.flags,"lantern_amber")==1,"delivery consumes exact materials")
	Rooms.interact(g)
	check(Items.count(g.flags,"wickthread")==1 and Items.count(g.flags,"lantern_amber")==1,"no duplicate consumption")
	g.player.global_position=Rooms.inspect_spot(Row.REED)
	g.saves=false
	Rooms.interact(g)
	check(Row.phase(g.flags)==2 and g.flags.coins==100 and Items.count(g.flags,"lantern_broth")==0,"reward rollback")
	g.saves=true
	Rooms.interact(g)
	check(Row.phase(g.flags)==3 and g.flags.coins==320 and Items.count(g.flags,"lantern_amber")==3 and Items.count(g.flags,"lantern_broth")==1,"reward")
	Rooms.interact(g)
	check(g.flags.coins==320 and Items.count(g.flags,"lantern_amber")==3 and Items.count(g.flags,"lantern_broth")==1,"no duplicate reward")
	g.free()
	print("LILYGATE_ROW_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
