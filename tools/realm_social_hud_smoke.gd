extends SceneTree
## Real Godot modal focus and screen ownership; isolated UI fixture.
var count := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func check(ok: bool,label: String) -> void:
 count += 1
 if not ok: failures += 1
 print("PASS " if ok else "FAIL ",label)
func _run() -> void:
 var main: Node = load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var game: Node = main.game
 var hud: CanvasLayer = game.hud
 var presence: Node = game.shared_presence
 game.started=true
 game.persistent_realm=true
 hud.title_screen.hide()
 hud.hud_root.show()
 presence.connected=true
 presence.joined=true
 presence.lfg_enabled=true
 presence._attach_chat()
 presence._attach_encounter()
 var chat: CanvasLayer=presence.chat_ui
 var encounter: CanvasLayer=presence.encounter_ui
 var data: Dictionary={"name":"Grove Sentinel","hp":180,"max_hp":180}
 encounter.apply_state(data,true,true)
 chat.show_panel()
 chat.entry.grab_focus()
 check(chat.entry.has_focus(),"chat takes focus normally")
 hud.touch.pending[3]={"id":"a0","held_for":0.0,"inspected":false}
 hud.touch.held[3]="a0"
 game.player.touch_input=Vector2(1,0)
 chat._send("/lfg panel")
 check(presence.social_panel_open(),"actual chat command opens party board")
 check(not chat.visible and not chat.entry.has_focus(),"covered chat releases focus synchronously")
 check(not encounter.visible and encounter.panel.visible,"combat layer hidden without discarding state")
 check(hud.touch.pending.is_empty() and hud.touch.held.is_empty() and game.player.touch_input==Vector2.ZERO,"pending touch released")
 check(game.input_locked(),"world controls locked while social open")
 encounter.apply_state(data,true,true)
 check(not encounter.visible,"recurring combat refresh cannot cover board")
 hud.escape()
 hud._process(0.0)
 check(not presence.social_panel_open() and encounter.visible and chat.visible,"one Escape closes board and restores controls")
 check(not chat.entry.has_focus(),"chat not refocused on board closure")
 check(presence.open_social_section("group"),"group board reopens")
 hud.toggle_map()
 check(not presence.social_panel_open() and hud.bigmap.visible and not encounter.visible,"map replaces board, no overlapping combat")
 hud._show_map(false)
 check(encounter.visible and chat.visible,"map close restores chat/combat")
 check(presence.open_social_section("group"),"group reopens before help")
 hud.toggle_help()
 hud._process(0.0)
 check(not presence.social_panel_open() and hud.help_panel.visible and not encounter.visible,"help replaces board")
 hud.toggle_help()
 hud._process(0.0)
 check(encounter.visible and chat.visible,"help close restores controls")
 check(presence.open_social_section("group"),"group reopens before whisper")
 presence.social_ui.requested.emit({"type":"_whisper_arm","handle":"FixtureFriend"})
 check(not presence.social_panel_open() and chat.visible and chat.entry.has_focus() and chat.entry.text=="/w FixtureFriend ","whisper restores chat focus synchronously")
 print("REALM_SOCIAL_HUD_SMOKE checks=%d failures=%d"%[count,failures])
 quit(1 if failures else 0)
