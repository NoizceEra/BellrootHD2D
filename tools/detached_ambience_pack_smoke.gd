extends SceneTree
## Actual boot and original detached-region audio test. Synthetic progression
## receipts are strictly isolated test setup; this is NOT an earned campaign.
## No network, player save, audio synthesis, output capture or music editing.
var checks:=0
var fails:=0
var world:Node
var g:Node
const BEDS:={"underroot_landing":"landing","underroot_hushbell":"hushbell","underroot_accord":"accord","underroot_archive":"archive","underroot_annex":"annex","underroot_vault":"vault","great_plains_frontier":"outerwatch","great_plains_windgrass":"windgrass","briarwood_commons":"briarwood","highwind_ridge":"highwind"}
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("DETACHED_AMBIENCE_FAIL "+label)
func _initialize()->void:call_deferred("_run")
func bed_path(key:String)->String:return "res://art/ambience/"+key+"_wildscape.ogg"
func close_ui()->void:
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
func hear(id:String,zone:String)->void:
	close_ui()
	await process_frame
	await process_frame
	check(g.zone_at(g.player.global_position)==zone and world.region_stream.live.has(id),"actual zone and streamed region "+id)
	var key:String=BEDS[id]
	check(g.sfx.requested_bed==key,"normal game process selected bed "+key)
	g.sfx._process(1.0)
	g.sfx._process(1.0)
	var stream:AudioStream=g.sfx.settlement_ambience.stream
	check(g.sfx.active_bed==key and stream is AudioStreamOggVorbis,"actual original OGG active "+key)
	if stream is AudioStreamOggVorbis:
		check(stream.resource_path==bed_path(key) and stream.loop and stream.get_length()>0.0,"exact original bed path/loop/duration "+key)
		print("DETACHED_AUDIO ",JSON.stringify({"key":key,"path":stream.resource_path,"length":stream.get_length(),"loop":stream.loop,"loop_offset":stream.loop_offset,"bus":g.sfx.settlement_ambience.bus}))
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if args.size()<3 or OS.has_feature("web") or not "--world-url=" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2);return
	var original:=args[0]
	var file:=FileAccess.open(original,FileAccess.READ)
	var save_path:=scratch.path_join("underroot-wave03.json")
	var attempt:=scratch.path_join("detached-audio-later.pck")
	if file==null or FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):
		quit(2);return
	var size:=file.get_length()
	file.close()
	var baseline:bool="--expect-resident" in args
	for key in BEDS.values():
		check(ResourceLoader.exists(bed_path(key))==baseline,"expected detached bed membership "+key)
	# Shared and contiguous routes deliberately remain present.
	for key in ["lumenwater","orchard","rimeshelf","weeping","fogwood","tower","storm","reedmarsh","amber","glasswater","emberdeep","starfall","silent"]:
		check(ResourceLoader.exists(bed_path(key),"AudioStreamOggVorbis"),"shared/early original retained "+key)
	for path in ["res://art/ambience/campaign_finale.ogg","res://art/ambience/seedways_rootscape.ogg"]:
		check(ResourceLoader.exists(path,"AudioStreamOggVorbis"),"shared/finale/early cave original retained "+path)
	world=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	g=world.game
	var pack:Node=world.later_pack
	var city:GDScript=load("res://scripts/lebellia.gd")
	var routes:GDScript=load("res://scripts/underroot/routes.gd")
	var plains:GDScript=load("res://scripts/underroot/great_plains_story.gd")
	var wind:GDScript=load("res://scripts/underroot/windgrass_story.gd")
	var ext:GDScript=load("res://scripts/underroot/exterior_story.gd")
	var store:GDScript=load("res://scripts/save_store.gd")
	check(g._resume_offline() and g.shared_presence._arg("world-url").is_empty() and g.shared_presence.endpoint.is_empty(),"isolated native QA explicit empty endpoint")
	check(g.sfx.music.stream.resource_path=="res://art/ambience/chimecross_home.ogg","title original music")
	for key in BEDS.values():check(not ResourceLoader.has_cached(bed_path(key)),"detached bed never loaded at title "+key)
	pack.mount_path=attempt
	pack.setup(PackedStringArray(["--later-pack=%d"%size]))
	g.save_path=save_path
	g.new_game("bellstaff","DetachedAudioQA")
	close_ui()
	check(g.save_game(),"starter checkpoint")
	var hash:=FileAccess.get_sha256(save_path)
	check(g.load_game() and not pack.mounted and pack.state=="idle" and FileAccess.get_sha256(save_path)==hash,"starter Continue unchanged")
	close_ui()
	g.flags.chests.append("lebellia_test_road_open")
	g.player.level=12
	g.player.refresh_stats()
	g.flags.coins=500
	g.dungeon._move(city.GATE)
	check(g.save_game(),"capital departure checkpoint")
	hash=FileAccess.get_sha256(save_path)
	var fees:int=g.flags.coins
	var position:Vector3=g.player.global_position
	check(not city.move(g,city.ARRIVAL,10) and not world.region_stream.live.has("lebellia"),"actual paid capital gate refused before mount")
	check(g.player.global_position==position and g.flags.coins==fees and FileAccess.get_sha256(save_path)==hash,"gate refusal preserves exact hero/fee/save")
	check(not g.underroot_route("underroot_landing"),"remote Underroot entry refused")
	# Create isolated shape-valid late checkpoint, then verify actual title/direct
	# Continue both fence it before mounting; don't move hero by test shortcut.
	var late:Dictionary=store.read(save_path)
	late.pos=[city.ARRIVAL.x,city.ARRIVAL.z]
	check(store.write(save_path,late),"valid late checkpoint written")
	hash=FileAccess.get_sha256(save_path)
	g.hud.continue_button.disabled=false
	g.hud._hold_continue_for_later_pack()
	check(g.hud.continue_button.disabled and not pack.mounted and not g.load_game(),"late Continue correctly waits")
	check(g.player.global_position==position and g.flags.coins==fees and FileAccess.get_sha256(save_path)==hash,"late Continue refusal preserves exact hero/fee/save")
	check(DirAccess.copy_absolute(original,attempt)==OK and FileAccess.get_sha256(original)==FileAccess.get_sha256(attempt),"actual far PCK copied exactly")
	pack.request()
	pack._process(0.2)
	check(pack.mounted,"actual far PCK mounted")
	for key in BEDS.values():check(ResourceLoader.exists(bed_path(key),"AudioStreamOggVorbis"),"original detached OGG delivered "+key)
	for path in ["res://art/ambience/celestial_works_rootscape.ogg","res://art/ambience/submerged_histories_rootscape.ogg"]:
		check(ResourceLoader.exists(path,"AudioStreamOggVorbis"),"original later cave track available after mounting "+path)
	check(FileAccess.get_sha256(save_path)==hash and g.load_game(),"mount did not change checkpoint; late Continue succeeds")
	close_ui()
	check(g.player.global_position.is_equal_approx(city.ARRIVAL) and g.flags.coins==fees,"actual late Continue preserved capital and coins")
	# Valid prior story-receipt fixture; no earned progression claim.
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.chests.append("underroot_test_road_open")
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	var desk:Dictionary=city.npc("watch")
	g.dungeon._move(city.at(float(desk.x),float(desk.z)))
	close_ui()
	check(g.underroot_route_allowed() and g.vault_ready() and g.plains_allowed(),"isolated native QA charter and valid prior receipt gates")
	if not g.underroot_route_allowed():
		print("DETACHED_QA_POLICY ",g.underroot_charter_preview()," ",g.flags.get("underroot_charter")," ",city.Story.underroot_briefing_status(g.flags))
		world.queue_free();await process_frame;quit(1);return
	check(g.underroot_route("underroot_landing"),"actual capital survey route to Landing")
	await hear("underroot_landing",routes.NAMES.underroot_landing)
	var current:="underroot_landing"
	for next in ["underroot_refuge","underroot_hushbell","underroot_accord","underroot_archive","underroot_annex","underroot_vault"]:
		g.dungeon._move(routes.port(current,"east"))
		close_ui()
		check(g.underroot_route(next),"actual linked route "+next)
		current=next
		if BEDS.has(next):await hear(next,routes.NAMES[next])
		else:
			await process_frame
			await process_frame
			g.sfx._process(1.0)
			check(g.zone_at(g.player.global_position)==routes.NAMES[next] and g.sfx.active_bed=="root_hearth" and g.sfx.settlement_ambience.stream!=null,"shared refuge original still selected")
	g.dungeon._move(plains.VAULT_EXIT)
	close_ui()
	check(g.plains_travel(true),"actual eastern Vault exit to Great Plains")
	await hear(plains.ID,plains.NAME)
	g.flags[plains.KEY]={"schema":1,"records":plains.ORDER.duplicate()}
	g.dungeon._move(wind.FRONTIER_EXIT)
	close_ui()
	check(g.windgrass_travel(true),"actual Frontier eastern gate")
	await hear(wind.ID,wind.NAME)
	g.flags[wind.KEY]={"schema":1,"records":wind.ORDER.duplicate()}
	g.dungeon._move(wind.CENTER+Vector3(45,0,0))
	close_ui()
	check(g.exterior_interact(),"actual Windgrass route to Briarwood")
	await hear("briarwood_commons",ext.region("briarwood_commons").name)
	g.flags[ext.KEY]={"schema":1,"records":{"briarwood_commons":ext.order("briarwood_commons")}}
	g.dungeon._move(ext.exit_at("briarwood_commons"))
	close_ui()
	check(g.exterior_interact(),"actual Briarwood route to Highwind")
	await hear("highwind_ridge",ext.region("highwind_ridge").name)
	check(g.save_game(),"actual Highwind checkpoint")
	hash=FileAccess.get_sha256(save_path)
	check(g.load_game() and FileAccess.get_sha256(save_path)==hash,"actual late Highwind Continue unchanged")
	await hear("highwind_ridge",ext.region("highwind_ridge").name)
	world.process_mode=Node.PROCESS_MODE_DISABLED
	for child in world.find_children("*","AudioStreamPlayer",true,false):
		child.stop();child.stream=null
	world.queue_free()
	await process_frame
	print("DETACHED_AMBIENCE ",checks," checks; ",fails," failures")
	quit(0 if fails==0 else 1)
