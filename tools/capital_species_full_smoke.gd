extends SceneTree
const Main=preload("res://main.tscn")
const City=preload("res://scripts/lebellia.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Lite=preload("res://scripts/lite.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Ring=preload("res://scripts/lebellia_ring.gd")
const Out=preload("res://scripts/lebellia_outskirts.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("SPECIES_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func audit(root_node:Node,expected:int,kind:String)->int:
	var count:=0
	for raw in root_node.find_children("*","Sprite3D",true,false):
		var a:=raw as Sprite3D
		if a.has_node("Citizen3D") or a.has_meta("capital_model_id"):
			count+=1
			check(not a.has_node("Citizen3D") and a.modulate.a==1.0,"visible pixel actor "+str(a.name))
			var t:=a.texture as AtlasTexture
			check(t!=null and t.atlas.resource_path=="res://art/capital_pixel/"+Models.atlas_id(str(a.get_meta("capital_model_id")),Lite.on())+".png","new source atlas "+str(a.name))
			check(t!=null and t.region.size==Vector2(80,80) and a.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"original pixel scale "+str(a.name))
		else:
			check(false,"Unconverted NPC sprite "+str(a.get_path()))
	check(count==expected,"roster coverage "+kind+" "+str(count)+" == "+str(expected))
	print("SPECIES_COUNT ",kind," ",count)
	return count
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate()
	root.add_child(w)
	var g=w.game
	g.choose_class("bellstaff")
	g.ensure_gear()
	w.region_stream.ensure("lebellia")
	await process_frame
	var capital:Node3D=w.region_stream.live.lebellia.root
	# The third Silk & Lily Court visitor was authored in befb47a (Standard only).
	var count:=audit(capital,91 if Lite.on() else 111,"capital")
	var court:=capital.get_node_or_null("DomesticCourt_lebellia")
	check(court!=null,"Silk & Lily Court present")
	if court!=null:
		var visitor:=court.get_node_or_null("VisitingNeighbor") as Sprite3D
		check((visitor==null) if Lite.on() else (visitor!=null and visitor.get_meta("storybook_visitor",false)==true and visitor.get_meta("capital_model_id","")=="roam_owl_archivist"),"authored Standard court visitor identity")
	var roster:Array=preload("res://scripts/lebellia_population.gd").records()
	var seen:Dictionary={}
	var wards:Dictionary={}
	for row in roster:
		wards[row.ward]=int(wards.get(row.ward,0))+1
	for a in capital.find_children("*","Sprite3D",true,false):
		var id:String=str(a.get_meta("capital_model_id",""))
		if id.begins_with("roam_var_"):seen[id]=int(seen.get(id,0))+1
	check(roster.size()==24 and wards.size()==12 and seen.size()==24,"24 distinct new citizens across 12 wards")
	for row in roster:
		check(seen.get(row.id,0)==1 and wards[row.ward]==2,"spawned unique variant "+str(row.id))
	var armours:Dictionary={}
	for a in capital.find_children("*","Sprite3D",true,false):
		var model_id:String=str(a.get_meta("capital_model_id",""))
		if model_id.begins_with("roam_armor_"):armours[model_id]=int(armours.get(model_id,0))+1
	check(armours.size()==(6 if Lite.on() else 12),"species-specific guard armour count "+str(armours.size()))
	for id in armours:check(armours[id]==1,"distinct guard armour "+id)


	for a in capital.find_children("*","Sprite3D",true,false):
		var id:String=str(a.get_meta("capital_model_id",""))
		if id.is_empty():continue
		for direction in 8:
			Models.pose(a,float(direction)*PI/4.0,.15,true)
			var frame:=a.texture as AtlasTexture
			check(frame!=null and frame.region.position.y==direction*80 and frame.region.position.x>=320,"eight way walk "+id)
			Models.pose(a,float(direction)*PI/4.0,.15,true,true)
			frame=a.texture as AtlasTexture
			check(frame!=null and frame.region.position==Vector2(0,direction*80),"reduced motion "+id)
		Models.select_frame(a,0,0)
	for id in Rooms.LIST:
		if not Rooms.LIST[id].get("capital_local",false):continue
		w.room_stream.ensure(id)
		var room:Node=w.room_stream.live[id]
		# Hospitality wave 56ab889 adds one Lite or two Standard patrons to the inn.
		count+=audit(room,(2 if Lite.on() else 3) if id=="lebellia_hearth" else 1,id)
		if id=="lebellia_hearth":
			var patrons:=room.get_node_or_null("LodgingPatrons")
			check(patrons!=null,"Hearthroot Inn patrons present")
			if patrons!=null:
				check(patrons.get_child_count()==(1 if Lite.on() else 2),"Hearthroot Inn exact patron count")
				for i in range(1 if Lite.on() else 2):
					var patron:=patrons.get_node_or_null("Patron_"+str(i)) as Sprite3D
					var expected_id: String=["roam_owl_archivist","roam_turtle_bracken"][i]
					check(patron!=null and patron.get_meta("capital_model_id","")==expected_id,"Hearthroot Inn exact patron identity "+expected_id)
		w.room_stream.update(Rooms.centre(id))
	for id in Ring.IDS+Out.IDS:
		w.region_stream.ensure(id)
		if not w.region_stream.live.has(id):
			check(false,"region "+id);continue
		count+=audit(w.region_stream.live[id].root,3,id)
		w.region_stream._discard(id)
		await process_frame
	print("SPECIES_ALL ",count," NPCs; ",checks," checks; ",failures," failures; lite=",Lite.on())
	w.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
