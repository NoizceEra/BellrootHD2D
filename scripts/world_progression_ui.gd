extends CanvasLayer
## Session trial rewards are deliberately separate from locally saved RPG stats.
## Only configured verified characters display server-backed persistence.
var panel: PanelContainer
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

func _ready() -> void:
	layer = 21
	panel = PanelContainer.new()
	# Top-centre and only briefly visible after a reward, so it never parks on
	# the minimap/notes (top-right), player card (top-left) or joystick.
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -140.0
	panel.offset_right = 140.0
	panel.offset_top = 34.0
	panel.offset_bottom = 34.0
	panel.grow_vertical = Control.GROW_DIRECTION_END
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.visible = false
	var parchment := StyleBoxFlat.new()
	parchment.bg_color = Color(0.12, 0.16, 0.15, 0.93)
	parchment.border_color = Color(0.72, 0.58, 0.34, 0.90)
	parchment.set_border_width_all(2)
	parchment.set_corner_radius_all(8)
	parchment.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", parchment)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	get_viewport().size_changed.connect(_resize_panel)
	_resize_panel()
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 3)
	panel.add_child(v)
	heading = Label.new()
	heading.text = "✦  SHARED GROVE TRIALS"
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("eecf8a"))
	v.add_child(heading)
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
	v.add_child(scope_label)
	event_label = Label.new()
	event_label.text = ""
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.add_theme_color_override("font_color", Color("e9bf68"))
	event_label.add_theme_font_size_override("font_size", 12)
	v.add_child(event_label)

func _resize_panel() -> void:
	# Keep the ledger centred through orientation changes. The old narrow
	# offset pushed even a 313px ledger past the right edge of the viewport.
	var width := get_viewport().get_visible_rect().size.x
	var half := minf(160.0, maxf(0.0, (width - 24.0) / 2.0))
	panel.offset_left = -half
	panel.offset_right = half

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
	if ledger_pinned:
		event_label.text = "Shared inventory / type /gear to close"
		event_label.modulate = Color.WHITE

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
	panel.visible = true
	reward_sequence += 1
	var sequence := reward_sequence
	get_tree().create_timer(8.0).timeout.connect(func():
		if not ledger_pinned and sequence == reward_sequence and panel != null and is_instance_valid(panel):
			panel.visible = false)
	event_label.modulate = Color(1, 0.9, 0.58, 1)
	reward_tween = create_tween()
	reward_tween.tween_property(event_label, "modulate:a", 0.25, 5.0)
