extends SceneTree
const L=preload("res://scripts/look.gd")
const IDS := ["npc_amber_ilex", "npc_chimecross_barley", "npc_chimecross_ledger", "npc_chimecross_mina", "npc_chimecross_tansy", "npc_cloud_aster", "npc_cloud_bellin", "npc_cloud_luma", "npc_ember_cinder", "npc_glass_venn", "npc_lebellia_clove", "npc_lebellia_nella", "npc_lebellia_skip", "npc_rime_hoarwen", "npc_silent_nima", "npc_starfall_lyra", "npc_storm_cog", "npc_underroot_fen", "npc_underroot_orrin", "npc_underroot_pip", "npc_underroot_vale"]
func _initialize()->void:
	var output:=ProjectSettings.globalize_path("res://art/heroes")
	DirAccess.make_dir_recursive_absolute(output)
	var count:=0
	for id in IDS:
		var atlas:=Image.create_empty(1200,640,false,Image.FORMAT_RGBA8)
		var layers:Array[String]=["res://art/layers/cast_body","res://art/field_wardrobe/cast_"+id]
		for direction in 8:
			for col in 15:
				var im:Image=L._compose_layers(layers,direction,col)
				if not im.get_used_rect().has_area():push_error("empty "+id);quit(1);return
				atlas.blit_rect(im,Rect2i(0,0,80,80),Vector2i(col*80,direction*80))
				count+=1
		if atlas.save_png(output+"/"+id+".png")!=OK:quit(1);return
	print("NPC_BAKE ",IDS.size()," sheets; ",count," frames")
	quit()
