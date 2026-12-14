extends SceneTree
const R=preload("res://scripts/underroot/routes.gd")
const E=preload("res://scripts/underroot/exterior_story.gd")
const F=preload("res://scripts/underroot/great_plains_story.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const S=preload("res://scripts/underroot/exterior_services.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world:Node3D=load("res://main.tscn").instantiate();root.add_child(world)
	await process_frame
	var g:Node=world.game
	g.save_path=qa.path_join("underroot-wave03.json")
	g.new_game("bellstaff");g.started=true;g.hud.close_menus()
	world.arrival.finish();world.arrival.set_process(false);g.hud.hide()
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	g.flags.underroot_charter={"schema":"underroot-charter-v1","accepted":true}
	g.flags.underroot_unaa={"schema":1,"records":["boot","accord_ledger","memorial_register","annex_index"]}
	g.flags.underroot_act={"schema":1,"stage":4,"choice":"preserve"}
	g.flags[F.KEY]={"schema":1,"records":F.ORDER.duplicate()}
	g.flags[W.KEY]={"schema":1,"records":W.ORDER.duplicate()}
	g.flags[E.KEY]={"schema":1,"records":{"briarwood_commons":E.order("briarwood_commons"),"highwind_ridge":E.order("highwind_ridge")}}
	if not world.region_stream.registry.enable_underroot_preview():quit(3);return
	for id in ["underroot_landing","underroot_refuge","underroot_annex","underroot_vault"]+S.ids():
		world.region_stream.ensure(id)
		if not world.region_stream.live.has(id):push_error("fixture gate "+id);quit(4);return
		var at:Vector3=R.CENTERS[id]+Vector3(7,0,-7.6) if id in R.IDS else S.center(id)+S.local(S.spec(id).shop)+Vector3(0,0,1.8)
		g.dungeon._move(at)
		world._update_weather(.016)
		for j in 10:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join(id+".png"))!=OK:quit(5);return
		print("OUTER_VISUAL ",id)
	print("OUTER_VISUAL_PASS")
	quit(0)
