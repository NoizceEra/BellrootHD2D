extends SceneTree
## Sedgewater Seed Kiosk: geometry, imported GLBs, residents, errand, kiosk shop and rollback.
const Sedge=preload("res://scripts/willowmere_sedge.gd")
const Art=preload("res://scripts/willowmere_sedge_art.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Willow=preload("res://scripts/willowmere.gd")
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
class Windows extends RefCounted:
	var opened:Array=[]
	func open(mode:String)->void:
		opened.append(mode)
class Hud extends RefCounted:
	var windows:=Windows.new()
class Presence extends Node:
	var connected:=false
	var connecting:=false
	func home_active()->bool:return false
class Dungeon extends RefCounted:
	func inside()->bool:return false
class G extends Node:
	var player:=P.new()
	var world:=W.new()
	var shared_presence:=Presence.new()
	var dungeon:=Dungeon.new()
	var hud:=Hud.new()
	var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":100}
	var saves:=true
	var combat:=false
	var message:=""
	var denied:=""
	func in_combat()->bool:return combat
	func save_game()->bool:return saves
	func say(v:String)->void:message=v
	func _deny(v:String)->bool:
		denied=v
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
	g.add_child(g.shared_presence)
	# Door, ground and the garden's walled footprint.
	var door:Vector3=Rooms.LIST[Sedge.KIOSK].door
	g.player.global_position=door
	check(Fen.holds(door) and Willow.holds(door),"door on Sedgewater ground")
	check(Rooms.action(g)==["enter",Sedge.KIOSK],"door entry")
	var centre:Vector3=Rooms.centre(Sedge.KIOSK)
	g.player.global_position=Rooms.inspect_spot(Sedge.KIOSK)
	check(Rooms.action(g)==["willow_sedge_visit",Sedge.KIOSK],"seed ledger action")
	g.player.global_position=centre+Vector3(-3.4,0,-1.7)
	check(Rooms.action(g)==["sedge_shop",Sedge.KIOSK],"kiosk counter action")
	g.player.global_position=centre+Vector3(3.4,0,1.6)
	check(Rooms.action(g).is_empty(),"far interior spot has no action")
	check(Fen.holds(Vector3(-61,0,-129)) and not Fen.holds(Vector3(-61,0,-120.0)),"garden lane ground")
	check(not Fen.holds(Vector3(-71,0,-135)) and not Fen.holds(Vector3(-65,0,-119.5)),"garden edge void")
	for sheet in ["mouse_tuck","beetle_brindle"]:
		check(ResourceLoader.exists("res://art/heroes/"+sheet+".png","Texture2D"),"resident texture "+sheet)
	# Imported art and collision layout, standard and lite budgets.
	for lite in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.decorate(host as Node3D,lite)
		check(host.get_child_count()==(6 if lite else 8),"outdoor models")
		check(host.bounds.size()==(4 if lite else 6),"outdoor collisions")
		for i in host.bounds.size():
			var b:Rect2=host.bounds[i]
			check(Rect2(-70,-137,18,16).encloses(b),"garden fit")
			check(not b.grow(.3).has_point(Vector2(door.x,door.z)),"door clearance")
			check(not b.intersects(Rect2(-69,-130.5,16,3)),"lane clear")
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
	# Seed Pouch Order: request, materials, reward, rollback, no duplicate payout.
	g.player.global_position=Rooms.inspect_spot(Sedge.KIOSK)
	g.combat=true
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==0,"combat gate")
	g.combat=false
	g.saves=false
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==0,"request rollback")
	g.saves=true
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==1,"request recorded")
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==1,"materials required")
	Items.add(g.flags,"wickthread",3)
	Items.add(g.flags,"lantern_amber",2)
	g.saves=false
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==1 and Items.count(g.flags,"wickthread")==3 and Items.count(g.flags,"lantern_amber")==2,"delivery rollback")
	g.saves=true
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==2 and Items.count(g.flags,"wickthread")==1 and Items.count(g.flags,"lantern_amber")==1,"delivery consumes exact materials")
	g.saves=false
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==2 and g.flags.coins==100 and Items.count(g.flags,"lantern_broth")==0,"reward rollback")
	g.saves=true
	Rooms.interact(g)
	check(Sedge.phase(g.flags)==3 and g.flags.coins==260 and Items.count(g.flags,"lantern_broth")==2,"reward")
	Rooms.interact(g)
	check(g.flags.coins==260 and Items.count(g.flags,"lantern_broth")==2,"no duplicate reward")
	# Kiosk counter purchases: exact price, local save rollback, insufficient funds.
	g.player.global_position=centre+Vector3(-3.4,0,-1.7)
	check(Rooms.action(g)==["sedge_shop",Sedge.KIOSK],"counter still open")
	var coins:int=g.flags.coins
	check(Sedge.transaction(g,func():return Sedge.buy(g.flags,"wickthread")) and g.flags.coins==coins-Sedge.SHOP.wickthread and Items.count(g.flags,"wickthread")==2,"kiosk purchase")
	g.saves=false
	coins=g.flags.coins
	check(not Sedge.transaction(g,func():return Sedge.buy(g.flags,"lantern_broth")) and g.flags.coins==coins and Items.count(g.flags,"lantern_broth")==2,"purchase rollback")
	g.saves=true
	g.flags.coins=10
	check(not Sedge.buy(g.flags,"lantern_broth") and g.flags.coins==10,"insufficient funds refused")
	Rooms.interact(g)
	check(g.hud.windows.opened==["sedge_shop"],"counter opens kiosk window")
	g.free()
	print("SEDGEWATER_KIOSK_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
