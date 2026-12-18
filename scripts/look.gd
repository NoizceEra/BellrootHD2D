## Stacks body, outfit, hat and weapon layers into one frame, nearest pixel wins, then outlines it.
## Existing look IDs retain their format; Field Wardrobe selections append a suffix.

const FieldWardrobe := preload("res://scripts/field_wardrobe.gd")
const FIELD_DIR := "res://art/field_wardrobe/"
const FIELD_OPTIONAL := "res://bellroot_optional/field/"
const Packs := preload("res://scripts/pack_catalog.gd")
const REN_DIR := "res://art/renaissance_wardrobe/"
const REN_OPTIONAL := "res://bellroot_optional/wardrobe/"
const HER_DIR := "res://art/heritage_wardrobe/"
const HER_OPTIONAL := "res://bellroot_optional/heritage/"
const CLASSIC_DIR := "res://art/layers/"
## Byte-identical classic-layer sheets (placeholder depth maps, regalia
## shared across poses) ship once on web: the alias PNGs are excluded in
## export_presets.cfg and resolved to their canonical sheet here.
## tools/export_filter_audit.py fails if an alias diverges from its
## canonical, loses its exclusion, or a new duplicate ships unaliased.
const LAYER_ALIASES := {
	"cast_helm_d": "cast_boughcap_d", "cast_leather1_d": "cast_boughwarden_d",
	"cast_sky_dancer_d": "cast_order_windblade_d", "cast_sky_plate_d": "cast_order_knight_d",
	"cast_sky_ranger_d": "cast_order_ranger_d", "cast_sky_rider_d": "cast_order_skywarden_d",
	"cast_sky_robe_d": "cast_order_arcanist_d", "cast_skybastion_d": "cast_order_knight_crest_d",
	"cast_skyfeather_d": "cast_order_ranger_crest_d", "cast_skygoggles_d": "cast_order_skywarden_crest_d",
	"cast_skyhalo_d": "cast_order_arcanist_crest_d", "cast_skymask_d": "cast_order_windblade_crest_d",
	"cast_staff4_d": "cast_staff1_d", "heavy_helm_d": "heavy_boughcap_d",
	"heavy_leather1_d": "heavy_boughwarden_d", "heavy_sky_dancer_d": "heavy_order_windblade_d",
	"heavy_sky_plate_d": "heavy_order_knight_d", "heavy_sky_ranger_d": "heavy_order_ranger_d",
	"heavy_sky_rider_d": "heavy_order_skywarden_d", "heavy_sky_robe_d": "heavy_order_arcanist_d",
	"heavy_skybastion_d": "heavy_order_knight_crest_d", "heavy_skyfeather_d": "heavy_order_ranger_crest_d",
	"heavy_skygoggles_d": "heavy_order_skywarden_crest_d", "heavy_skyhalo_d": "heavy_order_arcanist_crest_d",
	"heavy_skymask_d": "heavy_order_windblade_crest_d", "melee_antlers": "heavy_antlers",
	"melee_antlers_d": "heavy_antlers_d", "melee_banner": "heavy_banner",
	"melee_banner_d": "heavy_banner_d", "melee_boughcap": "heavy_boughcap",
	"melee_boughcap_d": "heavy_boughcap_d", "melee_cape": "heavy_cape",
	"melee_cape_d": "heavy_cape_d", "melee_crown": "heavy_crown",
	"melee_crown_d": "heavy_crown_d", "melee_halo": "heavy_halo",
	"melee_halo_d": "heavy_halo_d", "melee_helm": "heavy_helm",
	"melee_helm_d": "heavy_boughcap_d", "melee_hood": "heavy_hood",
	"melee_hood_d": "heavy_hood_d", "melee_leather1_d": "melee_boughwarden_d",
	"melee_mantle": "heavy_mantle", "melee_mantle_d": "heavy_mantle_d",
	"melee_order_arcanist_crest": "heavy_order_arcanist_crest", "melee_order_arcanist_crest_d": "heavy_order_arcanist_crest_d",
	"melee_order_knight_crest": "heavy_order_knight_crest", "melee_order_knight_crest_d": "heavy_order_knight_crest_d",
	"melee_order_ranger_crest_d": "heavy_order_ranger_crest_d", "melee_order_skywarden_crest": "heavy_order_skywarden_crest",
	"melee_order_skywarden_crest_d": "heavy_order_skywarden_crest_d", "melee_order_windblade_crest": "heavy_order_windblade_crest",
	"melee_order_windblade_crest_d": "heavy_order_windblade_crest_d", "melee_sky_dancer_d": "melee_order_windblade_d",
	"melee_sky_plate_d": "melee_order_knight_d", "melee_sky_ranger_d": "melee_order_ranger_d",
	"melee_sky_rider_d": "melee_order_skywarden_d", "melee_sky_robe_d": "melee_order_arcanist_d",
	"melee_skybastion": "heavy_skybastion", "melee_skybastion_d": "heavy_order_knight_crest_d",
	"melee_skyfeather_d": "heavy_order_ranger_crest_d", "melee_skygoggles": "heavy_skygoggles",
	"melee_skygoggles_d": "heavy_order_skywarden_crest_d", "melee_skyhalo": "heavy_skyhalo",
	"melee_skyhalo_d": "heavy_order_arcanist_crest_d", "melee_skymask": "heavy_skymask",
	"melee_skymask_d": "heavy_order_windblade_crest_d", "melee_veil": "heavy_veil",
	"melee_veil_d": "heavy_veil_d", "melee_wings": "heavy_wings",
	"melee_wings_d": "heavy_wings_d", "melee_wizard": "heavy_wizard",
	"melee_wizard_d": "heavy_wizard_d", "shoot_helm_d": "shoot_boughcap_d",
	"shoot_leather1_d": "shoot_boughwarden_d", "shoot_sky_dancer_d": "shoot_order_windblade_d",
	"shoot_sky_plate_d": "shoot_order_knight_d", "shoot_sky_ranger_d": "shoot_order_ranger_d",
	"shoot_sky_rider_d": "shoot_order_skywarden_d", "shoot_sky_robe_d": "shoot_order_arcanist_d",
	"shoot_skybastion_d": "shoot_order_knight_crest_d", "shoot_skyfeather_d": "shoot_order_ranger_crest_d",
	"shoot_skygoggles_d": "shoot_order_skywarden_crest_d", "shoot_skyhalo_d": "shoot_order_arcanist_crest_d",
	"shoot_skymask_d": "shoot_order_windblade_crest_d",
}
const IMAGE_CAP := 40
const FRAME_CAP := 384
const HEAD_REGALIA := ["crown", "antlers", "halo", "veil"]

