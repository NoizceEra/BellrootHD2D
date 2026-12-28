extends RefCounted
## The shape of the whole overworld: wandering region borders, winding roads and river, ponds.
## Ground, scenery, weather, collision and both maps read from here.

const WORLD := Rect2(-24, -50, 314, 100)
const MAP := Rect2(-30, -58, 326, 116)          # the painted map adds a coast around the land
const BAKED := "res://art/baked/%s.res"
const PX := 4                                   # ground mask pixels per world unit
const MAP_PX := 2
const TOWER := Rect2(42, -20, 34, 40)           # walled, so its border stays straight

## Region rectangles before warping, with the ground's two tones, fleck, sparkle and map colour.
const LANDS := [
	["Chimecross", Rect2(-24, -25, 32, 50), "47763a", "6c9440", "f4b6d0", 0.0, "6f9455"],
	["Rimeshelf", Rect2(-24, -50, 32, 25), "b4c8e0", "dce8f6", "ffffff", 0.4, "b9ccd8"],
	["Weeping Roots", Rect2(-24, 25, 32, 25), "23463f", "35584c", "7affd8", 0.7, "4a7a6a"],
	["Weeping Roots", Rect2(8, 20, 68, 30), "23463f", "35584c", "7affd8", 0.7, "4a7a6a"],
	["Fogwood", Rect2(8, -50, 68, 30), "3e4766", "525a7e", "c4a8ff", 0.5, "7a7f9c"],
	["Orchard Boughs", Rect2(8, -20, 34, 40), "7c8a34", "b09a3c", "ffe08a", 0.0, "a2a24c"],
	["Bell Tower", Rect2(42, -20, 34, 40), "8a7050", "a8895c", "6a5038", 0.0, "b49a6c"],
	["Storm Crown", Rect2(76, -50, 34, 100), "36365a", "484a72", "ffe35a", 0.8, "6a678c"],
	["Reedmarsh", Rect2(110, -50, 60, 50), "4c6b38", "6e8a46", "d8f0a0", 0.3, "6f8a52"],
	["Amber Fields", Rect2(110, 0, 60, 50), "9a7a2a", "c09a3a", "ffe8a0", 0.3, "c19a48"],
	["Glasswater Shore", Rect2(170, -50, 60, 50), "7aa0b0", "a8ccd8", "ffffff", 0.4, "93bcc8"],
	["Emberdeep", Rect2(170, 0, 60, 50), "4a2a26", "7a3e2a", "ff9a40", 0.6, "a05a40"],
	["Starfall Heights", Rect2(230, -50, 60, 50), "3a3468", "5a4e90", "ffffff", 0.6, "7a6aa8"],
	["The Silent Root", Rect2(230, 0, 60, 50), "23202c", "36323e", "8a80a8", 0.3, "55505f"],
]

## x, z, radius
const PONDS := [Vector3(125, -14, 4.2), Vector3(162, -15, 3.6), Vector3(122, -34, 2.8), Vector3(146, -17, 2.6),
	Vector3(-11, 18, 2.8), Vector3(13, 9, 2.0), Vector3(-15, 31, 2.6), Vector3(4, 44, 3.2), Vector3(31, 45, 2.4),
	Vector3(44, 28, 3.0), Vector3(68, 33, 2.6), Vector3(-2, 29, 1.8), Vector3(48, -45, 2.8),
	Vector3(184, -17, 4.0), Vector3(216, -14, 3.2), Vector3(193, -45, 2.6)]
## Dungeon doors that get a short path from the nearer long road.
const DOORS := [Vector2(150, -41), Vector2(150, 31), Vector2(210, -41), Vector2(210, 31), Vector2(270, 31)]
const BRIDGES := [-36.0, 1.2, 36.0]
const RIVER_STRAIGHT := [-36.0, -5.4, 1.2, 20.0, 36.0]     # bridges, the waterwheel and the fallen log
const LONG_KNOTS := [-8.0, 7.5, 22.0, 50.0, 80.0, 110.0, 140.0, 170.0, 200.0, 230.0, 260.0, 288.0]
const CROSS := [22.0, 80.0, 140.0, 200.0, 260.0]

static var trees: Array = []                    # [position, colour], filled by scenery, drawn on the map
static var _noise: FastNoiseLite
static var _ground: Array = []
static var _mask: Image
static var _map: ImageTexture

