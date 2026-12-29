extends SceneTree
## Actual compiled boot/far-pack audio and travel fence. This is an isolated
## geometry/route fixture with synthetic eligibility and positioning, NOT
## earned campaign progress, combat, a physical-device or hosted test.
var checks:=0
var fails:=0
var world:Node
var g:Node
var rooms:GDScript
var bark:GDScript
const BEDS:={"seedroot_burrow":"seedways","starweft_crypt":"celestial_works","starweft_orrery":"celestial_works","starpip_nest":"celestial_works","shellsong_grotto":"submerged_histories","shellsong_cistern":"submerged_histories","inknewt_nest":"submerged_histories"}
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("CAVERN_AMBIENCE_FAIL "+label)
func _initialize()->void:call_deferred("_run")
func path_for(key:String)->String:return "res://art/ambience/"+key+"_rootscape.ogg"
func close_ui()->void:
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
func hear(id:String)->void:
	close_ui()
	await process_frame
	await process_frame
	var zone:String=rooms.LIST[id].name
	var key:String=BEDS[id]
	check(rooms.at(g.player.global_position)==id and g.zone_at(g.player.global_position)==zone and world.room_stream.live.has(id),"actual room and stream "+id)
	check(g.sfx.requested_bed==key,"normal game zone poll requested original bed "+key)
	g.sfx._process(1.0)
	g.sfx._process(1.0)
	var stream:AudioStream=g.sfx.settlement_ambience.stream
	check(g.sfx.active_bed==key and stream is AudioStreamOggVorbis,"actual original OGG active "+id)
	if stream is AudioStreamOggVorbis:
		check(stream.resource_path==path_for(key) and stream.loop and absf(stream.get_length()-40.0)<.2,"original path/loop/duration "+id)
		check(g.sfx.settlement_ambience.playing and g.sfx.settlement_ambience.bus=="Ambience","original playback on Ambience bus "+id)
		print("CAVERN_AUDIO ",JSON.stringify({"zone":zone,"key":key,"path":stream.resource_path,"length":stream.get_length(),"loop":stream.loop,"loop_offset":stream.loop_offset,"bus":g.sfx.settlement_ambience.bus,"playing":g.sfx.settlement_ambience.playing}))
