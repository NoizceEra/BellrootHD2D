extends SceneTree
## Full native game-scene QA against disposable localhost fixture.
var checks:=0
var failures:=0
var g:Node
var presence:Node
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->bool:
	checks+=1
	if not ok:failures+=1;print("FAIL ",label)
	return ok
func wait_until(test:Callable,ms:int)->bool:
	var end:=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		if test.call():return true
		await create_timer(.08).timeout
	return false
func signal_file(folder:String,key:String)->bool:
	var file:=FileAccess.open(folder.path_join(key),FileAccess.WRITE)
	if file==null:return false
	file.store_string("ok")
	file.close()
	return true
func _run()->void:
	var barrier:=OS.get_environment("BELLROOT_PVP_QA_BARRIER")
	var appdata:=OS.get_environment("APPDATA").replace("\\","/")
	var folder:=barrier.replace("\\","/")
	var args:=OS.get_cmdline_user_args()
	var expected_name:=""
	var loopback:=false
	for arg in args:
		if arg.begins_with("--world-name="):expected_name=arg.trim_prefix("--world-name=")
		if arg.begins_with("--world-url=ws://127.0.0.1:"):loopback=true
	if not "--qa-pvp-full-game" in args or not loopback or expected_name not in ["Moss","Reed","Fern","Lily"] or folder.is_empty() or not DirAccess.dir_exists_absolute(barrier) or not appdata.begins_with(folder+"/") or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		print("PVP_FULL_GAME_REFUSED: isolated localhost fixture and save directory required")
		quit(2)
		return
	var walk_in:bool="--qa-pvp-walk-in" in args
	var main:Node=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	g=main.game
	if not check(is_instance_valid(g),"full game boot"):quit(1);return
	print("FULL_GAME_BOOT")
	g.new_game(str({"Moss":"bow","Reed":"bellstaff","Fern":"hammer","Lily":"blades"}[expected_name]))
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	presence=g.shared_presence
	if not check(await wait_until(func():return presence.connected and not presence.awaiting_character and is_instance_valid(presence.duel_ui) and presence.duel_ui.available,20000),"selected and connected"):quit(1);return
	print("FULL_GAME_READY")
	var ui:CanvasLayer=presence.duel_ui
	var name:String=str(presence.identity)
	var names:Array[String]=["Moss","Reed","Fern","Lily"]
	if walk_in:
		if not check(not ui.arena,"outside arena at initial selection"):quit(1);return
		g.player.forced_input=Vector2(0,1)
		var entered:=await wait_until(func():return presence.last_server_position.y>=18.0,12000)
		g.player.forced_input=Vector2.ZERO
		if not check(entered and ui.arena,"walked into arena using normal movement"):quit(1);return
	if not check(ui.arena,"arena available"):quit(1);return
	if not check(signal_file(barrier,"ready-"+name),"client ready barrier"):quit(1);return
	for other in names:
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("ready-"+other)),20000),"ready "+other):quit(1);return
	var mode:int=ui.mode_names.find("tournament4")
	if not check(mode>=0,"tournament capability"):quit(1);return
	# Queue deterministically so semifinal pairings are reproducible.
	var index:int=names.find(name)
	if index>0:
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("queued-"+names[index-1])),15000),"previous entrant queued"):quit(1);return
	ui.mode_picker.select(mode)
	ui.queue_join.pressed.emit()
	if not check(await wait_until(func():return ui.queued or presence.duel_input_active(),10000),"tournament queue accepted"):quit(1);return
	if not check(signal_file(barrier,"queued-"+name),"queue barrier"):quit(1);return
	if not check(await wait_until(func():return presence.duel_input_active(),20000),"semifinal active"):quit(1);return
	var first_id:String=ui.match_id
	var hp:float=g.player.hp
	var mana:float=g.player.mana
	var xp:int=g.player.xp
	var coins:int=int(g.flags.coins)
	if not check(signal_file(barrier,"semi-"+name),"semifinal barrier"):quit(1);return
	for other in names:
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("semi-"+other)),15000),"semifinal "+other):quit(1);return
	await create_timer(3.4).timeout
	if name in ["Reed","Lily"]:
		ui.surrender.pressed.emit()
	else:
		if not check(await wait_until(func():return presence.duel_input_active() and ui.match_id!=first_id,15000),"advanced to final"):quit(1);return
		if not check(signal_file(barrier,"final-"+name),"final barrier"):quit(1);return
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("final-"+("Fern" if name=="Moss" else "Moss"))),10000),"both finalists ready"):quit(1);return
		await create_timer(3.4).timeout
		if name=="Fern":ui.surrender.pressed.emit()
	if not check(await wait_until(func():return not ui.tournament_active and "Tournament champion: Moss" in ui.notice.text,25000),"single champion shown"):quit(1);return
	check(not presence.duel_input_active(),"match ended")
	check(g.player.hp==hp and g.player.mana==mana and g.player.xp==xp and int(g.flags.coins)==coins,"campaign vitals and progression unchanged")
	print("PVP_FULL_GAME ",checks," checks, ",failures," failures")
	presence._clear()
	main.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
