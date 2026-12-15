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
	"field_aid": "k_party_heal", "far_signal": "k_arrow", "quick_footwork": "k_dash",
	"fracture_sense":"k_strike","echo_reach":"k_chain","steadfast_song":"k_shield",
	"traveller_mercy":"k_party_heal","measured_breath":"k_resonance","wayfarer_step":"k_dash"}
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
var character_section := "overview" # retained for legacy diagnostic callers
var talent_more:=false
var skill_browse_scroll:=0
var talent_path := "Fury"
var nav_strip:=VBoxContainer.new()
var scroll_box := ScrollContainer.new()
var body := VBoxContainer.new()
var attribute_labels:Dictionary={}
var attribute_buttons:Dictionary={}
var attribute_meters:Dictionary={}
var attribute_free:Label
var header_attribute_points:Label
var attribute_hp:Label
var attribute_power:Label
var attribute_refresh_pending:=false
var stat_matrix:Control
var matrix_values:Dictionary={}
var last_narrow:=false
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
	attribute_free.text="%d attribute points available" % free
	if is_instance_valid(header_attribute_points):header_attribute_points.text="%d stat points" % free
	attribute_free.modulate=Color.WHITE
	hud._label_ink(attribute_free,Color("ffd84a") if free>0 else Color("a8a4bc"))
	attribute_hp.text="%d HP" % p.max_hp
	attribute_power.text="x%.2f dmg" % p.power()
	_refresh_matrix()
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


func _refresh_matrix()->void:
	if not is_instance_valid(stat_matrix):return
	var snap:=Graphs.snapshot(game)
	stat_matrix.now=Graphs.shares(snap)
	stat_matrix.queue_redraw()
	for axis in Graphs.AXES:
		if is_instance_valid(matrix_values.get(axis[0])):
			matrix_values[axis[0]].text="%+d%%" % roundi(snap[axis[0]]*100.0)

func _ready() -> void:
	var shell:=VBoxContainer.new()
	shell.set_meta("character_shell",true)
	shell.add_theme_constant_override("separation",6)
	add_child(shell)
	shell.add_child(nav_strip)
	shell.add_child(scroll_box)
	scroll_box.add_child(body)
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	get_viewport().size_changed.connect(func():
		if visible:
			if last_narrow!=_narrow():ability_section="browse"
			request_redraw())
	body.add_theme_constant_override("separation", 8)

var redraw_count:=0
var redraw_pending:=false
func open(initial_tab:int=-1) -> void:
	if initial_tab>=0:
		tab=initial_tab
		pledge=""
	ability_section="browse"
	kit=""
	picked="0"
	skill_browse_scroll=0
	scroll_box.scroll_vertical=0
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
func navigate(i:int)->void:
	if i==0:
		ability_section="browse"
		kit=""
		picked="0"
		skill_browse_scroll=0
	talent_more=false
	scroll_box.scroll_vertical=0
	show_tab(i,true)
	request_redraw()

func show_tab(i:int,defer_update:=false)->void:
	if defer_update and tab==i and visible and not reclassing and pledge=="":
		return
	if tab!=i:scroll_box.scroll_vertical=0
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
	return hud.root.get_viewport_rect().size.x < 1100.0

func _sheet(parent:Node,heading:String,width:float=0.0)->VBoxContainer:
	var frame:=PanelContainer.new()
	var light:bool=hud.ui_skin=="storybook"
	var style:StyleBoxFlat=hud._nav_style(Color("efe1bf") if light else Color("30271f"),Color("b9a47e") if light else Color("856743"))
	style.set_content_margin_all(10)
	frame.add_theme_stylebox_override("panel",style)
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(frame)
	var inside:=_col(frame,width,5)
	if heading!="":hud._heading(inside,heading,17,Color("ffe9a8"))
	return inside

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
	b.custom_minimum_size.y = 64 if hud.touch.active else 36
	b.add_theme_font_size_override("font_size", 17 if hud.touch.active else 15)
	b.disabled = not enabled
	if _narrow() and text.length()>26:
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	if lit:
		b.add_theme_stylebox_override("normal", hud._frame("button_pressed", 8))
		b.add_theme_font_override("font", hud.title_font)
	return b

