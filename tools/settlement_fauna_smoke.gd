extends SceneTree
const F=preload("res://scripts/settlement_fauna.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	for id in F.ORIGINS:
		for lite in [false,true]:
			var host:=Node3D.new()
			var fauna=F.attach(host,id,lite)
			check(fauna!=null,"spawn")
			check(fauna.position==F.CENTRES[id],"world-local centre")
			check(F.attach(host,id,lite)==fauna and host.get_child_count()==1,"idempotent")
			check(fauna.actors.size()==(2 if lite else 3),"budget")
			for t in [0.0,5.0,19.0,60.0]:
				fauna.tick(t,false)
				for i in fauna.actors.size():
					var a:Node3D=fauna.actors[i]
					check(a.position.distance_to(F.ORIGINS[id][i])<.8,"bounded movement")
					check(a.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision")
			fauna.tick(5.0,true)
			for i in fauna.actors.size():
				check(fauna.actors[i].position==F.ORIGINS[id][i],"reduced motion")
			host.free()
	print("FAUNA ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
