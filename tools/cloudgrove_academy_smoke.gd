extends SceneTree
const Academy=preload("res://scripts/cloudgrove_academy.gd")
class Host extends Node3D:
	func _collider(at:Vector3,size:Vector3)->void:
		var body:=StaticBody3D.new()
		body.position=at
		var shape:=CollisionShape3D.new()
		var box:=BoxShape3D.new()
		box.size=size
		shape.shape=box
		body.add_child(shape)
		add_child(body)
var failures:=0
var count:=0
func check(ok:bool,label:String)->void:
	count+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var h:=Host.new()
	root.add_child(h)
	Academy.furnish(h,Vector3.ZERO)
	check(h.get_child_count()==14,"seven props and seven colliders")
	for n in h.get_children():
		if n is StaticBody3D:
			var shape:BoxShape3D=n.get_child(0).shape
			var bounds:=Rect2(Vector2(n.position.x,n.position.z)-Vector2(shape.size.x,shape.size.z)*.5,Vector2(shape.size.x,shape.size.z))
			check(Rect2(-6,-4.5,12,9).encloses(bounds),"inside room")
			check(not bounds.intersects(Rect2(-.65,-1.8,1.3,5.5)),"clear center aisle")
		else:
			var m:=n.find_children("*","MeshInstance3D",true,false)
			check(m.size()==1,"single mesh")
			if m.size()==1:
				check(m[0].mesh.get_surface_count()==1,"single surface")
				check(m[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"shadow budget")
	var crown:=Academy.prop(h,"roof_crown",Vector3(0,5.55,0))
	check(crown!=null,"roof crown imported")
	h.free()
	print("ACADEMY_SMOKE ",count," checks, ",failures," failures")
	quit(0 if failures==0 else 1)