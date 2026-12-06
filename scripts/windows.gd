extends PanelContainer
## The bag, townsfolk, shop, crafting and journal windows. The world keeps running behind them.

const Data := preload("res://scripts/data.gd")
const Items := preload("res://scripts/items.gd")
const Look := preload("res://scripts/look.gd")
const Hero := preload("res://scripts/hero.gd")
const Graphs := preload("res://scripts/graphs.gd")
const Paths := preload("res://scripts/paths.gd")
const Lore := preload("res://scripts/lore.gd")
const Heritage := preload("res://scripts/heritage.gd")
const Community := preload("res://scripts/community.gd")

var hud: CanvasLayer
var game: Node
var mode := ""
var npc := ""
var tab := 0
var category := ""
var page := 0
var selected := ""
var filter := "All"
var sort := "Type"
var scroll_box := ScrollContainer.new()
var body := VBoxContainer.new()
var info: Label
var preview: TextureRect
var stamp := ""
var field_zone := ""

func _ready() -> void:
	add_child(scroll_box)
	scroll_box.add_child(body)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	get_viewport().size_changed.connect(func():
		if visible:
			_recentre.call_deferred())
	body.add_theme_constant_override("separation", 10)
	visible = false

func open(new_mode: String, who := "", start := 0) -> void:
	mode = new_mode
	npc = who
	tab = start
	page = 0
	category = ""
	selected = ""
	visible = true
	hud.close_overlays()
	redraw()

func close() -> void:
	visible = false
	mode = ""

func toggle(new_mode: String) -> void:
	if visible and mode == new_mode:
		close()
	else:
		open(new_mode)

func talk(who: String) -> void:
	open("talk", who)

func _process(_delta: float) -> void:
	if not visible:
		return
	if mode in ["wardrobe", "bag"] and is_instance_valid(preview):
		_animate_preview()
	# walking away ends the conversation
	if npc != "" and game.player.global_position.distance_to(Items.NPCS[npc].at) > 4.0:
		close()
		return
	# loot or coins changed while open
	var now := "%s|%s|%d" % [game.flags.bag, game.flags.gear, game.flags.coins]
	if now != stamp:
		redraw()

func redraw() -> void:
	stamp = "%s|%s|%d" % [game.flags.bag, game.flags.gear, game.flags.coins]
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var titles := {"bag": "Inventory", "journal": "Journal", "wardrobe": "Wardrobe", "options": "Options"}
	var title: String = titles.get(mode, "")
	if npc != "":
		title = "%s  -  %s" % [Items.NPCS[npc].name, Items.NPCS[npc].title]
	if npc == "":
		hud.nav_bar(body, mode)
	var head := _row(body, 10)
	var name_label: Label = hud._heading(head, title, 24, Color("ffe08a"))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coins(head, game.flags.coins, 18)
	if npc != "":
		_button(head, "X", close, 40.0)
	hud.divider(body)
	match mode:
		"bag": _bag()
		"talk": _talk()
		"travel": _ferry()
		"shop": _shop()
		"craft": _craft()
		"journal": _journal()
		"wardrobe": _wardrobe()
		"options": _options()
	_recentre.call_deferred()

## Shrinks to the content and grows evenly from the middle of the screen.
func _recentre() -> void:
	hud.fit(scroll_box, body)
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = 0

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

func _text(parent: Node, text: String, size := 15, color := Color("f4ead4"), width := 0.0) -> Label:
	var l: Label = hud._label(parent, text, size, color)
	if width > 0.0:
		l.custom_minimum_size.x = width
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _button(parent: Node, text: String, action: Callable, width: float, enabled := true) -> Button:
	var b: Button = hud._button(parent, text, func():
		action.call()
		if visible:
			redraw.call_deferred(), width)
	b.custom_minimum_size.y = 34
	b.add_theme_font_size_override("font_size", 15)
	b.disabled = not enabled
	return b

func _coins(parent: Node, amount: int, size := 15) -> void:
	var r := _row(parent, 3)
	r.add_child(hud.picture("coin", size + 8))
	_text(r, str(amount), size, Color("ffd84a"))

