extends SceneTree
## Real standalone HUD geometry, sticky Close, scrollability and modality.
## Uses an isolated fresh hero; viewport sizes are test layouts, not physical devices.
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",label)
func by_text(node:Node,label:String)->Button:
	if node is Button and node.text==label:return node
	for child in node.get_children():
		var found:=by_text(child,label)
		if found!=null:return found
	return null
func settle()->void:
	for i in 5:await process_frame
func _run()->void:
	var main:Node=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	var isolated:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if isolated.is_empty() or not DirAccess.dir_exists_absolute(isolated) or game.persistent_realm:
		quit(2)
		return
	game.save_path=isolated.path_join("solo-help.json")
	var hud:CanvasLayer=game.hud
	# Title Help is reachable without a save. Keep desktop/pad and touch paths.
	hud.toggle_help()
	await settle()
	check(hud.help_panel.visible and hud.help_panel.get_parent()==hud.root,"title Help raised above title")
	hud.escape()
	check(not hud.help_panel.visible and hud.title_screen.visible,"Escape closes title Help without starting")
	game.new_game("bow","Help Tester")
	game.started=true
	game.hud.close_menus()
	game.options.touch="on"
	game.apply_options()
	await settle()
	if game.world.arrival.locked():game.world.arrival.finish()
	await settle()
	# Disabled stretch intentionally exercises exact logical UI rectangles in
	# headless native; the separate browser test exercises actual CSS scaling.
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_factor=1.0
	for sz in [Vector2i(1280,720),Vector2i(844,390),Vector2i(640,360),Vector2i(320,240)]:
		root.size=sz
		await settle()
		for readable in [false,true]:
			game.options.readable_text=readable
			hud.apply_accessibility()
			hud.toggle_help()
			await settle()
			var view:Rect2=hud.root.get_viewport_rect()
			var card:Rect2=hud.help_panel.get_global_rect()
			var label: String="%sx%s readable=%s"%[sz.x,sz.y,readable]
			print("GEOMETRY ",label," view=",view," card=",card)
			check(view.size.is_equal_approx(Vector2(sz)/root.content_scale_factor),label+" exact scaled logical viewport")
			check(view.encloses(card),label+" full help card inside viewport")
			check(view.get_center().distance_to(card.get_center())<2,label+" card centered")
			var close:=by_text(hud.help_panel,"Close")
			check(close!=null and close.visible and view.encloses(close.get_global_rect()),label+" visible and reachable Close")
			var scroll:ScrollContainer=null
			for child in hud.help_panel.find_children("*","ScrollContainer",true,false):
				scroll=child
				break
			check(scroll!=null and scroll.visible and view.encloses(scroll.get_global_rect()),label+" scroll viewport visible")
			check(hud.help_keys.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART,label+" long solo text wraps")
			check(hud.help_keys.text.contains("Step out of red circles.") and hud.help_keys.text.contains("Hold a skill or potion button to read it"),label+" full guide preserved")
			check(game.input_locked(), label+" modal blocks movement/casts")
			if scroll!=null:
				var bar:=scroll.get_v_scroll_bar()
				check(bar.max_value>bar.page,label+" vertical overflow actually scrollable")
				# A touch browser synthesizes a pressed mouse event on the GUI.
				# The former panel-wide close handler dismissed Help on swipe start.
				var mouse_down:=InputEventMouseButton.new()
				mouse_down.button_index=MOUSE_BUTTON_LEFT
				mouse_down.pressed=true
				mouse_down.position=scroll.get_global_rect().get_center()
				hud.help_panel.gui_input.emit(mouse_down)
				check(hud.help_panel.visible,label+" GUI press cannot dismiss guide")
				if not hud.help_panel.visible:
					hud.toggle_help()
					await settle()
				var wheel:=InputEventMouseButton.new()
				wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
				wheel.pressed=true
				wheel.position=scroll.get_global_rect().get_center()
				wheel.global_position=wheel.position
				root.push_input(wheel,true)
				await settle()
				check(hud.help_panel.visible,label+" mouse wheel does not dismiss")
				check(scroll.scroll_vertical>0,label+" actual GUI wheel advances scroll")
				scroll.scroll_vertical=int(bar.max_value)
				await settle()
				check(scroll.scroll_vertical>0 and close!=null and view.encloses(close.get_global_rect()),label+" scroll reaches end without moving Close")
			else:
				check(false,label+" vertical overflow actually scrollable")
				check(false,label+" GUI press cannot dismiss guide")
				check(false,label+" mouse wheel does not dismiss")
				check(false,label+" actual GUI wheel advances scroll")
				check(false,label+" scroll reaches end without moving Close")
			if close!=null:close.pressed.emit()
			else:hud.escape()
			await settle()
			check(not hud.help_panel.visible and not game.input_locked(),label+" dismissal restores world")
	print("SOLO_HELP_LAYOUT checks=%d failures=%d"%[checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for player in main.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
		player.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
