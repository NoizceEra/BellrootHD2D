extends SceneTree
const R=preload("res://scripts/interiors.gd")
const S=preload("res://scripts/hinterland_sites.gd")
const A=preload("res://scripts/hinterland_architecture.gd")
const H=preload("res://scripts/hinterland_chorling_habitats.gd")
const D=preload("res://scripts/hinterland_data.gd")
const I=preload("res://scripts/items.gd")
const P=preload("res://scripts/underroot/props.gd")
class Stream:
	var live:Dictionary={}
	func update(_p:Vector3)->void:pass
class World:
	extends Node3D
	var room_stream=Stream.new()
	var region_stream=Stream.new()
	var game:Node
	var mats:Dictionary={}
	func _init()->void:
		for key in ["wood","plaster","brick","window","roof_blue","roof_red","stone"]:
			mats[key]=P.material(Color("bba877"))
	func _box(pos:Vector3,size:Vector3,mat:Material,solid:bool=false)->MeshInstance3D:
		var n=P.box(self,pos,size,mat)
		if solid:_collider(pos,size)
		return n
	func _cyl(pos:Vector3,top:float,bottom:float,height:float,mat:Material,sides:int=10)->MeshInstance3D:
		return P.cylinder(self,pos,top,bottom,height,mat,sides)
	func _collider(pos:Vector3,size:Vector3)->void:
		var b:=StaticBody3D.new()
		var s:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=size;s.shape=shape;b.add_child(s);b.position=pos;add_child(b)
	func _glow(color:Color,amount:float)->Material:return P.material(color,amount)
	func _light(_pos:Vector3,_color:Color,_amount:float,_radius:float,_shadows:bool)->void:pass
	func _prop(_res:Resource,_pos:Vector3,_scale:float)->void:pass
class AudioMock:
	func play(_id:String)->void:pass
class Travel:
	var game:Node
	func _move(pos:Vector3)->void:game.player.position=pos
class PlayerMock:
	extends Node3D
	var class_id:=""
	var build_data:Dictionary={}
	func build()->Dictionary:return build_data
class Game:
	extends Node
	var player:=PlayerMock.new()
	var world:=World.new()
	var shared_presence:Node
	var dungeon:=Travel.new()
	var sfx:=AudioMock.new()
	var flags:Dictionary={"chests":[],"bag":{},"testimonies":[]}
	var save_ok:=true
	var fight:=false
	var spoken:=""
	func _init()->void:
		add_child(player);add_child(world);world.game=self;dungeon.game=self
	func in_combat()->bool:return fight
	func save_game()->bool:return save_ok
	func _deny(message:String)->bool:spoken=message;return false
	func say(message:String)->void:spoken=message
	func record_testimony(id:String)->bool:
		if id in flags.testimonies:return false
		flags.testimonies.append(id);return true
	func frogs()->Array:return []
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:call_deferred("run")
const Residents=preload("res://scripts/hinterland_residents.gd")
func run()->void:
	var game:=Game.new()
	root.add_child(game)
	game.flags.coins=0
	check(Residents.RESIDENTS.size()==9,"nine residents")
	for id in Residents.RESIDENTS:
		var r:Dictionary=Residents.RESIDENTS[id]
		game.flags={"chests":[],"bag":{},"coins":0,"testimonies":[]}
		check(R.LIST.has(r.target) and R.INSCRIPTIONS.has(r.target),"actual target")
		check(I.ITEMS.has(r.material),"real reward item")
		var pos:=Residents.spot(R.centre(id))
		game.player.position=pos
		check(R.action(game)==["resident_request",id],"resident reachable")
		check(Residents.state(game.flags,id)=="offer","initial offer")
		game.save_ok=false
		check(R.interact(game) and Residents.state(game.flags,id)=="offer","offer rollback")
		game.save_ok=true
		check(R.interact(game) and Residents.state(game.flags,id)=="seeking","accepted")
		check(R.interact(game) and game.flags.coins==0,"no unearned payout")
		game.player.position=R.inspect_spot(r.target)
		game.save_ok=false
		check(R.interact(game) and Residents.state(game.flags,id)=="seeking","read rollback")
		game.save_ok=true
		check(R.interact(game) and Residents.state(game.flags,id)=="ready","read real record")
		game.player.position=pos
		game.save_ok=false
		check(R.interact(game) and Residents.state(game.flags,id)=="ready" and I.count(game.flags,r.material)==0 and game.flags.coins==0,"reward rollback")
		game.save_ok=true
		check(R.interact(game) and Residents.state(game.flags,id)=="complete","quest completed")
		check(I.count(game.flags,r.material)==r.count and game.flags.coins==r.coins,"earned payout")
		check(R.interact(game) and I.count(game.flags,r.material)==r.count and game.flags.coins==r.coins,"no repeat payout")
		var room:=World.new()
		R._room(room,id)
		var resident:=room.get_node_or_null("Resident_"+id)
		check(resident!=null,"resident scene built")
		check(resident.find_children("*","Sprite3D",true,false).size()==1,"actual imported art")
		var sprite:Node=resident.find_children("*","Sprite3D",true,false)[0]
		check(sprite.frames.size()==4,"four idle frames")
		sprite.tick(.4,false)
		check(sprite.texture==sprite.frames[1],"idle advances")
		sprite.tick(1000,true)
		check(sprite.texture==sprite.frames[0],"reduced motion")
		room.free()
		game.flags={"chests":[Residents.record(r.target)],"bag":{},"coins":0,"testimonies":[]}
		check(R.interact(game) and Residents.state(game.flags,id)=="ready","prior curiosity respected")
		check(R.interact(game) and Residents.state(game.flags,id)=="complete","previously read record rewarded")
	game.queue_free()
	await process_frame
	print("HINTERLAND_RESIDENTS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