static func noise(x: float, y: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 41
		_noise.frequency = 0.09
	return _noise.get_noise_2d(x, y)

## The LANDS entry under a point, with its borders pushed about by noise.
static func entry(x: float, z: float) -> Array:
	var p := Vector2(x, z)
	if not TOWER.grow(1.0).has_point(p):
		p += Vector2(clampf(noise(x * 0.9, z * 0.9) * 7.0, -4.0, 4.0), clampf(noise(x * 0.9 + 500.0, z * 0.9) * 7.0, -4.0, 4.0))
		if TOWER.has_point(p):
			p = Vector2(x, z)
	p = p.clamp(WORLD.position, WORLD.end - Vector2(0.01, 0.01))
	for land in LANDS:
		if (land[1] as Rect2).has_point(p):
			return land
	return LANDS[0]

static func land(p: Vector3) -> String:
	return entry(p.x, p.z)[0]

## 0 at each knot, 1 halfway between two of them.
static func _bump(v: float, knots: Array) -> float:
	# Every authored knot list is strictly ascending. Match the first
	# inclusive interval at exact knots (lower bound, not upper bound).
	if not is_finite(v) or knots.size()<2 or v<knots[0] or v>knots[-1]:
		return 0.0
	var i:=maxi(0,knots.bsearch(v,true)-1)
	var s := sin(PI * (v - knots[i]) / (knots[i + 1] - knots[i]))
	return s * s

## The two long roads; side is -1 (north) or 1 (south). They bend south only, away from the waystones.
static func road_z(x: float, side: float) -> float:
	return side * 36.0 + 2.8 * _bump(x, LONG_KNOTS)

## The village road to the tower gate.
static func middle_z(x: float) -> float:
	return 1.2 - 1.8 * _bump(x, [7.5, 22.0, 42.0])

## A road running north to south.
static func cross_x(base: float, z: float) -> float:
	if base == 22.0:
		return base + 2.0 * _bump(z, [-36.0, -22.0, 1.2, 24.5, 36.0])
	if base == 80.0:
		return base + 2.5 * _bump(z, [-36.0, 1.2, 36.0])
	return base + 6.0 * sin(PI * clampf(z, -36.0, 36.0) / 36.0)

static func river_x(z: float) -> float:
	var near := 99.0
	for k in RIVER_STRAIGHT:
		near = minf(near, absf(z - k))
	return 7.5 + clampf((near - 1.8) / 6.0, 0.0, 1.0) * clampf(1.9 + noise(z * 1.4, 33.0) * 2.0, 0.4, 2.6)

## Every road as a list of points.
static func roads() -> Array:
	var out: Array = []
	for side in [-1.0, 1.0]:
		var long: Array = []
		for i in 297:
			long.append(Vector2(-8.0 + i, road_z(-8.0 + i, side)))
		out.append(long)
	out.append(range(8, 43).map(func(x): return Vector2(x, middle_z(x))))
	for base in CROSS:
		out.append(range(-36, 37).map(func(z): return Vector2(cross_x(base, z), z)))
	for door in DOORS:
		var from := Vector2(door.x, road_z(door.x, signf(door.y)))
		out.append(range(9).map(func(i): return from.lerp(door, i / 8.0)))
	return out

static func road_distance(p: Vector2) -> float:
	var d := 99.0
	# Both long roads share exactly the same bend. Preserve the old
	# operations/order for their endpoints, including non-finite inputs.
	if not (p.x < -9.0 or p.x > 289.0):
		var bend := 2.8 * _bump(p.x, LONG_KNOTS)
		d = minf(absf(p.y - (-36.0 + bend)), absf(p.y - (36.0 + bend)))
	if p.x >= 8.0 and p.x <= 43.0:
		d = minf(d, absf(p.y - middle_z(p.x)))
	if p.y > -37.0 and p.y < 38.0:
		for base in CROSS:
			if absf(p.x - base) < 12.0:
				d = minf(d, absf(p.x - cross_x(base, p.y)))
	for door in DOORS:
		if absf(p.x - door.x) < 8.0:
			var from := Vector2(door.x, road_z(door.x, signf(door.y)))
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, from, door)))
	return d

## Negative inside a pond.
static func water_distance(p: Vector2) -> float:
	var best := 99.0
	for w in PONDS:
		if absf(p.x - w.x) < w.z + 4.0 and absf(p.y - w.y) < w.z + 4.0:
			best = minf(best, p.distance_to(Vector2(w.x, w.y)) - w.z * (1.0 + noise(p.x * 4.0, p.y * 4.0) * 0.45))
	return best

static func _put(img: Image, i: int, j: int, channel: int, value: float) -> void:
	if i >= 0 and j >= 0 and i < img.get_width() and j < img.get_height():
		var c := img.get_pixel(i, j)
		if value > c[channel]:
			c[channel] = value
			img.set_pixel(i, j, c)

## Paints a soft disc into one channel of the mask.
static func _stamp(img: Image, at: Vector2, radius: float, channel: int) -> void:
	var c := (at - WORLD.position) * PX
	var r := int(ceil(radius * PX)) + 1
	for i in range(int(c.x) - r, int(c.x) + r + 1):
		for j in range(int(c.y) - r, int(c.y) + r + 1):
			var v := clampf((radius - Vector2(i + 0.5, j + 0.5).distance_to(c) / PX) * 2.5 + 0.5, 0.0, 1.0)
			if v > 0.0:
				_put(img, i, j, channel, v)

