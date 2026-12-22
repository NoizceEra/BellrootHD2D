extends SceneTree
## Placement perf: bark cavern code dressing joined per material
## (was 27-36 meshes/room, now 5: earth/stone/light/entrance stone/glow).
const A=preload("res://scripts/bark_cavern_art.gd")
const B=preload("res://scripts/bark_caverns.gd")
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
	for id in B.ROOMS:
		var w:=World.new();root.add_child(w)
		A.build(w,id,Vector3.ZERO)
		var n:=w.get_node_or_null("BarkCavernArt_"+id)
		ok(n!=null,id+" art host")
		var dressing:Array=[]
		if n!=null:
			for child in n.get_children():
				if child.name.begins_with("BarkDressing_"):dressing.append(child)
		ok(dressing.size()==5,id+" joined meshes %d==5"%dressing.size())
		ok(w.colliders==4,id+" colliders %d==4"%w.colliders)
		for d in dressing:
			ok(d is MeshInstance3D and d.mesh!=null,id+" "+d.name+" has mesh")
			var aabb:AABB=d.mesh.get_aabb()
			ok(aabb.size.x>0.0 and aabb.size.y>0.0 and aabb.size.z>0.0,id+" "+d.name+" aabb nonzero")
			# Shell exceeds the 12x9 footprint: side walls x=+-6.5, back z=-5.
			ok(aabb.position.x>=-6.5 and aabb.end.x<=6.5 and aabb.position.z>=-5.0 and aabb.end.z<=4.5,id+" "+d.name+" inside shell")
		var labels:=0
		for child in w.get_children():
			if child is Label3D:labels+=1
		var want_labels:int=B.ROOMS[id].links.size()+1+(1 if B.TRADERS.has(id) else 0)
		ok(labels==want_labels,id+" labels %d==%d"%[labels,want_labels])
		ok(w.get_node_or_null("BarkEcology_"+id)!=null,id+" ecology kept")
		if B.ROOMS[id].get("form","")=="sanctuary":
			ok(w.get_node_or_null("NestHabitat_"+id)!=null,id+" habitat kept")
		w.queue_free()
	# External entrance marker joins to 2 meshes, label kept.
	var w2:=World.new();root.add_child(w2)
	A.entrance(w2,Vector3.ZERO,"Seedroot Burrow")
	var host:=w2.get_node_or_null("BarkCavernArt_entrance")
	ok(host!=null and host.get_child_count()==2,"entrance joined meshes ==2")
	print("bark_cavern_join_smoke %d checks %d fails"%[checks,fails])
	quit(1 if fails>0 else 0)