const REGIONAL_PREVIEW:={"survey-lantern-coat":"top","rootside-hearth-apron":"top","rootside-archive-robe":"top","lumenwater-trail-mail":"top","lebellia-civic-coat":"top","cloudgrove-wind-robe":"top","rootglass-greaves":"pants","survey-step-boots":"feet"}
const REGIONAL_DIR:="res://art/underroot/wardrobe/"
const CELL := 80
const OUTFITS := {"robe0": "Cloth Robe", "robe1": "Mistweave Robe", "robe2": "Chorus Vestment",
	"leather0": "Leather Jerkin", "leather1": "Rootbark Jerkin", "leather2": "Chorus Leathers",
	"plate0": "Plate Armour", "plate1": "Silverpeal Plate", "plate2": "Chorus Plate",
	"sky_robe": "Skyweaver Robe", "sky_ranger": "Galefeather Mantle", "sky_dancer": "Stormdancer Garb", "sky_rider": "Windrider Harness", "sky_plate": "Bastion Cloudplate","order_arcanist":"Astral Concord Vestments","order_ranger":"Starline Regalia","order_windblade":"Quillstorm Attire","order_knight":"Citadel Vow Plate","order_skywarden":"Rootwind Harness"}
const HATS := {"none": "Bare Head", "hood": "Halo Hood", "wizard": "Pointed Hat", "helm": "Crested Helm"}
## weapon type -> pose set the layers were rendered in
const POSES := {"staff": "cast", "sword": "melee", "hook": "melee", "hammer": "heavy", "bow": "shoot", "lance": "heavy"}
const TIERS := 3
## Headgear that comes with a particular armour; offered in the wardrobe once that armour is owned.
const SET_HATS := {"skyhalo": "Skyweaver Circlet", "skyfeather": "Galefeather Cap", "skymask": "Stormdancer Cowl",
	"skygoggles": "Windrider Helm", "skybastion": "Bastion Great Helm","order_arcanist_crest":"Concord Circlet","order_ranger_crest":"Starline Cap","order_windblade_crest":"Quillstorm Cowl","order_knight_crest":"Citadel Helm","order_skywarden_crest":"Rootwind Helm"}
