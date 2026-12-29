extends Control
## North-up minimap. `span` is how many world units fit across.

var game: Node
## Wave 81: minimap zoom. Three stepped spans (close / classic / wide);
## smaller span = zoomed in. Persisted as options.minimap_span by
## game.gd, mirroring the Wave 61 camera zoom. The big chart (whole)
## ignores span, so zoom only ever changes the small minimap.
const SPANS := [18.0, 36.0, 72.0]
const SPAN_DEFAULT := 36.0
var span := SPAN_DEFAULT

## Any stored/input value -> a usable stepped span. NaN/garbage reads
## as the classic 36 (a corrupt save must never blank the minimap).
static func clamp_span(value: float) -> float:
	if is_nan(value) or is_inf(value):
		return SPAN_DEFAULT
	var best: float = SPANS[0]
	for step in SPANS:
		if absf(value - step) < absf(value - best):
			best = step
	return best

## dir > 0 zooms in (span shrinks), dir < 0 zooms out; ends clamp.
static func step_span(current: float, dir: int) -> float:
	var at := SPANS.find(clamp_span(current))
	return SPANS[clampi(at - dir, 0, SPANS.size() - 1)]

## Wave 94: quest tracker bearing. North is -Z, east is +X (same
## convention as the north marker / _to_map), so the tracker can say
## "120 paces NE" even on chart branches with no gold quest ring.
## Under 2 paces the objective is at your feet: "right here", never
## a meaningless "0 paces away" with a spinning bearing.
static func compass(from: Vector3, to: Vector3) -> String:
	var d := Vector2(to.x - from.x, to.z - from.z)
	if d.length() < 2.0:
		return "right here"
	var sector := int(round(atan2(d.x, -d.y) / (PI / 4.0))) & 7
	return "%d paces %s" % [int(d.length()), ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][sector]]
var whole := false
var atlas_filter := "all"
var local_atlas := false
var willow_chart_layouts:Dictionary={}
const RealmAtlas:=preload("res://scripts/realm_atlas.gd")
func shows(kind:String)->bool:
	return not whole or atlas_filter=="all" or atlas_filter==kind
## Briarhand keeps regional map lettering consistent with the storybook HUD.
var font: Font = preload("res://art/fonts/Briarhand-Bold.ttf")
const Zones := preload("res://scripts/zones.gd")
const Biome := preload("res://scripts/biome.gd")
const Interiors := preload("res://scripts/interiors.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
## x, z, height: mountains along the coast and in the high places
const PEAKS := [Vector3(-20, -52, 3.4), Vector3(-14, -53, 2.6), Vector3(-7, -52, 3.0), Vector3(64, -53, 2.4), Vector3(80, -52, 3.2),
	Vector3(87, -53, 4.0), Vector3(95, -52, 3.0), Vector3(101, -44, 2.4), Vector3(236, -53, 3.0), Vector3(243, -52, 4.2),
	Vector3(251, -53, 3.2), Vector3(272, -52, 3.6), Vector3(280, -53, 2.6), Vector3(188, 52, 3.0), Vector3(196, 53, 2.4), Vector3(-18, -43, 2.2)]
const BOUNDS := Rect2(-30, -58, 326, 116)
const Lebellia:=preload("res://scripts/lebellia.gd")

## QA 2026-12-22 Lite draws vs 200: canvas primitives do not batch
## in the Compatibility renderer -- every draw_circle/draw_rect is
## its own draw call, and the HUD is the dominant Lite term
## (orchard Lite 249 total, 53 with HUD hidden, minimap alone 64,
## of which 24 two-circle dots = 48). Queue dots/areas/painted
## trees as triangles and flush as ONE canvas triangle array;
## painter order inside the array matches queue order. Flush
## before any immediate draw that must stay on top (labels, quest
## arc, party/chorling/north marks).
var _batch_points := PackedVector2Array()
var _batch_colors := PackedColorArray()
var _batch_indices := PackedInt32Array()

# Reuse the same authored 14-vertex unit ring for every dot. Keep the
# original vector-precision conversion, multiply/add order and triangle fan.
# Only immutable shape geometry is cached; centres, colors and sizes stay live.
var _disc_unit := PackedVector2Array()

func _append_fan(base: int, count: int) -> void:
	for i in range(1, count - 1):
		_batch_indices.append(base)
		_batch_indices.append(base + i)
		_batch_indices.append(base + i + 1)

func _batch_poly(pts: PackedVector2Array, c: Color) -> void:
	var base := _batch_points.size()
	for pt in pts:
		_batch_points.append(pt)
		_batch_colors.append(c)
	_append_fan(base, pts.size())

func _batch_disc(centre: Vector2, r: float, c: Color) -> void:
	if _disc_unit.is_empty():
		for i in 14:
			var a := TAU * float(i) / 14.0
			_disc_unit.append(Vector2(cos(a), sin(a)))
	var base := _batch_points.size()
	for unit in _disc_unit:
		_batch_points.append(centre + unit * r)
		_batch_colors.append(c)
	_append_fan(base, _disc_unit.size())

func _flush_batch() -> void:
	if _batch_indices.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _batch_indices, _batch_points, _batch_colors)
	_batch_points.clear()
	_batch_colors.clear()
	_batch_indices.clear()

