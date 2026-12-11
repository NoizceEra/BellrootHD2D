extends PanelContainer
## The Hero and Skills pages: abilities, the talent trees, and stats, attributes and proficiency. Pauses the game.

const Data := preload("res://scripts/data.gd")
const Skills := preload("res://scripts/skills.gd")
const SkillArt := preload("res://scripts/skill_art.gd")
const Items := preload("res://scripts/items.gd")
const Graphs := preload("res://scripts/graphs.gd")
const Mastery := preload("res://scripts/mastery.gd")
const Paths := preload("res://scripts/paths.gd")
const CallingTraits := preload("res://scripts/calling_traits.gd")
const BranchMastery := preload("res://scripts/branch_mastery.gd")
const Look := preload("res://scripts/look.gd")
const Hero := preload("res://scripts/hero.gd")

const TALENT_ICONS := {"power": "k_strike", "precision": "k_arrow", "execute": "k_blast", "vigor": "k_heal", "ward": "k_shield",
	"second_wind": "k_party_heal", "focus": "k_resonance", "haste": "k_chain", "fleet": "k_dash",
	"disciplined_force": "k_strike", "wide_pressure": "k_blast", "deep_wells": "k_resonance",
	"field_aid": "k_party_heal", "far_signal": "k_arrow", "quick_footwork": "k_dash"}
const PATH_TONES := {"Fury": Color("ff8a5a"), "Guard": Color("8ab4ff"), "Flow": Color("6ae8b0")}

var hud: CanvasLayer
var game: Node
var tab := 0
var picked := "0"
var talent := "power"
var pledge := ""   # advancement awaiting its second tap
var reclassing := false
var kit := ""      # whose skills are listed; "" is the starting kit
var ability_section := "browse"
var character_section := "overview"
var talent_path := "Fury"
var scroll_box := ScrollContainer.new()
var body := VBoxContainer.new()
var attribute_labels:Dictionary={}
var attribute_buttons:Dictionary={}
var attribute_meters:Dictionary={}
var attribute_free:Label
var attribute_hp:Label
var attribute_power:Label
var attribute_refresh_pending:=false
func _change_attribute(id:String,delta:int)->void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.('attribute')")
	if not game.change_build(func():return Skills.add_attr(game.player.build(),game.player.level,id,delta),true):
		return
	_refresh_attributes()
func _refresh_attributes()->void:
	var p:Node=game.player
	var b:Dictionary=p.build()
	var free:=Skills.attr_points(b,p.level)
	attribute_free.text="Attributes     %d to spend" % free
	attribute_free.modulate=Color.WHITE
	attribute_hp.text="%d HP" % p.max_hp
	attribute_power.text="x%.2f dmg" % p.power()
	var most:=10
	for id in Skills.ATTRS:
		most=maxi(most,Skills.attr(b,id)+free)
	for id in Skills.ATTRS:
		var value:=Skills.attr(b,id)
		attribute_labels[id].text=str(value)
		attribute_buttons[id][0].disabled=value<=0
		attribute_buttons[id][1].disabled=free<=0
		# Existing lightweight meter is updated by its own setter below.
		attribute_meters[id].set("value",float(value)/most)
		attribute_meters[id].queue_redraw()


func _ready() -> void:
	add_child(scroll_box)
	scroll_box.add_child(body)
	get_viewport().size_changed.connect(func():
		if visible:
			hud.fit.call_deferred(scroll_box, body))
	body.add_theme_constant_override("separation", 8)

var redraw_count:=0
var redraw_pending:=false
func open(initial_tab:int=-1) -> void:
	if initial_tab>=0:
		tab=initial_tab
		pledge=""
		reclassing=false
	redraw_pending=false
	visible = true
	redraw()

func request_redraw()->void:
	if redraw_pending:
		return
	redraw_pending=true
	_flush_redraw.call_deferred()

func _flush_redraw()->void:
	if not redraw_pending:
		return
	redraw_pending=false
	if visible:
		redraw()

# Direct scripted callers (QA/preview) may request synchronous rendering.
# Actual button/menu navigation uses deferred coalescing.
func show_tab(i:int,defer_update:=false)->void:
	if defer_update and tab==i and visible and not reclassing and pledge=="":
		return
	tab=i
	pledge=""
	reclassing=false
	if defer_update:
		request_redraw()
	else:
		redraw_pending=false
		redraw()

func show_kit(id:String,defer_update:=false)->void:
	kit="" if id==game.player.class_id else id
	picked="0" if kit=="" else kit+":0"
	if defer_update:
		request_redraw()
	else:
		redraw_pending=false
		redraw()

func _row(parent: Node, gap := 8) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", gap)
	parent.add_child(r)
	return r

func _col(parent: Node, width := 0.0, gap := 6) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", gap)
	c.custom_minimum_size.x = width
	parent.add_child(c)
	return c

## Use vertical, scrollable content on narrow screens instead of a scaled-down 900px layout.
func _narrow() -> bool:
	return hud.touch.active or hud.root.get_viewport_rect().size.x < 850.0

