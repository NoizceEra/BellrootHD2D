extends RefCounted
## Temporary expedition equipment. No global item IDs, no shared entitlement.
const GEAR:={
 "rootglass_sabre":{"slot":"weapon","kit":"blades","power":.09,"haste":-.03,"tint":"8ad8c7"},
 "accord_blades":{"slot":"weapon","kit":"blades","power":.05,"haste":.04,"tint":"d5a36d"},
 "siltbound_staff":{"slot":"weapon","kit":"bellstaff","power":.07,"cost":.04,"tint":"7ed9ca"},
 "ratchet_bow":{"slot":"weapon","kit":"bow","power":.06,"haste":.03,"tint":"c7a16a"},
 "hollow_maul":{"slot":"weapon","kit":"hammer","power":.12,"haste":-.06,"tint":"b9a0d2"},
 "rootglass_hook":{"slot":"weapon","kit":"windhook","power":.07,"haste":.02,"tint":"9ac6d8"},
 "veilcoat":{"slot":"armor","haste":.05,"ward":-.03,"top":"rootside-archive-robe"},
 "siltguard_mail":{"slot":"armor","ward":.09,"haste":-.04,"top":"lumenwater-trail-mail"},
 "brassward_helm":{"slot":"armor","ward":.04,"cost":.04,"hat":"helm"},
 "memory_charm":{"slot":"accessory","cost":.05}}
const ICON_ORDER:=["rootglass","reed_fibre","silt_pearl","brass_fragment","memory_thread","bone_dust","lantern_resin","spring_coil","accord_lantern","silt_salve","rootglass_sabre","siltbound_staff","ratchet_bow","hollow_maul","accord_blades","veilcoat","siltguard_mail","brassward_helm","memory_charm","repair_key"]
static var _icons:Dictionary={}
static func icon(id:String)->Texture2D:
	if OS.has_feature("web") or not "--qa-underroot-routes" in OS.get_cmdline_user_args():return null
	var index:=ICON_ORDER.find(id)
	if index<0 and id!="rootglass_hook":return null
	var key:="hook_icon" if id=="rootglass_hook" else "items"
	if not _icons.has(key):
		var im:=Image.load_from_file(ProjectSettings.globalize_path("res://art/underroot/deep/"+key+".png"))
		if im==null:return null
		_icons[key]=ImageTexture.create_from_image(im)
	if index<0:return _icons[key]
	var out:=AtlasTexture.new()
	out.atlas=_icons[key]
	out.region=Rect2((index%5)*40,floori(float(index)/5.0)*40,40,40)
	return out
static func compatible(id:String,kit:String)->bool:
	return GEAR.has(id) and GEAR[id].get("kit",kit)==kit
static func choices(equipped:Dictionary,kit:String)->Dictionary:
	var result:Dictionary={}
	for slot in equipped:
		var id:String=equipped[slot]
		if not compatible(id,kit) or GEAR[id].slot!=slot:continue
		var spec:Dictionary=GEAR[id]
		for key in ["top","hat","tint"]:
			if spec.has(key):result[key]=spec[key]
	return result
