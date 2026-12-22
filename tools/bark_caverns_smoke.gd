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
class ShadowCullStub:
	func register(_n:Node)->void:pass
	func invalidate()->void:pass
class World:
	extends Node3D
	var shadow_cull=ShadowCullStub.new()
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
	check(R.LIST.size()>=53,"append-only room catalogue, size="+str(R.LIST.size()))
	for id in ["seedroot_burrow","starweft_crypt","shellsong_grotto"]:
		var row:Dictionary=B.ROOMS[id]
		var c:=R.centre(id)
		game.flags={"chests":[],"bag":{},"coins":0}
		for n in 2:
			var linked:String=row.links[n]
			game.player.position=B.portal(R.centre(linked),S.PASSAGES.has(linked))
			check(R.action(game)==["bark_enter",id],"entry portal")
			game.fight=true
			check(R.interact(game) and R.at(game.player.position)==linked,"combat blocks travel")
			game.fight=false
			check(R.interact(game) and R.at(game.player.position)==id,"entry travel")
			game.player.position=B.exit_spot(c,1-n)
			check(R.action(game)==["bark_exit",id,1-n],"alternate exit action")
			check(R.interact(game) and R.at(game.player.position)==row.links[1-n],"alternate exit travel")
		game.player.position=c
		B.sync(game,id,c)
		check(game.enemies.size()==2,"two actual encounter registrations")
		B.sync(game,id,c)
		check(game.enemies.size()==2,"idempotent spawn")
		game.player.position=B.cache(c)
		check(R.action(game)==["bark_cache",id],"cache interaction")
		check(R.interact(game) and game.flags.coins==0,"uncleared cache denied")
		for i in 2:
			var e:Node=game.enemies[i]
			check(e.local_pocket.has_point(Vector2(e.position.x,e.position.z)),"home inside pocket")
			check(e.local_zone==row.name and e.kind==row.foes[i][0],"correct ecology")
			check(not B.defeat(game,e),"live foe not credited")
			e.alive=false
			game.save_ok=false
			check(not B.defeat(game,e) and not B.defeat_key(id,i) in game.flags.chests,"defeat rollback")
			game.save_ok=true
			game.player.position=Vector3.ZERO
			check(not B.defeat(game,e),"remote defeat denied")
			game.player.position=c
			e.alive=false
			check(B.defeat(game,e) and B.defeat_key(id,i) in game.flags.chests,"defeat recorded")
		check(B.cleared(game.flags,id),"all encounters cleared")
		game.player.alive=false
		game.player.position=B.cache(c)
		check(R.interact(game) and game.flags.coins==0,"fallen player cannot claim")
		game.player.alive=true
		game.player.position=B.cache(c)
		game.save_ok=false
		check(R.interact(game) and game.flags.coins==0 and I.count(game.flags,row.material)==0,"cache rollback")
		game.save_ok=true
		check(R.interact(game) and game.flags.coins==row.coins and I.count(game.flags,row.material)==row.count,"earned cache reward")
		check(R.interact(game) and game.flags.coins==row.coins,"duplicate payout rejected")
		game.target=game.enemies[0]
		B.sync(game,"",Vector3.ZERO)
		check(game.enemies.is_empty() and game.target==null,"exit clears actors and target")
		B.sync(game,id,c)
		check(game.enemies.is_empty(),"completed encounter does not respawn")
		var room:=World.new()
		R._room(room,id)
		var art=room.get_node_or_null("BarkCavernArt_"+id)
		check(art!=null and art.get_child_count()==5,"joined cavern geometry 5 meshes")
		room.free()
	# Exercise the actual streamed room owner and its encounter cleanup on route changes.
	game.flags={"chests":[],"bag":{},"coins":0}
	var stream:=RoomStream.new()
	stream.setup(game.world)
	for id in ["seedroot_burrow","starweft_crypt","shellsong_grotto"]:
		var c:=R.centre(id)
		stream.update(c)
		check(stream.live.has(id) and stream.current==id,"stream loaded room")
		check(game.enemies.size()==2,"stream activates encounter")
		check(stream.live.size()<=2,"bounded room cache")
		stream.update(c)
		check(game.enemies.size()==2,"repeated stream update no duplication")
		stream.update(R.centre(B.ROOMS[id].links[0]))
		check(game.enemies.is_empty(),"stream exit clears encounter")
		check(stream.live.size()<=2,"bounded return cache")
	game.queue_free()
	await process_frame
	print("BARK_CAVERNS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
