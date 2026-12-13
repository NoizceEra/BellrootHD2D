extends SceneTree
const I=preload("res://scripts/items.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const ITEMS := {"tansy": "npc_chimecross_tansy", "barley": "npc_chimecross_barley", "lantern-keeper": "npc_chimecross_mina", "ledger": "npc_chimecross_ledger", "frost": "npc_rime_hoarwen", "cog": "npc_storm_cog", "ilex": "npc_amber_ilex", "venn": "npc_glass_venn", "cinder": "npc_ember_cinder", "lyra": "npc_starfall_lyra", "nima": "npc_silent_nima", "luma": "npc_cloud_luma", "aster": "npc_cloud_aster", "bellin": "npc_cloud_bellin"}
const CIVIC := {"crown_baker_nella": "npc_lebellia_nella", "market_porter_clove": "npc_lebellia_clove", "transit_courier_skip": "npc_lebellia_skip"}
const REFUGE := {"rest_hall": "npc_underroot_fen", "archive": "npc_underroot_vale", "warden": "npc_underroot_pip", "lamplighter": "npc_underroot_orrin"}
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error(label)
func _initialize()->void:
	var all_ids:Array=ITEMS.values()+CIVIC.values()+REFUGE.values()
	var signatures:Dictionary={}
	for id in all_ids:
		var tex:=load("res://art/heroes/"+id+".png") as Texture2D
		check(tex!=null,"texture "+id)
		if tex==null:continue
		var image:=tex.get_image()
		check(image.get_size()==Vector2i(1200,640),"atlas dimensions")
		var front:=image.get_region(Rect2i(0,0,80,80))
		var signature:=front.get_data().hex_encode().sha256_text()
		check(not signatures.has(signature),"unique front costume "+id)
		signatures[signature]=true
		for direction in 8:
			for frame in 15:
				var cell:=image.get_region(Rect2i(frame*80,direction*80,80,80))
				var bounds:=cell.get_used_rect()
				check(bounds.has_area(),"nonempty frame "+id)
				check(bounds.position.x>=0 and bounds.end.x<=80 and bounds.end.y<=80,"frame registered")
	for id in ITEMS:check(I.NPCS[id].sheet==ITEMS[id],"named actor assigned "+id)
	for id in REFUGE:check(Life.CLOTHES[id].sheet==REFUGE[id],"refuge assignment "+id)
	var root:=Node3D.new()
	var wrapper:=Node3D.new()
	wrapper.add_child(root)
	Life.decorate(root,0,true)
	var corner=root.get_node("QuietCorner_underroot")
	check(corner!=null,"Underroot quiet corner spawned")
	Life.update_shift(wrapper,0,5.0,true)
	check(corner.anchors[0].position==corner.bases[0],"nested corner reduced motion")
	var wildlife=root.get_node("RegionalFauna_underroot")
	check(wildlife.actors.size()==2,"two added Lite fauna")
	Life.update_shift(wrapper,0,5.0,false)
	check(wildlife.actors[0].position!=wildlife.ORIGINS.underroot[0],"nested stream motion")
	Life.update_shift(wrapper,0,5.0,true)
	check(wildlife.actors[0].position==wildlife.ORIGINS.underroot[0],"nested reduced motion")
	var group:=root.get_node("RefugeLife")
	check(group.find_children("Resident_*","Node3D",true,false).size()==8,"preserved eight residents")
	for id in REFUGE:
		var actor:=group.get_node("Resident_"+id)
		var sprite:=actor.get_node_or_null("RegionalGarment") as Sprite3D
		check(sprite!=null and sprite.texture!=null,"new outfit actually spawned "+id)
		check(actor.get_meta("pose_key")=="0:0","idle initialized")
	Life.update_shift(root,0,43.1,false)
	for id in REFUGE:
		var actor:=group.get_node("Resident_"+id)
		check(actor.get_meta("pose_key")!="0:0","moving pose applied")
		check(actor.get_meta("pose_cache").size()<=9,"bounded cache")
	Life.update_shift(root,0,0.0,true)
	for id in REFUGE:
		var actor:=group.get_node("Resident_"+id)
		check(actor.get_meta("pose_key")=="0:0","idle restored")
	wrapper.free()
	print("ORIGINAL_NPC ",passed," passed; ",failed," failures")
	quit(0 if failed==0 else 1)
