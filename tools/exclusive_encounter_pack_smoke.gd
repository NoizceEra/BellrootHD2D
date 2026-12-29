extends SceneTree
## Actual exported boot/far-pack test for the optional encounter atlas split.
## Isolated native-engine QA uses actual compiled Web PCKs. Synthetic prior
## campaign receipts are only for the legal detached route, NOT an earned run.
const IDS:=["candlecap_mole","cobblepeck","fossilfern_titan","hedge_herald","hushdraft_fennec","lilyglass_lurker","marchbox","prairie_dustcloak","reedglass_strider","rushclaw_grazer","sailwhorl","spoutling_gargoyle","thistlebeard_bison","thundercomb_roc","veinlight_borewyrm","willowsnap_gharial"]
var checks:=0
var fails:=0
var world:Node
var g:Node
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("EXCLUSIVE_ATLAS_FAIL "+label)
func _initialize()->void:call_deferred("run")
func path(id:String)->String:return "res://art/enemies/"+id+".png"
func close_ui()->void:
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
func hash_bytes(data:PackedByteArray)->String:
	var ctx:=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(data)
	return ctx.finish().hex_encode()
func settle()->void:
	close_ui()
	await process_frame
	await physics_frame
	await process_frame
func watch_actor(id:String,region:String)->void:
	var watch_gd:GDScript=load("res://scripts/underroot/plains_watch.gd")
	var foe:Node=g.plains_watch_actors.get(id)
	check(is_instance_valid(foe) and foe.alive and foe.visual_kind==id and foe.home==watch_gd.profile(id).home,"actual watch actor "+id)
	check(world.region_stream.live.has(region),"actual region present "+region)
	if not is_instance_valid(foe):return
	var frame:=foe.sprite.texture as AtlasTexture
	check(frame!=null and frame.atlas!=null and frame.region.size.x==foe.cell and frame.atlas.get_width()==foe.cell*15,"actor original expected atlas "+id)
	print("EXCLUSIVE_ACTOR "+JSON.stringify({"id":id,"region":region,"cell":foe.cell,"hp":foe.hp,"home":[foe.home.x,foe.home.z],"atlas":[frame.atlas.get_width(),frame.atlas.get_height()]}))
