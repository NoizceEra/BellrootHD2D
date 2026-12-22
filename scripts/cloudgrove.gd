extends RefCounted
## Cloudgrove: the sky kingdom that drifted from the trunk. It sits far north of the map and is reached by seed-pod.

const Citadel=preload("res://scripts/cloudgrove_citadel.gd")
const Celestial=preload("res://scripts/cloudgrove_celestial.gd")
const CENTRE := Vector3(30, 0, -170)
const NAME := "Cloudgrove"
const LEVEL := 8       # needed to ride up
const FEE := 40

## Walkable ground, relative to CENTRE, in whole units. Rects touch but never overlap.
const ISLES := [
	Rect2(-6, 10, 12, 10),    # landing
	Rect2(-14, -14, 28, 18),  # market
	Rect2(-11, -34, 22, 14),  # palace court
	Rect2(-36, -14, 16, 18),  # Netters' Rest village
	Rect2(20, -14, 16, 18),   # wind garden
	Rect2(-58, -11, 16, 14), # Dewdrift Nursery
	Rect2(42, -11, 16, 14),  # Cloudbell Overlook
	Rect2(-9, 26, 18, 13),   # Kitefen Terraces
	Rect2(-11, -56, 22, 14), # Zephyr Observatory
	Rect2(64, -11, 16, 14),  # Driftglass Quay
	Rect2(88, -14, 22, 22),  # Silverwind Gardens
	Rect2(118, -12, 20, 20), # Larkglass Reach, new scenic island
	Rect2(120,14,16,12), # Grand Academy island
	Rect2(102,14,12,12), # Lenswright laboratory
	Rect2(142,14,12,12), # Windscript scriptorium
	Rect2(120,32,16,10), # Convocation Hall
	Rect2(102,32,12,10), # Astral Proving Grounds
	Rect2(142,32,12,10), # Grandmaster Sanctum
	Rect2(160,32,16,10), # Palace of the Eternal Scholars
	Rect2(160,14,16,12), # Forbidden Library
	Rect2(182,14,16,12), # Aerie Commons
	Rect2(182,32,16,10), # Windwright Exchange
	Rect2(204,14,24,12), # Celestial Harbor
	Rect2(204,32,24,12), # Hanging Gardens
	Rect2(234,14,20,12), # Royal Aerie
	Rect2(234,32,20,12), # Festival of the Winds
	Rect2(-33,-60,16,14), # Skyroot Memory Archive
	Rect2(-33,-78,16,12), # Forgotten Citadel
	Rect2(260,14,20,12), # Silkwind Row
	Rect2(-12,-76,24,16), # Crown Grove, sanctuary behind the Observatory
]
## A harder optional wild isle beyond the east wilds, well outside the inhabited routes.
const FRONTIER := Rect2(16, -74, 26, 24)
const FRONTIER_BRIDGE := Rect2(24, -50, 6, 8)
const FRONTIER_NAME := "Galecrest Verge"
const BRIDGES := [Rect2(-2, 4, 4, 6), Rect2(-2, -20, 4, 6), Rect2(-20, -7, 6, 4), Rect2(14, -7, 6, 4),
	Rect2(-30, -20, 4, 6), Rect2(26, -20, 4, 6), FRONTIER_BRIDGE,
	Rect2(-42, -6, 6, 4), Rect2(36, -6, 6, 4),
	Rect2(-2, 20, 4, 6), Rect2(-2, -42, 4, 8), Rect2(58, -6, 6, 4),
	Rect2(-52, -22, 4, 11), Rect2(80, -6, 8, 4), Rect2(110, -5, 8, 4),Rect2(124,-22,8,10),Rect2(126,8,4,6),Rect2(114,18,6,4),Rect2(136,18,6,4),Rect2(126,26,4,6),Rect2(114,35,6,4),Rect2(136,35,6,4),Rect2(154,35,6,4),Rect2(166,26,4,6),Rect2(176,18,6,4),Rect2(176,35,6,4),Rect2(188,26,4,6),Rect2(198,18,6,4),Rect2(198,35,6,4),Rect2(214,26,4,6),Rect2(228,18,6,4),Rect2(228,36,6,4),Rect2(242,26,4,6),Rect2(-17,-50,6,4),Rect2(-27,-66,4,6),Rect2(254,18,6,4),Rect2(-2,-60,4,4)]
## The wild islands, north of the village and of the garden.
const WILDS := [Rect2(118,-48,20,26),Rect2(138,-48,36,26),Rect2(138,-22,36,30),Rect2(-38, -42, 22, 22), Rect2(16, -42, 22, 22),
	Rect2(-60, -38, 18, 16), FRONTIER]
## kind, x, z (relative to CENTRE), level; optional [title, tint, elite].
## Frontier names/art tint are local variants of the existing enemy behaviours.
const FOES := [["bat", -33, -29, 9], ["bat", -23, -31, 9], ["wisp", -31, -35, 10], ["bat", -20, -37, 10], ["wisp", -34, -39, 11], ["shrill", -26, -39, 11], ["golem", -20, -27, 10],
	["wisp", 21, -29, 10], ["wisp", 33, -31, 10], ["bat", 25, -35, 11], ["golem", 34, -37, 11], ["bat", 19, -38, 11], ["knell", 29, -39, 12], ["wisp", 36, -27, 10],
	["bat", -54, -26, 9], ["wisp", -57, -34, 10], ["shrill", -46, -33, 11],
	["bat", 20, -58, 12, ["Galecrest Kiter", Color(0.7, 1.1, 1.45), false]],
	["wisp", 35, -58, 12, ["Beacon Wisp", Color(0.85, 0.9, 1.65), false]],
	["shrill", 21, -67, 13, ["Squallcaller", Color(0.8, 0.95, 1.4), false]],
	["golem", 36, -65, 13, ["Broken Wind Sentinel", Color(0.8, 1.1, 1.3), false]],
	["snarl", 28, -68, 13, ["Cloudburrow", Color(0.8, 0.9, 1.25), false]],
	["knell", 36.5, -70.5, 14, ["Galecrest Tollkeeper", Color(0.85, 1.0, 1.6), true]],
	["cloudray", 23, -58, 12, ["Kitefin Ray", Color.WHITE, false]],
	["cloudray", 32, -59, 12, ["Kitefin Ray", Color.WHITE, false]],
	["cloudray", 29, -64, 13, ["Kitefin Ray", Color.WHITE, false]]]

static func foe_style(row: Array) -> Dictionary:
	if row.size() < 5:
		return {}
	var style: Array = row[4]
	return {"title": style[0], "tint": style[1], "elite": style[2]}

