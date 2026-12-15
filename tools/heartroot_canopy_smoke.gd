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
		check(group.get_child_count()==16,"unchanged branch and inlay count")
		check(group.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision")
		check(group.find_children("*","Light3D",true,false).is_empty(),"no lights")
		var shared:Mesh=null
		for i in 8:
			var n:=group.get_node("HighRoot_"+str(i)) as MeshInstance3D
			check(n.has_meta("authored_canopy"),"authored branch")
			check(n.mesh.get_surface_count()==1,"single surface")
			check(n.get_aabb().position.y>=10.0,"overhead clearance")
			check(is_equal_approx(n.rotation.y,-(TAU*float(i)/8+.36)) or is_equal_approx(wrapf(n.rotation.y+TAU*float(i)/8+.36,-PI,PI),0.0),"radial orientation")
			check(n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no new shadow")
			check(group.has_node("RootInlay_"+str(i)),"inlay preserved")
			if shared==null:shared=n.mesh
			check(n.mesh==shared,"shared mesh")
		host.free()
		check(not is_instance_valid(group),"cleanup")
	Lite.cached=-1
	print("HEARTROOT_CANOPY ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
