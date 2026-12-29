extends SceneTree
## Title layout and input ownership through actual HUD scene; no progression grants.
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
	var rows:Array=[]
	for i in range(6):
		rows.append({"id":"title_%d"%i,"label":"Title %d"%i,"requirement":"Earn through ordinary gameplay","earned":i==0})
	var actions:Array=[]
	ui.title_chosen.connect(func(id:String):actions.append(id))
	ui.show_title_picker(rows,"","")
	await settle()
	hud._process(0.0)
	var r:Rect2=ui.title_panel.get_global_rect()
	ck(ui.root.get_viewport_rect().encloses(r),"compact picker bounded")
	ck(r.encloses(ui.title_close.get_global_rect()),"fixed Close visible")
	ck(r.encloses(ui.title_more.get_global_rect()),"fixed More visible")
	ck(ui.title_buttons.size()==6 and not ui.title_buttons[0].disabled and ui.title_buttons[1].disabled,"eligibility retained")
	ck(hud._title_picker_open() and hud.blocking() and hud.touch._controls_blocked(),"modal owns input")
	ck(not wp.encounter_ui.visible,"encounter hidden")
	ck(not wp.bell_ui.visible and not wp.progression_ui.visible,"other shared cards hidden")
	ck(not hud.touch.finger_down(0,Vector2(90,270)),"title gesture cannot move world")
	ck(game.player.touch_input==Vector2.ZERO,"touch remains neutral")
	ui.title_more.pressed.emit()
	await settle()
	ck(ui.title_scroll.scroll_vertical>0,"touch page reaches later rows")
	ui.title_previous.pressed.emit()
	await settle()
	ck(ui.title_scroll.scroll_vertical==0,"Previous restores first row")
	ui.title_buttons[0].pressed.emit()
	ck(actions==["title_0"],"chooses exactly original earned id")
	ui.show_title_picker(rows,"title_0","Title 0")
	await settle()
	ck(ui.title_buttons[0].disabled and not ui.title_clear.disabled,"wearing marker and Clear")
	ui.title_clear.pressed.emit()
	ck(actions==["title_0","clear"],"Clear exact action")
	root.size=Vector2i(320,240)
	await settle()
	ck(ui.root.get_viewport_rect().encloses(ui.title_panel.get_global_rect()),"tiny viewport bounded")
	ck(ui.title_panel.get_global_rect().encloses(ui.title_close.get_global_rect()),"tiny Close reachable")
	hud.escape()
	ck(not hud._title_picker_open() and not hud.blocking(),"one Escape releases picker")
	ck(wp.encounter_ui.visible,"encounter restored")
	ck(wp.bell_ui.visible and wp.progression_ui.visible,"other shared cards restored")
	ui.show_title_picker(rows,"","")
	hud.toggle_help()
	ck(not ui.title_panel.visible and hud.help_panel.visible,"Help replaces stale picker")
	hud.toggle_help()
	ck(not hud._title_picker_open(),"old picker does not resurrect")
	print("TITLE_MODAL_SMOKE: %d checks, %d failures"%[n,bad])
	quit(1 if bad else 0)
