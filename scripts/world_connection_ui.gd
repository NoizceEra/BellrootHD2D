extends CanvasLayer
## Compact responsive status indicator. Never mutates local save data.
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
	panel.offset_right = 292.0
	panel.offset_bottom = 79.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color("17231f")
	parchment.border_color = Color("aa8955")
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(8)
	parchment.set_content_margin_all(7)
	panel.add_theme_stylebox_override("panel", parchment)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	title = Label.new()
	title.text = "GROVE LINK  ·  CONNECTING"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("ead29c"))
	column.add_child(title)
	detail = Label.new()
	detail.text = "Connecting to shared world"
	detail.add_theme_font_size_override("font_size", 11)
	detail.add_theme_color_override("font_color", Color("d7ddcb"))
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(detail)
	_resize()

func _resize() -> void:
	if panel == null:
		return
	if get_viewport().get_visible_rect().size.x < 620.0:
		panel.offset_left = 8.0
		panel.offset_top = 8.0
		panel.offset_right = 226.0
		panel.offset_bottom = 76.0
	else:
		panel.offset_left = 14.0
		panel.offset_top = 14.0
		panel.offset_right = 292.0
		panel.offset_bottom = 79.0

func update_state(state: String, message: String) -> void:
	if title == null or detail == null:
		return
	title.text = "GROVE LINK  ·  " + state.to_upper()
	detail.text = message
	match state:
		"connected":
			panel.modulate = Color(0.75, 1.0, 0.78, 0.96)
		"reconnecting":
			panel.modulate = Color(1.0, 0.85, 0.52, 0.96)
		"offline":
			panel.modulate = Color(1.0, 0.67, 0.65, 0.96)
		_:
			panel.modulate = Color(0.81, 0.91, 1.0, 0.96)
