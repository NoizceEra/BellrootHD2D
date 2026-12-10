extends CanvasLayer
## Read-only for legacy world sessions; experimental attack needs server input_v1.
signal strike_requested
signal skill_requested(slot: int)
signal support_requested(action: String)

var hp_label: Label
var title_label: Label
var enemy_name := "Grove Sentinel"
var bar: ProgressBar
var strike: Button
var status: Label
var hit_label: Label
var panel: PanelContainer
var resource_label: Label
var kit_label: Label
var skill_buttons: Array[Button] = []
var support_buttons: Dictionary = {}
var vitals_label: Label
var vitals_bar: ProgressBar
var resource_state: Dictionary = {}
var resource_received_at := 0

func _ready() -> void:
	layer = 19
	panel = PanelContainer.new()
	# Top-centre, below the status pill. The bottom-left belongs to the joystick
	# and the top-left to the player card, so the event card lives here and only
	# appears when the player is near the Sentinel.
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -120.0
	panel.offset_right = 120.0
	panel.offset_top = 34.0
	panel.offset_bottom = 34.0
	panel.grow_vertical = Control.GROW_DIRECTION_END
	if get_viewport().get_visible_rect().size.x < 620.0:
		panel.offset_left = -50.0
		panel.offset_right = 150.0
	panel.visible = false
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color(0.12, 0.16, 0.15, 0.94)
	parchment.border_color = Color(0.72, 0.58, 0.34, 0.90)
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(8)
	parchment.set_content_margin_all(9)
	panel.add_theme_stylebox_override("panel", parchment)
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	title_label = Label.new()
	title_label.text = "✦  GROVE SENTINEL  /  SHARED EVENT"
	title_label.add_theme_color_override("font_color", Color("eecf8a"))
	title_label.add_theme_font_size_override("font_size", 13)
	v.add_child(title_label)
	hp_label = Label.new()
	hp_label.text = "Waiting for the shared-world server..."
	v.add_child(hp_label)
	bar = ProgressBar.new()
	bar.max_value = 180
	bar.value = 180
	bar.show_percentage = false
	v.add_child(bar)
	resource_label = Label.new()
	resource_label.visible = false
	resource_label.add_theme_font_size_override("font_size", 12)
	v.add_child(resource_label)
	vitals_label = Label.new()
	vitals_label.visible = false
	vitals_label.add_theme_font_size_override("font_size", 12)
	v.add_child(vitals_label)
	vitals_bar = ProgressBar.new()
	vitals_bar.visible = false
	vitals_bar.show_percentage = false
	vitals_bar.custom_minimum_size = Vector2(0, 7)
	v.add_child(vitals_bar)
	kit_label = Label.new()
	kit_label.visible = false
	kit_label.add_theme_font_size_override("font_size", 11)
	v.add_child(kit_label)
	strike = Button.new()
	strike.text = "Challenge Sentinel"
	strike.disabled = true
	strike.pressed.connect(func(): strike_requested.emit())
	v.add_child(strike)
	for slot in range(6):
		var button := Button.new()
		button.visible = false
		button.add_theme_font_size_override("font_size", 11)
		button.pressed.connect(func(): skill_requested.emit(slot))
		v.add_child(button)
		skill_buttons.append(button)
	for action in ["mend", "guard", "revive", "tactic"]:
		var button := Button.new()
		button.visible = false
		button.add_theme_font_size_override("font_size", 11)
		button.tooltip_text = "Automatically targets an eligible nearby combat participant."
		button.pressed.connect(func(): support_requested.emit(action))
		v.add_child(button)
		support_buttons[action] = button
	status = Label.new()
	status.text = "Defeat rewards: 30 XP, 6 Bells, Sentinel Leaf"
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
	var ability := str(data.get("ability_name", ""))
	hit_label.text = "%s cast %s · %d damage!" % [actor, ability, damage] if str(data.get("action", "")) == "skill" else "%s struck for %d damage!" % [actor, damage]
	if bool(data.get("defeated", false)):
		hit_label.text += " " + enemy_name + " defeated!"
	bar.modulate = Color(1.0, 0.57, 0.48)
	var tween := create_tween()
	tween.tween_property(bar, "modulate", Color.WHITE, 0.55)

func show_support(data: Dictionary) -> void:
	var action := str(data.get("action", ""))
	var verb := "healed" if action == "mend" else ("shielded" if action == "guard" else "revived")
	hit_label.text = "%s %s %s (+%d)" % [str(data.get("source_name", "Ally")), verb, str(data.get("target_name", "Adventurer")), int(data.get("amount", 0))]

func apply_loadout(data: Dictionary) -> void:
	kit_label.visible = not data.is_empty()
	if kit_label.visible:
		kit_label.text = "Shared gear / +%d%% power / %d%% ward" % [int(data.get("power_percent", 0)), int(data.get("pulse_ward_percent", 0))]

func apply_resources(data: Dictionary) -> void:
	resource_state = data.duplicate()
	resource_received_at = Time.get_ticks_msec()

