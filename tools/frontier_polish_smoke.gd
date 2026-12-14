extends SceneTree
const F=preload("res://scripts/underroot/great_plains_region.gd")
const W=preload("res://scripts/underroot/windgrass_region.gd")
const E=preload("res://scripts/underroot/exterior_region.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("POLISH_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	for lite in [false,true]:
		var regions:Array=[F.build(lite),W.build(lite),E.build("briarwood_commons",lite),E.build("highwind_ridge",lite)]
		var expected:Array=["meadow","wheat","forest","ridge"]
		for i in 4:
			var n:Node3D=regions[i]
			root.add_child(n)
			var batch:=n.get_node_or_null("FrontierGroundCover") as MultiMeshInstance3D
			check(batch!=null,"batch "+expected[i])
			if batch==null:continue
			check(batch.get_meta("frontier_cover_kind")==expected[i],"correct biome")
			check(batch.multimesh.instance_count==(48 if lite else 96),"density")
			check(batch.multimesh.mesh.get_surface_count()==1 and batch.material_override is ShaderMaterial,"one surface")
			check(batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no extra shadows")
			for j in batch.multimesh.instance_count:
				var at:Vector3=batch.multimesh.get_instance_transform(j).origin
				check(absf(at.x)<(44 if i==0 else 50) and absf(at.z)>=(22 if i==0 else 24) and absf(at.z)<(28 if i==0 else 30),"verge bounds")
			var floor_body:=n.get_child(0) as StaticBody3D
			check(floor_body!=null,"solid floor")
			var floor_mesh:MeshInstance3D=floor_body.find_children("*","MeshInstance3D",true,false)[0]
			check(floor_mesh.material_override.albedo_texture!=null and floor_mesh.material_override.uv1_triplanar,"ground pattern")
			var cottages:=0
			for child in n.get_children():
				if not child.has_meta("frontier_polish_id"):continue
				var id:String=child.get_meta("frontier_polish_id")
				check(child.find_children("*","MeshInstance3D",true,false).size()==1,"single prop mesh")
				check(child.find_children("*","CollisionObject3D",true,false).is_empty(),"no new collider")
				if id.begins_with("cottage_"):
					cottages+=1
					check(id=="cottage_"+expected[i],"correct architecture")
					var collision_found:=false
					for b in n.get_children():
						if b is StaticBody3D and b.position.is_equal_approx(child.position+Vector3.UP*1.5):collision_found=true
					check(collision_found,"original cottage collision")
			check(cottages==(3 if i==2 else 2 if i==3 else 0),"cottage census")
			print("POLISH_REGION ",expected[i]," ",batch.multimesh.instance_count," clusters; lite=",lite)
			n.queue_free()
		await process_frame
	print("POLISH_PASS ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
