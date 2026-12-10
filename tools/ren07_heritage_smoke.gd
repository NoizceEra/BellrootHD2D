extends SceneTree
const Look=preload("res://scripts/look.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
const Unlocks=preload("res://scripts/wardrobe_unlocks.gd")
const Catalog=preload("res://scripts/pack_catalog.gd")
const Willow=preload("res://scripts/willowmere.gd")
const PRESETS=["Reedmerchant","Fisherfolk","Snowbough","Lantern Guard","Ember Sentinel","Cloud Pilgrim"]
const FAMILIES=["staff","hook","staff","staff","hammer","bow"]
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _run()->void:
	var flags:Dictionary={}
	check(Wardrobe.HERITAGE.size()==16,"Heritage count")
	check(Unlocks.count(flags)==0,"Fresh player has no achievement styles")
	for id in Wardrobe.HERITAGE:
		check(not Unlocks.earned(flags,id) and not Unlocks.hint(id).is_empty(),"Missing unlock rule "+id)
	flags.professions={"archiving":10,"angling":15,"herbalism":5,"artisan":5}
	flags.discovered_regions=["Rimeshelf"]
	flags.renaissance={"home":true}
	flags.inspected_sites=Willow.SITES.keys()
	flags.dungeons={"forge":1}
	flags.sky="free"
	flags.sky_rep=300
	check(Wardrobe.HERITAGE.all(func(id):return Unlocks.earned(flags,id)),"All heritage requirements satisfied")
	var preview:=Image.create_empty(960,540,false,Image.FORMAT_RGBA8)
	preview.fill(Color("243a31"))
	var composites:=0
	for i in PRESETS.size():
		check(Unlocks.preset_earned(flags,PRESETS[i]),"Preset unlock "+PRESETS[i])
		var look:Dictionary={}
		check(Wardrobe.set_preset(look,PRESETS[i]),"Preset selection")
		var id:String="look:robe0.none."+FAMILIES[i]+"0|"+Wardrobe.encode(look,FAMILIES[i])
		for d in 8:
			for c in [0,5,10,12,14]:
				var pic:=Look.compose(id,d,c)
				check(not pic.is_empty() and pic.get_used_rect().has_area(),"Empty composite "+id)
				composites+=1
				if d in [0,2,4] and c==0:
					pic.resize(160,160,Image.INTERPOLATE_NEAREST)
					preview.blend_rect(pic,Rect2i(0,0,160,160),Vector2i((i%2)*480+(d/2)*160,(i/2)*180))
	for skin in Wardrobe.HERITAGE:
		if not Wardrobe.WEAPON_FAMILIES.has(skin):
			continue
		var family:String=Wardrobe.WEAPON_FAMILIES[skin]
		var look:Dictionary={}
		check(Wardrobe.set_slot(look,"staff",skin),"Missing skin")
		check(Wardrobe.encode(look,"lance").is_empty(),"Cross-family weapon skin")
		var id:="look:robe0.none."+family+"0"
		check(Look.compose(id,0,0).get_data()!=Look.compose(id+"|"+Wardrobe.encode(look,family),0,0).get_data(),"Unchanged weapon pixels "+skin)
	var folder:="res://build/qa/ren07"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	check(preview.save_png(folder+"/ensembles.png")==OK,"Preview output")
	var pack_dir:="res://build/qa/ren06/packs/"
	if not FileAccess.file_exists(pack_dir+"manifest.json"):
		var output:Array=[]
		var code:=OS.execute(OS.get_executable_path(),["--headless","--path",ProjectSettings.globalize_path("res://"),"--script","res://tools/build_optional_packs.gd","--",ProjectSettings.globalize_path(pack_dir)],output,true)
		if code!=0:
			push_error("HERITAGE_SMOKE_FAIL: optional pack build failed")
			quit(1)
			return
	var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(pack_dir+"manifest.json"))
	if not parsed is Dictionary:
		push_error("HERITAGE_SMOKE_FAIL: missing or invalid manifest")
		quit(1)
		return
	var manifest:Dictionary=parsed
	var imported:=0
	for id in Catalog.IDS:
		if not id.begins_with("heritage-"):
			continue
		check(manifest.has(id),"Pack missing "+id)
		if not manifest.has(id):
			continue
		var r:Dictionary=manifest[id]
		var path:=ProjectSettings.globalize_path(pack_dir+str(r.file))
		check(FileAccess.get_sha256(path)==r.sha256 and int(r.bytes)<=Catalog.MAX_BYTES,"Pack digest and size")
		check(ProjectSettings.load_resource_pack(path,false),"Cannot mount "+id)
		for entry in Catalog.files(id):
			check(ResourceLoader.exists(entry.source,"Texture2D"),"Import missing")
			var img:=Look._image(entry.destination.trim_suffix(".png"))
			check(img!=null and img.get_size()==Vector2i(1200,640),"Mounted PNG invalid")
			imported+=1
		Look.optional_ready(id)
	check(imported==98,"Expected 98 color/depth sheets")
	check(Look._images.size()<=Look.IMAGE_CAP,"Cache cap")
	print("HERITAGE_SMOKE composites=",composites," imported=",imported," failures=",failures)
	quit(0 if failures==0 else 1)