## Red: river channel. Green: road. Blue: pond water. Alpha: damp bank.
static func mask() -> Image:
	if _mask != null:
		return _mask
	var img := Image.create(int(WORLD.size.x) * PX, int(WORLD.size.y) * PX, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for road in roads():
		for i in road.size() - 1:
			for k in 3:
				var at: Vector2 = road[i].lerp(road[i + 1], k / 3.0)
				_stamp(img, at, 0.8 + noise(at.x * 5.0, at.y * 5.0) * 0.25, 1)
	for i in 400:
		var z := -50.0 + i * 0.25
		_stamp(img, Vector2(river_x(z), z), 1.7, 3)
		for px in range(int((river_x(z) - 1.0 - WORLD.position.x) * PX), int((river_x(z) + 1.0 - WORLD.position.x) * PX)):
			_put(img, px, i * PX / 4, 0, 1.0)
	for w in PONDS:
		var reach: float = w.z * 1.5 + 1.5
		for i in range(int((w.x - reach - WORLD.position.x) * PX), int((w.x + reach - WORLD.position.x) * PX)):
			for j in range(int((w.y - reach - WORLD.position.y) * PX), int((w.y + reach - WORLD.position.y) * PX)):
				var d := water_distance(WORLD.position + Vector2(i + 0.5, j + 0.5) / PX)
				_put(img, i, j, 2, clampf(-d * 2.0 + 0.5, 0.0, 1.0))
				_put(img, i, j, 3, clampf(1.0 - d / 1.4, 0.0, 1.0))
	_mask = img
	return _mask

## [tone a, tone b, fleck (alpha = sparkle), mask] for the ground shader.
static func ground_textures() -> Array:
	if _ground.is_empty():
		var images: Array = []
		for name in ["tone_a", "tone_b", "flecks", "mask"]:
			var path: String = BAKED % name
			images.append(load(path) if ResourceLoader.exists(path) else null)
		if null in images:
			images = ground_images()
		_ground = images.map(func(img): return ImageTexture.create_from_image(img))
	return _ground

static func ground_images() -> Array:
	var images: Array = []
	for i in 3:
		images.append(Image.create(int(WORLD.size.x), int(WORLD.size.y), false, Image.FORMAT_RGBA8))
	for i in int(WORLD.size.x):
		for j in int(WORLD.size.y):
			var land_here := entry(WORLD.position.x + i + 0.5, WORLD.position.y + j + 0.5)
			images[0].set_pixel(i, j, Color(land_here[2]))
			images[1].set_pixel(i, j, Color(land_here[3]))
			images[2].set_pixel(i, j, Color(Color(land_here[4]), land_here[5]))
	images.append(mask())
	return images

## The whole land painted for the maps: parchment, coast, water and roads.
static func map_texture() -> ImageTexture:
	if _map == null:
		var path: String = BAKED % "map"
		_map = ImageTexture.create_from_image(load(path) if ResourceLoader.exists(path) else map_image())
	return _map

static func map_image() -> Image:
	var m := mask()
	var img := Image.create(int(MAP.size.x) * MAP_PX, int(MAP.size.y) * MAP_PX, false, Image.FORMAT_RGB8)
	for i in img.get_width():
		for j in img.get_height():
			var p := MAP.position + Vector2(i + 0.5, j + 0.5) / MAP_PX
			var out := Vector2(maxf(maxf(WORLD.position.x - p.x, p.x - WORLD.end.x), 0.0), maxf(maxf(WORLD.position.y - p.y, p.y - WORLD.end.y), 0.0)).length()
			var shore := 2.8 + noise(p.x * 1.6, p.y * 1.6) * 4.5 - out        # positive on land
			var mottle := noise(p.x * 0.7, p.y * 0.7)
			var c: Color
			if out > 0.0 and shore < 0.0:
				c = Color("2e5064").lerp(Color("4a7488"), clampf(1.0 + shore / 3.0, 0.0, 1.0)) .lightened(maxf(mottle, 0.0) * 0.1)
				if shore > -0.6:
					c = Color("d8e4dc")
			else:
				c = Color(entry(p.x, p.y)[6]).lerp(Color("dcc596"), 0.2 + mottle * 0.25)
				if out > 0.0 and shore < 0.8:
					c = Color("8a7048")
				var k := Vector2i((p - WORLD.position) * PX)
				if out == 0.0 and k.x >= 0 and k.y >= 0 and k.x < m.get_width() and k.y < m.get_height():
					var here := m.get_pixelv(k)
					if here.g > 0.5:
						c = Color("7a5230")
					if here.b > 0.5 or here.r > 0.5:
						c = Color("4f87a0")
					elif here.a > 0.7:
						c = c.darkened(0.25)
			img.set_pixel(i, j, c)
	return img

## Writes the textures into the project. Run with  -- --bake  after changing this file.
static func bake() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/baked")
	var images := ground_images()
	images.append(map_image())
	for i in 5:
		ResourceSaver.save(images[i], BAKED % ["tone_a", "tone_b", "flecks", "mask", "map"][i], ResourceSaver.FLAG_COMPRESS)
