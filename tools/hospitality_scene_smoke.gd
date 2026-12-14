extends SceneTree
const H=preload("res://scripts/hospitality_detail.gd")
const Lite=preload("res://scripts/lite.gd")
const Patrons=preload("res://scripts/lodging_patrons.gd")
class RoomHost extends Node3D:
	var game:Node=null
	var mats:Dictionary={}
	func _init()->void:
		for key in ["wood","plaster","brick","window","roof_blue","roof_red","stone","cobble","gold","dark","grass","water","leaf"]:
			mats[key]=StandardMaterial3D.new()
	func _glow(c:Color,energy:float)->StandardMaterial3D:
		var m:=StandardMaterial3D.new()
		m.albedo_color=c;m.emission_enabled=true;m.emission=c;m.emission_energy_multiplier=energy
		return m
	func _mesh(m:Mesh,pos:Vector3,mat:Material)->MeshInstance3D:
		var n:=MeshInstance3D.new();n.mesh=m;n.position=pos;n.material_override=mat;add_child(n)
		return n
	func _box(pos:Vector3,size:Vector3,mat:Material,solid:=false)->MeshInstance3D:
		var m:=BoxMesh.new();m.size=size
		if solid:_collider(pos,size)
		return _mesh(m,pos,mat)
	func _cyl(pos:Vector3,top:float,bottom:float,h:float,mat:Material,sides:=10)->MeshInstance3D:
		var m:=CylinderMesh.new();m.top_radius=top;m.bottom_radius=bottom;m.height=h;m.radial_segments=sides
		return _mesh(m,pos,mat)
	func _collider(pos:Vector3,size:Vector3)->StaticBody3D:
		var b:=StaticBody3D.new();var c:=CollisionShape3D.new();var s:=BoxShape3D.new()
		s.size=size;c.shape=s;b.add_child(c);b.position=pos;add_child(b);return b
	func _prop(scene:PackedScene,pos:Vector3,scale_by:=1.0,yaw:=0.0)->Node3D:
		var n:=scene.instantiate() as Node3D
		n.position=pos;n.scale=Vector3.ONE*scale_by;n.rotation.y=yaw;add_child(n);return n
	func _light(pos:Vector3,color:Color,energy:float,reach:float,shadows:bool)->OmniLight3D:
		var n:=OmniLight3D.new();n.position=pos;n.light_color=color;n.light_energy=energy;n.omni_range=reach;n.shadow_enabled=shadows;add_child(n);return n
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ARCH_SCENE_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	print("STAGE load commons")
	var commons:Variant=load("res://scripts/town_commons.gd")
	print("STAGE commons loaded")
	for region in H.GARDEN_THEME:
		for lite in [false,true]:
			var host:=Node3D.new();root.add_child(host)
			var group:Node3D=commons.attach(host,region,lite)
			check(group.get_child_count()==2,"two commons")
			check(group.actors.size()==(2 if lite else 4),"actor count")
			check(group.find_children("*","CollisionObject3D",true,false).is_empty(),"no obstacles")
			check(group.find_children("*","MeshInstance3D",true,false).size()<=36,"mesh budget")
			for scene in group.get_children():
				var assets:=scene.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_architecture"))
				var planters:=assets.filter(func(n):return str(n.get_meta("hospitality_architecture")).begins_with("garden_"))
				check(planters.size()==(1 if lite else 2),"planter count")
				var lamps:=scene.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("commons_lantern"))
				check(lamps.size()==1,"one rear lantern")
				if lamps.size()==1:
					check(lamps[0].position.z<-.6,"rear lantern position")
					check(lamps[0].find_children("*","MeshInstance3D",true,false).size()==1,"one lantern mesh")

			group.tick(1.0,false);group.tick(1.0,true)
			host.free()
		print("COMMONS_OK ",region)
	print("STAGE load interiors")
	var rooms:Variant=load("res://scripts/interiors.gd")
	print("STAGE interiors loaded")
	for lite in [false,true]:
		Lite.cached=1 if lite else 0
		for id in H.ROOMS:
			var room:=RoomHost.new();root.add_child(room)
			rooms._room(room,id)
			var assets:=room.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_architecture"))
			check(assets.size()==(5 if id=="lebellia_hearth" else 4),"room decor "+id)
			for n in assets:
				check(n.find_children("*","MeshInstance3D",true,false).size()==1,"single mesh")
				check(n.find_children("*","CollisionObject3D",true,false).is_empty(),"decor no collider")
			var group:=room.get_node_or_null("LodgingPatrons")
			check(group!=null,"patrons "+id)
			if group!=null:
				check(group.actors.size()==(1 if lite else 2),"patron count "+id)
				check(group.find_children("*","CollisionObject3D",true,false).is_empty(),"patrons cosmetic")
				await physics_frame
				await physics_frame
				for i in group.actors.size():
					var actor:Sprite3D=group.actors[i]
					check(actor.texture!=null and actor.get_meta("patron_sheet")==Patrons.VISITORS[id][i],"regional patron art")
					var point:=PhysicsPointQueryParameters3D.new()
					point.collision_mask=1
					point.position=actor.global_position+Vector3(0,.65,0)
					check(room.get_world_3d().direct_space_state.intersect_point(point).is_empty(),"patron clear "+id)
					var start:Vector3=actor.position
					for t in [0.0,3.0,6.0,9.0,12.0,16.0]:
						group.tick(t,false)
						check(actor.position==start and actor.texture!=null,"bounded patron routine")
					group.tick(2.0,true)
					check(actor.get_meta("civic_activity")==0,"reduced motion")
			room.free()
			await process_frame
			print("ROOM_OK ",id," lite=",lite)
	Lite.cached=-1
	print("ARCH_SCENE_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
