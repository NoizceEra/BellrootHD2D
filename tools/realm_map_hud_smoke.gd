extends SceneTree
## Real HUD and EncounterUI; isolated title/visibility contract, not an account playthrough.
var count := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func check(ok: bool, label: String) -> void:
 count += 1
 if not ok: failures += 1
 print("PASS " if ok else "FAIL ", label)
func _run() -> void:
 var main: Node = load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var game: Node = main.game
 var hud: CanvasLayer = game.hud
 var presence: Node = game.shared_presence
 presence._attach_encounter()
 var encounter: CanvasLayer = presence.encounter_ui
 var data := {"name":"Grove Sentinel","hp":180,"max_hp":180}
 encounter.apply_state(data,true,true)
 check(encounter.panel.visible and encounter.visible,"near encounter initially visible")
 game.persistent_realm=true
 hud.hud_root.show()
 hud.title_screen.hide()
 hud.touch.pending[90]={"id":"a0","held_for":0.0,"inspected":false}
 hud.touch.held[90]="a0"
 game.player.touch_input=Vector2(1,0)
 hud._show_map(true)
 check(hud.bigmap.visible and hud.map_legend.visible and hud.map_close.visible,"realm chart and close controls available")
 check(not hud.map_nav.visible,"realm chart hides unavailable local menu pages")
 check(not encounter.visible and encounter.panel.visible,"encounter canvas suppressed without losing near state")
 check(hud.touch.pending.is_empty() and hud.touch.held.is_empty() and game.player.touch_input==Vector2.ZERO,"chart opening clears pending world touch")
 encounter.apply_state(data,true,true)
 check(not encounter.visible and encounter.panel.visible,"server state refresh cannot overpaint chart")
 hud._show_map(false)
 check(not hud.bigmap.visible and not hud.map_nav.visible and not hud.map_legend.visible,"all chart parts close")
 check(encounter.visible and encounter.panel.visible,"near encounter restored after chart close")
 encounter.apply_state(data,true,false)
 hud._show_map(true)
 hud._show_map(false)
 check(encounter.visible and not encounter.panel.visible,"distant encounter does not resurrect")
 encounter.apply_state(data,true,true)
 hud.toggle_help()
 hud._process(0)
 check(hud.help_panel.visible and not encounter.visible,"help owns screen instead of encounter")
 hud.toggle_help()
 hud._process(0)
 check(not hud.help_panel.visible and encounter.visible,"help close restores encounter")
 hud.toggle_hud()
 hud._process(0)
 check(not encounter.visible,"hidden HUD keeps encounter hidden")
 hud.toggle_hud()
 hud._process(0)
 check(encounter.visible,"HUD restoration restores encounter")
 game.persistent_realm=false
 hud._show_map(true)
 check(hud.map_nav.visible and hud.map_nav.get_child_count()>0,"solo retains classic chart navigation")
 hud._show_map(false)
 print("REALM_MAP_HUD_SMOKE checks=%d failures=%d" % [count,failures])
 quit(1 if failures else 0)
