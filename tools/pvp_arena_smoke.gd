extends SceneTree
const Arena=preload("res://scripts/world_pvp_arena.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var a=Arena.new()
	root.add_child(a)
	var meshes:=0
	var labels:=0
	var bodies:=0
	for n in a.get_children():
		if n is MeshInstance3D:meshes+=1
		if n is Label3D:labels+=1
		if n is CollisionObject3D:bodies+=1
	var ok:=meshes==8 and labels==1 and bodies==0
	print("PVP_ARENA ",meshes," meshes, ",labels," labels, ",bodies," collision objects")
	quit(0 if ok else 1)
