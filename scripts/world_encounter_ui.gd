extends CanvasLayer
## Read-only for legacy world sessions; experimental attack needs server input_v1.
signal strike_requested

var hp_label: Label
var bar: ProgressBar
var strike: Button
var status: Label
var hit_label: Label

func _ready() -> void:
	layer = 19
	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 16.0
	panel.offset_right = 280.0
	panel.offset_top = -160.0
	panel.offset_bottom = -16.0
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	var title_label := Label.new()
	title_label.text = "GROVE SENTINEL  /  SHARED EVENT"
	v.add_child(title_label)
	hp_label = Label.new()
	hp_label.text = "Waiting for the shared-world server..."
	v.add_child(hp_label)
	bar = ProgressBar.new()
	bar.max_value = 180
	bar.value = 180
	bar.show_percentage = false
	v.add_child(bar)
	strike = Button.new()
	strike.text = "Challenge Sentinel"
	strike.disabled = true
	strike.pressed.connect(func(): strike_requested.emit())
	v.add_child(strike)
	status = Label.new()
	status.text = "Experimental: combat rewards unavailable"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(status)
	hit_label = Label.new()
	hit_label.text = ""
	hit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hit_label)

func show_hit(data: Dictionary) -> void:
	if hit_label == null:
		return
	var actor := str(data.get("source_name", "Adventurer"))
	var damage := int(data.get("damage", 0))
	hit_label.text = "%s struck for %d damage!" % [actor, damage]
	if bool(data.get("defeated", false)):
		hit_label.text += " Sentinel defeated!"
	bar.modulate = Color(1.0, 0.57, 0.48)
	var tween := create_tween()
	tween.tween_property(bar, "modulate", Color.WHITE, 0.55)

func apply_state(data: Dictionary, input_mode: bool, player_near: bool) -> void:
	var max_hp := maxi(1, int(data.get("max_hp", 180)))
	var hp := clampi(int(data.get("hp", max_hp)), 0, max_hp)
	bar.max_value = max_hp
	bar.value = hp
	hp_label.text = "%d / %d HP   ·   shared across players" % [hp, max_hp]
	strike.disabled = not input_mode or not player_near or hp <= 0
	if hp <= 0:
		status.text = "Sentinel resting. The grove will awaken again."
	elif not input_mode:
		status.text = "Attack preview requires server movement test mode"
	elif not player_near:
		status.text = "Approach the Sentinel to participate"
	else:
		status.text = "Server validates range, cooldown, damage and HP"
