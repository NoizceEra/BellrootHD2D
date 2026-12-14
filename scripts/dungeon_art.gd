extends RefCounted
## Each dungeon arena gets its own walls, floor and dressing. Everything is built from boxes and cones in
## code, like the rest of the world. Props hug the walls or stand beyond them so the fighting floor stays clear.

const Lite := preload("res://scripts/lite.gd")
const THEMES := {
	"frostbell":{"wall":"#7190b8","floor":"#9bb4c2","kind":"brick","ground":"cobble"},
	"silvercistern":{"wall":"#417b78","floor":"#648f85","kind":"brick","ground":"cobble"},
	"amberreliquary":{"wall":"#94734a","floor":"#9b835f","kind":"brick","ground":"cobble"},
	"severedroot":{"wall":"#594761","floor":"#5c526a","kind":"plank","ground":"cobble"},
	"siltvault":{"wall":"#467974","floor":"#72968c","kind":"brick","ground":"cobble"},
	"belfry": {},
	"sunken": {"wall": "#4f6e4c", "floor": "#667a55", "kind": "brick", "ground": "cobble"},
	"vault": {"wall": "#b58c3a", "floor": "#a58b55", "kind": "brick", "ground": "cobble"},
	"caverns": {"wall": "#6e9fc2", "floor": "#a5cbe0", "kind": "brick", "ground": "cobble"},
	"forge": {"wall": "#4b3a3a", "floor": "#3b3131", "kind": "brick", "ground": "cobble"},
	"deep": {"wall": "#41365f", "floor": "#2f2849", "kind": "brick", "ground": "cobble"},
	"undercroft": {"wall": "#6a5237", "floor": "#6c7660", "kind": "plank", "ground": "cobble"},
}

var w: Node3D
var id: String
var c: Vector3
var wall: Material
var floor_mat: Material
var rng := RandomNumberGenerator.new()

func _init(world: Node3D, which: String, centre: Vector3) -> void:
	w = world
	id = which
	c = centre
	rng.seed = hash(which)
	var t: Dictionary = THEMES.get(which, {})
	wall = w.mats.brick
	floor_mat = w.mats.cobble
	if not t.is_empty():
		wall = w._mat(Pixel.noise_tex(Color(t.wall), t.kind, 31 + int(c.x)), 0.7)
		floor_mat = w._mat(Pixel.noise_tex(Color(t.floor), t.ground, 57 + int(c.x)), 0.6)

func _step() -> int:
	return 2 if Lite.on() else 1

