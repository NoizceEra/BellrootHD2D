extends SceneTree
const Rooms=preload("res://scripts/interiors.gd")
const S=preload("res://scripts/skills.gd")
class P extends Node3D:
	var level:=16
	var b:=S.blank()
	func build()->Dictionary:return b
class Stream extends RefCounted:
	var live:Dictionary={}
	func update(_p:Vector3)->void:pass
class W extends Node3D:
	var region_stream:=Stream.new()
	var room_stream:=Stream.new()
class Game extends Node:
	var player:=P.new()
	var world:=W.new()
	var shared_presence:Node
	var flags:Dictionary={"chests":[]}
	var combat:=false
	var saves:=true
	var message:=""
	func in_combat()->bool:return combat
	func save_game()->bool:return saves
	func say(v:String)->void:message=v
	func _deny(v:String)->bool:
		message=v
		return false
var count:=0
var fails:=0
func check(ok:bool,label:String)->void:
	count+=1
	if not ok:
		fails+=1
		push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var g:=Game.new()
	root.add_child(g)
	g.add_child(g.player)
	g.add_child(g.world)
	for i in range(3):
		var room:String=S.AcademyArts.ROOMS[i]
		var id:=str(S.AcademyArts.FIRST+i)
		g.player.global_position=Rooms.LIST[room].door
		check(Rooms.action(g)==["enter",room],"entry")
		g.player.global_position=Rooms.inspect_spot(room)
		check(Rooms.action(g)==["academy_study",room],"study action")
		check("1 skill point" in Rooms.prompt(g),"explicit cost")
		g.combat=true
		Rooms.interact(g)
		check(not S.knows(g.player.b,id),"combat blocked")
		g.combat=false
		g.saves=false
		Rooms.interact(g)
		check(not S.knows(g.player.b,id),"rollback on failed save")
		g.saves=true
		var points:=S.points(g.player.b,g.player.level)
		Rooms.interact(g)
		check(S.knows(g.player.b,id),"lesson grants skill")
		check(S.points(g.player.b,g.player.level)==points-1,"cost")
		check("Learned" in g.message,"learn confirmation")
		Rooms.interact(g)
		check(S.points(g.player.b,g.player.level)==points-1,"reread free")
		check(g.message==S.AcademyArts.LORE[i],"lore retained")
		g.player.global_position=Rooms.entry_spot(room)
		check(Rooms.action(g)==["leave",room],"exit")
	g.free()
	print("ACADEMY_ROOM_STUDY ",count," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
