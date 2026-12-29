extends CanvasLayer
## Compact responsive status indicator. Never mutates local save data.
var panel: PanelContainer
var title: Label
var detail: Label

func _ready() -> void:
	layer = 24
	panel = PanelContainer.new()
	# Slim status pill, top-centre: never covers the player card (top-left),
	# the minimap/notes (top-right) or the joystick (bottom-left).
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -110.0
	panel.offset_right = 110.0
	panel.offset_top = 4.0
	panel.offset_bottom = 28.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color("17231f")
	parchment.border_color = Color("aa8955")
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(8)
	parchment.set_content_margin_all(3)
	panel.add_theme_stylebox_override("panel", parchment)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	title = Label.new()
	title.text = "Connecting…"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", Color("ead29c"))
	column.add_child(title)
	# Detail text is kept for callers but not shown: the pill stays one line.
	detail = Label.new()
	detail.visible = false
	column.add_child(detail)
	_resize()

func _resize() -> void:
	if panel == null:
		return
	panel.offset_top = 4.0
	panel.offset_bottom = 28.0

func update_state(state: String, message: String) -> void:
	if title == null or detail == null:
		return
	var nearby := message.strip_edges().replace("World presence · ", "")
	match state:
		"connected":
			title.text = "● Online" + ("  ·  " + nearby if nearby != "" and nearby.length() < 28 else "")
		"realm_online":
			title.text = "● Account Realm"
		"realm_wait":
			title.text = "◌ Realm paused / authorizing"
		"realm_retry":
			title.text = "Realm paused / reconnecting"
		"realm_blocked":
			title.text = "○ Realm locked · no local fallback"
		"reconnecting":
			title.text = "◌ Reconnecting…"
		"offline":
			title.text = "○ Offline (solo)"
		_:
			title.text = "Connecting…"
	detail.text = message
	match state:
		"connected", "realm_online":
			panel.modulate = Color(0.75, 1.0, 0.78, 0.96)
		"reconnecting", "realm_wait", "realm_retry":
			panel.modulate = Color(1.0, 0.85, 0.52, 0.96)
		"offline", "realm_blocked":
			panel.modulate = Color(1.0, 0.67, 0.65, 0.96)
		_:
			panel.modulate = Color(0.81, 0.91, 1.0, 0.96)
