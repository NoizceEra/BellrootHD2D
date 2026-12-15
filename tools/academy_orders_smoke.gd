extends SceneTree
const Rooms=preload("res://scripts/interiors.gd")
const S=preload("res://scripts/skills.gd")
const O=preload("res://scripts/academy_orders.gd")
const I=preload("res://scripts/items.gd")
const Look=preload("res://scripts/look.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
class P extends Node3D:
	var level:=40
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
	var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":1000}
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
	var room:="cloudgrove_convocation"
	var id:=str(O.Thesis.ID)
	g.player.global_position=Rooms.LIST[room].door
	check(Rooms.action(g)==["enter",room],"hall door")
	for z in range(26,41):
		check(Cloud.walkable(158,Cloud.CENTRE.z+z),"hall connected ground")
	check(not Cloud.walkable(154,Cloud.CENTRE.z+28),"bridge side void")
	for cls in S.KITS:
		g.player.class_id=cls
		g.player.level=40
		g.player.b=S.blank()
		g.flags={"chests":[],"bag":{},"gear":{},"coins":1000}
		var b:Dictionary=g.player.b
		var r:Array=O.RECIPES[cls]
		check(not O.certify(b,cls,40),"dissertation prerequisite")
		b.learned.append(id)
		for source in O.SOURCES:
			g.player.global_position=Rooms.inspect_spot(source)
			check(Rooms.action(g)==["academy_mastery_record",source],"advanced record action "+source)
			var prev:=O.notes(b).size()
			g.saves=false
			Rooms.interact(g)
			check(O.notes(b).size()==prev,"research rollback")
			g.saves=true
			Rooms.interact(g)
			check(O.notes(b).size()==prev+1,"research progress")
			Rooms.interact(g)
			check(O.notes(b).size()==prev+1,"duplicate records")
		g.player.global_position=Rooms.inspect_spot(room)
		check(Rooms.action(g)==["academy_order",room],"convocation action")
		check(not O.certify(b,cls,40),"rank prerequisite")
		check(S.rank_up(b,40,id) and S.rank_up(b,40,id),"rank two")
		check(not O.certify(b,cls,40),"modifier prerequisite")
		var art:=S.base(cls,id)
		check(S.set_mod(b,40,cls,id,S.KIND_MODS[art.kind][0]),"assign modifier")
		check(not O.certify(b,cls,40),"equip prerequisite")
		check(S.equip(b,40,id,0),"equip dissertation")
		check(not O.certify(b,cls,39),"level prerequisite")
		g.saves=false
		Rooms.interact(g)
		check(not O.certified(b,cls),"certification rollback")
		g.saves=true
		Rooms.interact(g)
		check(O.certified(b,cls),"certification granted")
		check(not O.can_craft(b,g.flags,cls,40),"ingredients required")
		for material in r[1]:
			I.add(g.flags,material,int(r[1][material]))
		g.saves=false
		Rooms.interact(g)
		check(I.count(g.flags,r[0])==0 and g.flags.coins==1000,"commission rollback")
		for material in r[1]:check(I.count(g.flags,material)==int(r[1][material]),"ingredient restored")
		g.saves=true
		Rooms.interact(g)
		check(I.count(g.flags,r[0])==1 and g.flags.coins==750,"commission completed")
		for material in r[1]:
			check(I.count(g.flags,material)==0,"ingredient consumed")
			I.add(g.flags,material,int(r[1][material]))
		check(not O.can_craft(b,g.flags,cls,40),"duplicate bag block")
		check(I.equip(g.flags,r[0]),"equip actual gear")
		check(not O.can_craft(b,g.flags,cls,40),"duplicate worn block")
		var saved:Dictionary=JSON.parse_string(JSON.stringify(b))
		check(O.certified(saved,cls) and O.notes(saved).size()==3,"serialized certification")
		var item:Dictionary=I.ITEMS[r[0]]
		check(ResourceLoader.exists("res://art/icons/"+item.icon+".png","Texture2D"),"inventory icon")
		for family in ["staff","sword","bow","hammer"]:
			var pose:String=Look.POSES[family]
			for piece in [item.art,item.hat]:
				var stem:="res://art/layers/"+pose+"_"+str(piece)
				check(ResourceLoader.exists(stem+".png","Texture2D") and ResourceLoader.exists(stem+"_d.png","Texture2D"),"layer pair imported")
			var look:=Look.id_of({"outfit":item.art,"hat":item.hat,"weapon":family+"0"})
			var image:=Look.compose(look,0,0)
			check(image!=null and not image.is_empty(),"composite render")
	g.free()
	print("ACADEMY_ORDERS ",count," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