func _realm_id()->String:
	var id:=RealmAtlas.realm(game.player.global_position)
	if id=="chimecross" and not local_atlas and not RealmAtlas.H.home_holds(game.player.global_position):return ""
	return id

# A whole chart projects many static areas and dynamic dots per redraw.
# Its immutable atlas transform depends only on the live player position,
# viewport size and local-chart toggle. Recompute on any key change so map
# input and a region/resize transition never reuse a stale transform.
var _projection_valid := false
var _projection_pos := Vector3.ZERO
var _projection_size := Vector2.ZERO
var _projection_local := false
var _projection_bounds := Rect2()
var _projection_fit := Rect2()
var _projection_uses_fit := false

func _whole_projection() -> void:
	var c: Vector3 = game.player.global_position
	if _projection_valid and c == _projection_pos and size == _projection_size and local_atlas == _projection_local:
		return
	_projection_pos = c
	_projection_size = size
	_projection_local = local_atlas
	_projection_valid = true
	_projection_uses_fit = false
	var ring = load("res://scripts/lebellia_ring.gd")
	var rid: String = ring.at(c)
	if rid != "":
		_projection_bounds = ring.bounds(rid)
		return
	var outer = load("res://scripts/lebellia_outskirts.gd")
	var oid: String = outer.at(c)
	if oid != "":
		_projection_bounds = outer.bounds(oid)
		return
	var realm_id := _realm_id()
	if realm_id != "":
		_projection_bounds = RealmAtlas.bounds(realm_id)
		_projection_fit = RealmAtlas.fit(realm_id, size)
		_projection_uses_fit = true
		return
	_projection_bounds = Rect2(Vector2(Lebellia.CENTER.x, Lebellia.CENTER.z) - Lebellia.SIZE / 2, Lebellia.SIZE) if Lebellia.holds(c) else BOUNDS

func _to_map(p: Vector3) -> Vector2:
	# Small map projection reads live position, span and size.
	if not whole:
		var c: Vector3 = game.player.global_position
		return size / 2.0 + Vector2(p.x - c.x, p.z - c.z) * (size.x / span)
	_whole_projection()
	# Match the uncached expression's arithmetic order, including fitted
	# realm padding. Keep inverse click projection on its existing live path.
	if _projection_uses_fit:
		return _projection_fit.position + (Vector2(p.x, p.z) - _projection_bounds.position) / _projection_bounds.size * _projection_fit.size
	return (Vector2(p.x, p.z) - _projection_bounds.position) / _projection_bounds.size * size

## Inverse of _to_map for dropping a pin: chart point -> world spot.
## The whole Underroot chart is schematic, so it refuses (INF) rather
## than misplacing a pin in world coordinates.
func _from_map(pos: Vector2) -> Vector3:
	if not whole:
		var c: Vector3 = game.player.global_position
		var d := (pos - size / 2.0) / (size.x / span)
		return Vector3(c.x + d.x, 0, c.z + d.y)
	if preload("res://scripts/underroot/routes.gd").at(game.player.global_position) != "":
		return Vector3.INF
	var ring = load("res://scripts/lebellia_ring.gd")
	var rid: String = ring.at(game.player.global_position)
	if rid != "":
		var rb: Rect2 = ring.bounds(rid)
		var w := rb.position + pos / size * rb.size
		return Vector3(w.x, 0, w.y)
	var outer = load("res://scripts/lebellia_outskirts.gd")
	var oid: String = outer.at(game.player.global_position)
	if oid != "":
		var bounds: Rect2 = outer.bounds(oid)
		var w := bounds.position + pos / size * bounds.size
		return Vector3(w.x, 0, w.y)
	var realm_id := _realm_id()
	if realm_id != "":
		var f := RealmAtlas.fit(realm_id, size)
		if not f.has_point(pos):
			return Vector3.INF
		var b := RealmAtlas.bounds(realm_id)
		var w := b.position + (pos - f.position) / f.size * b.size
		return Vector3(w.x, 0, w.y)
	var bounds := Rect2(Vector2(Lebellia.CENTER.x, Lebellia.CENTER.z) - Lebellia.SIZE / 2, Lebellia.SIZE) if Lebellia.holds(game.player.global_position) else BOUNDS
	var w := bounds.position + pos / size * bounds.size
	return Vector3(w.x, 0, w.y)

