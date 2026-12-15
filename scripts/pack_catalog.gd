extends RefCounted
## Trusted cosmetic pack definitions; only these namespaces may be mounted.
const AMBIENT:=["falling-leaves","fog","god-rays","fireflies"]
const FIELD_GROUPS:=["field","fieldtrim","gear","geartrim"]
const IDS:=["falling-leaves","fog","god-rays","fireflies","field-cast","field-melee","field-heavy","field-shoot","fieldtrim-cast","fieldtrim-melee","fieldtrim-heavy","fieldtrim-shoot","gear-cast","gear-melee","gear-heavy","gear-shoot","geartrim-cast","geartrim-melee","geartrim-heavy","geartrim-shoot","wardrobe-cast","wardrobe-melee","wardrobe-heavy","wardrobe-shoot","heritage-cast","heritage-melee","heritage-heavy","heritage-shoot"]
const Wardrobe:=preload("res://scripts/field_wardrobe.gd")
const MAX_BYTES:=4000000
const FAMILY_POSE:={"staff":"cast","sword":"melee","hook":"melee","hammer":"heavy","bow":"shoot"}
static func source(id:String,ext:String)->String:
	return "res://art/vfx/weather/"+id+"/"+id+"-web"+ext
static func destination(id:String,ext:String)->String:
	return "res://bellroot_optional/ambient/"+id+ext

static func files(id:String)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not IDS.has(id):
		return result
	var group:=id.get_slice("-",0)
	if group in FIELD_GROUPS:
		var group_pose:=id.trim_prefix(group+"-")
		for key in Wardrobe.group_keys(group):
			if Wardrobe.WEAPON_FAMILIES.has(key) and FAMILY_POSE[Wardrobe.WEAPON_FAMILIES[key]]!=group_pose:
				continue
			for ext in [".png","_d.png"]:
				var file:String=group_pose+"_"+key+ext
				result.append({"source":"res://art/field_wardrobe/"+file,"destination":"res://bellroot_optional/field/"+file})
		return result
	if id in AMBIENT:
		for ext in [".png",".json"]:
			result.append({"source":source(id,ext),"destination":destination(id,ext)})
		return result
	var heritage:=id.begins_with("heritage-")
	var pose:=id.trim_prefix("heritage-" if heritage else "wardrobe-")
	for key in (Wardrobe.HERITAGE if heritage else Wardrobe.RENAISSANCE):
		if Wardrobe.WEAPON_FAMILIES.has(key) and FAMILY_POSE[Wardrobe.WEAPON_FAMILIES[key]]!=pose:
			continue
		for ext in [".png","_d.png"]:
			var file:String=pose+"_"+key+ext
			result.append({"source":("res://art/heritage_wardrobe/" if heritage else "res://art/renaissance_wardrobe/")+file,"destination":("res://bellroot_optional/heritage/" if heritage else "res://bellroot_optional/wardrobe/")+file})
	return result
