extends SceneTree
const W=preload("res://scripts/field_wardrobe.gd")
const U=preload("res://scripts/wardrobe_unlocks.gd")
const L=preload("res://scripts/look.gd")
const H=preload("res://scripts/hero.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var flags:Dictionary={"testimonies":[]}
	check(not U.preset_earned(flags,"Lebellia Royal Watch"),"New visitor cannot equip earned set")
	flags.testimonies=["lebellia_charter","lebellia_council"]
	check(not U.preset_earned(flags,"Lebellia Royal Watch"),"Partial testimony cannot unlock")
	flags.testimonies.append("lebellia_records")
	check(U.preset_earned(flags,"Lebellia Royal Watch"),"Three capital witnesses unlock")
	check(not U.earned({"testimonies":"lebellia_charter"},"lebellia-watch-cuirass"),"Malformed history denied")
	var look:Dictionary={}
	check(W.set_preset(look,"Lebellia Royal Watch"),"Official preset exists")
	for key in W.CAPITAL:
		check(not U.hint(key).is_empty(),"Unlock hint "+key)
		for pose in ["cast","melee","heavy","shoot"]:
			check(not L._field_layer(pose,key).is_empty(),"Color and depth imported "+pose+" "+key)
	for family in ["staff","sword","hammer","bow","hook"]:
		var base:String="look:robe0.none."+family+"0"
		var id:String=base+"|"+W.encode(look,family)
		for direction in 8:
			for frame in [0,5,10,14]:
				var result:=L.compose(id,direction,frame)
				check(not result.is_empty() and result.get_used_rect().has_area(),"Composite "+family)
		check(L.compose(id,0,0).get_data()!=L.compose(base,0,0).get_data(),"Distinct outfit "+family)
	for species in ["frog","owl","turtle","rat"]:
		var id:String="lebellia_guard_"+species
		# Rat guard resolves to its Blender-baked capital_pixel atlas
		# (capital_species_3d LEGACY_RATS, 10 cols, col clamped), never the
		# legacy flat heroes sheet; other guards keep the 15-col native sheet.
		var rat:bool=species=="rat"
		var atlas:=load("res://art/capital_pixel/roam_lebellia_guard_rat.png" if rat else "res://art/heroes/"+id+".png") as Texture2D
		check(atlas!=null and atlas.get_size()==(Vector2(800,640) if rat else Vector2(1200,640)),"Imported full guard atlas "+species)
		if atlas==null:continue
		for direction in 8:
			for frame in 15:
				var pic:=H.sheet_frame(id,direction,frame) as AtlasTexture
				var col:=mini(frame,9) if rat else frame
				check(pic!=null and pic.atlas==atlas and pic.region==Rect2(col*80,direction*80,80,80),"Native guard frame "+species)
	print("LEBELLIA_ROYAL_WARDROBE ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
