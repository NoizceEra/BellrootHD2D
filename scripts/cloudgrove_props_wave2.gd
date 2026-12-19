extends RefCounted
## Places the Cloudgrove wave 2 GLB prop kit (art/models/cloudgrove_wave2) on the islands that decor wave 2
## left bare. One MultiMesh per prop kind per 60 m x-band, range-culled (patch
## streaming, opt 2026-12-18), no collision, no lights, no shadows, no weather.
## Tall props stay off the camera-facing south rim; nothing sits at a bridge mouth.
const Cloud := preload("res://scripts/cloudgrove.gd")
const Env := preload("res://scripts/lebellia_environment.gd")
const KIT := "res://art/models/cloudgrove_wave2/"
const INSET := .8
## Plan rows: [index in Cloudgrove.ISLES, [[kind, edge N|S|W|E, t along that edge 0..1], ...]]
const PLAN := [
	[2, [["bell_lantern", "W", .25], ["bell_lantern", "E", .25], ["bell_lantern", "W", .75], ["bell_lantern", "E", .75], ["signpost", "N", .2]]],
	[4, [["wind_chime_cluster", "N", .25], ["kite_pole", "N", .75], ["cloud_moss_tuft", "S", .25], ["cloud_moss_tuft", "S", .75], ["wind_chime_cluster", "E", .5]]],
	[8, [["bell_lantern", "W", .3], ["bell_lantern", "E", .3], ["cloud_moss_tuft", "S", .85], ["signpost", "N", .8]]],
	[12, [["bell_lantern", "N", .2], ["bell_lantern", "N", .8], ["hanging_planter", "W", .5], ["signpost", "E", .3]]],
	[13, [["signpost", "N", .3], ["cloud_moss_tuft", "S", .3], ["hanging_planter", "W", .5]]],
	[14, [["hanging_planter", "N", .25], ["hanging_planter", "N", .75], ["bell_lantern", "E", .5]]],
	[15, [["bell_lantern", "N", .2], ["bell_lantern", "N", .8], ["cloud_moss_tuft", "S", .5]]],
	[16, [["signpost", "N", .3], ["cloud_moss_tuft", "S", .3], ["bell_lantern", "W", .5]]],
	[17, [["bell_lantern", "N", .25], ["bell_lantern", "N", .75], ["cloud_moss_tuft", "S", .5]]],
	[18, [["bell_lantern", "N", .2], ["hanging_planter", "N", .8]]],
	[19, [["cloud_moss_tuft", "S", .25], ["signpost", "N", .3], ["bell_lantern", "W", .5]]],
	[20, [["market_awning", "N", .3], ["bunting_string", "N", .75], ["rope_crate_stack", "S", .7], ["wind_chime_cluster", "E", .5]]],
	[21, [["market_awning", "N", .25], ["market_awning", "N", .75], ["rope_crate_stack", "S", .4], ["signpost", "E", .5]]],
	[23, [["hanging_planter", "N", .15], ["hanging_planter", "N", .5], ["hanging_planter", "N", .85], ["cloud_moss_tuft", "S", .3], ["cloud_moss_tuft", "S", .7], ["wind_chime_cluster", "W", .5]]],
	[24, [["bell_lantern", "N", .2], ["bell_lantern", "N", .8], ["hanging_planter", "W", .5]]],
	[25, [["bunting_string", "N", .25], ["bunting_string", "N", .75], ["wind_chime_cluster", "E", .5], ["wind_chime_cluster", "W", .5]]],
	[26, [["cloud_moss_tuft", "S", .3], ["signpost", "N", .3], ["wind_chime_cluster", "W", .5]]],
	[27, [["cloud_moss_tuft", "S", .5], ["signpost", "N", .5]]],
	[28, [["laundry_line", "N", .2], ["laundry_line", "N", .5], ["laundry_line", "N", .8], ["hanging_planter", "E", .5], ["kite_pole", "W", .5]]],
	[29, [["cloud_moss_tuft", "S", .2], ["cloud_moss_tuft", "S", .8], ["bell_lantern", "W", .3], ["bell_lantern", "E", .3], ["wind_chime_cluster", "N", .5]]],
]

## Local-to-centre placements: [{kind, edge, island, local: Vector3, yaw: float}]. Lite keeps every third piece.
static func placements(lite: bool) -> Array:
	var out := []
	var n := 0
	for row in PLAN:
		var r: Rect2 = Cloud.ISLES[row[0]]
		for p in row[1]:
			n += 1
			if lite and (n - 1) % 3 != 0:
				continue
			var placed := _place(row[0], r, p[0], p[1], p[2])
			if not placed.is_empty():
				out.append(placed)
	return out

