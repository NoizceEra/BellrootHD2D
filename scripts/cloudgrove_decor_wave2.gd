extends RefCounted
## Cloudgrove decorating wave 2: lived-in island rims and bridge bunting.
## One merged vertex-coloured mesh, one surface, no collision, no lights, no weather.
## Pieces sit on the rim of authored walkable land (local +Z of a piece faces outward),
## never at bridge mouths, never on the central x axis, and the camera-facing
## (south) rim only gets low pieces.
const Cloudgrove := "res://scripts/cloudgrove.gd"

## [island index in Cloudgrove.ISLES, south kinds, north kinds, side kinds, lite cap per edge, in lite]
const SPECS := [
	[0, ["flower_box"], ["signpost"], ["lantern_post"], 1, true],
	[1, ["flower_box", "moss_planter"], ["stall", "signpost", "lantern_post"], ["lantern_post", "signpost"], 1, false],
	[3, ["flower_box", "moss_planter"], ["laundry", "kite", "chime"], ["chime", "lantern_post"], 2, true],
	[5, ["flower_box", "moss_planter"], ["chime", "kite"], ["chime"], 1, false],
	[6, ["moss_planter", "flower_box"], ["chime", "signpost", "kite"], ["signpost"], 1, false],
	[7, ["flower_box", "moss_planter"], ["kite", "laundry"], ["chime", "signpost"], 1, false],
	[9, ["rope_coil", "crate_stack"], ["signpost", "lantern_post"], ["lantern_post", "crate_stack"], 2, true],
	[10, ["flower_box", "moss_planter"], ["chime", "laundry"], ["chime"], 1, false],
	[11, ["flower_box", "moss_planter"], ["kite", "chime", "laundry"], ["chime", "kite"], 1, false],
	[22, ["crate_stack", "rope_coil"], ["lantern_post", "crate_stack"], ["rope_coil", "lantern_post"], 2, true],
]
## Heights used by the camera-line rule: south-rim pieces must stay at or under SOUTH_MAX_H.
const KIND_H := {"flower_box": .45, "crate_stack": .95, "rope_coil": .45, "moss_planter": .3,
	"chime": 1.9, "laundry": 1.65, "kite": 2.9, "signpost": 1.6, "lantern_post": 2.3, "stall": 1.95}
const SOUTH_MAX_H := 1.0
const RIM_INSET := .8
const SPACING := 3.0
const MIN_GAP := 1.8
const BRIDGE_CLEAR := 1.6
const AXIS_CLEAR := 3.0
const LITE_BRIDGES := [2, 3, 7, 8]

const WOOD := Color("8a6a48")
const DARK := Color("4a3a2e")
const CLAY := Color("b86a4a")
const MOSS := Color("6fae7a")
const MOSS2 := Color("4f8f64")
const SILVER := Color("c9d6ea")
const ROPE := Color("c9b28a")
const WARM := Color("ffd88a")
const CLOTH := [Color("f2e6d0"), Color("e9a0a8"), Color("8fc4e8"), Color("f4d27a")]
const BLOOM := [Color("f28aa6"), Color("fff2a0"), Color("b79cf0"), Color("ffffff")]
const STRIPE := [Color("e8eef8"), Color("5e8fd0")]