func apply_state(data: Dictionary, input_mode: bool, player_near: bool) -> void:
	enemy_name = str(data.get("name", "Grove Sentinel"))
	title_label.text = enemy_name.to_upper() + " / SHARED EVENT"
	var max_hp := maxi(1, int(data.get("max_hp", 180)))
	var hp := clampi(int(data.get("hp", max_hp)), 0, max_hp)
	bar.max_value = max_hp
	bar.value = hp
	var contributors := maxi(0, int(data.get("contributor_count", 0)))
	hp_label.text = "%d / %d HP   ·   %d adventurer%s fighting" % [hp, max_hp, contributors, "" if contributors == 1 else "s"]
	var cooldown_ms := 0
	var energy := 0
	var elapsed := 0
	if not resource_state.is_empty():
		elapsed = maxi(0, Time.get_ticks_msec() - resource_received_at)
		cooldown_ms = maxi(0, int(resource_state.get("global_ms", 0)) - elapsed)
		var capacity := int(resource_state.get("max_energy", 100))
		energy = mini(capacity, int(resource_state.get("energy", 0)) + floori(float(elapsed) * float(resource_state.get("regen_per_second", 0)) / 1000.0))
		resource_label.visible = true
		resource_label.text = "Shared energy: %d / %d" % [energy, capacity]
	strike.text = "Recovering %.1fs" % (float(cooldown_ms) / 1000.0) if cooldown_ms > 0 else "Challenge " + enemy_name
	var vitals: Dictionary = resource_state.get("vitals", {})
	var downed := bool(vitals.get("downed", false))
	vitals_label.visible = not vitals.is_empty()
	vitals_bar.visible = vitals_label.visible
	if vitals_label.visible:
		vitals_bar.max_value = maxi(1, int(vitals.get("max_hp", 100)))
		vitals_bar.value = int(vitals.get("hp", 100))
		var recovery := maxi(0, int(vitals.get("recovery_ms", 0)) - elapsed)
		vitals_label.text = "Downed / recovery %.1fs" % (float(recovery) / 1000.0) if downed else "Shared HP: %d / %d   Shield: %d" % [int(vitals_bar.value), int(vitals_bar.max_value), int(vitals.get("shield", 0))]
	strike.disabled = not input_mode or not player_near or hp <= 0 or cooldown_ms > 0 or downed
	for button in skill_buttons:
		button.visible = false
	var slot_ms: Array = resource_state.get("slot_ms", [])
	for entry in resource_state.get("skills", []):
		if not entry is Dictionary:
			continue
		var slot := int(entry.get("slot", -1))
		if slot < 0 or slot >= skill_buttons.size():
			continue
		var button := skill_buttons[slot]
		var cost := maxi(0, int(entry.get("cost", 0)))
		var remaining := maxi(cooldown_ms, maxi(0, int(slot_ms[slot]) - elapsed) if slot < slot_ms.size() else 0)
		button.visible = true
		button.text = "%s / %.1fs" % [str(entry.get("name", "Shared art")), float(remaining) / 1000.0] if remaining > 0 else "%s / %d energy" % [str(entry.get("name", "Shared art")), cost]
		button.disabled = strike.disabled or remaining > 0 or energy < cost
	for button in support_buttons.values():
		button.visible = false
	var support_ms: Dictionary = resource_state.get("support_ms", {})
	var actions: Array = resource_state.get("support", []).duplicate()
	if resource_state.get("tactic") is Dictionary:
		actions.append(resource_state.tactic)
	for entry in actions:
		if not entry is Dictionary:
			continue
		var action := str(entry.get("id", ""))
		if not support_buttons.has(action):
			continue
		var button: Button = support_buttons[action]
		var cost := int(entry.get("cost", 0))
		var remaining := maxi(cooldown_ms, maxi(0, maxi(int(support_ms.get(action, 0)),int(entry.get("remaining_ms",0))) - elapsed))
		button.visible = true
		if action=="tactic":
			button.tooltip_text="Requires a prior strike. Tactical effects are resolved by the server."
		button.text = "%s / %.1fs" % [str(entry.get("name", action)), float(remaining) / 1000.0] if remaining > 0 else "%s / %d energy" % [str(entry.get("name", action)), cost]
		button.disabled = strike.disabled or remaining > 0 or energy < cost
	panel.visible = input_mode and player_near and hp > 0
	if hp <= 0:
		status.text = enemy_name + " resting. The grove will awaken again."
	elif not input_mode:
		status.text = "Attack preview requires server movement test mode"
	elif not player_near:
		status.text = "Approach " + enemy_name + " to participate"
	elif downed:
		status.text = "An ally can rally you, or wait for recovery."
	elif data.get("pulse") is Dictionary:
		status.text = "Resonance incoming! Move beyond %.1f units to protect shared HP and energy." % float(data.pulse.get("radius", 2.8))
	else:
		match str(data.get("phase", "steady")):
			"stirring":
				status.text = enemy_name + " stirs — its bells begin to resonate!"
			"rumbling":
				status.text = enemy_name + " rumbles! Together, bring it down!"
			_:
				status.text = "Defeat: 48 XP, 10 Bells, Driftglass" if data.get("id", "") == "sky_warden" else "Defeat: 30 trial XP, 6 Bells, leaf + Grove Vigil"
	bar.modulate = Color("f4a76b") if str(data.get("phase", "")) == "rumbling" else Color.WHITE
