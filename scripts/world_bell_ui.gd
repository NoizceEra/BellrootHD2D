extends CanvasLayer
## M28: ephemeral shared Harmony Bell. No local-save mutation.
signal ring_requested

var panel: PanelContainer
var detail: Label
var action: Button
var event_label: Label

func _ready() -> void:
	layer = 18
	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -146.0
	panel.offset_right = 146.0
	panel.offset_top = 77.0
	panel.offset_bottom = 205.0
	if get_viewport().get_visible_rect().size.x < 620.0:
		panel.offset_left = -112.0
		panel.offset_right = 112.0
		panel.offset_top = 270.0
		panel.offset_bottom = 398.0
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color(0.13, 0.17, 0.15, 0.94)
	parchment.border_color = Color(0.78, 0.60, 0.36)
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(9)
	parchment.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", parchment)
	add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "✦  CHIMECROSS HARMONY BELL"
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override("font_color", Color("ebd18c"))
	stack.add_child(heading)
	detail = Label.new()
	detail.text = "The bells await nearby adventurers."
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 11)
	stack.add_child(detail)
	action = Button.new()
	action.text = "Ring the Harmony Bell"
	action.disabled = true
	action.pressed.connect(func(): ring_requested.emit())
	stack.add_child(action)
	event_label = Label.new()
	event_label.add_theme_font_size_override("font_size", 11)
	event_label.add_theme_color_override("font_color", Color("e7bf79"))
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(event_label)
	panel.visible = false

func apply_state(data: Dictionary, input_mode: bool, player_near: bool, own_name: String) -> void:
	if panel == null:
		return
	# Server-owned trials are opt-in via the input_v1 server mode; without it the card would be dead UI.
	panel.visible = player_near and input_mode
	if not player_near:
		return
	var people: Array = data.get("participants", [])
	# participants is per-viewer redacted server-side (mute/block/hidden);
	# participant_count is the true total for the voices-joined count.
	var people_count := int(data.get("participant_count", people.size()))
	var phase := str(data.get("phase", "ready"))
	var required := maxi(2, int(data.get("required", 2)))
	if phase == "resting":
		detail.text = "Harmony awakened! The bell is resonating."
	elif not input_mode:
		detail.text = "Enable shared Grove trials at entry to ring this bell."
	elif people_count > 0:
		detail.text = "%d / %d voices joined. One more adventurer is needed." % [people_count, required]
	else:
		detail.text = "Two distinct adventurers must ring this bell together."
	action.disabled = not input_mode or phase == "resting" or own_name in people
	action.text = "Bell Resonating" if phase == "resting" else ("You've Rung the Bell" if own_name in people else "Ring the Harmony Bell")
	event_label.text = "Shared session: +12 XP and +3 Bells each" if phase != "resting" else "The grove celebrates your shared harmony."

func show_event(data: Dictionary) -> void:
	if event_label == null:
		return
	if str(data.get("event", "")) == "harmony_activated":
		event_label.text = "HARMONY AWAKENED! Everyone heard the bells."
	else:
		event_label.text = "A bell rings out across Chimecross."
