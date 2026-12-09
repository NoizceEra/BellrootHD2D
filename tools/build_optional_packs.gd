extends SceneTree
## Build data-only, content-addressed sidecars. No scripts or overrides.
const IDS:=["falling-leaves","fog"]
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:
		quit(2)
		return
	var out:=args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var manifest:Dictionary={}
	for id in IDS:
		var temp:=out.path_join(id+".tmp")
		var pack:=PCKPacker.new()
		if pack.pck_start(temp)!=OK:
			quit(1)
			return
		for ext in [".png",".json"]:
			var src:String="res://art/vfx/weather/"+id+"/"+id+"-web"+ext
			var dest:String="res://bellroot_optional/ambient/"+id+ext
			if pack.add_file(dest,src)!=OK:
				quit(1)
				return
		if pack.flush()!=OK:
			quit(1)
			return
		var sha:=FileAccess.get_sha256(temp)
		var f:=FileAccess.open(temp,FileAccess.READ)
		var size:=f.get_length()
		f.close()
		var name:String=id+"-"+sha+".pck"
		if DirAccess.rename_absolute(temp,out.path_join(name))!=OK:
			quit(1)
			return
		manifest[id]={"file":name,"sha256":sha,"bytes":size}
	var f:=FileAccess.open(out.path_join("manifest.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(manifest)+"\n")
	f.close()
	print("OPTIONAL_PACKS_BUILT ",JSON.stringify(manifest))
	quit(0)
