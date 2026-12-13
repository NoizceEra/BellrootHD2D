extends SceneTree
const S=preload("res://scripts/world_scenic_pockets.gd")
const B=preload("res://scripts/biome.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	for lite in [false,true]:
		var host:=Node3D.new()
		var important:Array=[]
		check(S.surface(host,important,lite)==S.SCENES.size(),"all profiles placed")
		for i in important.size():
			var p:Vector3=important[i]
			var v:=Vector2(p.x,p.z)
			check(B.road_distance(v)>=3.0,"road clearance")
			check(B.water_distance(v)>=2.5,"pond clearance")
			check(absf(p.x-B.river_x(p.z))>=3.4,"river clearance")
			check(host.get_child(i).find_children("*","CollisionObject3D",true,false).is_empty(),"cosmetic only")
			check(host.get_child(i).get_child_count()<=14,"geometry budget")
		host.free()
	print("SCENIC_POCKETS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