## A square tile with a tinted icon, used for abilities, talents and equipment.
func _tile(parent: Node, px: float, icon: String, tint: Color, action: Callable, lit := false, dim := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(maxf(px,64.0),maxf(px,64.0)) if hud.touch.active else Vector2(px,px)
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
	last_narrow=_narrow()
	body.custom_minimum_size.x=0.0 if _narrow() else 960.0
	stat_matrix=null
	matrix_values.clear()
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
	for child in nav_strip.get_children():
		nav_strip.remove_child(child)
		child.queue_free()
	hud.character_navigation(nav_strip,["skills","talents","stats","paths"][tab])
	var head:=_row(body,8)
	var who:=_col(head,0.0,2)
	who.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hud._heading(who,"Character sheet" if tab==2 else "%s - Lv %d" % [p.title,p.level],20,Data.COLORS[p.element])
	var path:Dictionary=p.path()
	if tab!=2 or _narrow():_text(who,Data.CLASSES[p.class_id].title if path.is_empty() else path.name,13,Color("c8c4dc"),minf(220.0,hud.root.get_viewport_rect().size.x-230.0))
	var points:Container=_col(head,0.0,2) if _narrow() else _row(head,16)
	_text(points,"%d skill points" % left,15,Color("ffd84a") if left>0 else Color("a8a4bc"))
	header_attribute_points=_text(points,"%d stat points" % Skills.attr_points(build,p.level),14,Color("ffd84a"))
	hud.divider(body)
	if tab == 0:
		_abilities(build, p.level)
	elif tab == 1:
		_talents(build, p.level)
	elif tab == 3:
		_paths(build, p.level)
	else:
		_character(build, p.level)
	if tab in [1,3]:
		_text(body,"Respec refunds skills and talents; your class stays.",13,Color("a8a4bc"),minf(400.0,hud.root.get_viewport_rect().size.x-120.0))
		_btn(body,"Respec skills and talents",func():
			game.respec()
			request_redraw(),220.0,Skills.spent(build)>0)
	hud.fit.call_deferred(scroll_box, body)

# ---------- abilities ----------

func _ability_tile(parent: Node, id: String, px: float, build: Dictionary, level: int) -> Button:
	var cls: String = game.player.class_id
	var owner_class := Skills.origin(cls, id)
	var a := Skills.base(cls, id)
	var locked := level < Skills.unlock_level(id) or not Skills.knows(build, id)
	var tile := _tile(parent, px, SkillArt.key(cls, id), Data.COLORS[Data.CLASSES[owner_class].element].lightened(0.25), func():
		picked = id
		if _narrow():
			skill_browse_scroll=scroll_box.scroll_vertical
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
	if _narrow() and ability_section=="inspect":
		_btn(body,"Back to skills",func():back_to_skills(),180.0)
		_ability_detail(_col(body,0.0,6),build,level)
		_btn(body,"Respec skills and talents",func():game.respec();request_redraw(),220.0,Skills.spent(build)>0)
		return
	if not _narrow():
		var kits:=_row(body,5)
		for key in Data.CLASSES:
			var other:String=key
			var choose:=_btn(kits,Data.CLASSES[other].title,func():show_kit(other,true),166.0,true,other==(cls if kit=="" else kit))
			choose.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			choose.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			choose.set_meta("classic_kit",other)
	else:
		var kit_row:=_row(body,6)
		_text(kit_row,"Skills from",14)
		var select:=OptionButton.new()
		select.custom_minimum_size=Vector2(180,64 if hud.touch.active else 36)
		select.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		select.set_meta("readable_body",true)
		select.add_theme_font_override("font",hud.readable_font if hud.access_readable else hud.body_font)
		select.add_theme_font_size_override("font_size",17 if hud.touch.active else 15)
		hud.style_character_picker(select)
		kit_row.add_child(select)
		var choices:Array=Data.CLASSES.keys()
		for i in choices.size():
			var other:String=choices[i]
			select.add_item(Data.CLASSES[other].title+(" (your class)" if other==cls else ""))
			if other==(cls if kit=="" else kit):select.select(i)
		select.item_selected.connect(func(index:int):show_kit(choices[index],true))
	var cols := _content_columns(body,12)
	var list:VBoxContainer=_col(cols,0.0,5) if _narrow() else _sheet(cols,"",470.0)
	hud._heading(list, "Equipped abilities · slots 1–6", 17)
	var bar := GridContainer.new()
	bar.columns=3 if _narrow() and hud.root.get_viewport_rect().size.x<520.0 else 6
	bar.add_theme_constant_override("h_separation",5)
	bar.add_theme_constant_override("v_separation",5)
	list.add_child(bar)
	for slot in Skills.SLOT_COUNT:
		if build.loadout[slot] == "":
			_btn(bar, "%d +" % (slot + 1), func(): pass, 48.0, false)
		else:
			var t := _ability_tile(bar, build.loadout[slot], 48.0, build, level)
			hud._heading(t, str(slot + 1), 13, Color("ffe08a")).position = Vector2(5, 0)
	hud.divider(list)
	hud._heading(list,"Choose a skill",16)
	var grid := _skill_grid(list)
	var basic_ids: Array = [0, 1, 2, 3, 4, 5]
	if kit == "":
		basic_ids.append_array([Paths.EXTRA_BASE_FIRST, Paths.EXTRA_BASE_FIRST + 1])
	for i in basic_ids:
		var id := str(i) if kit == "" else "%s:%d" % [kit, i]
		_ability_cell(grid, cls, id, build, level)
	if kit == "":
		hud.divider(list)
		hud._heading(list,"Outer Mastery • Levels 55–95",16,Color("ffe9a8"))
		_text(list,"Optional late-game arts. Finish the story at your own pace.",13,Color("a8a4bc"),260.0)
		var mastery_grid:=_skill_grid(list)
		for i in range(Skills.OuterArts.FIRST,Skills.OuterArts.END_INDEX):
			_ability_cell(mastery_grid,cls,str(i),build,level)
		var advanced := Paths.earned_skills(cls, build)
		if not advanced.is_empty():
			hud.divider(list)
			hud._heading(list, "Advancement Skills", 16, Color("ffe9a8"))
			var path_grid := _skill_grid(list)
			for id in advanced:
				_ability_cell(path_grid, cls, id, build, level)
		elif level >= Paths.LEVEL:
			_text(list, "Choose a path to unlock its four skills.", 13, Color("a8a4bc"), 366.0)
	hud.divider(list)
	if kit=="":
		hud._heading(list,"Cloudgrove Academy Arts",16,Color("ffe9a8"))
		_text(list,"Study in the sky kingdom to learn these arts. Each costs one skill point; respec forgets them.",13,Color("a8a4bc"),260.0)
		var academy_grid:=_skill_grid(list)
		for i in range(Skills.AcademyArts.FIRST,Skills.AcademyArts.END_INDEX):
			_ability_cell(academy_grid,cls,str(i),build,level)
		hud.divider(list)
	hud._heading(list,"Frontier Cross-training • 70 / 90",16,Color("ffe9a8"))
	_text(list,"Own techniques unlock by level. Borrow up to two from other callings (1 point each; +10%% cost, +20%% cooldown). %d/2 borrowed." % Skills.frontier_borrowed_count(build),13,Color("a8a4bc"),260.0)
	var frontier_grid:=_skill_grid(list)
	for i in range(Skills.FrontierArts.FIRST,Skills.FrontierArts.END_INDEX):
		_ability_cell(frontier_grid,cls,str(i) if kit=="" else "%s:%d" % [kit,i],build,level)
	if not _narrow():
		_ability_detail(_sheet(cols,"Selected skill",450.0),build,level)
	_btn(body,"Respec skills and talents",func():game.respec();request_redraw(),220.0,Skills.spent(build)>0)

func back_to_skills()->bool:
	if tab!=0 or ability_section!="inspect" or not _narrow():return false
	ability_section="browse"
	request_redraw()
	_restore_skill_scroll.call_deferred()
	return true

func _restore_skill_scroll()->void:
	if visible and tab==0 and ability_section=="browse":
		scroll_box.scroll_vertical=skill_browse_scroll

func _skill_grid(parent: Node) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2 if _narrow() and hud.root.get_viewport_rect().size.x<450.0 else 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 4)
	parent.add_child(grid)
	return grid

func _ability_cell(grid: GridContainer, cls: String, id: String, build: Dictionary, level: int) -> void:
	var a := Skills.base(cls, id)
	var slot: int = build.loadout.find(id)
	var cell:=_col(grid,121.0 if _narrow() else 142.0,2)
	var t := _ability_tile(cell,id,62.0,build,level)
	var copy:VBoxContainer=cell
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.tooltip_text = "%s\n%s\n%s" % [str(a.name), str(a.tip), "Equipped in slot %d" % (slot + 1) if slot >= 0 else "Select to inspect and equip"]
	if slot >= 0:
		hud._heading(t, str(slot + 1), 13, Color("ffe08a")).position = Vector2(5, 0)
	var name_button:=_btn(copy,a.name,func():t.pressed.emit(),121.0 if _narrow() else 142.0)
	name_button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS if _narrow() else TextServer.OVERRUN_NO_TRIMMING
	if not _narrow():name_button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	name_button.tooltip_text=a.name
	if not _narrow():
		# Original icon-first catalogue, with a second unobtrusive name hit target.
		name_button.flat=true
		name_button.custom_minimum_size.y=30
		name_button.add_theme_font_size_override("font_size",14)
	if level < Skills.unlock_level(id) or not Skills.knows(build, id):
		var why := "Level %d" % Skills.unlock_level(id) if level < Skills.unlock_level(id) else "Not learned"
		_text(copy, why, 11, Color("ff9a7a")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		Graphs.pips(copy, int(build.ranks.get(id, 0)), Skills.MAX_RANK).size_flags_horizontal = Control.SIZE_SHRINK_CENTER

## One labelled bar; next previews the upgrade.
func _stat(parent: Node, label: String, value: float, most: float, tone: Color, next := -1.0, unit := "") -> void:
	var r := _row(parent, 8)
	_text(r, label, 13, Color("c8c4dc")).custom_minimum_size.x = 82
	Graphs.meter(r, value / most, tone, 100.0 if _narrow() else 160.0, 11.0, -1.0 if next < 0.0 else next / most)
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
	if Skills.index(id)==Skills.AcademyArts.Dissertation.ID:
		var thesis=Skills.AcademyArts.Dissertation
		var faculty:Dictionary=thesis.FACULTY[p.class_id]
		_text(detail,str(faculty.title)+" | Professor "+str(faculty.professor),14,Color("ffe9a8"),260.0)
		_text(detail,"Research "+str(thesis.notes(build).size())+"/4 | Foundation: "+str(Skills.AcademyArts.skill(int(faculty.foundation)).name),13,Color("c8c4dc"),260.0)
		var remaining:String=thesis.missing(build)
		if not remaining.is_empty():_text(detail,"Records to study: "+remaining,13,Color("c8c4dc"),260.0)
		var orders=preload("res://scripts/academy_orders.gd")
		_text(detail,"Faculty certification | Level 40",15,Color("ffe9a8"),260.0)
		_text(detail,"Certified" if orders.certified(build,p.class_id) else "Advanced records "+str(orders.notes(build).size())+"/3",13,Color("8ae89a") if orders.certified(build,p.class_id) else Color("c8c4dc"),260.0)
		var missing_advanced:String=orders.missing(build)
		if not missing_advanced.is_empty():_text(detail,"Advanced research: "+missing_advanced,13,Color("c8c4dc"),260.0)
		var why:String=orders.requirements(build,p.class_id,level)
		if not orders.certified(build,p.class_id) and not why.is_empty():_text(detail,why,13,Color("c8c4dc"),260.0)
		_text(detail,"Hall of the Five Orders commission: "+orders.recipe_text(p.class_id),13,Color("c8c4dc"),260.0)
	if Skills.index(id)==Skills.AcademyArts.Grandmaster.ID:
		var grand=preload("res://scripts/grandmaster_trial.gd")
		_text(detail,"Grandmaster Sanctum | Level 80",15,Color("ffe9a8"),260.0)
		_text(detail,"Complete Astral mastery, then defeat three constructs in sequence.",13,Color("c8c4dc"),260.0)
		_text(detail,"Constructs defeated: "+str(grand.progress(game.flags,p.class_id))+"/3",13,Color("c8c4dc"),260.0)
	if Skills.index(id)==Skills.AcademyArts.Eternal.ID:
		var eternal=preload("res://scripts/eternal_trial.gd")
		_text(detail,"Palace of the Eternal Scholars | Level 100",15,Color("ffe9a8"),260.0)
		_text(detail,"Complete Grandmaster Ascension and read the Forbidden Library folio.",13,Color("c8c4dc"),260.0)
		var missing:Array=eternal.missing_records(game.flags)
		if not missing.is_empty():_text(detail,"Guarded records: "+", ".join(PackedStringArray(missing)),13,Color("c8c4dc"),260.0)
		_text(detail,"Final guardians: "+str(eternal.progress(game.flags,p.class_id))+"/2",13,Color("c8c4dc"),260.0)
	var rank:=int(build.ranks.get(id,0))
	if locked:
		_text(detail,"Unlocks at level %d." % Skills.unlock_level(id),15,Color("ff9a7a"))
		if Skills.AcademyArts.includes(Skills.index(id)):
			_text(detail,"Visit "+str(Skills.AcademyArts.PLACES[Skills.index(id)-Skills.AcademyArts.FIRST])+" to study.",14,Color("ffe9a8"),260.0)
	elif not Skills.knows(build,id) and Skills.AcademyArts.includes(Skills.index(id)):
		_text(detail,"Study at "+str(Skills.AcademyArts.PLACES[Skills.index(id)-Skills.AcademyArts.FIRST])+" (1 skill point).",14,Color("ffe9a8"),260.0)
	elif not Skills.knows(build,id):
		if Skills.FrontierArts.includes(Skills.index(id)):
			_text(detail,"Borrowed techniques: %d / 2. Respec refunds the point and forgets borrowed arts." % Skills.frontier_borrowed_count(build),13,Color("c8c4dc"),260.0)
		_btn(detail,"Learn (1 skill point)",func():_apply(func():return Skills.learn(build,level,id,p.class_id)),240.0,Skills.can_learn(build,level,id,p.class_id))
	else:
		var equipped:int=build.loadout.find(id)
		_text(detail,"Equipped in slot %d" % (equipped+1) if equipped>=0 else "Not equipped",14,Color("8ae89a") if equipped>=0 else Color("c8c4dc"))
		_text(detail,"Tap a slot to assign or swap.",14,Color("c8c4dc"),250.0)
		var equip:=GridContainer.new()
		equip.columns=3 if _narrow() and hud.root.get_viewport_rect().size.x<520.0 else 6
		equip.add_theme_constant_override("h_separation",5)
		equip.add_theme_constant_override("v_separation",5)
		detail.add_child(equip)
		for slot in Skills.SLOT_COUNT:
			_btn(equip, str(slot + 1), func(): _apply(func(): return Skills.equip(build, level, id, slot)), 64.0 if hud.touch.active else 48.0, true, build.loadout[slot] == id)
		var up:Container=_col(detail,0.0,3) if _narrow() else _row(detail,8)
		var rank_info:=_col(up,0.0,2)
		_text(rank_info,"Rank %d / %d" % [rank,Skills.MAX_RANK],13)
		Graphs.pips(rank_info,rank,Skills.MAX_RANK).custom_minimum_size.x=54
		_btn(up, "Upgrade rank (1 point)", func(): _apply(func(): return Skills.rank_up(build, level, id)), 200.0, Skills.can_rank(build, level, id))
	hud.divider(detail)
	# the same skill one rank higher
	var after := {}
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
	if locked or not Skills.knows(build,id):return
	_text(detail, "Modifier" if level >= Skills.MOD_LEVEL else "Modifiers unlock at level %d" % Skills.MOD_LEVEL, 13)
	for mod in Skills.KIND_MODS[a.kind]:
		var m: Dictionary = Skills.MODS[mod]
		var affordable: bool = build.mods.has(id) or Skills.points(build, level) > 0
		_btn(detail, "%s  -  %s" % [m.name, m.tip], func(): _apply(func(): return Skills.set_mod(build, level, game.player.class_id, id, mod)),
			minf(416.0,hud.root.get_viewport_rect().size.x-115.0) if _narrow() else 416.0, level >= Skills.MOD_LEVEL and affordable, a.mod == mod)

# ---------- talent trees ----------

## Touch nodes only inspect; point spending requires the explicit Add point button.
func inspect_talent(id:String)->void:
	talent=id
	request_redraw()

func tap_talent(id:String)->void:
	inspect_talent(id)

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

func _talent_row(parent:Node,id:String,t:Dictionary,build:Dictionary,level:int,compact:=false)->void:
	var row:=_row(parent,8)
	var tone:Color=PATH_TONES[t.path]
	var icon:=_tile(row,48.0,TALENT_ICONS.get(id,"k_strike"),tone,func():inspect_talent(id),talent==id)
	icon.tooltip_text=t.tip
	icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var copy:=_col(row,0.0,3)
	copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var have:=Skills.talent(build,id)
	_text(copy,"%s  %d/%d" % [t.name,have,t.max],16,tone,minf(200.0 if compact else 230.0,hud.root.get_viewport_rect().size.x-185.0))
	_text(copy,t.tip,13,Color.WHITE,minf(200.0 if compact else 230.0,hud.root.get_viewport_rect().size.x-185.0))
	var need_level:int=int(t.get("level",1))
	var need:int=int(t.get("need",0))
	var enabled:=Skills.can_talent(build,level,id,game.player.class_id)
	if level<need_level:_text(copy,"Unlocks at Lv %d" % need_level,12,Color("ff9a7a"))
	elif Skills.path_points(build,t.path)<need:_text(copy,"Needs %d %s points" % [need,t.path],12,Color("ff9a7a"))
	elif have>=int(t.max):_text(copy,"Maximum rank",12,Color("8ae89a"))
	elif not enabled:_text(copy,"Requires points or advancement",12,Color("c8c4dc"))
	var action_parent:Node=copy if _narrow() or compact else row
	var buy:=_btn(action_parent,"Add point (1)" if have<int(t.max) else "Max rank",func():_apply(func():return Skills.add_talent(build,level,id,game.player.class_id)),142.0,enabled)
	buy.set_meta("talent_id",id)
	buy.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	hud.divider(parent)

func _talents(build:Dictionary,level:int)->void:
	if _narrow():
		_talents_narrow(build,level)
		return
	var cols:=_row(body,10)
	for path in Skills.PATHS:
		var branch:String=path
		var tone:Color=PATH_TONES[branch]
		var col:=_sheet(cols,"",180.0)
		var branch_button:=_btn(col,branch,func():
			talent_path=branch
			for id in Skills.TALENTS:
				if Skills.TALENTS[id].path==branch:
					inspect_talent(id)
					break
			,150.0,true,talent_path==branch)
		branch_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_text(col,"%d points invested" % Skills.path_points(build,branch),13,tone).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var first:=true
		for key in Skills.TALENTS:
			var id:String=key
			var t:Dictionary=Skills.TALENTS[id]
			if t.path!=branch:continue
			var open_now:bool=Skills.path_points(build,branch)>=int(t.need) and level>=int(t.get("level",1))
			if not first:_link(col,open_now,tone)
			first=false
			var node:=_tile(col,62.0,TALENT_ICONS.get(id,"k_strike"),tone,func():inspect_talent(id),talent==id,not open_now)
			node.set_meta("talent_node",id)
			node.tooltip_text="%s\n%s\n%d/%d ranks" % [t.name,t.tip,Skills.talent(build,id),t.max]
			node.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
			_text(col,t.name,13,Color.WHITE if open_now else Color("8a84a0"),165.0).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			Graphs.pips(col,Skills.talent(build,id),int(t.max)).size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	var side:=_sheet(cols,"Selected talent",300.0)
	var selected:Dictionary=Skills.TALENTS.get(talent,CallingTraits.get_trait(talent) if not CallingTraits.get_trait(talent).is_empty() else BranchMastery.get_trait(talent))
	if selected.is_empty():
		talent="power"
		selected=Skills.TALENTS[talent]
	var chosen:String=talent
	_talent_row(side,chosen,selected,build,level,true)
	_text(side,"Select a node to inspect it. Only Add point spends a skill point.",13,Color("a8a4bc"),280.0)
	_btn(side,"Hide advanced traits" if talent_more else "Calling traits & masteries",func():talent_more=not talent_more;request_redraw(),250.0,true,talent_more)
	if talent_more:
		hud._heading(side,"Calling traits",17)
		for t in CallingTraits.all_for(game.player.class_id):_talent_row(side,str(t.id),t,build,level,true)
		hud._heading(side,"Advancement masteries",17)
		for t in BranchMastery.all_for(game.player.class_id,build):_talent_row(side,str(t.id),t,build,level,true)

func _talents_narrow(build:Dictionary,level:int)->void:
	var paths:=_row(body,5)
	for path in Skills.PATHS:
		var branch:String=path
		_btn(paths,branch,func():
			talent_path=branch
			talent_more=false
			scroll_box.scroll_vertical=0
			request_redraw(),88.0,true,talent_path==branch)
	_text(body,"Inspect freely; Add point invests one skill point.",14,Color("c8c4dc"),290.0)
	hud._heading(body,"%s talents - %d invested" % [talent_path,Skills.path_points(build,talent_path)],17,PATH_TONES[talent_path])
	var talent_list:VBoxContainer=body if _narrow() else _sheet(body,"",0.0)
	for id in Skills.TALENTS:
		var t:Dictionary=Skills.TALENTS[id]
		if t.path==talent_path:_talent_row(talent_list,id,t,build,level)
	_btn(body,"Hide advanced traits" if talent_more else "Calling traits & masteries",func():
		talent_more=not talent_more
		request_redraw(),250.0,true,talent_more)
	if talent_more:
		hud._heading(body,"Calling traits",17)
		for t in CallingTraits.all_for(game.player.class_id):_talent_row(body,str(t.id),t,build,level)
		hud._heading(body,"Advancement masteries",17)
		for t in BranchMastery.all_for(game.player.class_id,build):_talent_row(body,str(t.id),t,build,level)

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
	_text(body,note,13,Color("ffe9a8"),minf(700.0,hud.root.get_viewport_rect().size.x-115.0))
	var shown: Array = open_list
	if shown.is_empty():
		shown = [Paths.find(cls, build.path), Paths.find(cls, build.path2)]
	var cols := _content_columns(body, 16)
	for path in shown:
		_path_card(_col(cols, 290.0, 3), cls, build, level, path)
	var foot := _content_columns(body,8)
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
	_text(words,path.role,12,Color("c8c4dc"),180.0)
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
				ability_section="inspect" if _narrow() else "browse"
				show_tab(0,true), false, not taken)
		var about := _col(skill, 220.0, 0)
		hud._heading(about, ability.name, 13, Color("ffe9a8"))
		_text(about, ability.tip, 11, Color.WHITE, 220.0)
		if taken:
			_text(col, "Equip to slot", 12)
			var slots:=GridContainer.new()
			slots.columns=3 if _narrow() else 6
			col.add_child(slots)
			for slot in Skills.SLOT_COUNT:
				_btn(slots, str(slot + 1), func(): _apply(func(): return Skills.equip(build, level, id, slot)), 64.0 if hud.touch.active else 38.0, true, build.loadout[slot] == id)
	if taken:
		return
	if path.has("then"):
		_text(col, "Later: %s or %s" % [path.then[0].name, path.then[1].name], 11, Color("a8a4bc"))
	var label := "Tap again: this is for good" if pledge == path.id else "Take this path"
	_btn(col, label, func(): choose_path(path.id), 280.0, Paths.meets(cls, build, level, path.id), pledge == path.id)

func _reclass_page() -> void:
	_text(body, "A reclass costs %d Chimes and starts a calling again at level 1, with fresh attributes, skills and proficiency. Your present class is saved, and gear, bag and the world stay as they are. Saved classes can be taken up again at no cost." % game.RECLASS_FEE, 13, Color("ffe9a8"), minf(900.0,hud.root.get_viewport_rect().size.x-115.0))
	var block: String = game.reclass_block()
	var start:Container = _col(body,0.0,6) if _narrow() else _row(body,6)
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
		var row := _content_columns(body,10)
		var held := Paths.current(r["class"], r.build)
		_text(row, "%s%s     level %d" % [Data.CLASSES[r["class"]].title, "" if held.is_empty() else "  -  " + held.name, r.level], 14).custom_minimum_size.x = 230 if _narrow() else 480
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
	var cols := _col(body,0.0,10)

	# how the frog measures up
	var stats := _col(cols, 0.0, 3)
	var portrait_row:=_row(stats,10)
	var portrait:TextureRect=hud._face(72,76)
	portrait.texture=Hero.portrait(p.look_id())
	portrait_row.add_child(portrait)
	var identity:=_col(portrait_row,145.0,4)
	hud._heading(identity,p.title,20)
	_text(identity,"Level %d | %s"%[level,Data.CLASSES[p.class_id].role],14,Color("c8c4dc"),145.0)
	var capped:bool=level>=Skills.LEVEL_CAP
	_text(identity,"Max level" if capped else "XP %d / %d" % [p.xp,p.xp_needed()],13,Color("ffd84a"),145.0)
	Graphs.meter(identity,1.0 if capped else float(p.xp)/p.xp_needed(),Color("e8b84a"),145.0,8.0)
	var big:Container=_row(stats,12)
	big.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	attribute_hp=hud._heading(big, "%d HP" % p.max_hp, 20, Color("ff7a86"))
	attribute_power=hud._heading(big, "x%.2f dmg" % p.power(), 20, Color("ffb07a"))
	var detail_stats:=_col(cols,0.0,3)
	hud._heading(detail_stats,"Stat matrix",18)
	var snap:=Graphs.snapshot(game)
	stat_matrix=Graphs.radar(detail_stats,hud.readable_font if hud.access_readable else hud.body_font,snap,{},270.0,200.0)
	stat_matrix.set("parchment",hud.ui_skin=="storybook")
	stat_matrix.queue_redraw()
	var legend:=GridContainer.new()
	legend.columns=2
	legend.add_theme_constant_override("h_separation",12)
	legend.add_theme_constant_override("v_separation",4)
	detail_stats.add_child(legend)
	for axis in Graphs.AXES:
		var line:=_row(legend,6)
		_text(line,axis[1],13,axis[2]).custom_minimum_size.x=62
		matrix_values[axis[0]]=_text(line,"%+d%%" % roundi(snap[axis[0]]*100.0),13)
	_text(detail_stats,"Capped bonuses from gear, mastery and other effects. Attributes and talents are separate.",12,Color("a8a4bc"),270.0)

	# worn and attributes
	var mid := _col(cols, 0.0, 4)
	var equipment:=_col(cols,0.0,5)
	hud._heading(equipment,"Equipment",19)
	for slot in ["weapon", "armour"]:
		var worn: String = p.weapon_item() if slot == "weapon" else p.armour_item()
		hud._heading(equipment, "%s:  %s" % [Items.SLOTS[slot], Items.ITEMS[worn].name], 15, Items.RARITY[Items.ITEMS[worn].rarity])
		# one tile per type: the worn piece, otherwise the best owned (others are in the satchel)
		var best := {}
		for id in Items.owned(game.flags, slot):
			best[Items.ITEMS[id].type] = id
		best[Items.ITEMS[worn].type] = worn
		var tiles := GridContainer.new()
		tiles.columns=4
		equipment.add_child(tiles)
		for id in best.values():
			var b := _tile(tiles, 52.0, Items.ITEMS[id].icon, Color.WHITE, func():
				game.town.use(id)
				request_redraw(), id == worn)
			b.tooltip_text = Items.ITEMS[id].name
		_text(equipment, Items.describe(worn), 11, Color("c8c4dc"), minf(320.0,hud.root.get_viewport_rect().size.x-115.0))
	var free := Skills.attr_points(build, level)
	attribute_free=hud._heading(mid, "%d attribute points available" % free, 15, Color("ffd84a") if free > 0 else Color("ffe9a8"))
	var most := 10
	for id in Skills.ATTRS:
		most = maxi(most, Skills.attr(build, id) + free)
	for id in Skills.ATTRS:
		var r := _row(mid, 5)
		var name_col:=_col(r,0.0,2)
		name_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_text(name_col,Skills.ATTRS[id].name,16).custom_minimum_size.x=60
		if not _narrow():_text(name_col,Skills.ATTRS[id].tip,12,Color("a8a4bc"),150.0)
		var minus:=_btn(r,"-",func():_change_attribute(id,-1),44.0,Skills.attr(build,id)>0)
		minus.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		attribute_meters[id]=Graphs.meter(r,float(Skills.attr(build,id))/most,Color("e8b84a"),78.0 if _narrow() else 60.0,14.0)
		var value:=_text(r,str(Skills.attr(build,id)),14,Color("ffe08a"))
		value.custom_minimum_size.x=24
		attribute_labels[id]=value
		var plus:=_btn(r,"+",func():_change_attribute(id,1),44.0,free>0)
		plus.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		value.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		name_col.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		attribute_buttons[id]=[minus,plus]
		if _narrow():_text(mid,Skills.ATTRS[id].tip,11,Color("a8a4bc"),minf(320.0,hud.root.get_viewport_rect().size.x-115.0))

	cols.move_child(mid,1)
	cols.move_child(detail_stats,2)
	# practice with each weapon
	var prof := _col(cols, 0.0, 5)
	hud._heading(prof, "Weapon proficiency", 16, Color("ffe9a8"))
	var proficiency:=GridContainer.new()
	proficiency.columns=1 if _narrow() or hud.root.get_viewport_rect().size.x>=1200.0 else 2
	proficiency.add_theme_constant_override("h_separation",16)
	proficiency.add_theme_constant_override("v_separation",6)
	prof.add_child(proficiency)
	for type in Skills.WEAPONS:
		var held: bool = p.weapon() == type
		var rank := Mastery.rank(game.flags, type)
		var r := _row(proficiency, 8)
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
	_text(prof, "Defeat foes holding a weapon to practise it.\nRank 5 adds +5% critical chance.", 11, Color("a8a4bc"),270.0)
	if not _narrow():
		var layout:=_row(body,10)
		body.move_child(layout,cols.get_index())
		var primary:=_sheet(layout,"",280.0)
		var secondary:=_sheet(layout,"",350.0)
		for part in [stats,detail_stats]:part.reparent(primary)
		for part in [mid,equipment]:part.reparent(secondary)
		if hud.root.get_viewport_rect().size.x>=1200.0:
			var third:=_sheet(layout,"",285.0)
			prof.reparent(third)
