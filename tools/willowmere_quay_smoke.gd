extends SceneTree
## Lantern Quay: geometry, imported GLBs, residents, errand phases and save rollback.
const Quay=preload("res://scripts/willowmere_quay.gd")
const Art=preload("res://scripts/willowmere_quay_art.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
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
	var door:Vector3=Rooms.LIST[Quay.HUT].door
	g.player.global_position=door
	check(Fen.holds(door) and Willow.holds(door),"door on the quay")
	check(Rooms.action(g)==["enter",Quay.HUT],"door entry")
	g.player.global_position=Rooms.inspect_spot(Quay.HUT)
	check(Rooms.action(g)==["willow_quay_visit",Quay.HUT],"ledger action")
	for z in [-119,-118]:
		check(Fen.holds(Vector3(-100,0,float(z))) and Fen.quay_bridge_holds(Vector3(-100,0,float(z))),"boardwalk connected")
	check(Fen.quay_holds(Vector3(-100,0,-110)),"quay ground")
	check(not Fen.holds(Vector3(-87.5,0,-110)),"east void")
	check(not Fen.holds(Vector3(-100,0,-101.5)),"south void")
	check(Atlas.realm(Vector3(-100,0,-110))=="willowmere","quay realm")
	check(Atlas.WILLOW_DISTRICTS.any(func(r):return r[0]=="Lantern Quay"),"atlas district")
	for sheet in ["turtle_talla","owl_wayfinder_rain"]:
		check(ResourceLoader.exists("res://art/heroes/"+sheet+".png","Texture2D"),"resident texture "+sheet)
	for lite in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.decorate(host as Node3D,lite)
		check(host.get_child_count()==(7 if lite else 10),"outdoor models")
		check(host.bounds.size()==(5 if lite else 8),"outdoor collisions")
		for i in host.bounds.size():
			var b:Rect2=host.bounds[i]
			check(Rect2(-112,-118,24,16).encloses(b),"island fit")
			check(not b.grow(.3).has_point(Vector2(door.x,door.z)),"door clearance")
			for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
		for node in host.get_children():
			var meshes:=node.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"imported GLB")
		host.free()
	var room:=W.new()
	root.add_child(room)
	Art.furnish(room as Node3D,Vector3.ZERO)
	check(room.get_child_count()==13 and room.bounds.size()==3,"interior furnishing")
	for i in room.bounds.size():
		var b:Rect2=room.bounds[i]
		check(Rect2(-6,-4.5,12,9).encloses(b),"room fit")
		check(not b.intersects(Rect2(-.75,-1.9,1.5,5)),"aisle clear")
		for j in range(i):check(not b.intersects(room.bounds[j]),"no overlap")
	room.free()
	# The Quay's Quiet Light: request, materials, reward, rollback, no duplicates.
	g.player.global_position=Rooms.inspect_spot(Quay.HUT)
	g.combat=true
	Rooms.interact(g)
	check(Quay.phase(g.flags)==0,"combat gate")
	g.combat=false
	g.saves=false
	Rooms.interact(g)
	check(Quay.phase(g.flags)==0,"request rollback")
	g.saves=true
	Rooms.interact(g)
	check(Quay.phase(g.flags)==1,"request recorded")
	Rooms.interact(g)
	check(Quay.phase(g.flags)==1,"materials required")
	Items.add(g.flags,"lantern_amber",3)
	Items.add(g.flags,"wickthread",2)
	g.saves=false
	Rooms.interact(g)
	check(Quay.phase(g.flags)==1 and Items.count(g.flags,"lantern_amber")==3 and Items.count(g.flags,"wickthread")==2,"delivery rollback")
	g.saves=true
	Rooms.interact(g)
	check(Quay.phase(g.flags)==2 and Items.count(g.flags,"lantern_amber")==1 and Items.count(g.flags,"wickthread")==1,"delivery consumes exact materials")
	g.saves=false
	Rooms.interact(g)
	check(Quay.phase(g.flags)==2 and g.flags.coins==100 and Items.count(g.flags,"lantern_broth")==0 and Items.count(g.flags,"lantern_amber")==1,"reward rollback")
	g.saves=true
	Rooms.interact(g)
	check(Quay.phase(g.flags)==3 and g.flags.coins==280 and Items.count(g.flags,"lantern_broth")==2 and Items.count(g.flags,"lantern_amber")==1,"reward")
	Rooms.interact(g)
	check(g.flags.coins==280 and Items.count(g.flags,"lantern_broth")==2 and Items.count(g.flags,"lantern_amber")==1,"no duplicate reward or delivery")
	g.free()
	print("LANTERN_QUAY_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
