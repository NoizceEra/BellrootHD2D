extends SceneTree
## Real HUD/input ownership using actual nodes, not account or campaign grants.
var n:=0
var bad:=0
func _initialize()->void:call_deferred("_run")
func ck(ok:bool,label:String)->void:
	n+=1
	if not ok:bad+=1
	print("PASS " if ok else "FAIL ",label)
func settle()->void:
	for i in range(5):await process_frame
func _run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(640,360)
	var main:Node=load("res://main.tscn").instantiate()
	root.add_child(main)
	await settle()
	var game:Node=main.game
	var hud:CanvasLayer=game.hud
	var wp:Node=game.shared_presence
	game.started=true
	hud.title_screen.hide()
	hud.hud_root.show()
	hud.apply_layout()
	wp._attach_chat()
	wp._attach_encounter()
	wp._attach_bell()
	wp._attach_progression()
	wp.encounter_ui.apply_state({"name":"Grove Sentinel","hp":180,"max_hp":180},true,true)
	hud._process(0.0)
	var ui=wp.chat_ui
	await settle()
	ck(hud.shared_quick_control_at(ui.emote_button.get_global_rect().get_center()),"visible chat row passed to GUI before stick")
	game.player.touch_input=Vector2(1,0)
	ui.emote_button.pressed.emit()
	await settle()
	ck(hud._quick_actions_open() and hud.blocking() and hud.touch._controls_blocked(),"quick action blocks all world controls")
	ck(game.player.touch_input==Vector2.ZERO,"pending touch released immediately")
	ck(not wp.encounter_ui.visible and not wp.bell_ui.visible and not wp.progression_ui.visible,"unrelated shared cards temporarily hidden")
	ck(not hud.touch.finger_down(0,Vector2(90,270)),"modal gesture cannot acquire joystick")
	hud.escape()
	ck(not hud._quick_actions_open() and not hud.blocking(),"one Escape returns to world")
	ck(wp.encounter_ui.visible and wp.bell_ui.visible and wp.progression_ui.visible,"all shared cards restored")
	ui.emote_button.pressed.emit()
	hud.toggle_help()
	ck(not ui.quick_actions_open() and hud.help_panel.visible,"Help closes old action palette")
	hud.toggle_help()
	ck(not ui.quick_actions_open(),"prior palette does not resurrect")
	ui.emote_button.pressed.emit()
	ui.show_player_menu("Fixture",Vector2(100,100))
	ck(not ui.quick_actions_open() and ui.player_menu.visible,"context menu replaces quick palette")
	hud.escape()
	ck(not hud.blocking(),"ordinary world ownership restored")
	# Stop/free audio after the checks, rather than leaking active streams on exit.
	for node in main.find_children("*","AudioStreamPlayer",true,false):
		node.stop()
		node.stream=null
	main.queue_free()
	await settle()
	print("QUICK_ACTION_MODAL: %d checks, %d failures"%[n,bad])
	quit(1 if bad else 0)