class Batch extends RefCounted:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	func tri(a: Vector3, b: Vector3, d: Vector3, col: Color) -> void:
		var nr := (d - a).cross(b - a)
		if nr.length() < 0.00001:
			return
		nr = nr.normalized()
		v.append_array([a, b, d])
		n.append_array([nr, nr, nr])
		c.append_array([col, col, col])
	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color) -> void:
		tri(a, b, d, col)
		tri(a, d, e, col)
	## Wound clockwise as seen from `outd`, so the stored normal faces out.
	func face(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, outd: Vector3) -> void:
		if (d - a).cross(b - a).dot(outd) < 0.0:
			quad(a, e, d, b, col)
		else:
			quad(a, b, d, e, col)
	func box(o: Vector3, bas: Basis, ctr: Vector3, sz: Vector3, col: Color) -> void:
		var h := sz * .5
		var p := func(sx: float, sy: float, sz2: float) -> Vector3:
			return o + bas * (ctr + Vector3(sx * h.x, sy * h.y, sz2 * h.z))
		face(p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(1, -1, 1), col, bas * Vector3.RIGHT)
		face(p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(-1, 1, 1), p.call(-1, -1, 1), col, bas * Vector3.LEFT)
		face(p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1), col, bas * Vector3.UP)
		face(p.call(-1, -1, -1), p.call(1, -1, -1), p.call(1, -1, 1), p.call(-1, -1, 1), col, bas * Vector3.DOWN)
		face(p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, 1, 1), p.call(-1, 1, 1), col, bas * Vector3.BACK)
		face(p.call(-1, -1, -1), p.call(1, -1, -1), p.call(1, 1, -1), p.call(-1, 1, -1), col, bas * Vector3.FORWARD)
	func mesh() -> ArrayMesh:
		var m := ArrayMesh.new()
		if v.is_empty():
			return m
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = c
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m

static func _inside(rects: Array, p: Vector2, grow: float) -> bool:
	for r: Rect2 in rects:
		if r.grow(grow).has_point(p):
			return true
	return false

## Deterministic placement plan in Cloudgrove-local coordinates (relative to CENTRE).
## Each entry: {kind, pos (Vector3, y 0), yaw, edge ("s","n","e","w"), isle}.
static func plan(lite: bool) -> Array:
	var CG = load(Cloudgrove)
	var consts: Dictionary = CG.get_script_constant_map()
	var ISLES: Array = consts["ISLES"]
	var BRIDGES: Array = consts["BRIDGES"]
	var centre: Vector3 = consts["CENTRE"]
	var out: Array = []
	for spec: Array in SPECS:
		if lite and not spec[5]:
			continue
		var r: Rect2 = ISLES[spec[0]]
		var rng := RandomNumberGenerator.new()
		rng.seed = 7000 + int(spec[0])
		var taken: Array = []
		# edge, kinds, outward vector, yaw, start point, step direction, length
		var edges := [
			["s", spec[1], Vector2(0, 1), 0.0, Vector2(r.position.x, r.end.y - RIM_INSET), Vector2(1, 0), r.size.x],
			["n", spec[2], Vector2(0, -1), PI, Vector2(r.position.x, r.position.y + RIM_INSET), Vector2(1, 0), r.size.x],
			["e", spec[3], Vector2(1, 0), PI * .5, Vector2(r.end.x - RIM_INSET, r.position.y), Vector2(0, 1), r.size.y],
			["w", spec[3], Vector2(-1, 0), -PI * .5, Vector2(r.position.x + RIM_INSET, r.position.y), Vector2(0, 1), r.size.y]]
		for e: Array in edges:
			var kinds: Array = e[1]
			var cap: int = int(spec[4]) if lite else 6
			var made := 0
			var t := 2.2 + rng.randf() * 1.0
			while t < float(e[6]) - 2.2 and made < cap:
				var p: Vector2 = e[4] + e[5] * t
				t += SPACING + rng.randf() * 1.2
				if absf(p.x) < AXIS_CLEAR:
					continue
				if _inside(BRIDGES, p, BRIDGE_CLEAR):
					continue
				if not CG.walkable(centre.x + p.x, centre.z + p.y):
					continue
				var beyond: Vector2 = p + e[2] * (RIM_INSET + 1.2)
				if CG.walkable(centre.x + beyond.x, centre.z + beyond.y):
					continue
				var ok := true
				for q: Vector2 in taken:
					if q.distance_to(p) < MIN_GAP:
						ok = false
						break
				if not ok:
					continue
				taken.append(p)
				out.append({"kind": kinds[made % kinds.size()], "pos": Vector3(p.x, 0.0, p.y),
					"yaw": float(e[3]), "edge": String(e[0]), "isle": int(spec[0])})
				made += 1
	return out

