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
const E=preload("res://scripts/bark_room_ecology.gd")
func run()->void:
	var game:=Game.new()
	root.add_child(game)
	for id in B.ROOMS:
		var c:=R.centre(id)
		game.flags={"chests":[],"bag":{},"coins":0}
		for lite in [false,true]:
			var world:=World.new()
			var eco:=E.attach(world,id,c,lite)
			check(eco.resource_meshes.size()==2,"two resource patches")
			check(eco.anchors.size()==(2 if lite else 4),"bounded ambient motion")
			# Joined static ecology: cluster base+light, animated motes, per-patch base+light.
			check(eco.find_children("*","MeshInstance3D",true,false).size()==(8 if lite else 10),"joined mesh count "+id)
			for n in eco.find_children("*","MeshInstance3D",true,false):check(n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"shadow off "+id)
			check(eco.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision")
			eco.tick(14400,false,game.flags)
			for j in eco.anchors.size():check(eco.anchors[j].position.distance_to(eco.origins[j])<.1,"long elapsed movement bound")
			eco.tick(14400,true,game.flags)
			for j in eco.anchors.size():check(eco.anchors[j].position==eco.origins[j],"reduced motion")
			world.free()
		for i in 2:
			var pos:=E.spot(c,i)
			var item:String=E.item(id,i)
			check(I.ITEMS.has(item),"canonical item")
			check(pos.distance_to(B.cache(c))>2.4,"cache clearance")
			for j in B.ROOMS[id].links.size():check(pos.distance_to(B.exit_spot(c,j))>2.25,"portal clearance")
			game.player.position=pos
			check(R.action(game)==["bark_gather",id,i],"resource action")
			check(R.prompt(game).contains(E.resource_name(id,i)),"named material prompt")
			game.player.position=Vector3.ZERO
			check(not E.gather(game,id,i,c),"remote gather denied")
			game.player.position=pos
			var before:=I.count(game.flags,item)
			if not B.cleared(game.flags,id):
				check(R.interact(game) and I.count(game.flags,item)==before,"uncleared room denied")
				for n in B.ROOMS[id].foes.size():
					if not B.defeat_key(id,n) in game.flags.chests:game.flags.chests.append(B.defeat_key(id,n))
			game.fight=true
			check(R.interact(game) and I.count(game.flags,item)==before,"combat denied")
			game.fight=false
			game.save_ok=false
			check(R.interact(game) and I.count(game.flags,item)==before and not E.key(id,i) in game.flags.chests,"rollback")
			game.save_ok=true
			check(R.interact(game) and I.count(game.flags,item)==before+1,"actual reward")
			check(E.key(id,i) in game.flags.chests and R.action(game).is_empty(),"single-use resource")
			check(E.gather(game,id,i,c) and I.count(game.flags,item)==before+1,"duplicate denied")
		var room:=World.new()
		R._room(room,id)
		var ec:=room.get_node_or_null("BarkEcology_"+id)
		check(ec!=null,"integrated builder")
		ec.tick(3,true,game.flags)
		for patch in ec.resource_meshes:check(not patch.visible,"harvested patch hidden")
		room.free()
	game.queue_free()
	await process_frame
	print("BARK_ECOLOGY ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
