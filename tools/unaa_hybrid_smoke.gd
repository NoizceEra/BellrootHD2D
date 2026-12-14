extends SceneTree
## Isolated native asset and archive compatibility; not campaign certification.
const U=preload("res://scripts/underroot/unaa.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
var checks:=0
var failures:=0
func check(ok:bool,why:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(why)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var state:=U.initial()
	check(U.NAME=="UNAA-XII" and U.FULL=="Universal Navigational Adventure Assistant","identity")
	check(U.ORDER==["boot","accord_ledger","memorial_register","annex_index"],"stable archive order")
	check(U.valid(state),"initial state")
	for id in U.ORDER:
		check(U.RECORDS.has(id) and not U.RECORDS[id].observed.is_empty() and not U.RECORDS[id].uncertainty.is_empty(),"record "+id)
		if id!="boot":
			check(U.next_record(state)==id,"next "+id)
			state=U.add(state,id)
			check(U.valid(state),"valid "+id)
		check(U.add(state,id).is_empty(),"duplicate rejected")
	check(U.next_record(state)=="","complete archive")
	check(not U.valid({"schema":1,"records":["boot","unknown"]}),"unknown rejected")
	check(C.QUESTS.size()==6,"six survey beats")
	var quest_ids:Array=[]
	for quest in C.QUESTS:quest_ids.append(quest.id)
	check(quest_ids==["accord_witness","rat_testimony","lumen_sample","lantern_craft","machine_record","report"],"stable progression")
	for spec in [["unaa_hybrid",80,10,8],["unaa",128,4,1],["unaa_travel",128,8,1]]:
		var img:=Image.load_from_file("res://art/underroot/deep/"+spec[0]+".png")
		check(img!=null,"load "+spec[0])
		if img==null:continue
		var cell:int=spec[1]
		check(img.get_size()==Vector2i(cell*spec[2],cell*spec[3]),"size "+spec[0])
		var tex:=ImageTexture.create_from_image(img)
		var frames:=SpriteFrames.new()
		frames.add_animation("sample")
		for d in range(spec[3]):
			for c in range(spec[2]):
				var rect:=Rect2i(c*cell,d*cell,cell,cell)
				var frame:=img.get_region(rect)
				var bbox:=frame.get_used_rect()
				check(bbox.has_area() and bbox.position.x>0 and bbox.position.y>0 and bbox.end.x<cell and bbox.end.y<cell,"bounded "+spec[0])
				var atlas:=AtlasTexture.new();atlas.atlas=tex;atlas.region=Rect2(rect)
				frames.add_frame("sample",atlas)
		check(frames.get_frame_count("sample")==spec[2]*spec[3],"SpriteFrames contract "+spec[0])
	print("UNAA_HYBRID_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