## A square item slot with its icon, count and a rarity edge.
func _slot(parent: Node, id: String, amount: int, action: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(58, 58)
	b.focus_mode = Control.FOCUS_NONE
	var color: Color = Items.RARITY[Items.ITEMS[id].rarity] if id != "" else Color("5a4a78")
	for state in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(state, hud._frame("slot_hover" if state == "hover" else "slot", 4))
	parent.add_child(b)
	if id == "":
		return b
	var pic: TextureRect = hud.picture(Items.ITEMS[id].icon, 48)
	pic.position = Vector2(5, 4)
	b.add_child(pic)
	var edge := ColorRect.new()
	edge.color = color
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = Vector2(14, 51)
	edge.size = Vector2(30, 2)
	b.add_child(edge)
	if amount > 1:
		hud._label(b, str(amount), 14).position = Vector2(34, 32)
	b.mouse_entered.connect(func():
		if is_instance_valid(info):
			info.text = "%s\n%s" % [Items.ITEMS[id].name, Items.describe(id)]
			info.add_theme_color_override("font_color", color))
	b.pressed.connect(func():
		action.call()
		redraw.call_deferred())
	return b

## Category tabs and page buttons; returns the ids to show.
func _paged(ids: Array) -> Array:
	var cats: Array = []
	for id in ids:
		var c := Items.category(id[1] if id is Array else id)
		if not c in cats:
			cats.append(c)
	if not category in cats:
		category = cats[0] if not cats.is_empty() else ""
		page = 0
	if cats.size() > 1:
		var r := _row(body, 6)
		for c in cats:
			_button(r, c, func():
				category = c
				page = 0, 120.0, c != category)
	var shown: Array = ids.filter(func(id): return Items.category(id[1] if id is Array else id) == category)
	var pages := maxi(1, ceili(shown.size() / 5.0))
	page = clampi(page, 0, pages - 1)
	if pages > 1:
		var r := _row(body, 6)
		_button(r, "<", func(): page -= 1, 44.0, page > 0)
		_text(r, "Page %d / %d" % [page + 1, pages], 14)
		_button(r, ">", func(): page += 1, 44.0, page < pages - 1)
	return shown.slice(page * 5, page * 5 + 5)

const FILTERS := ["All", "Weapons", "Armour", "Trinkets", "Supplies"]
const SORTS := ["Type", "Rarity", "Value"]

func pick(id: String) -> void:
	selected = id
	redraw()

## Bag contents after the filter and sort.
func bag_items() -> Array:
	var ids: Array = Items.ITEMS.keys().filter(func(id): return Items.count(game.flags, id) > 0 and (filter == "All" or Items.category(id) == filter))
	if sort != "Type":
		var key := "rarity" if sort == "Rarity" else "value"
		ids.sort_custom(func(a, b): return Items.ITEMS[a][key] > Items.ITEMS[b][key])
	return ids

func _cell(parent: Node, id: String, amount: int, ghost := "") -> void:
	# a tap selects; a second tap on the same cell wears, drinks or takes off
	var again := id != "" and selected == id
	var b := _slot(parent, id, amount, func():
		if again:
			act(id)
		else:
			selected = id)
	if id != "" and selected == id:
		b.add_theme_stylebox_override("normal", hud._frame("slot_hover", 4))
	if id == "" and ghost != "":
		var l: Label = hud._label(b, ghost, 13, Color("d4cbec"))
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func worn(id: String) -> bool:
	return Items.ITEMS[id].kind == "gear" and game.flags.gear.get(Items.ITEMS[id].slot, "") == id and Items.count(game.flags, id) == 0

## The main button for an item: wear, drink or take off.
func act(id: String) -> void:
	if worn(id):
		game.town.take_off(Items.ITEMS[id].slot)
	elif Items.ITEMS[id].kind in ["gear", "use"]:
		game.town.use(id)

func _bag() -> void:
	var cols := _row(body, 16)
	# ---- what the frog is wearing, either side of its portrait ----
	var doll := _col(cols, 0.0, 6)
	var around := _row(doll, 6)
	var slot_ids: Array = Items.SLOTS.keys()
	var left := _col(around, 0.0, 4)
	preview = hud._face(120, 150)
	preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	around.add_child(preview)
	var right_side := _col(around, 0.0, 4)
	for i in slot_ids.size():
		var slot: String = slot_ids[i]
		_cell(left if i < 5 else right_side, game.flags.gear.get(slot, ""), 1, Items.SLOTS[slot])
	_animate_preview()
	var p: Node = game.player
	var big := _row(doll, 14)
	hud._heading(big, "%d HP" % p.max_hp, 18, Color("ff7a86"))
	hud._heading(big, "x%.2f dmg" % p.power(), 18, Color("ffb07a"))

	# ---- the satchel ----
	var mid := _col(cols, 0.0, 6)
	var tabs := _row(mid, 3)
	for f in FILTERS:
		_button(tabs, f, func():
			filter = f
			selected = "", 66.0, f != filter).add_theme_font_size_override("font_size", 13)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(350, 5 * 62)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	var ids := bag_items()
	for i in maxi(25, ids.size()):
		var id: String = ids[i] if i < ids.size() else ""
		_cell(grid, id, Items.count(game.flags, id) if id != "" else 0)
	_button(mid, "Sort: %s" % sort, func(): sort = SORTS[(SORTS.find(sort) + 1) % SORTS.size()], 160.0)

	_detail(_col(cols, 260.0, 4))

## One compared number: name, before/after bar, and the change.
func _change(side: Node, label: String, value: float, next: float, tone: Color, text: String) -> void:
	var r := _row(side, 6)
	_text(r, label, 12, tone).custom_minimum_size.x = 56
	Graphs.meter(r, value, tone, 130.0, 10.0, next)
	_text(r, text, 12, Graphs.UP if next > value + 0.001 else (Graphs.DOWN if next < value - 0.001 else Color("c8c4dc")))

func _icon_in(parent: Node, name: String, px: float) -> TextureRect:
	var pic: TextureRect = hud.picture(name, px)
	if pic.get_parent() == null:
		parent.add_child(pic)
	return pic

func _detail(side: VBoxContainer) -> void:
	if selected != "" and Items.count(game.flags, selected) < 1 and not worn(selected):
		selected = ""
	var now := Graphs.snapshot(game)
	if selected == "":
		_text(side, "Tap an item to inspect it.\nTap it again to wear or drink it.", 13, Color("c8c0e0"))
		Graphs.radar(side, hud.title_font, now, {}, 260.0, 190.0)
		return
	var it: Dictionary = Items.ITEMS[selected]
	var id := selected
	var wearing := worn(id)
	var other: String = game.flags.gear.get(it.get("slot", ""), "")
	# the new piece, and what it would replace
	var head := _row(side, 6)
	_icon_in(head, it.icon, 44)
	if it.kind == "gear" and not wearing and other != "":
		_text(head, "vs", 12, Color("a8a0c4"))
		_icon_in(head, Items.ITEMS[other].icon, 32).modulate.a = 0.75
	var title := _text(head, it.name, 15, Items.RARITY[it.rarity])
	title.custom_minimum_size.x = 150
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var about := _text(side, Items.describe(id), 12, Color("e0d8f4"))
	about.custom_minimum_size.x = 260
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var after := {}
	if it.kind == "gear":
		if wearing:
			_text(side, "Worn now", 13, Color("8ae89a"))
		else:
			after = Graphs.preview(game, id)
			var changed := 0
			var top := maxf(now.health, after.health) * 1.1
			if absf(after.health - now.health) >= 1.0:
				changed += 1
				_change(side, "HP", now.health / top, after.health / top, Color("ff7a86"), "%+d" % roundi(after.health - now.health))
			for axis in Graphs.AXES:
				var d: float = after[axis[0]] - now[axis[0]]
				if absf(d) > 0.0005 and axis[0] != "hp":      # shown as HP above
					changed += 1
					_change(side, axis[1], Graphs.share(axis[0], now[axis[0]]), Graphs.share(axis[0], after[axis[0]]), axis[2], "%+d%%" % roundi(d * 100.0))
			# skill cost has no axis of its own
			var cost: float = Items.compare(game.flags, id).get("cost", 0.0)
			if cost != 0.0:
				changed += 1
				_text(side, "%+d%% cheaper skills" % roundi(cost * 100.0), 12, Graphs.UP if cost > 0.0 else Graphs.DOWN)
			if changed == 0:
				_text(side, "No change to your numbers.", 12, Color("c8c4dc"))
	if wearing:
		if it.slot in ["weapon", "armour"]:
			_text(side, "Wear another to swap it.", 12, Color("a8a0c4"))
		else:
			_button(side, "Take off", func(): act(id), 240.0)
	elif it.kind == "gear":
		_button(side, "Equip", func(): act(id), 240.0)
	elif it.kind == "use":
		_button(side, "Use", func(): act(id), 240.0)
	else:
		_text(side, "Used in crafting and quests.", 12, Color("a8a0c4"))
	if it.kind == "gear":
		Graphs.radar(side, hud.title_font, now, after, 260.0, 150.0)

## Sound, comfort and control settings.
func _options() -> void:
	var o: Dictionary = game.options
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 10)
	body.add_child(grid)
	_text(grid, "Volume", 15)
	var vol := HSlider.new()
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = o.volume
	vol.custom_minimum_size = Vector2(330, 28)
	vol.value_changed.connect(func(x):
		o.volume = x
		game.apply_options())
	grid.add_child(vol)
	for entry in [["music", "Music"], ["shake", "Screen shake"], ["numbers", "Damage numbers"]]:
		_text(grid, entry[1], 15)
		_button(grid, "On" if o[entry[0]] else "Off", func():
			o[entry[0]] = not o[entry[0]]
			game.apply_options(), 110.0)
	_text(grid, "Touch controls", 15)
	var touch := _row(grid, 4)
	for mode_name in ["auto", "on", "off"]:
		_button(touch, mode_name.capitalize(), func():
			o.touch = mode_name
			game.apply_options(), 106.0, o.touch != mode_name)
	_text(grid, "Interface size", 15)
	var sizes := _row(grid, 4)
	for entry in [["Small", 0.9], ["Normal", 1.0], ["Large", 1.15]]:
		_button(sizes, entry[0], func():
			o.ui = entry[1]
			game.apply_options(), 106.0, not is_equal_approx(float(o.ui), entry[1]))
	var row := _row(body, 8)
	_button(row, "Save game", func():
		game.save_game()
		hud.toast("Game saved"), 160.0)
	_button(row, "Controls", func():
		close()
		hud.toggle_help(), 160.0)
	if not OS.has_feature("web"):
		_button(row, "Save and quit", func():
			game.save_game()
			get_tree().quit(), 160.0)

