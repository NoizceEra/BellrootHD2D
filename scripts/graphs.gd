extends RefCounted
## Drawn stat widgets shared by the inventory, hero and skill screens.

const Items := preload("res://scripts/items.gd")
const GOLD := Color("c89a3a")
const UP := Color("7ee08a")
const DOWN := Color("ff7a6a")
## key, label, colour
const AXES := [["power", "Power", Color("ff9a5a")], ["hp", "Health", Color("ff5a6a")], ["ward", "Defence", Color("9ab8ff")],
	["haste", "Haste", Color("c49cff")], ["speed", "Speed", Color("6ae8b0")], ["crit", "Crit", Color("ffd84a")]]

## A horizontal bar. `after` >= 0 shows what a change would add (green) or take (red).
class Meter extends Control:
	var value := 0.0
	var after := -1.0
	var tone := Color.WHITE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.04, 0.02, 0.09, 0.9))
		var now := clampf(value, 0.0, 1.0)
		var next := now if after < 0.0 else clampf(after, 0.0, 1.0)
		draw_rect(Rect2(1, 1, (size.x - 2) * minf(now, next), size.y - 2), tone)
		if absf(next - now) > 0.001:
			draw_rect(Rect2(1 + (size.x - 2) * minf(now, next), 1, (size.x - 2) * absf(next - now), size.y - 2), Color("7ee08a") if next > now else Color("ff7a6a"))
		draw_rect(Rect2(1, 1, (size.x - 2) * minf(now, next), (size.y - 2) * 0.4), Color(1, 1, 1, 0.18))
		draw_rect(r, Color(0.62, 0.47, 0.2), false, 1.0)

## Filled diamonds for ranks.
class Pips extends Control:
	var filled := 0
	var total := 3
	var tone := Color("ffd84a")

	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in total:
			var c := Vector2(6.0 + i * 12.0, size.y / 2.0)
			var shape := PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)])
			draw_colored_polygon(shape, tone if i < filled else Color(0.08, 0.05, 0.14))
			shape.append(shape[0])
			draw_polyline(shape, Color("c89a3a"), 1.0)

## Six-sided chart of how close each stat is to its cap. `after` overlays a preview.
class Radar extends Control:
	var now: Array = []
	var after: Array = []
	var names: Array = []
	var tones: Array = []
	var font: Font
	var parchment:=false

	func _point(i: int, share: float) -> Vector2:
		var reach := minf(size.x / 2.0 - 46.0, size.y / 2.0 - 16.0)
		return size / 2.0 + Vector2.UP.rotated(i * TAU / 6.0) * reach * share

	func _shape(values: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 6:
			out.append(_point(i, 0.08 + 0.92 * clampf(values[i], 0.0, 1.0)))
		return out

	func _outline(values: Array, tone: Color, fill: float) -> void:
		var shape := _shape(values)
		draw_colored_polygon(shape, Color(tone, fill))
		shape.append(shape[0])
		draw_polyline(shape, tone, 2.0, true)

	func _draw() -> void:
		for ring in [0.34, 0.67, 1.0]:
			var web := _shape([ring, ring, ring, ring, ring, ring])
			web.append(web[0])
			draw_polyline(web,Color("a99b79") if parchment else Color(0.7,0.62,0.9,0.28),1.0,true)
		for i in 6:
			draw_line(size/2.0,_point(i,1.0),Color("c4b48d") if parchment else Color(0.7,0.62,0.9,0.2),1.0,true)
		_outline(now,Color("526d4e") if parchment else Color("ffd84a"),0.30)
		if not after.is_empty():
			_outline(after, Color("7ee08a"), 0.18)
		for i in 6:
			var at := _point(i, 1.0) + Vector2.UP.rotated(i * TAU / 6.0) * Vector2(26, 10)
			draw_string(font,at+Vector2(-36,4),names[i],HORIZONTAL_ALIGNMENT_CENTER,72,14 if parchment else 12,Color("493829") if parchment else tones[i])

static func meter(parent: Node, value: float, tone: Color, width: float, height := 12.0, after := -1.0) -> Meter:
	var m := Meter.new()
	m.value = value
	m.after = after
	m.tone = tone
	m.custom_minimum_size = Vector2(width, height)
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(m)
	return m

static func pips(parent: Node, filled: int, total: int) -> Pips:
	var p := Pips.new()
	p.filled = filled
	p.total = total
	p.custom_minimum_size = Vector2(total * 12.0, 12)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(p)
	return p

static func radar(parent: Node, font: Font, now: Dictionary, after: Dictionary, width: float, height: float) -> Radar:
	var r := Radar.new()
	r.font = font
	r.now = shares(now)
	r.after = [] if after.is_empty() else shares(after)
	r.names = AXES.map(func(a): return a[1])
	r.tones = AXES.map(func(a): return a[2])
	r.custom_minimum_size = Vector2(width, height)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

## The numbers that matter, as the frog stands.
static func snapshot(game: Node) -> Dictionary:
	var p: Node = game.player
	return {"health": p.max_hp, "damage": p.power(), "power": p.bonus("power"), "hp": p.bonus("hp"), "ward": p.bonus("ward"),
		"haste": p.bonus("haste"), "speed": p.bonus("speed"), "crit": p.bonus("crit")}

## The same numbers if `id` were worn instead. Nothing is left changed.
static func preview(game: Node, id: String) -> Dictionary:
	var p: Node = game.player
	var gear: Dictionary = game.flags.gear.duplicate()
	var hp: float = p.hp
	var mana: float = p.mana
	game.flags.gear[Items.ITEMS[id].slot] = id
	p.refresh_stats()
	var out := snapshot(game)
	game.flags.gear = gear
	p.refresh_stats()
	p.hp = hp
	p.mana = mana
	return out

static func share(key: String, value: float) -> float:
	# speed can be negative in plate, so its scale starts there
	if key == "speed":
		return (value + 0.08) / (Items.CAPS.speed + 0.08)
	return value / Items.CAPS[key]

static func shares(snap: Dictionary) -> Array:
	return AXES.map(func(a): return share(a[0], snap[a[0]]))
