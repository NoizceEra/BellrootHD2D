extends CanvasLayer

const Data := preload("res://scripts/data.gd")
const SkillPanel := preload("res://scripts/skill_panel.gd")
const Hero := preload("res://scripts/hero.gd")
const Minimap := preload("res://scripts/minimap.gd")
const Weather := preload("res://scripts/weather.gd")
const Items := preload("res://scripts/items.gd")
const Windows := preload("res://scripts/windows.gd")
const Touch := preload("res://scripts/touch.gd")
const DeathPlaque := preload("res://scripts/death_plaque.gd")
const VitalsLine := preload("res://scripts/vitals_line.gd")
const PartyRoster := preload("res://scripts/party_roster.gd")
const FieldJournalUI := preload("res://scripts/fieldjournal_ui.gd")
const PixelUI := preload("res://scripts/pixel_ui.gd")
const WorldPresence := preload("res://scripts/world_presence.gd")
const SaveProbe := preload("res://scripts/world_save_probe.gd")
const LabelCull := preload("res://scripts/label_cull.gd")
## id, label, key
const MENU := [["bag", "Inventory", "I"], ["hero", "Hero", ""], ["skills", "Skills", "K"], ["wardrobe", "Wardrobe", "V"], ["journal", "Journal", "J"], ["map", "Map", "M"], ["companions", "Chorlings", "P"], ["options", "Options", "O"]] # flip order matches nav_bar tab order
const MENU_GROUPS := [["Character", "hero", ["hero", "skills", "wardrobe"]], ["Satchel", "bag", ["bag"]], ["Journal", "journal", ["journal"]], ["World", "map", ["map"]], ["Social", "companions", ["companions", "friends", "guild", "group", "mail", "chat"]]]
const GOLD := Color("c89a3a")
const INK := Color(0.055, 0.045, 0.095, 0.92)
const PARCH_INK := Color("3a2410")
const PAPER_FRAMES := ["panel", "parchment", "bloom_hud", "bloom_belt"]
const CREAM := Color("ffeec2")
## In-world region identity expressed through the UI, not a weather override.
const REGION_ACCENTS := {
	"Chimecross": Color("dba25a"), "Cloudgrove": Color("9fc9e3"),
	"Fogwood": Color("be9bd9"), "Weeping Roots": Color("8fc7ae"),
	"Reedmarsh": Color("8ebfa4"), "Orchard Boughs": Color("b5c879"),
	"Rimeshelf": Color("b9d9df"), "Storm Crown": Color("edc77f"),
	"Bell Tower": Color("e3ae72"), "Amber Fields": Color("e4bd70"),
	"Glasswater Shore": Color("a4d3db"), "Emberdeep": Color("df997a"),
	"Starfall Heights": Color("aab7ed"), "Silent Root": Color("ac9ab9")
}

const BELLSTRIKE := preload("res://art/fonts/BellrootBellstrike.ttf")
const BRIARHAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const PROLOGUE_PATH := "res://scripts/prologue_book.gd"
var prologue_book: Control
var prologue_button: Button
var prologue_waiting := false
var prologue_mounted := false
const StoryPages := preload("res://scripts/story_pages.gd")

## Keep original main-branch title and glyph art. The actual custom Briarhand
## face is primary for body copy and falls back to the bundled serif when needed.
var body_font: Font = preload("res://art/fonts/Briarhand-Regular.ttf")
var title_font: Font = preload("res://art/fonts/Briarhand-Bold.ttf")
var briarhand := FontVariation.new()
var bellstrike := FontVariation.new()


var game: Node
var root := Control.new()
var hud_root := Control.new()
var hud_hidden := false
var portrait: TextureRect
var me_name: Label
var hp_bar: Dictionary
var mp_bar: Dictionary
var xp_bar: Dictionary
var me_status: Label
var party_frames: Array = []
var roster_panel: PanelContainer
var roster_rows: Array = []
var ready_check_btn: Button
var loot_rule_box: VBoxContainer
var loot_rule_label: Label
var loot_rule_btns: Array = []
var loot_next_btn: Button
var roster_banner_label: Label
var banner_btn_row: HBoxContainer
var banner_clear_btn: Button
var quest_title: Label
var quest_text: Label
var zone_label: Label
var minimap: Control
var bigmap: Control
var map_legend: PanelContainer
var map_filters: GridContainer
var log_label: Label
var lines: Array = []
# When the shared-world chat dock is attached, system/combat log lines
# render inside it (one bottom-left log, classic MMORPG style) instead
# of this label overlapping the dock. Solo/offline the sink is invalid
# and log_label remains the only log surface (owner queue #2, wave 28).
var system_sink: Callable
var target_panel: PanelContainer
var target_name: Label
var target_info: Label
var target_of: Label
var target_bar: Dictionary
var slots: Array = []
var hotbar: HBoxContainer
var dodge_label: Label
var tooltip: PanelContainer
var tooltip_label: Label
var prompt: Label
var prompt_panel: PanelContainer
var toast_label: Label
var toast_panel: PanelContainer
var banner_box: VBoxContainer
var banner_title: Label
var banner_sub: Label
var death_plaque := false
var help_keys: Label
var help_pad: Label
var help_panel: PanelContainer
var solo_help_scroll: ScrollContainer
var solo_help_close: Button
var realm_help_scroll: ScrollContainer
var realm_help_actions: HBoxContainer
var realm_pause_scroll: ScrollContainer
var realm_pause_body: VBoxContainer
var realm_options_panel: VBoxContainer
var realm_options_button: Button
var skill_panel: PanelContainer
var windows: PanelContainer
var touch: Control
var left_box: VBoxContainer
var right_box: VBoxContainer
var dock: PanelContainer
var corner_box: VBoxContainer
var select_cards: Array = []
var nav_current := ""
var objective_panel: PanelContainer
var location_panel: PanelContainer
var hud_combat_poll := 0.0
var hud_combat := false
var map_refresh_time := 0.0
var map_close: Button
var map_nav: VBoxContainer
var atlas_note: Label
var dialog_continue: Button
var dialog_portrait:TextureRect
var dialog_scroll:ScrollContainer
var readable_font:Font=preload("res://art/fonts/_base_regular.ttf")
var access_readable:=false
var access_motion:=false
var panel_fades:Dictionary={}
var dimmer: ColorRect
var turn_card: ColorRect
var coin_label: Label
var level_label: Label
var quick_slots: Array = []
var dock_chrome_back: Control
var dock_chrome_front: Control
const OVERLAY_Z := 2 ## above the hotbar text, which is at 1
var corner_chrome: Control
var corner_buttons: Array = []
var dock_separator: VSeparator

## QA 2026-12-22: dock/corner chrome batch. Canvas primitives do
## not batch in Compatibility (#760): 9 slot frames + 9 keycap
## chips + 7 corner button frames were ~25 separate canvas runs
## and village Lite sat at 199/200. One custom-drawn Control per
## painter layer queues that flat/textured chrome as triangle
## arrays (minimap pattern); nodes stay for input/focus/tooltip/
## icons/text with their styleboxes emptied.
class Chrome:
	extends Control
	var hud: Node
	var kind := ""
	func _draw() -> void:
		hud._draw_chrome(self, kind)
var points_label: Label
var weather_title: Label
var weather_tip: Label
var bag_label: Label
var dialog_panel: PanelContainer
var dialog_name: Label
var dialog_label: Label
var title_screen: Control
var title_sound_button: Button
var pre_mute_volume := 0.7
var title_center: CenterContainer
var calling_scroll: ScrollContainer
var select_panel: Control
var replace_save_panel: Control
var replace_save_back: Button
var pending_calling := ""
var name_entry: LineEdit
var name_hint: Label
var pause_menu: Control
var rename_row: VBoxContainer
var rename_entry: LineEdit
var rename_hint: Label
var unstuck_hint: Label
var vignette: ColorRect
var continue_button: Button
var hurt := 0.0
var toast_time := 0.0
var banner_time := 0.0
var zone := ""
const SkillArt := preload("res://scripts/skill_art.gd")
var ui_skin := "classic"
var _skin_textures: Dictionary = {}

func _art(name: String, family := "frame") -> Texture2D:
	var key := ui_skin + "|" + family + "|" + name
	if not _skin_textures.has(key):
		var suffix := name if family == "frame" else "%s_%s" % [family, name]
		var fresh := "res://art/storybook/%s.png" % suffix
		var fallback := "panel" if name in ["bloom_hud", "bloom_belt"] else name
		var old := "res://art/%s/%s.png" % ["icons" if family == "icon" else "ui", fallback]
		var selected := fresh if (name.begins_with("skill_") or ui_skin == "storybook") and ResourceLoader.exists(fresh, "Texture2D") else old

		_skin_textures[key] = load(selected) if ResourceLoader.exists(selected, "Texture2D") else null
	return _skin_textures[key]


func _set_art(t: TextureRect, name: String, family := "icon") -> void:
	t.set_meta("ui_art", [name, family])
	t.texture = _art(name, family)

func _light_ink(c: Color) -> Color:
	if c.v < 0.42:
		return c
	if c.s < 0.18:
		return Color("304538")
	return Color.from_hsv(c.h, clampf(c.s, 0.24, 0.72), 0.35, c.a)

func _light_surface(control: Node) -> bool:
	var p := control.get_parent()
	while p != null and p != root:
		if p is PanelContainer or p is Panel:
			var box: StyleBox = p.get_theme_stylebox("panel")
			if box != null and box.has_meta("ui_frame"):
				return true
		p = p.get_parent()
	return false

func _apply_label_ink(l: Label) -> void:
	var c: Color = l.get_meta("ui_ink", Color.WHITE)
	var plain: bool = l.get_meta("ui_plain_ink", false)
	var light := ui_skin == "storybook" and _light_surface(l)
	l.add_theme_color_override("font_color", _light_ink(c) if light and not plain else c)
	l.add_theme_constant_override("outline_size", 0 if plain or light else 4)

func _label_ink(l: Label, c: Color) -> void:
	# Re-applying an override fires theme_changed and reshapes text, so skip when nothing moved.
	var state := [c, ui_skin, l.is_inside_tree()]
	if l.has_meta("ui_ink_state") and l.get_meta("ui_ink_state") == state:
		return
	l.set_meta("ui_ink_state", state)
	l.set_meta("ui_ink", c)
	_apply_label_ink(l)

func _button_skin(b: Button) -> void:
	var light := ui_skin == "storybook"
	b.add_theme_color_override("font_color", Color("38291e") if light else CREAM)
	b.add_theme_color_override("font_hover_color", Color("1f392d") if light else Color("fff4d4"))
	b.add_theme_color_override("font_focus_color", Color("193628") if light else Color("fff6c8"))
	b.add_theme_color_override("font_outline_color", Color("f8edcb") if light else Color("2f1a0d"))
	b.add_theme_constant_override("outline_size", 0 if light else 2)
	if light:
		b.add_theme_color_override("font_pressed_color", Color("254133"))
		b.add_theme_color_override("font_disabled_color", Color("5c4c34"))
	else:
		b.remove_theme_color_override("font_pressed_color")
		b.remove_theme_color_override("font_disabled_color")
	# CheckButton's stock transparent style also has a hover-pressed state.
	# Give every toggle state readable ink on both skins without changing its icons.
	if b is CheckButton:
		b.add_theme_color_override("font_pressed_color", Color("254133") if light else CREAM)
		b.add_theme_color_override("font_hover_pressed_color", Color("1f392d") if light else Color("fff4d4"))
		b.add_theme_color_override("font_disabled_color", Color("5c4c34") if light else Color("c9b99a"))
		var focus_ring := PixelUI.focus()
		if light:
			focus_ring.border_color = Color("465a40")
		b.add_theme_stylebox_override("focus", focus_ring)
	if b.has_meta("ui_selected_ribbon"):
		b.add_theme_color_override("font_color", Color("fff4dc"))
	if b.has_meta("ui_nav_flat"):
		var selected: bool = b.get_meta("ui_nav_flat")
		if light:
			b.add_theme_stylebox_override("normal", _nav_style(Color("536c4c") if selected else Color("e3d3ae"), Color("536c4c") if selected else Color("b9a47e")))
			b.add_theme_stylebox_override("hover", _nav_style(Color("627b58") if selected else Color("f3e7ca"), Color("9c8154")))
			b.add_theme_stylebox_override("pressed", _nav_style(Color("40583c") if selected else Color("c8b68f"), Color("9c8154")))
			if selected:
				for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
					b.add_theme_color_override(state, Color("fff4dc"))
		else:
			for state in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(state, _frame("button" if state == "normal" else "button_"+state, 8))
	if b.has_meta("ui_menu_icon"):
		b.icon = _art(str(b.get_meta("ui_menu_icon")), "nav") if light else null