func _talk() -> void:
	var n: Dictionary = Items.NPCS[npc]
	var row := _row(body, 14)
	if n.sheet != "":
		var face: TextureRect = hud._face(100, 110)
		face.texture = preload("res://scripts/hero.gd").portrait(n.sheet)
		row.add_child(face)
	var col := _col(row, 440.0, 10)
	_text(col, n.get("after_line", {}).get(game.flags.sky, n.line), 16, Color("f4ead4"), 440.0)
	var response: String = Community.reaction(game.flags, npc)
	if response != "":
		_text(col, response, 14, Color("a8eac9"), 440.0)
	if Lore.VOICES.has(npc):
		var testimony: Array = Lore.voice(npc)
		if npc in game.flags.testimonies:
			_text(col, testimony[1], 14, Color("c8c0e0"), 440.0)
		else:
			_button(col, "Ask about the ages", func(): game.record_testimony(npc), 200.0)
	if npc == "aurel" and game.flags.sky == "" and game.flags.quests.get("cg_anchor", {}).get("done", false):
		_text(col, "The anchor is free. Do we tie Cloudgrove to the tree again, or fly on our own? This cannot be undone.", 15, Color("ffd84a"), 440.0)
		for pick in [["tie", "Re-tie the branch"], ["free", "Stay free"]]:
			_button(col, pick[1], func():
				if game.town.choose_sky(pick[0]):
					close(), 220.0)
	for id in Community.WORKS:
		if Community.WORKS[id].npc == npc and Community.tier(game.flags, id) == Community.MAX_TIER:
			hud.divider(col)
			hud._heading(col, "Community Chorus", 17, Color("a8eac9"))
			_text(col, "Bring %d %s for a peaceful gathering, or return to the monument to face a three-wave Chorus encounter." % [Community.cost(game.flags, id), Items.ITEMS[Community.material(id)].name], 14, Color("f4ead4"), 440.0)
			_button(col, "Host community gathering", func(): game.community_gathering(id), 250.0, Community.can_contribute(game.flags, id))
	var q: String = game.town.quest_of(npc)
	if q != "":
		var d: Dictionary = game.town.quest_data(q)
		hud.divider(col)
		hud._heading(col, d.name, 19, Color("ffd84a"))
		if d.has("ask"):
			_text(col, d.ask, 15, Color("d8d0ee"), 440.0)
		_text(col, game.town.objective(q), 15, Color("bfe8c0"))
		var pay := _row(col, 6)
		_text(pay, "Reward:", 14)
		_coins(pay, d.coins, 14)
		_text(pay, "%d XP" % d.xp, 14, Color("c8b8ff"))
		for id in d.reward:
			pay.add_child(hud.picture(Items.ITEMS[id].icon, 28))
			_text(pay, "%s x%d" % [Items.ITEMS[id].name, d.reward[id]], 14, Items.RARITY[Items.ITEMS[id].rarity])
		if not game.flags.quests.has(q):
			_button(col, "Accept quest", func(): game.town.accept(q), 200.0)
		else:
			_button(col, "Complete quest", func(): game.town.finish(q), 200.0, game.town.can_finish(q))
	var actions := _row(body, 8)
	if n.has("shop"):
		_button(actions, "Trade", func(): open("shop", npc), 150.0)
	if n.has("travel"):
		_button(actions, "Travel", func(): open("travel", npc), 150.0)
	if n.has("station"):
		_button(actions, "Forge" if n.station == "forge" else "Brew", func(): open("craft", npc), 150.0)
	_button(actions, "Farewell", close, 150.0)

