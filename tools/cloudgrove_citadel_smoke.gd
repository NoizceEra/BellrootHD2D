extends SceneTree
const C=preload("res://scripts/cloudgrove.gd")
const Kit=preload("res://scripts/cloudgrove_citadel.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("CITADEL_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		Lite.cached=1 if lite else 0
		var host:=Node3D.new();root.add_child(host)
		for i in C.ISLES.size():
			var r:Rect2=C.ISLES[i]
			var n:=Kit.foundation(host,C.CENTRE,r,i)
			check(n!=null,"foundation "+str(i))
			if n==null:continue
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"single mesh")
			if meshes.size()==1:
				var m:=meshes[0] as MeshInstance3D
				var a:=m.global_transform*m.get_aabb()
				var footprint:=Rect2(Vector2(a.position.x,a.position.z),Vector2(a.size.x,a.size.z))
				var deck:=Rect2(r.position+Vector2(C.CENTRE.x,C.CENTRE.z),r.size)
				check(deck.grow(.01).encloses(footprint),"cliff stays within island")
				check(a.end.y<-.95,"below deck")
				check(m.mesh.get_surface_count()==1,"single surface")
				check(m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadows")
			var mid:=r.get_center()+Vector2(C.CENTRE.x,C.CENTRE.z)
			check(C.walkable(mid.x,mid.y),"existing walkability")
		var spire:=Kit.archive(host,C.CENTRE)
		check(spire!=null,"archive spire")
		if spire!=null:check(spire.position.y>4.8,"roof-only spire")
		for x in [124.0,132.0]:
			var n:=Kit.prop(host,"scholar_desk",C.CENTRE+Vector3(x,0,1.2),Vector3(1.0,.9,.82))
			check(n!=null,"scholarly bench replacement")
		check(Kit.prop(host,"wisdom_tablet",C.CENTRE+Vector3(128,0,-8.6),Vector3(.8,.75,.8))!=null,"tablet")
		for x in [124.0,132.0]:
			var garden:=Kit.prop(host,"wisdom_terrace",C.CENTRE+Vector3(x,0,3.6))
			check(garden!=null,"reading terrace")
			if garden!=null:
				var mesh:=garden.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
				var bounds:=mesh.global_transform*mesh.get_aabb()
				check(bounds.position.z>C.CENTRE.z+2.7 and bounds.end.z<C.CENTRE.z+4.5,"off main path")
				check(mesh.mesh.get_surface_count()==1,"single garden surface")
		check(host.get_child_count()==C.ISLES.size()+6,"instance count")
		check(host.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision authority")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no new lights")
		host.free()
		check(not is_instance_valid(host),"cleanup")
	Lite.cached=-1
	print("CITADEL_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
