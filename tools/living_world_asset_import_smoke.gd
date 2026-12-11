extends SceneTree
# Run in a disposable Godot project with an imported copy of art/living_world.
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var counts:Dictionary={"png":0,"glb":0,"wav":0}
	var dirs:Array[String]=["sprites","icons","portraits","vfx","models","audio"]
	for folder in dirs:
		var dir:String="res://art/living_world/"+folder
		for file in DirAccess.get_files_at(dir):
			var ext:=file.get_extension()
			if not counts.has(ext):continue
			var res:Resource=ResourceLoader.load(dir+"/"+file)
			if res==null:
				push_error("Could not load "+file)
				quit(1)
				return
			if ext=="glb":
				if not res is PackedScene:
					quit(1)
					return
				var node:Node=res.instantiate()
				if node.find_children("*","MeshInstance3D",true,false).is_empty():
					node.free()
					quit(1)
					return
				node.free()
			elif ext=="png" and not res is Texture2D:
				quit(1)
				return
			elif ext=="wav" and not res is AudioStream:
				quit(1)
				return
			counts[ext]+=1
	if counts!= {"png":30,"glb":11,"wav":7}:
		push_error("Unexpected asset count: "+str(counts))
		quit(1)
		return
	print("LIVING_WORLD_ASSET_IMPORT_PASS ",counts)
	quit(0)