func _nav_style(fill:Color, edge:Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(6)
	return style

func _skin_tree(n: Node) -> void:
	if n is Control:
		var states: Array[String] = []
		if n is PanelContainer or n is Panel:
			states = ["panel"]
		elif n is Button:
			states = ["normal", "hover", "pressed", "disabled"]
		elif n is ProgressBar:
			states = ["background", "fill"]
		for state in states:
			if n.has_theme_stylebox_override(state):
				var box := n.get_theme_stylebox(state) as StyleBoxTexture
				if box != null and box.has_meta("ui_frame"):
					var frame: String = str(box.get_meta("ui_frame"))
					box.texture = _art(frame)
					if frame in PAPER_FRAMES:
						box.set_texture_margin_all(32 if ui_skin == "storybook" else 22)
		if n is Label and n.has_meta("briarhand_title"):
			_apply_display_font(n)
		if n is Label and n.has_meta("ui_ink"):
			_apply_label_ink(n)
		if n is Button and n.has_meta("ui_button"):
			_button_skin(n)
		if n is TextureRect and n.has_meta("ui_art"):
			var art: Array = n.get_meta("ui_art")
			n.texture = _art(art[0], art[1])
		if n is TextureRect and n.has_meta("ui_skill_light"):
			n.modulate = Color.WHITE if (ui_skin == "storybook" or str(n.get_meta("ui_art")[0]).begins_with("skill_")) and ResourceLoader.exists("res://art/storybook/icon_%s.png" % str(n.get_meta("ui_art")[0]), "Texture2D") else n.get_meta("ui_skill_light")
		if n is ColorRect and n.has_meta("ui_rule"):
			n.color = Color("a4b48d") if ui_skin == "storybook" else n.get_meta("ui_rule")
		if n is TextureRect and n.has_meta("ui_sprig"):
			n.visible = ui_skin == "storybook"
		if n is ColorRect and n.has_meta("ui_diamond"):
			n.visible = ui_skin != "storybook"
	for child in n.get_children():
		_skin_tree(child)

func apply_accessibility()->void:
	access_readable=bool(game.options.get("readable_text",false))
	access_motion=bool(game.options.get("reduced_motion",false))
	_access_tree(root)
	if access_motion:
		for id in panel_fades:
			var tween:Tween=panel_fades[id]
			if tween!=null:tween.kill()
		panel_fades.clear()
		for panel in [windows,skill_panel,dialog_panel,map_legend,bigmap]:
			if is_instance_valid(panel):panel.modulate.a=1.0
	if is_instance_valid(touch):touch.queue_redraw()

func _access_tree(node:Node)->void:
	if node is Control and node.has_meta("readable_body"):
		node.add_theme_font_override("font",readable_font if access_readable else body_font)
	for child in node.get_children():_access_tree(child)

func _watch_panel(panel:Control)->void:
	panel.visibility_changed.connect(func():
		var id:=panel.get_instance_id()
		if panel_fades.has(id):
			panel_fades[id].kill()
			panel_fades.erase(id)
		panel.modulate.a=1.0
		if not panel.visible or access_motion:return
		panel.modulate.a=.76
		var tween:=panel.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(panel,"modulate:a",1.0,.13)
		panel_fades[id]=tween
	)

func apply_ui_skin(value: String) -> void:
	value = "storybook" if value == "storybook" else "classic"
	if value == ui_skin:
		return
	ui_skin = value
	_skin_tree(root)


static func _serif(weight: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Book Antiqua", "Palatino Linotype", "Constantia", "Georgia", "serif"])
	f.font_weight = weight
	return f

## An ornate nine-patch frame from art/ui.
func _frame(name: String, margin := 12.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.set_meta("ui_frame", name)
	s.texture = _art(name)
	var journal_frame := name in PAPER_FRAMES
	s.set_texture_margin_all((32 if ui_skin == "storybook" else 22) if journal_frame else 20)
	s.set_content_margin_all(margin)
	return s

## A label in the display face.
func _heading(parent: Node, text: String, size: int, color := CREAM) -> Label:
	var l := _label(parent, text, size, color)
	l.remove_meta("readable_body")
	if size >= 24:
		l.set_meta("briarhand_title", true)
		_apply_display_font(l)
	else:
		l.add_theme_font_override("font", title_font)
	return l

func _apply_display_font(label: Label) -> void:
	label.add_theme_font_override("font", briarhand if ui_skin == "storybook" else title_font)

## Dark ink for labels that sit on parchment.
func _ink(l: Label, color := PARCH_INK) -> Label:
	l.set_meta("ui_plain_ink", true)
	_label_ink(l, color)
	return l

func _style(c: Color, border := Color(0, 0, 0, 0), margin := 8.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = border
	s.set_border_width_all(2 if border.a > 0 else 0)
	s.set_corner_radius_all(5)
	s.set_content_margin_all(margin)
	if border.a > 0:
		s.shadow_color = Color(0, 0, 0, 0.45)
		s.shadow_size = 5
	return s

func _panel(margin := 10.0, frame := "panel") -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _frame(frame, maxf(margin, 11.0)))
	return p

func _label(parent: Node, text := "", size := 15, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.set_meta("readable_body",true)
	l.add_theme_font_override("font",readable_font if access_readable else body_font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(l)
	_label_ink(l, color)
	return l

## A glossy bar with a number written on it. `tone` names an art/ui/bar_*.png fill.
func _bar(parent: Node, tone: String, w: float, h: float, text_size := 12) -> Dictionary:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(w, h)
	var back := StyleBoxTexture.new()
	back.set_meta("ui_frame", "bar_back")
	back.texture = _art("bar_back")
	back.set_texture_margin_all(3)
	var fill := StyleBoxTexture.new()
	fill.set_meta("ui_frame", "bar_" + tone)
	fill.texture = _art("bar_" + tone)
	fill.set_texture_margin_all(2)
	b.add_theme_stylebox_override("background", back)
	b.add_theme_stylebox_override("fill", fill)
	b.add_theme_font_size_override("font_size", 1)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(b)
	var l := _label(b, "", text_size)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return {"bar": b, "text": l}

## An icon from art/icons.
func picture(name: String, px: float) -> TextureRect:
	var t := _face(px, px)
	_set_art(t, name)
	t.size = Vector2(px, px)
	return t

## A gold rule with a diamond in the middle.
func divider(parent: Node) -> void:
	var r := HBoxContainer.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		if i == 1:
			var holder := Control.new()      # a drawn diamond; browser fonts lack the glyph
			holder.custom_minimum_size = Vector2(21, 14)
			holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var gem := ColorRect.new()
			gem.color = Color("e8b84a")
			gem.size = Vector2(7, 7)
			gem.position = Vector2(10, 2)
			gem.rotation = PI / 4.0
			gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gem.set_meta("ui_diamond", true)
			gem.visible = ui_skin != "storybook"
			holder.add_child(gem)
			var sprig := _face(20, 14)
			sprig.texture = preload("res://art/storybook/bloom_sprig.png")
			sprig.size = Vector2(20, 14)
			sprig.set_meta("ui_sprig", true)
			sprig.visible = ui_skin == "storybook"
			holder.add_child(sprig)
			r.add_child(holder)
			continue
		var line := ColorRect.new()
		line.set_meta("ui_rule", Color("a97c30"))
		line.color = Color("a4b48d") if ui_skin == "storybook" else Color("a97c30")
		line.custom_minimum_size = Vector2(20, 2)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.add_child(line)
	parent.add_child(r)

## A texture laid over its parent, ignoring the mouse.
func _overlay(parent: Node, name: String, rect: Rect2) -> TextureRect:
	var t := TextureRect.new()
	_set_art(t, name, "frame")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = rect.position
	t.size = rect.size
	parent.add_child(t)
	return t

func _set_bar(d: Dictionary, value: float, maximum: float, text := "") -> void:
	d.bar.max_value = maximum
	d.bar.value = value
	d.text.text = text

## Anchors a control to a screen point (0..1) and grows it inward.
func _pin(c: Control, ax: float, ay: float, offset: Vector2) -> void:
	hud_root.add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.grow_horizontal = Control.GROW_DIRECTION_END if ax == 0.0 else (Control.GROW_DIRECTION_BEGIN if ax == 1.0 else Control.GROW_DIRECTION_BOTH)
	c.grow_vertical = Control.GROW_DIRECTION_END if ay == 0.0 else (Control.GROW_DIRECTION_BEGIN if ay == 1.0 else Control.GROW_DIRECTION_BOTH)
	c.offset_left = offset.x
	c.offset_right = offset.x
	c.offset_top = offset.y
	c.offset_bottom = offset.y

func _button(parent: Node, text: String, action: Callable, w := 260.0) -> Button:
	var b := Button.new()
	b.text = text
	b.set_meta("readable_body",true)
	b.add_theme_font_override("font",readable_font if access_readable else body_font)
	b.custom_minimum_size = Vector2(w, 46)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", _frame("button", 8))
	b.add_theme_stylebox_override("hover", _frame("button_hover", 8))
	b.add_theme_stylebox_override("pressed", _frame("button_pressed", 8))
	b.add_theme_stylebox_override("disabled", _frame("button_off", 8))
	b.add_theme_stylebox_override("focus", PixelUI.focus())
	b.set_meta("ui_button", true)
	_button_skin(b)
	b.pressed.connect(func():
		game.sfx.play("ui")
		action.call())
	if parent != null:
		parent.add_child(b)
	return b

func build() -> void:
	briarhand.base_font = BRIARHAND
	briarhand.fallbacks = [ThemeDB.fallback_font]
	bellstrike.base_font = BELLSTRIKE
	bellstrike.fallbacks = [ThemeDB.fallback_font]
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Glyph fallback keeps symbols, non-English labels and accessibility text legible.
	body_font.fallbacks = [ThemeDB.fallback_font]
	title_font.fallbacks = [body_font, ThemeDB.fallback_font]
	var theme := Theme.new()
	theme.default_font = body_font
	root.theme = theme
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Screens and books added here must cover the hotbar's raised key, count and timer text.
	root.child_entered_tree.connect(func(n: Node):
		if n is CanvasItem and n != hud_root and n != vignette: n.z_index = OVERLAY_Z)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette = ColorRect.new()
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; uniform float strength = 0.0; void fragment(){ float d = distance(UV, vec2(0.5)); COLOR = vec4(0.8, 0.02, 0.02, smoothstep(0.3, 0.75, d) * strength); }"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	vignette.material = mat
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vignette)
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.visible = false
	root.add_child(hud_root)
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_frames()
	_build_right()
	_build_bottom()
	_build_overlays()
	_build_title()
	touch = Touch.new()
	touch.hud = self
	touch.game = game
	root.add_child(touch)
	root.move_child(touch, hud_root.get_index() + 1)
	# phone browsers cannot be locked to landscape, so ask
	turn_card = ColorRect.new()
	turn_card.color = Color(0.05, 0.03, 0.1, 0.96)
	root.add_child(turn_card)
	turn_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ask := _heading(turn_card, "Rotate to landscape", 27, Color("ffe08a"))
	ask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ask.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	turn_card.visible = false
	rebuild_hotbar()
	hud_root.visible = false
	# Orientation/window changes also update the logical mobile UI canvas.
	get_viewport().size_changed.connect(func(): apply_layout.call_deferred())

func _face(w: float, h: float) -> TextureRect:
	var t := TextureRect.new()
	t.custom_minimum_size = Vector2(w, h)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _build_frames() -> void:
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	var me := _panel(14, "bloom_hud")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	me.add_child(row)
	var medal := Control.new()
	medal.custom_minimum_size = Vector2(78, 78)
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(medal)
	_overlay(medal, "disc", Rect2(0, 0, 78, 78))
	portrait = _face(58, 64)
	portrait.position = Vector2(10, 7)
	portrait.size = Vector2(58, 64)
	medal.add_child(portrait)
	_overlay(medal, "ring_face", Rect2(0, 0, 78, 78))
	level_label = _heading(medal, "1", 17, Color("ffe08a"))
	level_label.position = Vector2(56, 54)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	row.add_child(v)
	FieldJournalUI.plaque(v, "BELLKEEPER", title_font, FieldJournalUI.MOSS)
	me_name = _heading(v, "", 19)
	hp_bar = _bar(v, "red", 230, 21, 13)
	mp_bar = _bar(v, "blue", 230, 18, 12)
	me_status = _label(v, "", 12, Color("ffd84a"))
	left.add_child(me)
	for i in Data.PARTY_SIZE:
		var p := _panel(9)
		p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		p.add_child(h)
		var face := _face(32, 36)
		h.add_child(face)
		var pv := VBoxContainer.new()
		pv.add_theme_constant_override("separation", 1)
		h.add_child(pv)
		var n := _label(pv, "", 13)
		party_frames.append({"panel": p, "face": face, "name": n, "hp": _bar(pv, "green", 160, 14, 10)})
		left.add_child(p)
	# MP party roster (Wave 52): who is in my party, who leads, who is
	# away — presence only, the server never sends ally HP. Hidden solo.
	roster_panel = _panel(9)
	roster_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 1)
	roster_panel.add_child(rv)
	_label(rv, "Party", 12, GOLD)
	# Wave 92: the leader's pinned banner goal stays readable here;
	# it syncs silently to joiners and used to scroll away in chat.
	roster_banner_label = _label(rv, "", 12, CREAM)
	roster_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	roster_banner_label.custom_minimum_size = Vector2(206, 0)
	roster_banner_label.visible = false
	# Wave 73: rows are buttons — click/tap a member for the same
	# menu as clicking their frog (whisper, inspect, follow...).
	for i in 7:
		var row_btn := Button.new()
		row_btn.flat = true
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row_btn.focus_mode = Control.FOCUS_NONE
		row_btn.custom_minimum_size = Vector2(0, 26)
		row_btn.add_theme_font_size_override("font_size", 13)
		row_btn.set_meta("member_id", "")
		row_btn.set_meta("member_name", "")
		row_btn.pressed.connect(_on_roster_row_pressed.bind(row_btn))
		rv.add_child(row_btn)
		roster_rows.append(row_btn)
	# Wave 86: starting a ready check was leader slash-only
	# (/readycheck) even though answering got buttons in Wave 83.
	# Shown only to the leader (refreshed with the roster rows).
	ready_check_btn = Button.new()
	ready_check_btn.text = "Ready Check"
	ready_check_btn.tooltip_text = "Ask the party if everyone is ready (same as /readycheck)"
	ready_check_btn.focus_mode = Control.FOCUS_NONE
	ready_check_btn.custom_minimum_size = Vector2(0, 36)
	ready_check_btn.add_theme_font_size_override("font_size", 13)
	ready_check_btn.visible = false
	ready_check_btn.pressed.connect(_on_ready_check_pressed)
	rv.add_child(ready_check_btn)
	# Wave 88: setting the loot sharing rule was leader slash-only
	# (/loot free|round|needgreed, /loot next) even though rolling
	# got buttons in Wave 75. Leader controls live in this panel
	# beside Ready Check; shown only to the leader (refreshed with
	# the roster rows), current rule labelled and its button off.
	loot_rule_box = VBoxContainer.new()
	loot_rule_box.add_theme_constant_override("separation", 1)
	loot_rule_label = _label(loot_rule_box, "Loot sharing: Free-for-all", 12, GOLD)
	var loot_row := HBoxContainer.new()
	loot_row.add_theme_constant_override("separation", 2)
	loot_rule_box.add_child(loot_row)
	for entry in [["Free", "free"], ["Round", "round"], ["Need-Greed", "needgreed"]]:
		var loot_btn := Button.new()
		loot_btn.text = entry[0]
		loot_btn.tooltip_text = "Set party loot sharing (same as /loot %s)" % entry[1]
		loot_btn.focus_mode = Control.FOCUS_NONE
		loot_btn.custom_minimum_size = Vector2(0, 34)
		loot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		loot_btn.add_theme_font_size_override("font_size", 12)
		loot_btn.set_meta("loot_choice", entry[1])
		loot_btn.pressed.connect(_on_loot_rule_pressed.bind(entry[1]))
		loot_row.add_child(loot_btn)
		loot_rule_btns.append(loot_btn)
	loot_next_btn = Button.new()
	loot_next_btn.text = "Next Pick"
	loot_next_btn.tooltip_text = "Pass the round-robin pick (same as /loot next)"
	loot_next_btn.focus_mode = Control.FOCUS_NONE
	loot_next_btn.custom_minimum_size = Vector2(0, 34)
	loot_next_btn.add_theme_font_size_override("font_size", 12)
	loot_next_btn.pressed.connect(_on_loot_rule_pressed.bind("next"))
	loot_rule_box.add_child(loot_next_btn)
	loot_rule_box.visible = false
	rv.add_child(loot_rule_box)
	# Wave 92: pinning/clearing the banner was leader slash-only
	# (/banner goal, /banner clear). Set opens chat prefilled so the
	# leader just types the goal; Clear takes it down in one tap.
	banner_btn_row = HBoxContainer.new()
	banner_btn_row.add_theme_constant_override("separation", 2)
	var banner_set_btn := Button.new()
	banner_set_btn.text = "Set Banner"
	banner_set_btn.tooltip_text = "Pin the party goal under the party list (same as /banner goal)"
	banner_set_btn.focus_mode = Control.FOCUS_NONE
	banner_set_btn.custom_minimum_size = Vector2(0, 34)
	banner_set_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_set_btn.add_theme_font_size_override("font_size", 12)
	banner_set_btn.pressed.connect(_on_banner_set_pressed)
	banner_btn_row.add_child(banner_set_btn)
	banner_clear_btn = Button.new()
	banner_clear_btn.text = "Clear Banner"
	banner_clear_btn.tooltip_text = "Take the pinned party goal down (same as /banner clear)"
	banner_clear_btn.focus_mode = Control.FOCUS_NONE
	banner_clear_btn.custom_minimum_size = Vector2(0, 34)
	banner_clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_clear_btn.add_theme_font_size_override("font_size", 12)
	banner_clear_btn.pressed.connect(_on_banner_clear_pressed)
	banner_btn_row.add_child(banner_clear_btn)
	banner_btn_row.visible = false
	rv.add_child(banner_btn_row)
	# Wave 85: leaving was slash-only (/leave), so a touch player
	# could not leave a party without typing. The button rides the
	# roster panel, so it shows exactly while the party list does.
	var leave_btn := Button.new()
	leave_btn.text = "Leave Party"
	leave_btn.tooltip_text = "Leave the party (same as /leave)"
	leave_btn.focus_mode = Control.FOCUS_NONE
	leave_btn.custom_minimum_size = Vector2(0, 36)
	leave_btn.add_theme_font_size_override("font_size", 13)
	leave_btn.pressed.connect(_on_leave_party_pressed)
	rv.add_child(leave_btn)
	roster_panel.visible = false
	left.add_child(roster_panel)
	_pin(left, 0.0, 0.0, Vector2(10, 8))
	left_box = left
	target_panel = _panel(12, "bloom_hud")
	var tv := VBoxContainer.new()
	target_panel.add_child(tv)
	target_name = _heading(tv, "", 19)
	target_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_bar = _bar(tv, "enemy", 340, 20)
	target_info = _label(tv, "", 13)
	target_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_of = _label(tv, "", 13)
	target_of.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pin(target_panel, 0.5, 0.0, Vector2(0, 8))

## Wave 73: roster row click/tap opens the player menu for that exact
## member (id-addressed, duplicate names safe) beside the roster.
## Wave 86: Ready Check tap starts the same check as /readycheck;
## members answer with the Wave 83 Ready / Not Ready bar.
func _on_ready_check_pressed() -> void:
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("start_ready_check"):
		presence.start_ready_check()

## Wave 88: loot rule tap takes the exact /loot slash path in the
## world layer; the server re-checks leadership and announces the
## new rule to the party.
func _on_loot_rule_pressed(choice: String) -> void:
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("set_loot_rule"):
		presence.set_loot_rule(choice)

## Wave 92: Set Banner opens chat prefilled "/banner <current>" so
## the leader types the goal and sends; Clear Banner takes the
## exact /banner clear slash path. Server re-checks leadership.
func _on_banner_set_pressed() -> void:
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("open_banner_entry"):
		presence.open_banner_entry()

func _on_banner_clear_pressed() -> void:
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("clear_banner"):
		presence.clear_banner()

## Wave 85: Leave Party tap sends the same packet as /leave; the
## server's party_left notice confirms and the roster panel hides.
func _on_leave_party_pressed() -> void:
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("leave_party"):
		presence.leave_party()

# Roster rows sit on parchment in storybook mode. Their live tone must
# not overwrite the dark button ink with pale cream each frame.
static func roster_row_ink(tone: String, storybook: bool) -> Color:
	if storybook:
		return Color("684517") if tone == "leader" else (Color("584e41") if tone == "away" else Color("38291e"))
	return GOLD if tone == "leader" else (Color("8a8a8a") if tone == "away" else CREAM)

func _apply_roster_row_ink(row_btn: Button, tone: String) -> void:
	var light := ui_skin == "storybook"
	var ink := roster_row_ink(tone, light)
	var hover_ink := Color("1f392d") if light else Color("fff4d4")
	for state in ["font_color", "font_pressed_color", "font_disabled_color", "font_focus_color", "font_hover_color"]:
		var color := hover_ink if state == "font_hover_color" else ink
		if row_btn.get_theme_color(state) != color:
			row_btn.add_theme_color_override(state, color)

func _on_roster_row_pressed(row_btn: Button) -> void:
	var member_id := str(row_btn.get_meta("member_id", ""))
	var member_name := str(row_btn.get_meta("member_name", ""))
	if member_id == "" or member_name == "":
		return
	var presence: Variant = game.get("shared_presence")
	if is_instance_valid(presence) and presence.has_method("open_roster_menu"):
		presence.open_roster_menu(member_id, member_name, row_btn.global_position + Vector2(row_btn.size.x + 8.0, 0.0))

func _build_right() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	# round minimap in a gold ring
	var dial := Control.new()
	dial.custom_minimum_size = Vector2(190, 190)
	dial.size_flags_horizontal = Control.SIZE_SHRINK_END
	var lens := Panel.new()
	var round_box := StyleBoxFlat.new()
	round_box.bg_color = Color.BLACK
	round_box.set_corner_radius_all(90)
	round_box.corner_detail = 24
	lens.add_theme_stylebox_override("panel", round_box)
	lens.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	lens.position = Vector2(8, 8)
	lens.size = Vector2(174, 174)
	dial.add_child(lens)
	minimap = Minimap.new()
	minimap.game = game
	minimap.size = Vector2(174, 174)
	# Wave 81: start at the saved zoom step (apply_options re-syncs on load).
	minimap.span = Minimap.clamp_span(float(game.options.get("minimap_span", 36.0)))
	lens.add_child(minimap)
	_overlay(dial, "ring_map", Rect2(0, 0, 190, 190))
	# Click/tap the minimap for the world map, like every MMORPG player tries.
	var open_map := func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if bigmap.visible:
				_show_map(false)
			else:
				open_menu("map")
	for part in [dial, minimap]:
		part.mouse_filter = Control.MOUSE_FILTER_STOP
		part.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		part.tooltip_text = "World map (M) - wheel or [ ] zooms the minimap"
		part.gui_input.connect(open_map)
	# Wave 81: +/− zoom buttons on the dial corners, so touch players
	# can zoom the minimap too. Children of dial (lens clips its own),
	# FOCUS_NONE so a tap never steals keyboard focus or opens the map.
	for zoom_btn in [["-", -1, Vector2(2, 154)], ["+", 1, Vector2(154, 154)]]:
		var zb := Button.new()
		zb.text = zoom_btn[0]
		zb.position = zoom_btn[2]
		zb.custom_minimum_size = Vector2(34, 34)
		zb.size = Vector2(34, 34)
		zb.focus_mode = Control.FOCUS_NONE
		zb.tooltip_text = "Zoom minimap in" if zoom_btn[1] > 0 else "Zoom minimap out"
		zb.add_theme_font_override("font", body_font)
		zb.add_theme_font_size_override("font_size", 20)
		zb.add_theme_stylebox_override("normal", _frame("button", 8))
		zb.add_theme_stylebox_override("hover", _frame("button_hover", 8))
		zb.add_theme_stylebox_override("pressed", _frame("button_pressed", 8))
		var zoom_dir: int = zoom_btn[1]
		zb.pressed.connect(func():
			game.sfx.play("ui")
			game.zoom_minimap(zoom_dir))
		dial.add_child(zb)
	v.add_child(dial)
	var plaque := _panel(10, "bloom_hud")
	plaque.size_flags_horizontal = Control.SIZE_SHRINK_END
	plaque.custom_minimum_size = Vector2(230, 0)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	plaque.add_child(pv)
	FieldJournalUI.plaque(pv, "WAYFINDER", title_font, FieldJournalUI.TEAL)
	zone_label = _heading(pv, "Chimecross", 17, Color("ffe08a"))
	zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weather_title = _label(pv, "", 13)
	weather_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weather_tip = _label(pv, "", 11, Color("d8d4ea"))
	weather_tip.custom_minimum_size = Vector2(206, 0)
	weather_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weather_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(plaque)
	location_panel = plaque
	var q := _panel(16, "parchment")
	q.size_flags_horizontal = Control.SIZE_SHRINK_END
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 2)
	q.add_child(qv)
	FieldJournalUI.plaque(qv, "FIELD NOTES", title_font, FieldJournalUI.MOSS)
	quest_title = _ink(_heading(qv, "", 17), Color("7a2a14"))
	quest_text = _ink(_label(qv, "", 14))
	quest_text.custom_minimum_size = Vector2(206, 0)
	quest_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_label = _ink(_label(qv, "", 12), Color("2a5a2a"))
	bag_label.custom_minimum_size = Vector2(206, 0)
	bag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Click/tap the quest tracker for the journal page behind it.
	q.mouse_filter = Control.MOUSE_FILTER_STOP
	q.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	q.tooltip_text = "Journal (J)"
	q.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if not (windows.visible and windows.mode == "journal"):
				open_menu("journal"))
	v.add_child(q)
	objective_panel = q
	_pin(v, 1.0, 0.0, Vector2(-10, 8))
	right_box = v

## A square action slot: icon, cooldown shade, key cap and a small number.
func _action_slot(key: String, px: float) -> Dictionary:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.size_flags_vertical = Control.SIZE_SHRINK_END
	p.focus_mode = Control.FOCUS_ALL
	p.add_theme_stylebox_override("panel", StyleBoxEmpty.new()) # frame batched in dock chrome
	var ring := Panel.new()
	ring.name = "PixelRing"
	ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.add_theme_stylebox_override("panel", PixelUI.ring())
	ring.visible = false
	p.add_child(ring)
	p.mouse_entered.connect(func(): ring.visible = true)
	p.mouse_exited.connect(func(): ring.visible = p.has_focus())
	p.focus_entered.connect(func(): ring.visible = true)
	p.focus_exited.connect(func(): ring.visible = false)
	var ic := _face(px - 18, px - 18)
	ic.position = Vector2(9, 8)
	ic.size = Vector2(px - 18, px - 18)
	p.add_child(ic)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0, 0.06, 0.74)
	shade.position = Vector2(4, 4)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(shade)
	var chip := PanelContainer.new()
	chip.name = "KeyCap"
	var chip_box := StyleBoxEmpty.new()
	chip_box.set_content_margin_all(2.0) # PixelUI.keycap() margin
	chip.add_theme_stylebox_override("panel", chip_box) # chip batched in dock chrome
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.position = Vector2(4, 3)
	p.add_child(chip)
	var cap := _heading(chip, key, 14, Color("ffe08a"))
	cap.z_index = 1 # above the batched keycap fill
	var number := _label(p, "", 13, Color("cfe0ff"))
	number.z_index = 1
	number.position = Vector2(px - 28, px - 22)
	var cool := _label(p, "", 22)
	cool.z_index = 1
	cool.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cool.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cool.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ink(cool, Color("fff0c9"))
	cool.add_theme_color_override("font_shadow_color", Color("251d20"))
	cool.add_theme_constant_override("shadow_offset_x", 1)
	cool.add_theme_constant_override("shadow_offset_y", 2)
	return {"panel": p, "icon": ic, "shade": shade, "cool": cool, "number": number, "style": "", "px": px, "cap": cap, "key": key, "ring": ring}

