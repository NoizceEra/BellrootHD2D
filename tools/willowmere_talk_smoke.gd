extends SceneTree
## Reedgate residents Moss, Pebble, Bracken and Cowrie: prompt, first line, repeat line, saved as a chest key.
const Willow=preload("res://scripts/willowmere.gd")
class P extends Node3D:
	var alive:=true
class Stream extends RefCounted:
	var live:Dictionary={}
class W extends Node3D:
	var region_stream:=Stream.new()
class Dungeon:
	func inside()->bool:return false
class Hud:
	var shown:Array=[]
	func show_dialog(a:String,b:String)->void:shown.append([a,b])
class G extends Node:
	var player:=P.new()
	var world:=W.new()
	var dungeon:=Dungeon.new()
	var hud:=Hud.new()
	var flags:Dictionary={"chests":[],"bag":{},"inspected_sites":[]}
	func in_combat()->bool:return false
	func save_game()->bool:return true
	func _deny(_v:String)->bool:return false
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var g:=G.new()
	var root:=Node3D.new()
	g.world.region_stream.live["willowmere"]={"root":root}
	get_root().add_child(root)
	root.add_child(g.player)
	for id in Willow.TALK:
		var n:=Node3D.new()
		n.name=id
		root.add_child(n)
		n.global_position=Willow.CENTRE+Vector3(0,0,-10)
		g.player.global_position=n.global_position+Vector3(.5,0,0)
		check(Willow.talker_near(g)==id,id+" in range")
		Willow.talk(g,id)
		check(g.hud.shown[-1][1]==Willow.TALK[id][1],id+" first line")
		Willow.talk(g,id)
		check(g.hud.shown[-1][1]==Willow.TALK[id][2],id+" repeat line")
		check(("willow_talk_"+id) in g.flags.chests and g.flags.chests.count("willow_talk_"+id)==1,id+" saved once")
		n.global_position=Willow.CENTRE+Vector3(0,0,-40)
	g.player.global_position=Willow.CENTRE+Vector3(0,0,-40)
	check(Willow.talker_near(g)=="","none in range")
	print("WILLOW_TALK checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
