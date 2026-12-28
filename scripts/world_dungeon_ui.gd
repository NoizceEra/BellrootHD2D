extends CanvasLayer
signal requested(packet: Dictionary)
var panel: PanelContainer
var heading: Label
var detail: Label
var bar: ProgressBar
var buttons: Dictionary = {}
var state: Dictionary = {}
var received := 0
var space_view: SubViewportContainer
var movement: HBoxContainer
var scroll: ScrollContainer
var refresh_elapsed:=0.0

func _ready() -> void:
	layer = 24
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -290
	panel.offset_right = 290
	panel.offset_top = -320
	panel.offset_bottom = 320
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202d29")
	style.border_color = Color("bd9c65")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",7)
	scroll.add_child(v)
	get_viewport().size_changed.connect(_resize)
	heading = Label.new()
	heading.text = "UNDERROOT VAULT"
	heading.add_theme_color_override("font_color",Color("efcf86"))
	heading.add_theme_font_override("font",preload("res://art/fonts/Briarhand-Bold.ttf"))
	heading.add_theme_font_size_override("font_size",24)
	v.add_child(heading)
	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.x = 0
	detail.add_theme_font_size_override("font_size",15)
	v.add_child(detail)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y=10
	v.add_child(bar)
	space_view=preload("res://scripts/world_dungeon_space_view.gd").new()
	v.add_child(space_view)
	space_view.hide()
	movement=HBoxContainer.new()
	v.add_child(movement)
	for direction in ["west","north","south","east"]:
		var move_button:=Button.new()
		move_button.text=direction.capitalize()
		move_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		move_button.custom_minimum_size.y=36
		move_button.pressed.connect(func(): requested.emit({"type":"dungeon_move","direction":direction}))
		movement.add_child(move_button)
	movement.hide()
	var actions:=GridContainer.new()
	actions.columns=2
	v.add_child(actions)
	for key in ["accept","attune","strike","dodge","mend","guard","revive","chorling","rally","status","leave"]:
		var b := Button.new()
		b.text = key.capitalize()
		b.custom_minimum_size.y=32
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _action(key))
		actions.add_child(b)
		buttons[key] = b
	panel.visible = false
	_resize()

func _resize() -> void:
	if panel==null or space_view==null:
		return
	var viewport_size:=get_viewport().get_visible_rect().size
	var w:=minf(580.0,maxf(260.0,viewport_size.x-24.0))
	var h:=minf(640.0,maxf(240.0,viewport_size.y-24.0))
	panel.offset_left=-w*.5
	panel.offset_right=w*.5
	panel.offset_top=-h*.5
	panel.offset_bottom=h*.5
	space_view.custom_minimum_size=Vector2(maxf(220.0,w-42.0),minf(350.0,maxf(170.0,h*.50)))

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
	heading.text=str(state.get("name","Underroot Vault")).to_upper()
	received = Time.get_ticks_msec()
	panel.visible = true
	space_view.apply_state(data)
	refresh_elapsed=0.0
	_refresh()

func _process(delta: float) -> void:
	# 0.1s gate (mirror world_living_view): _refresh rebuilds
	# roster/detail strings and button state; 10Hz is plenty
	# for cooldown/energy/resonance (shown to 0.1s). Server
	# state still applies immediately via apply_state.
	refresh_elapsed+=delta
	if refresh_elapsed>=0.1:
		refresh_elapsed=0.0
		if not state.is_empty():
			_refresh()

func _refresh() -> void:
	var phase := str(state.get("phase",""))
	var v: Dictionary = state.get("vitals",{})
	movement.visible=state.has("space") and phase in ["runes","combat","checkpoint"]
	var elapsed := Time.get_ticks_msec()-received
	var cooldown := maxi(0,int(state.get("global_ms",0))-elapsed)
	var energy := mini(100,int(state.get("energy",0))+floori(float(elapsed)*0.005))
	var lines: Array[String] = []
	for p in state.get("roster",[]):
		lines.append(str(p.get("name","Ally"))+(" / "+str(p.get("rune")) if p.get("rune") != null else "")+(" / offline" if not p.get("online",false) else (" / ready" if p.get("accepted",false) else " / invited")))
	heading.text = str(state.get("name","Underroot Vault")).to_upper()+" / "+phase.to_upper()
	detail.text = "%s\n%s\nHP %d / 100  |  Shield %d  |  Energy %d\n%s" % [str(state.get("notice","")),str(state.get("enemy","")),int(v.get("hp",100)),int(v.get("shield",0)),energy,"  ·  ".join(lines)]
	if int(state.get("pulse_ms",0))>0:
		detail.text += ("\nMove outside the orange ring! " if state.has("space") else "\n")+"Resonance: %.1fs" % (float(maxi(0,int(state.pulse_ms)-elapsed))/1000.0)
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
		buttons["dodge"].visible = int(state.get("pulse_ms",0))>0 and not state.has("space")
		buttons["strike"].disabled = cooldown>0 or bool(v.get("downed",false)) or not bool(state.get("can_strike",true))
		buttons["dodge"].disabled = bool(v.get("downed",false))
		var support: Dictionary = state.get("support_ms",{})
		for ability in state.get("abilities",[]):
			var id := str(ability.get("id",""))
			if buttons.has(id):
				var b: Button = buttons[id]
				b.visible = true
				b.text = "%s / %d energy" % [str(ability.get("name",id)),int(ability.get("cost",0))]
				b.disabled = cooldown>0 or maxi(0,int(support.get(id,0))-elapsed)>0 or energy<int(ability.get("cost",0)) or bool(v.get("downed",false))
