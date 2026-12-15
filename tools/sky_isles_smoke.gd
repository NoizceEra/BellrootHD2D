extends SceneTree
const Cloud=preload("res://scripts/cloudgrove.gd")
const SkyIsles=preload("res://scripts/cloudgrove_sky_isles.gd")
var checks:=0
var failures:=0
func check(ok:bool,why:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("SKY_ISLES_FAIL "+why)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [true,false]:
		var host:=Node3D.new();root.add_child(host)
		SkyIsles.dress(host,Cloud.CENTRE,Cloud.BRIDGES,lite)
		check(host.get_child_count()==(4 if lite else 11),"instance budget")
		check(host.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision authority")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no dynamic lights")
		var ids:Dictionary={}
		for n in host.get_children():
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"one mesh")
			if meshes.size()!=1:continue
			var m:=meshes[0] as MeshInstance3D
			var b:=m.global_transform*m.get_aabb()
			check(m.mesh.get_surface_count()==1,"one surface")
			check(b.end.y<0.0,"below walkable surface")
			check(m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no new shadows")
			if n.has_meta("sky_satellite"):
				var id:String=n.get_meta("sky_satellite")
				check(not ids.has(id),"unique site")
				ids[id]=true
				var footprint:=Rect2(Vector2(b.position.x,b.position.z),Vector2(b.size.x,b.size.z))
				for r in Cloud.rects():
					check(not footprint.intersects(r),"satellite clear of "+str(r))
				check(not Cloud.walkable(n.position.x,n.position.z),"scenic only")
				var local:Vector3=n.position-Cloud.CENTRE
				check(SkyIsles.cloud_gap(Vector2(local.x,local.z),3.0,lite),"satellite cloud clearance")
				check(not SkyIsles.cloud_gap(Vector2(local.x,local.z+80.0),3.0,lite),"bounded cloud clearance")
			else:
				var idx:int=n.get_meta("sky_bridge_swag")
				var mid:Vector2=Cloud.BRIDGES[idx].get_center()+Vector2(Cloud.CENTRE.x,Cloud.CENTRE.z)
				check(Cloud.walkable(mid.x,mid.y),"existing bridge walkable")
		check(ids.size()==(2 if lite else 5),"satellite budget")
		host.free()
		check(not is_instance_valid(host),"stream ownership cleanup")
	print("SKY_ISLES_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
