extends SceneTree
const Rooms=preload("res://scripts/interiors.gd")
const S=preload("res://scripts/skills.gd")
const D=preload("res://scripts/academy_dissertation.gd")
const Art=preload("res://scripts/skill_art.gd")
class P extends Node3D:
	var level:=24
	var class_id:="bellstaff"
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
	var id:=str(D.ID)
	var names:Dictionary={}
	for cls in S.KITS:
		g.player.class_id=cls
		g.player.level=24
		g.player.b=S.blank()
		g.flags.chests=[]
		var b:Dictionary=g.player.b
		var f:Dictionary=D.FACULTY[cls]
		check(not S.knows(b,id),"initial lock")
		check(not S.can_learn(b,24,id,cls),"no global menu bypass")
		check(not S.AcademyArts.grant(b,24,D.ID,24),"no basic lesson bypass")
		g.player.global_position=Rooms.dissertation_spot()
		check(Rooms.action(g)==["academy_dissertation","cloudgrove_academy"],"faculty desk")
		Rooms.interact(g)
		check(not S.knows(b,id),"foundation gate")
		check(S.AcademyArts.grant(b,24,int(f.foundation),S.points(b,24)),"foundation lesson")
		Rooms.interact(g)
		check(not S.knows(b,id),"missing research gate")
		for room in D.SOURCES:
			g.player.global_position=Rooms.inspect_spot(room)
			check(Rooms.action(g)==["academy_research",room],"record action "+room)
			var prev:=D.notes(b).size()
			g.saves=false
			Rooms.interact(g)
			check(D.notes(b).size()==prev,"record rollback")
			g.saves=true
			g.combat=true
			Rooms.interact(g)
			check(D.notes(b).size()==prev,"combat blocked")
			g.combat=false
			Rooms.interact(g)
			check(D.notes(b).size()==prev+1,"record progress")
			Rooms.interact(g)
			check(D.notes(b).size()==prev+1,"duplicate safe")
		check("hinterland_read_sky_rootway" in g.flags.chests,"legacy root gallery record retained")
		g.player.global_position=Rooms.dissertation_spot()
		g.player.level=23
		Rooms.interact(g)
		check(not S.knows(b,id),"level gate")
		g.player.level=24
		check(not D.grant(b,cls,24,0),"point gate")
		g.saves=false
		Rooms.interact(g)
		check(not S.knows(b,id),"dissertation save rollback")
		g.saves=true
		var before:=S.points(b,24)
		Rooms.interact(g)
		check(S.knows(b,id),"dissertation grant")
		check(S.points(b,24)==before-1,"point spent")
		check("Dissertation accepted" in g.message,"faculty acknowledgement")
		Rooms.interact(g)
		check(S.points(b,24)==before-1,"repeat free")
		check(S.equip(b,24,id,0),"equip")
		check(S.rank_up(b,24,id),"rank")
		var art:=S.effective(cls,b,id)
		check(not art.is_empty() and art.name==f.art.name,"class-specific art")
		check(not names.has(art.name),"unique name")
		names[art.name]=true
		check(S.set_mod(b,24,cls,id,S.KIND_MODS[art.kind][0]),"modifier")
		check(Art.key(cls,id)==("k_arrow" if art.get("style","")=="arrow" else "k_"+str(art.kind)),"icon")
		var saved:Dictionary=JSON.parse_string(JSON.stringify(b))
		check(S.knows(saved,id) and D.notes(saved).size()==4,"serialized research and skill")
		check(not S.knows(b,cls+":"+id),"alias rejected")
	g.free()
	print("ACADEMY_DISSERTATION ",count," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