func _ferry() -> void:
	_button(_row(body, 8), "Back", func(): open("talk", npc), 100.0)
	var Sky = preload("res://scripts/cloudgrove.gd")
	if npc == "gale":
		_button(body, "Down to Chimecross  -  free", func():
			if game.sky_ferry(false):
				close(), 300.0)
		return
	var old_enough: bool = game.player.level >= Sky.LEVEL
	_button(body, "Seed-pod to Cloudgrove  -  %d" % Sky.FEE if old_enough else "Cloudgrove  -  needs level %d" % Sky.LEVEL, func():
		if game.sky_ferry(true):
			close(), 300.0, old_enough and game.flags.coins >= Sky.FEE)
	var stops: Array = game.ferry_stops()
	if stops.is_empty():
		_text(body, "Walk out and stand beside a waystone first. Then I can hop you back to it.", 15, Color("d8d0ee"), 440.0)
		return
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	for stone in stops:
		var fee: int = game.ferry_fee(stone)
		_button(grid, "%s  -  %d" % [stone, fee], func():
			if game.ferry(stone):
				close(), 260.0, game.flags.coins >= fee)
	_text(body, "Fees are in Chimes. One way.", 13, Color("c8c0e0"))

func _shop() -> void:
	var tabs := _row(body, 8)
	_button(tabs, "Buy", func():
		tab = 0
		page = 0, 120.0, tab != 0)
	_button(tabs, "Sell", func():
		tab = 1
		page = 0, 120.0, tab != 1)
	_button(tabs, "Back", func(): open("talk", npc), 100.0)
	var ids: Array = Items.SHOPS[Items.NPCS[npc].shop] if tab == 0 else Items.ITEMS.keys().filter(func(id): return Items.count(game.flags, id) > 0 and Items.sell_price(id) > 0)
	if ids.is_empty():
		_text(body, "Your satchel holds nothing to sell.")
	for id in _paged(ids):
		var it: Dictionary = Items.ITEMS[id]
		var r := _row(body, 10)
		_slot(r, id, Items.count(game.flags, id), func(): pass)
		var c := _col(r, 330.0, 1)
		_text(c, it.name, 16, Items.RARITY[it.rarity])
		_text(c, Items.describe(id), 13, Color("c8c0e0"), 330.0)
		_coins(r, it.value if tab == 0 else Items.sell_price(id))
		if tab == 0:
			_button(r, "Buy", func(): game.town.buy(id), 90.0, game.flags.coins >= it.value)
		else:
			_button(r, "Sell", func(): game.town.sell(id), 90.0)
	info = _text(body, "", 13, Color("c8c0e0"), 560.0)

