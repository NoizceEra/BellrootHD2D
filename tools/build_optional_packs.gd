extends SceneTree
## Build data-only, content-addressed sidecars. No scripts or overrides.
const Catalog:=preload("res://scripts/pack_catalog.gd")
const IDS:=Catalog.IDS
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
		for entry in Catalog.files(id):
			if pack.add_file(entry.destination,entry.source)!=OK:
				quit(1)
				return
		if pack.flush()!=OK:
			quit(1)
			return
		var sha:=FileAccess.get_sha256(temp)
		var f:=FileAccess.open(temp,FileAccess.READ)
		var size:=f.get_length()
		f.close()
		if size<=0 or size>Catalog.MAX_BYTES:
			push_error("Optional pack exceeds bounded size: "+id)
			quit(1)
			return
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
