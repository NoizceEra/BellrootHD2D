extends SceneTree
const Main=preload("res://main.tscn")
const R=preload("res://scripts/underroot/routes.gd")
const Life=preload("res://scripts/underroot/refuge_life.gd")
const L=preload("res://scripts/lebellia.gd")
const S=preload("res://scripts/sfx.gd")
var checks:=0
var failures:=0
var g:Node
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=L.npc("watch")
	g.dungeon._move(L.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	var themes:Dictionary={}
	for id in R.IDS:themes[S.theme_for(R.NAMES[id])]=true
	check("four original themes",themes.size()==4 and not themes.has("village"))
	for key in themes:
		if key in ["root_hearth","root_water","root_memorial","root_machine"]:
			var score:AudioStream=g.sfx._regional_stream(key)
			check("original hearth score is imported",score is AudioStreamOggVorbis)
			check("original hearth score loops",score is AudioStreamOggVorbis and score.loop)
			check("hearth score duration",absf(score.get_length()-32.0)<.1)
		var w:AudioStreamWAV=g.sfx._ambient(key)
		check("loop "+key,w.loop_mode==AudioStreamWAV.LOOP_FORWARD and w.loop_end==211680)
		check("quiet seam "+key,abs(w.data.decode_s16(0))<8 and abs(w.data.decode_s16(w.data.size()-2))<8)
		check("audio length "+key,w.data.size()==423360)
	check("eight residents",Life.PEOPLE.size()==8)
	if R.enabled():
		g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
		check("charter",g.accept_underroot_charter())
		check("landing",g.underroot_route(R.IDS[0]))
		g.player.global_position=R.port(R.IDS[0],"east")
		check("refuge travel",g.underroot_route("underroot_refuge"))
		await physics_frame
		await physics_frame
		var centre:Vector3=R.CENTERS.underroot_refuge
		var group:Node=g.world.region_stream.live.underroot_refuge.root
		for id in Life.PEOPLE:
			check("resident "+id,group.find_children("Resident_"+id,"Node3D",true,false).size()==1)
		var before:Dictionary=g.flags.duplicate(true)
		g.player.global_position=centre+Life.position_for("provisions",g.refuge_shift)
		check("unfunded exchange",not g.underroot_exchange("resin"))
		g.deep_progress.visit("underroot_lumenwater","spring")
		check("actual merchant",g.underroot_interact() and g.hud.windows.mode=="underroot_provisions")
		var button:Button
		for n in g.hud.windows.find_children("*","Button",true,false):
			if n.text=="Exchange Lantern Resin":button=n
		check("exchange button",is_instance_valid(button) and not button.disabled)
		if is_instance_valid(button):button.pressed.emit()
		check("conservation",g.deep_progress.bag.silt_pearl==1 and g.deep_progress.bag.get("lantern_resin",0)==3)
		check("repeat denied",not g.underroot_exchange("resin"))
		check("unknown denied",not g.underroot_exchange("bad"))
		g.hud.close_menus()
		g.player.global_position=centre
		check("remote denied",not g.underroot_exchange("fibre"))
		var old_shift:int=g.refuge_shift
		g.refuge_shift_timer=46.0
		await process_frame
		await process_frame
		check("actual schedule switches",g.refuge_shift!=old_shift)
		for id in Life.PEOPLE:
			var actor:Node3D=group.find_children("Resident_"+id,"Node3D",true,false)[0]
			check("schedule position "+id,actor.position==Life.position_for(id,g.refuge_shift))
		g.player.global_position=centre+Life.position_for("provisions",g.refuge_shift)
		check("shift interaction",g.underroot_exchange("fibre"))
		check("second trade conservation",g.deep_progress.bag.rootglass==1 and g.deep_progress.bag.reed_fibre==4)
		check("global economy untouched",g.flags.bag==before.bag and g.flags.gear==before.gear and g.flags.coins==before.coins)
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture="):
				g.player.global_position=centre+Vector3(-5,0,-4)
				g.world._follow(1.0)
				for i in 15:await process_frame
				await RenderingServer.frame_post_draw
				check("capture",root.get_texture().get_image().save_png(arg.trim_prefix("--capture="))==OK)
	else:check("default exchange denied",not g.underroot_exchange("resin"))
	for lite in [false,true]:
		for id in R.IDS:
			var node:=R.build(id,lite)
			var decor:Node=node.get_node("RegionalArt")
			var count:=decor.find_children("*","MeshInstance3D",true,false).size()
			check("bounded dressing "+id,count>0 and count<=32)
			check("no decorative collision "+id,decor.find_children("*","StaticBody3D",true,false).is_empty())
			check("no extra lights "+id,decor.find_children("*","OmniLight3D",true,false).is_empty())
			print("ART_BUDGET ",id," lite=",lite," extra_meshes=",count," total=",node.find_children("*","MeshInstance3D",true,false).size())
			node.free()
	for cue in ["refuge_rest","refuge_exchange","refuge_archive","underroot_line","underroot_disc","underroot_ring"]:
		g.sfx.play(cue)
		check("original scene cue "+cue,g.sfx.streams.get(cue) is AudioStreamWAV and g.sfx.streams[cue].get_length()>0.0)
	g.sfx.set_music(true)
	g.sfx.set_region("Lumenwater Trail")
	g.sfx._process(1.0)
	check("field score actual transition",g.sfx.region_key=="root_water" and g.sfx.music.stream is AudioStreamOggVorbis)
	g.sfx._process(1.0)
	var prior_db:float=g.sfx.music.volume_db
	g.sfx.set_region("Rootside Refuge")
	g.sfx._process(.2)
	check("audible fade out",g.sfx.music.volume_db<prior_db and g.sfx.region_key=="root_water")
	g.sfx.set_music(false)
	check("muted",g.sfx.music.volume_db<=-79)
	g.sfx.set_region("Hushbell Hollow")
	g.sfx._process(1.0)
	check("transition",g.sfx.region_key=="root_memorial" and g.sfx.region_tracks.size()<=2)
	g.sfx.set_region("Brass Archive")
	g.sfx._process(1.0)
	check("cache bounded",g.sfx.region_key=="root_machine" and g.sfx.region_tracks.size()<=2)
	print("ARTISTIC_INTEGRATION %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