func _craft() -> void:
	var station: String = Items.NPCS[npc].station
	var recipes: Array = Items.RECIPES.filter(func(r): return r[0] == station)
	var tabs := _row(body, 8)
	_button(tabs, "Back", func(): open("talk", npc), 100.0)
	for recipe in _paged(recipes):
		var it: Dictionary = Items.ITEMS[recipe[1]]
		var r := _row(body, 10)
		_slot(r, recipe[1], recipe[2], func(): pass)
		var c := _col(r, 190.0, 1)
		_text(c, it.name, 16, Items.RARITY[it.rarity])
		_text(c, Items.describe(recipe[1]), 12, Color("c8c0e0"), 190.0)
		var needs := _row(r, 4)
		needs.custom_minimum_size.x = 220
		for id in recipe[3]:
			needs.add_child(hud.picture(Items.ITEMS[id].icon, 30))
			var have := Items.count(game.flags, id)
			_text(needs, "%d/%d" % [have, recipe[3][id]], 14, Color("8ae89a") if have >= recipe[3][id] else Color("ff8a7a")).tooltip_text = Items.ITEMS[id].name
		_coins(r, recipe[4], 14)
		_button(r, "Craft", func(): game.town.craft(recipe), 90.0, Items.can_craft(game.flags, recipe))
	info = _text(body, "", 13, Color("c8c0e0"), 560.0)