const RIM := Color(0.07, 0.04, 0.11, 1.0)

static var _images := {}
static var _frames := {}
static var request_wardrobe_pack:Callable
static var _pack_retry:Dictionary={}
static var _pack_present:Dictionary={}
static var asset_generation:=0

static func optional_ready(id:String)->void:
	if not id in Packs.AMBIENT:
		_pack_retry.erase(id)
		_frames.clear()
		asset_generation+=1

static func _ensure_pack(id:String)->void:
	if not OS.has_feature("web") or not request_wardrobe_pack.is_valid():
		return
	var parts:=id.split("|",true,1)
	if parts.size()!=2:
		return
	var base:=parts[0].split(".")
	if base.size()<3:
		return
	var pose:String=POSES.get(base[2].left(-1),"cast")
	var ren:=false
	var her:=false
	for key in parts[1].split(","):
		ren=ren or key in FieldWardrobe.RENAISSANCE
		her=her or key in FieldWardrobe.HERITAGE
		var group:=FieldWardrobe.art_group(key)
		if group!="":
			_request_collection(group+"-",FIELD_OPTIONAL,key,pose)
		if FieldWardrobe.is_closed_head(key):
			_request_collection("fieldtrim-",FIELD_OPTIONAL,"covered-body-base",pose)
	if ren:
		_request_collection("wardrobe-",REN_OPTIONAL,"wayfarer-coat",pose)
	if her:
		_request_collection("heritage-",HER_OPTIONAL,"reedmerchant-vest",pose)

static func _request_collection(prefix:String,folder:String,sample:String,pose:String)->void:
	var file:=pose+"_"+sample+".png"
	if _pack_present.has(folder+file):
		return
	if FileAccess.file_exists(folder+file) or (folder==FIELD_OPTIONAL and ResourceLoader.exists(FIELD_DIR+file,"Texture2D")):
		_pack_present[folder+file]=true
		return
	var pack:=prefix+pose
	var now:=Time.get_ticks_msec()
	if now<int(_pack_retry.get(pack,0)):
		return
	_pack_retry[pack]=now+31000
	request_wardrobe_pack.call_deferred(pack)

static func id_of(look: Dictionary) -> String:
	var id := "look:%s.%s.%s" % [look.outfit, look.hat, look.weapon]
	for piece in look.get("regalia", []):
		id += "." + piece      # "crown~ffcc00": a pale layer and its tint
	var field: String = look.get("field", "")
	if field != "":
		id += "|" + field
	return id

static func _image(stem: String) -> Image:
	if stem.begins_with(CLASSIC_DIR):
		var layer_name := stem.trim_prefix(CLASSIC_DIR)
		if LAYER_ALIASES.has(layer_name):
			stem = CLASSIC_DIR + LAYER_ALIASES[layer_name]
	if _images.has(stem):
		var cached_image:Image=_images[stem]
		# Promote hits so the sheets used by current actors survive eviction.
		_images.erase(stem)
		_images[stem]=cached_image
		return cached_image
	var path := stem + ".png"
	var img:Image
	if stem.begins_with(FIELD_OPTIONAL) or stem.begins_with(REN_OPTIONAL) or stem.begins_with(HER_OPTIONAL) or (stem.begins_with(REGIONAL_DIR) and not OS.has_feature("web")):
		if not FileAccess.file_exists(path):
			return null
		img=Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:
			return null
	else:
		if not ResourceLoader.exists(path,"Texture2D"):
			return null
		var texture:=ResourceLoader.load(path,"Texture2D") as Texture2D
		if texture==null:
			return null
		img=texture.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed() and img.decompress() != OK:
		return null
	img.convert(Image.FORMAT_RGBA8)
	var cap: int=12 if preload("res://scripts/lite.gd").on() else IMAGE_CAP
	while _images.size() >= cap:
		_images.erase(_images.keys().front())
	_images[stem] = img
	return img

