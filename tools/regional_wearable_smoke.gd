extends SceneTree
const W := preload("res://scripts/field_wardrobe.gd")
const L := preload("res://scripts/look.gd")
const I := preload("res://scripts/items.gd")
var passed := 0
var failed := 0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:
		failed+=1
		push_error(label)
func appearance(weapon:String, gear:Dictionary, look:Dictionary={})->String:
	return L.id_of({"outfit":"robe0","hat":"none","weapon":weapon,"field":W.encode_equipped(look,gear,weapon.left(-1))})
func _initialize()->void:
	var entries: Array = []
	for slot in W.ORIGINAL_GEAR_ART:
		for id in W.ORIGINAL_GEAR_ART[slot]:
			entries.append([slot,id,W.ORIGINAL_GEAR_ART[slot][id]])
	for entry in entries:
		var slot:String=entry[0]
		var id:String=entry[1]
		var key:String=entry[2]
		check(I.ITEMS.has(id),"item exists "+id)
		var item:Dictionary=I.ITEMS[id]
		check(item.slot==W.ORIGINAL_GEAR_SLOTS[slot],"slot match")
		if id.begins_with("chimecross_"):
			check(id in I.SHOPS.smith,"starter shop listed")
		elif id.begins_with("innerroads_"):
			check(id in I.SHOPS.tinker and id not in I.SHOPS.smith,"regional shop listed")
		else:
			check(id not in I.SHOPS.smith and id not in I.SHOPS.tinker,"deep recipe-only")
		check(item.tier >= 0 and item.tier <= 3,"tier valid")
		var matches:=I.RECIPES.filter(func(r):return r[1]==id)
		check(matches.size()==1,"one recipe")
		var recipe:Array=matches[0]
		var flags:Dictionary={"bag":recipe[3].duplicate(),"gear":{},"coins":recipe[4]}
		check(I.craft(flags,recipe),"craft")
		check(I.count(flags,id)==1 and flags.coins==0,"craft quantity and fee")
		check(not I.craft(flags,recipe),"no duplicate free craft")
		check(I.equip(flags,id),"equip")
		check(I.count(flags,id)==0 and flags.gear[item.slot]==id,"gear inventory transfer")
		for k in recipe[3]:
			check(I.ITEMS.has(k) and I.count(flags,k)==0,"canonical ingredient spent")
		var before:=flags.duplicate(true)
		var field:=W.encode_equipped({},flags.gear,"staff")
		check(W.decode(field).get(slot,"")==key,"original art mapping")
		check(flags==before,"appearance no inventory mutation")
		check(not I.describe(id).is_empty(),"stats description")
		check(str(item.desc) in I.describe(id),"lore visible in gear description")
		check(I.unequip(flags,item.slot) and I.count(flags,id)==1,"unequip restore")
		check(W.encode_equipped({},flags.gear,"staff")=="","unequip default")
		var icon:Image=load("res://art/icons/"+id+".png").get_image()
		check(icon!=null and icon.get_size()==Vector2i(64,64),"unique icon dimensions")
		check(icon!=null and icon.get_used_rect().has_area(),"unique icon content")
		for weapon in ["staff0","sword0","hammer0","bow0"]:
			var worn:Dictionary={}
			worn[item.slot]=id
			var plain:=appearance(weapon,{})
			var dressed:=appearance(weapon,worn)
			for dir in 8:
				for col in [0,4,10,14]:
					check(L.compose(dressed,dir,col).get_data()!=L.compose(plain,dir,col).get_data(),"visible "+key+" "+weapon+" "+str(dir)+"/"+str(col))
	# Cross-region cloak and armour composition, plus all four slots in the same encoded look.
	for id in W.ORIGINAL_GEAR_ART.top:
		var armor:Dictionary={"armour":id}
		for cloak in W.ORIGINAL_GEAR_ART.cloak:
			var both:Dictionary={"armour":id,"cloak":cloak}
			var fields:=W.decode(W.encode_equipped({},both,"staff"))
			check(fields.has("top") and fields.has("cloak"),"independent top and cloak")
			var visible:=0
			for dir in 8:
				if L.compose(appearance("staff0",armor),dir,0).get_data()!=L.compose(appearance("staff0",both),dir,0).get_data():visible+=1
			check(visible>=4,"cloak visible in at least four views with armor "+id+" "+cloak)
			for head in W.ORIGINAL_GEAR_ART.head:
				for boots in W.ORIGINAL_GEAR_ART.feet:
					var all:Dictionary={"armour":id,"cloak":cloak,"head":head,"boots":boots}
					var resolved:=W.decode(W.encode_equipped({},all,"staff"))
					check(resolved.size()==4,"four-slot combination "+id+" "+cloak+" "+head+" "+boots)
	var old:Dictionary={"field_wardrobe":{"head":"acorn-circlet","top":"barkplate","staff":"rootbound-staff"}}
	check(W.encode_equipped(old,{},"staff")==W.encode(old,"staff"),"legacy string unchanged")
	check(W.decode(W.encode_equipped(old,{"head":"chimecross_bellflower_cap"},"staff")).head=="acorn-circlet","explicit cosmetic preserved")
	check(W.equipped_art({"hat":"none"},{"head":"chimecross_bellflower_cap"}).head=="","legacy classic override preserved")
	check(W.decode(",,,,,,,bogus").is_empty(),"unknown cloak rejected")
	print("REGIONAL_WEARABLES ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