func _journal() -> void:
	var tabs := _row(body, 8)
	_button(tabs, "Story & Quests", func(): tab = 0, 180.0, tab != 0)
	_button(tabs, "Field Notes", func(): tab = 1, 180.0, tab != 1)
	if tab == 1:
		var visited: Array = game.flags.discovered_regions
		var here: String = game.zone_at(game.player.global_position)
		if not field_zone in visited:
			field_zone = here if here in visited else "Chimecross"
		_text(body, "Places discovered: %d / %d" % [visited.size(), Lore.NOTES.size()], 14, Color("bfe8c0"))
		var choices := GridContainer.new()
		choices.columns = 3
		choices.add_theme_constant_override("h_separation", 6)
		choices.add_theme_constant_override("v_separation", 6)
		body.add_child(choices)
		for zone in visited:
			_button(choices, zone, func(): field_zone = zone, 165.0, field_zone != zone)
		var entry: Array = Lore.note(field_zone)
		hud.divider(body)
		hud._heading(body, field_zone, 19, Color("ffd84a"))
		_text(body, entry[0], 16, Color("bfe8c0"), 520.0)
		_text(body, entry[1], 15, Color("f4ead4"), 520.0)
		var stability: int = Lore.resonance(game.flags, field_zone)
		_text(body, "Local resonance: %d/100  -  %s" % [stability, Lore.resonance_state(stability)], 14, Color("bfe8c0"))
		_text(body, "Helping local people, quieting Discords and restoring old monuments raises the local song. This does not change the weather.", 13, Color("c8c0e0"), 520.0)
		var relics: Array = Heritage.for_region(field_zone)
		if not relics.is_empty():
			hud._heading(body, "Historical Sites", 17, Color("ffd84a"))
			for id in relics:
				var state: String = Heritage.site_state(game.flags, id)
				if state == "Unknown":
					_text(body, "Unexplored landmark", 14, Color("c8c0e0"), 520.0)
				else:
					_text(body, "%s  -  %s" % [Heritage.SITES[id].name, state], 15, Color("bfe8c0"), 520.0)
					_text(body, Heritage.SITES[id].record, 13, Color("f4ead4"), 520.0)
					if state != "Restored":
						_text(body, "Return to the monument with %d %s to restore it." % [Heritage.SITES[id].count, Items.ITEMS[Heritage.SITES[id].material].name], 13, Color("c8c0e0"), 520.0)
					else:
						var stage: int = Community.tier(game.flags, id)
						_text(body, "%s — Community works %d/%d" % [Community.WORKS[id].name, stage, Community.MAX_TIER], 14, Color("bfe8c0"), 520.0)
						_text(body, Community.description(game.flags, id), 13, Color("f4ead4"), 520.0)
						_text(body, "Contribution: %d %s" % [Community.cost(game.flags, id), Items.ITEMS[Community.material(id)].name], 13, Color("c8c0e0"), 520.0)
						if stage == Community.MAX_TIER:
							_text(body, "Peaceful gatherings hosted: %d" % int(game.flags.community_gatherings.get(id, 0)), 13, Color("bfe8c0"), 520.0)
							_text(body, "Combat Chorus encounters cleared: %d" % int(game.flags.chorus_encounters.get(id, 0)), 13, Color("bfe8c0"), 520.0)
							_text(body, "Talk to the local keeper to host a gathering, or use the monument to fight a three-wave encounter. Solo or with AI allies.", 13, Color("c8c0e0"), 520.0)
		hud.divider(body)
		hud._heading(body, "Oral Histories", 18, Color("ffd84a"))
		var heard := 0
		for id in game.flags.testimonies:
			var account: Array = Lore.voice(id)
			if not account.is_empty():
				heard += 1
				_text(body, account[0], 15, Color("ffe08a"))
				_text(body, account[1], 13, Color("f4ead4"), 520.0)
		if heard == 0:
			_text(body, "No stories collected. Ask townsfolk about the ages to hear their accounts.", 14, Color("c8c0e0"), 520.0)
		hud.divider(body)
		hud._heading(body, "The Bellkeeper's Primer", 18, Color("ffd84a"))
		_text(body, "We were taught that the Great Tree holds our world, and the Bell gives its passing ages a rhythm. Yet even our elders disagree about what came before. A repaired bell can help a village without answering every question about the Great Bell.", 15, Color("f4ead4"), 520.0)
		_text(body, "Different places keep different stories. Ask, listen, and leave room for what you do not yet know.", 14, Color("c8c0e0"), 520.0)
		_text(body, "Bellkeeper Choruses travel together because no single note can carry every task. Your recruited companions are AI allies; online parties are not available yet.", 13, Color("c8c0e0"), 520.0)
		return
	var story: Array = game.quest_info()
	hud._heading(body, "Story:  %s" % story[0], 18, Color("ffd84a"))
	_text(body, story[1], 14, Color("f4ead4"), 520.0)
	hud.divider(body)
	hud._heading(body, "Quests", 18, Color("ffd84a"))
	var active: Array = game.town.active_quests()
	if active.is_empty():
		_text(body, "No quests yet. Look for a golden ! over townsfolk.", 14, Color("c8c0e0"))
	for q in active:
		var who: String = "the Notice Board" if q == "bounty" else Items.NPCS[Items.QUESTS[q].giver].name
		_text(body, "%s\n    %s%s" % [game.town.quest_data(q).name, game.town.objective(q), "    -  return to %s" % who if game.town.can_finish(q) else ""], 15)
	hud.divider(body)
	var done: int = game.flags.quests.values().filter(func(v): return v.get("done", false)).size()
	_text(body, "Quests finished %d/%d      Bounties %d\nChorlings %d/%d      Murmurs %d/%d      Bells %d/%d" % [done, Items.QUESTS.size(), game.flags.bounty,
		game.flags.chorlings.size(), Data.CHORLINGS.size(), game.flags.murmurs.size(), Data.MURMURS.size(), game.flags.bells_restored.size(), Data.GUARDIANS.size()], 14, Color("bfe8c0"))