## Click/tap the big chart to drop your pin; click the pin again or
## right-click anywhere on the chart to clear it. The small minimap
## keeps its click-to-open-the-map job and never sets pins.
## Wave 81: wheel over the small minimap zooms it (accept_event so the
## wheel never falls through to camera zoom in game._unhandled_input).
func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	var click := event as InputEventMouseButton
	if not click.pressed:
		return
	if not whole:
		if click.button_index == MOUSE_BUTTON_WHEEL_UP or click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if game != null and game.has_method("zoom_minimap"):
				game.zoom_minimap(1 if click.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			accept_event()
		return
	var pin: Variant = game.get("map_pin")
	var has_pin: bool = pin is Vector3 and (pin as Vector3).x != INF
	if click.button_index == MOUSE_BUTTON_RIGHT:
		if has_pin:
			game.map_pin = Vector3.INF
			game.say("Pin cleared.")
			queue_redraw()
		accept_event()
		return
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	if has_pin and click.position.distance_to(_to_map(pin)) <= 14.0:
		game.map_pin = Vector3.INF
		game.say("Pin cleared.")
	else:
		var at := _from_map(click.position)
		if at.x == INF:
			game.say("This survey chart is schematic — no pin can be dropped here.")
		else:
			game.map_pin = at
			game.say("Pin dropped — follow the pink pin on your minimap. Right-click the chart to clear it.")
	queue_redraw()
	accept_event()

## Your own pin: a pink teardrop, distinct from the gold quest ring,
## the Chorling diamond and blue party dots. Edge-clamped on the
## minimap so it always points the way; labelled with distance on
## the big chart.
## Silver-green marks for the next step of each open side quest, apart
## from the gold main-quest ring. Only those on the chart are drawn.
func side_marks() -> Array:
	var out: Array = []
	var flags: Dictionary = game.flags
	var tales: GDScript = load("res://scripts/side_tales.gd")
	for quest in tales.QUESTS:
		if tales.unlocked(flags, quest) and tales.stage(flags, quest) < quest.steps.size():
			out.append(quest.steps[tales.stage(flags, quest)][0])
	var tree: GDScript = load("res://scripts/treehouse.gd")
	if tree.offered(flags) and not tree.raised(flags) and tree.missing(flags).is_empty():
		for row in tree.SITES:
			out.append(row.at)
	return out

func _draw_side_marks() -> void:
	if whole and preload("res://scripts/underroot/routes.gd").at(game.player.global_position) != "":
		return
	for at in side_marks():
		var pos := _to_map(at)
		if not Rect2(Vector2(6, 6), size - Vector2(12, 12)).has_point(pos):
			continue
		var r := 6.0 if whole else 5.0
		var points := PackedVector2Array([pos + Vector2(0, -r), pos + Vector2(r, 0), pos + Vector2(0, r), pos + Vector2(-r, 0)])
		draw_colored_polygon(points, Color("a8d8a0"))
		points.append(points[0])
		draw_polyline(points, Color.BLACK, 1.5)

func _draw_map_pin() -> void:
	_draw_side_marks()
	var pin: Variant = game.get("map_pin")
	if not pin is Vector3 or (pin as Vector3).x == INF:
		return
	if whole and preload("res://scripts/underroot/routes.gd").at(game.player.global_position) != "":
		return
	var pos := _to_map(pin)
	if not whole:
		pos = size / 2.0 + (pos - size / 2.0).limit_length(size.x * 0.40)
	pos = pos.clamp(Vector2(10, 10), size - Vector2(10, 10))
	var tint := Color("ff4fa3")
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-5, -9), pos + Vector2(5, -9), pos]), tint)
	draw_circle(pos + Vector2(0, -9), 6.0, Color.BLACK)
	draw_circle(pos + Vector2(0, -9), 5.0, tint)
	draw_circle(pos + Vector2(0, -9), 2.0, Color.WHITE)
	if whole:
		var dist := int(round(game.player.global_position.distance_to(pin)))
		var text := "Your pin · %dm" % dist
		var px := 13
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var label_at := Vector2(clampf(pos.x - width / 2.0, 4.0, maxf(4.0, size.x - width - 4.0)), pos.y - 22.0 if pos.y > 40.0 else pos.y + 24.0)
		draw_string_outline(font, label_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color("2a1c10"))
		draw_string(font, label_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("ffd7ea"))

func _area(r: Rect2, c: Color) -> void:
	var a := _to_map(Vector3(r.position.x, 0, r.position.y))
	var b := _to_map(Vector3(r.end.x, 0, r.end.y))
	# QA 2026-12-22 Lite draws vs 200: the canvas HUD is the dominant
	# term (orchard Lite 249 total, 53 with HUD hidden; minimap alone
	# 64). Most _area calls are off-chart (83 interiors, river, arenas
	# on an 18-72-unit span) and issued empty draw_rect commands; skip
	# empty intersections before they reach the canvas.
	var seen := Rect2(a, b - a).intersection(Rect2(Vector2.ZERO, size))
	if seen.has_area():
		_batch_poly(PackedVector2Array([seen.position, Vector2(seen.end.x, seen.position.y), seen.end, Vector2(seen.position.x, seen.end.y)]), c)

