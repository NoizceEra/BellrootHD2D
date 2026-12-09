extends SceneTree
const Look=preload("res://scripts/look.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
const Catalog=preload("res://scripts/pack_catalog.gd")
const Unlocks=preload("res://scripts/wardrobe_unlocks.gd")
const Willow=preload("res://scripts/willowmere.gd")
const PRESETS=["Wayfarer","Hearthkeeper","Archive Scholar","Blossom Festival","Marsh Scout","Rootwarden","Shell Knight","Royal Guardian"]
const FAMILIES=["hook","staff","staff","staff","bow","hook","hammer","sword"]
const COLORS=[Color("25392e"),Color("2c3833")]
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func earned_in(flags:Dictionary)->int:
	return Wardrobe.RENAISSANCE.filter(func(id):return Unlocks.earned(flags,id)).size()
func _run()->void:
	var flags:Dictionary={"discovered_regions":["Chimecross"],"renaissance":{},"professions":{},"dungeons":{},"inspected_sites":[]}
	check(earned_in(flags)==0,"New character starts without earned cosmetics")
	check(Unlocks.earned(flags,"barkplate"),"Classic wardrobe remains available")
	check(not Unlocks.preset_earned(flags,"Royal Guardian"),"Locked royal preset")
	check(Unlocks.RULES.size()==Wardrobe.RENAISSANCE.size()+Wardrobe.HERITAGE.size(),"Every new item has a rule")
	for key in Wardrobe.RENAISSANCE:
		check(Unlocks.RULES.has(key),"Missing unlock rule "+key)
		check(not Unlocks.hint(key).is_empty(),"Missing unlock hint "+key)
	flags.discovered_regions.append_array(["Reedmarsh","Weeping Roots"])
	check(earned_in(flags)==2,"Travel reward")
	flags.professions={"angling":5,"archiving":5,"herbalism":5}
	flags.renaissance.home=true
	flags.dungeons.sunken=1
	flags.inspected_sites=Willow.SITES.keys()
	flags.renaissance.expeditions=1
	check(earned_in(flags)==16,"Progress unlocks all except royal")
	flags.renaissance.expeditions=3
	flags.renaissance.pledge="keepers"
	check(earned_in(flags)==19 and Unlocks.preset_earned(flags,"Royal Guardian"),"Royal milestone")
	var restored:Variant=JSON.parse_string(JSON.stringify(flags))
	check(earned_in(restored)==19,"Unlocks derived identically after save")
	var out:=Image.create_empty(960,720,false,Image.FORMAT_RGBA8)
	out.fill(Color("243a31"))
	var count:=0
	for i in PRESETS.size():
		var look_flags:Dictionary={}
		check(Wardrobe.set_preset(look_flags,PRESETS[i]),"Missing preset "+PRESETS[i])
		var family:String=FAMILIES[i]
		var id:String="look:robe0.none."+family+"0|"+Wardrobe.encode(look_flags,family)
		for d in 8:
			for c in [0,5,10,12,14]:
				var pic:=Look.compose(id,d,c)
				check(not pic.is_empty() and pic.get_used_rect().has_area(),"Blank composite "+id)
				count+=1
				if d in [0,2,4] and c==0:
					var scaled:=pic.duplicate()
					scaled.resize(160,160,Image.INTERPOLATE_NEAREST)
					var pos:=Vector2i((i%2)*480+(d/2)*160,(i/2)*180)
					out.blend_rect(scaled,Rect2i(0,0,160,160),pos)
	# Every weapon must change rendered pixels only for its correct family.
	for skin in Wardrobe.RENAISSANCE:
		if not Wardrobe.WEAPON_FAMILIES.has(skin):
			continue
		var family:String=Wardrobe.WEAPON_FAMILIES[skin]
		var look:Dictionary={}
		check(Wardrobe.set_slot(look,"staff",skin),"Missing skin")
		check(Wardrobe.encode(look,"lance").is_empty(),"Cross-family weapon skin")
		var id:="look:robe0.none."+family+"0"
		check(Look.compose(id,0,0).get_data()!=Look.compose(id+"|"+Wardrobe.encode(look,family),0,0).get_data(),"Unchanged weapon pixels "+skin)
	var imported:=0
	for id in Catalog.IDS:
		if not id.begins_with("wardrobe-"):
			continue
		for entry in Catalog.files(id):
			check(ResourceLoader.exists(entry.source,"Texture2D"),"Missing import "+entry.source)
			imported+=1
	check(imported==122,"Wrong PNG count")
	var folder:="res://build/qa/ren06"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	check(out.save_png(folder+"/ensembles.png")==OK,"Preview output")
	# A build-generated local manifest can verify the same raw images the browser will use.
	var pack_dir:=folder+"/packs/"
	var manifest_path:=pack_dir+"manifest.json"
	if FileAccess.file_exists(manifest_path):
		var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		for id in Catalog.IDS:
			if not id.begins_with("wardrobe-"):
				continue
			check(manifest.has(id),"Pack missing "+id)
			if not manifest.has(id):
				continue
			var r:Dictionary=manifest[id]
			var path:=ProjectSettings.globalize_path(pack_dir+str(r.file))
			check(FileAccess.get_sha256(path)==r.sha256 and int(r.bytes)<=Catalog.MAX_BYTES,"Pack digest/size "+id)
			check(ProjectSettings.load_resource_pack(path,false),"Cannot mount "+id)
			for entry in Catalog.files(id):
				var stem:String=entry.destination.trim_suffix(".png")
				var img:=Look._image(stem)
				check(img!=null and img.get_size()==Vector2i(1200,640),"Raw pack image "+stem)
			var before:=Look.asset_generation
			Look.optional_ready(id)
			check(Look.asset_generation==before+1,"Frame invalidation")
	print("REN06_GODOT", " composites=",count," imported=",imported," failures=",failures," cache=",Look._images.size())
	check(Look._images.size()<=Look.IMAGE_CAP,"Atlas cache limit")
	quit(0 if failures==0 else 1)
