extends SceneTree
## Placement perf: civic code dressing joined per material (was 4-18 meshes/room).
const C=preload("res://scripts/lebellia_civic_interiors.gd")
## room -> [joined dressing meshes, colliders]
const EXPECT={"lebellia_court":[2,4],"lebellia_exchangehall":[3,4],"lebellia_foundry":[3,2],"lebellia_conservatory":[2,4],"lebellia_embassyhall":[7,2],"lebellia_freighthall":[3,4],"lebellia_observatory":[2,2],"lebellia_posthouse":[3,2]}
class World:
	extends Node3D
	var colliders:=0
	func _collider(_pos:Vector3,_size:Vector3)->void:colliders+=1
var checks:=0
var fails:=0
func ok(cond:bool,msg:String)->void:
	checks+=1
	if not cond:fails+=1;print("FAIL ",msg)
func _initialize()->void:
	for id in EXPECT:
		var w:=World.new();root.add_child(w)
		C.build(w,id,Vector3.ZERO)
		var n:=w.get_node_or_null("CivicInterior_"+id)
		ok(n!=null,id+" room node")
		var dressing:Array=[]
		for child in n.get_children():
			if child.name.begins_with("CivicDressing_"):dressing.append(child)
		ok(dressing.size()==EXPECT[id][0],id+" joined meshes %d==%d"%[dressing.size(),EXPECT[id][0]])
		ok(w.colliders==EXPECT[id][1],id+" colliders %d==%d"%[w.colliders,EXPECT[id][1]])
		for d in dressing:
			ok(d is MeshInstance3D and d.mesh!=null,id+" "+d.name+" has mesh")
			ok(d.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,id+" "+d.name+" shadow off")
			var aabb:AABB=d.mesh.get_aabb()
			ok(aabb.size.x>0.0 and aabb.size.y>0.0 and aabb.size.z>0.0,id+" "+d.name+" aabb nonzero")
			# Authored dressing stays inside the 12x9 room footprint.
			ok(aabb.position.x>=-6.0 and aabb.end.x<=6.0 and aabb.position.z>=-4.5 and aabb.end.z<=4.5,id+" "+d.name+" inside room")
		ok(n.get_node_or_null("CapitalRoomRecord")!=null,id+" record label kept")
		ok(n.get_node_or_null("CapitalRoomHost")!=null,id+" host kept")
		w.queue_free()
	print("lebellia_civic_join_smoke %d checks %d fails"%[checks,fails])
	quit(1 if fails>0 else 0)