func _chrome(kind: String) -> Control:
	var c := Chrome.new()
	c.hud = self
	c.kind = kind
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

## Queue one axis-aligned quad (two triangles) into a batch.
func _quad(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, r: Rect2, c: Color) -> void:
	var base := pts.size()
	pts.append_array(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]))
	for i in 4:
		cols.append(c)
	idx.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))

## PixelUI.frame() as quads: offset shadow, border, fill inset.
func _frame_quads(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, r: Rect2, fill: Color, edge: Color, border: float) -> void:
	_quad(pts, cols, idx, Rect2(r.position + Vector2(3, 3), r.size), Color(0.08, 0.05, 0.03, 0.55))
	_quad(pts, cols, idx, r, edge)
	_quad(pts, cols, idx, r.grow(-border), fill)

func _flush_chrome(chrome: Control, pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array) -> void:
	if not idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(chrome.get_canvas_item(), idx, pts, cols)

func _draw_chrome(chrome: Control, kind: String) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	if kind == "corner":
		if not is_instance_valid(corner_box) or not corner_box.visible:
			return
		# Seven button nine-patches (texture margin 20, _frame) as
		# ONE UV triangle array; hover/pressed/focus stay on the
		# Button nodes above this layer.
		var tex := _art("button")
		if tex == null:
			return
		var uvs := PackedVector2Array()
		var ts := tex.get_size()
		for b in corner_buttons:
			if not is_instance_valid(b) or not b.is_visible_in_tree():
				continue
			var r: Rect2 = b.get_global_rect()
			var mx := minf(20.0, r.size.x * 0.5)
			var my := minf(20.0, r.size.y * 0.5)
			var dx := [r.position.x, r.position.x + mx, r.end.x - mx, r.end.x]
			var dy := [r.position.y, r.position.y + my, r.end.y - my, r.end.y]
			# canvas_item UVs are normalized 0-1, not pixels:
			# pixel UVs sampled the transparent border and the
			# corner frames vanished (caught in village shot).
			var sx := [0.0, 20.0 / ts.x, 1.0 - 20.0 / ts.x, 1.0]
			var sy := [0.0, 20.0 / ts.y, 1.0 - 20.0 / ts.y, 1.0]
			for j in 3:
				for i in 3:
					var base := pts.size()
					pts.append_array(PackedVector2Array([Vector2(dx[i], dy[j]), Vector2(dx[i + 1], dy[j]), Vector2(dx[i + 1], dy[j + 1]), Vector2(dx[i], dy[j + 1])]))
					uvs.append_array(PackedVector2Array([Vector2(sx[i], sy[j]), Vector2(sx[i + 1], sy[j]), Vector2(sx[i + 1], sy[j + 1]), Vector2(sx[i], sy[j + 1])]))
					for k in 4:
						cols.append(Color.WHITE)
					idx.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
		if not idx.is_empty():
			RenderingServer.canvas_item_add_triangle_array(chrome.get_canvas_item(), idx, pts, cols, uvs, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())
		return
	# Dock layers draw in dock-local coords (chrome fills the dock).
	# Chrome is a PanelContainer child fitted to the dock content
	# rect (inset by stylebox margin), so origin is its own rect.
	var origin: Vector2 = chrome.get_global_rect().position
	var all_slots: Array = slots + quick_slots
	if kind == "dock_back":
		for s in all_slots:
			if not is_instance_valid(s.panel):
				continue
			var r := Rect2(s.panel.get_global_rect().position - origin, s.panel.size)
			var poor: bool = s.style == "poor"
			_frame_quads(pts, cols, idx, r, PixelUI.SLOT_FILL_POOR if poor else PixelUI.SLOT_FILL, PixelUI.TIMBER.darkened(0.2) if poor else PixelUI.TIMBER, 3.0)
		if is_instance_valid(dock_separator):
			var sr := Rect2(dock_separator.get_global_rect().position - origin, dock_separator.size)
			_quad(pts, cols, idx, Rect2(Vector2(sr.get_center().x - 0.5, sr.position.y + 4.0), Vector2(1.0, maxf(0.0, sr.size.y - 8.0))), Color(1, 1, 1, 0.25))
	else: # dock_front: keycap chips over icons/shades, under cap text
		for s in all_slots:
			if not is_instance_valid(s.panel):
				continue
			var chip: Control = s.panel.get_node_or_null("KeyCap")
			if chip == null:
				continue
			var r := Rect2(chip.get_global_rect().position - origin, chip.size)
			_frame_quads(pts, cols, idx, r, Color("1f2a1e"), PixelUI.MOSS_LIGHT, 2.0)
	_flush_chrome(chrome, pts, cols, idx)


