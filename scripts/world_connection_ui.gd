extends CanvasLayer
## Small world-connection indicator; intentionally does not alter save state.
var panel: PanelContainer
var title: Label
var detail: Label

func _ready() -> void:
 layer = 24
 panel = PanelContainer.new()
 panel.anchor_left = 0.0
 panel.anchor_top = 0.0
 panel.offset_left = 14.0
 panel.offset_top = 14.0
 panel.offset_right = 255.0
 panel.offset_bottom = 72.0
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(panel)
 var column := VBoxContainer.new()
 column.add_theme_constant_override("separation", 2)
 column.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.add_child(column)
 title = Label.new()
 title.text = "GROVE LINK  ·  CONNECTING"
 title.add_theme_font_size_override("font_size", 12)
 column.add_child(title)
 detail = Label.new()
 detail.text = "Connecting to shared world"
 detail.add_theme_font_size_override("font_size", 11)
 column.add_child(detail)

func update_state(state: String, message: String) -> void:
 if title == null or detail == null:
  return
 title.text = "GROVE LINK  ·  " + state.to_upper()
 detail.text = message
 match state:
  "connected":
   panel.modulate = Color(0.75, 1.0, 0.78, 0.94)
  "reconnecting":
   panel.modulate = Color(1.0, 0.85, 0.52, 0.94)
  "offline":
   panel.modulate = Color(1.0, 0.67, 0.65, 0.94)
  _:
   panel.modulate = Color(0.81, 0.91, 1.0, 0.94)
