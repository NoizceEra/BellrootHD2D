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
class Game:
	extends Node
	var player:=Node3D.new()
	var world:=World.new()
	var shared_presence:Node
	var dungeon:=Travel.new()
	var sfx:=AudioMock.new()
	var flags:Dictionary={"chests":[],"bag":{}}
	var save_ok:=true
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
func valid_land(region:String,pos:Vector3)->bool:
	if region=="chimecross":return D.home_holds(pos)
	if region=="willowmere":return D.fen_holds(Vector2(pos.x+100,pos.z+140))
	for row in D.SKY:
		if (row[1] as Rect2).has_point(Vector2(pos.x-30,pos.z+170)):return true
	return false
func run()->void:
	var game:=Game.new()
	root.add_child(game)
	check(R.LIST.size()>=53,"32 legacy + 21 new rooms, catalogue="+str(R.LIST.size()))
	for id in S.SITES:
		var site:Dictionary=S.SITES[id]
		check(R.LIST[id].door==site.door,"entrance identity")
		check(valid_land(site.region,site.door),"door on land "+id)
		for dx in [-1.5,0.0,1.5]:
			for dz in [-3.2,-1.8,0.7]:
				check(valid_land(site.region,site.door+Vector3(dx,0,dz)),"building footprint "+id)
		check(valid_land(site.region,site.habitat),"Chorling habitat "+id)
		check(R.at(R.centre(id))==id,"stable room index")
		game.player.position=site.door
		check(R.action(game)==["enter",id],"exterior enter "+id)
		check(R.interact(game) and R.at(game.player.position)==id,"travel enter")
		game.player.position=R.inspect_spot(id)
		check(R.action(game)==["inspect",id],"lore point")
		check(R.interact(game) and game.spoken==R.INSCRIPTIONS[id],"lore read")
		for i in 2:
			game.player.position=R.gather_spot(id,i)
			var key:=R.gather_key(id,i)
			var material:String=R.FINDS[id][0]
			var before:=I.count(game.flags,material)
			game.save_ok=false
			check(R.interact(game),"failed save consumed")
			check(not key in game.flags.chests and I.count(game.flags,material)==before,"rollback")
			game.save_ok=true
			check(R.interact(game) and key in game.flags.chests,"first reward")
			check(I.count(game.flags,material)==before+1,"actual inventory")
			check(R.action(game).is_empty(),"no repeat claim")
		game.player.position=R.entry_spot(id)
		check(R.interact(game) and game.player.position==site.door+Vector3(0,0,.7),"return outside")
		var room_world:=World.new()
		R._room(room_world,id)
		check(room_world.get_child_count()>20,"furnished interior")
		room_world.free()
	for id in S.PASSAGES:
		var links:Array=S.PASSAGES[id]
		for i in 2:
			game.player.position=R.root_stair(links[i])
			check(R.action(game)==["root_enter",id],"hidden entrance")
			game.fight=true
			check(R.interact(game) and R.at(game.player.position)==links[i],"combat denied")
			game.fight=false
			check(R.interact(game) and R.at(game.player.position)==id,"descend")
			game.player.position=R.root_exit(id,1-i)
			check(R.action(game)==["root_exit",id,1-i],"opposite exit")
			check(R.interact(game) and R.at(game.player.position)==links[1-i],"alternate exit")
		check(R.LIST[id].door.is_finite(),"finite recovery")
		var room_world:=World.new()
		R._room(room_world,id)
		check(room_world.get_child_count()>20,"root chamber furnished")
		room_world.free()
		for i in 2:
			game.player.position=R.gather_spot(id,i)
			var material:String=R.FINDS[id][0]
			var before:=I.count(game.flags,material)
			check(R.interact(game) and I.count(game.flags,material)==before+1,"chamber reward")
			check(R.action(game).is_empty(),"chamber claim once")
	for region in ["chimecross","cloudgrove","willowmere"]:
		for lite in [false,true]:
			var world:=World.new()
			var buildings:=A.build_region(world,region,lite)
			check(buildings.get_child_count()==3,"3 buildings")
			for building in buildings.get_children():
				check(building.find_children("*","StaticBody3D",true,false).size()==1,"single solid footprint")
				check(building.get_child_count()<=25,"geometry budget")
				var meshes:=building.find_children("*","MeshInstance3D",true,false)
				check(meshes.size()>=4,"domicile meshes present (opt wave 36: prims joined per material) "+building.name+"="+str(meshes.size()))
				for m in meshes:
					check(m.visibility_range_end==(40.0 if lite else 62.0),"domicile range culled "+building.name)
					check(m.visibility_range_end_margin==6.0,"domicile cull margin "+building.name)
			var habitats=H.build(world,region,lite)
			check(habitats.creatures.size()==3,"three wildlife species")
			for t in [0.0,15.0,3600.0,14400.0]:
				habitats.tick(t,false)
				for i in habitats.creatures.size():check(habitats.creatures[i].position.distance_to(habitats.homes[i])<.6,"bounded wildlife")
			habitats.tick(14400,true)
			for i in habitats.creatures.size():
				check(habitats.creatures[i].position==habitats.homes[i],"reduced motion")
				check(habitats.frames[i].size()==4,"four idle frames")
			check(habitats.find_children("*","CollisionObject3D",true,false).is_empty(),"no creature authority")
			world.free()
	game.queue_free()
	await process_frame
	print("HIDDEN_PLACES ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
