extends SceneTree
const Main=preload("res://main.tscn")
const City=preload("res://scripts/lebellia.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Lite=preload("res://scripts/lite.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Ring=preload("res://scripts/lebellia_ring.gd")
const Out=preload("res://scripts/lebellia_outskirts.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("SPECIES_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func audit(root_node:Node,expected:int,kind:String)->int:
	var count:=0
	for raw in root_node.find_children("*","Sprite3D",true,false):
		var a:=raw as Sprite3D
		if a.has_node("Citizen3D") or a.has_meta("capital_model_id"):
			count+=1
			var body:=a.get_node_or_null("Citizen3D")
			check((body==null and a.modulate.a>0.0) if Lite.on() else (body!=null and a.modulate.a==0.0),"profile "+kind+" "+str(a.name))
			if body!=null:
				var meshes:=body.find_children("*","MeshInstance3D",true,false)
				check(meshes.size()==1,"one surface "+str(a.name))
				check(not meshes.is_empty() and meshes[0].mesh!=null and meshes[0].material_override!=null,"mesh visible "+str(a.name))
		else:
			check(false,"Unconverted NPC sprite "+str(a.get_path()))
	check(count==expected,"roster coverage "+kind+" "+str(count)+" == "+str(expected))
	print("SPECIES_COUNT ",kind," ",count)
	return count
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate()
	root.add_child(w)
	var g=w.game
	g.choose_class("bellstaff")
	g.ensure_gear()
	w.region_stream.ensure("lebellia")
	await process_frame
	var capital:Node3D=w.region_stream.live.lebellia.root
	var count:=audit(capital,67 if Lite.on() else 86,"capital")
	var rigged:=0
	for a in capital.find_children("*","Sprite3D",true,false):
		var body:=a.get_node_or_null("Citizen3D")
		if body==null:continue
		var bones:=body.find_children("*","Skeleton3D",true,false)
		if bones.is_empty():continue
		var sk:Skeleton3D=bones[0]
		var leg:=sk.find_bone("Leg0")
		check(leg>=0 and sk.find_bone("Leg1")>=0 and sk.find_bone("Head")>=0,"rig bones "+str(a.name))
		if leg>=0:
			Models.pose(a,PI/2.0,.15,true)
			var animated:=sk.get_bone_pose_rotation(leg)
			Models.pose(a,0,.15,true,true)
			check(not animated.is_equal_approx(sk.get_bone_pose_rotation(leg)),"actual stride changes bone "+str(a.name))
			check(is_equal_approx(body.rotation.y,0.0),"heading "+str(a.name))
		rigged+=1
	if not Lite.on():check(rigged==61,"walking and performer rigs")
	print("SPECIES_RIGGED ",rigged)
	for id in Rooms.LIST:
		if not Rooms.LIST[id].get("capital_local",false):continue
		w.room_stream.ensure(id)
		count+=audit(w.room_stream.live[id],1,id)
		w.room_stream.update(Rooms.centre(id))
	for id in Ring.IDS+Out.IDS:
		w.region_stream.ensure(id)
		if not w.region_stream.live.has(id):
			check(false,"region "+id);continue
		count+=audit(w.region_stream.live[id].root,3,id)
		w.region_stream._discard(id)
		await process_frame
	print("SPECIES_ALL ",count," NPCs; ",checks," checks; ",failures," failures; lite=",Lite.on())
	w.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