func enter_hub(site:String,id:String)->void:
	# Fixture positions at actual entrances; invoke actual enter/portal actions.
	g.dungeon._move(rooms.LIST[site].door+Vector3(0,0,.6))
	close_ui()
	check(rooms.action(g)==["enter",site],"actual exterior door "+site)
	check(rooms.interact(g) and rooms.at(g.player.global_position)==site,"ordinary exterior entrance "+site)
	g.dungeon._move(bark.portal(rooms.centre(site),false))
	check(rooms.action(g)==["bark_enter",id],"actual cavern portal "+id)
	check(rooms.interact(g) and rooms.at(g.player.global_position)==id,"ordinary cavern action "+id)
	await hear(id)
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if args.size()<3 or OS.has_feature("web") or not "--world-url=" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2);return
	var original:=args[0]
	var f:=FileAccess.open(original,FileAccess.READ)
	var save_path:=scratch.path_join("cavern-audio-qa.json")
	var attempt:=scratch.path_join("cavern-audio-later.pck")
	if f==null or FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):
		quit(2);return
	var size:=f.get_length()
	f.close()
	var baseline:bool="--expect-resident" in args
	for key in ["celestial_works","submerged_histories"]:
		check(ResourceLoader.exists(path_for(key),"AudioStreamOggVorbis")==baseline,"expected cavern bed membership "+key)
	for path in [path_for("seedways"),"res://art/ambience/lumenwater_wildscape.ogg","res://art/ambience/campaign_finale.ogg"]:
		check(ResourceLoader.exists(path,"AudioStreamOggVorbis"),"shared/early/replay original stays resident "+path)
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	g=world.game
	rooms=load("res://scripts/interiors.gd")
	bark=load("res://scripts/bark_caverns.gd")
	var cloud:GDScript=load("res://scripts/cloudgrove.gd")
	var willow:GDScript=load("res://scripts/willowmere.gd")
	var city:GDScript=load("res://scripts/lebellia.gd")
	var store:GDScript=load("res://scripts/save_store.gd")
	var pack:Node=world.later_pack
	check(g._resume_offline() and g.shared_presence.endpoint.is_empty(),"isolated no endpoint")
	check(g.sfx.music.stream.resource_path=="res://art/ambience/chimecross_home.ogg","actual title music intact")
	for key in ["celestial_works","submerged_histories"]:
		check(not ResourceLoader.has_cached(path_for(key)),"late cave track never loaded at title "+key)
	pack.mount_path=attempt
	pack.setup(PackedStringArray(["--later-pack=%d"%size]))
	g.save_path=save_path
	g.new_game("bellstaff","CavernAmbienceQA")
	close_ui()
	check(g.save_game(),"new starter checkpoint")
	var h:=FileAccess.get_sha256(save_path)
	check(g.load_game() and not pack.mounted and pack.state=="idle" and FileAccess.get_sha256(save_path)==h,"starter Continue while withheld")
	close_ui()
	# The seedways bed is genuinely reachable before the far pack, so exercise
	# the existing actual exterior/cave actions while the new two are withheld.
	await enter_hub("clover_pavilion","seedroot_burrow")
	check(not pack.mounted,"mainland cave remains playable without far lands")
	# Positioning and prior road eligibility are fixture setup only.
	g.flags.chests.append("cloudgrove_test_road_open")
	g.player.level=maxi(cloud.LEVEL,12)
	g.player.refresh_stats()
	g.flags.coins=500
	g.dungeon._move(g.town.npc_position("hopper")+Vector3(0,0,.7))
	close_ui()
	check(g.save_game(),"isolated eligible road checkpoint")
	h=FileAccess.get_sha256(save_path)
	var fee:int=g.flags.coins
	var departure:Vector3=g.player.global_position
	check(g.town.nearby()=="hopper" and not g.sky_ferry(true),"actual Sky Ferry waits without far pack")
	check(g.player.global_position==departure and g.flags.coins==fee and FileAccess.get_sha256(save_path)==h and not world.region_stream.live.has("cloudgrove"),"blocked Sky Ferry preserves checkpoint/coins/position")
	g.dungeon._move(willow.FERRY)
	departure=g.player.global_position
	close_ui()
	g.interact()
	check(g.player.global_position==departure and not world.region_stream.live.has("willowmere") and FileAccess.get_sha256(save_path)==h,"actual Willowmere ferry waits without far pack")
	# Alternate public wayfarer route must also be gated for each destination.
	check(not city.move(g,cloud.landing()) and not city.move(g,willow.landing()),"actual capital transport rejects both absent-pack destinations")
	check(g.player.global_position==departure and g.flags.coins==fee and FileAccess.get_sha256(save_path)==h,"blocked alternative routes preserve checkpoint")
	# Late checkpoint at an exterior doorway must be fenced by both title and
	# direct Continue. This is an isolated valid shape, not an earned save.
	var prior:=FileAccess.get_file_as_bytes(save_path)
	for id in ["starweft_lens","shellsong_vault"]:
		var late:Dictionary=store.read(save_path)
		var at:Vector3=rooms.LIST[id].door
		late.pos=[at.x,at.z]
		check(store.write(save_path,late),"write isolated late checkpoint "+id)
		var late_hash:=FileAccess.get_sha256(save_path)
		g.hud.continue_button.disabled=false
		g.hud._hold_continue_for_later_pack()
		check(g.hud.continue_button.disabled and not pack.mounted and not g.load_game(),"late title/direct Continue waits "+id)
		check(FileAccess.get_sha256(save_path)==late_hash and g.player.global_position==departure and g.flags.coins==fee,"late refusal preserves current hero/bytes "+id)
	var out:=FileAccess.open(save_path,FileAccess.WRITE)
	out.store_buffer(prior)
	out.close()
	check(FileAccess.get_sha256(save_path)==h,"restore isolated prior checkpoint exactly")
	check(DirAccess.copy_absolute(original,attempt)==OK and FileAccess.get_sha256(original)==FileAccess.get_sha256(attempt),"actual far PCK copied byte exactly")
	pack.request()
	pack._process(0.2)
	check(pack.mounted and pack.state=="mounted","actual far PCK mounted")
	check(FileAccess.get_sha256(save_path)==h,"mount cannot alter checkpoint")
	for key in ["celestial_works","submerged_histories"]:
		check(ResourceLoader.exists(path_for(key),"AudioStreamOggVorbis"),"original late track delivered "+key)
	# Real entry/return ferries and real hub portals. The subsidiary rooms use
	# explicit fixture placement after mount rather than claiming combat earned.
	g.dungeon._move(willow.FERRY)
	close_ui()
	g.interact()
	check(g.player.global_position.is_equal_approx(willow.landing()) and world.region_stream.live.has("willowmere"),"actual Willowmere ferry arrival after mount")
	await enter_hub("shellsong_vault","shellsong_grotto")
	for id in ["shellsong_cistern","inknewt_nest"]:
		g.dungeon._move(rooms.centre(id)+Vector3(0,0,3.0))
		await hear(id)
	g.dungeon._move(willow.landing())
	close_ui()
	check(willow.interact(g) and g.player.global_position.is_equal_approx(willow.return_spot()),"actual Willowmere return")
	g.dungeon._move(g.town.npc_position("hopper")+Vector3(0,0,.7))
	close_ui()
	fee=g.flags.coins
	check(g.sky_ferry(true) and g.player.global_position.is_equal_approx(cloud.landing()) and g.flags.coins==fee-cloud.FEE and world.region_stream.live.has("cloudgrove"),"actual Sky Ferry arrival and fee after mount")
	await enter_hub("starweft_lens","starweft_crypt")
	for id in ["starweft_orrery","starpip_nest"]:
		g.dungeon._move(rooms.centre(id)+Vector3(0,0,3.0))
		await hear(id)
	g.dungeon._move(g.town.npc_position("gale")+Vector3(0,0,.7))
	close_ui()
	check(g.sky_ferry(false),"actual Sky Ferry return")
	world.process_mode=Node.PROCESS_MODE_DISABLED
	for child in world.find_children("*","AudioStreamPlayer",true,false):
		child.stop();child.stream=null
	world.queue_free()
	await process_frame
	print("CAVERN_AMBIENCE ",checks," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