## The painted land, clipped to the control, with a mark for every real tree and a few peaks.
func _painted() -> void:
	var a := _to_map(Vector3(Biome.MAP.position.x, 0, Biome.MAP.position.y))
	var b := _to_map(Vector3(Biome.MAP.end.x, 0, Biome.MAP.end.y))
	var full := Rect2(a, b - a)
	var seen := full.intersection(RealmAtlas.fit("chimecross",size) if whole and _realm_id()=="chimecross" else Rect2(Vector2.ZERO, size))
	if not seen.has_area():
		return
	var tex := Biome.map_texture()
	var per := tex.get_size() / full.size
	draw_texture_rect_region(tex, seen, Rect2((seen.position - full.position) * per, seen.size * per))
	var unit := (b.x - a.x) / Biome.MAP.size.x
	var r := unit * 0.9
	for t in Biome.trees:
		var m := _to_map(t[0])
		if not seen.grow(-r).has_point(m):
			continue
		_batch_poly(PackedVector2Array([m + Vector2(-0.5, 0), m + Vector2(0.5, 0), m + Vector2(0.5, r), m + Vector2(-0.5, r)]), Color("3a2a1a"))
		_batch_disc(m - Vector2(0, r * 0.3), r * 0.85, t[1])
		_batch_disc(m - Vector2(r * 0.25, r * 0.55), r * 0.4, (t[1] as Color).lightened(0.25))
	for peak in PEAKS:
		var m := _to_map(Vector3(peak.x, 0, peak.y))
		var h: float = unit * peak.z
		if not seen.grow(-h * 1.2).has_point(m):
			continue
		var top := m - Vector2(0, h)
		_batch_poly(PackedVector2Array([m + Vector2(-h, h * 0.4), top, m + Vector2(h, h * 0.4)]), Color("7a6650"))
		_batch_poly(PackedVector2Array([top, m + Vector2(h, h * 0.4), m + Vector2(h * 0.15, h * 0.4)]), Color("54432f"))
		_batch_poly(PackedVector2Array([top + Vector2(-h * 0.36, h * 0.5), top, top + Vector2(h * 0.36, h * 0.5)]), Color("f2efe4"))

## A name bent along a gentle arc, one letter at a time.
func _curved(text: String, centre: Vector2, size_px: int) -> void:
	var widths: Array = []
	var total := 0.0
	for ch in text:
		var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x + 1.0
		widths.append(w)
		total += w
	var x := -total / 2.0
	var radius := maxf(total * 1.1, 60.0)
	for i in text.length():
		var turn: float = (x + widths[i] / 2.0) / radius
		draw_set_transform(centre + Vector2(sin(turn), 1.0 - cos(turn)) * radius, turn)
		var from := Vector2(-widths[i] / 2.0, 0)
		draw_string_outline(font, from, text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 4, Color("2a1c10"))
		draw_string(font, from, text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, Color("fff2cc"))
		x += widths[i]
	draw_set_transform(Vector2.ZERO)

func _dot(p: Vector3, c: Color, r: float) -> void:
	var m := _to_map(p)
	if Rect2(Vector2.ZERO, size).has_point(m):
		_batch_disc(m, r + 1.0, Color.BLACK)
		_batch_disc(m, r, c)

