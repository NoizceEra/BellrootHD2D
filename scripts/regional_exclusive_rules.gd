extends RefCounted
## One locked ground footprint drives both the visible tell and damage.
const TELLS := {
	"spokes": ["FIND A GAP", Color("c0d8ff")],
	"wake": ["LEAVE THE WAKE", Color("93e7ca")],
	"jet": ["CROSS THE JET", Color("a5eeff")],
	"rake": ["CLEAR THE STRIP", Color("f6cd83")],
	"burrow": ["LEAVE THE MARK", Color("ffc67e")],
	"dash": ["DODGE THE DASH", Color("bbddff")],
	"globe": ["DODGE THE DROP", Color("ffe3a0")],
	"beats": ["CROSS TO THE QUIET SIDE", Color("d0b6fa")],
	"root_fork": ["TAKE THE GAP BETWEEN THE ROOTS", Color("bdf077")],
	"broken_ring": ["FIND AN OPENING IN THE RING", Color("f5aae5")],
	"scatter": ["STEP BETWEEN THE STONES", Color("ffcf83")],
	"storm_stripes": ["CROSS TO THE QUIET STRIPE", Color("ffdd7f")],
	"ripples": ["LEAVE THE SOLID RIPPLES", Color("f3b2ff")],
	"hedge_fan": ["SLIP BETWEEN THE HEDGES", Color("d8ef90")],
	"vein_tracks": ["STEP OFF THE LIT SEAM", Color("a3ffd7")],
	"dust_funnel": ["LEAVE THE FUNNEL", Color("ffdaa4")],
}

static func profiles() -> Dictionary:
	var merged: Dictionary = {}
	for path in [
		"res://scripts/region_exclusive_surface.gd", "res://scripts/region_exclusive_outer.gd",
		"res://scripts/region_exclusive_wave03_surface.gd", "res://scripts/region_exclusive_wave03_outer.gd",
		"res://scripts/region_exclusive_wave04_surface.gd", "res://scripts/region_exclusive_wave04_outer.gd",
	]:
		if ResourceLoader.exists(path, "GDScript"):
			var source: GDScript = load(path)
			merged.merge(source.get_script_constant_map().get("PROFILES", {}))
	return merged

static func mark_distance(reach: float, half_width: float, target_distance: float) -> float:
	return clampf(target_distance, 0.0, maxf(0.0, reach - half_width))

static func polygons(pattern: String, reach: float, half_width: float, target_distance: float = 0.0) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	match pattern:
		"spokes":
			for i in 3:
				var points := PackedVector2Array([Vector2.ZERO])
				for j in 13:
					var angle := TAU * float(i) / 3.0 + lerpf(-half_width, half_width, float(j) / 12.0)
					points.append(Vector2(sin(angle), cos(angle)) * reach)
				result.append(points)
		"wake":
			result.append(PackedVector2Array([Vector2(-.31, .20), Vector2(.31, .20), Vector2(half_width, reach), Vector2(-half_width, reach)]))
		"jet":
			result.append(PackedVector2Array([Vector2(-half_width * .66, .20), Vector2(half_width * .66, .20), Vector2(half_width, reach), Vector2(-half_width, reach)]))
		"rake":
			result.append(PackedVector2Array([Vector2(-half_width, .18), Vector2(half_width, .18), Vector2(half_width, reach), Vector2(-half_width, reach)]))
		"burrow", "globe":
			var points := PackedVector2Array()
			var center := Vector2(0.0, mark_distance(reach, half_width, target_distance))
			for i in 20:
				var angle := TAU * float(i) / 20.0
				points.append(center + Vector2(sin(angle), cos(angle)) * half_width)
			result.append(points)
		"dash":
			result.append(_strip(-half_width, half_width, .18, reach))
		"beats":
			result.append(_strip(-half_width * .4, half_width * 1.6, .23, reach))
		"root_fork":
			result.append(_strip(-half_width, half_width, .25, reach))
			result.append(_strip(half_width + .85, 3.0 * half_width + .85, .55, reach))
		"broken_ring":
			var edge_inner := maxf(.75, reach * .28)
			for sector in 2:
				var points := PackedVector2Array()
				var lo := float(sector) * PI + half_width
				var hi := (1.0 + float(sector)) * PI - half_width
				for i in 21:
					var a := lerpf(lo, hi, float(i) / 20.0)
					points.append(Vector2(sin(a), cos(a)) * reach)
				for i in range(20, -1, -1):
					var a := lerpf(lo, hi, float(i) / 20.0)
					points.append(Vector2(sin(a), cos(a)) * edge_inner)
				result.append(points)
		"scatter":
			for point in stone_centers(reach, half_width, target_distance):
				result.append(PackedVector2Array([point + Vector2(0,-half_width), point + Vector2(half_width,0), point + Vector2(0,half_width), point + Vector2(-half_width,0)]))
		"storm_stripes":
			result.append(_strip(-half_width, half_width, .24, reach))
		"ripples":
			var mark := mark_distance(reach, half_width, target_distance)
			result.append(_circle(Vector2(0,mark), half_width))
			result.append(_circle(Vector2(half_width*2.15, maxf(.32, mark-.5)), half_width*.81))
		"hedge_fan":
			for angle: float in [-2.08, 0.0, 2.08]:
				var twig := PackedVector2Array([Vector2.ZERO])
				for i in 13:
					var a := angle + lerpf(-half_width, half_width, float(i)/12.0)
					twig.append(Vector2(sin(a), cos(a)) * reach)
				result.append(twig)
		"vein_tracks":
			var mark := mark_distance(reach, .36, target_distance)
			result.append(_strip(-half_width, half_width, maxf(.18,mark-.68), minf(reach,mark+.42)))
		"dust_funnel":
			result.append(PackedVector2Array([Vector2(-half_width*.24,.20), Vector2(half_width*.24,.20), Vector2(half_width*1.38,reach), Vector2(-half_width*1.38,reach)]))
	return result

static func stone_centers(reach: float, half_width: float, target_distance: float) -> PackedVector2Array:
	var mark := mark_distance(reach, half_width, target_distance)
	var stride := half_width * 2.4 + .30
	return PackedVector2Array([Vector2(-stride,mark-.37), Vector2(0,mark), Vector2(stride,mark-.37)])

static func quiet_stripe(reach: float, half_width: float, sign_side: float) -> PackedVector2Array:
	var near := half_width + .18
	var far := half_width * 2.65 + .18
	return _strip(minf(near*sign_side,far*sign_side), maxf(near*sign_side,far*sign_side), .24, reach)

static func _circle(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 20:
		var angle := TAU * float(i) / 20.0
		points.append(center + Vector2(sin(angle),cos(angle)) * radius)
	return points

static func _strip(left: float, right: float, start: float, finish: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, start), Vector2(right, start), Vector2(right, finish), Vector2(left, finish)])

static func hit(shapes: Array[PackedVector2Array], local: Vector2) -> bool:
	for area in shapes:
		if Geometry2D.is_point_in_polygon(local, area):
			return true
	return false
