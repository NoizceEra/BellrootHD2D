extends SceneTree
const D:=preload("res://scripts/regional_civic_dressing.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	for region in D.POCKETS:
		var totals:Array=[]
		for lite in [false,true]:
			var host:=Node3D.new()
			var group:=D.decorate(host,region,lite)
			check(group!=null,"region built")
			check(group.position==D.CENTRES[region],"region origin")
			check(group.get_meta("pockets")==D.POCKETS[region].size(),"pocket count")
			check(group.get_meta("visual_only"),"visual only")
			check(D.decorate(host,region,lite)==group and host.get_child_count()==1,"idempotent")
			check(group.get_child_count()<=12,"bounded batches")
			var total:=0
			var authored:=D.transforms(region,lite)
			for node in group.get_children():
				check(node is MultiMeshInstance3D,"only render batches")
				check(node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow cost")
				check(node.multimesh.instance_count>0,"nonempty batch")
				total+=node.multimesh.instance_count
				for i in node.multimesh.instance_count:
					var key:String=str(node.name).trim_prefix("Batch_").replace("_",":")
					var t:Transform3D=authored[key][i]
					check(t.origin.is_finite() and t.basis.is_finite(),"finite geometry")
					var local:=t.origin
					match region:
						"lebellia":check(absf(local.x)<71 and absf(local.z)<65,"capital bounds")
						"willowmere":check(absf(local.x)<20 and absf(local.z)<18,"island bounds")
						"cloudgrove":
							var ground:=false
							for r in [Rect2(-14,-14,28,18),Rect2(-11,-34,22,14),Rect2(-36,-14,16,18),Rect2(20,-14,16,18),Rect2(-58,-11,16,14),Rect2(42,-11,16,14),Rect2(64,-11,16,14),Rect2(88,-14,22,22)]:
								if r.grow(-.25).has_point(Vector2(local.x,local.z)):ground=true
							check(ground,"cloud island ground")
						"underroot":check(absf(local.x)<20 and absf(local.z)<13 and absf(local.z)>3,"refuge bounds and road clear")
			check(total==group.get_meta("instances"),"instance receipt")
			check(total<=220,"instance budget")
			totals.append(total)
			print(region," lite=",lite," pockets=",group.get_meta("pockets")," batches=",group.get_child_count()," instances=",total)
			host.free()
		check(totals[1]<totals[0],"lite reduction")
	print("CIVIC_DRESSING ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
