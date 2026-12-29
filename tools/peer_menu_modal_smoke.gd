extends SceneTree
## Exact actual HUD tree input ownership; no real session or progression grant.
var n:=0
var bad:=0
func _initialize()->void:call_deferred("_run")
func ck(ok:bool,label:String)->void:
 n+=1
 if not ok:bad+=1
 print("PASS " if ok else "FAIL ",label)
func _run()->void:
 var main:Node=load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var game:Node=main.game
 var hud:CanvasLayer=game.hud
 var wp:Node=game.shared_presence
 game.started=true
 hud.title_screen.hide()
 hud.hud_root.show()
 hud.apply_layout()
 wp._attach_chat()
 wp._attach_encounter()
 wp.encounter_ui.apply_state({"name":"Grove Sentinel","hp":180,"max_hp":180},true,true)
 hud._process(0.0)
 ck(not hud._peer_menu_open(),"initial peer menu closed")
 ck(wp.encounter_ui.visible,"normal encounter visible")
 wp.open_roster_menu("fixture-peer","Fern",Vector2(190,150))
 await process_frame
 ck(hud._peer_menu_open() and hud.blocking(),"peer menu owns HUD blocking")
 ck(wp.chat_ui.visible and wp.chat_ui.player_menu.visible,"peer menu canvas stays visible")
 ck(not wp.encounter_ui.visible,"encounter hidden while reading peer menu")
 ck(hud.touch._controls_blocked(),"touch joystick cannot capture peer menu")
 ck(not hud.touch.finger_down(0,Vector2(320,464)),"touch drag is not a world action")
 ck(game.player.touch_input==Vector2.ZERO,"joystick stays neutral")
 hud.escape()
 ck(not hud._peer_menu_open() and not hud.blocking(),"Escape clears only peer menu")
 ck(wp.encounter_ui.visible,"encounter returns after menu")
 wp.open_roster_menu("fixture-peer","Fern",Vector2(190,150))
 hud.toggle_help()
 ck(not wp.chat_ui.player_menu.visible and hud.help_panel.visible,"Help replaces peer menu")
 hud.toggle_help()
 ck(not hud._peer_menu_open(),"no stale menu restored")
 print("PEER_MENU_MODAL_SMOKE: %d checks, %d failures"%[n,bad])
 quit(1 if bad else 0)