static func _field_layer(pose: String, key: String) -> String:
	if key == "":
		return ""
	var stem := FIELD_DIR + "%s_%s" % [pose, key]
	if not ResourceLoader.exists(stem+".png","Texture2D"):
		stem=FIELD_OPTIONAL+"%s_%s" % [pose,key]
	if key in FieldWardrobe.RENAISSANCE:
		stem=REN_DIR+"%s_%s" % [pose,key]
		if not ResourceLoader.exists(stem+".png","Texture2D"):
			stem=REN_OPTIONAL+"%s_%s" % [pose,key]
	if key in FieldWardrobe.HERITAGE:
		stem=HER_DIR+"%s_%s" % [pose,key]
		if not ResourceLoader.exists(stem+".png","Texture2D"):
			stem=HER_OPTIONAL+"%s_%s" % [pose,key]
	var colour := _image(stem)
	var depth := _image(stem + "_d")
	if colour == null or depth == null:
		return ""
	if colour.get_size() != Vector2i(CELL * 15, CELL * 8) or depth.get_size() != colour.get_size():
		return ""
	return stem

static func _classic_layer(pose: String, entry: String) -> String:
	return CLASSIC_DIR + pose + "_" + entry

static func _layer_entries(parts: PackedStringArray, pose: String, field: Dictionary) -> Array[String]:
	var entries: Array[String] = []
	var head := _field_layer(pose, field.get("head", ""))
	var closed := head != "" and FieldWardrobe.is_closed_head(field.get("head", ""))
	var body := _field_layer(pose, "covered-body-base") if closed else ""
	# Full-cover art only replaces the face if both textures have been imported.
	if closed and body == "":
		head = ""
		closed = false
	entries.append(body if closed else _classic_layer(pose, "body"))
	var top := _field_layer(pose, field.get("top", ""))
	entries.append(top if top != "" else _classic_layer(pose, parts[0]))
	var cloak := _field_layer(pose, field.get("cloak", ""))
	if cloak != "":
		entries.append(cloak)
	for slot in ["pants", "feet"]:
		var extra := _field_layer(pose, field.get(slot, ""))
		if extra != "":
			entries.append(extra)
	if head != "":
		entries.append(head)
	elif parts[1].get_slice("~", 0) != "none":
		entries.append(_classic_layer(pose, parts[1]))
	for i in range(3, parts.size()):
		if not closed or parts[i].get_slice("~", 0) not in HEAD_REGALIA:
			entries.append(_classic_layer(pose, parts[i]))
	if not closed:
		for slot in ["face", "mouth"]:
			var extra := _field_layer(pose, field.get(slot, ""))
			if extra != "":
				entries.append(extra)
	var skin: String = field.get("staff","")
	var staff := _field_layer(pose,skin) if FieldWardrobe.WEAPON_FAMILIES.get(skin,"")==parts[2].left(-1) else ""
	entries.append(staff if staff != "" else _classic_layer(pose, parts[2]))
	return entries

static func compose(id: String, dir: int, col: int) -> Image:
	_ensure_pack(id)
	var sections := id.trim_prefix("look:").split("|", true, 1)
	var parts := sections[0].split(".")
	if parts.size() < 3 or dir < 0 or dir >= 8 or col < 0 or col >= 15:
		return Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	var pose: String = POSES.get(parts[2].left(-1), "cast")
	var field := FieldWardrobe.decode(sections[1]) if sections.size() > 1 else {}
	var names := _layer_entries(parts, pose, field)
	return _compose_layers(names,dir,col)

