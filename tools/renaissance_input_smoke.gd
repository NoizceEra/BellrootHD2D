extends SceneTree
const Main=preload("res://main.tscn")
const Skills=preload("res://scripts/skills.gd")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,message:String)->bool:
	if not ok:
		push_error("RENAISSANCE_INPUT_FAIL: "+message)
		quit(1)
	return ok
func _run()->void:
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not check(not scratch.is_empty() and DirAccess.dir_exists_absolute(scratch),"isolated save directory"):return
	game.save_path=scratch.path_join("renaissance_input.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.close_menus()
	game.options.touch="on"
	game.apply_options()
	var hud:Node=game.hud
	var touch:Control=hud.touch
	# Let the deferred opening sequence begin before checking ordinary input.
	await process_frame
	await process_frame
	if game.world.arrival.locked():
		if not check(touch._controls_blocked(),"arrival locks world controls"):return
		game.world.arrival.finish()
	game.flags["chimecross_intro_seen"]=true
	game.world.arrival.story_available=false
	await process_frame
	for dims in [Vector2(480,720),Vector2(640,360),Vector2(1280,720)]:
		touch.size=dims
		for page in [0,1]:
			touch.skill_page=page
			var buttons:Dictionary=touch.buttons()
			for id in buttons:
				if not check(touch.button_at(buttons[id][0])==id,"touch centre selects "+id):return
	touch.skill_page=0
	touch.size=Vector2(640,720)
	var point:=Vector2(90,620)
	if not check(touch.finger_down(7,point),"claim first finger"):return
	touch.owned_fingers[7]=true
	touch.finger_move(7,point+Vector2(45,0))
	if not check(game.player.touch_input.length()>0,"joystick active"):return
	var cancel:=InputEventScreenTouch.new()
	cancel.index=7
	cancel.pressed=false
	cancel.canceled=true
	touch._input(cancel)
	if not check(touch.stick_finger==-1 and not touch.owned_fingers.has(7) and game.player.touch_input==Vector2.ZERO,"canceled touch releases ownership"):return
	for menu in ["bag","journal","map","skills","hero"]:
		hud.open_menu(menu)
		await process_frame
		if not check(game.input_locked() and touch._controls_blocked() and not game.cast_slot(0),"world skill blocked behind "+menu):return
		if not check(not touch.finger_down(8,point),"touch rejected behind "+menu):return
		hud.close_menu_pages()
		await process_frame
	hud.help_panel.visible=true
	if not check(game.input_locked() and touch._controls_blocked(),"help blocks input"):return
	hud.help_panel.visible=false
	game.shared_presence.housing_pending=true
	if not check(game.input_locked() and touch._controls_blocked(),"housing transition blocks input"):return
	game.shared_presence.housing_pending=false
	point=Vector2(90,touch.size.y-92)
	if not check(not touch._controls_blocked(),"world unlocked after modals"):return
	if not check(touch.finger_down(9,point),"movement resumes"):return
	touch.finger_move(9,point+Vector2(40,0))
	game.player.level=60
	if not check(Skills.equip(game.player.build(),60,"4",4) and Skills.equip(game.player.build(),60,"5",5),"equip advanced slots"):return
	hud.rebuild_hotbar()
	touch.skill_page=1
	for slot in [4,5]:
		game.player.mana=game.player.max_mana
		var cast:=InputEventScreenTouch.new()
		cast.index=slot+10
		cast.position=touch.buttons()["a%d"%slot][0]
		cast.pressed=true
		touch._input(cast)
		# a/q discs are deferred: a tap casts on release, a hold
		# inspects (touch.gd finger_down/finger_up). Press alone
		# must not cast yet.
		if not check(game.player.cooldowns[slot]==0.0 and touch.pending.has(slot+10),"touch cast slot "+str(slot)+" deferred until release"):return
		cast.pressed=false
		touch._input(cast)
		if not check(game.player.cooldowns[slot]>0.0 and touch.stick_finger==9 and game.player.touch_input.length()>0,"simultaneous touch movement and real cast slot "+str(slot)):return
	touch._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	if not check(game.player.touch_input==Vector2.ZERO and touch.stick_finger==-1,"application focus release"):return
	print("RENAISSANCE_INPUT_PASS: 3 layouts, both hotbar pages, simultaneous movement and advanced casts, touch cancellation, menu/modal locks, focus loss")
	main.queue_free()
	await process_frame
	quit(0)
