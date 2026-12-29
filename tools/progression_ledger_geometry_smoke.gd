extends SceneTree
const ProgressUI = preload("res://scripts/world_progression_ui.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, msg: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  push_error("PROGRESSION_GEOMETRY_FAIL " + msg)
func _run() -> void:
 for shape in [Vector2i(1280,720), Vector2i(960,540), Vector2i(720,1280), Vector2i(480,800), Vector2i(360,640)]:
  var view := SubViewport.new()
  view.size=shape
  root.add_child(view)
  var ui := ProgressUI.new()
  view.add_child(ui)
  await process_frame
  ui.apply_state({"scope":"verified_character","level":30,"xp":94,"coins":1751,"inventory":{"sentinel_leaf":5,"driftglass":4,"vault_shard":10},"loadout":{"weapon":{"name":"Chorus Bow"},"armour":{"name":"Chorus Leathers"},"power_percent":20,"pulse_ward_percent":20,"explicit":true},"quests":{"grove_vigil":5,"sky_warden_vigil":5},"journal":[{"name":"Grove Vigil","steps":[{"name":"Sentinel victories","progress":5,"goal":5}]},{"name":"The Harmony Toll","steps":[{"name":"Join the bell circle","progress":1,"goal":1}]},{"name":"Underroot Vault","steps":[{"name":"Clear the vault","progress":1,"goal":1}]},{"name":"Sky Vigil","steps":[{"name":"Warden victories","progress":5,"goal":5}]}],"titles":["Grove Guardian","Sky Warden","Vault Victor"],"collection":{"ready":true,"gear":[1,2],"companions":[1]}})
  ui.toggle_ledger()
  for _n in range(4): await process_frame
  var bounds := view.get_visible_rect()
  var rect := ui.panel.get_global_rect()
  print("PROGRESSION_GEOMETRY ",shape," panel ",rect," bounds ",bounds," min ",ui.panel.get_combined_minimum_size())
  _check(bounds.encloses(rect),str(shape)+" complete ledger fits viewport")
  _check(ui.scope_label.text.contains("SERVER-SAVED"),str(shape)+" saved scope")
  ui.show_reward({"scope":"verified_character","source":"gather_root_patch","earned":{"xp":4,"coins":0,"root_fibre":1}})
  for _n in range(3): await process_frame
  _check(bounds.encloses(ui.panel.get_global_rect()),str(shape)+" reward panel fits")
  _check(ui.event_label.text.contains("+1 Root Fibre"),str(shape)+" actual reward content")
  if shape == Vector2i(1280,720) or shape == Vector2i(360,640):
   var resized := Vector2i(360,640) if shape.x == 1280 else Vector2i(1280,720)
   view.size = resized
   for _n in range(4): await process_frame
   _check(view.get_visible_rect().encloses(ui.panel.get_global_rect()),str(shape)+" resize to "+str(resized)+" stays in viewport")
   _check(absf(ui.panel.get_global_rect().get_center().x - resized.x / 2.0) <= 2.0,str(shape)+" resize keeps ledger centered")
  ui.toggle_ledger()
  _check(not ui.panel.visible,str(shape)+" closes pinned ledger")
  view.queue_free()
  await process_frame
 print("PROGRESSION_GEOMETRY_SMOKE: %d checks, %d failures" % [checks,failures])
 quit(1 if failures else 0)
