extends RefCounted
## Shape and composition, not extra health. Every pattern uses the existing
## arena, foe roster, floor count, level band and upgrade/reward rules.

const ROUTES := {
	"frostbell":["lanes","pincer"],
	"silvercistern":["runes","lanes"],
	"amberreliquary":["vanguard","pincer","runes"],
	"severedroot":["runes","pincer","lanes"],
	"siltvault":["runes","lanes"],
	"belfry": ["vanguard", "lanes", "pincer", "runes"],
	"sunken": ["runes", "pincer"],
	"vault": ["vanguard", "pincer", "lanes"],
	"caverns": ["lanes", "runes", "pincer"],
	"forge": ["vanguard", "lanes", "pincer", "runes"],
	"undercroft": ["pincer", "lanes", "runes"],
	"deep": ["pincer", "vanguard", "runes", "lanes", "pincer"],
}
const NAMES := {"vanguard": "Vanguard", "pincer": "Pincer", "lanes": "Chime Lanes", "runes": "Rune Wake"}
const TIPS := {
	"vanguard": "Pull the front line or circle around.",
	"pincer": "Threats on both sides. Pick one flank.",
	"lanes": "Step sideways out of the striped lane.",
	"runes": "Keep moving once a rune locks on.",
}
const POSITIONS := {
	"vanguard": [Vector2(-1.4, -0.2), Vector2(1.4, -0.2), Vector2(-2.5, -3.5), Vector2(2.5, -3.5), Vector2(0, -5.35), Vector2(-5.0, -2.8), Vector2(5.0, -2.8)],
	"pincer": [Vector2(-4.9, 0.4), Vector2(4.9, 0.4), Vector2(-5.6, -2.6), Vector2(5.6, -2.6), Vector2(0, -4.7), Vector2(-3.1, -4.65), Vector2(3.1, -4.65)],
	"lanes": [Vector2(-4.5, -0.4), Vector2(0, -2.1), Vector2(4.5, -0.4), Vector2(-4.5, -3.7), Vector2(4.5, -3.7), Vector2(-1.85, -5.0), Vector2(1.85, -5.0)],
	"runes": [Vector2(0, -1.5), Vector2(-4.2, -1.0), Vector2(4.2, -1.0), Vector2(-2.3, -3.7), Vector2(2.3, -3.7), Vector2(-5.2, -4.9), Vector2(5.2, -4.9)],
}
const ORDERS := {
	"vanguard": ["golem", "beetle", "wisp", "imp", "bat"],
	"pincer": ["bat", "beetle", "imp", "wisp", "golem"],
	"lanes": ["beetle", "wisp", "imp", "golem", "bat"],
	"runes": ["wisp", "imp", "golem", "bat", "beetle"],
}
const LANE_WIDTH := 3.6
const LANE_LENGTH := 14.5
const RUNE_RADIUS := 2.15
const WARNING_SECONDS := 2.3
const FIRST_DELAY := 5.0
const REPEAT_DELAY := 6.2
const FLASH_SECONDS := 0.27

static func make_plan(dungeon_id: String, floor_no: int, roster: Array, count: int, modifier := "") -> Dictionary:
	var route: Array = ROUTES.get(dungeon_id, ROUTES.belfry)
	var step := maxi(0, floor_no - 1)
	var profile: String = modifier if POSITIONS.has(modifier) else route[step % route.size()]
	var ordered: Array = ORDERS[profile].filter(func(kind): return kind in roster)
	for kind in roster:
		if kind not in ordered:
			ordered.append(kind)
	var foes: Array = []
	var spots: Array = POSITIONS[profile]
	for i in clampi(count, 0, spots.size()):
		var pick: String = ordered[i % ordered.size()] if not ordered.is_empty() else "imp"
		# Match speeds on opposite flanks, and use a slow front screen.
		if profile == "pincer" and i < 4 and not ordered.is_empty():
			pick = ordered[(i / 2) % ordered.size()]
		elif profile == "vanguard" and i < 2 and not ordered.is_empty():
			pick = ordered[0]
		if floor_no > 2 and i == 0:
			pick = ["snarl", "shrill", "knell"][(step + route.size()) % 3]
		foes.append({"kind": pick, "spot": spots[i]})
	return {"profile": profile, "name": NAMES[profile], "tip": TIPS[profile],
		"hazard": profile if profile in ["lanes", "runes"] else "", "foes": foes}