func _build_bottom() -> void:
	dock = _panel(12, "bloom_belt")
	dock_chrome_back = _chrome("dock_back")
	dock.add_child(dock_chrome_back)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 5)
	dock.add_child(dv)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	dv.add_child(row)
	hotbar = HBoxContainer.new()
	hotbar.add_theme_constant_override("separation", 5)
	row.add_child(hotbar)
	var gap := VSeparator.new()
	dock_separator = gap
	gap.add_theme_stylebox_override("separator", StyleBoxEmpty.new()) # line batched in dock chrome
	gap.add_theme_constant_override("separation", 10)
	row.add_child(gap)
	for i in 3:
		var s := _action_slot(["R", "F", "G"][i], 56.0)
		_set_art(s.icon, ["potion_red", "potion_blue", "tonic"][i])
		s.panel.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				game.town.quick(i))
		s.panel.mouse_entered.connect(func(): show_quick_tip(i))
		s.panel.mouse_exited.connect(func(): hide_tip())
		row.add_child(s.panel)
		quick_slots.append(s)
	xp_bar = _bar(dv, "gold", 420, 15, 10)
	dock_chrome_front = _chrome("dock_front")
	dock.add_child(dock_chrome_front)
	_pin(dock, 0.5, 1.0, Vector2(0, -4))

	var corner := VBoxContainer.new()
	corner_box = corner
	corner.add_theme_constant_override("separation", 4)
	var purse := _panel(10)
	purse.size_flags_horizontal = Control.SIZE_SHRINK_END
	var coins := HBoxContainer.new()
	purse.add_child(coins)
	coins.add_child(picture("coin", 24))
	coin_label = _heading(coins, "0", 18, Color("ffd84a"))
	corner.add_child(purse)
	dodge_label = _label(corner, "", 13)
	dodge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dodge_label.visible = not game.persistent_realm
	var menu := GridContainer.new()
	menu.columns = 2
	menu.add_theme_constant_override("h_separation", 4)
	menu.add_theme_constant_override("v_separation", 4)
	corner.add_child(menu)
	# Two roomy columns: each label fits on one line, with its hotkey after a dot and the full name on hover.
	for entry in [["Bag · I", "Inventory (I)", func(): open_menu("bag")], ["Hero", "Hero sheet", func(): open_menu("hero")], ["Skills · K", "Skills (K)", func(): open_menu("skills")], ["Journal · J", "Journal (J)", func(): open_menu("journal")], ["Map · M", "World map (M)", func(): open_menu("map")], ["Menu", "Pause menu (Esc)", func(): set_paused(true)], ["Help · H", "Controls (H)", func(): toggle_help()]]:
		var b := _button(menu, entry[0], entry[2], 98.0)
		var btn_box := StyleBoxEmpty.new()
		btn_box.set_content_margin_all(8.0) # match hover/pressed frame margin
		b.add_theme_stylebox_override("normal", btn_box) # frame batched in corner chrome
		corner_buttons.append(b)
		b.custom_minimum_size.y = 38
		b.add_theme_font_size_override("font_size", 14)
		b.tooltip_text = entry[1]
		if game.persistent_realm and not str(entry[1]) in ["World map (M)", "Pause menu (Esc)", "Controls (H)"]:
			b.hide()
	_pin(corner, 1.0, 1.0, Vector2(-8, -6))
	corner_chrome = _chrome("corner")
	corner_chrome.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.add_child(corner_chrome)
	hud_root.move_child(corner_chrome, corner.get_index()) # tree order: buttons above chrome, dimmer above both

	log_label = _label(null, "", 13, Color("e4dcf4"))
	_pin(log_label, 0.0, 1.0, Vector2(14, -12))
	prompt_panel = _panel(11)
	prompt = _heading(prompt_panel, "", 19, Color("ffe9a8"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pin(prompt_panel, 0.5, 1.0, Vector2(0, -156))
	prompt_panel.visible = false
	toast_panel = _panel(12, "parchment")
	toast_label = _ink(_label(toast_panel, "", 16, Color("ab432a")), Color("a33f2b"))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pin(toast_panel, 0.5, 1.0, Vector2(0, -208))
	toast_panel.visible = false
	tooltip = _panel(14)
	tooltip_label = _label(tooltip, "", 14)
	_pin(tooltip, 0.5, 1.0, Vector2(0, -154))
	tooltip.visible = false

func _build_overlays() -> void:
	banner_box = VBoxContainer.new()
	banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FieldJournalUI.plaque(banner_box, "CHAPTER  /  FIELD RECORD", title_font, FieldJournalUI.TEAL)
	banner_title = _heading(banner_box, "", 40)
	banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	divider(banner_box)
	banner_sub = _label(banner_box, "", 17)
	banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pin(banner_box, 0.5, 0.27, Vector2.ZERO)
	banner_box.modulate.a = 0.0
	banner_box.visible = false
	dialog_panel = _panel(20, "parchment")
	var dv := VBoxContainer.new()
	dialog_panel.add_child(dv)
	var speaker:=HBoxContainer.new()
	dv.add_child(speaker)
	dialog_portrait=_face(64,64)
	speaker.add_child(dialog_portrait)
	var plate := PanelContainer.new()
	plate.name = "SpeakerNameplate"
	plate.add_theme_stylebox_override("panel", PixelUI.nameplate())
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speaker.add_child(plate)
	dialog_name = _ink(_heading(plate, "", 21), Color("7a2a14"))
	dialog_name.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	dialog_scroll=ScrollContainer.new()
	dialog_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(dialog_scroll)
	dialog_label = _ink(_label(dialog_scroll, "", 17))
	dialog_label.custom_minimum_size = Vector2(570, 0)
	dialog_label.add_theme_font_size_override("font_size", 18)
	dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_continue = _button(dv, "Continue  [E]", advance_dialog, 160.0)
	dialog_continue.size_flags_horizontal = Control.SIZE_SHRINK_END
	_pin(dialog_panel, 0.5, 1.0, Vector2(0, -130))
	dialog_panel.visible = false
	help_panel = _panel(22)
	if game.persistent_realm:
		_build_realm_help()
	else:
		# The full guide contains very long social commands. A fixed header
		# and wrapped vertical scroll keep it usable even on a short phone.
		var help_body := VBoxContainer.new()
		help_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		help_body.add_theme_constant_override("separation", 8)
		help_panel.add_child(help_body)
		var help_header := HBoxContainer.new()
		help_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
		help_header.add_theme_constant_override("separation", 8)
		help_body.add_child(help_header)
		_heading(help_header, "Controls", 24).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		solo_help_close = _button(help_header, "Close", func(): help_panel.hide(), 112.0)
		solo_help_scroll = ScrollContainer.new()
		solo_help_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
		solo_help_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		solo_help_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		solo_help_scroll.custom_minimum_size = Vector2(600.0, 320.0)
		help_body.add_child(solo_help_scroll)
		var help_row := VBoxContainer.new()
		help_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		help_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		solo_help_scroll.add_child(help_row)
		help_keys = _label(help_row, "CONTROLS\n\nWASD / arrows    move\nI J K M V P O    menu pages (Q/E flip them)\nK    skills, talents and character\nX / NumLock    auto-run on/off (move, dodge or talk to stop; chat keeps walking)\nAlt+Z    hide/show the HUD for screenshots\nAlt+V    show/hide nameplates (names over players, foes and townsfolk)\nF12 / F10    save a screenshot\nShift    run (solo — shared world keeps an even pace)\nSpace    dodge (brief invulnerability)\nTab / click    select target (Esc or click ground clears)\nMouse wheel / pinch / + -    camera zoom\nClick / tap a player    invite, whisper, inspect, trade, duel, follow\nParty list (top left)    click a member for the same menu; Follow walks behind them\n1 - 6    abilities\nE    talk, gather, craft, recruit\nQ    swap Chorling\nT    command Chorling\nY    Chorling ability\nR F G    drink potions\nEnter    chat (shared world)\nShared world    /who (or the Who button in chat), /title (or the Title button in chat to pick the title under your name), /emotes (or the Emote button beside Chat), /say (or the Say button for ready-made phrases), /away note, /back (or the Away button beside Chat) — type /help in chat for every command\nParty    Leave Party button under the party list (or /leave); leader clicks a member to Kick or Make Leader or Mark them with a bell/leaf/star tag (or /kick Name, /promote Name, /mark Name bell); leader taps Ready Check under the party list (or /readycheck; tap Ready / Not Ready when asked), leader sets Loot sharing Free / Round / Need-Greed under the party list (or /loot round; Next Pick passes a round-robin pick), leader pins the party goal with Set Banner under the party list (or /banner goal; Clear Banner takes it down), /ping help (or the Ping button beside Chat)\nClick the minimap for the map; click the quest notes for the journal.\nMinimap    north is up (N); the gold ring marks your quest and the quest notes show paces + compass direction; [ ] keys, wheel over it, or its + - buttons zoom it\nMap (M)    click the chart to drop a pink pin, right-click clears it\nH    controls (this panel)\nEsc    close / pause (save, rename your frog, and unstuck live there)\nTouch: left stick moves, buttons on the right act, tap a foe to target, tap ? for these controls. Hold a skill or potion button to read it; tap to use it. Use the 5-6 / 1-4 page button to switch skills. Journal: Bestiary lists monster loot.\nScroll to read the full guide. Close this panel with Close, H or Esc.\n\nHit weaknesses for x1.6. Frozen foes shatter.\nDiscords (purple names) bend the rules.\nWalk into Murmurs to gather their song.\nStep out of red circles.", 16)
		help_keys.text = help_keys.text.trim_prefix("CONTROLS\n\n")
		help_pad = _label(help_row, preload("res://scripts/gamepad.gd").HELP, 16)
		for page in [help_keys, help_pad]:
			page.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		help_pad.visible = false
		_pin(help_panel, 0.5, 0.5, Vector2.ZERO)
		help_panel.visible = false
		# Do not dismiss on a generic press: touch scrolling can synthesize a
		# mouse press before the drag. Close/H/Esc are explicit dismissals.
	dimmer = ColorRect.new()
	dimmer.color = Color(0.02, 0.01, 0.06, 0.55)
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(dimmer)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.visible = false
	hud_root.move_child(dimmer, help_panel.get_index())
	bigmap = Minimap.new()
	bigmap.game = game
	bigmap.whole = true
	bigmap.mouse_filter = Control.MOUSE_FILTER_STOP
	bigmap.mouse_default_cursor_shape = Control.CURSOR_CROSS
	bigmap.tooltip_text = "Click to drop a pin · right-click clears it"
	bigmap.font = title_font
	bigmap.custom_minimum_size = Vector2(900, 287)
	_pin(bigmap, 0.5, 0.5, Vector2(0, -88))
	bigmap.visible = false
	map_legend = _panel(10, "parchment")
	var legend:=VBoxContainer.new()
	map_legend.add_child(legend)
	atlas_note = _ink(_label(legend, "TRAVEL CHART", 15), Color("3b513c"))
	atlas_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var filters:=GridContainer.new()
	filters.columns=5
	map_filters=filters
	legend.add_child(filters)
	for entry in [["all","All"],["services","Services"],["travel","Waystones"],["danger","Dangers"]]:
		var id:String=entry[0]
		var b:=_button(filters,entry[1],func():
			bigmap.atlas_filter=id
			atlas_note.text="Travel chart • "+id.capitalize()
			bigmap.queue_redraw(),88.0)
		b.custom_minimum_size.y=44
	var scope:=_button(filters,"Homeland",func():
		bigmap.local_atlas=not bigmap.local_atlas
		atlas_note.text="Homeland chart" if bigmap.local_atlas else "Travel chart"
		bigmap.queue_redraw(),96.0)
	scope.custom_minimum_size.y=44
	var key:=_ink(_label(legend,"North is up · pink pin: yours (click chart to set, right-click to clear) · gold ring: quest · white dot: you · red: foes · green: folk & services · purple: waystones",14),Color("3b513c"))
	key.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	key.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	key.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_pin(map_legend, 0.5, 0.5, Vector2(0, 132))
	map_legend.visible = false
	map_close = _button(null, "X", func(): _show_map(false), 56.0)
	map_close.tooltip_text = "Close map (M / Esc)"
	_pin(map_close, 0.5, 0.0, Vector2(262, 14))
	map_close.visible = false
	# The map is a menu page like any other: same classic nav bar on top.
	map_nav = VBoxContainer.new()
	_pin(map_nav, 0.5, 0.5, Vector2.ZERO)
	map_nav.visible = false
	points_label = _label(null, "", 16, Color("ffd84a"))
	_pin(points_label, 0.5, 1.0, Vector2(0, -156))
	windows = Windows.new()
	windows.hud = self
	windows.game = game
	windows.add_theme_stylebox_override("panel", _frame("panel", 22))
	_pin(windows, 0.5, 0.5, Vector2.ZERO)
	skill_panel = SkillPanel.new()
	skill_panel.hud = self
	skill_panel.game = game
	skill_panel.add_theme_stylebox_override("panel", _frame("panel", 22))
	_pin(skill_panel, 0.5, 0.5, Vector2.ZERO)
	skill_panel.visible = false
	for panel in [windows,skill_panel,dialog_panel,map_legend,bigmap]:_watch_panel(panel)
	for over in [dimmer,help_panel,dialog_panel,bigmap,map_legend,map_close,map_nav,windows,skill_panel]:over.z_index = OVERLAY_Z

func _screen(alpha: float) -> VBoxContainer:
	var c := Control.new()
	root.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.05, alpha)
	c.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	c.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	center.add_child(v)
	v.set_meta("screen", c)
	return v

func _centre_text(parent: Node, text: String, size: int, color := Color.WHITE) -> void:
	_label(parent, text, size, color).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _build_title() -> void:
	var v := _screen(1.0)
	title_screen = v.get_meta("screen")
	var art := TextureRect.new()
	art.texture = preload("res://art/title.png")
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.modulate = Color(0.9, 0.86, 0.95)
	title_screen.add_child(art)
	title_screen.move_child(art, 1)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Soft scrims: a dark wash behind the menu card and a vignette at the edges keep the art vivid but the text readable.
	var wash := GradientTexture2D.new()
	wash.fill_from = Vector2(0, 0.5)
	wash.fill_to = Vector2(1, 0.5)
	wash.gradient = Gradient.new()
	wash.gradient.colors = PackedColorArray([Color(0.03, 0.02, 0.08, 0.82), Color(0.03, 0.02, 0.08, 0.35), Color(0.03, 0.02, 0.08, 0.0)])
	wash.gradient.offsets = PackedFloat32Array([0.0, 0.42, 0.8])
	var wash_rect := TextureRect.new()
	wash_rect.texture = wash
	wash_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_screen.add_child(wash_rect)
	title_screen.move_child(wash_rect, 2)
	wash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var motes := CPUParticles2D.new()
	motes.amount = 22 if OS.has_feature("web") else 52
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(800, 400)
	motes.position = Vector2(640, 420)
	motes.gravity = Vector2(2, -7)
	motes.initial_velocity_min = 3.0
	motes.initial_velocity_max = 18.0
	motes.spread = 180.0
	motes.scale_amount_min = 2.0
	motes.scale_amount_max = 4.0
	motes.color = Color(1.0, 0.9, 0.55, 0.75)
	title_screen.add_child(motes)
	title_screen.move_child(motes, 3)
	title_center = v.get_parent() as CenterContainer
	title_center.anchor_right = 0.5
	var card := _panel(30)
	card.custom_minimum_size.x = 380.0
	v.add_child(card)
	card.modulate.a = 0.0
	card.create_tween().tween_property(card, "modulate:a", 1.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 12)
	card.add_child(menu)
	var name_label := _heading(menu, "Bellroot", 78, Color("ffe08a"))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_color_override("font_outline_color", Color("4a2408"))
	name_label.add_theme_constant_override("outline_size", 12)
	divider(menu)
	_centre_text(menu, "Account Realm · isolated Chimecross" if game.persistent_realm else "A Bellkeeper's Tale", 17, Color("e7c990"))
	if game.persistent_realm:
		_centre_text(menu, "Local archive stays on this device; no import.", 14, Color("c9b68c"))
	continue_button = _button(menu, "Continue", _continue_saved_hero, 300.0)
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.disabled = not game.has_save()
	continue_button.visible = not game.persistent_realm
	_hold_continue_for_later_pack()
	# A returning player should see whose journey Continue resumes —
	# name, level and place — before pressing it, not after.
	var summary: Dictionary = game.save_summary()
	if not summary.is_empty():
		var where := " · %s" % summary.region if str(summary.region) != "" else ""
		var saved_label := _label(menu, "%s · Lv %d%s" % [summary.name, summary.level, where], 14, Color("c9b68c"))
		saved_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		saved_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		saved_label.custom_minimum_size.x = 300.0
		continue_button.tooltip_text = "Resume %s, level %d %s%s." % [summary.name, summary.level, summary.calling, (" in " + str(summary.region)) if str(summary.region) != "" else ""]
	var search_label: Label = null
	if not game.persistent_realm and summary.is_empty() and OS.has_feature("web") and bool(JavaScriptBridge.eval("window.bellrootReturning === true", true)):
		search_label = _label(menu, "Looking for your saved hero…", 14, Color("c9b68c"))
		search_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		search_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		search_label.custom_minimum_size.x = 260.0
	var new_button := _button(menu, "Enter Account Realm" if game.persistent_realm else "New Journey", func(): start_journey(), 300.0)
	new_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	new_button.set_meta("ui_nav_flat",not game.has_save())
	continue_button.set_meta("ui_nav_flat",game.has_save())
	_button_skin(new_button)
	_button_skin(continue_button)
	if not game.has_save():
		menu.move_child(new_button,continue_button.get_index())
	if search_label != null:
		_find_saved_hero(search_label, new_button)
	if not OS.has_feature("web"):
		_button(menu, "Quit", func(): get_tree().quit(), 300.0).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# First screen, first questions: how do I play, and how do I quiet it?
	# Help/mute used to exist only in-game (H was gated before start).
	var help_button := _button(menu, "Controls / Help", func(): toggle_help(), 300.0)
	help_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_sound_button = _button(menu, "", func(): toggle_sound(), 300.0)
	title_sound_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sync_sound_label()
	divider(menu)
	_centre_text(menu, "Ring the bells. Wake the World Tree.", 14, Color("c9b68c"))
	_build_select()
	_build_replace_save(summary)
	_build_pause()

## A save may stand in a later region, whose art arrives after boot on the web.
## A browser with an account but no local save: fetch the server's copy so
## Continue works without first inventing a new hero.
func _find_saved_hero(note: Label, new_button: Button) -> void:
	# The title is built during startup, frames before the world link exists.
	while game.shared_presence == null:
		await get_tree().process_frame
	var presence: Node = game.shared_presence
	var url: String = WorldPresence.resolve_endpoint(presence._arg("world-url"), "", true)
	if url.is_empty():
		note.hide()
		return
	var probe := SaveProbe.new()
	probe.finished.connect(func(found: bool) -> void:
		if not is_instance_valid(note) or not is_instance_valid(continue_button):
			return
		var summary: Dictionary = game.save_summary() if found else {}
		if summary.is_empty():
			note.text = "No saved hero found online. Choose New Journey to begin."
			return
		var where := " · %s" % summary.region if str(summary.region) != "" else ""
		note.text = "%s · Lv %d%s" % [summary.name, summary.level, where]
		continue_button.disabled = false
		continue_button.tooltip_text = "Resume %s, level %d %s." % [summary.name, summary.level, summary.calling]
		new_button.set_meta("ui_nav_flat", false)
		continue_button.set_meta("ui_nav_flat", true)
		_button_skin(new_button)
		_button_skin(continue_button)
		var parent := continue_button.get_parent()
		parent.move_child(continue_button, new_button.get_index())
		parent.move_child(note, continue_button.get_index() + 1)
		_hold_continue_for_later_pack())
	add_child(probe)
	probe.start(url, SaveProbe.hero_name(presence), game.save_path)

func _continue_saved_hero() -> void:
	var pack: Node = game.world.get("later_pack") if game.world != null else null
	if pack != null and not pack.mounted and game.saved_hero_requires_later_pack():
		# Retry is a transfer action only; re-read the current save and
		# install the watcher even if the title initially saw a starter.
		_hold_continue_for_later_pack()
		pack.request()
		return
	game.load_game()

func _hold_continue_for_later_pack() -> void:
	var pack: Node = game.world.get("later_pack") if game.world != null else null
	if pack == null or pack.mounted or continue_button.disabled or not game.saved_hero_requires_later_pack():
		return
	var button := continue_button
	var update := func(state: String) -> void:
		if not is_instance_valid(button):
			return
		if not game.saved_hero_requires_later_pack():
			button.text = "Continue"
			button.disabled = false
			return
		match state:
			"mounted":
				button.text = "Continue"
				button.disabled = false
			"failed":
				button.text = "Retry journey download"
				button.disabled = false
			_:
				button.text = "Preparing journey…"
				button.disabled = true
	if not button.has_meta("later_pack_watcher"):
		button.set_meta("later_pack_watcher", true)
		pack.state_changed.connect(update)
	update.call(pack.state)
	# Returners retain demand priority. A terminal failed download instead
	# waits for the visible retry button; no automatic infinite retry.
	if pack.state != "failed":
		pack.request()

func _build_select() -> void:
	var sv := _screen(0.86)
	select_panel = sv.get_meta("screen")
	_heading(sv, "Choose your calling", 36, Color("ffe08a")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var subtitle := _label(sv, "A starting kit: weapon, armour and skills can all be changed later", 16, CREAM)
	var name_row := HFlowContainer.new()   # wraps on a narrow phone instead of widening the screen
	name_row.alignment = FlowContainer.ALIGNMENT_CENTER
	name_row.add_theme_constant_override("h_separation", 8)
	name_row.add_theme_constant_override("v_separation", 6)
	sv.add_child(name_row)
	var name_label := _label(name_row, "Your frog's name:", 16, CREAM)
	name_entry = LineEdit.new()
	name_entry.placeholder_text = "e.g. Pond"
	name_entry.max_length = 16
	name_entry.custom_minimum_size.x = 220.0
	name_entry.text_submitted.connect(func(_t: String) -> void: _confirm_name_entry())
	name_row.add_child(name_entry)
	_button(name_row, "Surprise me", func() -> void:
		name_entry.text = preload("res://scripts/player_name.gd").SUGGESTIONS.pick_random()
		name_hint.text = "", 130.0)
	name_hint = _label(sv, "", 14, Color("ffb3a0"))
	name_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	calling_scroll = ScrollContainer.new()
	calling_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	calling_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	calling_scroll.scroll_deadzone = 8
	sv.add_child(calling_scroll)
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 8)
	calling_scroll.add_child(grid)
	for id in Data.CLASSES:
		var c: Dictionary = Data.CLASSES[id]
		var el: String = c.element
		var b := _button(grid, "", func(): select_calling(id), 236.0)
		b.custom_minimum_size = Vector2(236, 356)
		b.clip_contents = true
		select_cards.append(b)
		# Element-coloured crest, and a gentle lift in brightness on hover or focus.
		var crest := ColorRect.new()
		crest.color = Data.COLORS[el]
		crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(crest)
		crest.anchor_right = 1.0
		crest.offset_bottom = 6.0
		var glow := func(on: bool): b.modulate = Color(1.12, 1.08, 1.0) if on else Color.WHITE
		b.mouse_entered.connect(glow.bind(true))
		b.mouse_exited.connect(glow.bind(false))
		b.focus_entered.connect(glow.bind(true))
		b.focus_exited.connect(glow.bind(false))
		var cv := VBoxContainer.new()
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(cv)
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 14
		cv.offset_right = -14
		cv.offset_top = 14
		cv.offset_bottom = -14
		var pic := _face(200, 130)
		pic.texture = Hero.portrait(id)
		cv.add_child(pic)
		var lines_: Array = [[c.title, 19, CREAM, true], ["%s the %s" % [c.name, c.role], 14, Data.COLORS[el], false],
			["%s  |  %s, %s armour" % [Data.ELEMENT_NAMES[el], SkillPanel.Skills.WEAPONS[SkillPanel.Skills.KITS[id].weapon].name, SkillPanel.Skills.ARMOUR[SkillPanel.Skills.KITS[id].armour].name.to_lower()], 11, Color.WHITE, false], [c.blurb, 13, Color("d8d0ee"), false]]
		for line in lines_:
			var l := _heading(cv, line[0], line[1], line[2]) if line[3] else _label(cv, line[0], line[1], line[2])
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var icons := HBoxContainer.new()
		icons.alignment = BoxContainer.ALIGNMENT_CENTER
		icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(icons)
		for a in c.abilities:
			icons.add_child(_icon(a, el, 34))
	var journey_actions := HFlowContainer.new()
	journey_actions.alignment = FlowContainer.ALIGNMENT_CENTER
	journey_actions.add_theme_constant_override("h_separation", 8)
	sv.add_child(journey_actions)
	prologue_button = _button(journey_actions, "Read prologue (optional)", show_prologue, 230.0)
	_button(journey_actions, "Back", func(): _close_select(), 140.0).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	select_panel.visible = false

func _build_replace_save(summary: Dictionary) -> void:
	var outer := _screen(0.84)
	replace_save_panel = outer.get_meta("screen")
	var card := _panel(26)
	outer.add_child(card)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	card.add_child(actions)
	_heading(actions, "Replace your current journey?", 30, Color("ffe08a")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Name the journey at stake: "replace the one you have" is easy to
	# click past; "replace Pond, Lv 12 in Chimecross" is a real choice.
	var saved_line := "Bellroot keeps one journey on this device. Your next save will replace the one you already have."
	if not summary.is_empty():
		var where := " in %s" % summary.region if str(summary.region) != "" else ""
		saved_line = "%s, Lv %d%s, is saved on this device. Starting a new journey replaces that save when you next save." % [summary.name, summary.level, where]
	var copy := _label(actions, saved_line, 16, CREAM)
	copy.custom_minimum_size = Vector2(330, 0)
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	replace_save_back = _button(actions, "Keep my save", func(): resolve_new_journey(false))
	# Safe action receives keyboard focus, never the destructive choice.
	_button(actions, "Start a new journey", func(): resolve_new_journey(true))
	replace_save_panel.visible = false

# Enter in the name box: validate, then hand focus to the calling cards.
# It never auto-starts a calling the player has not chosen.
func _confirm_name_entry() -> void:
	var problem: String = preload("res://scripts/player_name.gd").problem(name_entry.text)
	if problem != "":
		name_hint.text = problem
		name_entry.grab_focus()
		return
	name_hint.text = "Now choose your calling below."
	if not select_cards.is_empty():
		select_cards[0].grab_focus()

# One start path for both new-journey sites, so a failed first save is
# never silent: without it Continue simply would not exist next visit.
func _start_new_journey(id: String) -> void:
	game.new_game(id, name_entry.text)
	if game.persistent_realm: return
	if not game.save_game():
		toast("Saving failed — your journey is not stored yet.")
		add_line("Saving failed. Use pause-menu Save game before quitting.")

func select_calling(id: String) -> void:
	if not Data.CLASSES.has(id) or not select_panel.visible:
		return
	var problem: String = preload("res://scripts/player_name.gd").problem(name_entry.text)
	if problem != "":
		name_hint.text = problem
		name_entry.grab_focus()
		return
	name_hint.text = ""
	if not game.has_save():
		_start_new_journey(id)
		return
	pending_calling = id
	select_panel.visible = false
	replace_save_panel.visible = true
	replace_save_back.focus_mode = Control.FOCUS_ALL
	replace_save_back.grab_focus()

func resolve_new_journey(start_new: bool) -> void:
	if not replace_save_panel.visible or pending_calling.is_empty():
		return
	var choice := pending_calling
	pending_calling = ""
	replace_save_panel.visible = false
	if start_new:
		_start_new_journey(choice)
	else:
		show_select()

## The account realm exposes a different contract from the offline campaign.
## Keep help useful on short displays and settings reachable without a keyboard.
func _build_realm_help() -> void:
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	help_panel.add_child(body)
	_heading(body, "Account Realm controls", 24)
	realm_help_scroll = ScrollContainer.new()
	realm_help_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(realm_help_scroll)
	help_keys = _label(realm_help_scroll, "Move: WASD / arrows or the touch stick. Shared travel keeps an even pace.\n\nSkills: 1–6 when offered, or the visible ability discs near the Sentinel. Hold a disc to read it; release to use it.\n\nUse: E or the Use disc near the Harmony Bell.\n\nShared chart: M, minimap or Map disc. Tap to place a pin.\n\nChat: Enter or the chat dock. /help lists available realm commands; /gear shows the shared ledger.\n\nParty and social: select a nearby player or use the chat commands. The available actions depend on server capabilities.\n\nEsc closes a panel or opens Bellkeeper’s Rest. Tap ? for this guide, or Settings below for presentation controls and leaving the realm.\n\nThe local campaign, its inventory, crafting, travel and save are separate. Shared progress is stored by the account realm.", 17)
	help_keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help_keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help_pad = Label.new()
	help_pad.hide()
	body.add_child(help_pad)
	realm_help_actions = HBoxContainer.new()
	body.add_child(realm_help_actions)
	_button(realm_help_actions, "Close", func():
		help_panel.hide()
		_process(0.0), 100.0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(realm_help_actions, "Settings / leave", func():
		help_panel.hide()
		set_paused(true), 140.0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pin(help_panel, 0.5, 0.5, Vector2.ZERO)
	help_panel.hide()

## Solo controls are a long guide, not a single intrinsic-size label. Fit
## wrapped text to the usable logical canvas and keep the close action fixed.
func _size_solo_help() -> void:
	if not is_instance_valid(solo_help_scroll):
		return
	var view := root.get_viewport_rect().size
	var width := clampf(view.x - 80.0, 160.0, 780.0)
	var height := clampf(view.y - 144.0, 76.0, 500.0)
	for page in [help_keys, help_pad]:
		page.custom_minimum_size.x = maxf(120.0, width - 24.0)
	solo_help_scroll.custom_minimum_size = Vector2(width, height)
	if help_panel.visible:
		_center_solo_help.call_deferred()

func _center_solo_help() -> void:
	# Reparenting Help to the top canvas retains its previous offsets. Let
	# wrapping and the scroll container settle before explicitly centering.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(solo_help_scroll) or not help_panel.visible:
		return
	var view := root.get_viewport_rect().size
	help_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	help_panel.grow_horizontal = Control.GROW_DIRECTION_END
	help_panel.grow_vertical = Control.GROW_DIRECTION_END
	help_panel.size = help_panel.get_combined_minimum_size()
	help_panel.position = (view - help_panel.size) * 0.5

func _size_realm_cards() -> void:
	if not game.persistent_realm:
		return
	var view := root.get_viewport_rect().size
	var width := clampf(view.x - 84.0, 260.0, 520.0)
	if is_instance_valid(realm_help_scroll):
		help_keys.custom_minimum_size.x = maxf(240.0, width - 20.0)
		realm_help_scroll.custom_minimum_size = Vector2(width, clampf(view.y - 158.0, 110.0, 400.0))
		if help_panel.visible:
			_center_realm_help.call_deferred()
	if is_instance_valid(realm_pause_scroll):
		realm_pause_scroll.custom_minimum_size = Vector2(minf(width, 350.0), clampf(view.y - 86.0, 180.0, 520.0))

## Reparenting the help card from the gameplay root to the top canvas can
## retain its former anchors/offsets. Center it explicitly after container
## minimum sizes settle, including after the first touch changes UI scale.
func _center_realm_help() -> void:
	await get_tree().process_frame
	if not is_instance_valid(realm_help_scroll) or not help_panel.visible:
		return
	var view := root.get_viewport_rect().size
	help_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	help_panel.grow_horizontal = Control.GROW_DIRECTION_END
	help_panel.grow_vertical = Control.GROW_DIRECTION_END
	help_panel.size = help_panel.get_combined_minimum_size()
	help_panel.position = (view - help_panel.size) * 0.5

func _realm_option_choice(parent: Node, key: String, title: String, values: Array) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	_label(row, title, 15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(105, 42)
	picker.set_meta("readable_body", true)
	picker.add_theme_font_override("font", readable_font if access_readable else body_font)
	for value in values:
		picker.add_item(str(value).capitalize())
	picker.select(maxi(0, values.find(game.options.get(key))))
	style_character_picker.call_deferred(picker)
	row.add_child(picker)
	picker.item_selected.connect(func(index: int):
		game.options[key] = values[index]
		game.apply_options())

func _toggle_realm_options() -> void:
	realm_options_panel.visible = not realm_options_panel.visible
	realm_options_button.text = "Fewer settings" if realm_options_panel.visible else "Options"
	if realm_options_panel.visible:
		realm_pause_scroll.ensure_control_visible.call_deferred(realm_options_panel.get_child(0))
	_size_realm_cards()

func _build_pause() -> void:
	var outer := _screen(0.65)
	pause_menu = outer.get_meta("screen")
	var card := _panel(26)
	outer.add_child(card)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	if game.persistent_realm:
		realm_pause_scroll = ScrollContainer.new()
		realm_pause_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		card.add_child(realm_pause_scroll)
		pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		realm_pause_scroll.add_child(pv)
		realm_pause_body = pv
	else:
		card.add_child(pv)
	_heading(pv, "Bellkeeper's Rest", 28 if game.persistent_realm else 34, Color("ffe08a")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rest_note := _label(pv, "The shared world continues." if game.persistent_realm else "Your journey waits here.", 15, Color("e6d5b1"))
	rest_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	divider(pv)
	_button(pv, "Resume", func(): set_paused(false))
	_button(pv, "Controls / Help", func():
		set_paused(false)
		toggle_help())
	if game.persistent_realm:
		realm_options_button = _button(pv, "Options", _toggle_realm_options)
		realm_options_panel = VBoxContainer.new()
		pv.add_child(realm_options_panel)
		for opt in [["readable_text", "Readable text"], ["reduced_motion", "Reduced motion"]]:
			var cb := CheckButton.new()
			cb.text = opt[1]
			cb.button_pressed = bool(game.options.get(opt[0], false))
			cb.set_meta("readable_body", true)
			cb.add_theme_font_override("font", readable_font if access_readable else body_font)
			cb.set_meta("ui_button", true)
			_button_skin(cb)
			realm_options_panel.add_child(cb)
			cb.toggled.connect(func(on):
				game.options[opt[0]] = on
				game.apply_options())
		_realm_option_choice(realm_options_panel, "touch_hand", "Control side", ["right", "left"])
		_realm_option_choice(realm_options_panel, "touch_size", "Touch size", ["small", "normal", "large"])
		_realm_option_choice(realm_options_panel, "touch_opacity", "Touch visibility", ["soft", "full"])
		_label(realm_options_panel, "Presentation settings for this session.", 14)
		realm_options_panel.hide()
	else:
		_button(pv, "Options", func():
			set_paused(false)
			open_menu("options"))
	var save_button := _button(pv, "Save game", func():
		var committed: bool = game.save_game(true)
		set_paused(false)
		toast("Game saved" if committed else "Save failed. Previous checkpoint retained."))
	save_button.visible = not game.persistent_realm
	var unstuck_button := _button(pv, "I'm stuck — safe ground", func():
		var reason: String = game.unstuck()
		if reason == "":
			unstuck_hint.text = ""
			set_paused(false)
			toast("Back on safe ground.")
		else:
			unstuck_hint.text = reason)
	unstuck_button.visible = not game.persistent_realm
	unstuck_hint = _label(pv, "", 14, Color("ffb3a0"))
	unstuck_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rename_button := _button(pv, "Rename your frog", func(): _toggle_rename())
	rename_button.visible = not game.persistent_realm
	rename_row = VBoxContainer.new()
	rename_row.add_theme_constant_override("separation", 6)
	rename_row.visible = false
	pv.add_child(rename_row)
	rename_entry = LineEdit.new()
	rename_entry.placeholder_text = "e.g. Pond"
	rename_entry.max_length = 16
	rename_entry.custom_minimum_size = Vector2(260, 40)
	rename_entry.text_submitted.connect(func(_t): _confirm_rename())
	rename_row.add_child(rename_entry)
	rename_hint = _label(rename_row, "", 14, Color("ffb3a0"))
	rename_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rename_buttons := HBoxContainer.new()
	rename_buttons.add_theme_constant_override("separation", 8)
	rename_row.add_child(rename_buttons)
	_button(rename_buttons, "Keep this name", func(): _confirm_rename(), 126.0)
	_button(rename_buttons, "Cancel", func(): rename_row.visible = false, 126.0)
	_label(pv, "Volume", 14)
	var vol := HSlider.new()
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = game.options.volume
	vol.custom_minimum_size = Vector2(260, 20)
	vol.value_changed.connect(func(x):
		game.set_audio_option("volume", x))
	pv.add_child(vol)
	for opt in [["music", "Music"], ["shake", "Screen shake"], ["numbers", "Damage numbers"]]:
		var cb := CheckButton.new()
		cb.text = opt[1]
		cb.button_pressed = game.options[opt[0]]
		cb.focus_mode = Control.FOCUS_ALL
		cb.set_meta("readable_body", true)
		cb.add_theme_font_override("font", readable_font if access_readable else body_font)
		cb.set_meta("ui_button", true)
		_button_skin(cb)
		cb.toggled.connect(func(on):
			if opt[0] == "music":
				game.set_audio_option("music", on)
				return
			game.options[opt[0]] = on
			game.apply_options())
		pv.add_child(cb)
	if game.persistent_realm:
		_button(pv, "Leave account realm", func():
			if OS.has_feature("web"):
				JavaScriptBridge.eval("location.reload()")
			else: get_tree().quit())
	elif not OS.has_feature("web"):
		_button(pv, "Save and quit", func():
			if game.save_game(true):
				get_tree().quit()
			else:
				set_paused(false)
				toast("Save failed. Your journey is still open."))
	else:
		# Web has no quit: save, then reload the page so the title rebuilds
		# exactly as at boot (fresh Continue summary, clean MP disconnect).
		# Never reload on a failed save.
		_button(pv, "Save and return to title", func():
			if game.save_game(true):
				JavaScriptBridge.eval("location.reload()")
			else:
				set_paused(false)
				toast("Save failed. Your journey is still open."))
	pause_menu.visible = false

func _skill_kind(a: Dictionary) -> String:
	return "arrow" if a.get("style", "") == "arrow" and a.kind in ["bolt", "chain"] else a.kind

func _icon(a: Dictionary, element: String, px: float) -> TextureRect:
	var t := picture("k_" + _skill_kind(a), px)
	_skill_tint(t, "k_" + _skill_kind(a), element)
	return t

func _skill_tint(t: TextureRect, icon: String, element: String) -> void:
	var tint: Color = Data.COLORS[element].lightened(0.25)
	t.set_meta("ui_skill_light", tint)
	t.modulate = Color.WHITE if (icon.begins_with("skill_") or ui_skin == "storybook") and ResourceLoader.exists("res://art/storybook/icon_%s.png" % icon, "Texture2D") else tint

## One tooltip text per slot, shared by desktop hover and touch hold-to-inspect
## (the dock is hidden on touch, so discs had no way to explain themselves).
func slot_tip(i: int) -> String:
	var a: Dictionary = game.player.ability(i)
	if a.is_empty():
		return "Empty slot %d. Equip a skill in Skills [K]." % (i + 1)
	var c: Dictionary = Data.CLASSES[game.player.class_id]
	return "%s\n%s%s\nCost %d %s    Cooldown %.1fs" % [a.name, a.tip, "\n%s: %s" % [SkillPanel.Skills.MODS[a.mod].name, SkillPanel.Skills.MODS[a.mod].tip] if a.mod != "" else "", a.cost, c.resource, a.cd]

func show_slot_tip(i: int) -> void:
	tooltip_label.text = slot_tip(i)
	tooltip.visible = true

## Quick slots silently prefer Hearth Stew; name what will actually be drunk.
func quick_tip(i: int) -> String:
	var choices: Array = [["potion_red", "stew"], ["potion_blue", "stew"], ["tonic"]][i]
	for id in choices:
		var have: int = Items.count(game.flags, id)
		if have > 0:
			var item: Dictionary = Items.ITEMS[id]
			return "Next drink: %s (x%d)\n%s" % [item.name, have, item.desc]
	var first: Dictionary = Items.ITEMS[choices[0]]
	return "%s (x0)\n%s\nNone in your bag" % [first.name, first.desc]

func show_quick_tip(i: int) -> void:
	tooltip_label.text = quick_tip(i)
	tooltip.visible = true

func hide_tip() -> void:
	if tooltip != null:
		tooltip.visible = false

func rebuild_hotbar() -> void:
	for s in slots:
		hotbar.remove_child(s.panel)
		s.panel.queue_free()
	slots.clear()
	for i in SkillPanel.Skills.SLOT_COUNT:
		var a: Dictionary = game.player.ability(i)
		var s := _action_slot(str(i + 1), 60.0)
		if a.is_empty():
			s.cool.text = "+"
			s.icon.visible = false
			s.number.visible = false
			s.panel.tooltip_text = "Empty slot %d. Equip a skill in Skills [K]." % (i + 1)
			hotbar.add_child(s.panel)
			slots.append(s)
			continue
		var skill_name: String = SkillArt.key(game.player.class_id, str(game.player.build().loadout[i]))
		_set_art(s.icon, skill_name)
		_skill_tint(s.icon, skill_name, a.element)
		s.number.text = str(a.cost)
		s.panel.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				game.cast_slot(i))
		s.panel.mouse_entered.connect(func(): show_slot_tip(i))
		s.panel.mouse_exited.connect(func(): hide_tip())
		hotbar.add_child(s.panel)
		slots.append(s)
	portrait.texture = Hero.portrait(game.player.look_id())

## Closes the other pop-ups when one opens.
func close_overlays() -> void:
	help_panel.visible = false
	tooltip.visible = false
	_show_map(false)

## New Journey goes straight to the calling screen. Chapter 0 remains optional.
func start_journey() -> void:
	show_select()

## A picture-book interlude (story_pages.gd). Pauses the world while it is open. Headless and QA runs skip it.
var story_book: Control = null
func open_story(id: String, on_done: Callable = Callable(), on_choice: Callable = Callable()) -> void:
	var book: Control = null if OS.get_environment("BELLROOT_QA_SAVE_ROOT") != "" or DisplayServer.get_name() == "headless" else StoryPages.make(id, game)
	if book == null or is_instance_valid(story_book):
		if on_done.is_valid():
			on_done.call()
		return
	var was_paused := get_tree().paused
	book.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	story_book = book
	if on_choice.is_valid():
		book.chosen.connect(func(i: int): on_choice.call(i))
	book.finished.connect(func(_skipped: bool):
		story_book = null
		if not was_paused:
			get_tree().paused = false
		if on_done.is_valid():
			on_done.call())
	root.add_child(book)

func show_prologue() -> void:
	if not select_panel.visible or is_instance_valid(prologue_book) or prologue_waiting:
		return
	# The browser exports the prologue art and voices as a separate optional
	# download. Native/editor runs already have them. No chapter or save state
	# is changed by download failure, and the calling screen remains usable.
	if OS.has_feature("web") and not prologue_mounted and not ResourceLoader.exists("res://art/prologue/page_1.jpg"):
		prologue_waiting = true
		prologue_button.text = "Loading storybook…"
		prologue_button.disabled = true
		JavaScriptBridge.eval("window.bellrootRequestPrologue?.()")
		var state := str(JavaScriptBridge.eval("window.bellrootPrologueState || 'failed'"))
		while state == "loading" and select_panel.visible and not game.started:
			await get_tree().process_frame
			state = str(JavaScriptBridge.eval("window.bellrootPrologueState || 'failed'"))
		prologue_waiting = false
		prologue_button.disabled = false
		if state == "ready":
			prologue_mounted = ProjectSettings.load_resource_pack("/tmp/bellroot-prologue.pck", false)
			if not prologue_mounted:
				JavaScriptBridge.eval("window.bellrootPrologueState = 'failed'")
		if not prologue_mounted:
			prologue_button.text = "Read prologue (retry)"
			return
		prologue_button.text = "Read prologue (optional)"
		if not select_panel.visible or game.started:
			return
	var book: Control = load(PROLOGUE_PATH).new()
	prologue_book = book
	book.game = game
	book.finished.connect(func(_skipped: bool):
		prologue_book = null
		show_select())
	select_panel.visible = false
	_set_title_menu(false)
	root.add_child(book)

func show_select() -> void:
	if game.persistent_realm and name_entry.text.is_empty():
		name_entry.text = WorldPresence.launch_arg("world-name").left(16)
	select_panel.visible = true
	_set_title_menu(false)
	for i in select_cards.size():
		var card: Control = select_cards[i]
		card.modulate = Color.WHITE if access_motion else Color(1, 1, 1, 0)
		if not access_motion:card.create_tween().tween_property(card, "modulate", Color.WHITE, 0.35).set_delay(0.06 * i).set_ease(Tween.EASE_OUT)
	_size_cards()

## The title card hides while the calling screen is up, so the two never ghost over each other.
func _set_title_menu(on: bool) -> void:
	if is_instance_valid(title_center):
		title_center.visible = on

func _close_select() -> void:
	select_panel.visible = false
	_set_title_menu(true)

## The five calling cards share whatever width the screen has.
func _size_cards() -> void:
	var screen_w: float = root.get_viewport_rect().size.x
	var compact: bool = screen_w < 850.0
	var w: float = 220.0 if compact else clampf((screen_w - 60.0) / 5.0 - 8.0, 168.0, 236.0)
	for b in select_cards:
		b.custom_minimum_size.x = w
	if is_instance_valid(calling_scroll):
		var count: int = maxi(select_cards.size(), 1)
		var content_w: float = w * count + 8.0 * (count - 1)
		calling_scroll.custom_minimum_size = Vector2(maxf(260.0, minf(screen_w - 60.0, content_w + 6.0)), 366.0)

## Shows as much of `body` as the screen can hold; the rest scrolls.
func fit(scroll: ScrollContainer, body: Control) -> void:
	var want := body.get_combined_minimum_size()
	var room := root.get_viewport_rect().size - Vector2(60, 56)
	var panel:Control=scroll.get_parent()
	var header_width:=0.0
	if panel.has_meta("character_shell"):
		var header:Control=panel.get_child(0)
		if header.visible:
			var minimum:=header.get_combined_minimum_size()
			header_width=minimum.x
			room.y=maxf(80.0,room.y-minimum.y-6.0)
		panel=panel.get_parent()
	var over := Vector2(14.0 if want.y > room.y else 0.0, 14.0 if want.x > room.x else 0.0)
	scroll.custom_minimum_size = Vector2(minf(maxf(want.x + over.x,header_width), room.x), minf(want.y + over.y, room.y))
	panel.size = Vector2.ZERO
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = 0
	panel.offset_bottom = 0

# ---------- the tabbed game menu ----------

static func menu_group(id:String) -> int:
	for i in MENU_GROUPS.size():
		if id in MENU_GROUPS[i][2]:
			return i
	return -1

func _nav_button(parent:Node, label:String, action:Callable, selected:bool, width:float) -> Button:
	var b := _button(parent,label,action,width)
	b.custom_minimum_size.y = 48 if touch.active else 44
	b.add_theme_font_size_override("font_size", 15)
	b.set_meta("ui_nav_flat",selected)
	_button_skin(b)
	return b

## Classic direct destinations, shared by all non-NPC menus. No hidden group navigation.
func character_navigation(parent:Node,current:String)->void:
	var dest:String="wardrobe" if current=="appearance" else ("hero" if current=="stats" else current)
	nav_bar(parent,dest)

func _classic_menu_tab(id:String)->void:
	if id=="talents":open_character_tab(1)
	elif id=="paths":open_character_tab(3)
	elif id=="close":close_menu_pages()
	else:open_menu(id)

func style_character_picker(picker:OptionButton)->void:
	var light:=ui_skin=="storybook"
	var fill:=Color("e3d3ae") if light else Color("443329")
	var edge:=Color("b9a47e") if light else Color("a17a4b")
	var ink:=Color("38291e") if light else Color("fff4dc")
	var hover:=Color("f3e7ca") if light else Color("604735")
	for state in ["normal","hover","pressed","focus"]:
		picker.add_theme_stylebox_override(state,_nav_style(fill if state=="normal" else hover,edge))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		picker.add_theme_color_override(state,ink)
	var popup:=picker.get_popup()
	popup.add_theme_stylebox_override("panel",_nav_style(fill,edge))
	popup.add_theme_stylebox_override("hover",_nav_style(hover,edge))
	popup.add_theme_color_override("font_color",ink)
	popup.add_theme_color_override("font_hover_color",ink)
	popup.add_theme_font_override("font",readable_font if access_readable else body_font)
	popup.add_theme_font_size_override("font_size",17 if touch.active else 15)
	popup.add_theme_constant_override("v_separation",20 if touch.active else 8)

func open_character_tab(index:int)->void:
	if not game.started or pause_menu.visible:return
	if not skill_panel.visible:
		toggle_skills(index)
	else:
		skill_panel.navigate(index)

func nav_bar(parent: Node, current: String) -> void:
	nav_current=current
	var available:=root.get_viewport_rect().size.x
	var grid:=GridContainer.new()
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.columns=4 if available<610.0 else (6 if available<1150.0 else 11)
	grid.add_theme_constant_override("h_separation",4)
	grid.add_theme_constant_override("v_separation",4)
	parent.add_child(grid)
	var width:=clampf((available-100.0)/grid.columns-4.0,64.0,90.0 if grid.columns==11 else 108.0)
	var entries:=[["bag","Inventory","Bag"],["hero","Stats","Stats"],["skills","Skills","Skills"],["talents","Talents","Talents"],["paths","Paths","Paths"],["wardrobe","Wardrobe","Wear"],["journal","Journal","Notes"],["map","Map","Map"],["companions","Chorlings","Pets"],["options","Settings","Opts"],["close","Close","Close"]]
	for entry in entries:
		var id:String=entry[0]
		var label:String=entry[2] if available<610.0 else entry[1]
		var button:=_nav_button(grid,label,func():_classic_menu_tab(id),current==id,width)
		button.set_meta("classic_destination",id)
		var shortcut:String={"bag":" (I)","skills":" (K)","journal":" (J)","map":" (M)","wardrobe":" (V)","companions":" (P)","options":" (O)","close":" (Esc)"}.get(id,"")
		button.tooltip_text=("Chorlings, party & mail"+shortcut) if id=="companions" else entry[1]+shortcut
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if touch.active:
			button.custom_minimum_size.y=64
			button.add_theme_font_size_override("font_size",15 if grid.columns==11 or available<610.0 else 17)
	if current=="companions":
		var social:=HBoxContainer.new()
		social.add_theme_constant_override("separation",5)
		parent.add_child(social)
		for id in ["friends","guild","group","mail","chat"]:
			var target:String=id
			_nav_button(social,"Party" if id=="group" else id.capitalize(),func():open_menu(target),false,80.0)

func close_menu_pages() -> void:
	if skill_panel.visible:
		toggle_skills()
	windows.close()
	_show_map(false)

func open_menu(id: String) -> void:
	if not game.started or pause_menu.visible:
		return
	if game.persistent_realm and not id in ["map", "chat", "group", "friends", "guild", "mail"]:
		toast("Local systems are separate from this realm candidate.")
		return
	if id in ["friends","guild","group","mail","chat"]:
		var presence:Node=game.shared_presence
		if not is_instance_valid(presence) or not presence.connected or not presence.joined:
			toast("Join the shared world to use social features.")
			return
		if id=="chat":
			if not is_instance_valid(presence.chat_ui):
				toast("Shared chat is unavailable.")
				return
			close_menu_pages()
			presence.close_social_panel()
			presence.chat_ui.show_panel()
			return
		if id=="group":
			if not presence.lfg_enabled:
				toast("Looking for group needs a newer shared-world server.")
				return
		elif not presence.social_available():
			toast("Friends, guilds and mail require enabled verified-account storage.")
			return
		close_menu_pages()
		presence.open_social_section(id)
		return
	if is_instance_valid(game.shared_presence):
		game.shared_presence.close_social_panel()
	if id == "skills" or id == "hero":
		open_character_tab(2 if id=="hero" else 0)
		return
	if skill_panel.visible:
		toggle_skills()
	if id == "map":
		windows.close()
		_show_map(true)
		help_panel.visible = false
	else:
		windows.open(id)

## Steps along the menu while a page of it is open.
func flip_menu(step: int) -> bool:
	if not (skill_panel.visible or bigmap.visible or (windows.visible and windows.npc == "")):
		return false
	var ids: Array = MENU.map(func(e): return e[0])
	var now: String = "map" if bigmap.visible else (windows.mode if windows.visible else nav_current)
	open_menu(ids[posmod(ids.find(now) + step, ids.size())])
	return true

## Rearranges the screen for fingers or for mouse and keys.
## Match logical UI width to a real narrow screen, not always the 1280px desktop baseline.
## The 3D world and quest logic remain unchanged; desktop keeps its original scale.
## Browsers report the canvas in device pixels (CSS size x devicePixelRatio), so a
## 390x844 phone looks like a 1170x2532 window and never gets the phone layouts.
## Layout thresholds are meant in CSS pixels.
static func layout_size(device_size: Vector2i, pixel_ratio: float) -> Vector2i:
	return Vector2i((Vector2(device_size) / maxf(pixel_ratio, 1.0)).round())

static func _design_size(window_size: Vector2i) -> Vector2i:
	if window_size.x <= 480:
		return Vector2i(480, 720)
	if window_size.x < 800:
		return Vector2i(640, 720)
	if window_size.x < 1140 and window_size.y < 650:
		return Vector2i(960, 720)
	return Vector2i(1280, 720)

func apply_layout() -> void:
	var physical: Vector2i = DisplayServer.window_get_size()
	if OS.has_feature("web"):
		physical = layout_size(physical, DisplayServer.screen_get_scale())
	var desired: Vector2i = _design_size(physical)
	if get_window().content_scale_size != desired:
		get_window().content_scale_size = desired
	var on: bool = touch.active
	var narrow: bool = physical.x < 1140 or bool(game.options.get("compact_hud", false))
	if is_instance_valid(title_center):
		title_center.anchor_right = 1.0 if physical.x < physical.y and physical.x < 800 else 0.5
	get_window().content_scale_factor = float(game.options.ui) * (1.15 if on else 1.0)
	dock.visible = not on and not game.persistent_realm
	corner_box.visible = not on
	log_label.visible = not on and not narrow and not system_sink.is_valid()
	weather_tip.visible = not on and not narrow
	left_box.scale = Vector2.ONE * (0.78 if on else (0.86 if narrow else 1.0))
	right_box.scale = Vector2.ONE * (0.72 if on else (0.81 if narrow else 1.0))
	help_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_size_cards()
	_size_solo_help()
	_size_realm_cards()
	if bigmap.visible:_show_map(true)

func close_menus() -> void:
	title_screen.visible = false
	select_panel.visible = false
	replace_save_panel.visible = false
	pending_calling = ""
	dialog_panel.visible = false
	help_panel.visible = false
	_show_map(false)
	skill_panel.visible = false
	windows.close()
	set_paused(false)
	hud_root.visible = not hud_hidden

## First-steps hint: controls are otherwise only inside the H help panel a
## new player must already know to open. Shown in the prompt panel only when
## no real prompt is up; retires once Wren is talked to and 4 foes calmed.
static func onboarding_hint(talked: bool, kills: int, touch_active: bool, pad: bool) -> String:
	if talked and kills >= 4:
		return ""
	if touch_active:
		return "Tap a foe to target · right-side buttons act · ? controls" if talked else "Left stick moves · walk to Elder Wren · tap ? for controls"
	if pad:
		return "LB target · X Y RB RT abilities · B dodge" if talked else "Left stick moves · A talk to Elder Wren"
	return "Tab / click target · 1-6 abilities · Space dodge · Y Drizzlet" if talked else "WASD / arrows move · Shift run · E talk · H controls"

## The shared world draws its cards above the HUD's layer, so they would cover an
## open menu page (tabs and Close included). Put them away while one is open.
func _process(_delta: float) -> void:
	var presence: Variant = game.shared_presence if is_instance_valid(game) else null
	if not is_instance_valid(presence):
		return
	var covered: bool = skill_panel.visible or bigmap.visible or windows.visible or pause_menu.visible or help_panel.visible or dialog_panel.visible or presence.social_panel_open()
	var show_shared := not covered and not hud_hidden
	if is_instance_valid(presence.chat_ui):
		if covered and is_instance_valid(presence.chat_ui.player_menu):
			presence.chat_ui.player_menu.hide()
		if not show_shared and is_instance_valid(presence.chat_ui.title_panel):
			presence.chat_ui.title_panel.hide()
		if not show_shared:
			presence.chat_ui.close_quick_actions()
		presence.chat_ui.visible = show_shared
		# A hidden chat entry must never eat Escape or shortcuts intended
		# for the current modal. Preserve its text; release only focus.
		if not show_shared and is_instance_valid(presence.chat_ui.entry):
			presence.chat_ui.entry.release_focus()
	var title_open := _title_picker_open() or _quick_actions_open()
	if is_instance_valid(presence.bell_ui):
		presence.bell_ui.visible = show_shared and not title_open
	if is_instance_valid(presence.living_view) and is_instance_valid(presence.living_view.overlay):
		presence.living_view.overlay.visible = show_shared and not title_open
	if is_instance_valid(presence.progression_ui):
		presence.progression_ui.visible = show_shared and not title_open
	# Encounter buttons live on CanvasLayer 19, above the travel chart. Hide
	# the layer (not the state-driven near-target panel) so combat packets
	# cannot be accidentally fired by a click intended for the chart.
	if is_instance_valid(presence.encounter_ui):
		presence.encounter_ui.visible = show_shared and not _peer_menu_open() and not title_open

# The peer list is a scrollable interaction surface, not a world joystick.
# Keep the chat canvas visible (the menu belongs to it), but lock movement
# and direct encounter casts while the user operates this menu.
func _peer_menu_open() -> bool:
	if not is_instance_valid(game) or not is_instance_valid(game.shared_presence):
		return false
	var presence: Variant = game.shared_presence
	return is_instance_valid(presence.chat_ui) and presence.chat_ui.visible and is_instance_valid(presence.chat_ui.player_menu) and presence.chat_ui.player_menu.visible

func _title_picker_open() -> bool:
	if not is_instance_valid(game) or not is_instance_valid(game.shared_presence):
		return false
	var presence: Variant = game.shared_presence
	return is_instance_valid(presence.chat_ui) and presence.chat_ui.visible and is_instance_valid(presence.chat_ui.title_panel) and presence.chat_ui.title_panel.visible

func _quick_actions_open() -> bool:
	if not is_instance_valid(game) or not is_instance_valid(game.shared_presence):
		return false
	var presence: Variant = game.shared_presence
	return is_instance_valid(presence.chat_ui) and presence.chat_ui.quick_actions_open()

func shared_quick_control_at(at: Vector2) -> bool:
	if not is_instance_valid(game) or not is_instance_valid(game.shared_presence):
		return false
	var presence: Variant = game.shared_presence
	if is_instance_valid(presence.progression_ui) and presence.progression_ui.quick_control_at(at):
		return true
	return is_instance_valid(presence.chat_ui) and presence.chat_ui.quick_control_at(at)

func blocking() -> bool:
	return _peer_menu_open() or _title_picker_open() or _quick_actions_open() or is_instance_valid(story_book) or title_screen.visible or select_panel.visible or pause_menu.visible or dialog_panel.visible or skill_panel.visible

func set_paused(on: bool) -> void:
	if game.persistent_realm and on:
		help_panel.hide()
		_show_map(false)
		if is_instance_valid(game.shared_presence):
			game.shared_presence.close_social_panel()
		touch.release()
		get_viewport().gui_release_focus()
		_size_realm_cards()
	pause_menu.visible = on
	get_tree().paused = on
	if game.persistent_realm:
		_process(0.0)
	if rename_row != null:
		rename_row.visible = false

func _toggle_rename() -> void:
	rename_row.visible = not rename_row.visible
	if rename_row.visible:
		rename_entry.text = game.hero_name()
		rename_hint.text = ""
		rename_entry.grab_focus()
		rename_entry.select_all()

func _confirm_rename() -> void:
	var problem: String = game.set_player_name(rename_entry.text)
	if problem != "":
		rename_hint.text = problem
		rename_entry.grab_focus()
		return
	rename_row.visible = false
	toast("You are %s now." % game.hero_name() if game.save_game(true) else "Name set. Save failed, previous checkpoint kept.")

func escape() -> void:
	if _quick_actions_open():
		game.shared_presence.chat_ui.close_quick_actions()
		_process(0.0)
		return
	if _title_picker_open():
		game.shared_presence.chat_ui.title_panel.hide()
		get_viewport().gui_release_focus()
		_process(0.0)
		return
	if _peer_menu_open():
		game.shared_presence.chat_ui.player_menu.hide()
		_process(0.0)
		return
	if is_instance_valid(game.shared_presence) and game.shared_presence.social_panel_open():
		game.shared_presence.close_social_panel()
		return
	if skill_panel.visible:
		if not skill_panel.back_to_skills():toggle_skills()
	elif replace_save_panel.visible:
		resolve_new_journey(false)
	elif select_panel.visible:
		_close_select()
	elif help_panel.visible:
		help_panel.visible = false
	elif title_screen.visible:
		return
	elif windows.visible:
		windows.close()
	elif dialog_panel.visible or help_panel.visible or bigmap.visible:
		dialog_panel.visible = false
		help_panel.visible = false
		_show_map(false)
	elif game.target != null and not pause_menu.visible:
		# Wave 43: Esc drops the current target before it opens pause.
		game.target = null
	else:
		set_paused(not pause_menu.visible)

func toggle_skills(initial_tab: int = -1) -> void:
	if pause_menu.visible:
		return
	if skill_panel.visible:
		skill_panel.visible = false
		get_tree().paused = false
		return
	help_panel.visible = false
	dialog_panel.visible = false
	windows.close()
	_show_map(false)
	tooltip.visible = false
	touch.release()
	get_tree().paused = true
	skill_panel.open(initial_tab)

func _show_map(on: bool) -> void:
	var opening := on and not bigmap.visible
	bigmap.visible = on
	map_close.visible = on
	map_legend.visible = on
	map_nav.visible = on
	if game.persistent_realm:
		map_nav.hide() # The realm exposes only its supported chart, not local pages.
	if opening:
		touch.release()
		get_viewport().gui_release_focus()
	# Immediate visibility update; normal presence ticks continue while reading.
	_process(0.0)
	if not on:
		return
	for child in map_nav.get_children():
		map_nav.remove_child(child)
		child.queue_free()
	if not game.persistent_realm:
		nav_bar(map_nav, "map")
	var view := root.get_viewport_rect().size
	map_filters.columns = 3 if view.x < 610.0 else 5
	atlas_note.text="Travel chart • "+str(bigmap.atlas_filter).capitalize()
	var shape := Minimap.Lebellia.SIZE.y/Minimap.Lebellia.SIZE.x if Minimap.Lebellia.holds(game.player.global_position) else Minimap.BOUNDS.size.y / Minimap.BOUNDS.size.x
	if preload("res://scripts/underroot/routes.gd").at(game.player.global_position)!="" and game.underroot_route_allowed():
		shape=.60
		atlas_note.text="Underroot survey chart"
	var nav_cols := 4 if view.x < 610.0 else (6 if view.x < 1150.0 else 11)
	var nav_rows := int(ceil(11.0 / nav_cols))
	var nav_h := 0.0 if game.persistent_realm else float(nav_rows * (64.0 if touch.active else 44.0) + (nav_rows - 1) * 4.0)
	var wide := minf(minf(980.0, view.x - 60.0), (view.y - 190.0 - nav_h - 8.0) / shape)
	var tall:=wide*shape
	bigmap.custom_minimum_size = Vector2(wide,tall)
	bigmap.offset_left=-wide/2.0
	bigmap.offset_right=wide/2.0
	bigmap.offset_top=-tall/2.0-38.0
	bigmap.offset_bottom=tall/2.0-38.0
	var legend_width := minf(980.0, view.x - 40.0)
	map_legend.offset_left=-legend_width/2.0
	map_legend.offset_right=legend_width/2.0
	map_legend.offset_top=bigmap.offset_bottom+8.0
	map_legend.grow_vertical=Control.GROW_DIRECTION_END
	map_legend.offset_bottom=map_legend.offset_top
	# The first touch chart changes scale and wraps the key in the same
	# frame. Let the container settle before fitting height; do not keep the
	# previous narrow text height and clip the parchment below the viewport.
	_settle_map_legend.call_deferred()
	map_close.offset_left=wide/2.0-56.0
	map_close.offset_right=wide/2.0
	map_close.offset_top=view.y/2.0+bigmap.offset_top+8.0
	map_close.offset_bottom=map_close.offset_top+46.0
	var nav_w := minf(view.x - 40.0, maxf(wide, 1060.0))
	map_nav.offset_left=-nav_w/2.0
	map_nav.offset_right=nav_w/2.0
	map_nav.offset_bottom=bigmap.offset_top-8.0
	map_nav.offset_top=map_nav.offset_bottom-nav_h

func _settle_map_legend() -> void:
	await get_tree().process_frame
	if not bigmap.visible:
		return
	map_legend.size=Vector2(minf(980.0, root.get_viewport_rect().size.x-40.0),0.0)

func toggle_map() -> void:
	if skill_panel.visible:
		return
	if is_instance_valid(game.shared_presence):
		game.shared_presence.close_social_panel()
	windows.close()
	_show_map(not bigmap.visible)
	help_panel.visible = false

func toggle_help() -> void:
	if is_instance_valid(game.shared_presence):
		game.shared_presence.close_social_panel()
	# Help lives in hud_root, title/select screens are later root children:
	# raise it or it opens invisibly behind the title card.
	if help_panel.get_parent() != root:
		help_panel.reparent(root)
	root.move_child(help_panel, -1)
	help_panel.visible = not help_panel.visible
	if help_panel.visible:
		touch.release()
		get_viewport().gui_release_focus()
		if game.persistent_realm:
			_size_realm_cards()
		else:
			solo_help_scroll.scroll_vertical = 0
			_size_solo_help()
	_show_map(false)

## Screenshot mode (wave 76): Alt+Z hides every gameplay surface so the
## world can be looked at / captured clean. hud_root carries frames,
## minimap, hotbar, windows and dialog; help is reparented to root and
## touch is re-asserted in refresh(), so both are gated explicitly.
## The chat dock is its own CanvasLayer (world_chat_ui, layer 20), so
## it is flipped through shared presence. Session-only, no save change;
## window/dialog state persists invisibly and Esc still closes it.
func toggle_hud() -> void:
	hud_hidden = not hud_hidden
	hud_root.visible = not hud_hidden
	if hud_hidden:
		help_panel.visible = false
		touch.visible = false
	var presence: Node = game.shared_presence
	if is_instance_valid(presence) and is_instance_valid(presence.chat_ui):
		presence.chat_ui.visible = not hud_hidden

## Wave 79: Alt+V toggles nameplates only, independent of Alt+Z above,
## so a screenshot can keep names or drop both. Hiding sweeps every
## plate now; showing restores only always-on peer plates at once and
## lets the per-frame writers (foe/ally/town/Chorling) restore theirs
## next frame, so empty/far/following plates never resurrect.
## Session-only, no save change.
func toggle_nameplates() -> void:
	LabelCull.plates_shown = not LabelCull.plates_shown
	for node in get_tree().get_nodes_in_group("nameplate"):
		var plate := node as Label3D
		if plate == null:
			continue
		if not LabelCull.plates_shown:
			plate.visible = false
		elif plate.has_meta("plate_always"):
			plate.visible = true

func _sync_sound_label() -> void:
	if title_sound_button != null:
		title_sound_button.text = "Sound: Off" if float(game.options.volume) <= 0.0 else "Sound: On"

func toggle_sound() -> void:
	if float(game.options.volume) > 0.0:
		pre_mute_volume = float(game.options.volume)
		game.set_audio_option("volume", 0.0)
	else:
		game.set_audio_option("volume", pre_mute_volume if pre_mute_volume > 0.0 else 0.7)
	_sync_sound_label()

## A short scene: pages of [speaker, line] turned with Continue. `after` runs
## only when the last page is closed, so a scene left early is simply replayed.
var _scene_pages: Array = []
var _scene_after := Callable()

func show_scene(scene: Array, after: Callable) -> void:
	_next_page(scene.duplicate(), after)

func _next_page(rest: Array, after: Callable) -> void:
	var page: Array = rest.pop_front()
	show_dialog(str(page[0]), str(page[1]))
	_scene_pages = rest
	_scene_after = after

func advance_dialog() -> void:
	if not _scene_pages.is_empty():
		_next_page(_scene_pages, _scene_after)
		return
	dialog_panel.visible = false
	var after := _scene_after
	_scene_after = Callable()
	if after.is_valid():
		after.call()

func show_dialog(who: String, text: String) -> void:
	_scene_pages = []
	_scene_after = Callable()
	dialog_name.text = who
	dialog_portrait.texture=Hero.portrait("sage") if who=="Elder Wren" else _art("journal","nav")
	for npc in Items.NPCS.values():
		if npc.name==who and not str(npc.sheet).is_empty():
			dialog_portrait.texture=Hero.portrait(npc.sheet)
			break
	dialog_portrait.visible=dialog_portrait.texture!=null
	dialog_label.text = text
	dialog_label.custom_minimum_size.x=clampf(root.get_viewport_rect().size.x-100.0,220.0,570.0)
	dialog_label.add_theme_font_size_override("font_size",20 if touch.active else 18)
	dialog_scroll.custom_minimum_size.x=dialog_label.custom_minimum_size.x+18.0
	var line_count:=maxi(1,ceili(float(text.length())/maxf(16.0,dialog_label.custom_minimum_size.x/10.0))+text.count("\n"))
	dialog_scroll.custom_minimum_size.y=clampf(float(line_count)*(30.0 if touch.active else 27.0),42.0,maxf(80.0,root.get_viewport_rect().size.y*.40))
	dialog_scroll.scroll_vertical=0
	dialog_continue.text="Continue" if touch.active else "Continue  [E]"
	dialog_continue.custom_minimum_size.y=52 if touch.active else 46
	touch.release()
	dialog_panel.visible = true

func add_line(text: String) -> void:
	lines.append({"text": text, "age": 0.0})
	if lines.size() > 5:
		lines.pop_front()
	# Always buffered above, so the solo label resumes with recent lines
	# if the chat dock detaches; forwarded live while it is attached.
	if system_sink.is_valid():
		system_sink.call(text)

func toast(text: String) -> void:
	toast_label.text = text
	toast_time = 1.4

func banner(title: String, sub: String) -> void:
	banner_title.text = title
	banner_sub.text = sub
	banner_time = 3.0

func _refresh_weather() -> void:
	var w: Dictionary = Weather.INFO[game.player.local_weather()]
	weather_title.text = w.name
	_label_ink(weather_title, w.color)
	var f: Dictionary = game.flags
	var extra := "Murmurs %d/%d" % [f.murmurs.size(), Data.MURMURS.size()]
	if Data.CHORLINGS.has(f.companion):
		extra += "\n%s walks with you (P)" % game.chorling_name(f.companion)
	weather_tip.text = "%s\n%s" % [w.tip, extra]

func hurt_flash() -> void:
	hurt = 0.55

func zone_at(p: Vector3) -> String:
	return game.zone_at(p)

const TEXT_POLL := 0.1
var text_wait := 0.0
var quest_now: Array = []
var side_now: Array = []
var prompt_now := ""
var prompt_held := false

## Wave 74: target-of-target. A foe's victim is the player or a recruited
## companion (game.frogs()); naming it tells a new player whether to dodge,
## heal themselves, or pull the foe off a companion.
func target_of_line(foe: Node) -> String:
	var victim: Node = foe.get("target")
	if victim == null or not is_instance_valid(victim) or not victim.get("alive"):
		return "Not hunting anyone yet"
	if victim == game.player:
		return "Hunting you"
	var victim_name := str(victim.get("title"))
	return "Hunting %s" % (victim_name if victim_name != "" else "your companion")

func refresh(delta: float) -> void:
	var view := root.get_viewport_rect().size
	# Title/character selection work in portrait; ask for landscape only during gameplay.
	turn_card.visible = touch.active and game.started and view.y > view.x and not (windows.visible and windows.mode=="campaign_epilogue")
	var p: Node = game.player
	hurt = maxf(0.0, hurt - delta * 1.8)
	var low := 0.0
	if game.started and p.alive and p.hp < p.max_hp * 0.3:
		low = 0.35 if access_motion else 0.35 + sin(Time.get_ticks_msec() / 180.0) * 0.12
	var vignette_strength: float = low if access_motion else maxf(hurt,low)
	vignette.material.set_shader_parameter("strength", vignette_strength)
	# QA 2026-12-22: a strength-0 fullscreen shader rect and an
	# alpha-0 banner still issue canvas draws every frame; hide
	# both while inactive (zero visual change, HUD is the Lite
	# draw-budget term).
	vignette.visible = vignette_strength > 0.001
	var social_open: bool = is_instance_valid(game.shared_presence) and game.shared_presence.social_panel_open()
	touch.visible = touch.active and game.started and not hud_hidden and not (blocking() or windows.visible or bigmap.visible or help_panel.visible or social_open)
	if not game.started:
		return
	dimmer.visible = windows.visible or skill_panel.visible or bigmap.visible or help_panel.visible or social_open
	# The centered Shared Grove board is on a higher canvas. Its backdrop
	# owns pointer input outside the board so the local dock cannot open
	# another menu underneath it.
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP if social_open else Control.MOUSE_FILTER_IGNORE
	right_box.pivot_offset = Vector2(right_box.size.x, 0)
	var c: Dictionary = Data.CLASSES[p.class_id]
	me_name.text = game.hero_name()
	level_label.text = str(p.level)
	coin_label.text = str(game.flags.coins)
	_label_ink(me_name, Data.COLORS[p.element])
	_set_bar(hp_bar, p.hp, p.max_hp, "%d / %d%s" % [ceili(p.hp), int(p.max_hp), "   +%d" % ceili(p.shield) if p.shield > 0 else ""])
	_set_bar(mp_bar, p.mana, p.max_mana, "%s %d / %d" % [c.resource, int(p.mana), int(p.max_mana)])
	me_status.text = VitalsLine.status_line(p.statuses, p.buff_time)
	me_status.visible = me_status.text != ""
	if game.persistent_realm:
		_set_bar(xp_bar, p.xp, game.realm_next_level_xp, "Realm XP %d / %d" % [p.xp, game.realm_next_level_xp])
	elif p.level >= SkillPanel.Skills.LEVEL_CAP:
		_set_bar(xp_bar, 1, 1, "Level %d  -  maximum" % p.level)
	else:
		_set_bar(xp_bar, p.xp, p.xp_needed(), "XP %d / %d" % [p.xp, p.xp_needed()])
	var free: int = SkillPanel.Skills.points(p.build(), p.level)
	points_label.text = "%d skill point%s  -  %s" % [free, "" if free == 1 else "s", "open the menu" if touch.active else ("press View" if is_instance_valid(game.gamepad) and game.gamepad.pad_active else "press K")] if free > 0 and prompt.text == "" and not tooltip.visible and not blocking() and not bigmap.visible and not windows.visible and not help_panel.visible else ""
	points_label.visible = not game.persistent_realm and points_label.text != ""
	_refresh_weather()
	var party: Array = game.allies.filter(func(a): return a.recruited)
	for i in party_frames.size():
		var f: Dictionary = party_frames[i]
		f.panel.visible = i < party.size()
		if i < party.size():
			var a: Node = party[i]
			f.face.texture = Hero.portrait(a.class_id)
			var ally_state: String = PartyRoster.ally_state(a.hp, a.max_hp, a.alive)
			f.name.text = "%s  Lv%d  -  %s%s" % [a.title, a.level, Data.companion_def(a.class_id).role, "  — low" if ally_state == "low" else ""]
			_label_ink(f.name, Color("ff7a5c") if ally_state == "low" else (Color("9a8f8f") if ally_state == "down" else Color.WHITE))
			_set_bar(f.hp, a.hp if a.alive else 0.0, a.max_hp, ("%d" % ceili(a.hp)) if a.alive else "DOWN")
	var presence: Variant = game.get("shared_presence")
	var rows: Array = []
	if is_instance_valid(presence):
		var peers: Dictionary = presence.get("peers") if presence.get("peers") is Dictionary else {}
		rows = PartyRoster.rows(presence.get("party_members"), str(presence.get("peer_id")), str(presence.get("party_leader_id")), peers.keys())
	roster_panel.visible = not rows.is_empty()
	# Wave 92: banner label for every member (silent sync included);
	# Set/Clear buttons leader-only on a party_banner_v1 server.
	var banner_text := ""
	if roster_panel.visible and is_instance_valid(presence):
		banner_text = PartyRoster.banner_line(str(presence.get("party_banner")), str(presence.get("party_banner_by")))
	roster_banner_label.text = banner_text
	roster_banner_label.visible = banner_text != ""
	var banner_leader: bool = roster_panel.visible and is_instance_valid(presence) and str(presence.get("peer_id")) != "" and str(presence.get("peer_id")) == str(presence.get("party_leader_id")) and bool(presence.get("banner_enabled"))
	banner_btn_row.visible = banner_leader
	if banner_leader:
		banner_clear_btn.disabled = banner_text == ""
	# Wave 86: only the leader can start a ready check, and only
	# when the server speaks ready_check_v1.
	ready_check_btn.visible = roster_panel.visible and is_instance_valid(presence) and str(presence.get("peer_id")) != "" and str(presence.get("peer_id")) == str(presence.get("party_leader_id")) and bool(presence.get("ready_check_enabled"))
	# Wave 88: loot sharing controls, leader only, loot server only.
	var loot_leader: bool = roster_panel.visible and is_instance_valid(presence) and str(presence.get("peer_id")) != "" and str(presence.get("peer_id")) == str(presence.get("party_leader_id")) and bool(presence.get("loot_enabled"))
	loot_rule_box.visible = loot_leader
	if loot_leader:
		var rule := str(presence.get("party_loot_rule"))
		loot_rule_label.text = "Loot sharing: " + str({"free_for_all": "Free-for-all", "round_robin": "Round-robin", "need_greed": "Need-Greed"}.get(rule, rule))
		for loot_btn in loot_rule_btns:
			loot_btn.disabled = str(loot_btn.get_meta("loot_choice")) == str({"free_for_all": "free", "round_robin": "round", "need_greed": "needgreed"}.get(rule, ""))
		loot_next_btn.visible = rule == "round_robin"
	for i in roster_rows.size():
		var row_btn: Button = roster_rows[i]
		if rows.size() > roster_rows.size() and i == roster_rows.size() - 1:
			row_btn.visible = true
			row_btn.disabled = true
			row_btn.text = "+%d more in party" % (rows.size() - i)
			row_btn.set_meta("member_id", "")
			_apply_roster_row_ink(row_btn, "away")
		elif i < rows.size():
			row_btn.visible = true
			row_btn.disabled = false
			var following: bool = game.player.follow_id == rows[i].id and rows[i].id != ""
			row_btn.text = rows[i].text + ("  · following" if following else "")
			row_btn.set_meta("member_id", rows[i].id)
			row_btn.set_meta("member_name", rows[i].name)
			_apply_roster_row_ink(row_btn, str(rows[i].tone))
		else:
			row_btn.visible = false
	# Quest and prompt text walk long story chains: poll them like the minimap.
	# A zero delta is an explicit redraw and always polls.
	text_wait -= delta
	var poll_text := text_wait <= 0.0 or delta <= 0.0
	if poll_text:
		text_wait = TEXT_POLL
		if game.persistent_realm:
			quest_now = ["Account Realm", "Shared ledger: /gear · Party: /invite. Local campaign remains separate.", p.global_position]
			side_now = []
		else:
			quest_now = game.quest_info()
			var main_ids: Array = preload("res://scripts/story_chain.gd").MAIN_QUESTS
			side_now = game.town.active_quests().map(func(id): return "%s%s%s" % ["(done) " if game.town.can_finish(id) else "", "Main: " if id in main_ids else "", game.town.objective(id)])
			game.town.poll_bring_ticks()
	var q: Array = quest_now
	quest_title.text = q[0]
	quest_text.text = "%s\n%s" % [q[1], Minimap.compass(p.global_position, q[2])]
	var side: Array = side_now
	var profile: String = str(game.options.get("hud_profile","adaptive"))
	var full := profile == "full"
	if full and not touch.active:
		bag_label.text = "\n".join(side)
	elif not side.is_empty():
		# Side quests were invisible unless HUD detail was "full"; a one-line
		# hint keeps them findable (tracker click/tap opens the journal).
		var ready := side.filter(func(line): return str(line).begins_with("(done) ")).size()
		var mains := side.filter(func(line): return str(line).contains("Main: ")).size()
		var extra := side.size() - mains
		var parts := PackedStringArray()
		if mains > 0:
			parts.append("%d main task%s" % [mains, "" if mains == 1 else "s"])
		if extra > 0:
			parts.append("+%d side quest%s" % [extra, "" if extra == 1 else "s"])
		bag_label.text = "%s%s — %s for journal" % [", ".join(parts), " (%d ready)" % ready if ready > 0 else "", "tap" if touch.active else "click"]
	# Keep essential navigation and interaction available; declutter secondary text.
	hud_combat_poll -= delta
	if hud_combat_poll <= 0.0:
		hud_combat_poll = .25
		hud_combat = game.in_combat() or game.target != null
	var immersive := profile == "immersive" and not hud_combat
	bag_label.visible = not side.is_empty()
	objective_panel.visible = not immersive
	location_panel.visible = not immersive
	dock.visible = not touch.active and not immersive and not social_open and not game.persistent_realm
	corner_box.visible = not touch.active and not social_open
	# Fresh lines (quest accepted, loot, rewards) must be seen even on
	# the default adaptive HUD / touch / narrow windows; the label hides
	# again once they age out. Immersive stays decluttered by choice,
	# and the chat dock still owns the log in shared world.
	var fresh_log := lines.any(func(line): return float(line.age) < 9.0)
	log_label.visible = not immersive and not system_sink.is_valid() and (fresh_log or (not touch.active and (full or hud_combat) and view.x >= 960.0))
	weather_tip.visible = full and not touch.active and view.x >= 960.0
	# Streaming or teardown can invalidate a tracked target between frames.
	if not is_instance_valid(game.target):game.target=null
	var t: Node = game.target
	target_panel.visible = t != null
	if t != null:
		target_name.text = "%s   Lv %d" % [t.title, t.level]
		_set_bar(target_bar, t.hp, t.max_hp, "%d / %d" % [ceili(t.hp), int(t.max_hp)])
		var info := "Weak: %s" % Data.ELEMENT_NAMES.get(t.weak, t.weak.capitalize())
		if Data.ENEMIES.get(t.kind, {}).has("rule"):
			info = "%s\n%s" % [Data.ENEMIES[t.kind].rule, info]
		if t.element != "none":
			info += "    Resists: %s" % Data.ELEMENT_NAMES.get(t.element, t.element.capitalize())
		if not t.statuses.is_empty():
			info += "    [%s]" % VitalsLine.status_line(t.statuses, 0.0)
		target_info.text = info
		_label_ink(target_info, Data.COLORS.get(t.weak, Color.WHITE))
		target_of.text = target_of_line(t)
		_label_ink(target_of, Color("ff8a7a") if target_of.text == "Hunting you" else CREAM)
	# QA 2026-12-22: empty cooldown labels / zero-height shades stay
	# visible=false while ready (canvas draws are the Lite term).
	var abilities: Array[Dictionary] = p.ability_snapshot((1 << slots.size()) - 1)
	for i in slots.size():
		var a: Dictionary = abilities[i]
		var s: Dictionary = slots[i]
		if a.is_empty():
			continue
		var left: float = p.cooldowns[i]
		s.cool.text = ("%d" % ceili(left)) if left > 0.05 else ""
		s.cool.visible = left > 0.05
		s.shade.size = Vector2(s.px - 8.0, (s.px - 8.0) * clampf(left / a.cd, 0.0, 1.0))
		s.shade.visible = left > 0.05
		var state: String = "ready" if p.mana >= a.cost else "poor"
		s.style = state # dock chrome reads this per redraw
	for i in 3:
		var ids: Array = [["potion_red", "stew"], ["potion_blue", "stew"], ["tonic"]][i]
		var have := 0
		for id in ids:
			have += Items.count(game.flags, id)
		var s: Dictionary = quick_slots[i]
		s.number.text = str(have)
		s.icon.modulate.a = 1.0 if have > 0 else 0.3
		s.shade.size = Vector2(s.px - 8.0, (s.px - 8.0) * clampf(game.town.use_cd / 5.0, 0.0, 1.0))
		s.shade.visible = game.town.use_cd > 0.05
		# Potion slots show seconds like ability slots (Wave 48): a shade
		# alone cannot tell 1s from 4s on the shared 5s drink cooldown.
		s.cool.text = ("%d" % ceili(game.town.use_cd)) if game.town.use_cd > 0.05 else ""
		s.cool.visible = game.town.use_cd > 0.05
	dodge_label.text = "Space  dodge " + ("ready" if p.dodge_cd <= 0.0 else "%.1f" % p.dodge_cd)
	if windows.visible:
		prompt_now = ""
		prompt_held = true     # ask again on the first frame after the window closes
	elif poll_text or prompt_held:
		prompt_held = false
		prompt_now = game.nearby_prompt()
	prompt.text = prompt_now
	var pad: bool = is_instance_valid(game.gamepad) and game.gamepad.pad_active
	if touch.active:
		prompt.text = prompt.text.replace("[E]  ", "")
	elif pad:
		prompt.text = prompt.text.replace("[E]", "(A)")
		dodge_label.text = dodge_label.text.replace("Space", "(B)")
	# Low health (Wave 46): the vignette pulses but never said to drink.
	# The prompt panel teaches the right input for this device, only
	# while a drink is in the bag and off cooldown; a real nearby
	# prompt still wins, and this outranks the onboarding hint.
	if prompt.text == "" and not blocking() and not windows.visible and not bigmap.visible and not help_panel.visible:
		var drinks: int = Items.count(game.flags, "potion_red") + Items.count(game.flags, "stew")
		var drink_action: String = "tap the red potion button" if touch.active else ("press " + game.gamepad.QUICK_GLYPHS[0] if pad else "press R")
		prompt.text = VitalsLine.low_hp_line(p.hp, p.max_hp, p.alive, drinks, game.town.use_cd <= 0.0, hud_combat, drink_action)
		if prompt.text != "":
			points_label.text = ""  # same spot as the prompt panel; health wins
			points_label.visible = false
	if prompt.text == "" and not blocking() and not windows.visible and not bigmap.visible and not help_panel.visible:
		prompt.text = ("Touch stick moves · Map and ? controls" if touch.active else "WASD moves · E uses · H controls") if game.persistent_realm else onboarding_hint(bool(game.flags.get("talked", false)), int(game.flags.get("kills", 0)), touch.active, pad)
	help_keys.visible = game.persistent_realm or not pad
	help_pad.visible = pad and not game.persistent_realm
	for i in slots.size():
		slots[i].cap.text = game.gamepad.SLOT_GLYPHS[i] if pad else slots[i].key
	for i in quick_slots.size():
		quick_slots[i].cap.text = game.gamepad.QUICK_GLYPHS[i] if pad else quick_slots[i].key
	if dialog_panel.visible and not touch.active:
		dialog_continue.text = "Continue  (A)" if pad else "Continue  [E]"
	prompt_panel.visible = prompt.text != "" and not blocking()
	toast_time -= delta
	toast_panel.visible = toast_time > 0.0
	banner_time -= delta
	# Death plaque (Wave 45): while down, the banner counts the wait
	# down live instead of sitting static; on waking it clears at once
	# so no stale "in 1s" lingers (a zone banner may still follow).
	if not p.alive:
		death_plaque = true
		banner_title.text = "Knocked out"
		banner_sub.text = DeathPlaque.line(game.death_timer)
		banner_time = maxf(banner_time, 1.0)
	elif death_plaque:
		death_plaque = false
		banner_time = 0.0
	banner_box.modulate.a = float(banner_time>0.0) if access_motion else clampf(banner_time, 0.0, 1.0)
	banner_box.visible = banner_time > 0.0
	var shown: Array = []
	for line in lines:
		line.age += delta
		if line.age < 9.0:
			shown.append(line.text)
	log_label.text = "\n".join(shown)
	var z := zone_at(p.global_position)
	if z != zone:
		if z=="Rootside Refuge":
			# The zone plaque and route toast already announce this small settlement.
			# Keep its service signs and interaction prompts unobscured.
			banner_time=0.0
			banner_box.modulate.a=0.0
		elif zone != "" and not blocking():
			var lv: int = game.ZONE_LEVEL.get(z, 0)
			banner(z, Weather.INFO[p.local_weather()].name + ("   -   level %d" % lv if lv > 1 else ""))
		zone = z
		zone_label.text = z
		_label_ink(zone_label, REGION_ACCENTS.get(z, CREAM))
	if is_instance_valid(dock_chrome_back):
		dock_chrome_back.queue_redraw()
		dock_chrome_front.queue_redraw()
		corner_chrome.queue_redraw()
	map_refresh_time -= delta
	if map_refresh_time <= 0.0:
		map_refresh_time = .10
		minimap.queue_redraw()
		if bigmap.visible:
			bigmap.queue_redraw()