## Reputation needed for each title.
const RANKS := [[0, "Visitor"], [100, "Friend of the Grove"], [300, "Windwright"], [500, "Skyfriend"]]
## Dyes tint outfit and hat, for any class. [name, colour, reputation, story choice needed]
const DYES := {"skyweave": ["Skyweave", "96ccff", 100, ""], "mistmint": ["Mistmint", "a0ffd8", 300, ""],
	"rootbound": ["Rootbound", "e8d870", 400, "tie"], "unbound": ["Unbound", "c8a0ff", 400, "free"]}

static func rank(rep: int) -> String:
	var name := ""
	for r in RANKS:
		if rep >= r[0]:
			name = r[1]
	return name

static func dye_open(id: String, flags: Dictionary) -> bool:
	var d: Array = DYES[id]
	return int(flags.sky_rep) >= d[2] and (d[3] == "" or flags.sky == d[3])

## Shows what the story choice built.
static func apply(world: Node, choice: String) -> void:
	for side in ["tie", "free"]:
		for n in world.get_tree().get_nodes_in_group("cg_" + side):
			n.visible = choice == side

static func holds(p: Vector3) -> bool:
	# All authored sky islands lie east of x=-30. Reserve the far west for Willowmere.
	# Willowmere extends eastward into the old broad sky bounds.
	return p.z < -110.0 and p.x > -70.0 and not load("res://scripts/willowmere_fen.gd").holds(p)

static func landing() -> Vector3:
	return CENTRE + Vector3(0, 0, 15)

static func rects() -> Array:
	return (BRIDGES + load("res://scripts/cloudgrove_shape.gd").land_rects()).map(func(r): return Rect2(r.position + Vector2(CENTRE.x, CENTRE.z), r.size))

static func walkable(x: float, z: float) -> bool:
	var local := Vector2(x - CENTRE.x, z - CENTRE.z)
	var shape = load("res://scripts/cloudgrove_shape.gd")
	if shape.is_carved(local):
		return false
	for islands in [ISLES, WILDS, BRIDGES]:
		for area: Rect2 in islands:
			if area.has_point(local):
				return true
	return shape.has_extra(local)

static func build(world: Node) -> void:
	for step in build_steps(world):
		step.call()

