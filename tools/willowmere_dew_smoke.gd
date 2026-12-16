extends SceneTree
## Dewfall Garden: sanctuary geometry, GLBs, the fourth testimony and save rollback.
const Garden=preload("res://scripts/willowmere_garden.gd")
const Art=preload("res://scripts/willowmere_dew_art.gd")
const Willow=preload("res://scripts/willowmere.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Atlas=preload("res://scripts/realm_atlas.gd")
const Lite=preload("res://scripts/lite.gd")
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
class Dungeon:
	func inside()->bool:return false
class Hud:
	var shown:Array=[]
	func show_dialog(a:String,b:String)->void:
		shown.append([a,b])
class Presence extends Node:
	func fen_vault_active()->bool:return false
	func fen_active()->bool:return false
class G extends Node:
	var player:=P.new()
	var world:=W.new()
	var shared_presence:=Presence.new()
	var dungeon:=Dungeon.new()
	var hud:=Hud.new()
	var flags:Dictionary={"chests":[],"bag":{},"inspected_sites":[]}
	var saves:=true
	var combat:=false
	var denied:=""
	func in_combat()->bool:return combat
	func save_game()->bool:return saves
	func say(v:String)->void:pass
	func _deny(v:String)->bool:
		denied=v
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
	# Ground, bridge and the realm classifier.
	check(Willow.garden_holds(Vector3(-65,0,-76)),"garden ground")
	check(not Willow.holds(Vector3(-65,0,-65.5)) and not Willow.holds(Vector3(-53.5,0,-76)),"garden edge void")
	check(not Willow.holds(Vector3(-65,0,-87)),"north void")
	for x in range(-79,-75):
		check(Willow.holds(Vector3(float(x),0,-76)) and Willow.garden_bridge_holds(Vector3(float(x),0,-76)),"garden bridge")
	for z in [-78,-77,-75,-74]:
		check(Willow.garden_bridge_holds(Vector3(-78,0,float(z))),"bridge width")
	check(Atlas.realm(Vector3(-65,0,-76))=="willowmere" and Atlas.realm(Vector3(-78,0,-76))=="willowmere","garden realm")
	check(Atlas.WILLOW_DISTRICTS.any(func(r):return r[0]=="Dewfall Garden"),"atlas district")
	check(ResourceLoader.exists("res://art/heroes/owl_archivist_rain.png","Texture2D"),"dew-keeper texture")
	# Imported art and collision layout, standard and lite budgets.
	for lite in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.decorate(host as Node3D,lite)
		check(host.get_child_count()==(9 if lite else 13),"outdoor models")
		check(host.bounds.size()==(7 if lite else 11),"outdoor collisions")
		for i in host.bounds.size():
			var b:Rect2=host.bounds[i]
			check(Rect2(-76,-86,22,20).encloses(b),"island fit")
			check(not b.intersects(Rect2(-10,-2,20,4)),"lane clear")
			check(not b.grow(.3).has_point(Vector2(Garden.shrine().x,Garden.shrine().z+1.6)),"shrine approach clear")
			for j in range(i):check(not b.intersects(host.bounds[j]),"no overlap")
		for node in host.get_children():
			var meshes:=node.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1 and meshes[0].mesh.get_surface_count()==1,"imported GLB")
		host.free()
	# The Dewfall Stone is the fourth Reedgate testimony.
	check(Willow.SITES.size()==4 and Willow.SITES.has(Garden.RECORD),"fourth testimony registered")
	for id in ["willowmere_market","willowmere_glass","willowmere_shell"]:
		g.flags.inspected_sites.append(id)
	check(not Willow.complete(g.flags),"three of four is not complete")
	var at:Vector3=Willow.CENTRE+Willow.SITES[Garden.RECORD].at
	g.player.global_position=at
	var want:="[E]  Read Dewfall Stone"
	var got:String=Willow.prompt(g)
	check(got==want,"stone prompt: "+got)
	g.saves=false
	check(Willow.interact(g) and not Garden.RECORD in g.flags.inspected_sites and g.denied=="Could not save discovery","discovery rollback")
	g.saves=true
	g.denied=""
	check(Willow.interact(g) and Garden.RECORD in g.flags.inspected_sites,"discovery recorded")
	check(g.hud.shown.size()==1 and g.hud.shown[0][0]=="Dewfall Stone","record dialog")
	check(Willow.complete(g.flags),"all four testimonies")
	var count:int=g.flags.inspected_sites.size()
	check(Willow.interact(g) and g.flags.inspected_sites.size()==count,"no duplicate record")
	# The Fen does not claim the garden: its stream stays on the Fen only.
	check(not Fen.holds(Vector3(-65,0,-76)) and not Fen.quay_holds(Vector3(-65,0,-76)),"garden is not fen ground")
	g.free()
	print("DEWFALL_GARDEN_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
