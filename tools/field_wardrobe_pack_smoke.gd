extends SceneTree
## The web export leaves art/field_wardrobe out, so every sheet there must be in exactly one optional pack.
## Editor:  godot --headless --path . --script tools/field_wardrobe_pack_smoke.gd
## Export:  godot --headless --main-pack build/web/index.pck --script <this file> -- <packs folder>
##          mounts the built packs over the real web content and composes every piece from them.
const Catalog:=preload("res://scripts/pack_catalog.gd")
const Wardrobe:=preload("res://scripts/field_wardrobe.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize()->void:
	var Look=load("res://scripts/look.gd")
	var seen:Dictionary={}
	for id:String in Catalog.IDS:
		if id.get_slice("-",0) in Catalog.FIELD_GROUPS:
			for entry in Catalog.files(id):
				check(not seen.has(entry.source),"Sheet packed twice "+entry.source)
				seen[entry.source]=entry.destination
	var args:=OS.get_cmdline_user_args()
	if args.is_empty():
		var on_disk:=0
		for file in DirAccess.get_files_at("res://art/field_wardrobe"):
			if file.ends_with(".png"):
				on_disk+=1
				check(seen.has("res://art/field_wardrobe/"+file),"Sheet in no pack: "+file)
		check(on_disk==seen.size(),"Pack list names %d sheets, folder has %d"%[seen.size(),on_disk])
	else:
		var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(args[0].path_join("manifest.json")))
		for source:String in seen:
			check(not ResourceLoader.exists(source,"Texture2D"),"Core export still carries "+source)
		for id:String in Catalog.IDS:
			var r:Dictionary=manifest.get(id,{})
			var path:String=args[0].path_join(str(r.get("file","")))
			check(FileAccess.get_sha256(path)==r.get("sha256","") and int(r.get("bytes",0))<=Catalog.MAX_BYTES,"Pack digest and size "+id)
			check(ProjectSettings.load_resource_pack(path,false),"Cannot mount "+id)
			for entry in Catalog.files(id):
				check(FileAccess.file_exists(entry.destination),"Missing after mount "+entry.destination)
				if str(entry.destination).ends_with(".png") and not id in Catalog.AMBIENT:
					var img:Image=Look._image(str(entry.destination).trim_suffix(".png"))
					check(img!=null and img.get_size()==Vector2i(1200,640),"Bad sheet "+entry.destination)
		# A worn piece must change pixels once its pack is mounted.
		for pair in [["top","barkplate"],["pants","orchard-breeches"],["head","bellward-greathelm"],["face","brass-spectacles"]]:
			var look:Dictionary={}
			Wardrobe.set_slot(look,pair[0],pair[1])
			# Some pieces are hidden from one side (breeches under a robe seen head on), so try every direction.
			var drew:=false
			for dir in 8:
				var plain:Image=Look.compose("look:robe0.none.staff0",dir,0)
				var dressed:Image=Look.compose("look:robe0.none.staff0|"+Wardrobe.encode(look,"staff"),dir,0)
				drew=drew or plain.get_data()!=dressed.get_data()
			check(drew,"Piece did not draw: "+pair[1])
	print("FIELD_PACK_SMOKE sheets=",seen.size()," failures=",failures)
	quit(0 if failures==0 else 1)
