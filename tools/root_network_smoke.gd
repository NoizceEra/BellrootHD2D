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
class MockPlayer:
	extends Node3D
	var alive:=true
	var class_id:="bellstaff"
	var level:=1
	func build()->Dictionary:return {}
class MockEnemy:
	extends Node3D
	var alive:=true
	var kind:=""
	var level:=0
	var local_pocket:=Rect2()
	var local_zone:=""
class Game:
	extends Node
	var player:=MockPlayer.new()
	var world:=World.new()
	var shared_presence:Node
	var dungeon:=Travel.new()
	var sfx:=AudioMock.new()
	var flags:Dictionary={"chests":[],"bag":{}}
	var save_ok:=true
	var enemies:Array=[]
	var target:Node
	func _spawn(kind:String,at:Vector3,lvl:int)->Node3D:
		var e:=MockEnemy.new()
		e.kind=kind;e.level=lvl;e.position=at;world.add_child(e);enemies.append(e)
		return e
	var fight:=false
	var spoken:=""
	func _init()->void:
		add_child(player);add_child(world);world.game=self;dungeon.game=self
	func in_combat()->bool:return fight
	func save_game()->bool:return save_ok
	func _deny(message:String)->bool:spoken=message;return false
	func say(message:String)->void:spoken=message
	func frogs()->Array:return []
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:call_deferred("run")
const B=preload("res://scripts/bark_caverns.gd")
const RoomStream=preload("res://scripts/room_stream.gd")
func run()->void:
	var game:=Game.new()
	root.add_child(game)
	check(B.ROOMS.size()==9 and R.LIST.size()>=53,"nine caverns, stable registry, catalogue="+str(R.LIST.size()))
	for id in B.ROOMS:
		var row:Dictionary=B.ROOMS[id]
		var c:=R.centre(id)
		game.flags={"chests":[],"bag":{},"coins":0}
		for n in row.links.size():
			var linked:String=row.links[n]
			check(R.LIST.has(linked),"valid destination")
			if B.ROOMS.has(linked):check(id in B.ROOMS[linked].links,"reciprocal edge")
			game.player.position=B.exit_spot(c,n)
			check(R.action(game)==["bark_exit",id,n],"distinct exit action")
			check(R.interact(game) and R.at(game.player.position)==linked,"actual routed action")
			if B.ROOMS.has(linked):
				var reverse:int=B.ROOMS[linked].links.find(id)
				game.player.position=B.exit_spot(R.centre(linked),reverse)
				check(R.interact(game) and R.at(game.player.position)==id,"reverse travel")
		game.player.position=c
		B.sync(game,id,c)
		check(game.enemies.size()==row.foes.size(),"correct encounter budget")
		B.sync(game,id,c)
		check(game.enemies.size()==row.foes.size(),"no duplicate actors")
		for e in game.enemies:
			check(not B.defeat(game,e),"live enemy denied")
			e.alive=false
			check(B.defeat(game,e),"recorded defeat")
		check(B.cleared(game.flags,id),"cleared contract")
		game.player.position=B.cache(c)
		check(R.interact(game) and game.flags.coins==row.coins,"cache earned")
		check(I.count(game.flags,row.material)==row.count,"cache inventory")
		check(R.interact(game) and game.flags.coins==row.coins,"no duplicate cache")
		var room:=World.new()
		R._room(room,id)
		check(room.get_child_count()>20,"room geometry")
		if B.TRADERS.has(id):
			var habitat:=room.get_node_or_null("NestHabitat_"+id)
			check(habitat!=null,"nest spawned")
			if habitat!=null:
				check(habitat.creatures.size()==1,"one wildlife sighting")
				habitat.tick(14400.0,true)
				check(habitat.creatures[0].position==habitat.homes[0],"reduced motion")
			var trader:Dictionary=B.TRADERS[id]
			game.player.position=B.trade_spot(c)
			check(R.action(game)==["bark_trade",id],"trade spot")
			check(R.prompt(game).contains(str(trader.price)),"explicit price")
			var before:=I.count(game.flags,trader.item)
			game.flags.coins=0
			check(R.interact(game) and I.count(game.flags,trader.item)==before,"insufficient funds")
			game.flags.coins=trader.price
			game.fight=true
			check(R.interact(game) and game.flags.coins==trader.price,"combat denied")
			game.fight=false
			game.save_ok=false
			check(R.interact(game) and game.flags.coins==trader.price and I.count(game.flags,trader.item)==before,"purchase rollback")
			game.save_ok=true
			check(R.interact(game) and game.flags.coins==0 and I.count(game.flags,trader.item)==before+1,"actual paid item")
		room.free()
		B.sync(game,"",Vector3.ZERO)
		check(game.enemies.is_empty(),"cleanup")
	# Actual room-stream owner, including peaceful sanctuary transitions.
	game.flags={"chests":[],"bag":{},"coins":0}
	var stream:=RoomStream.new()
	stream.setup(game.world)
	for id in B.ROOMS:
		stream.update(R.centre(id))
		check(stream.live.size()<=2,"bounded room cache")
		check(game.enemies.size()==B.ROOMS[id].foes.size(),"stream encounter count")
		stream.update(R.centre(B.ROOMS[id].links[0]))
		var next:String=B.ROOMS[id].links[0]
		check(game.enemies.size()==(B.ROOMS[next].foes.size() if B.ROOMS.has(next) else 0),"stream transition cleanup")
	game.queue_free()
	await process_frame
	print("ROOT_NETWORK ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
