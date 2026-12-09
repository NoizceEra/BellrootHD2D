extends CanvasLayer
signal requested(packet: Dictionary)
var panel: PanelContainer
var heading: Label
var detail: Label
var bar: ProgressBar
var buttons: Dictionary = {}
var state: Dictionary = {}
var received := 0

func _ready() -> void:
	layer = 24
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -155
	panel.offset_right = 155
	panel.offset_top = -180
	panel.offset_bottom = 180
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202d29")
	style.border_color = Color("bd9c65")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	heading = Label.new()
	heading.text = "UNDERROOT VAULT"
	heading.add_theme_color_override("font_color",Color("efcf86"))
	v.add_child(heading)
	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.x = 270
	v.add_child(detail)
	bar = ProgressBar.new()
	bar.show_percentage = false
	v.add_child(bar)
	for key in ["accept","attune","strike","dodge","mend","guard","revive","rally","status","leave"]:
		var b := Button.new()
		b.text = key.capitalize()
		b.pressed.connect(func(): _action(key))
		v.add_child(b)
		buttons[key] = b
	panel.visible = false

func _action(key: String) -> void:
	if key in ["accept","leave","status"]:
		requested.emit({"type":"dungeon_"+key})
	else:
		requested.emit({"type":"dungeon_action","action":key})

func close_panel() -> void:
	state.clear()
	panel.visible = false

func apply_state(data: Dictionary) -> void:
	state = data.duplicate(true)
	received = Time.get_ticks_msec()
	panel.visible = true
	_refresh()

func _process(_delta: float) -> void:
	if not state.is_empty():
		_refresh()

func _refresh() -> void:
	var phase := str(state.get("phase",""))
	var v: Dictionary = state.get("vitals",{})
	var elapsed := Time.get_ticks_msec()-received
	var cooldown := maxi(0,int(state.get("global_ms",0))-elapsed)
	var energy := mini(100,int(state.get("energy",0))+floori(float(elapsed)*0.005))
	var lines: Array[String] = []
	for p in state.get("roster",[]):
		lines.append(str(p.get("name","Ally"))+(" / "+str(p.get("rune")) if p.get("rune") != null else "")+(" / offline" if not p.get("online",false) else (" / ready" if p.get("accepted",false) else " / invited")))
	heading.text = "UNDERROOT VAULT / "+phase.to_upper()
	detail.text = "%s\n%s\nHP %d / 100  |  Shield %d  |  Energy %d\n%s" % [str(state.get("notice","")),str(state.get("enemy","")),int(v.get("hp",100)),int(v.get("shield",0)),energy,"  ·  ".join(lines)]
	if int(state.get("pulse_ms",0))>0:
		detail.text += "\nResonance: %.1fs" % (float(maxi(0,int(state.pulse_ms)-elapsed))/1000.0)
	bar.max_value = maxi(1,int(state.get("max_hp",1)))
	bar.value = int(state.get("hp",0))
	bar.visible = phase=="combat"
	for b in buttons.values():
		b.visible = false
	buttons["leave"].visible = true
	buttons["status"].visible = true
	if phase=="invite":
		buttons["accept"].visible = true
	elif phase=="runes":
		buttons["attune"].visible = true
	elif phase=="checkpoint":
		buttons["rally"].visible = true
	elif phase=="combat":
		buttons["strike"].visible = true
		buttons["dodge"].visible = int(state.get("pulse_ms",0))>0
		buttons["strike"].disabled = cooldown>0 or bool(v.get("downed",false))
		buttons["dodge"].disabled = bool(v.get("downed",false))
		var support: Dictionary = state.get("support_ms",{})
		for ability in state.get("abilities",[]):
			var id := str(ability.get("id",""))
			if buttons.has(id):
				var b: Button = buttons[id]
				b.visible = true
				b.text = "%s / %d energy" % [str(ability.get("name",id)),int(ability.get("cost",0))]
				b.disabled = cooldown>0 or maxi(0,int(support.get(id,0))-elapsed)>0 or energy<int(ability.get("cost",0)) or bool(v.get("downed",false))
