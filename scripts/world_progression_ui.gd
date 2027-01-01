extends CanvasLayer
## Session trial rewards are deliberately separate from locally saved RPG stats.
## Only configured verified characters display server-backed persistence.
var panel: PanelContainer
var toast_panel: PanelContainer
var toast_label: Label
var scroll: ScrollContainer
var close_button: Button
var heading: Label
var stats: Label
var xp_bar: ProgressBar
var inventory: Label
var quest: Label
var sky_inventory: Label
var journal_label: Label
var quest_bar: ProgressBar
var scope_label: Label
var loadout_label: Label
var event_label: Label
var reward_tween: Tween
var ledger_pinned := false
var reward_sequence := 0

func _card() -> PanelContainer:
	var card := PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.0
	card.anchor_bottom = 0.0
	card.grow_vertical = Control.GROW_DIRECTION_END
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.visible = false
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color(0.12, 0.16, 0.15, 0.93)
	parchment.border_color = Color(0.72, 0.58, 0.34, 0.90)
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(8)
	parchment.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel", parchment)
	add_child(card)
	return card

func _ready() -> void:
	layer = 21
	# An earned reward is a short, passive notice, never the full inventory.
	# Only an explicitly opened ledger owns GUI input.
	toast_panel = _card()
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label = Label.new()
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.add_theme_color_override("font_color", Color("e9bf68"))
	toast_label.add_theme_font_size_override("font_size", 12)
	toast_panel.add_child(toast_label)
	panel = _card()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 5)
	panel.add_child(body)
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(header)
	heading = Label.new()
	heading.text = "✦  SHARED GROVE TRIALS"
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("eecf8a"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(heading)
	close_button = Button.new()
	close_button.text = "Close"
	close_button.custom_minimum_size = Vector2(64.0, 44.0)
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(toggle_ledger)
	header.add_child(close_button)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	scroll.add_child(v)
	stats = Label.new()
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.text = "Loading shared-world rewards…"
	v.add_child(stats)
	xp_bar = ProgressBar.new()
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(0.0, 8.0)
	v.add_child(xp_bar)
	inventory = Label.new()
	inventory.text = "Sentinel Leaves: 0"
	v.add_child(inventory)
	sky_inventory = Label.new()
	sky_inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sky_inventory.add_theme_font_size_override("font_size", 12)
	v.add_child(sky_inventory)
	journal_label = Label.new()
	journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_label.add_theme_font_size_override("font_size", 11)
	v.add_child(journal_label)
	loadout_label = Label.new()
	loadout_label.add_theme_font_size_override("font_size", 12)
	loadout_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	loadout_label.visible = false
	v.add_child(loadout_label)
	quest = Label.new()
	quest.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest.text = "Grove Vigil  ·  0 / 5 Sentinel victories"
	v.add_child(quest)
	quest_bar = ProgressBar.new()
	quest_bar.max_value = 5
	quest_bar.value = 0
	quest_bar.show_percentage = false
	quest_bar.custom_minimum_size = Vector2(0, 6)
	v.add_child(quest_bar)
	scope_label = Label.new()
	scope_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scope_label.add_theme_font_size_override("font_size", 10)
	body.add_child(scope_label)
	body.move_child(scope_label, 1)
	event_label = Label.new()
	event_label.text = ""
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.add_theme_color_override("font_color", Color("e9bf68"))
	event_label.add_theme_font_size_override("font_size", 12)
	v.add_child(event_label)
	get_viewport().size_changed.connect(_resize_panel)
	_resize_panel()

func _resize_panel() -> void:
	# Center both cards across orientation changes, and bound the pinned
	# scroll viewport even when a character has a long quest/title history.
	var viewport_size := get_viewport().get_visible_rect().size
	var half := minf(160.0, maxf(0.0, (viewport_size.x - 24.0) / 2.0))
	for card in [panel, toast_panel]:
		card.offset_left = -half
		card.offset_right = half
		card.offset_top = 34.0
	panel.offset_bottom = 34.0 + minf(450.0, maxf(0.0, viewport_size.y - 46.0))
	toast_panel.offset_bottom = 34.0

func quick_control_at(at: Vector2) -> bool:
	# Touch is processed before Control GUI events. Claim the actually
	# displayed ledger bounds only; the passive toast must never claim input.
	return visible and ledger_pinned and is_instance_valid(panel) and panel.is_visible_in_tree() and panel.get_global_rect().has_point(at)

func apply_state(data: Dictionary) -> void:
	if stats == null:
		return
	var level := maxi(1, int(data.get("level", 1)))
	var xp := maxi(0, int(data.get("xp", 0)))
	var coins := maxi(0, int(data.get("coins", 0)))
	var needed := maxi(1, int(data.get("next_level_xp", 60 + level * 60)))
	stats.text = "Level %d   ·   %d / %d XP   ·   %d Bells" % [level, xp, needed, coins]
	xp_bar.max_value = needed
	xp_bar.value = xp
	var owned: Dictionary = data.get("inventory", {})
	inventory.text = "Sentinel Leaves  ✦  %d" % int(owned.get("sentinel_leaf", 0))
	var loadout: Dictionary = data.get("loadout", {})
	loadout_label.visible = not loadout.is_empty()
	if not loadout.is_empty():
		var weapon: Dictionary = loadout.get("weapon", {})
		var armour: Dictionary = loadout.get("armour", {})
		loadout_label.text = "%s / %s\nShared power +%d%% / Pulse ward %d%%" % [str(weapon.get("name", "")), str(armour.get("name", "")), int(loadout.get("power_percent", 0)), int(loadout.get("pulse_ward_percent", 0))]
		if loadout.get("explicit",false):
			loadout_label.text += "\nManage owned equipment with /inventory"
		elif loadout.get("next_unlock") != null:
			loadout_label.text += "\nNext gear unlock: %d leaves" % int(loadout.get("next_unlock"))
		else:
			loadout_label.text += "\nFull Chorus kit unlocked"
	var quests: Dictionary = data.get("quests", {})
	sky_inventory.text = "Driftglass: %d / Sky Vigil: %d of 5" % [int(owned.get("driftglass", 0)), clampi(int(quests.get("sky_warden_vigil", 0)), 0, 5)]
	var lines: Array[String] = []
	for chain in data.get("journal", []):
		var steps: Array=chain.get("steps",[])
		if steps.size()==1:
			lines.append("%s: %d/%d" % [str(chain.get("name","Quest")),int(steps[0].get("progress",0)),int(steps[0].get("goal",1))])
		else:
			lines.append(str(chain.get("name", "Quest")) + (" / Complete" if chain.get("complete", false) else ""))
			for objective in steps:
				lines.append("  %s: %d/%d" % [str(objective.get("name", "")), int(objective.get("progress", 0)), int(objective.get("goal", 1))])
	journal_label.text = "Vault Shards: %d\n%s" % [int(owned.get("vault_shard", 0)), "\n".join(lines)]
	var titles: Array=data.get("titles",[])
	if not titles.is_empty():
		journal_label.text+="\nTitles: "+", ".join(PackedStringArray(titles))
	var collection:Variant=data.get("collection",null)
	if collection is Dictionary and collection.get("ready",false)==true:
		journal_label.text+="\nCurrently owned: %d gear types / %d companions" % [collection.get("gear",[]).size(),collection.get("companions",[]).size()]
	var victories := clampi(int(quests.get("grove_vigil", 0)), 0, 5)
	quest.text = "Grove Vigil  ✦  Complete!" if victories >= 5 else "Grove Vigil  ·  %d / 5 victories" % victories
	quest_bar.value = victories
	quest.add_theme_color_override("font_color", Color("a7e5af") if victories >= 5 else Color("e2d0a6"))
	var persisted := str(data.get("scope", "")) == "verified_character"
	scope_label.text = "SERVER-SAVED  ·  Verified character" if persisted else "SESSION-ONLY  ·  Trial rewards reset on disconnect"
	scope_label.add_theme_color_override("font_color",
		Color("9de0a2") if persisted else Color("e5b17c"))

func toggle_ledger() -> void:
	ledger_pinned = not ledger_pinned
	panel.visible = ledger_pinned
	toast_panel.hide()
	if ledger_pinned:
		scroll.scroll_vertical = 0
		event_label.text = "Shared inventory / type /gear to close"
		event_label.modulate = Color.WHITE
		if reward_tween != null and reward_tween.is_running():
			reward_tween.kill()

func show_reward(data: Dictionary) -> void:
	if event_label == null:
		return
	var earned: Dictionary = data.get("earned", {})
	var source := str(data.get("source", "grove_sentinel"))
	var caption := "HARMONY BELL" if source == "chimecross_harmony_bell" else ("SKY WARDEN" if source == "sky_warden" else ("UNDERROOT VAULT" if source == "underroot_vault" else "GROVE SENTINEL"))
	if source not in ["chimecross_harmony_bell","sky_warden","underroot_vault","grove_sentinel"]:
		caption=source.replace("_"," ").to_upper()
	var leaf_text := "   ·   +%d Sentinel Leaf" % int(earned.get("sentinel_leaf", 0)) if int(earned.get("sentinel_leaf", 0)) > 0 else ""
	if int(earned.get("driftglass", 0)) > 0:
		leaf_text += " / +%d Driftglass" % int(earned.get("driftglass", 0))
	if int(earned.get("vault_shard", 0)) > 0:
		leaf_text += " / +%d Vault Shard" % int(earned.get("vault_shard", 0))
	for item in ["root_fibre","iron_bloom","peal_petal","star_silk","fog_amber"]:
		if int(earned.get(item,0))>0:
			leaf_text += " / +%d %s" % [int(earned[item]),item.replace("_"," ").capitalize()]
	event_label.text = "%s  ·  +%d XP  ·  +%d Bells%s" % [
		caption, int(earned.get("xp", 0)), int(earned.get("coins", 0)), leaf_text]
	if reward_tween != null and reward_tween.is_running():
		reward_tween.kill()
	toast_label.text = event_label.text
	toast_panel.visible = not ledger_pinned
	_resize_panel()
	reward_sequence += 1
	var sequence := reward_sequence
	get_tree().create_timer(8.0).timeout.connect(func():
		if sequence == reward_sequence and is_instance_valid(toast_panel):
			toast_panel.hide())
	event_label.modulate = Color(1, 0.9, 0.58, 1)
	toast_label.modulate = event_label.modulate
	reward_tween = create_tween().set_parallel(true)
	reward_tween.tween_property(event_label, "modulate:a", 0.25, 5.0)
	reward_tween.tween_property(toast_label, "modulate:a", 0.25, 5.0)
