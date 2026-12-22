extends SceneTree
const A=preload("res://scripts/lebellia_landmarks.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CANOPY_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		var host:=Node3D.new();root.add_child(host)
		A.greenery(host,{"buildings":[]},lite)
		var group:=host.get_node("CapitalLivingRoots")
		check(group.get_child_count()==2,"joined branch and inlay meshes (no buildings, no vines)")
		check(int(group.get_meta("high_root_count"))==8 and int(group.get_meta("inlay_count"))==8,"eight branches and inlays joined")
		check(group.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision")
		check(group.find_children("*","Light3D",true,false).is_empty(),"no lights")
		var n:=group.get_node("HighRoots") as MeshInstance3D
		check(n.has_meta("authored_canopy"),"authored branch")
		check(n.mesh.get_surface_count()==1,"single surface")
		check(n.get_aabb().position.y>=10.0,"overhead clearance")
		check(n.get_aabb().size.x>30.0 and n.get_aabb().size.z>30.0,"eight radial branches span the city")
		check(n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no new shadow")
		var inlays:=group.get_node("RootInlays") as MeshInstance3D
		check(inlays.mesh.get_surface_count()==1,"inlays single surface")
		check(inlays.get_aabb().size.x>30.0 and inlays.get_aabb().position.y<1.0,"inlays radial and ground-hugging")
		check(inlays.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"inlays no shadow")
		host.free()
		check(not is_instance_valid(group),"cleanup")
	Lite.cached=-1
	print("HEARTROOT_CANOPY ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