func _content_columns(parent: Node, gap := 14) -> Container:
	return _col(parent, 0.0, gap) if _narrow() else _row(parent, gap)

func _text(parent: Node, text: String, size := 14, color := Color.WHITE, width := 0.0) -> Label:
	var l: Label = hud._label(parent, text, maxi(size,15) if hud.touch.active else size, color)
	if width > 0.0:
		l.custom_minimum_size.x = width
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _btn(parent: Node, text: String, action: Callable, width: float, enabled := true, lit := false) -> Button:
	var b: Button = hud._button(parent, text, action, width)
	b.custom_minimum_size.y = 48 if hud.touch.active else 36
	b.add_theme_font_size_override("font_size", 15)
	b.disabled = not enabled
	if lit:
		b.add_theme_stylebox_override("normal", hud._frame("button_pressed", 8))
		b.add_theme_font_override("font", hud.title_font)
	return b

## A square tile with a tinted icon, used for abilities, talents and equipment.
func _tile(parent: Node, px: float, icon: String, tint: Color, action: Callable, lit := false, dim := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_ALL
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("b98a42")
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(5)
	b.add_theme_stylebox_override("focus", focus)
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, hud._frame("slot_hover" if lit or state == "hover" else ("slot_off" if dim else "slot"), 4))
	parent.add_child(b)
	var pic: TextureRect = hud.picture(icon, px - 20)
	pic.position = Vector2(10, 8)
	pic.size = Vector2(px - 20, px - 20)
	pic.modulate = (Color(1, 1, 1, 0.35) if dim else Color.WHITE) if icon.begins_with("skill_") else (Color(tint, 0.35) if dim else tint)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(pic)
	b.pressed.connect(func():
		game.sfx.play("ui")
		action.call())
	return b

## Applies a build change, then redraws.
func _apply(change: Callable) -> void:
	if game.change_build(change):
		request_redraw()

func redraw() -> void:
	redraw_count+=1
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.('menu:"+str(tab)+"')")
	attribute_labels.clear()
	attribute_buttons.clear()
	attribute_meters.clear()
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var p: Node = game.player
	var build: Dictionary = p.build()
	var left := Skills.points(build, p.level)
	hud.nav_bar(body, "hero" if tab == 2 else "skills")
	var head: Container = _row(body, 10) if hud.touch.active or not _narrow() else _col(body, 0.0, 6)
	var tabs: Node = _row(body, 6) if _narrow() else head
	var path: Dictionary = p.path()
	var who := _col(head, 145.0 if hud.touch.active else 220.0, 0)
	hud._heading(who, "%s  -  level %d" % [p.title, p.level], 20, Data.COLORS[p.element])
	_text(who, Data.CLASSES[p.class_id].title if path.is_empty() else path.name, 12, Color("c8c4dc") if path.is_empty() else Color("ffd84a"))
	if not hud.touch.active:
		var xp := _col(head, 150.0, 1)
		var capped: bool = p.level >= Skills.LEVEL_CAP
		_text(xp, "Maximum level" if capped else "XP %d / %d" % [p.xp, p.xp_needed()], 12, Color("ffd84a"))
		Graphs.meter(xp, 1.0 if capped else float(p.xp) / p.xp_needed(), Color("e8b84a"), 150.0, 8.0)
	_text(head, "Skill points: %d" % left, 17, Color("ffd84a") if left > 0 else Color("a8a4bc")).custom_minimum_size.x = 130
	_btn(tabs, "Abilities", func(): show_tab(0,true), 95.0, true, tab == 0)
	_btn(tabs, "Talents", func(): show_tab(1,true), 90.0, true, tab == 1)
	_btn(tabs, "Paths", func(): show_tab(3,true), 80.0, true, tab == 3)
	if not hud.touch.active:
		_btn(tabs, "Character", func(): show_tab(2,true), 105.0, true, tab == 2)
	if tab == 0:
		_abilities(build, p.level)
	elif tab == 1:
		_talents(build, p.level)
	elif tab == 3:
		_paths(build, p.level)
	else:
		_character(build, p.level)
	if _narrow():
		_text(body, "Respec refunds skills and talents. Your class stays." if tab == 3 else "Respec is available outside combat.", 13, Color("a8a4bc"), minf(480.0, hud.root.get_viewport_rect().size.x - 120.0))
	var foot := _row(body, 12)
	if not _narrow():
		_text(foot, "Respec refunds skills and talents. Your class stays." if tab == 3 else "Changes are free to undo with Respec, but not during combat.", 13, Color("a8a4bc")).custom_minimum_size.x = 520
	_btn(foot, "Respec", func():
		game.respec()
		request_redraw(), 110.0, Skills.spent(build) > 0)
	_btn(foot, "Close" if hud.touch.active else "Close  [K]", func(): hud.toggle_skills(), 130.0)
	hud.fit.call_deferred(scroll_box, body)

# ---------- abilities ----------

