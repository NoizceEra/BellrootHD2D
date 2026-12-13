extends SceneTree
const W := preload("res://scripts/field_wardrobe.gd")
func _initialize() -> void:
	var folder := ProjectSettings.globalize_path("res://art/icons")
	DirAccess.make_dir_recursive_absolute(folder)
	var n := 0
	for slot in W.ORIGINAL_GEAR_ART:
		for id in W.ORIGINAL_GEAR_ART[slot]:
			if not id in ["chimecross_reedrunner_browband", "chimecross_oakbell_helm", "chimecross_reedrunner_rollcape", "chimecross_oakbell_backshield", "chimecross_reedrunner_striders", "chimecross_oakbell_sabatons", "innerroads_rimeglass_visor", "innerroads_thunderkeel_crest", "innerroads_rimeglass_frostveil", "innerroads_thunderkeel_stormtail", "innerroads_rimeglass_treads", "innerroads_thunderkeel_boots", "lebellia_marshal_beret", "lebellia_council_diadem", "lebellia_marshal_pennant", "lebellia_council_velvettrain", "lebellia_marshal_marchers", "lebellia_council_greaves", "underroot_mothlight_cap", "underroot_bastion_cage", "underroot_mothlight_dustveil", "underroot_bastion_shuttercape", "underroot_mothlight_slippers", "underroot_bastion_crushers"]:continue
			var key: String = W.ORIGINAL_GEAR_ART[slot][id]
			var img := Image.load_from_file("res://art/field_wardrobe/cast_"+key+".png")
			var crop := img.get_region(Rect2i(0,0,80,80))
			var bounds := crop.get_used_rect()
			if not bounds.has_area():quit(1);return
			var icon := crop.get_region(bounds)
			var scale := minf(54.0/icon.get_width(),54.0/icon.get_height())
			icon.resize(maxi(1,roundi(icon.get_width()*scale)),maxi(1,roundi(icon.get_height()*scale)),Image.INTERPOLATE_NEAREST)
			var canvas := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
			canvas.blit_rect(icon,Rect2i(Vector2i.ZERO,icon.get_size()),(Vector2i(64,64)-icon.get_size())/2)
			if canvas.save_png(folder+"/"+id+".png")!=OK:quit(1);return
			n+=1
	print("CALLING_SET_ICONS ",n)
	quit(0 if n==24 else 1)
