extends SceneTree
const Arts=preload("res://scripts/academy_arts.gd")
const Depth=preload("res://scripts/cloudgrove_academy_depth.gd")
class Host extends Node3D:
	func _collider(at:Vector3,size:Vector3)->void:
		var b:=StaticBody3D.new()
		b.position=at
		var s:=CollisionShape3D.new()
		var box:=BoxShape3D.new()
		box.size=size
		s.shape=box
		b.add_child(s)
		add_child(b)
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error(msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	var build:Dictionary={"learned":[]}
	for i in range(Arts.FIRST,Arts.END_INDEX):
		var level:int=Arts.LEVELS[i-Arts.FIRST]
		check(Arts.lesson(Arts.ROOMS[i-Arts.FIRST])==i,"room binding")
		check(not Arts.grant(build,level-1,i,1),"level gate")
		check(not Arts.grant(build,level,i,0),"point gate")
		check(Arts.grant(build,level,i,1),"learn")
		check(not Arts.grant(build,level,i,1),"duplicate gate")
		check(str(i) in build.learned,"saved ID")
		check(not Arts.skill(i).is_empty(),"skill definition")
	check(Arts.lesson("inn")==-1,"no unrelated study")
	check(not Arts.grant(build,100,99,1),"invalid skill")
	for id in Depth.LAYOUTS:
		var h:=Host.new()
		root.add_child(h)
		Depth.furnish(h,id,Vector3.ZERO)
		check(h.get_child_count()==Depth.LAYOUTS[id].size()*2,"all furnishings")
		for n in h.get_children():
			if n is StaticBody3D:
				var s:BoxShape3D=n.get_child(0).shape
				var b:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(s.size.x,s.size.z)*.5,Vector2(s.size.x,s.size.z))
				check(Rect2(-6,-4.5,12,9).encloses(b),"room bounds")
				check(not b.intersects(Rect2(-.65,-1.8,1.3,5.5)),"clear aisle and lesson")
			else:
				var m:=n.find_children("*","MeshInstance3D",true,false)
				check(m.size()==1 and m[0].mesh.get_surface_count()==1,"single surface")
		h.free()
	var c:=Host.new()
	root.add_child(c)
	Depth.courtyard(c,Vector3.ZERO)
	check(c.get_child_count()==8,"courtyard props and collisions")
	c.free()
	print("ACADEMY_DEPTH_SMOKE ",checks," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