func _underroot_map(id:String)->void:
	var r=preload("res://scripts/underroot/routes.gd")
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	draw_rect(Rect2(Vector2.ZERO,size),Color("#242a35"))
	if whole:
		# Schematic surveyed routes; not distances or world coordinates.
		var points:Dictionary={"underroot_landing":Vector2(.13,.23),"underroot_refuge":Vector2(.37,.23),"underroot_hushbell":Vector2(.62,.23),"underroot_accord":Vector2(.86,.23),"underroot_lumenwater":Vector2(.37,.73),"underroot_archive":Vector2(.62,.53),"underroot_annex":Vector2(.62,.83),"underroot_vault":Vector2(.86,.83)}
		for region in r.IDS:
			for target in r.LINKS[region].values():
				if not target in r.IDS or r.IDS.find(region)>=r.IDS.find(target):continue
				var locked:bool=((region=="underroot_annex" or target=="underroot_annex") and not game.unaa_awake()) or ((region=="underroot_vault" or target=="underroot_vault") and not game.vault_ready())
				draw_line(points[region]*size,points[target]*size,Color("#62606b") if locked else Color("#bca880"),2.0,true)
		var px:=clampi(int(size.x/56),10,17)
		for region in r.IDS:
			var pos:Vector2=points[region]*size
			var locked:bool=(region=="underroot_annex" and not game.unaa_awake()) or (region=="underroot_vault" and not game.vault_ready())
			var tint:=Color("#686875") if locked else Color("#f4cd78") if region==id else Color("#87beb3")
			draw_circle(pos,7.0,tint)
			var name:String=r.NAMES[region]+(" (locked)" if locked else "")
			if region=="underroot_landing":name="Survey Landing"
			var width:=font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			var at:=Vector2(clampf(pos.x-width/2,3.0,maxf(3.0,size.x-width-3.0)),pos.y+23.0)
			draw_string_outline(font,at,name,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color.BLACK)
			draw_string(font,at,name,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("#fff0d0"))
		return
	var centre:Vector3=r.CENTERS[id]
	_area(Rect2(centre.x-20,centre.z-13,40,26),Color("#53665d"))
	_area(Rect2(centre.x-18.5,centre.z-1.85,37,3.7),Color("#928775"))
	for side in r.LINKS[id]:
		var target:String=r.LINKS[id][side]
		var locked:bool=(target=="underroot_annex" and not game.unaa_awake()) or (target=="lebellia_trade" and not game.deep_progress.done.has("report")) or (target=="underroot_vault" and not game.vault_ready())
		_dot(r.port(id,side),Color("#80808c") if locked else Color("#c49cff"),4.0)
	if id=="underroot_vault":
		for site in preload("res://scripts/underroot/next_act.gd").SITES.values():_dot(centre+site,Color("#8fe1c3"),3.0)
	if id=="underroot_refuge":
		for site in preload("res://scripts/underroot/refuge.gd").SERVICE_POINTS.values():_dot(centre+site,Color("#8fe1c3"),3.0)
	for site in catalog.SITES.get(id,{}).values():_dot(centre+site.at,Color("#8fe1c3"),3.0)
	if id=="underroot_lumenwater":
		var field=preload("res://scripts/underroot/field_notes.gd")
		for key in field.RECORDS:
			if key in field.PUBLIC or game.deep_progress.observations.has(key):
				_dot(centre+field.RECORDS[key].at,Color("#f5d38d") if game.deep_progress.observations.has(key) else Color("#8fe1c3"),3.0)
	if id=="underroot_hushbell":
		for resident in preload("res://scripts/underroot/hushbell.gd").KEEPERS.values():_dot(centre+resident.at,Color("#c9bbef"),3.0)
	for e in game.enemies:
		if e.alive and r.at(e.global_position)==id:_dot(e.global_position,Color("#ff6b5a"),3.0)
	var goal:Vector3=game.quest_info()[2]
	var m:=_to_map(goal).clamp(Vector2(8,8),size-Vector2(8,8))
	m=size/2.0+(m-size/2.0).limit_length(size.x*.40)
	_flush_batch()
	draw_arc(m,7.0,0,TAU,16,Color("#ffd84a"),2.0)
	_dot(game.player.global_position,Color.WHITE,4.5)

func _realm_map(id:String)->void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("243f53") if id=="cloudgrove" else Color("254d4e") if id=="willowmere" else Color("304a38"))
	var districts:Array=RealmAtlas.districts(id)
	if id=="chimecross":
		_painted()
		for row in RealmAtlas.H.HOME:
			_area(row[1],Color(row[2]))

	else:
		if id=="cloudgrove":
			for r in Cloudgrove.rects():_area(r,Color("8cbaa3"))
		for row in districts:
			_area(Rect2(row[1],row[2],row[3],row[4]),Color("7e937a") if row[5]=="wild" else Color("92b783"))
		if id=="willowmere":
			_area(Rect2(-76,-131,6,4),Color("b8a47d"))
			_area(Rect2(-76,-153,6,6),Color("b8a47d"))
			for pair in [[-100,-75,"willowmere_reedgate"],[-100,-140,"willowmere_lilyglass"]]:
				if not willow_chart_layouts.has(pair[2]):
					willow_chart_layouts[pair[2]]=JSON.parse_string(FileAccess.get_file_as_string("res://content/regions/"+pair[2]+".json"))
				var layout:Variant=willow_chart_layouts[pair[2]]
				if not layout is Dictionary:continue
				for ob in layout.get("objects",[]):
					if ob.get("kind")!="box" or not ob.has("size") or not ob.has("position"):continue
					var m:String=ob.get("material","")
					if m not in ["path","water","cobble"] and not ob.get("solid",false):continue
					var a:Array=ob.position
					var s:Array=ob.size
					_area(Rect2(float(pair[0])+a[0]-s[0]*.5,float(pair[1])+a[2]-s[2]*.5,s[0],s[2]),Color("427b87") if m=="water" else Color("c8b997") if m in ["path","cobble"] else Color("63594c"))
			if whole:
				# Skiff route is schematic; water gap is not traversable land.
				draw_dashed_line(_to_map(Vector3(-100,0,-91.5)),_to_map(Vector3(-100,0,-121)),Color("d6c697"),2.0,5.0)
	_flush_batch()
	if whole:
		var f:=RealmAtlas.fit(id,size)
		var px:=clampi(int(size.x/82),9,13)
		var use_legend:bool=f.position.x>110.0
		for i in districts.size():
			var row:Array=districts[i]
			var p:=_to_map(Vector3(row[1]+row[3]*.5,0,row[2]+row[4]*.5))
			var title:String=str(i+1) if use_legend else row[0]
			var width:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			if use_legend:
				draw_circle(p,8.0,Color("344a49"))
				var side_count:=ceili(districts.size()/2.0)
				var legend_x:float=10.0 if i<side_count else f.end.x+10.0
				var legend_y:float=22.0+(i%side_count)*minf(23.0,(size.y-36.0)/maxi(1,side_count))
				draw_string(font,Vector2(legend_x,legend_y),str(i+1)+". "+str(row[0]),HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("fff2cc"))
			draw_string_outline(font,p-Vector2(width*.5,-px*.30),title,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color.BLACK)
			draw_string(font,p-Vector2(width*.5,-px*.30),title,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("fff2cc"))
	if shows("services"):
		for n in preload("res://scripts/items.gd").NPCS.values():_dot(n.at,Color("7affb0"),3.0)
		if id=="willowmere":
			for site in preload("res://scripts/willowmere.gd").SITES.values():_dot(Vector3(-100,0,-75)+site.at,Color("7affb0"),3.5)
	if shows("danger"):
		for e in game.enemies:
			if e.alive:_dot(e.global_position,Color("ff6b5a"),3.0)
		for d in Zones.DUNGEONS.values():_dot(d.door,Color("ddaaef"),3.5)
	if shows("travel"):
		for stone in game.WAYSTONES:_dot(game.WAYSTONES[stone],Color("c49cff"),3.5)
		if id=="willowmere":
			_dot(Vector3(-100,0,-60),Color("c49cff"),4.0)
			_dot(Vector3(-100,0,-91.5),Color("c49cff"),4.0)
			_dot(Vector3(-100,0,-121),Color("c49cff"),4.0)
		if id=="cloudgrove":_dot(Cloudgrove.landing(),Color("c49cff"),4.0)
	_dot(game.player.global_position,Color.WHITE,4.5)
	_flush_batch()
	if whole:draw_rect(Rect2(Vector2.ZERO,size),Color("c89a3a"),false,3.0)