## Each callable is a self-contained scene slice. Keep shared materials and
## deterministic seeds identical in synchronous and staged construction.
static func build_steps(world: Node) -> Array[Callable]:
	var m: Dictionary = world.mats
	var grass: Material = world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("7fb89a"), "", 31))
	var white: Material = world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("dfe4ee"), "brick", 32), 0.7)
	var blue: Material = world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("3f6fb0"), "roof", 33), 0.9)
	var gold: Material = world._glow(Color("ffd36a"), 0.7)
	var cloud: Material = world._glow(Color("cfd8f2"), 0.25)
	var at := func(x: float, y: float, z: float) -> Vector3: return CENTRE + Vector3(x, y, z)

	var steps: Array[Callable]=[]
	steps.append(func():
		# ground, rock underneath, and a cloud sea far below
		for index in ISLES.size():
			var r:Rect2=ISLES[index]
			var mid: Vector2 = r.get_center()
			var land = load("res://scripts/cloudgrove_shape.gd").ground(world, index, CENTRE, grass, m.stone)
			if land == null:
				world._box(at.call(mid.x, -0.5, mid.y), Vector3(r.size.x, 1.0, r.size.y), grass)

		load("res://scripts/cloudgrove_shape.gd").roots(world, CENTRE, m.stone)
		var wild: Material = world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("6c8aa8"), "", 34))
		var verge: Material = world._mat(preload("res://scripts/pixel.gd").noise_tex(Color("7386b4"), "", 43))
		for wi in WILDS.size():
			var r: Rect2 = WILDS[wi]
			var mid: Vector2 = r.get_center()
			var wmat: Material = verge if r == FRONTIER else wild
			if load("res://scripts/cloudgrove_shape.gd").ground(world, ISLES.size() + wi, CENTRE, wmat, m.stone) == null:
				world._box(at.call(mid.x, -0.5, mid.y), Vector3(r.size.x, 1.0, r.size.y), wmat)
			var rock: MeshInstance3D = world._cyl(at.call(mid.x, -4.0, mid.y), 0.72, 0.1, 6.0, m.stone, 9)
			rock.scale = Vector3(r.size.x * 0.9, 1.0, r.size.y * 0.9)
		for p in [Vector2(-36, -23), Vector2(-17, -33), Vector2(-28, -41), Vector2(37, -22), Vector2(17, -33), Vector2(24, -41), Vector2(-17, -23), Vector2(37, -40)]:
			_tree(world, at.call(p.x, 0, p.y), Color("8fa8d8"))
		for p in [Vector2(-29, -27), Vector2(-35, -36), Vector2(28, -27), Vector2(22, -34)]:       # broken sky stones
			world._cyl(at.call(p.x, 0.55, p.y), 0.35, 0.75, 1.1, m.stone, 6)
			world._collider(at.call(p.x, 0.5, p.y), Vector3(1.1, 1, 1.1))
	)
	steps.append(func():
		_rim(world)
	)
	steps.append(func():
		_story(world, gold, white)
		for r in BRIDGES:
			var mid: Vector2 = r.get_center()
			world._box(at.call(mid.x, -0.15, mid.y), Vector3(r.size.x, 0.3, r.size.y), m.wood)
		world._box(at.call(100, -16, -8), Vector3(450, 0.1, 160), world._glow(Color("8fa0d0"), 0.3))
	)
	steps.append(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 808
		for i in 70:
			var puff := SphereMesh.new()
			puff.radius = rng.randf_range(2.0, 6.0)
			puff.height = puff.radius * 0.7
			puff.radial_segments = 10
			puff.rings = 5
			var px:=rng.randf_range(-70,70)
			var py:=rng.randf_range(-14,-9)
			var pz:=rng.randf_range(-60,40)
			if not preload("res://scripts/cloudgrove_sky_isles.gd").cloud_gap(Vector2(px,pz),puff.radius,preload("res://scripts/lite.gd").on()):
				world._mesh(puff,at.call(px,py,pz),cloud)
		# Preserve the original western seeded clouds; add a separate eastern field.
		rng.seed=1808
		for i in (16 if preload("res://scripts/lite.gd").on() else 36):
			var puff:=SphereMesh.new()
			puff.radius=rng.randf_range(4.0,8.0)
			puff.height=puff.radius*.65
			puff.radial_segments=10
			puff.rings=5
			var px:=rng.randf_range(78,269)
			var pz:=rng.randf_range(-48,52)
			world._mesh(puff,at.call(px,rng.randf_range(-14,-10),pz),cloud)
	)
	steps.append(func():
		# paved ways
		world._box(at.call(0, 0.02, -4), Vector3(5, 0.04, 36), m.cobble)
		world._box(at.call(0, 0.025, -5), Vector3(66, 0.04, 3), m.cobble)
		world._box(at.call(0, 0.02, 15), Vector3(5, 0.04, 8), m.cobble)
	)
	steps.append(func():
		_rails(world, gold)
	)
	steps.append(func():
		_frontier(world, gold)
	)
	steps.append(func():
		# the palace, with two towers behind the Skyhall door
		_house(world, at.call(0, 0, -30.9), 8.0, 3.4, 3.6, white, blue, gold)
		Citadel.archive(world as Node3D,CENTRE)
		for side in [-1.0, 1.0]:
			_tower(world, at.call(side * 6.0, 0, -30.9), 6.0, white, blue, gold)
			world._box(at.call(side * 2.2, 1.9, -29.1), Vector3(0.6, 1.8, 0.08), world._glow(Color("5a8cff"), 0.9))
		_house(world, at.call(-9, 0, -9.5), 4.2, 3.0, 2.8, white, blue, gold)      # guild
		_house(world, at.call(9, 0, -9.5), 4.2, 3.0, 2.8, white, blue, gold)       # inn
		_house(world, at.call(-31, 0, -8.4), 3.2, 2.6, 2.2, m.plaster, blue, gold)  # village homes
		_house(world, at.call(-24, 0, -8.4), 3.2, 2.6, 2.2, m.plaster, blue, gold)
		for corner in [Vector2(-12.6, -12.6), Vector2(12.6, -12.6)]:
			_tower(world, at.call(corner.x, 0, corner.y), 3.6, white, blue, gold)
	)
	steps.append(func():
		# Newly connected drift-islands: optional scenic detours with no quest gate.
		# Land and wood bridges are included in rects()/walkable() and edge rails.
		_cloudbell_overlook(world, at, white, blue, gold)
	)
	steps.append(func():
		_dewdrift_nursery(world, at, grass, gold)
	)
	steps.append(func():
		_new_districts(world, at, grass, white, blue, gold)
	)
	steps.append(func():
		_crown_grove(world, at, white)
	)
	steps.append(func():
		_silverwind(world,at,white,blue,gold)
	)
	steps.append(func():
		# fountain, banners and lamps
		world._cyl(at.call(6.5, 0.3, 0), 1.5, 1.7, 0.6, white, 14)
		world._cyl(at.call(6.5, 0.65, 0), 1.2, 1.2, 0.06, world._glow(Color("70d0ff"), 1.2), 14)
		world._collider(at.call(6.5, 0.5, 0), Vector3(3.0, 1, 3.0))
		for p in [Vector2(-3.2, 2), Vector2(3.2, 2), Vector2(-3.2, -12), Vector2(3.2, -12), Vector2(-3.2, -22), Vector2(3.2, -22), Vector2(-28, -3), Vector2(28, -3), Vector2(3.2, 12)]:
			world._cyl(at.call(p.x, 1.0, p.y), 0.07, 0.09, 2.0, m.wood, 6)
			world._box(at.call(p.x, 2.15, p.y), Vector3(0.3, 0.35, 0.3), world._glow(Color("9fe8ff"), 2.0))
			world._collider(at.call(p.x, 0.5, p.y), Vector3(0.2, 1, 0.2))
			world._light(at.call(p.x, 2.1, p.y + 0.2), Color("9fd8ff"), 1.0, 6.0, false)
	)
	steps.append(func():
		# wind garden and village trees
		for p in [Vector2(23, -11), Vector2(28, -12), Vector2(33, -11), Vector2(33, 1), Vector2(23, 1), Vector2(-34, -12), Vector2(-34, 1), Vector2(-21.5, 1.5), Vector2(-12, 1.5), Vector2(-9, -32), Vector2(9, -32)]:
			_tree(world, at.call(p.x, 0, p.y), Color("f0a8d0") if p.x > 20.0 else Color("a8e0c8"))
		for i in 3:       # chimes that sing in the wind
			var x := 25.0 + i * 3.0
			world._cyl(at.call(x, 1.1, -3), 0.08, 0.08, 2.2, m.wood, 6)
			world._cyl(at.call(x, 2.1, -3), 0.12, 0.35, 0.5, gold, 8)
			world._collider(at.call(x, 0.5, -3), Vector3(0.3, 1, 0.3))
		# the seed-pod moored at the landing
		var pod := SphereMesh.new()
		pod.radius = 1.4
		pod.height = 2.2
		world._mesh(pod, at.call(5.0, 1.3, 18.0), m.wood)
		world._collider(at.call(5.0, 0.5, 18.0), Vector3(2.2, 1, 2.2))
	)
	steps.append(func():
		preload("res://scripts/regional_civic_dressing.gd").decorate(world as Node3D,"cloudgrove",preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		# New island ground and protective edge rails are built by the canonical rects loop.
		world._box(at.call(128,0.025,-3),Vector3(16,.05,2.6),m.cobble)
		for p in [Vector2(121,-9),Vector2(135,-9),Vector2(122,5),Vector2(135,5)]:
			_tree(world,at.call(p.x,0,p.y),Color("bbd8df"))
		for x in [124.0,132.0]:
			if Citadel.prop(world as Node3D,"scholar_desk",at.call(x,0,1.2),Vector3(1.0,.9,.82))==null:
				world._box(at.call(x,.22,1.2),Vector3(1.65,.44,.6),m.wood)
			world._cyl(at.call(x,.73,2.0),.19,.34,.42,gold,8)
		var posts:Material=white
		for x in [126.0,130.0]:
			world._cyl(at.call(x,.82,-8),.07,.11,1.64,posts,8)
			world._cyl(at.call(x,1.66,-8),.14,.27,.28,gold,8)
		world._box(at.call(128,1.82,-8),Vector3(4.35,.12,.18),blue)
		for x in [126.8,128.0,129.2]:
			world._cyl(at.call(x,1.46,-8),.07,.16,.32,gold,8)
		for x in [124.0,132.0]:
			Citadel.prop(world as Node3D,"wisdom_terrace",at.call(x,0,3.6))
		Citadel.prop(world as Node3D,"wisdom_tablet",at.call(128,0,-8.6),Vector3(.8,.75,.8))
		_landmark_label(world,at.call(128,2.0,-7),"Larkglass Reach")
	)
	steps.append(func():
		# New southern annex: approach via the existing rail-aware deck builder.
		world._box(at.call(128,.025,17.0),Vector3(3.4,.05,6.0),m.cobble)
		_house(world,at.call(128,0,21.0),7.0,3.4,4.0,white,blue,gold)
		preload("res://scripts/cloudgrove_academy.gd").prop(world as Node3D,"roof_crown",at.call(128,5.55,21.0))
		for x in [122.2,133.8]:
			_tree(world,at.call(x,0,24),Color("c2dce8"))
		_landmark_label(world,at.call(128,3.1,17.6),"Grand Academy of Wisdom")
	)
	steps.append(func():
		var depth=preload("res://scripts/cloudgrove_academy_depth.gd")
		for x in [108.0,148.0]:
			_house(world,at.call(x,0,20.0),5.6,3.0,3.5,white,blue,gold)
			depth.courtyard(world as Node3D,at.call(x,0,20.0))
			_landmark_label(world,at.call(x,3.0,23.5),"Lenswright Laboratory" if x<128.0 else "Windscript Scriptorium")
	)
	steps.append(func():
		var depth=preload("res://scripts/cloudgrove_academy_depth.gd")
		_house(world,at.call(128,0,37.0),7.2,3.6,4.6,white,blue,gold)
		depth.courtyard(world as Node3D,at.call(128,0,37.0))
		preload("res://scripts/cloudgrove_academy.gd").prop(world as Node3D,"roof_crown",at.call(128,6.1,37.0))
		_landmark_label(world,at.call(128,3.2,40.2),"Hall of the Five Orders")
	)
	steps.append(func():
		_house(world,at.call(108,0,37.0),6.0,3.6,4.4,white,blue,gold)
		var proving=preload("res://scripts/astral_proving_art.gd")
		proving.prop(world as Node3D,"arch",at.call(108,0,39.3))
		for x in [103.5,112.5]:
			proving.prop(world as Node3D,"beacon",at.call(x,0,39.6))
			world._collider(at.call(x,.5,39.6),Vector3(1.1,1,1.12))
		_landmark_label(world,at.call(108,3.3,40.5),"Astral Proving Grounds")
	)
	steps.append(func():
		var proving=preload("res://scripts/astral_proving_art.gd")
		_house(world,at.call(148,0,37.0),6.4,3.6,5.0,white,blue,gold)
		proving.prop(world as Node3D,"arch",at.call(148,0,39.3))
		var grand=preload("res://scripts/grandmaster_art.gd")
		for x in [143.5,152.5]:
			# Keep the bridge-to-door corridor open; rear statues flank the sanctum.
			grand.prop(world as Node3D,"guardian_crown",at.call(x,0,33.5))
			world._collider(at.call(x,.5,33.5),Vector3(2.05,1,1.21))
		_landmark_label(world,at.call(148,3.3,40.5),"Grandmaster Sanctum")
	)
	steps.append(func():
		var proving=preload("res://scripts/astral_proving_art.gd")
		var eternal=preload("res://scripts/eternal_art.gd")
		if eternal.prop(world as Node3D,"palace",at.call(168,0,37.0))!=null:
			world._collider(at.call(168,1,37.0),Vector3(8,2,4.5))
		else:
			_house(world,at.call(168,0,37.0),8,4.5,5.7,white,blue,gold)
		for x in [162.5,173.5]:
			proving.prop(world as Node3D,"beacon",at.call(x,0,39.0))
			world._collider(at.call(x,.5,39.0),Vector3(1.1,1,1.12))
		_landmark_label(world,at.call(168,3.5,40.4),"Palace of the Eternal Scholars")
	)
	steps.append(func():
		var depth=preload("res://scripts/cloudgrove_academy_depth.gd")
		_house(world,at.call(168,0,20.0),7.0,3.6,4.2,white,blue,gold)
		depth.courtyard(world as Node3D,at.call(168,0,20.0))
		preload("res://scripts/cloudgrove_academy.gd").prop(world as Node3D,"roof_crown",at.call(168,5.7,20.0))
		_landmark_label(world,at.call(168,3.3,23.5),"Forbidden Library")
	)
	steps.append(func():
		var civic=preload("res://scripts/cloudgrove_civic_art.gd")
		for z in [20.0,37.0]:
			_house(world,at.call(190,0,z),6.0,3.2,3.8,white,blue,gold)
			preload("res://scripts/cloudgrove_academy.gd").prop(world as Node3D,"roof_crown",at.call(190,5.2,z))
			civic.decorate(world as Node3D,at.call(190,0,z),z<30.0)
			_landmark_label(world,at.call(190,3.3,z+3.1),"Aerie Commons" if z<30.0 else "Windwright Exchange")
	)
	steps.append(func():
		var harbor=preload("res://scripts/cloudgrove_harbor_art.gd")
		var lite:=preload("res://scripts/lite.gd").on()
		for z in [20.0,38.0]:
			_house(world,at.call(216,0,z),7.0,3.4,4.2,white,blue,gold)
			preload("res://scripts/cloudgrove_academy.gd").prop(world as Node3D,"roof_crown",at.call(216,5.7,z))
			harbor.decorate(world as Node3D,at.call(216,0,z),z<30.0,lite)
			_landmark_label(world,at.call(216,3.3,z+3.2),"Celestial Harbor" if z<30.0 else "Hanging Gardens")
	)
	steps.append(func():
		preload("res://scripts/hinterland_scenery.gd").districts(world,"cloudgrove",CENTRE,preload("res://scripts/lite.gd").on(),false)
	)
	steps.append_array(preload("res://scripts/hinterland_scenery.gd").site_steps(world,"cloudgrove",CENTRE,preload("res://scripts/lite.gd").on()))
	steps.append(func():
		preload("res://scripts/cloudfall_gardens.gd").decorate(world as Node3D,CENTRE,preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		preload("res://scripts/cloudgrove_sky_isles.gd").dress(world as Node3D,CENTRE,BRIDGES,preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		Celestial.populate(world as Node3D,CENTRE,preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		var royal=preload("res://scripts/cloudgrove_royal_art.gd")
		var lite:=preload("res://scripts/lite.gd").on()
		royal.decorate(world as Node3D,lite)
		royal.bridges(world as Node3D,CENTRE,BRIDGES,lite)
		_landmark_label(world,royal.BASE+Vector3(0,3.2,3.2),"Royal Aerie")
	)
	steps.append(func():
		var festival=preload("res://scripts/cloudgrove_festival.gd")
		preload("res://scripts/cloudgrove_festival_art.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
		_landmark_label(world,festival.BASE+Vector3(0,3.2,-2.4),"Festival of the Winds")
		for id in festival.STOPS:
			_landmark_label(world,festival.STOPS[id]+Vector3(0,2.0,-1.25),"Sky shuttle")
	)
	steps.append(func():
		var skyroot=preload("res://scripts/cloudgrove_skyroot.gd")
		preload("res://scripts/cloudgrove_skyroot_art.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
		_landmark_label(world,skyroot.BASE+Vector3(0,4.1,2.6),"Skyroot Memory Archive")
	)
	steps.append(func():
		var forgotten=preload("res://scripts/cloudgrove_forgotten.gd")
		preload("res://scripts/cloudgrove_forgotten_art.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
		_landmark_label(world,forgotten.BASE+Vector3(0,4.2,2.8),"Forgotten Citadel")
	)
	steps.append(func():
		var homes=preload("res://scripts/cloudgrove_residential.gd")
		preload("res://scripts/cloudgrove_residential_art.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
		_landmark_label(world,homes.BASE+Vector3(0,3.2,3.7),"Silkwind Row")
	)
	steps.append(func():
		preload("res://scripts/cloudgrove_props.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
		load("res://scripts/cloudgrove_canopy.gd").decorate(world as Node3D,preload("res://scripts/lite.gd").on())
	)
	steps.append(func():
		load("res://scripts/cloudgrove_shape.gd").relocate(world, CENTRE)
	)
	steps.append(func():
		load("res://scripts/cloudgrove_batch.gd").batch(world as Node3D, CENTRE)
	)
	return steps

## Two open-air civic places, deliberately outside the contested royal court.
## They keep Cloudgrove's differing views of the Great Bell unresolved.
static func _cloudbell_overlook(world: Node, at: Callable, stone: Material, roof: Material, glow: Material) -> void:
	var base: Vector3 = at.call(50.0, 0.0, -1.0)
	world._cyl(base + Vector3(0, 0.25, 0), 3.4, 3.4, 0.5, stone, 12)
	if Celestial.prop(world as Node3D,"bell",base+Vector3(0,.5,-2))==null:
		for side in [-2.1, 2.1]:
			world._cyl(base + Vector3(side, 1.2, -2.0), 0.18, 0.18, 2.4, world.mats.wood, 6)
		world._box(base + Vector3(0, 2.45, -2), Vector3(5, 0.25, 1), roof)
		world._cyl(base + Vector3(0, 1.5, -2), 0.68, 0.95, 1.0, glow, 8)
	world._collider(base + Vector3(0, 0.5, -2), Vector3(1.6, 1, 1.6))
	_tree(world, at.call(45.0, 0, -9.0), Color("a4d0e8"))
	_tree(world, at.call(55.0, 0, -9.0), Color("dbb8f1"))
	_landmark_label(world, base + Vector3(0, 4.15, 0), "Cloudbell Overlook")

static func _dewdrift_nursery(world: Node, at: Callable, grass: Material, glow: Material) -> void:
	var base: Vector3 = at.call(-50.0, 0.0, -4.0)
	world._box(base + Vector3(0, 0.08, 0), Vector3(8, 0.12, 5), grass)
	for x in [-3.0, 3.0]:
		for z in [-1.6, 1.6]:
			if Celestial.prop(world as Node3D,"planter",base+Vector3(x,.14,z))==null:
				world._cyl(base + Vector3(x, 0.35, z), 0.35, 0.5, 0.65, world.mats.wood, 7)
				world._cyl(base + Vector3(x, 0.8, z), 0.32, 0.45, 0.22, glow, 7)
	_tree(world, at.call(-55.0, 0, -9.0), Color("aedcb8"))
	_tree(world, at.call(-45.0, 0, -9.0), Color("e8b8cc"))
	_landmark_label(world, base + Vector3(0, 2.5, 0), "Dewdrift Nursery")

## Each added district is reached on foot by bridge from the original kingdom.
## Doors are built as part of Interiors.build; the matching exteriors stay here.
static func _new_districts(world: Node, at: Callable, grass: Material, white: Material, blue: Material, gold: Material) -> void:
	var m: Dictionary = world.mats
	# Kitefen Terraces: a wind-swept artisans' walk above the landing.
	world._box(at.call(0, 0.025, 27), Vector3(3.4, 0.05, 15), m.cobble)
	_house(world, at.call(0, 0, 30), 5.2, 3.0, 3.0, white, blue, gold)
	for x in [-6.3, 6.3]:
		for z in [28.0, 36.0]:
			_tree(world, at.call(x, 0, z), Color("a8d6eb"))
			world._cyl(at.call(x * 0.86, 1.5, z), 0.08, 0.08, 3.0, m.wood, 6)
			world._box(at.call(x * 0.86, 3.0, z), Vector3(0.45, 0.6, 0.15), world._glow(Color("e4c0ff"), 1.0))
	_landmark_label(world, at.call(0, 2.7, 37), "Kitefen Terraces")

	# The Zephyr Observatory stands beyond the palace court, not above its roof.
	world._box(at.call(0, 0.025, -44), Vector3(3.5, 0.05, 15), m.cobble)
	_house(world, at.call(0, 0, -51), 7.2, 4.0, 3.7, white, blue, gold)
	for x in [-8.0, 8.0]:
		_tower(world, at.call(x, 0, -50), 4.2, white, blue, gold)
	if Celestial.prop(world as Node3D,"lens",at.call(0,5.20,-51))==null:
		world._cyl(at.call(0, 5.15, -51), 1.6, 1.6, 0.22, gold, 12)
	_landmark_label(world, at.call(0, 3, -44.5), "Zephyr Observatory")
	for x in [-8.0, 8.0]:
		_tree(world, at.call(x, 0, -43.5), Color("bfccff"))

	# Driftglass Quay is the last inhabited platform before the open sky.
	world._box(at.call(68.0, 0.022, -4), Vector3(17, 0.04, 2.6), m.cobble)
	_house(world, at.call(72, 0, -8), 6.0, 3.0, 3.2, white, blue, gold)
	for x in [67.0, 76.5]:
		world._cyl(at.call(x, 1.4, -1), 0.11, 0.11, 2.8, m.wood, 7)
		world._box(at.call(x, 3, -1), Vector3(0.4, 0.6, 0.4), world._glow(Color("a8e8ff"), 1.0))
	_tree(world, at.call(77.0, 0, -9), Color("f0c5e5"))
	_landmark_label(world, at.call(71, 2.4, 1), "Driftglass Quay")

	# Whisperfen: an exposed, naturally hostile branch of the floating wilds.
	for point in [Vector2(-57, -25), Vector2(-45, -27), Vector2(-57, -35), Vector2(-46, -36)]:
		_tree(world, at.call(point.x, 0, point.y), Color("829bb9"))
	for point in [Vector2(-53, -31), Vector2(-48, -35), Vector2(-56, -29)]:
		world._cyl(at.call(point.x, 0.5, point.y), 0.5, 0.7, 1.0, m.stone, 7)
		world._collider(at.call(point.x, 0.5, point.y), Vector3(1.2, 1.0, 1.2))
	_landmark_label(world, at.call(-50, 2.7, -24), "Whisperfen Wilds")

	# Existing western/eastern hubs receive genuinely enterable buildings.
	_house(world, at.call(-50, 0, -8), 6.0, 3.0, 2.9, m.plaster, blue, gold)
	_house(world, at.call(50, 0, -8), 5.5, 3.0, 3.2, white, blue, gold)

## A quiet flowering sanctuary. The central promenade and bridge stay clear.
static func _crown_grove(world: Node, at: Callable, stone: Material) -> void:
	# The Observatory blocks the direct line. Give visitors two legible
	# walkways around the building without changing its door or collision.
	for side in [-1.0,1.0]:
		world._box(at.call(side*2.75,.028,-46.25),Vector3(5.5,.052,1.25),world.mats.cobble)
		world._box(at.call(side*5.5,.028,-50.4),Vector3(1.5,.052,8.5),world.mats.cobble)
	world._box(at.call(0,.028,-54.65),Vector3(11,.052,1.35),world.mats.cobble)
	# Low carved rail caps guide the approach; the existing walkable union
	# still controls the bridge edges, so no new movement blockers are added.
	for side in [-1.0,1.0]:
		world._box(at.call(side*1.85,.23,-58),Vector3(.2,.46,3.7),stone)
		world._box(at.call(side*1.85,.49,-58),Vector3(.28,.12,3.7),world.mats.wood)
	world._box(at.call(0, 0.025, -67), Vector3(4, 0.05, 14), world.mats.cobble)
	for x in [-9.5, -5.5, 5.5, 9.5]:
		for z in [-73.5, -62.5]:
			_tree(world, at.call(x, 0, z), Color("c1e6dd") if x < 0 else Color("dec4ee"))
	for x in [-7.0, 7.0]:
		world._box(at.call(x, 0.5, -68), Vector3(3, 1, 0.8), stone)
		world._collider(at.call(x, 0.5, -68), Vector3(3, 1, 0.8))
	_landmark_label(world, at.call(0, 3, -61), "Crown Grove")

## A new walkable civic island: open garden paths, an ornamental pavilion,
## and a furnished herbarium. Keep the eastbound bridge and door clear.
static func _silverwind(world: Node,at: Callable,white: Material,blue: Material,gold: Material)->void:
	var module=preload("res://scripts/region_module.gd")
	var data:=module.read("res://content/regions/silverwind_gardens.json")
	var materials:Dictionary={"cobble":world.mats.cobble,"wood":world.mats.wood,"white":white,"blue":blue,"gold":gold,"seed_glow":world._glow(Color("b5e7db"),.45)}
	if module.build(world,data,at,materials,_tree,_landmark_label):
		world.set_meta("silverwind_module_loaded",true)
		return
	push_warning("Silverwind layout invalid; using bundled compatibility builder")
	_silverwind_fallback(world,at,white,blue,gold)
static func _silverwind_fallback(world: Node,at: Callable,white: Material,blue: Material,gold: Material)->void:
	var m: Dictionary=world.mats
	world._box(at.call(94,0.025,-4),Vector3(12,.04,3),m.cobble)
	world._box(at.call(99,0.026,0),Vector3(3,.045,12),m.cobble)
	for x in [91.0,106.0]:
		for z in [-10.5,4.5]:
			_tree(world,at.call(x,0,z),Color("b0d6d0"))
	for x in [94.0,104.0]:
		for z in [-.5,2.2]:
			world._box(at.call(x,.22,z),Vector3(1.6,.44,1.25),m.wood)
			for side in [-.42,.42]:
				world._cyl(at.call(x+side,.68,z),.17,.24,.5,world._glow(Color("b5e7db"),.45),6)
	# Open pavilion, non-solid posts placed away from the main path.
	for x in [101.2,105.8]:
		for z in [-9.8,-5.2]:
			world._cyl(at.call(x,1.4,z),.13,.16,2.8,white,8)
	var roof:=PrismMesh.new()
	roof.size=Vector3(5.4,1.2,5.3)
	world._mesh(roof,at.call(103.5,3.4,-7.5),blue)
	world._cyl(at.call(103.5,4.15,-7.5),.10,.15,.5,gold,8)
	_landmark_label(world,at.call(98,2.6,-3.5),"Silverwind Gardens")
static func _landmark_label(world: Node, pos: Vector3, words: String) -> void:
	var sign := Label3D.new()
	sign.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	sign.text = words
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 30
	sign.pixel_size = 0.0058
	sign.outline_size = 10
	sign.visibility_range_end = 14.0
	sign.visibility_range_end_margin = 3.0
	sign.position = pos
	sign.modulate = Color("fbf1d5")
	sign.visibility_range_end = 58.0
	sign.visibility_range_end_margin = 6.0
	world.add_child(sign)

## A fluffy bank of cloud hugging every island. One MultiMesh, so it costs a single draw.
static func _rim(world: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var step := 2.6 if preload("res://scripts/lite.gd").on() else 1.6
	var spots: Array = []
	var shape = load("res://scripts/cloudgrove_shape.gd")
	var count := ISLES.size() + WILDS.size()
	for index in count:
		for smp in shape.samples(index, step, rng):
			var p0: Vector2 = smp[0] + Vector2(CENTRE.x, CENTRE.z)
			var out: Vector2 = smp[1]
			for layer in 2:
				var size := rng.randf_range(0.7, 1.15) * (1.0 if layer == 0 else 1.4) * (1.25 if step > 2.0 else 1.1)
				var p: Vector2 = p0 + out * (size * 0.75 + layer * 0.9)
				if preload("res://scripts/cloudfall_gardens.gd").rim_gap(p,CENTRE,step>2.0):
					continue
				# never over ground someone can stand on
				if walkable(p.x, p.y):
					continue
				spots.append(Transform3D(Basis().scaled(Vector3(size, size * 0.55, size)), Vector3(p.x, -0.8 - layer * 0.6 + rng.randf_range(-0.15, 0.15), p.y)))
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 8
	ball.rings = 4
	var soft := StandardMaterial3D.new()
	soft.albedo_color = Color("f4f6ff")
	soft.emission_enabled = true
	soft.emission = Color("8c9ad0")
	soft.emission_energy_multiplier = 0.35
	soft.roughness = 1.0
	ball.material = soft
	# Draw-call ratchet (placement 2026-12-19): the rim sat at the origin
	# with no range cull and drew from anywhere. Recentring on the batch
	# centroid + 58 m/spread cull (patch convention) keeps every cloud's
	# world transform identical; far regions stop paying the draw.
	var centre := Vector3.ZERO
	for s in spots:
		centre += s.origin
	centre /= maxf(1.0, float(spots.size()))
	var spread := 0.0
	for s in spots:
		spread = maxf(spread, Vector2(s.origin.x - centre.x, s.origin.z - centre.z).length())
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ball
	many.instance_count = spots.size()
	for i in spots.size():
		var t: Transform3D = spots[i]
		t.origin -= centre
		many.set_instance_transform(i, t)
	var node := MultiMeshInstance3D.new()
	node.name = "CloudRim"
	node.position = centre
	node.multimesh = many
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 58.0 + ceilf(spread)
	node.visibility_range_end_margin = 6.0
	world.add_child(node)

## Both endings are built hidden; apply() shows the chosen one.
## Perf (placement 2026-12-21): the 16 ending prims sat grouped+
## invisible range-0/shadow-on, so the streamed join never touched
## them. Each ending now builds under a named holder (the group
## member apply() toggles) and joins in place by material —
## tie 4 -> 1, free 12 -> 2, 58+6 cull, shadow off, draws -13
## when an ending shows; prims/positions/materials identical.
## The tether is 13.9 m: at 14.0 its AABB diagonal (14.006) sat
## just over the join's authored-piece cap and vetoed the holder;
## both ends stay buried in the knot / free in cloud either way.
static func _story(world: Node, gold: Material, white: Material) -> void:
	var batch = load("res://scripts/static_batch.gd")
	var braid: Material = world._glow(Color("c89838"), 0.2)
	var first := world.get_child_count()
	for side in [-5.4, 5.4]:      # re-tied: golden tethers run down toward the trunk
		var rope: MeshInstance3D = world._cyl(CENTRE + Vector3(side, -5.6, 23.6), 0.14, 0.14, 13.9, braid, 8)
		rope.rotation_degrees.x = -32.0
		world._cyl(CENTRE + Vector3(side, 0.35, 19.7), 0.14, 0.2, 0.8, braid, 8)
	_hold(world, first, "CgTie", "cg_tie", batch)
	var violet: Material = world._glow(Color("b88cff"), 0.8)
	first = world.get_child_count()
	for p in [Vector2(-12.5, 2.0), Vector2(12.5, 2.0), Vector2(-9.5, -21.5), Vector2(9.5, -21.5), Vector2(-5.5, 11.0), Vector2(4.2, 11.0)]:      # free: tall sails
		world._cyl(CENTRE + Vector3(p.x, 2.0, p.y), 0.09, 0.12, 4.0, white, 6)
		world._box(CENTRE + Vector3(p.x + 0.7, 3.0, p.y), Vector3(1.3, 1.7, 0.06), violet)
	_hold(world, first, "CgFree", "cg_free", batch)

## Gather the prims built since `first` under a named, grouped,
## hidden holder and join them in place (vigil precedent).
static func _hold(world: Node, first: int, holder_name: String,
		group: String, batch: Variant) -> void:
	var nodes := world.get_children().slice(first)
	var holder := Node3D.new()
	holder.name = holder_name
	world.add_child(holder)
	for child in nodes:
		child.reparent(holder, true)
	batch.join_toggle_holder(holder)
	holder.add_to_group(group)
	holder.visible = false

## Edge rectangles share openings exactly. Merge contiguous 1-unit edge cells
## into long colliders, then batch both parts of the ornamental rails.
## Integer cell centres are exact for authored rectangular islands and bridges.
## Keep this separate from continuous player walkability (which still uses Rect2).
static func rail_cells() -> Dictionary:
	var cells: Dictionary={}
	for r: Rect2 in rects():
		for x in range(ceili(r.position.x-0.5),ceili(r.end.x-0.5)):
			for z in range(ceili(r.position.y-0.5),ceili(r.end.y-0.5)):
				cells[Vector2i(x,z)]=true
	return cells

static func _rails(world: Node, gold: Material) -> void:
	var all := rects()
	var bounds: Rect2 = all[0]
	for area in all:
		bounds = bounds.merge(area)
	var directions := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	var occupied:=rail_cells()
	var runs := {}
	var posts: Array[Vector3] = []
	for ix in range(int(bounds.position.x), int(bounds.end.x)):
		for iz in range(int(bounds.position.y), int(bounds.end.y)):
			var c := Vector2(ix + 0.5, iz + 0.5)
			if not occupied.has(Vector2i(ix,iz)):
				continue
			for side in directions.size():
				var dir: Vector2 = directions[side]
				if occupied.has(Vector2i(ix,iz)+Vector2i(dir)):
					continue
				var line := Vector2i(side, ix if dir.x != 0.0 else iz)
				if not runs.has(line):
					runs[line] = []
				runs[line].append(iz if dir.x != 0.0 else ix)
				if (ix + iz) % 2 == 0 and not load("res://scripts/cloudgrove_shape.gd").shaped(c - Vector2(CENTRE.x, CENTRE.z)):
					var at: Vector2 = c + dir * 0.45
					posts.append(Vector3(at.x, 0.35, at.y))
	for line: Vector2i in runs:
		var cells: Array = runs[line]
		cells.sort()
		var first: int = cells[0]
		var last := first
		for i in range(1, cells.size()):
			var cell: int = cells[i]
			if cell != last + 1:
				_edge_span(world, directions[line.x], line.y, first, last)
				first = cell
			last = cell
		_edge_span(world, directions[line.x], line.y, first, last)
	_rail_mesh(world, posts, Vector3(0.14, 0.7, 0.14), world.mats.wood, 0.0)
	_rail_mesh(world, posts, Vector3(0.18, 0.1, 0.18), gold, 0.4)

static func _edge_span(world: Node, dir: Vector2, inside: int, first: int, last: int) -> void:
	var normal := float(inside) + 0.5 + (dir.x if dir.x != 0.0 else dir.y) * 0.9
	var along := float(first + last) * 0.5 + 0.5
	var length := float(last - first + 1) + 0.04
	if dir.x != 0.0:
		world._collider(Vector3(normal, 1, along), Vector3(0.8, 2, length))
	else:
		world._collider(Vector3(along, 1, normal), Vector3(length, 2, 0.8))

static func _rail_mesh(world: Node, posts: Array[Vector3], size: Vector3, mat: Material, lift: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	# Same ratchet as _rim: recentre + 58 m/spread range cull, posts unmoved.
	var centre := Vector3.ZERO
	for p in posts:
		centre += p
	centre /= maxf(1.0, float(posts.size()))
	var spread := 0.0
	for p in posts:
		spread = maxf(spread, Vector2(p.x - centre.x, p.z - centre.z).length())
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = posts.size()
	for i in posts.size():
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, posts[i] + Vector3.UP * lift - centre))
	var node := MultiMeshInstance3D.new()
	node.name = "RailPosts"
	node.position = centre
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 58.0 + ceilf(spread)
	node.visibility_range_end_margin = 6.0
	world.add_child(node)

## Landmark hints and sparse dressing leave the bridge approach and central run open.
static func _frontier(world: Node, gold: Material) -> void:
	var stone: Material = world.mats.stone
	var glow: Material = world._glow(Color("8fbfff"), 0.65)
	for p in [Vector2(18, -54), Vector2(40, -54), Vector2(17.5, -70), Vector2(40.5, -71)]:
		_tree(world, CENTRE + Vector3(p.x, 0, p.y), Color("a4a5dc"))
	for p in [Vector2(19, -61), Vector2(38, -62), Vector2(23, -72)]:
		var at := CENTRE + Vector3(p.x, 0.58, p.y)
		world._cyl(at, 0.22, 0.82, 1.16, stone, 7)
		world._collider(at, Vector3(1.25, 1.16, 1.25))
	var drum := CENTRE + Vector3(29, 0, -72)
	world._cyl(drum + Vector3(0, 0.2, 0), 1.4, 1.55, 0.4, stone, 10)
	world._cyl(drum + Vector3(0, 0.48, 0), 1.1, 1.22, 0.15, glow, 10)
	world._cyl(drum + Vector3(0, 1.15, 0), 0.48, 0.62, 1.38, stone, 8)
	world._cyl(drum + Vector3(0, 1.87, 0), 0.57, 0.57, 0.12, gold, 8)
	world._collider(drum + Vector3(0, 0.55, 0), Vector3(2.7, 1.1, 2.7))
	for x in [24.4, 29.6]:
		var at := CENTRE + Vector3(x, 0, -49.3)
		world._cyl(at + Vector3(0, 0.9, 0), 0.11, 0.16, 1.8, stone, 7)
		world._cyl(at + Vector3(0, 1.87, 0), 0.21, 0.24, 0.16, glow, 7)
	var sign := Label3D.new()
	sign.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	sign.position = CENTRE + Vector3(27, 2.35, -49.3)
	sign.text = FRONTIER_NAME + "\nWilds  ·  Lv 12–14"
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 39
	sign.outline_size = 10
	sign.pixel_size = 0.007
	sign.modulate = Color("c4d7ff")
	world.add_child(sign)

## Solid baked buildings (tools/build_cloudgrove_buildings.py): one mesh per footprint, door/windows/roof all in the model.
static func _f1(v: float) -> String:
	return ("%.1f" % v).replace(".", "p")

static func _house(world: Node, pos: Vector3, w: float, d: float, h: float, wall: Material, roof: Material, gold: Material) -> void:
	var id := "bld_house_%s_%s_%s_%s" % [_f1(w), _f1(d), _f1(h), "p" if wall == world.mats.plaster else "c"]
	world._collider(pos + Vector3(0, 1, 0), Vector3(w, 2, d))
	if preload("res://scripts/lebellia_environment.gd").prop(world as Node3D, id, pos, 1.0, 0.0, "cloudgrove_buildings") != null:
		return
	var authored:=Celestial.prop(world as Node3D,"house",pos,Vector3(w,h,d))
	if authored==null:
		world._box(pos + Vector3(0, h / 2.0, 0), Vector3(w, h, d), wall)
		var prism := PrismMesh.new()
		prism.size = Vector3(w + 0.7, 1.3, d + 0.6)
		world._mesh(prism, pos + Vector3(0, h + 0.65, 0), roof)
		world._box(pos + Vector3(0, h + 0.05, d / 2.0 + 0.05), Vector3(w + 0.3, 0.16, 0.12), gold)
	world._box(pos + Vector3(0, 0.7, d / 2.0 + 0.04), Vector3(0.85, 1.4, 0.08), world.mats.wood)
	for side in [-1.0, 1.0]:
		world._box(pos + Vector3(side * w * 0.3, 1.3, d / 2.0 + 0.04), Vector3(0.6, 0.7, 0.08), world.mats.window)

static func _tower(world: Node, pos: Vector3, h: float, wall: Material, roof: Material, gold: Material) -> void:
	world._collider(pos + Vector3(0, 1, 0), Vector3(1.9, 2, 1.9))
	if preload("res://scripts/lebellia_environment.gd").prop(world as Node3D, "bld_tower_" + _f1(h), pos, 1.0, 0.0, "cloudgrove_buildings") != null:
		return
	world._cyl(pos + Vector3(0, h / 2.0, 0), 0.9, 1.05, h, wall, 10)
	if Celestial.prop(world as Node3D,"tower",pos+Vector3(0,h,0))==null:
		world._cyl(pos + Vector3(0, h + 0.9, 0), 0.0, 1.35, 1.8, roof, 10)
		world._cyl(pos + Vector3(0, h + 2.0, 0), 0.12, 0.12, 0.35, gold, 6)
	world._box(pos + Vector3(0, h * 0.7, 0.96), Vector3(0.35, 0.6, 0.1), world.mats.window)

static func _tree(world: Node, pos: Vector3, c: Color) -> void:
	world._cyl(pos + Vector3(0, 0.8, 0), 0.14, 0.22, 1.6, world.mats.wood, 6)
	for part in [[Vector3(0, 2.0, 0), 0.95], [Vector3(-0.5, 1.7, 0.2), 0.6], [Vector3(0.55, 1.75, 0), 0.65]]:
		var ball := SphereMesh.new()
		ball.radius = part[1]
		ball.height = part[1] * 1.5
		ball.radial_segments = 8
		ball.rings = 4
		world._mesh(ball, pos + part[0], world._glow(c, 0.15))
	world._collider(pos + Vector3(0, 0.5, 0), Vector3(0.5, 1, 0.5))
