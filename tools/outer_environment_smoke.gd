extends SceneTree
const R=preload("res://scripts/underroot/routes.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const S=preload("res://scripts/underroot/exterior_services.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const Stream=preload("res://scripts/region_stream.gd")
class MockHud extends Node:
	var access_motion:bool=true
class MockGame extends Node:
	var allowed:bool=false
	var refuge_shift:int=0
	var refuge_shift_timer:float=0
	var hud:Node
	var enemies:Array=[]
	var target:Node=null
	func underroot_region_allowed(_id:String)->bool:return allowed
	func exterior_allowed(_id:String)->bool:return allowed
	func windgrass_allowed()->bool:return allowed
	func plains_allowed()->bool:return allowed
	func spawn_deep_foes(_id:String,_group:Node3D)->void:pass
class MockWorld extends Node3D:
	var game:Node
	var lamps:Array=[]
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("OUTER_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func collect(n:Node,out:Array)->void:
	if n.has_meta("outer_heritage_id"):out.append(n)
	for child in n.get_children():collect(child,out)
func audit(n:Node,id:String)->void:
	check(n.get_meta("outer_heritage_id")==id,"identity "+id)
	var meshes:=n.find_children("*","MeshInstance3D",true,false)
	check(meshes.size()==1,"mesh "+id)
	if meshes.size()==1:
		check(meshes[0].mesh.get_surface_count()==1 and meshes[0].material_override is ShaderMaterial,"single coloured surface "+id)
		check(meshes[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"bounded shadows")
	check(n.find_children("*","CollisionObject3D",true,false).is_empty() and n.find_children("*","Light3D",true,false).is_empty(),"no new physics or lights")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="" or not R.enabled():quit(2);return
	var world:=MockWorld.new();root.add_child(world)
	var game:=MockGame.new();world.add_child(game)
	game.hud=MockHud.new();game.add_child(game.hud);world.game=game
	var stream:=Stream.new();stream.setup(world)
	check(stream.registry.enable_underroot_preview(),"preview registry")
	var ids:Array=R.IDS.duplicate()
	ids.append_array(S.ids())
	for id in ids:
		stream.ensure(id)
		check(not stream.live.has(id),"closed gate "+id)
	game.allowed=true
	var total:=0
	var lite:bool=preload("res://scripts/lite.gd").on()
	for id in ids:
		stream.ensure(id)
		check(stream.live.has(id),"region loaded "+id)
		if not stream.live.has(id):continue
		var group:Node3D=stream.live[id].root
		var props:Array=[]
		collect(group,props)
		var expected:int=(2 if lite else 4) if id in R.IDS else 1
		if id=="underroot_refuge":expected+=3
		check(props.size()==expected,"prop census "+id+" "+str(props.size()))
		total+=props.size()
		for n in props:
			if str(n.name).begins_with("Environment_wildlife_"):
				var species:String=str(n.get_meta("outer_heritage_id"))
				audit(n,species)
				check(Life.WILDLIFE.has(species),"wildlife species")
				var animal:Node3D=n.get_parent()
				check(animal.position==Life.wildlife_position(species,0,0.0,true),"reduced motion position")
			else:
				audit(n,id)
				if id in R.IDS:
					check(is_equal_approx(n.position.z,-10.3) and absf(n.position.x)>=7.0,"back verge "+id)
				else:
					check(n.get_parent().name=="ProvisionCounter" and n.position==Vector3(0,0,-1.8),"counter footprint")
					check(n.get_parent().find_children("*","Sprite3D",true,false).size()==1,"existing vendor preserved")
		if id=="underroot_refuge":
			var refuge:Node=group.find_child("RefugeLife",true,false).get_parent()
			Life.update_shift(refuge,1,44.0,false)
			for species in Life.WILDLIFE:
				var animal:Node3D=group.find_child("Wildlife_"+species,true,false)
				check(animal.position.is_equal_approx(Life.wildlife_position(species,1,44.0,false)),"wildlife movement "+species)
			for person in Life.PEOPLE:
				var citizen:Node3D=group.find_child("Resident_"+person,true,false)
				check(citizen.position.is_equal_approx(Life.position_for(person,1,44.0)),"resident routine "+person)
		print("OUTER_REGION ",id," ",props.size())
		stream._discard(id)
		await process_frame
		check(not is_instance_valid(group),"stream eviction "+id)
	game.allowed=false
	for id in ids:
		stream.ensure(id)
		check(not stream.live.has(id),"revoked access "+id)
	print("OUTER_PASS ",total," props; ",checks," checks; ",failures," failures; lite=",lite)
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