## Nearby party members as blue dots (leader ringed gold). Only members
## inside presence range have a peer actor client-side, so far members
## simply have no dot yet; edge-clamping on the minimap still points
## toward a member just off-chart instead of vanishing.
func party_dots() -> Array:
	var out: Array = []
	var presence: Variant = game.get("shared_presence") if game else null
	if not is_instance_valid(presence):
		return out
	var peers: Dictionary = presence.get("peers")
	for row in presence.get("party_members"):
		if not row is Dictionary or not bool(row.get("online", false)):
			continue
		var id := str(row.get("id", ""))
		if id == "" or id == str(presence.get("peer_id")) or not peers.has(id):
			continue
		var actor: Variant = peers[id]
		if is_instance_valid(actor):
			out.append({"at": actor.global_position,
				"leader": id == str(presence.get("party_leader_id"))})
	return out

func _draw_party_dots() -> void:
	# Whole-map Underroot is schematic; world coords would misplace dots.
	if whole and preload("res://scripts/underroot/routes.gd").at(game.player.global_position) != "":
		return
	for dot in party_dots():
		var m := _to_map(dot.at)
		if whole:
			if not Rect2(Vector2.ZERO, size).has_point(m):
				continue
		else:
			m = size / 2.0 + (m - size / 2.0).limit_length(size.x * 0.40)
		draw_circle(m, 5.0, Color.BLACK)
		draw_circle(m, 4.0, Color("4aa3ff"))
		if dot.leader:
			draw_arc(m, 6.5, 0, TAU, 16, Color("ffd84a"), 1.5)

## The companion Chorling's show-map mark (chorling_abilities.gd),
## session-only on game.chorling_map_marker. Drawn last on every
## chart flavour; edge-clamped when the spot is off this chart, so
## it always points the way. Distinct from the gold quest ring:
## a coloured diamond in a pulsing ring, labelled on the big map.
func _draw_chorling_marker() -> void:
	var marker: Variant = game.get("chorling_map_marker")
	if not marker is Dictionary or (marker as Dictionary).is_empty():
		return
	var m: Dictionary = marker
	if float(m.get("expires", 0.0)) <= Time.get_ticks_msec() / 1000.0:
		return
	var at: Variant = m.get("at")
	if not at is Vector3:
		return
	var pos: Vector2
	var schematic: Variant = m.get("underroot_point", Vector2(-1, -1))
	var routes = preload("res://scripts/underroot/routes.gd")
	if whole and schematic is Vector2 and (schematic as Vector2).x >= 0.0 \
			and routes.at(game.player.global_position) != "":
		pos = (schematic as Vector2) * size
	else:
		pos = _to_map(at)
		if not whole:
			pos = size / 2.0 + (pos - size / 2.0).limit_length(size.x * 0.40)
	pos = pos.clamp(Vector2(14, 14), size - Vector2(14, 14))
	var tint := Color(str(m.get("color", "ffd84a")))
	var pulse := 9.0 + sin(Time.get_ticks_msec() / 220.0) * 2.0
	draw_arc(pos, pulse, 0, TAU, 20, tint, 2.0)
	var d := 5.0
	draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -d),
		pos + Vector2(d, 0), pos + Vector2(0, d), pos + Vector2(-d, 0)]), tint)
	draw_circle(pos, 1.8, Color("2a1c10"))
	if whole:
		var text := "%s's %s — %s" % [str(m.get("name", "")),
			str(m.get("mark", "mark")), str(m.get("label", ""))]
		var px := 13
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var label_at := Vector2(clampf(pos.x - width / 2.0, 4.0,
			maxf(4.0, size.x - width - 4.0)),
			pos.y - pulse - 6.0 if pos.y > 40.0 else pos.y + pulse + 16.0)
		draw_string_outline(font, label_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color("2a1c10"))
		draw_string(font, label_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("fff2cc"))

