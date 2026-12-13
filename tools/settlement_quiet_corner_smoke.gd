extends SceneTree
const C=preload("res://scripts/settlement_quiet_corner.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	for id in C.PROFILES:
		var counts:Array=[]
		for lite in [false,true]:
			var host:=Node3D.new()
			var corner=C.attach(host,id,lite)
			check(corner!=null,"corner built")
			check(corner.position==C.PROFILES[id].at,"authored location")
			check(C.attach(host,id,lite)==corner and host.get_child_count()==1,"idempotent")
			check(corner.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision authority")
			check(corner.get_child_count()<=28,"bounded geometry")
			check(corner.get_node("CornerName").text==C.PROFILES[id].title,"regional identity")
			for t in [0.0,1.0,8.0,50.0,3600.0,14400.0]:
				corner.animate_at(t,false)
				for i in corner.anchors.size():
					check(corner.anchors[i].position.distance_to(corner.bases[i])<.12,"bounded long-session motion")
			corner.animate_at(14400.0,true)
			for i in corner.anchors.size():check(corner.anchors[i].position==corner.bases[i],"reduced motion")
			counts.append(corner.get_child_count())
			print(id," lite=",lite," children=",corner.get_child_count()," moving=",corner.anchors.size())
			host.free()
		check(counts[1]<=counts[0],"lite budget")
	print("QUIET_CORNERS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
