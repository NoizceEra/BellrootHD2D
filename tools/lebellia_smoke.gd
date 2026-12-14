extends SceneTree
const Main:=preload("res://main.tscn")
const City:=preload("res://scripts/lebellia.gd")
const Lite:=preload("res://scripts/lite.gd")
const Save:=preload("res://scripts/save_store.gd")
var failures:=0
var checks:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):
		quit(2)
		return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("city.json")
	game.new_game("hammer")
	game.started=true
	game.hud.close_menus()
	if game.world.arrival.locked():game.world.arrival.finish()
	check(City.layout().get("districts",[]).size()==12 and City.layout().get("buildings",[]).size()==39,"Twelve wards and 39 buildings")
	check(not world.region_stream.live.has("lebellia"),"Capital unloaded at startup")
	game.player.global_position=City.GATE
	if "--qa-staged-capital" in OS.get_cmdline_user_args():
		world.world_stream.update(City.GATE,true)
		world.room_stream.ensure("inn")
		world.room_stream.ensure("lodge_marsh")
		check(world.world_stream.live.size()>0 and world.room_stream.live.size()==2,"Source caches populated")
	check(City.prompt(game).contains("Lebellia"),"Gate interaction exists")
	game.interact()
	check(world.region_stream.capital_transition or City.holds(game.player.global_position),"Actual interaction dispatcher accepts gate travel")
	if "--qa-staged-capital" in OS.get_cmdline_user_args():
		check(world.region_stream.capital_transition and game.player.global_position==City.GATE and not world.region_stream.live.has("lebellia"),"Travel waits at origin")
		check(not City.move(game,City.ARRIVAL),"Duplicate travel blocked")
		for i in 240:
			if not world.region_stream.capital_transition:break
			await process_frame
		check(world.region_stream.capital_steps_done>=50 and not paused,"Staged capital finished and unpaused")
		check(world.region_stream.capital_steps_done==world.region_stream.capital_steps_total,"All reported stages completed")
		check(world.region_stream.capital_trimmed_patches>0 and world.region_stream.capital_trimmed_rooms==2,"Inactive scenery and rooms released before city")
		check(world.room_stream.live.is_empty(),"No inactive room residency during capital travel")
		check(world.world_stream.live.is_empty(),"No mainland visual patch overlap at arrival")

		print("CAPITAL_STAGES ",world.region_stream.capital_steps_done," peak_us=",world.region_stream.capital_peak_step_usec)
	check(City.holds(game.player.global_position),"Travel enters capital")
	if not world.region_stream.live.has("lebellia"):quit(1);return
	check(world.region_stream.live.has("lebellia") and game.zone_at(game.player.global_position)=="Lebellia","Region streamed and classified")
	var city_root:Node3D=world.region_stream.live.lebellia.root
	check(city_root.get_child_count()>150,"City geometry instantiated")
	check(city_root.get_node_or_null("LebelliaHeartroot")!=null,"Heartroot replaces central bell")
	check(city_root.get_node_or_null("LebelliaGroundCover")!=null,"Batched city vegetation")
	check(city_root.get_node_or_null("lebellia_ecosystem_00")!=null and city_root.get_node_or_null("lebellia_ecosystem_15")!=null,"Sixteen additional civic resident circuits")
	check(world.get_node_or_null("chimecross_ecosystem_00")!=null,"Village ecosystem lives in mainland scene")
	check(city_root.get_node_or_null("lebellia_gate")!=null,"Travel steward instantiated")
	check(city_root.get_node_or_null("LebelliaParkedCaravan")!=null,"Physical caravan decoration instantiated")
	var festival:Node=city_root.get_node_or_null("LebelliaFestival")
	check(is_instance_valid(festival) and festival.get_child_count()==4,"All seasonal displays instantiated")
	City.decorate_season(world,"Stillwater")
	check(festival.get_node("Stillwater").visible and not festival.get_node("Seedwake").visible,"Shared calendar selects physical seasonal display")
	check(city_root.get_node_or_null("lebellia_embassy")!=null and city_root.get_node_or_null("lebellia_exchange")!=null and city_root.get_node_or_null("lebellia_watch")!=null and city_root.get_node_or_null("lebellia_commons")!=null,"Four outer ward stewards instantiated")
	check(city_root.get_node_or_null("lebellia_ambient_merchant")!=null,"Ambient residents instantiated")
	var civic:Array=city_root.get_children().filter(func(n):return str(n.name).begins_with("lebellia_civic_"))
	check(civic.size()==12,"Twelve additional Lite civic inhabitants")
	var guard_species:Dictionary={}
	for resident in civic:
		if str(resident.sheet_id).begins_with("lebellia_guard_"):
			guard_species[resident.sheet_id]=true
			check(resident.texture!=null and resident.occupation=="royal_watch","Official guard costume and occupational circuit")
	check(guard_species.size()==4,"All four Royal Watch species present in Lite")
	check(City.holds(City.at(65,0)) and City.holds(City.at(0,59)) and not City.holds(City.at(73,0)),"Expanded city boundary")
	game.player.global_position=City.at(0,9)
	check(City.interact(game) and City.Story.count(game.flags)==1,"Guide records charter testimony")
	check(not City.Story.record(game,"guide") and City.Story.count(game.flags)==1,"Charter testimony is idempotent")
	game.hud.windows.close()
	game.player.global_position=City.at(0,-33)
	check(City.interact(game) and City.Story.count(game.flags)==2,"Council records charter testimony")
	game.hud.windows.close()
	game.player.global_position=City.at(-38,-36)
	check(City.interact(game) and City.Story.count(game.flags)==3,"Archive records charter testimony")
	check(City.Story.recovered(game.flags).is_empty(),"Undiscovered accounts remain hidden")
	game.hud.windows.close()
	var original_sky:String=game.flags.sky
	game.flags.sky="tie"
	check(City.Story.sky(game.flags).contains("tethers hold"),"Council honors tied sky choice")
	game.flags.sky="free"
	check(City.Story.sky(game.flags).contains("sails remain free"),"Council honors free sky choice")
	game.flags.sky=original_sky
	check(City.Story.stage(game.flags)=="A visitor from Chimecross","Fresh visitor welcome preserves home quest")
	game.player.global_position=City.at(0,9)
	game.hud.windows.open("lebellia")
	var atlas_found:=false
	for child in game.hud.windows.body.find_children("*","TextureRect",true,false):
		if child.texture!=null and child.texture.resource_path.ends_with("lebellia_town.png"):atlas_found=true
	check(atlas_found,"City guide renders labeled town atlas")
	game.hud.windows.close()
	var save:Dictionary=Save.read(game.save_path)
	check(save.get("pos",[])==[City.RETURN.x,City.RETURN.z],"Legacy-safe checkpoint returns to Chimecross")
	game.player.global_position=City.at(0,33)
	check(City.nearby(game.player.global_position)=="gate","Wayfarer steward proximity")
	check(not City.travel(game,"Cloudgrove"),"Level gate blocks premature Cloudgrove")
	check(not City.travel(game,"Starfall Heights"),"Undiscovered waystone blocked")
	game.hud.windows.open("lebellia")
	var return_button:Button=null
	for child in game.hud.windows.body.find_children("*","Button",true,false):
		if child.text=="Chimecross • Free":return_button=child
	check(return_button!=null and not return_button.disabled,"Travel UI exposes free return")
	if return_button!=null:return_button.pressed.emit()
	check(not City.holds(game.player.global_position) and not world.region_stream.live.has("lebellia"),"Return unloads city")
	check(game.player.global_position.distance_to(City.RETURN)<.01,"Return uses safe gate")
	check(City.Story.count(Save.read(game.save_path).get("flags",{}))==3,"Charter records survive save checkpoint")
	game.player.global_position=City.WILLOW_GATE
	world.region_stream.update(City.WILLOW_GATE)
	var willow_root:Node3D=world.region_stream.live.willowmere.root
	check(willow_root.get_node_or_null("willowmere_ecosystem_00")!=null and willow_root.get_node_or_null("willowmere_ecosystem_03")!=null,"Willowmere local resident circuits streamed")
	check(City.prompt(game).contains("Lebellia"),"Willowmere charter passage prompt")
	game.interact()
	check(world.region_stream.capital_transition or City.holds(game.player.global_position),"Actual dispatcher accepts Willowmere charter passage")
	if "--qa-staged-capital" in OS.get_cmdline_user_args():
		for i in 240:
			if not world.region_stream.capital_transition:break
			await process_frame
	check(City.holds(game.player.global_position),"Willowmere charter route connects to capital")
	game.player.global_position=City.at(0,33)
	check(City.travel(game,"Chimecross"),"Free capital return after Willowmere route")
	if "--qa-staged-capital" in OS.get_cmdline_user_args():
		var old_save:String=game.save_path
		game.save_path=qa.path_join("missing/rollback.json")
		game.player.global_position=City.GATE
		check(City.interact(game),"Rollback travel accepted")
		for i in 240:
			if not world.region_stream.capital_transition:break
			await process_frame
		check(game.player.global_position==City.GATE and not world.region_stream.live.has("lebellia") and not paused,"Failed checkpoint returns to origin")
		game.save_path=old_save
		var lamp_count:int=world.lamps.size()
		var original_save:Dictionary=Save.read(game.save_path)
		game.player.global_position=City.GATE
		check(City.interact(game),"Cancellation travel accepted")
		for i in 90:
			if world.region_stream.capital_steps_done>=5 and world.get_node_or_null("Region_lebellia")!=null:break
			await process_frame
		game.player.global_position=City.RETURN
		for i in 240:
			if not world.region_stream.capital_transition:break
			await process_frame
		check(not paused and not world.region_stream.live.has("lebellia") and world.get_node_or_null("Region_lebellia")==null,"Interrupted preparation discards partial capital")
		check(world.lamps.size()==lamp_count,"Partial transition does not leak lamps")
		check(world.world_stream.live.size()>0,"Source visual patches restored")
		check(Save.read(game.save_path)==original_save,"Interrupted transition leaves checkpoint unchanged")
	game.dungeon._move(City.Cloud.landing())
	var sky_root:Node3D=world.region_stream.live.cloudgrove.root
	check(sky_root.get_node_or_null("cloudgrove_ecosystem_00")!=null and sky_root.get_node_or_null("cloudgrove_ecosystem_05")!=null,"Cloudgrove local resident circuits streamed")
	game.dungeon._move(City.RETURN)
	check(not world.region_stream.live.has("cloudgrove") and not world.region_stream.live.has("willowmere"),"Regional ambience scenes unload on exit")
	var svg:=FileAccess.get_file_as_string("res://art/living_world/lebellia_town.svg")
	var img:=Image.new()
	check(img.load_svg_from_string(svg)==OK and img.get_width()==1280,"Town graphic renders")
	if not img.is_empty():img.save_png(qa.path_join("lebellia_town.png"))
	print("LEBELLIA_SMOKE checks=",checks," failures=",failures)
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
