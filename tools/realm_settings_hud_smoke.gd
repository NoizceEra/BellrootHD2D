extends SceneTree
## Real account-mode HUD tree geometry/controls; no network admission or grant.
var count:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
 count+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",label)
func by_text(node:Node,label:String)->Button:
 if node is Button and node.text==label:return node
 for child in node.get_children():
  var b:=by_text(child,label)
  if b!=null:return b
 return null
func _run()->void:
 var main:Node=load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var game:Node=main.game
 var hud:CanvasLayer=game.hud
 check(game.persistent_realm,"real account realm build flag")
 game.started=true
 hud.title_screen.hide()
 hud.hud_root.show()
 hud.apply_layout()
 check(not hud.dock.visible and not hud.dodge_label.visible,"realm hides unsupported local potion and dodge surfaces")
 check(hud.corner_buttons.filter(func(b):return b.visible).size()==3,"realm keeps only map, rest and help shortcuts")
 var presence:Node=game.shared_presence
 presence._attach_encounter()
 presence.encounter_ui.apply_state({"name":"Grove Sentinel","hp":180,"max_hp":180},true,true)
 hud.toggle_help()
 await process_frame
 check(hud.help_panel.visible and is_instance_valid(hud.realm_help_scroll),"realm help scroll available")
 await process_frame
 await process_frame
 var rect:Rect2=hud.help_panel.get_global_rect()
 check(hud.root.get_viewport_rect().encloses(rect),"help card fits actual viewport after reparent")
 check(rect.get_center().distance_to(hud.root.get_viewport_rect().get_center())<2,"help card centered")
 print("HELP_RECT ",rect," VIEW ",hud.root.get_viewport_rect())
 check(hud.help_keys.text.contains("Local campaign") or hud.help_keys.text.contains("local campaign"),"help distinguishes local and realm")
 check(not hud.help_keys.text.contains("R F G"),"no unsupported potion hotkeys")
 check(not presence.encounter_ui.visible,"help hides encounter")
 var settings:Button=by_text(hud.help_panel,"Settings / leave")
 check(settings!=null,"touch-accessible settings button")
 if settings!=null:settings.pressed.emit()
 await process_frame
 check(hud.pause_menu.visible and paused and not hud.help_panel.visible,"settings transitions to pause")
 check(is_instance_valid(hud.realm_options_button) and not hud.realm_options_panel.visible,"options initially collapsed")
 print("OPTIONS_RECT ",hud.realm_options_button.get_global_rect()," VIEW ",hud.root.get_viewport_rect())
 hud.realm_options_button.pressed.emit()
 await process_frame
 check(hud.pause_menu.visible and hud.realm_options_panel.visible,"actual Options action expands without closing")
 var cb:Button=by_text(hud.realm_options_panel,"Readable text")
 check(cb!=null,"readable text toggle present")
 if cb!=null:
  cb.button_pressed=not cb.button_pressed
 check(game.options.readable_text==true and hud.access_readable==true,"readable preference applies without journey save")
 var row:Node=hud.realm_options_panel.get_child(2)
 var picker:OptionButton=row.get_child(1)
 picker.select(1)
 picker.item_selected.emit(1)
 check(game.options.touch_hand=="left","touch handedness applies")
 hud.realm_options_button.pressed.emit()
 check(not hud.realm_options_panel.visible and hud.pause_menu.visible,"options collapse within pause")
 check(by_text(hud.pause_menu,"Leave account realm")!=null,"explicit account leave remains")
 hud.escape()
 check(not paused and not hud.pause_menu.visible,"Escape resumes")
 check(presence.encounter_ui.visible,"encounter restored")
 hud.toggle_help()
 var close:Button=by_text(hud.help_panel,"Close")
 if close!=null:close.pressed.emit()
 check(not hud.help_panel.visible,"explicit help close works")
 check(not game.save_game(true),"realm does not save local campaign")
 print("REALM_SETTINGS_HUD_SMOKE checks=%d failures=%d"%[count,failures])
 # The stock Linux headless backend releases playback refs asynchronously.
 # Shut down only the test scene, after all behavioral checks have run.
 main.process_mode=Node.PROCESS_MODE_DISABLED
 game.sfx.music_on=false
 game.sfx.set_process(false)
 for type_name in ["AudioStreamPlayer","AudioStreamPlayer2D","AudioStreamPlayer3D"]:
  for child in main.find_children("*",type_name,true,false):
   child.stop()
   child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(1 if failures else 0)
