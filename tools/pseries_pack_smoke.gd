extends SceneTree
## Local prototype only. The normal Web export retains these assets until a
## browser delivery, digest verification and fallback design passes acceptance.
func _initialize()->void:
	var path:="res://build/qa/pseries/ambient-pilot.pck"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries"))
	var packer:=PCKPacker.new()
	if packer.pck_start(path)!=OK:
		quit(1)
		return
	var assets: Array[String]=["falling-leaves","fog"]
	var checks: Dictionary={}
	for id in assets:
		for ext in [".png",".json"]:
			var source: String="res://art/vfx/weather/"+id+"/"+id+"-web"+ext
			var dest: String="res://bellroot_optional/ambient/"+id+ext
			checks[dest]=FileAccess.get_sha256(source)
			if checks[dest].is_empty() or packer.add_file(dest,source)!=OK:
				quit(1)
				return
	if packer.flush()!=OK:
		quit(1)
		return
	var absolute:=ProjectSettings.globalize_path(path)
	var archive:=FileAccess.open(absolute,FileAccess.READ)
	if archive==null:
		quit(1)
		return
	var bytes:=archive.get_length()
	archive.close()
	var digest:=FileAccess.get_sha256(absolute)
	if bytes<=0 or digest.length()!=64 or not ProjectSettings.load_resource_pack(absolute,false):
		quit(1)
		return
	for dest in checks:
		if FileAccess.get_sha256(dest)!=checks[dest]:
			push_error("Pack asset digest mismatch")
			quit(1)
			return
		if dest.ends_with(".png"):
			var img:=Image.new()
			if img.load_png_from_buffer(FileAccess.get_file_as_bytes(dest))!=OK or img.is_empty():
				quit(1)
				return
		else:
			var data=JSON.parse_string(FileAccess.get_file_as_string(dest))
			if not data is Dictionary or data.get("frames",[]).is_empty():
				quit(1)
				return
	var f:=FileAccess.open("res://build/qa/pseries/pack.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"mode":"local prototype","bytes":bytes,"sha256":digest,"assets":checks}, "  "))
	f.close()
	print("PSERIES_PACK_PASS ",bytes," bytes; ",checks.size()," files")
	quit(0)