## Bunting strands along the bridge side opposite the existing swag.
## Each entry: {idx, a, b} in local coordinates, a to b along the bridge on its rim line.
static func bridge_plan(bridges: Array, lite: bool) -> Array:
	var out: Array = []
	for idx in bridges.size():
		if lite and idx not in LITE_BRIDGES:
			continue
		var r: Rect2 = bridges[idx]
		if maxf(r.size.x, r.size.y) < 6.0:
			continue
		if r.size.x > r.size.y:
			out.append({"idx": idx, "a": Vector3(r.position.x, 0, r.position.y - .04), "b": Vector3(r.end.x, 0, r.position.y - .04)})
		else:
			out.append({"idx": idx, "a": Vector3(r.end.x + .04, 0, r.position.y), "b": Vector3(r.end.x + .04, 0, r.end.y)})
	return out

static func _piece(b: Batch, kind: String, o: Vector3, yaw: float, detail: bool, k: int) -> void:
	var bas := Basis(Vector3.UP, yaw)
	match kind:
		"flower_box":
			b.box(o, bas, Vector3(0, .14, 0), Vector3(.9, .28, .3), WOOD)
			b.box(o, bas, Vector3(0, .29, 0), Vector3(.8, .03, .22), DARK)
			for i in (4 if detail else 2):
				var x := -.3 + .2 * i if detail else -.2 + .4 * i
				b.box(o, bas, Vector3(x, .38, 0), Vector3(.14, .16, .14), BLOOM[(k + i) % BLOOM.size()])
		"chime":
			b.box(o, bas, Vector3(0, .9, 0), Vector3(.1, 1.8, .1), WOOD)
			b.box(o, bas, Vector3(.35, 1.78, 0), Vector3(.8, .07, .07), WOOD)
			for i in 3:
				var len := .5 - .1 * i
				b.box(o, bas, Vector3(.1 + .25 * i, 1.74 - len * .5, 0), Vector3(.05, len, .05), SILVER if i != 1 else Color("8fc4e8"))
			if detail:
				b.box(o, bas, Vector3(.35, 1.2, 0), Vector3(.14, .05, .14), CLAY)
		"laundry":
			b.box(o, bas, Vector3(-1, .8, 0), Vector3(.08, 1.6, .08), WOOD)
			b.box(o, bas, Vector3(1, .8, 0), Vector3(.08, 1.6, .08), WOOD)
			b.box(o, bas, Vector3(0, 1.58, 0), Vector3(2, .025, .025), ROPE)
			for i in (3 if detail else 2):
				var x := -.6 + .6 * i if detail else -.4 + .8 * i
				b.box(o, bas, Vector3(x, 1.28, 0), Vector3(.45, .55, .02), CLOTH[(k + i) % CLOTH.size()])
		"kite":
			b.box(o, bas, Vector3(0, 1.1, 0), Vector3(.07, 2.2, .07), WOOD)
			var col: Color = [Color("e9a0a8"), Color("8fc4e8"), Color("f4d27a")][k % 3]
			var top := o + bas * Vector3(0, 2.9, .05)
			var rt := o + bas * Vector3(.34, 2.5, .15)
			var bt := o + bas * Vector3(0, 2.1, .25)
			var lf := o + bas * Vector3(-.34, 2.5, .15)
			b.quad(top, rt, bt, lf, col)
			if detail:
				for i in 3:
					b.box(o, bas, Vector3(0, 1.95 - .2 * i, .27), Vector3(.1, .08, .02), CLOTH[(k + i) % CLOTH.size()])
		"signpost":
			b.box(o, bas, Vector3(0, .75, 0), Vector3(.1, 1.5, .1), WOOD)
			b.box(o, bas, Vector3(.28, 1.32, 0), Vector3(.6, .2, .04), Color("e8d4a8"))
			b.box(o, bas, Vector3(-.28, 1.05, 0), Vector3(.6, .2, .04), Color("c9d6ea"))
			if detail:
				b.box(o, bas, Vector3(0, 1.55, 0), Vector3(.16, .06, .16), DARK)
		"crate_stack":
			b.box(o, bas, Vector3(-.3, .25, 0), Vector3(.5, .5, .5), WOOD)
			b.box(o, bas, Vector3(.3, .25, .05), Vector3(.5, .5, .5), Color("9c7a54"))
			b.box(o, Basis(Vector3.UP, yaw + .5), Vector3(0, .72, 0), Vector3(.42, .42, .42), WOOD)
			if detail:
				b.box(o, bas, Vector3(.9, .3, .2), Vector3(.4, .6, .4), DARK)
		"rope_coil":
			b.box(o, bas, Vector3(0, .22, 0), Vector3(.22, .44, .22), DARK)
			b.box(o, bas, Vector3(.55, .03, 0), Vector3(.5, .06, .5), ROPE)
			if detail:
				b.box(o, bas, Vector3(.55, .09, 0), Vector3(.38, .06, .38), ROPE)
				b.box(o, bas, Vector3(0, .05, .7), Vector3(.05, .04, 1.0), ROPE)
		"lantern_post":
			b.box(o, bas, Vector3(0, 1.1, 0), Vector3(.09, 2.2, .09), DARK)
			b.box(o, bas, Vector3(.2, 2.15, 0), Vector3(.4, .05, .05), DARK)
			b.box(o, bas, Vector3(.4, 1.98, 0), Vector3(.18, .26, .18), WARM)
		"stall":
			for sx in [-.7, .7]:
				for sz in [-.45, .45]:
					b.box(o, bas, Vector3(sx, .9, sz), Vector3(.07, 1.8, .07), WOOD)
			b.box(o, bas, Vector3(0, .45, .3), Vector3(1.4, .9, .35), WOOD)
			for i in 5:
				b.box(o, bas, Vector3(-.6 + .3 * i, 1.85, 0), Vector3(.3, .06, 1.1), STRIPE[i % 2])
			if detail:
				for i in 3:
					b.box(o, bas, Vector3(-.4 + .4 * i, .98, .3), Vector3(.22, .16, .22), BLOOM[(k + i) % BLOOM.size()])
		"moss_planter":
			# Hangs from the rim over the cliff face.
			b.box(o, bas, Vector3(0, -.55, .7), Vector3(.6, .35, .4), CLAY)
			b.box(o, bas, Vector3(0, -.3, .7), Vector3(.62, .22, .42), MOSS)
			b.box(o, bas, Vector3(-.25, -.19, .4), Vector3(.03, .38, .03), ROPE)
			b.box(o, bas, Vector3(.25, -.19, .4), Vector3(.03, .38, .03), ROPE)
			if detail:
				b.box(o, bas, Vector3(-.2, -.95, .72), Vector3(.08, .5, .08), MOSS2)
				b.box(o, bas, Vector3(.2, -.85, .72), Vector3(.08, .3, .08), MOSS)

