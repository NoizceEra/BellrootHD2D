extends SceneTree
const Items=preload("res://scripts/items.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
const Look=preload("res://scripts/look.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ARMORY_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	for family in ["staff","sword","bow","hammer","hook"]:
		var id:String="w_lebellia_"+family
		var item:Dictionary=Items.ITEMS[id]
		check(item.req==12 and item.tier==2 and item.stats.power==Items.ITEMS["w_"+family+"2"].stats.power,"level and balance "+id)
		check(ResourceLoader.exists("res://art/icons/"+id+".png"),"icon "+id)
		var recipe:Array=[]
		for r in Items.RECIPES:
			if r[1]==id:recipe=r;break
		check(not recipe.is_empty(),"recipe "+id)
		if recipe.is_empty():continue
		var flags:Dictionary={"bag":recipe[3].duplicate(),"coins":recipe[4],"gear":{"weapon":"w_"+family+"0"}}
		var short:Dictionary=flags.duplicate(true);short.coins-=1
		check(not Items.craft(short,recipe),"deny insufficient money "+id)
		check(Items.craft(flags,recipe) and flags.coins==0 and Items.count(flags,id)==1,"craft "+id)
		check(Items.equip(flags,id) and flags.gear.weapon==id and Items.count(flags,"w_"+family+"0")==1,"equip "+id)
		var style:=Wardrobe.encode_equipped({},flags.gear,family)
		var skin:String=Wardrobe.ORIGINAL_GEAR_ART.staff[id]
		check(Wardrobe.decode(style).get("staff","")==skin,"equipment appearance "+id)
		var base:String="look:robe0.none."+family+"2"
		var pose:String=Look.POSES.get(family,"cast")
		check(not Look._field_layer(pose,skin).is_empty(),"imported colour/depth "+id)
		var changed:=0
		for d in 8:
			for c in [0,5,10,14]:
				var frame:=Look.compose(base+"|"+style,d,c)
				var old:=Look.compose(base,d,c)
				check(not frame.is_empty() and frame.get_used_rect().has_area(),"visible composition "+id+" "+str(d)+"/"+str(c))
				if frame.get_data()!=old.get_data():changed+=1
				else:
					# A weapon may be completely hidden behind the body in a side/rear pose.
					# Verify both composites reduce to the same body-only image, not a fallback.
					var parts:=PackedStringArray(["robe0","none",family+"2"])
					var names:=Look._layer_entries(parts,pose,Wardrobe.decode(style))
					var weapon_layer:String=names.pop_back()
					check(weapon_layer==Look._field_layer(pose,skin),"selected regional weapon "+id)
					check(Look._compose_layers(names,d,c).get_data()==frame.get_data(),"equal pose is fully occluded "+id+" "+str(d)+"/"+str(c))
		check(changed>=30,"regional appearance distinct in at least 30/32 poses "+id)
	print("LEBELLIA_ARMORY ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