func _glass(col: Color, alpha: float, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = w._glow(col, energy)
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _metal(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = 0.6
	m.roughness = 0.45
	return m

func _cone(pos: Vector3, radius: float, h: float, mat: Material, sides := 4, tilt := Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = w._cyl(pos, 0.0, radius, h, mat, sides)
	mi.rotation = tilt
	return mi

func _glow_light(pos: Vector3, col: Color, energy := 1.4, reach := 6.0) -> void:
	w._light(c + pos, col, energy, reach, false)

func dress() -> void:
	match id:
		"sunken": _sunken()
		"vault": _vault()
		"caverns": _caverns()
		"forge": _forge()
		"deep": _deep()
		"undercroft": _undercroft()
		"siltvault": _siltvault()
		"frostbell","silvercistern","amberreliquary","severedroot": _crownland()
	# Flat-backed authored relics occupy unused north-wall panels, away from stairs.
	for x in [-4.9,4.9]:
		var relic:=preload("res://scripts/lebellia_environment.gd").prop(w,"relic_"+id,c+Vector3(x,1.12,-7.94),1.0,0.0,"inner_environment")
		if relic!=null:
			relic.remove_meta("capital_environment_id")
			relic.set_meta("inner_relic",id)


func _crownland()->void:
	# Distinct wall-side dressing; no collision in the existing combat lanes.
	var glow:Material=w._glow(Color("e5d3a3"),.55)
	var tint:Material=w._mat(Pixel.noise_tex(Color(preload("res://scripts/zones.gd").DUNGEONS[id].color),"",824),.55)
	for side in [-1,1]:
		for z in range(-6,7,3 if Lite.on() else 2):
			var at:=c+Vector3(side*9.35,0,z)
			match id:
				"frostbell":
					_cone(at+Vector3.UP*1.1,.46,2.2,tint,5,Vector3(.1,0,.14*side))
					_cone(at+Vector3(.25*side,.55,.4),.28,1.1,glow,5)
				"silvercistern":
					w._cyl(at+Vector3.UP*.25,.53,.65,.5,wall,10)
					w._cyl(at+Vector3.UP*.51,.44,.44,.04,tint,10)
				"amberreliquary":
					w._box(at+Vector3.UP*.55,Vector3(.85,1.1,.85),wall)
					w._box(at+Vector3.UP*1.16,Vector3(.96,.14,.96),glow)
				"severedroot":
					w._cyl(at+Vector3.UP*1.45,.18,.48,2.9,wall,7)
					w._box(at+Vector3(-side*.25,1.65,.2),Vector3(.08,.65,.32),tint)
	# Distinct wall emblems without changing collision or enemy timing.
	for x in [-5.0,0.0,5.0]:
		var pos:=c+Vector3(x,2.4,-8.4)
		w._box(pos,Vector3(.9,1.2,.14),wall)
		w._box(pos+Vector3(0,.22,.10),Vector3(.55,.12,.07),glow)
		if id=="frostbell":
			_cone(pos+Vector3(0,-.12,.15),.25,.6,tint,4)
		elif id=="silvercistern":
			w._box(pos+Vector3(0,-.17,.13),Vector3(.54,.13,.08),tint)
		elif id=="amberreliquary":
			w._box(pos+Vector3(0,-.13,.15),Vector3(.32,.40,.12),tint)
		else:
			w._box(pos+Vector3(0,-.13,.13),Vector3(.11,.54,.08),tint)
	if id=="severedroot":
		var note:=Label3D.new()
		note.text="The survey seal remembers the descent."
		note.position=c+Vector3(0,3,-7.6)
		note.font_size=32;note.pixel_size=.005;note.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		w.add_child(note)

func _siltvault()->void:
	var pool:Material=_glass(Color("4aaeb2"),.5,.3)
	var pearl:Material=w._glow(Color("f3d8a0"),.65)
	for side in [-1.0,1.0]:
		w._box(c+Vector3(side*11.9,.02,-.5),Vector3(2.1,.04,13.2),pool)
		for i in range(0,5,_step()):
			var z:float=-6.0+i*3.0
			w._cyl(c+Vector3(side*9.5,.55,z),.26,.36,1.1,wall,8)
			w._cyl(c+Vector3(side*9.5,1.17,z),.32,.32,.14,pearl,8)
	for x in [-6.0,0.0,6.0]:
		w._box(c+Vector3(x,1.8,-8.8),Vector3(1.3,3.6,.65),wall)
		w._cyl(c+Vector3(x,3.8,-8.8),.32,.55,.6,pearl,8)


## Wet green hollow: standing water, glowing toadstools, hanging roots.
func _sunken() -> void:
	var pool: Material = _glass(Color("3aa0a0"), 0.42, 0.3)
	for p in [[-6.0, 2.5, 4.2, 3.0], [6.2, -2.0, 3.6, 2.6], [0.5, 5.4, 3.0, 1.6]]:
		w._box(c + Vector3(p[0], 0.05, p[1]), Vector3(p[2], 0.04, p[3]), pool)
	var cap: Material = w._glow(Color("6fe39a"), 1.6)
	var stem: Material = w._mat(Pixel.noise_tex(Color("d8d2b0"), "", 5), 0.5)
	for i in range(0, 10, _step()):
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(side * (9.4 - (i % 3) * 0.2), 0.0, -7.2 + (i / 2) * 3.2)
		var h := 0.35 + rng.randf() * 0.35
		w._cyl(c + at + Vector3(0, h / 2.0, 0), 0.07, 0.1, h, stem, 6)
		_cone(c + at + Vector3(0, h + 0.1, 0), 0.32, 0.26, cap, 8)
	_glow_light(Vector3(-8.8, 0.8, -3.0), Color("6fe39a"), 1.2, 5.0)
	_glow_light(Vector3(8.8, 0.8, 3.0), Color("6fe39a"), 1.2, 5.0)
	var root: Material = w._mat(Pixel.noise_tex(Color("5a4426"), "plank", 12), 0.4)
	for i in range(0, 9, _step()):
		var x := -8.0 + i * 2.0
		w._cyl(c + Vector3(x, 2.1, -7.9), 0.05, 0.12, 1.8 + rng.randf() * 0.8, root, 5)
	for x in [-14.0, -11.5, 11.5, 14.0]:       # drowned pillars beyond the wall
		w._box(c + Vector3(x, 1.0, -11.0), Vector3(1.1, 2.4 + rng.randf(), 1.1), wall)

## Amber vault: gold, urns and pillars of old wealth.
func _vault() -> void:
	var gold: Material = w._glow(Color("e2b23a"), 0.9)
	var amber: Material = _glass(Color("f0a830"), 0.6, 0.6)
	var urn: Material = w._mat(Pixel.noise_tex(Color("8a5a2a"), "", 21), 0.5)
	for side in [-1.0, 1.0]:
		for k in 3:
			var base := Vector3(side * 9.3, 0.0, -6.0 + k * 3.4)
			for n in 3:
				w._box(c + base + Vector3(0, 0.12 + n * 0.22, 0), Vector3(0.9 - n * 0.2, 0.2, 0.5), gold)
	for x in [-6.0, -2.0, 2.0, 6.0]:
		w._cyl(c + Vector3(x, 0.45, -7.3), 0.25, 0.32, 0.9, urn, 8)
	for x in [-12.5, -9.5, 9.5, 12.5]:         # tall amber slabs behind the wall
		w._box(c + Vector3(x, 2.6, -10.5), Vector3(1.4, 5.2, 1.4), amber)
	w._box(c + Vector3(0, 0.12, -6.8), Vector3(5.0, 0.24, 1.6), gold)
	_glow_light(Vector3(0, 1.4, -6.5), Color("ffc860"), 1.8, 8.0)

## Glass caverns: blue crystal spires and a pale, slick floor.
func _caverns() -> void:
	var crystal: Material = _glass(Color("66c8f0"), 0.78, 1.8)
	var deep: Material = _glass(Color("3a7cc8"), 0.85, 1.2)
	for i in range(0, 14, _step()):
		var x := -13.0 + i * 2.0
		var h := 2.4 + rng.randf() * 3.4
		_cone(c + Vector3(x, h / 2.0, -9.6 - rng.randf() * 3.0), 0.7 + rng.randf() * 0.4, h, crystal if i % 3 else deep, 4, Vector3(0, rng.randf() * 1.5, (rng.randf() - 0.5) * 0.3))
	for side in [-1.0, 1.0]:
		for k in range(0, 4, _step()):
			var h := 0.6 + rng.randf() * 0.9
			_cone(c + Vector3(side * (9.1 + rng.randf() * 0.5), h / 2.0, -5.0 + k * 3.4), 0.28, h, crystal, 4, Vector3(0, rng.randf(), 0))
	_glow_light(Vector3(-6.0, 2.2, -7.0), Color("78d4ff"), 2.0, 8.0)
	_glow_light(Vector3(6.0, 2.2, -7.0), Color("78d4ff"), 2.0, 8.0)

## Cinder forge: lava channels, anvils, red light.
func _forge() -> void:
	var lava: Material = w._glow(Color("ff6a1a"), 2.6)
	var iron: Material = _metal(Color("3a3a42"))
	for side in [-1.0, 1.0]:
		w._box(c + Vector3(side * 9.55, 0.04, 0), Vector3(0.5, 0.06, 15.4), lava)
	w._box(c + Vector3(0, 0.0, -12.5), Vector3(30.0, 0.1, 5.0), lava)       # a lava lake beyond the north wall
	for x in [-6.5, 6.5]:
		w._box(c + Vector3(x, 0.4, -7.0), Vector3(1.1, 0.8, 0.7), iron)
		w._box(c + Vector3(x, 0.9, -7.0), Vector3(1.6, 0.25, 0.6), iron)
	for x in [-8.0, -4.0, 0.0, 4.0, 8.0]:
		w._box(c + Vector3(x, 3.4, -8.1), Vector3(0.12, 1.4, 0.12), iron)   # chains
		w._box(c + Vector3(x, 2.6, -8.1), Vector3(0.45, 0.2, 0.45), lava)
	for x in [-12.0, 12.0]:
		w._box(c + Vector3(x, 2.5, -9.5), Vector3(1.6, 5.0, 1.6), wall)
		w._box(c + Vector3(x, 5.2, -9.5), Vector3(0.9, 0.5, 0.9), lava)
	_glow_light(Vector3(0, 1.0, -11.0), Color("ff7a30"), 2.6, 12.0)
	_glow_light(Vector3(-9.0, 0.8, 0), Color("ff6a1a"), 1.4, 6.0)
	_glow_light(Vector3(9.0, 0.8, 0), Color("ff6a1a"), 1.4, 6.0)

## Unrung Deep: silent bells, a dark floor and a faint violet rune ring.
func _deep() -> void:
	var bronze: Material = _metal(Color("6a5a8a"))
	var rune: Material = w._glow(Color("9a78ff"), 1.5)
	for i in 14:
		var a := i * TAU / 14.0
		w._box(c + Vector3(cos(a) * 5.2, 0.05, sin(a) * 4.2), Vector3(0.5, 0.04, 0.12), rune).rotation.y = -a
	for i in range(0, 8, _step()):
		var x := -10.5 + i * 3.0
		w._box(c + Vector3(x, 4.4, -9.0), Vector3(0.1, 1.6, 0.1), bronze)
		w._cyl(c + Vector3(x, 3.2, -9.0), 0.14, 0.62, 0.9, bronze, 10)
		w._box(c + Vector3(x, 2.7, -9.0), Vector3(0.12, 0.2, 0.12), rune)   # a clapper that never swings
	for x in [-12.0, 12.0]:
		w._box(c + Vector3(x, 2.0, -6.0), Vector3(1.2, 4.0, 1.2), wall)
		w._box(c + Vector3(x, 4.2, -6.0), Vector3(0.7, 0.4, 0.7), rune)
	_glow_light(Vector3(0, 0.8, 0), Color("8a68ff"), 1.4, 9.0)

## Skyroot undercroft: tangled roots and cold wisps under the island.
func _undercroft() -> void:
	var root: Material = w._mat(Pixel.noise_tex(Color("4a3622"), "plank", 44), 0.4)
	var wisp: Material = w._glow(Color("7ae8f0"), 2.2)
	for i in range(0, 12, _step()):
		var side := -1.0 if i % 2 == 0 else 1.0
		var r := 0.12 + rng.randf() * 0.12
		var h := 2.6 + rng.randf() * 2.0
		var mi: MeshInstance3D = w._cyl(c + Vector3(side * (9.2 + rng.randf() * 4.0), h / 2.0, -7.5 + (i / 2) * 2.8), r * 0.6, r, h, root, 5)
		mi.rotation = Vector3(0, 0, side * (0.15 + rng.randf() * 0.25))
	for x in range(-9, 10, 3):
		var mi: MeshInstance3D = w._cyl(c + Vector3(x, 1.6, -8.0), 0.08, 0.2, 3.0, root, 5)
		mi.rotation = Vector3(0.1, 0, (rng.randf() - 0.5) * 0.4)
	for p in [[-7.0, 1.4, -5.0], [5.5, 1.1, -6.0], [8.5, 1.8, 2.0], [-9.0, 1.5, 4.0]]:
		w._box(c + Vector3(p[0], p[1], p[2]), Vector3(0.2, 0.2, 0.2), wisp)
		_glow_light(Vector3(p[0], p[1], p[2]), Color("7ae8f0"), 1.2, 5.0)