## North is always up on this chart (world -Z); label it so a new player
## can orient. The big chart is a labelled travel map, so it skips the mark.
func _draw_north_marker() -> void:
	if whole:
		return
	var px := 14
	var w := font.get_string_size("N", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var at := Vector2(size.x / 2.0 - w / 2.0, 16.0)
	draw_string_outline(font, at, "N", HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color("2a1c10"))
	draw_string(font, at, "N", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("fff2cc"))

func _draw() -> void:
	var ring=load("res://scripts/lebellia_ring.gd")
	var rid:String=ring.at(game.player.global_position)
	if rid!="":
		draw_rect(Rect2(Vector2.ZERO,size),Color("304d42"))
		_area(ring.bounds(rid),Color(ring.DATA[rid][2]))
		var c:Vector3=ring.DATA[rid][1]
		_area(Rect2(c.x-23,c.z-2.3,46,4.6),Color("cfba90"))
		_area(Rect2(c.x-4,c.z-12.5,8,5),Color("695144"))
		for side in [-1,1]:_dot(ring.gate(rid,side),Color("f5ce80"),4.0)
		if ring.CITY_GATES.has(rid):_dot(ring.inner_gate(rid),Color("f5ce80"),4.0)
		if ring.DUNGEON_DOORS.has(rid):_dot(ring.DUNGEON_DOORS[rid],Color("b988e2"),4.0)
		_dot(ring.citizen(rid),Color("b9eab2"),3.5)
		_dot(game.player.global_position,Color.WHITE,4.5)
		_flush_batch()
		_draw_party_dots()
		_draw_chorling_marker()
		_draw_map_pin()
		_draw_north_marker()
		return
	var outer=load("res://scripts/lebellia_outskirts.gd")
	var oid:String=outer.at(game.player.global_position)
	if oid!="":
		draw_rect(Rect2(Vector2.ZERO,size),Color("304d42"))
		var r:Rect2=outer.bounds(oid)
		_area(r,Color("8d9e70"))
		var c:Vector3=outer.LAYOUT[oid].centre
		_area(Rect2(c.x-23,-2.3,46,4.6),Color("cfba90"))
		_area(Rect2(c.x-4.5,-13,9,6),Color("695144"))
		_dot(outer.gate(oid,-1),Color("f5ce80"),4.0)
		if oid!=outer.IDS[-1]:_dot(outer.gate(oid,1),Color("f5ce80"),4.0)
		_dot(outer.citizen(oid),Color("b9eab2"),3.5)
		_dot(game.player.global_position,Color.WHITE,4.5)
		_flush_batch()
		_draw_party_dots()
		_draw_chorling_marker()
		_draw_map_pin()
		_draw_north_marker()
		return
	var routes=preload("res://scripts/underroot/routes.gd")
	var ur_id:=routes.at(game.player.global_position)
	if ur_id!="" and game.underroot_route_allowed():
		_underroot_map(ur_id)
		_flush_batch()
		_draw_party_dots()
		_draw_chorling_marker()
		_draw_map_pin()
		_draw_north_marker()
		return
	if Lebellia.holds(game.player.global_position):
		draw_rect(Rect2(Vector2.ZERO,size),Color("304d42"))
		_area(Rect2(Vector2(Lebellia.CENTER.x,Lebellia.CENTER.z)-Lebellia.SIZE/2,Lebellia.SIZE),Color("7d8f5d"))
		for d in Lebellia.layout().get("districts",[]):
			var w:=float(d.get("width",35))
			var depth:=float(d.get("depth",29))
			_area(Rect2(420+float(d.x)-w/2,float(d.z)-depth/2,w,depth),Color(str(d.color)).darkened(.12))
		_area(Rect2(403,-17,34,34),Color("cbb68b"))
		_area(Rect2(414,-6,12,12),Color("68513b"))
		for b in Lebellia.layout().get("buildings",[]):
			_area(Rect2(420+float(b.x)-float(b.w)/2,float(b.z)-float(b.d)/2,float(b.w),float(b.d)),Color("544433"))
		if shows("services"):
			for n in Lebellia.layout().get("npcs",[]):_dot(Lebellia.at(float(n.x),float(n.z)),Color("ffe0a1"),3.0)
		_dot(game.player.global_position,Color.WHITE,4.5)
		_flush_batch()
		_draw_party_dots()
		_draw_chorling_marker()
		_draw_map_pin()
		_draw_north_marker()
		return
	var local_id:=_realm_id()
	if local_id!="" and (whole or local_id!="chimecross" or RealmAtlas.H.home_holds(game.player.global_position)):
		_realm_map(local_id)
		_flush_batch()
		_draw_party_dots()
		_draw_chorling_marker()
		_draw_map_pin()
		_draw_north_marker()
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("2e5064") if whole else Color("0d0b16"))
	_painted()
	if not game.flags.warden:                       # the drought has dried the village stream
		for z in range(-25, 25):
			if absf(z - 1.2) > 1.5:
				_area(Rect2(Biome.river_x(z) - 1.0, z, 2.0, 1.05), Color("8a7048"))
	_area(Rect2(-4.5, -3, 9, 7), Color("8d8279"))
	if not whole:
		for r in Cloudgrove.rects():
			_area(r, Color("7fb89a"))
		for room in Interiors.LIST:
			var c: Vector3 = Interiors.centre(room)
			_area(Rect2(c.x - 6.0, c.z - 4.5, 12, 9), Color("7a5a3a"))
	for id in Zones.DUNGEONS:
		_area(Rect2(Zones.arena(id).x - 10.0, 102, 20, 16), Zones.DUNGEONS[id].color.darkened(0.3))
	for e in game.enemies:
		if e.alive and shows("danger"):
			_dot(e.global_position, Color("ff4a3a"), 7.0 if e.is_guardian() else 3.0)
	for a in game.allies:
		_dot(a.global_position, game.Data.COLORS[a.element], 3.0)
	_dot(game.villager.position, Color("ffe9a8"), 4.0)
	if shows("services"):
		for n in preload("res://scripts/items.gd").NPCS.values():
			_dot(n.at, Color("7affb0"), 3.5)
	if shows("travel"):
		for stone in game.WAYSTONES:
			_dot(game.WAYSTONES[stone], Color("c49cff") if stone in game.waystones else Color("5a5070"), 4.5)
	for id in Zones.DUNGEONS:
		var door: Vector3 = Zones.DUNGEONS[id].door
		if not shows("danger") or (whole and Cloudgrove.holds(door)):
			continue
		if whole:
			draw_rect(Rect2(_to_map(door) - Vector2(5, 5), Vector2(10, 10)), Zones.DUNGEONS[id].color.lightened(0.4))
		else:
			_dot(door, Zones.DUNGEONS[id].color.lightened(0.4), 4.5)
	var goal: Vector3 = game.quest_info()[2]
	var m := _to_map(goal).clamp(Vector2(8, 8), size - Vector2(8, 8))
	if not whole:
		m = size / 2.0 + (m - size / 2.0).limit_length(size.x * 0.40)
	_flush_batch()
	draw_arc(m, 7.0 + sin(Time.get_ticks_msec() / 200.0) * 2.0, 0, TAU, 16, Color("ffd84a"), 2.0)
	_dot(game.player.global_position, Color.WHITE, 4.5)
	_flush_batch()
	if whole:
		# Inked travel-chart border and corner marks; only the presentation changes.
		draw_rect(Rect2(Vector2.ZERO, size), Color("c89a3a"), false, 3.0)
		var stroke := Color("e4c58b", 0.68)
		for corner in [Vector2(9, 9), Vector2(size.x - 9, 9), Vector2(9, size.y - 9), size - Vector2(9, 9)]:
			var hx := -1.0 if corner.x > size.x * 0.5 else 1.0
			var hy := -1.0 if corner.y > size.y * 0.5 else 1.0
			draw_line(corner, corner + Vector2(hx * 18.0, 0), stroke, 1.5)
			draw_line(corner, corner + Vector2(0, hy * 18.0), stroke, 1.5)
		var names: Array = [["Chimecross", -8, -9], ["Rimeshelf", -8, -38], ["Orchard", 25, -8], ["Bell Tower", 59, 11], ["Fogwood", 45, -34], ["Weeping Roots", 42, 41], ["Storm Crown", 93, -12]]
		for zone in Zones.LIST:
			names.append(["%s %d" % [zone.name, zone.level], zone.at.x + 30.0, zone.at.y + 25.0])
		var px := clampi(int(size.x / 72.0), 9, 15)
		for z in names:
			_curved(z[0], _to_map(Vector3(z[1], 0, z[2])), px)
	_flush_batch()
	_draw_party_dots()
	_draw_chorling_marker()
	_draw_map_pin()
	_draw_north_marker()