## Footprint half extents [x, z] before yaw, from art/models/cloudgrove_wave2/MANIFEST.json.
const HALF := {
	"wind_chime_cluster": Vector2(.44, .2), "kite_pole": Vector2(.64, .14), "laundry_line": Vector2(1.62, .12),
	"hanging_planter": Vector2(.43, .18), "bunting_string": Vector2(2.13, .13), "rope_crate_stack": Vector2(.74, .54),
	"signpost": Vector2(.95, .16), "cloud_moss_tuft": Vector2(.41, .35), "market_awning": Vector2(1.35, .63), "bell_lantern": Vector2(.43, .21),
}
## Uniform scale per kind (pivot is base-centre). Small props were too small at the game camera distance;
## big ones (stall, crates, strings) get a lighter bump so they do not crowd the islands.
const SCALE := {
	"wind_chime_cluster": 1.35, "kite_pole": 1.3, "laundry_line": 1.15, "hanging_planter": 1.35,
	"bunting_string": 1.15, "rope_crate_stack": 1.2, "signpost": 1.3, "cloud_moss_tuft": 1.4,
	"market_awning": 1.15, "bell_lantern": 1.35,
}
const BRIDGE_CLEAR := 1.6
const NUDGES := [0.0, .05, -.05, .1, -.1, .15, -.15, .2, -.2, .25, -.25, .3, -.3, .35, -.35, .4, -.4]

## One piece on an island edge, slid along the edge off any bridge mouth; empty if there is no clear spot.
static func _place(island: int, r: Rect2, kind: String, edge: String, t0: float) -> Dictionary:
	var along_x := edge == "N" or edge == "S"
	var yaw := 0.0 if along_x else PI / 2.0
	var h: Vector2 = HALF.get(kind, Vector2(.5, .5)) * float(SCALE.get(kind, 1.0))
	var half := h if along_x else Vector2(h.y, h.x)
	for d in NUDGES:
		var t: float = t0 + d
		var at := Vector3.ZERO
		match edge:
			"N":
				at = Vector3(r.position.x + t * r.size.x, 0.0, r.position.y + INSET)
			"S":
				at = Vector3(r.position.x + t * r.size.x, 0.0, r.end.y - INSET)
			"W":
				at = Vector3(r.position.x + INSET, 0.0, r.position.y + t * r.size.y)
			_:
				at = Vector3(r.end.x - INSET, 0.0, r.position.y + t * r.size.y)
		if at.x - half.x < r.position.x + .4 or at.x + half.x > r.end.x - .4 or at.z - half.y < r.position.y + .4 or at.z + half.y > r.end.y - .4:
			continue
		var fp := Rect2(Vector2(at.x - half.x, at.z - half.y), half * 2.0)
		var blocked := false
		for b in Cloud.BRIDGES:
			if fp.intersects(Rect2(b.position - Vector2(BRIDGE_CLEAR, BRIDGE_CLEAR), b.size + Vector2(BRIDGE_CLEAR, BRIDGE_CLEAR) * 2.0)):
				blocked = true
				break
		if not blocked:
			return {"kind": kind, "edge": edge, "island": island, "local": at, "yaw": yaw}
	return {}

static func dress(parent: Node3D, center: Vector3, _bridges: Array, lite: bool) -> void:
	var by_kind := {}
	for p in placements(lite):
		if not by_kind.has(p.kind):
			by_kind[p.kind] = []
		by_kind[p.kind].append(p)
	var host := Node3D.new()
	host.name = "CloudgroveProps2"
	host.set_meta("cloudgrove_props_wave2", true)
	parent.add_child(host)
	for kind in by_kind:
		var path: String = KIT + kind + ".glb"
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var inst := scene.instantiate()
		var mi := _first_mesh(inst)
		if mi == null:
			inst.free()
			continue
		# Patch streaming (opt 2026-12-18 22:45): one batch per kind spanned
		# every island (~340 m), so its AABB was always in frustum and all
		# kinds drew map-wide. Split each kind into 60 m x-bands recentred
		# on their centroid (instance world positions unchanged) and range-
		# cull at 58 m + band spread, so the nearest prop in a band stays
		# visible to the standard 58 m while far bands stop drawing.
		var bands := {}
		for p: Dictionary in by_kind[kind]:
			var band := int(floor((p.local as Vector3).x / 60.0))
			if not bands.has(band):
				bands[band] = []
			bands[band].append(p)
		for band in bands:
			var list: Array = bands[band]
			var centroid := Vector3.ZERO
			for p: Dictionary in list:
				centroid += center + p.local
			centroid /= list.size()
			var spread := 0.0
			for p: Dictionary in list:
				spread = maxf(spread, centroid.distance_to(center + p.local))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mi.mesh
			mm.instance_count = list.size()
			for i in list.size():
				var p: Dictionary = list[i]
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, p.yaw).scaled(Vector3.ONE * float(SCALE.get(kind, 1.0))), center + p.local - centroid) * mi.transform)
			var node := MultiMeshInstance3D.new()
			node.name = "Props_%s_%d" % [kind, band]
			node.position = centroid
			node.multimesh = mm
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 58.0 + spread
			node.visibility_range_end_margin = 6.0
			# Same vertex-colour shader every other Blender environment prop uses (lebellia_environment.gd);
			# without it the GLB's vertex colours do not render and the kit shows up flat white.
			if Env.material == null:
				Env.material = ShaderMaterial.new()
				Env.material.shader = Env.SHADER
			node.material_override = Env.material
			node.set_meta("cloudgrove_prop_kind", kind)
			node.set_meta("cloudgrove_prop_band", band)
			host.add_child(node)
		inst.free()

static func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := _first_mesh(c)
		if m != null:
			return m
	return null