func wear(part: String, id: String) -> void:
	game.flags.look[part] = id
	_wore()

func plain_look() -> void:
	game.flags.look = {}
	_wore()

func _wore() -> void:
	hud.portrait.texture = Hero.portrait(game.player.look_id())
	game.save_game()

## Walks, turns and swings so every angle can be judged.
func _animate_preview() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var step := fmod(t, 3.0)
	var col := int(t * 10.0) % 6 + 4
	if step > 2.4:
		col = 10 + mini(3, int((step - 2.4) / 0.15))
	preview.texture = Hero.sheet_frame(game.player.look_id(), int(t / 3.0) % 8, col)

func _wardrobe() -> void:
	var cols := _row(body, 18)
	preview = hud._face(240, 240)
	cols.add_child(preview)
	_animate_preview()
	var right := _col(cols, 0.0, 8)
	var look: Dictionary = game.flags.look
	var outfits := {}
	for id in Items.owned(game.flags, "armour"):
		outfits[Items.ITEMS[id].art] = Items.ITEMS[id].name
	var worn: String = game.player.armour_item()
	outfits[Items.ITEMS[worn].art] = Items.ITEMS[worn].name
	var hats: Dictionary = Look.HATS.duplicate()
	for id in Items.owned(game.flags, "armour"):
		if Items.ITEMS[id].has("hat"):
			hats[Items.ITEMS[id].hat] = Look.SET_HATS[Items.ITEMS[id].hat]
	for entry in [["Outfit", "outfit", outfits], ["Hat", "hat", hats]]:
		hud._heading(right, entry[0], 17)
		var r := GridContainer.new()
		r.columns = 3 if entry[1] == "outfit" else 4
		right.add_child(r)
		for id in entry[2]:
			_button(r, entry[2][id], func(): wear(entry[1], id), 150.0, look.get(entry[1], "") != id)
	var earned: Dictionary = game.earned_classes()
	if not earned.is_empty():
		hud._heading(right, "Regalia", 17)
		var grid := GridContainer.new()
		grid.columns = 4
		right.add_child(grid)
		var choices := {"": "Current class", "none": "None"}
		for id in earned:
			choices[id] = Paths.find(earned[id], id).name
		for id in choices:
			_button(grid, choices[id], func(): wear("regalia", id), 150.0, look.get("regalia", "") != id)
	var Sky = preload("res://scripts/cloudgrove.gd")
	hud._heading(right, "Cloudgrove dyes  -  %s (%d)" % [Sky.rank(int(game.flags.sky_rep)), int(game.flags.sky_rep)], 17)
	var dyes := GridContainer.new()
	dyes.columns = 3
	right.add_child(dyes)
	_button(dyes, "Undyed", func(): wear("dye", ""), 150.0, look.get("dye", "") != "")
	for id in Sky.DYES:
		var d: Array = Sky.DYES[id]
		var unlocked: bool = Sky.dye_open(id, game.flags)
		var note: String = d[0] if unlocked else "%s (%d%s)" % [d[0], d[2], "" if d[3] == "" else ", " + d[3]]
		_button(dyes, note, func(): wear("dye", id), 150.0, unlocked and look.get("dye", "") != id)
	_button(body, "Clear wardrobe", plain_look, 220.0, not look.is_empty())
	_text(body, "Appearance only. Weapon and armour stats are set on the Character tab (K).", 13, Color("c8c0e0"))