func finish()->void:
	if is_instance_valid(world):
		world.process_mode=Node.PROCESS_MODE_DISABLED
		for child in world.find_children("*","AudioStreamPlayer",true,false):
			child.stop();child.stream=null
		world.queue_free()
		await process_frame
	print("EXCLUSIVE_ATLAS ",checks," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
func run()->void:
	var args:=OS.get_cmdline_user_args()
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if OS.has_feature("web") or not "--qa-world-tree-saga" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2);return
	var original:=OS.get_environment("BELLROOT_QA_EXCLUSIVE_FAR")
	var baseline:bool=OS.get_environment("BELLROOT_QA_EXCLUSIVE_EXPECT_RESIDENT")=="1"
	var file:=FileAccess.open(original,FileAccess.READ)
	var save_path:=scratch.path_join("underroot-wave03.json")
	var attempt:=scratch.path_join("exclusive-atlas-later.pck")
	if file==null or FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):quit(2);return
	var size:=file.get_length()
	file.close()
	for id in IDS:
		check(ResourceLoader.exists(path(id),"Texture2D")==baseline,"expected boot membership "+id)
	for id in ["flourpuffmarmot","dripglass_choir","fen_rainwick","fen_echoburl","fen_lanternsnail","imp","boss","cloudray","skeleton"]:
		check(ResourceLoader.exists(path(id),"Texture2D"),"retained shared or catalog art "+id)
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	g=world.game
	var pack:Node=world.later_pack
	var city:GDScript=load("res://scripts/lebellia.gd")
	var routes:GDScript=load("res://scripts/underroot/routes.gd")
	var plains:GDScript=load("res://scripts/underroot/great_plains_story.gd")
	var wind:GDScript=load("res://scripts/underroot/windgrass_story.gd")
	var store:GDScript=load("res://scripts/save_store.gd")
	var egg:GDScript=load("res://scripts/enemy.gd")
	check(g._resume_offline() and g.shared_presence._arg("world-url").is_empty() and g.shared_presence.endpoint.is_empty(),"isolated empty endpoint")
	for id in IDS:
		check(not ResourceLoader.has_cached(path(id)),"atlas not decoded at title "+id)
	pack.mount_path=attempt
	pack.setup(PackedStringArray(["--later-pack=%d"%size]))
	g.save_path=save_path
	g.new_game("bow","AtlasQA")
	close_ui()
	check(g.save_game(),"actual starter checkpoint")
	var hash:=FileAccess.get_sha256(save_path)
	check(g.load_game() and not pack.mounted and pack.state=="idle" and FileAccess.get_sha256(save_path)==hash,"actual starter Continue unchanged")
	await settle()
	for id in IDS:
		check(g.spawn_regional_exclusive_preview(id)==null,"native preview not enabled in ordinary mode "+id)
		check(not ResourceLoader.has_cached(path(id)),"atlas not decoded in starter preview "+id)
	check(g.plains_watch_actors.is_empty(),"no detached actors at starter")
	g.flags.chests.append("lebellia_test_road_open")
	g.player.level=12
	g.player.refresh_stats()
	g.flags.coins=500
	g.dungeon._move(city.GATE)
	check(g.save_game(),"capital departure checkpoint")
	hash=FileAccess.get_sha256(save_path)
	var fees:int=g.flags.coins
	var position:Vector3=g.player.global_position
	check(not city.move(g,city.ARRIVAL,10) and not world.region_stream.live.has("lebellia"),"actual capital gate denied before mount")
	check(g.player.global_position==position and g.flags.coins==fees and FileAccess.get_sha256(save_path)==hash,"gate refusal preserves exact hero/fee/save")
	check(not g.plains_travel(true),"remote Plains entry forbidden")
	var late:Dictionary=store.read(save_path)
	late.pos=[city.ARRIVAL.x,city.ARRIVAL.z]
	check(store.write(save_path,late),"shape-valid late checkpoint")
	hash=FileAccess.get_sha256(save_path)
	g.hud.continue_button.disabled=false
	g.hud._hold_continue_for_later_pack()
	check(g.hud.continue_button.disabled and not pack.mounted and not g.load_game(),"actual late Continue held before mount")
	check(g.player.global_position==position and g.flags.coins==fees and FileAccess.get_sha256(save_path)==hash,"late refusal preserves exact save")
	check(DirAccess.copy_absolute(original,attempt)==OK and FileAccess.get_sha256(original)==FileAccess.get_sha256(attempt),"actual far PCK copy/hash")
	pack.request()
	pack._process(0.2)
	check(pack.mounted,"actual far PCK mounted")
	for id in IDS:check(ResourceLoader.exists(path(id),"Texture2D"),"original texture path available after mount "+id)
	check(FileAccess.get_sha256(save_path)==hash and g.load_game(),"actual late Continue after mount exact save")
	await settle()
	# Shape-valid prior campaign receipt fixture; not earned progress.
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.chests.append("underroot_test_road_open")
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	g.player.level=24
	g.player.refresh_stats()
	g.player.hp=g.player.max_hp
	g.player.mana=g.player.max_mana
	var desk:Dictionary=city.npc("watch")
	g.dungeon._move(city.at(float(desk.x),float(desk.z)))
	await settle()
	check(g.underroot_route_allowed() and g.vault_ready() and g.plains_allowed(),"isolated valid prior campaign receipts")
	if not g.underroot_route_allowed():await finish();return
	check(g.underroot_route("underroot_landing"),"actual Lower Roads gate")
	await settle()
	var current:="underroot_landing"
	for next in ["underroot_refuge","underroot_hushbell","underroot_accord","underroot_archive","underroot_annex","underroot_vault"]:
		g.dungeon._move(routes.port(current,"east"))
		await settle()
		check(g.underroot_route(next),"actual linked gate "+next)
		current=next
		await settle()
	g.dungeon._move(plains.VAULT_EXIT)
	await settle()
	check(g.plains_travel(true),"actual Vault eastern route to Frontier")
	await settle()
	check(g.plains_watch_actors.is_empty(),"no watch actors before first contact")
	g.dungeon._move(plains.CENTER+plains.SITES.fox_scout)
	await settle()
	g.interact()
	await settle()
	check(g.plains_watch_actors.size()==2,"actual frontier two Watch actors")
	watch_actor("rushclaw_grazer",plains.ID)
	watch_actor("thistlebeard_bison",plains.ID)
	for id in ["owl_liaison","automaton_watch","fox_keeper"]:
		g.dungeon._move(plains.CENTER+plains.SITES[id])
		await settle()
		g.interact()
		await settle()
	g.dungeon._move(wind.FRONTIER_EXIT)
	await settle()
	check(g.windgrass_travel(true),"actual Windgrass eastern gate")
	await settle()
	check(g.plains_watch_actors.size()==1 and g.plains_watch_actors.has("prairie_dustcloak"),"actual Windgrass watch actor only")
	watch_actor("prairie_dustcloak",wind.ID)
	# Verify actual atlas textures and animation regions after genuine mount.
	for id in IDS:
		var atlas:AtlasTexture=egg.frame_of(id,0,0)
		var second:AtlasTexture=egg.frame_of(id,3,5)
		var cell:int=egg.cell_of(id)
		check(atlas!=null and second!=null and atlas.atlas!=null and second.atlas==atlas.atlas and atlas.region.size==Vector2(cell,cell) and second.region.size==Vector2(cell,cell),"actual imported atlas/frames "+id)
		if atlas==null or atlas.atlas==null:continue
		var im:=atlas.atlas.get_image()
		if im.is_compressed():im.decompress()
		check(im.get_width()==cell*15 and im.get_height()==cell*8 and not im.is_empty(),"original decoded atlas dimensions "+id)
		print("EXCLUSIVE_ART "+JSON.stringify({"id":id,"cell":cell,"size":[im.get_width(),im.get_height()],"image_hash":hash_bytes(im.get_data()),"first":[atlas.region.position.x,atlas.region.position.y],"second":[second.region.position.x,second.region.position.y]}))
	await finish()
