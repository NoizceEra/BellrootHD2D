extends Control
## North-up minimap. `span` is how many world units fit across.

var game: Node
var span := 36.0
var whole := false
var atlas_filter := "all"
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

func _to_map(p: Vector3) -> Vector2:
	if whole:
		var bounds:=Rect2(Vector2(Lebellia.CENTER.x,Lebellia.CENTER.z)-Lebellia.SIZE/2,Lebellia.SIZE) if Lebellia.holds(game.player.global_position) else BOUNDS
		return (Vector2(p.x, p.z) - bounds.position) / bounds.size * size
	var c: Vector3 = game.player.global_position
	return size / 2.0 + Vector2(p.x - c.x, p.z - c.z) * (size.x / span)

func _area(r: Rect2, c: Color) -> void:
	var a := _to_map(Vector3(r.position.x, 0, r.position.y))
	var b := _to_map(Vector3(r.end.x, 0, r.end.y))
	draw_rect(Rect2(a, b - a).intersection(Rect2(Vector2.ZERO, size)), c)

## The painted land, clipped to the control, with a mark for every real tree and a few peaks.
func _painted() -> void:
	var a := _to_map(Vector3(Biome.MAP.position.x, 0, Biome.MAP.position.y))
	var b := _to_map(Vector3(Biome.MAP.end.x, 0, Biome.MAP.end.y))
	var full := Rect2(a, b - a)
	var seen := full.intersection(Rect2(Vector2.ZERO, size))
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
		draw_line(m, m + Vector2(0, r), Color("3a2a1a"), 1.0)
		draw_circle(m - Vector2(0, r * 0.3), r * 0.85, t[1])
		draw_circle(m - Vector2(r * 0.25, r * 0.55), r * 0.4, (t[1] as Color).lightened(0.25))
	for peak in PEAKS:
		var m := _to_map(Vector3(peak.x, 0, peak.y))
		var h: float = unit * peak.z
		if not seen.grow(-h * 1.2).has_point(m):
			continue
		var top := m - Vector2(0, h)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-h, h * 0.4), top, m + Vector2(h, h * 0.4)]), Color("7a6650"))
		draw_colored_polygon(PackedVector2Array([top, m + Vector2(h, h * 0.4), m + Vector2(h * 0.15, h * 0.4)]), Color("54432f"))
		draw_colored_polygon(PackedVector2Array([top + Vector2(-h * 0.36, h * 0.5), top, top + Vector2(h * 0.36, h * 0.5)]), Color("f2efe4"))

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
		draw_circle(m, r + 1.0, Color.BLACK)
		draw_circle(m, r, c)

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
	draw_arc(m,7.0,0,TAU,16,Color("#ffd84a"),2.0)
	_dot(game.player.global_position,Color.WHITE,4.5)

func _draw() -> void:
	var routes=preload("res://scripts/underroot/routes.gd")
	var ur_id:=routes.at(game.player.global_position)
	if ur_id!="" and game.underroot_route_allowed():
		_underroot_map(ur_id)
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
	draw_arc(m, 7.0 + sin(Time.get_ticks_msec() / 200.0) * 2.0, 0, TAU, 16, Color("ffd84a"), 2.0)
	_dot(game.player.global_position, Color.WHITE, 4.5)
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