## Explicit non-persistent candidate wardrobe. No public look-ID or ownership changes.
static func compose_regional(id:String,dir:int,col:int,choices:Dictionary)->Image:
	if OS.has_feature("web") or not "--qa-underroot-routes" in OS.get_cmdline_user_args():
		return compose(id,dir,col)
	var sections:=id.trim_prefix("look:").split("|",true,1)
	var parts:=sections[0].split(".")
	if parts.size()<3 or dir<0 or dir>=8 or col<0 or col>=15:return compose(id,dir,col)
	var pose:String=POSES.get(parts[2].left(-1),"cast")
	var field:=FieldWardrobe.decode(sections[1]) if sections.size()>1 else {}
	if choices.get("hat","")=="helm":parts[1]="helm"
	var names:=_layer_entries(parts,pose,field)
	var tint:Variant=choices.get("tint","")
	if tint is String and tint in ["8ad8c7","d5a36d","7ed9ca","c7a16a","b9a0d2","9ac6d8"] and not names.is_empty():
		names[names.size()-1]=names[-1].get_slice("~",0)+"~"+tint
	for slot in ["top","pants","feet"]:
		var piece:Variant=choices.get(slot,"")
		if not piece is String or REGIONAL_PREVIEW.get(piece,"")!=slot:continue
		var stem:=REGIONAL_DIR+pose+"_"+str(piece)
		var colour:=_image(stem)
		var depth:=_image(stem+"_d")
		if colour==null or depth==null or colour.get_size()!=Vector2i(CELL*15,CELL*8) or depth.get_size()!=colour.get_size():continue
		if slot=="top":names[1]=stem
		else:names.insert(2,stem)
	return _compose_layers(names,dir,col)

static func _compose_layers(names:Array[String],dir:int,col:int)->Image:
	var region := Rect2i(col * CELL, dir * CELL, CELL, CELL)
	var out := PackedByteArray()
	out.resize(CELL * CELL * 4)
	var near := PackedByteArray()
	near.resize(CELL * CELL)
	near.fill(255)
	for entry in names:
		var stem := entry.get_slice("~", 0)
		var tint := Color(entry.get_slice("~", 1)) if "~" in entry else Color.WHITE
		var atlas := _image(stem)
		var depth_atlas := _image(stem + "_d")
		if atlas == null or depth_atlas == null:
			continue
		if not Rect2i(Vector2i.ZERO, atlas.get_size()).encloses(region) or not Rect2i(Vector2i.ZERO, depth_atlas.get_size()).encloses(region):
			continue
		var colour := atlas.get_region(region).get_data()
		var depth := depth_atlas.get_region(region).get_data()
		for p in CELL * CELL:
			var i := p * 4
			# later layers win ties, so clothes sit over skin
			if colour[i + 3] > 127 and depth[i] <= near[p]:
				near[p] = depth[i]
				out[i] = int(colour[i] * tint.r)
				out[i + 1] = int(colour[i + 1] * tint.g)
				out[i + 2] = int(colour[i + 2] * tint.b)
				out[i + 3] = 255
	var img := Image.create_from_data(CELL, CELL, false, Image.FORMAT_RGBA8, out)
	for y in CELL:
		for x in CELL:
			if out[(y * CELL + x) * 4 + 3] > 0:
				continue
			if (x > 0 and out[(y * CELL + x - 1) * 4 + 3] > 0) or (x < CELL - 1 and out[(y * CELL + x + 1) * 4 + 3] > 0) \
					or (y > 0 and out[((y - 1) * CELL + x) * 4 + 3] > 0) or (y < CELL - 1 and out[((y + 1) * CELL + x) * 4 + 3] > 0):
				img.set_pixel(x, y, RIM)
	return img

static func cached_frame(id: String, dir: int, col: int) -> Texture2D:
	_ensure_pack(id)
	return _frames.get("%s/%d/%d" % [id, dir, col]) as Texture2D

static func frame(id: String, dir: int, col: int) -> Texture2D:
	_ensure_pack(id)
	var key := "%s/%d/%d" % [id, dir, col]
	if not _frames.has(key):
		if _frames.size() >= FRAME_CAP:
			_frames.erase(_frames.keys().front())
		_frames[key] = ImageTexture.create_from_image(compose(id, dir, col))
	return _frames[key]