static func _bunting(b: Batch, a: Vector3, e: Vector3, detail: bool, k: int) -> void:
	var span := e - a
	var steps := int(span.length() / (.55 if detail else .9))
	if steps < 3:
		return
	var prev := a + Vector3(0, .95, 0)
	for i in range(1, steps + 1):
		var t := float(i) / steps
		var sag := 4.0 * t * (1.0 - t) * .12
		var cur := a + span * t + Vector3(0, .95 - sag, 0)
		b.box(Vector3.ZERO, Basis.IDENTITY, (prev + cur) * .5, Vector3(maxf(absf(cur.x - prev.x), .02), .02, maxf(absf(cur.z - prev.z), .02)), ROPE)
		b.tri(prev, cur, (prev + cur) * .5 - Vector3.UP * .3, CLOTH[(k + i) % CLOTH.size()])
		prev = cur

## Builds the wave into `parent`; returns the single merged mesh node (null if nothing placed).
static func dress(parent: Node3D, center: Vector3, bridges: Array, lite: bool) -> MeshInstance3D:
	var b := Batch.new()
	var detail := not lite
	var k := 0
	for p: Dictionary in plan(lite):
		_piece(b, String(p.kind), center + (p.pos as Vector3), float(p.yaw), detail, k)
		k += 1
	for s: Dictionary in bridge_plan(bridges, lite):
		_bunting(b, center + (s.a as Vector3), center + (s.b as Vector3), detail, int(s.idx))
	if b.v.is_empty():
		return null
	var mi := MeshInstance3D.new()
	mi.name = "CloudgroveDecorWave2"
	mi.mesh = b.mesh()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("cloudgrove_decor_wave2", true)
	parent.add_child(mi)
	return mi
