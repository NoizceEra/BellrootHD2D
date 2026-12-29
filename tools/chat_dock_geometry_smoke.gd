extends SceneTree
## Actual Control layout regression: no input row outside viewport or overlap with chat toggle.
const ChatUI = preload("res://scripts/world_chat_ui.gd")
var checks := 0
var failures := 0
func _initialize() -> void: call_deferred("_run")
func _check(ok: bool, description: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  push_error("CHAT_GEOMETRY_FAIL: " + description)
func _run() -> void:
 for shape in [Vector2i(1280,720), Vector2i(960,540), Vector2i(720,1280)]:
  var viewport := SubViewport.new()
  viewport.size = shape
  root.add_child(viewport)
  var ui := ChatUI.new()
  ui.start_collapsed = shape.x < 1280
  viewport.add_child(ui)
  for _i in range(4): await process_frame
  if ui.start_collapsed: ui.show_panel()
  for _i in range(4): await process_frame
  var bounds := viewport.get_visible_rect()
  var panel_rect := ui.panel.get_global_rect()
  var entry_rect := ui.entry.get_global_rect()
  var toggle_rect := ui.toggle_button.get_global_rect()
  var label := str(shape)
  print("CHAT_GEOMETRY ",label," panel ",panel_rect," entry ",entry_rect," toggle ",toggle_rect," min ",ui.panel.get_combined_minimum_size())
  _check(bounds.encloses(panel_rect),label+" entire dock on screen")
  _check(entry_rect.end.y <= bounds.end.y - 10,label+" actual input row above safe margin")
  _check(panel_rect.encloses(entry_rect),label+" input completely inside dock")
  _check(not panel_rect.intersects(toggle_rect),label+" toggle does not overlap dock")
  _check(ui.log.size.y >= 80,label+" useful scrollable log remains")
  _check(not ui.start_collapsed or ui.entry.has_focus(),label+" touch dock focuses real input on open")
  var sent: Array = []
  ui.submitted.connect(func(channel: String, msg: String): sent.append([channel,msg]))
  ui.entry.text = "/invite FixturePeer"
  ui.entry.text_submitted.emit(ui.entry.text)
  _check(sent==[["nearby","/invite FixturePeer"]],label+" actual entry submits invite")
  viewport.queue_free()
  await process_frame
 print("CHAT_GEOMETRY_SMOKE: %d checks, %d failures" % [checks,failures])
 quit(1 if failures else 0)
