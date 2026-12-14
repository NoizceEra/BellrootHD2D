extends SceneTree
const Main=preload("res://main.tscn")
const City=preload("res://scripts/lebellia.gd")
const Ring=preload("res://scripts/lebellia_ring.gd")
const Out=preload("res://scripts/lebellia_outskirts.gd")
const Lite=preload("res://scripts/lite.gd")
var passes:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	if ok:passes+=1
	else:failures+=1;push_error("ENV_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func audit(n:Node,counts:Dictionary)->void:
	if n.has_meta("capital_environment_id"):
		var id:String=n.get_meta("capital_environment_id")
		counts[id]=int(counts.get(id,0))+1
		var meshes:=n.find_children("*","MeshInstance3D",true,false)
		check(meshes.size()==1,"one mesh "+id)
		if meshes.size()==1:
			check(meshes[0].mesh.get_surface_count()==1,"one surface "+id)
			check(meshes[0].material_override is ShaderMaterial,"vertex color material "+id)
			check(meshes[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"bounded shadow cost "+id)
		check(n.find_children("*","CollisionObject3D",true,false).is_empty() and n.find_children("*","Light3D",true,false).is_empty(),"no new physics or lights "+id)
	for child in n.get_children():audit(child,counts)
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate()
	root.add_child(w)
	await process_frame
	w.region_stream.ensure("lebellia")
	await process_frame
	var counts:Dictionary={}
	audit(w.region_stream.live.lebellia.root,counts)
	print("ENV_CAPITAL ",counts)
	check(counts.get("market_stall",0)==4 and counts.get("plaza_fountain",0)==4,"plaza and market replacements")
	var crests:=0
	for b in City.layout().buildings:
		check(counts.get("wardcrest_"+str(b.district),0)>0,"district heraldry "+str(b.district))
		crests+=1
	var actual:=0
	for key in counts:
		if key.begins_with("wardcrest_"):actual+=int(counts[key])
	check(actual==crests and crests==39,"all building heraldry")
	var facades:=0
	for key in counts:
		if key.begins_with("facade_"):facades+=int(counts[key])
	check(facades==39,"39 sculpted facades")
	for ward in City.layout().districts:
		check(counts.get("facade_"+str(ward.id),0)>0,"unique ward facade "+str(ward.id))

	check(counts.get("royal_bench",0)==8,"royal benches")
	check(counts.get("royal_lamp",0)==16,"royal lamps")
	check(counts.get("plaza_mosaic",0)==1,"plaza mosaic")
	check(counts.get("flower_planter",0)>=16,"capital gardens")
	for row in preload("res://scripts/lebellia_ward_life.gd").WARDS:
		check(counts.get("ward_"+str(row[5]),0)==1,"ward "+str(row[0]))
	var total:=0
	for n in counts.values():total+=int(n)
	for id in Ring.IDS+Out.IDS:
		w.region_stream.ensure(id)
		await process_frame
		var outer:Dictionary={}
		audit(w.region_stream.live[id].root,outer)
		var works:=0
		for key in outer:
			if key.begins_with("outer_"):works+=int(outer[key])
		check(works==(1 if id.begins_with("crown_") else 2),"regional worksite "+id)
		check(outer.get("flower_planter",0)>=2,"regional gardens "+id)
		print("ENV_OUTER ",id," ",outer)
		for n in outer.values():total+=int(n)
		w.region_stream._discard(id)
		await process_frame
	print("ENV_PASS ",total," props; ",passes," checks; ",failures," failures; lite=",Lite.on())
	w.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
