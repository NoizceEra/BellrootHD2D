extends SceneTree
const Main=preload("res://main.tscn")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,why:String)->bool:
	if not ok:
		push_error("LW01_GAME_FAIL: "+why)
		quit(1)
	return ok
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not check(not scratch.is_empty() and DirAccess.dir_exists_absolute(scratch),"isolated save root"):return
	var main:=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path=scratch.path_join("lw01.json")
	game.new_game("hammer")
	game.started=true
	game.hud.close_menus()
	if game.world.arrival.locked():game.world.arrival.finish()
	game.player.global_position=Vector3(14,0,8)
	game.world.region_stream.update(game.player.global_position)
	var presence:Node=game.shared_presence
	var state:Dictionary={"type":"settlement_state","project_id":"chimecross_resting_garden","points":20,"revision":2,"stage":1}
	presence.joined_map="chimecross"
	presence._receive(state)
	if not check(not is_instance_valid(presence.settlement_view),"legacy feature disabled"):return
	presence.settlement_enabled=true
	presence._receive(state)
	var view:Node=presence.settlement_view
	if not check(is_instance_valid(view) and is_instance_valid(view.stage_model),"negotiated stage rendered in actual world"):return
	if not check(view.stage_model.global_position.distance_to(Vector3(14,0,8))<.01,"world anchor"):return
	var before:Dictionary=game.flags.duplicate(true)
	view.set_context(true,Vector2(14,8))
	view.open()
	if not check(presence.settlement_open() and game.input_locked(),"modal locks actual world input"):return
	presence._receive({"type":"settlement_state","project_id":"chimecross_resting_garden","points":60,"revision":6,"stage":3})
	view.close()
	if not check(game.flags==before and not presence.settlement_open(),"shared updates do not change solo save"):return
	presence._clear()
	await process_frame
	if not check(not is_instance_valid(presence.settlement_view) and not presence.settlement_open(),"disconnect clears model and UI"):return
	print("LW01_GAME_PASS: feature opt-in, physical stage anchor, input lock, solo isolation, disconnect cleanup")
	main.queue_free()
	await process_frame
	quit(0)
