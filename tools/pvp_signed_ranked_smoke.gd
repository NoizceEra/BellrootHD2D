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
	if not "--qa-pvp-full-game" in args or not loopback or expected_name not in ["Moss","Fern"] or folder.is_empty() or not DirAccess.dir_exists_absolute(barrier) or not appdata.begins_with(folder+"/") or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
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
	g.new_game("bow" if expected_name=="Moss" else "hammer")
	g.hud.close_menus()
	if g.world.arrival.locked():g.world.arrival.finish()
	presence=g.shared_presence
	if not check(await wait_until(func():return presence.connected and not presence.awaiting_character and is_instance_valid(presence.duel_ui) and presence.duel_ui.available,20000),"selected and connected"):quit(1);return
	print("FULL_GAME_READY")
	var ui:CanvasLayer=presence.duel_ui
	var name:String=str(presence.identity)
	var other:="Fern" if name=="Moss" else "Moss"
	if walk_in:
		if not check(not ui.arena,"outside arena at initial selection"):quit(1);return
		g.player.forced_input=Vector2(0,1)
		var entered:=await wait_until(func():return presence.last_server_position.y>=18.0,12000)
		g.player.forced_input=Vector2.ZERO
		if not check(entered and ui.arena,"walked into arena using normal movement"):quit(1);return
	if not check(ui.arena,"arena available"):quit(1);return
	if not check(signal_file(barrier,"ready-"+name),"client ready barrier"):quit(1);return
	if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("ready-"+other)),15000),"both players ready"):quit(1);return
	if not check(await wait_until(func():return not presence._peer_id_for_name(other).is_empty(),20000),"other real avatar visible"):quit(1);return
	if not check("Seasonal ranked" in ui.mode_picker.get_item_text(0),"durable seasonal capability"):quit(1);return
	ui.mode_picker.select(0)
	ui.queue_join.pressed.emit()
	if not check(await wait_until(func():return presence.duel_input_active(),10000),"match started"):quit(1);return
	var hp:float=g.player.hp
	var mana:float=g.player.mana
	var xp:int=g.player.xp
	var coins:int=int(g.flags.coins)
	await create_timer(3.4).timeout
	if name=="Moss":
		check(g.cast_slot(0),"game ability routed")
		if not check(await wait_until(func():return ui.rival_bar.value==80,8000),"authoritative hit"):quit(1);return
		if not check(signal_file(barrier,"hit-confirmed"),"attacker acknowledged hit"):quit(1);return
		await create_timer(1.1).timeout
		check(g.cast_slot(3),"game tactic routed")
		if not check(await wait_until(func():return ui.tactic_at>Time.get_ticks_msec(),5000),"server tactic cooldown"):quit(1);return
		if not check(signal_file(barrier,"tactic-confirmed"),"tactic acknowledged"):quit(1);return
	else:
		if not check(await wait_until(func():return ui.own_bar.value==80,5000),"practice health"):quit(1);return
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("hit-confirmed")),10000),"both clients observed hit"):quit(1);return
		check(g.cast_slot(2),"game guard routed")
		if not check(await wait_until(func():return ui.guard_at>Time.get_ticks_msec(),5000),"server guard cooldown"):quit(1);return
		if not check(await wait_until(func():return FileAccess.file_exists(barrier.path_join("tactic-confirmed")),10000),"tactical action acknowledged"):quit(1);return
		ui.surrender.pressed.emit()
	check(await wait_until(func():return not presence.duel_input_active(),10000),"match terminal")
	check(await wait_until(func():return "Season rating recorded." in ui.notice.text,10000),"durable receipt confirmed")
	check(g.player.hp==hp and g.player.mana==mana and g.player.xp==xp and int(g.flags.coins)==coins,"campaign vitals and progression unchanged")
	print("PVP_FULL_GAME ",checks," checks, ",failures," failures")
	presence._clear()
	main.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
