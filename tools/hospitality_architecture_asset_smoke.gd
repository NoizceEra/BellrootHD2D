extends SceneTree
const H=preload("res://scripts/hospitality_detail.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ARCH_ASSET_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var host:=Node3D.new();root.add_child(host)
	var manifest:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://art/hospitality_architecture/manifest.json"))
	check(manifest is Array and manifest.size()==27,"manifest")
	for entry in manifest:
		var id:String=entry.id
		var n:=H.architecture(host,id,Vector3.ZERO)
		check(n!=null,"imported "+id)
		if n==null:continue
		check(n.get_meta("hospitality_architecture")==id and not n.has_meta("capital_environment_id"),"tag "+id)
		check(n.find_children("*","MeshInstance3D",true,false).size()==1,"one mesh "+id)
		check(n.find_children("*","CollisionObject3D",true,false).is_empty(),"no collider "+id)
		n.free()
	for room_id in H.ROOMS:
		var room:=Node3D.new();host.add_child(room)
		var centre:=Vector3(100,0,200)
		check(H.wall_details(room,room_id,centre),"room "+room_id)
		check(room.get_child_count()==4,"four wall ornaments "+room_id)
		for n in room.get_children():
			check(str(n.get_meta("hospitality_architecture","")).ends_with(H.ROOMS[room_id]),"regional palette")
			var local:Vector3=n.position-centre
			check(absf(local.z)>4.0 or absf(local.x)>5.7,"wall margins")
			check(n.find_children("*","CollisionObject3D",true,false).is_empty(),"no physical obstacles")
		room.free()
	for region in H.GARDEN_THEME:
		for lite in [false,true]:
			var scene:=Node3D.new();host.add_child(scene)
			H.garden(scene,region,lite)
			check(scene.get_child_count()==(1 if lite else 2),"planter budget "+region)
			for n in scene.get_children():
				check(n.get_meta("hospitality_architecture")=="garden_"+H.GARDEN_THEME[region],"regional planter")
				check(n.position.z<-.6 and absf(n.position.x)<.7,"rear placement")
			scene.free()
	host.free()
	print("ARCH_ASSET_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
