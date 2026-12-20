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
		# Decor wave 2 (ee3d478) hooks cloudgrove_decor_wave2.dress() into SkyIsles.dress(), which adds exactly one
		# merged rim-dressing MeshInstance3D to this host, so the budget is the old 4/11 plus that one node.
		# Props wave 2 (scripts/cloudgrove_props_wave2.gd) adds one more wrapper node holding one MultiMesh per prop kind.
		# Story kit (#56, scripts/cloudgrove_story_props.gd) adds one more wrapper holding 6 lite / 12 standard
		# rim props; the smoke never learned it, which was the 4 failures in the Dec 17 audit (budget + one mesh, x2).
		check(host.get_child_count()==(7 if lite else 14),"instance budget got "+str(host.get_child_count()))
		check(host.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision authority")
		check(host.find_children("*","Light3D",true,false).is_empty(),"no dynamic lights")
		var ids:Dictionary={}
		var decor:=0
		var props:=0
		var story:=0
		for n in host.get_children():
			if n.has_meta("cloudgrove_story_props"):
				# Story kit props sit ON the island north rims (y=CENTRE.y), so the below-surface and
				# satellite rules do not apply; one mesh per prop, no shadows, kinds unique, lite halves.
				story+=1
				check(n.get_child_count()==(6 if lite else 12),"story props budget got "+str(n.get_child_count()))
				var kinds:Dictionary={}
				for sm in n.get_children():
					check(sm is MeshInstance3D and (sm as MeshInstance3D).mesh.get_surface_count()==1,"story prop one surface")
					check((sm as MeshInstance3D).cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"story prop no shadows")
					check(is_equal_approx((sm as Node3D).position.y,Cloud.CENTRE.y),"story prop on rim")
					var kind:String=sm.get_meta("cloudgrove_story_kind","")
					check(kind!="" and not kinds.has(kind),"story prop unique kind "+kind)
					kinds[kind]=true
				continue
			if n.has_meta("cloudgrove_props_wave2"):
				# Props wave 2 sits ON the walkable rims, so the below-surface and satellite rules do not apply;
				# it must still be only MultiMeshes with no shadows, collision or lights.
				props+=1
				check(n.get_child_count()>0 and n.get_child_count()<=10,"props one draw per kind")
				for pm in n.get_children():
					check(pm is MultiMeshInstance3D and (pm as MultiMeshInstance3D).cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"props multimesh no shadows")
				continue
			if n.has_meta("cloudgrove_decor_wave2"):
				# Decor wave 2 rim dressing intentionally sits ON the walkable rims (above y=0), so the
				# below-surface and satellite rules do not apply; it must still be a single surface, no shadows.
				decor+=1
				check(n is MeshInstance3D and (n as MeshInstance3D).mesh.get_surface_count()==1,"decor one surface")
				check((n as MeshInstance3D).cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"decor no shadows")
				continue
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"one mesh got "+str(meshes.size())+" under "+n.name)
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
		check(decor==1,"one decor wave 2 mesh")
		check(props==1,"one props wave 2 wrapper")
		check(story==1,"one story props wrapper")
		check(ids.size()==(2 if lite else 5),"satellite budget")
		host.free()
		check(not is_instance_valid(host),"stream ownership cleanup")
	print("SKY_ISLES_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