## Snapshot the player's location at warning time. A warning never follows them.
static func mark(hazard: String, arena: Vector3, at: Vector3) -> Vector3:
	var local := at - arena
	if hazard == "lanes":
		return arena + Vector3(clampf(roundf(local.x / 4.0) * 4.0, -4.0, 4.0), 0, 0)
	return arena + Vector3(clampf(local.x, -6.75, 6.75), 0, clampf(local.z, -4.75, 4.75))

static func contains(hazard: String, origin: Vector3, at: Vector3) -> bool:
	var xz := Vector2(at.x - origin.x, at.z - origin.z)
	match hazard:
		"lanes":
			return absf(xz.x) <= LANE_WIDTH * 0.5 and absf(xz.y) <= LANE_LENGTH * 0.5
		"runes":
			return xz.length_squared() <= RUNE_RADIUS * RUNE_RADIUS
	return false

## Light, flat mesh glyphs rather than particle effects: also visible in Lite.
static func visual(hazard: String) -> Node3D:
	var root := Node3D.new()
	root.name = "DungeonWarning"
	if hazard == "lanes":
		_slab(root, Vector3(0, 0.065, 0), Vector2(LANE_WIDTH, LANE_LENGTH), 0.22)
		for x: float in [-LANE_WIDTH * 0.5 + 0.08, LANE_WIDTH * 0.5 - 0.08]:
			_slab(root, Vector3(x, 0.070, 0), Vector2(0.15, LANE_LENGTH), 0.92)
		for z: float in [-6.35, -5.0, -3.65, -2.3, -0.95, 0.4, 1.75, 3.1, 4.45, 5.8]:
			_slab(root, Vector3(0, 0.073, z), Vector2(LANE_WIDTH - 0.37, 0.13), 0.61, 0.24)
	elif hazard == "runes":
		var disc := CylinderMesh.new()
		disc.top_radius = RUNE_RADIUS
		disc.bottom_radius = RUNE_RADIUS
		disc.height = 0.012
		disc.radial_segments = 32
		_mesh(root, disc, Vector3.UP * 0.060, 0.24)
		var ring := TorusMesh.new()
		ring.inner_radius = RUNE_RADIUS - 0.14
		ring.outer_radius = RUNE_RADIUS
		ring.rings = 32
		ring.ring_segments = 8
		var edge := _mesh(root, ring, Vector3.UP * 0.077, 0.93)
		edge.scale.y = 0.13
		_slab(root, Vector3.UP * 0.075, Vector2(0.75, 0.11), 0.78, PI * 0.25)
		_slab(root, Vector3.UP * 0.075, Vector2(0.75, 0.11), 0.78, -PI * 0.25)
	return root

static func _slab(root: Node3D, pos: Vector3, measure: Vector2, opacity: float, yaw := 0.0) -> void:
	var plane := PlaneMesh.new()
	plane.size = measure
	_mesh(root, plane, pos, opacity).rotation.y = yaw

static func _mesh(root: Node3D, mesh: Mesh, pos: Vector3, opacity: float) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.75, 0.20, opacity)
	instance.material_override = mat
	root.add_child(instance)
	return instance

static func flash(root: Node3D) -> void:
	for child in root.get_children():
		var mat: StandardMaterial3D = child.material_override
		mat.albedo_color = Color(1.0, 0.33, 0.24, mat.albedo_color.a)
