extends SceneTree
const C=preload("res://scripts/cloudgrove.gd")
const G=preload("res://scripts/cloudfall_gardens.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CLOUDFALL_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		var host:=Node3D.new();root.add_child(host)
		G.decorate(host,C.CENTRE,lite)
		check(host.get_child_count()==(3 if lite else 6),"profile count")
		check(host.find_children("*","CollisionObject3D",true,false).is_empty(),"no collisions")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no lights")
		var ids:=[]
		for n in host.get_children():
			ids.append(n.get_meta("cloudfall_site"))
			check(not C.walkable(n.position.x,n.position.z),"outside platform")
			check(G.rim_gap(Vector2(n.position.x,n.position.z+1.0),C.CENTRE,lite),"cloud viewing window")
			check(not G.rim_gap(Vector2(n.position.x,n.position.z+7.0),C.CENTRE,lite),"bounded window")
			check(C.walkable(n.position.x,n.position.z-.5),"adjacent walkable edge")
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"one mesh")
			if meshes.size()==1:
				var m:=meshes[0] as MeshInstance3D
				check(m.mesh.get_surface_count()==1,"one surface")
				check((m.global_transform*m.get_aabb()).end.y<0.0,"below walking surface")
				check(m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow")
		check(ids.size()==(3 if lite else 6),"sites present")
		host.free()
		check(not is_instance_valid(host),"lifecycle")
	print("CLOUDFALL_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
