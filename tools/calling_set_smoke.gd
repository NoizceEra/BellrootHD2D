extends SceneTree
const W := preload("res://scripts/field_wardrobe.gd")
const L := preload("res://scripts/look.gd")
const I := preload("res://scripts/items.gd")
const NEW_IDS := ["chimecross_reedrunner_browband", "chimecross_oakbell_helm", "chimecross_reedrunner_rollcape", "chimecross_oakbell_backshield", "chimecross_reedrunner_striders", "chimecross_oakbell_sabatons", "innerroads_rimeglass_visor", "innerroads_thunderkeel_crest", "innerroads_rimeglass_frostveil", "innerroads_thunderkeel_stormtail", "innerroads_rimeglass_treads", "innerroads_thunderkeel_boots", "lebellia_marshal_beret", "lebellia_council_diadem", "lebellia_marshal_pennant", "lebellia_council_velvettrain", "lebellia_marshal_marchers", "lebellia_council_greaves", "underroot_mothlight_cap", "underroot_bastion_cage", "underroot_mothlight_dustveil", "underroot_bastion_shuttercape", "underroot_mothlight_slippers", "underroot_bastion_crushers"]
var passed := 0
var failed := 0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:
		failed+=1
		push_error(label)
func appearance(weapon:String, gear:Dictionary)->String:
	return L.id_of({"outfit":"robe0","hat":"none","weapon":weapon,"field":W.encode_equipped({},gear,weapon.left(-1))})
func _initialize()->void:
	var filter := OS.get_environment("BELLROOT_QA_WEARABLE_REGION")
	var all_ids:Dictionary={}
	var region_counts:Dictionary={}
	for set_id in I.ORIGINAL_WEARABLE_SETS:
		var entry:Dictionary=I.ORIGINAL_WEARABLE_SETS[set_id]
		region_counts[entry.region]=int(region_counts.get(entry.region,0))+1
		check(entry.pieces.size()==4,"four-piece set")
		for slot in ["armour","head","cloak","boots"]:
			var id:String=entry.pieces[slot]
			check(I.ITEMS.has(id) and I.ITEMS[id].slot==slot,"set slot "+id)
			check(not all_ids.has(id),"unique member "+id)
			all_ids[id]=true
			check(I.original_set_for(id)==entry,"set lookup")
			check(entry.name+" set" in I.describe(id),"set name visible")
		check(I.ITEMS[entry.pieces.armour].type==entry.archetype,"armor archetype")
		var fields:=W.decode(W.encode_equipped({},entry.pieces,"staff"))
		check(fields.size()==4,"complete look encoding")
		if filter != "" and entry.region != filter:continue
		for weapon in ["staff0","sword0","hammer0","bow0"]:
			for dir in [0,2,4,6]:
				var full:=L.compose(appearance(weapon,entry.pieces),dir,0)
				check(full.get_data()!=L.compose(appearance(weapon,{}),dir,0).get_data(),"complete ensemble visible "+set_id)
	check(all_ids.size()==48 and I.ORIGINAL_WEARABLE_SETS.size()==12,"48 pieces / 12 sets")
	for region in region_counts:check(region_counts[region]==3,"three sets "+region)
	for id in NEW_IDS:
		var item:Dictionary=I.ITEMS[id]
		var matches:=I.RECIPES.filter(func(r):return r[1]==id)
		check(matches.size()==1,"single recipe "+id)
		var recipe:Array=matches[0]
		var flags:Dictionary={"bag":recipe[3].duplicate(),"gear":{},"coins":recipe[4]}
		check(I.craft(flags,recipe),"craft "+id)
		check(not I.craft(flags,recipe),"no free duplicate")
		check(I.equip(flags,id),"equip "+id)
		var original:=flags.duplicate(true)
		check(W.decode(W.encode_equipped({},flags.gear,"staff")).size()==1,"one original layer")
		check(flags==original,"no inventory mutation")
		var icon:Image=load("res://art/icons/"+id+".png").get_image()
		check(icon.get_size()==Vector2i(64,64) and icon.get_used_rect().has_area(),"icon "+id)
		var poses:=["staff0","sword0","hammer0","bow0"] if filter == "" or id.begins_with(filter+"_") else []
		for weapon in poses:
			for dir in 8:
				for col in [0,4,10,14]:
					check(L.compose(appearance(weapon,flags.gear),dir,col).get_data()!=L.compose(appearance(weapon,{}),dir,col).get_data(),"visible "+id+" "+weapon+" "+str(dir)+"/"+str(col))
		check(I.unequip(flags,item.slot) and I.count(flags,id)==1,"unequip returns gear")
	var old:Dictionary={"field_wardrobe":{"head":"acorn-circlet","top":"barkplate","staff":"rootbound-staff"}}
	check(W.encode_equipped(old,{},"staff")==W.encode(old,"staff"),"legacy encoding")
	check(W.decode(",,,,,,,bogus").is_empty(),"unknown cloak rejected")
	print("CALLING_SETS ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