func _ability_tile(parent: Node, id: String, px: float, build: Dictionary, level: int) -> Button:
	var cls: String = game.player.class_id
	var owner_class := Skills.origin(cls, id)
	var a := Skills.base(cls, id)
	var locked := level < Skills.unlock_level(id) or not Skills.knows(build, id)
	var tile := _tile(parent, px, SkillArt.key(cls, id), Data.COLORS[Data.CLASSES[owner_class].element].lightened(0.25), func():
		picked = id
		if hud.touch.active:
			ability_section="inspect"
			scroll_box.scroll_vertical=0
		kit = "" if owner_class == cls else owner_class
		request_redraw(), picked == id, locked)
	tile.tooltip_text = "%s\n%s\n%s" % [str(a.name), str(a.tip), "Locked until level %d or learned" % Skills.unlock_level(id) if locked else "Select for stats, ranks and loadout"]
	return tile

func _abilities(build: Dictionary, level: int) -> void:
	var cls: String = game.player.class_id
	if kit == cls:
		kit = ""
	if Skills.origin(cls, picked) != (cls if kit == "" else kit):
		picked = "0" if kit == "" else kit + ":0"
	if hud.touch.active:
		var sections:=_row(body,5)
		for entry in [["browse","Browse skills"],["inspect","Selected skill"]]:
			var dest:String=entry[0]
			hud._nav_button(sections,entry[1],func():
				ability_section=dest
				scroll_box.scroll_vertical=0
				request_redraw(),ability_section==dest,130.0)
		if ability_section=="inspect":
			_ability_detail(_col(body,0.0,6),build,level)
			return
	var kits: Container = _row(body, 5)
	if _narrow():
		var small_kits := GridContainer.new()
		small_kits.columns = 3
		small_kits.add_theme_constant_override("h_separation", 6)
		small_kits.add_theme_constant_override("v_separation", 6)
		body.remove_child(kits)
		kits.queue_free()
		body.add_child(small_kits)
		kits = small_kits
	_text(kits, "Skills from", 13).custom_minimum_size.x = 80
	for other in Data.CLASSES:
		_btn(kits, Data.CLASSES[other].title, func(): show_kit(other,true), 126.0 if _narrow() else 150.0, true, other == (cls if kit == "" else kit))
	var cols := _content_columns(body, 18)
	var list := _col(cols, 380.0, 6)
	hud._heading(list, "Equipped abilities · slots 1–6", 17)
	var bar := _row(list, 5)
	for slot in Skills.SLOT_COUNT:
		if build.loadout[slot] == "":
			_btn(bar, "%d +" % (slot + 1), func(): pass, 48.0, false)
		else:
			var t := _ability_tile(bar, build.loadout[slot], 48.0, build, level)
			hud._heading(t, str(slot + 1), 13, Color("ffe08a")).position = Vector2(5, 0)
	hud.divider(list)
	var grid := _skill_grid(list)
	var basic_ids: Array = [0, 1, 2, 3, 4, 5]
	if kit == "":
		basic_ids.append_array([Paths.EXTRA_BASE_FIRST, Paths.EXTRA_BASE_FIRST + 1])
	for i in basic_ids:
		var id := str(i) if kit == "" else "%s:%d" % [kit, i]
		_ability_cell(grid, cls, id, build, level)
	if kit == "":
		var advanced := Paths.earned_skills(cls, build)
		if not advanced.is_empty():
			hud.divider(list)
			hud._heading(list, "Advancement Skills", 16, Color("ffe9a8"))
			var path_grid := _skill_grid(list)
			for id in advanced:
				_ability_cell(path_grid, cls, id, build, level)
		elif level >= Paths.LEVEL:
			_text(list, "Choose a path to unlock its four skills.", 13, Color("a8a4bc"), 366.0)
	if not hud.touch.active:
		_ability_detail(_col(cols, minf(470.0, hud.root.get_viewport_rect().size.x - 120.0) if _narrow() else 470.0, 4), build, level)

func _skill_grid(parent: Node) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 4)
	parent.add_child(grid)
	return grid

