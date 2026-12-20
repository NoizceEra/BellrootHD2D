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
			# Opt wave 34: pocket prims join per material (was ~10
			# surfaces/pocket, largest named in-frustum family at
			# orchard/roots) — exactly the base + accent surfaces
			# remain, at the authored range with no fade margin.
			var pocket:Node=host.get_child(i)
			check(pocket.get_child_count()==2,"joined to base+accent, got %d"%pocket.get_child_count())
			var surfaces:=0
			for node in pocket.get_children():
				var gi:=node as GeometryInstance3D
				check(gi.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"shadow stays off")
				check(gi.visibility_range_end==(28.0 if lite else 48.0),"range preserved, got %s"%gi.visibility_range_end)
				check(gi.visibility_range_end_margin==0.0,"no fade margin added")
				if gi is MeshInstance3D and (gi as MeshInstance3D).mesh!=null:
					surfaces+=(gi as MeshInstance3D).mesh.get_surface_count()
			check(surfaces==2,"two surfaces per pocket, got %d"%surfaces)
		host.free()
	print("SCENIC_POCKETS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