func _ability_cell(grid: GridContainer, cls: String, id: String, build: Dictionary, level: int) -> void:
	var a := Skills.base(cls, id)
	var slot: int = build.loadout.find(id)
	var cell := _col(grid, 121.0, 1)
	var t := _ability_tile(cell, id, 62.0, build, level)
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.tooltip_text = "%s\n%s\n%s" % [str(a.name), str(a.tip), "Equipped in slot %d" % (slot + 1) if slot >= 0 else "Select to inspect and equip"]
	if slot >= 0:
		hud._heading(t, str(slot + 1), 13, Color("ffe08a")).position = Vector2(5, 0)
	_text(cell, a.name, 12, Color.WHITE, 121.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if level < Skills.unlock_level(id) or not Skills.knows(build, id):
		var why := "Level %d" % Skills.unlock_level(id) if level < Skills.unlock_level(id) else "Not learned"
		_text(cell, why, 11, Color("ff9a7a")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		Graphs.pips(cell, int(build.ranks.get(id, 0)), Skills.MAX_RANK).size_flags_horizontal = Control.SIZE_SHRINK_CENTER

## One labelled bar; next previews the upgrade.
func _stat(parent: Node, label: String, value: float, most: float, tone: Color, next := -1.0, unit := "") -> void:
	var r := _row(parent, 8)
	_text(r, label, 13, Color("c8c4dc")).custom_minimum_size.x = 82
	Graphs.meter(r, value / most, tone, 240.0, 11.0, -1.0 if next < 0.0 else next / most)
	var shown := ("%.1f" % value) if unit == "s" else str(roundi(value))
	if next >= 0.0 and absf(next - value) > 0.05:
		shown += " > " + (("%.1f" % next) if unit == "s" else str(roundi(next)))
	_text(r, shown + unit, 13)

func _ability_detail(detail: VBoxContainer, build: Dictionary, level: int) -> void:
	var p: Node = game.player
	var id := picked
	var a: Dictionary = p.scaled(id)
	var locked := level < Skills.unlock_level(id)
	var suited: bool = Skills.WEAPONS[p.weapon()].suits == a.school
	hud._heading(detail, a.name, 19, Color("ffe9a8"))
	_text(detail, a.tip, 13, Color.WHITE, minf(460.0, hud.root.get_viewport_rect().size.x - 125.0) if _narrow() else 460.0)
	_text(detail, "Scales with %s%s" % [Skills.ATTRS[a.school].name, "     Weapon bonus +15%" if suited else ""], 12, Color("8ae89a") if suited else Color("c8c4dc"))
	if a.has("dmg") and a.get("element","")=="ice":
		_text(detail,"Steamveil: hitting a burning foe consumes burn and slows it briefly.",12,Color("a1ded7"),260.0)
	elif a.has("dmg") and a.get("element","")=="wind" and a.kind in ["pull","nova","blast","leap"]:
		_text(detail,"Cinderwind: consumes burn for 16% extra base damage on this hit.",12,Color("ffce93"),260.0)
	# the same skill one rank higher
	var after := {}
	var rank := int(build.ranks.get(id, 0))
	if rank < Skills.MAX_RANK and not locked and Skills.knows(build, id):
		var had: bool = build.ranks.has(id)
		build.ranks[id] = rank + 1
		after = p.scaled(id)
		if had:
			build.ranks[id] = rank
		else:
			build.ranks.erase(id)
	if a.has("dmg"):
		_stat(detail, "Damage", a.dmg * p.power(), maxf(120.0, a.dmg * p.power() * 1.4), Color("ff8a5a"), after.dmg * p.power() if after.has("dmg") else -1.0)
	if a.has("amount"):
		_stat(detail, "Strength", a.amount * p.power(), maxf(160.0, a.amount * p.power() * 1.4), Color("6ae8b0"), after.amount * p.power() if after.has("amount") else -1.0)
	_stat(detail, "Cost", a.cost, 50.0, Color("6aa0ff"))
	_stat(detail, "Cooldown", a.cd, 16.0, Color("c49cff"), after.get("cd", -1.0), "s")
	if a.has("radius"):
		_stat(detail, "Radius", a.radius, 8.0, Color("ffd84a"))
	if a.has("jumps"):
		_stat(detail, "Targets", a.jumps, 8.0, Color("ffd84a"))
	if locked:
		_text(detail, "Unlocks at level %d." % Skills.unlock_level(id), 15, Color("ff9a7a"))
		return
	if not Skills.knows(build, id):
		_btn(detail, "Learn  (1 skill point)", func(): _apply(func(): return Skills.learn(build, level, id)), 300.0, Skills.can_learn(build, level, id))
		return
	_text(detail, "Equip to slot", 13)
	var equip := _row(detail, 5)
	for slot in Skills.SLOT_COUNT:
		_btn(equip, str(slot + 1), func(): _apply(func(): return Skills.equip(build, level, id, slot)), 54.0 if hud.touch.active else 39.0, true, build.loadout[slot] == id)
	var up := _row(detail, 6)
	_text(up, "Rank", 13).custom_minimum_size.x = 40
	Graphs.pips(up, rank, Skills.MAX_RANK).custom_minimum_size.x = 54
	_btn(up, "Upgrade  (1 point)", func(): _apply(func(): return Skills.rank_up(build, level, id)), 200.0, Skills.can_rank(build, level, id))
	_text(detail, "Modifier" if level >= Skills.MOD_LEVEL else "Modifiers unlock at level %d" % Skills.MOD_LEVEL, 13)
	for mod in Skills.KIND_MODS[a.kind]:
		var m: Dictionary = Skills.MODS[mod]
		var affordable: bool = build.mods.has(id) or Skills.points(build, level) > 0
		_btn(detail, "%s  -  %s" % [m.name, m.tip], func(): _apply(func(): return Skills.set_mod(build, level, game.player.class_id, id, mod)),
			416.0, level >= Skills.MOD_LEVEL and affordable, a.mod == mod)

# ---------- talent trees ----------

## Touch nodes only inspect; point spending requires the explicit Add point button.
func inspect_talent(id:String)->void:
	if not hud.touch.active:
		tap_talent(id)
		return
	talent=id
	scroll_box.scroll_vertical=0
	request_redraw()

## Desktop retains the original inspect-then-buy shortcut.
func tap_talent(id: String) -> void:
	var build: Dictionary = game.player.build()
	var level: int = game.player.level
	if talent == id and Skills.can_talent(build, level, id, game.player.class_id):
		_apply(func(): return Skills.add_talent(build, level, id, game.player.class_id))
		return
	talent = id
	if hud.touch.active:
		scroll_box.scroll_vertical=0
	redraw()

## An inlaid flowering root: branching, tapered ink strokes instead of a flat rule.
## Noninteractive and drawn once; a dark root remains visible on locked nodes.
class TalentRoot extends Control:
	var active := false
	var tint := Color("6c8b57")
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(40, 20)
		size_flags_horizontal = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var cx := size.x * 0.5
		var root_color := tint if active else Color("827b67")
		var root := PackedVector2Array([
			Vector2(cx, 0), Vector2(cx - 2, 5), Vector2(cx + 2, 10),
			Vector2(cx, 16), Vector2(cx, 20)])
		draw_polyline(root, Color("49382a"), 5.0, true)
		draw_polyline(root, root_color, 2.5, true)
		for side in [-1.0, 1.0]:
			var start := Vector2(cx + side, 9)
			var fork := Vector2(cx + side * 10.0, 4)
			draw_line(start, fork, Color("49382a"), 3.0, true)
			draw_line(start, fork, root_color, 1.5, true)
			if active:
				var leaf := PackedVector2Array([fork, fork + Vector2(side * 5.0, -4), fork + Vector2(side * 4.0, 3)])
				draw_colored_polygon(leaf, Color("b9d7a1"))
		if active:
			draw_circle(Vector2(cx, 16), 2.5, Color("f4d6a5"))

func _link(parent: Node, lit: bool, tone: Color) -> void:
	var root_segment := TalentRoot.new()
	root_segment.active = lit
	root_segment.tint = tone.darkened(0.32)
	parent.add_child(root_segment)

func _talents(build: Dictionary, level: int) -> void:
	if hud.touch.active:
		var paths:=_row(body,5)
		for path in Skills.PATHS:
			var branch:String=path
			hud._nav_button(paths,branch,func():
				talent_path=branch
				scroll_box.scroll_vertical=0
				request_redraw(),talent_path==branch,96.0)
	var cols := _content_columns(body, 14)
	for path in Skills.PATHS:
		if hud.touch.active and talent_path!=path:
			continue
		var tone: Color = PATH_TONES[path]
		var col := _col(cols, 180.0, 0)
		var spent := Skills.path_points(build, path)
		hud._heading(col, "%s   %d" % [path, spent], 18, tone).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var first := true
		for id in Skills.TALENTS:
			var t: Dictionary = Skills.TALENTS[id]
			if t.path != path:
				continue
			var open_now: bool = spent >= t.need and level >= int(t.get("level", 1))
			if not first:
				_link(col, open_now, tone)
			first = false
			var node := _tile(col, 62.0, TALENT_ICONS[id], tone.lightened(0.35), func(): inspect_talent(id), talent == id, not open_now)
			node.tooltip_text = "%s\n%s\n%d/%d ranks" % [str(t.name), str(t.tip), Skills.talent(build, id), int(t.max)]
			node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			Graphs.pips(col, Skills.talent(build, id), t.max).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_text(col, t.name, 12, Color.WHITE if open_now else Color("8a84a0")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var side := _col(cols, 290.0, 8)
	if _narrow():
		cols.move_child(side, 0)  # selected talent details remain above long vertical tree
	var sel: Dictionary = Skills.TALENTS.get(talent, CallingTraits.get_trait(talent) if not CallingTraits.get_trait(talent).is_empty() else BranchMastery.get_trait(talent))
	if sel.is_empty():
		talent = "power"
		sel = Skills.TALENTS[talent]
	var have := Skills.talent(build, talent)
	hud._heading(side, sel.name, 21, PATH_TONES[sel.path])
	_text(side, sel.tip, 14, Color.WHITE, 290.0)
	var r := _row(side, 8)
	_text(r, "Rank %d / %d" % [have, sel.max], 13, Color("c8c4dc"))
	Graphs.pips(r, have, sel.max)
	var required_level: int = sel.get("level", 1)
	if level < required_level:
		_text(side, "Unlocks at level %d." % required_level, 13, Color("ff9a7a"), 290.0)
	var path_requirement: int = int(sel.get("need", 0))
	if path_requirement > 0 and Skills.path_points(build, sel.path) < path_requirement:
		_text(side, "Needs %d points in %s." % [path_requirement, sel.path], 13, Color("ff9a7a"), 290.0)
		Graphs.meter(side, float(Skills.path_points(build, sel.path)) / path_requirement, PATH_TONES[sel.path], 260.0, 10.0)
	if sel.has("class") and not CallingTraits.is_unlocked(game.player.class_id, build, level, talent):
		_text(side, "Requires your level-%d advancement choice." % int(sel.level), 13, Color("ff9a7a"), 290.0)
	if sel.has("branch") and not BranchMastery.is_unlocked(game.player.class_id, build, level, talent):
		_text(side, "Requires this advancement branch and level %d." % int(sel.level), 13, Color("ff9a7a"), 290.0)
	_btn(side, "Add point", func(): _apply(func(): return Skills.add_talent(build, level, talent, game.player.class_id)), 220.0, Skills.can_talent(build, level, talent, game.player.class_id))
	hud.divider(side)
	hud._heading(side, "Calling Traits", 17, Color("ffe08a"))
	for trait_data in CallingTraits.all_for(game.player.class_id):
		var trait_id: String = str(trait_data.id)
		var label: String = "%s - Lv %d (%d/%d)" % [trait_data.name, trait_data.level, Skills.talent(build, trait_id), trait_data.max]
		var trait_button: Button = _btn(side, label, func(): inspect_talent(trait_id), 285.0, CallingTraits.is_unlocked(game.player.class_id, build, level, trait_id), talent == trait_id)
		trait_button.tooltip_text = str(trait_data.tip)
		trait_button.add_theme_color_override("font_color", Color("2b2b24"))
		trait_button.add_theme_color_override("font_hover_color", Color("153b33"))
		trait_button.add_theme_color_override("font_pressed_color", Color("163528"))
		trait_button.add_theme_color_override("font_disabled_color", Color("626359"))
	hud.divider(side)
	hud._heading(side, "Advancement Masteries", 17, Color("ffe08a"))
	for branch_trait in BranchMastery.all_for(game.player.class_id, build):
		var branch_id: String = str(branch_trait.id)
		var title: String = "%s - Lv %d (%d/%d)" % [branch_trait.name, branch_trait.level, Skills.talent(build, branch_id), branch_trait.max]
		var mastery_button := _btn(side, title, func(): inspect_talent(branch_id), 285.0, BranchMastery.is_unlocked(game.player.class_id, build, level, branch_id), talent == branch_id)
		mastery_button.tooltip_text = str(branch_trait.tip)
	hud.divider(side)
	_text(side, "Points by path", 13, Color("c8c4dc"))
	for path in Skills.PATHS:
		var row := _row(side, 8)
		_text(row, path, 13, PATH_TONES[path]).custom_minimum_size.x = 52
		Graphs.meter(row, float(Skills.path_points(build, path)) / maxf(1.0, Skills.path_capacity(path)), PATH_TONES[path], 180.0, 10.0)
		_text(row, str(Skills.path_points(build, path)), 13)

# ---------- advanced classes ----------

## Advancement cannot be undone, so the first tap only asks.
func choose_path(id: String) -> void:
	if pledge != id:
		pledge = id
		redraw()
		return
	pledge = ""
	var cls: String = game.player.class_id
	var build: Dictionary = game.player.build()
	_apply(func(): return Paths.take(cls, build, game.player.level, id))
	hud.portrait.texture = Hero.portrait(game.player.look_id())

func _paths(build: Dictionary, level: int) -> void:
	var cls: String = game.player.class_id
	if reclassing:
		_reclass_page()
		return
	var open_list := Paths.options(cls, build)
	var chosen: String = build.get("path", "")
	var note := "First advancement at level %d, second at level %d. A choice is for good: only a paid reclass starts another." % [Paths.LEVEL, Paths.LEVEL2]
	if chosen != "":
		var line: String = Paths.find(cls, chosen).name
		if build.get("path2", "") != "":
			line += "  >  " + Paths.find(cls, build.path2).name
		note = "Your road:  %s  >  %s" % [Data.CLASSES[cls].title, line]
	_text(body, note, 13, Color("ffe9a8"))
	var shown: Array = open_list
	if shown.is_empty():
		shown = [Paths.find(cls, build.path), Paths.find(cls, build.path2)]
	var cols := _content_columns(body, 16)
	for path in shown:
		_path_card(_col(cols, 290.0, 3), cls, build, level, path)
	var foot := _row(body, 8)
	if chosen != "" and not open_list.is_empty():
		_btn(foot, "Manage earned skills", func():
			picked = Paths.skill_id(cls, chosen)
			kit = ""
			show_tab(0,true), 230.0)
	if chosen != "" or not game.flags.roster.is_empty():
		_btn(foot, "Reclass and saved classes", func():
			reclassing = true
			request_redraw(), 260.0)

func _path_card(col: VBoxContainer, cls: String, build: Dictionary, level: int, path: Dictionary) -> void:
	var taken: bool = path.id in [build.get("path", ""), build.get("path2", "")]
	var need_level := Paths.level_for(cls, path.id)
	var need := Paths.need_for(cls, path.id)
	var have := Skills.attr(build, path.attr)
	var top := _row(col, 8)
	var face: TextureRect = hud._face(72, 72)
	face.texture = Hero.portrait(Look.id_of({"outfit": Items.ITEMS[game.player.armour_item()].art,
		"hat": "none", "weapon": Items.ITEMS[game.player.weapon_item()].art, "regalia": Paths.regalia(cls, path.id)}))
	top.add_child(face)
	var words := _col(top, 200.0, 0)
	hud._heading(words, path.name, 19, Color("ffd84a") if taken else Color("ffe9a8"))
	_text(words, path.role, 12, Color("c8c4dc"))
	if not taken:
		for entry in [[Skills.ATTRS[path.attr].name, have, need], ["Level", level, need_level]]:
			var ok: bool = entry[1] >= entry[2]
			_text(col, "%s  %d / %d" % entry, 12, Color("8ae89a") if ok else Color("ff9a7a"))
			Graphs.meter(col, float(entry[1]) / entry[2], Color("8ae89a") if ok else Color("e8b84a"), 280.0, 9.0)
	_text(col, Paths.describe_bonus(path), 12, Color("9ac4ff"), 290.0)
	for id in Paths.skill_ids(cls, path.id):
		var ability := Skills.base(cls, id)
		var skill := _row(col, 8)
		_tile(skill, 48.0, SkillArt.key(cls, id), Data.COLORS[Data.CLASSES[cls].element].lightened(0.25), func():
			if taken:
				picked = id
				kit = ""
				show_tab(0,true), false, not taken)
		var about := _col(skill, 220.0, 0)
		hud._heading(about, ability.name, 13, Color("ffe9a8"))
		_text(about, ability.tip, 11, Color.WHITE, 220.0)
		if taken:
			_text(col, "Equip to slot", 12)
			var slots := _row(col, 4)
			for slot in Skills.SLOT_COUNT:
				_btn(slots, str(slot + 1), func(): _apply(func(): return Skills.equip(build, level, id, slot)), 38.0, true, build.loadout[slot] == id)
	if taken:
		return
	if path.has("then"):
		_text(col, "Later: %s or %s" % [path.then[0].name, path.then[1].name], 11, Color("a8a4bc"))
	var label := "Tap again: this is for good" if pledge == path.id else "Take this path"
	_btn(col, label, func(): choose_path(path.id), 280.0, Paths.meets(cls, build, level, path.id), pledge == path.id)

func _reclass_page() -> void:
	_text(body, "A reclass costs %d Chimes and starts a calling again at level 1, with fresh attributes, skills and proficiency. Your present class is saved, and gear, bag and the world stay as they are. Saved classes can be taken up again at no cost." % game.RECLASS_FEE, 13, Color("ffe9a8"), 900.0)
	var block: String = game.reclass_block()
	var start := _row(body, 6)
	_text(start, "Start as", 13).custom_minimum_size.x = 70
	for cls in Data.CLASSES:
		var key: String = "new:" + cls
		_btn(start, "Tap again" if pledge == key else Data.CLASSES[cls].title, func():
			if pledge != key:
				pledge = key
			else:
				pledge = ""
				if game.reclass(cls):
					reclassing = false
			request_redraw(), 160.0, block == "", pledge == key)
	_text(body, "Chimes: %d%s" % [game.flags.coins, "" if block == "" else "     " + block], 13, Color("ff9a7a") if block != "" else Color("8ae89a"))
	hud.divider(body)
	hud._heading(body, "Saved classes   %d / %d" % [game.flags.roster.size(), game.ROSTER_MAX], 16)
	for i in game.flags.roster.size():
		var r: Dictionary = game.flags.roster[i]
		var row := _row(body, 10)
		var held := Paths.current(r["class"], r.build)
		_text(row, "%s%s     level %d" % [Data.CLASSES[r["class"]].title, "" if held.is_empty() else "  -  " + held.name, r.level], 14).custom_minimum_size.x = 480
		_btn(row, "Take up", func():
			game.switch_class(i)
			reclassing = false
			request_redraw(), 120.0)
	_btn(body, "Back to paths", func():
		reclassing = false
		pledge = ""
		request_redraw(), 180.0)

# ---------- character ----------

func _character(build: Dictionary, level: int) -> void:
	var p: Node = game.player
	var cols := _content_columns(body, 18)

	if hud.touch.active:
		var sections:=_row(body,5)
		body.move_child(sections,cols.get_index())
		for entry in [["overview","Overview"],["gear","Build"],["mastery","Mastery"]]:
			var dest:String=entry[0]
			hud._nav_button(sections,entry[1],func():
				character_section=dest
				scroll_box.scroll_vertical=0
				request_redraw(),character_section==dest,96.0)
	# how the frog measures up
	var stats := _col(cols, 270.0, 3)
	stats.visible=not hud.touch.active or character_section=="overview"
	var portrait_row:=_row(stats,10)
	var portrait:TextureRect=hud._face(90,100)
	portrait.texture=Hero.portrait(p.look_id())
	portrait_row.add_child(portrait)
	var identity:=_col(portrait_row,145.0,4)
	hud._heading(identity,p.title,20)
	_text(identity,"Level %d · %s"%[level,Data.CLASSES[p.class_id].role],14,Color("c8c4dc"),145.0)
	var big := _row(stats, 14)
	attribute_hp=hud._heading(big, "%d HP" % p.max_hp, 20, Color("ff7a86"))
	attribute_power=hud._heading(big, "x%.2f dmg" % p.power(), 20, Color("ffb07a"))
	var snap := Graphs.snapshot(game)
	Graphs.radar(stats, hud.title_font, snap, {}, 270.0, 180.0)
	for axis in Graphs.AXES:
		var r := _row(stats, 6)
		_text(r, axis[1], 12, axis[2]).custom_minimum_size.x = 58
		Graphs.meter(r, Graphs.share(axis[0], snap[axis[0]]), axis[2], 150.0, 9.0)
		_text(r, "%+d%%" % roundi(snap[axis[0]] * 100.0), 12)
	_text(stats, "Worn bonuses against their limits.
Talents and attributes add on top.", 11, Color("a8a4bc"))

	# worn and attributes
	var mid := _col(cols, 330.0, 5)
	mid.visible=not hud.touch.active or character_section=="gear"
	hud._heading(mid,"Equipment & attributes",19)
	for slot in ["weapon", "armour"]:
		var worn: String = p.weapon_item() if slot == "weapon" else p.armour_item()
		hud._heading(mid, "%s:  %s" % [Items.SLOTS[slot], Items.ITEMS[worn].name], 15, Items.RARITY[Items.ITEMS[worn].rarity])
		# one tile per type: the worn piece, otherwise the best owned (others are in the satchel)
		var best := {}
		for id in Items.owned(game.flags, slot):
			best[Items.ITEMS[id].type] = id
		best[Items.ITEMS[worn].type] = worn
		var tiles := _row(mid, 5)
		for id in best.values():
			var b := _tile(tiles, 52.0, Items.ITEMS[id].icon, Color.WHITE, func():
				game.town.use(id)
				request_redraw(), id == worn)
			b.tooltip_text = Items.ITEMS[id].name
		_text(mid, Items.describe(worn), 11, Color("c8c4dc"), 320.0)
	var free := Skills.attr_points(build, level)
	attribute_free=hud._heading(mid, "Attributes     %d to spend" % free, 15, Color("ffd84a") if free > 0 else Color("ffe9a8"))
	var most := 10
	for id in Skills.ATTRS:
		most = maxi(most, Skills.attr(build, id) + free)
	for id in Skills.ATTRS:
		var r := _row(mid, 5)
		_text(r, Skills.ATTRS[id].name, 13).custom_minimum_size.x = 60
		var minus:=_btn(r,"-",func():_change_attribute(id,-1),44.0,Skills.attr(build,id)>0)
		attribute_meters[id]=Graphs.meter(r,float(Skills.attr(build,id))/most,Color("e8b84a"),140.0,14.0)
		var value:=_text(r,str(Skills.attr(build,id)),14,Color("ffe08a"))
		value.custom_minimum_size.x=24
		attribute_labels[id]=value
		var plus:=_btn(r,"+",func():_change_attribute(id,1),44.0,free>0)
		attribute_buttons[id]=[minus,plus]
		_text(mid, Skills.ATTRS[id].tip, 11, Color("a8a4bc"), 320.0)

	# practice with each weapon
	var prof := _col(cols, 300.0, 5)
	prof.visible=not hud.touch.active or character_section=="mastery"
	hud._heading(prof, "Weapon proficiency", 16, Color("ffe9a8"))
	for type in Skills.WEAPONS:
		var held: bool = p.weapon() == type
		var rank := Mastery.rank(game.flags, type)
		var r := _row(prof, 8)
		var icon: TextureRect = hud.picture(Items.ITEMS["w_%s%d" % [type, mini(2, rank / 2)]].icon, 36)
		icon.modulate.a = 1.0 if held or rank > 0 else 0.55
		if icon.get_parent() == null:
			r.add_child(icon)
		var c := _col(r, 230.0, 2)
		var line := _row(c, 8)
		_text(line, Skills.WEAPONS[type].name, 13, Color("8ae89a") if held else Color.WHITE).custom_minimum_size.x = 130
		Graphs.pips(line, rank, Mastery.NEED.size())
		Graphs.meter(c, Mastery.progress(game.flags, type), Color("8ae89a") if held else Color("8a7ac0"), 220.0, 9.0)
		var next := "Mastered" if rank >= Mastery.NEED.size() else "%d / %d" % [Mastery.points(game.flags, type), Mastery.NEED[rank]]
		var crit := ", +5% crit" if Mastery.bonus(game.flags, type, "crit") > 0.0 else ""
		_text(c, "+%d%% damage%s    %s" % [roundi(Mastery.bonus(game.flags, type, "power") * 100.0), crit, next], 11, Color("c8c4dc"))
	_text(prof, "Defeat foes holding a weapon to practise it.\nRank 5 adds +5% critical chance.", 11, Color("a8a4bc"))
