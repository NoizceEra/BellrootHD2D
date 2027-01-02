extends SceneTree
## Tests the real extracted route helper with the exact engine and expanded wall
## rectangles. This is a geometry/logic fixture, not a playthrough or navmesh test.
const Route = preload("res://scripts/tower_route.gd")
const BOSS := Vector3(55, 0, 1)
const MARGIN := 0.28 # actual Unit capsule radius
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)
func walls(p: Vector3) -> bool:
	var half := Route.WALL_THICKNESS * 0.5 + MARGIN
	if absf(p.x - Route.EAST_X) < half and p.z > Route.NORTH_Z-MARGIN and p.z < Route.SOUTH_Z+MARGIN:
		return true
	if absf(p.x - Route.WEST_X) < half and ((p.z > Route.NORTH_Z-MARGIN and p.z < Route.GATE_MIN_Z+MARGIN) or (p.z > Route.GATE_MAX_Z-MARGIN and p.z < Route.SOUTH_Z+MARGIN)):
		return true
	if p.x > Route.WEST_X-half and p.x < Route.EAST_X+half and (absf(p.z-Route.NORTH_Z)<half or absf(p.z-Route.SOUTH_Z)<half):
		return true
	return false
func journey(start: Vector3) -> bool:
	var at := start
	for i in range(1800):
		if at.distance_to(BOSS) < 0.1:
			return true
		var obj := Route.objective(at, BOSS)
		if obj[0] != "The Bell Tower": return false
		var next: Vector3 = at.move_toward(obj[2], 0.08)
		if walls(next) or next.distance_to(at)<0.00001:
			return false
		at = next
	return false
func _initialize() -> void:
	check(Route.objective(Vector3(93,0,-19.148),BOSS)[2]==Vector3(40,0,-19.5), "observed Storm Crown north approach")
	check(Route.objective(Vector3(69,0,11),BOSS)[2]==Vector3(69.5,0,19.5), "observed east wall requires south corner")
	check(Route.objective(Vector3(55,0,25),BOSS)[2]==Vector3(40,0,19.5), "south wall follows west")
	check(Route.objective(Vector3(55,0,-25),BOSS)[2]==Vector3(40,0,-19.5), "north wall follows west")
	check(Route.objective(Vector3(38,0,5),BOSS)[2]==Vector3(40,0,1.2), "western gate alignment")
	check(Route.objective(Vector3(41,0,1.2),BOSS)[2]==BOSS, "aligned west gate crosses into arena")
	check(Route.objective(Vector3(43,0,1.2),BOSS)[2]==BOSS, "inside west threshold")
	check(Route.objective(Vector3(60,0,-12),BOSS)[2]==BOSS, "returning save inside")
	check(Route.objective(Vector3(41.8,0,19.5),BOSS)[2]==Vector3(40,0,19.5), "west corner does not cut wall")
	check(walls(Vector3(68,0,1)), "negative control east solid wall")
	check(not walls(Vector3(42,0,1.2)), "west opening clear")
	for x in range(30,96,2):
		for z in range(-36,37,2):
			var at:=Vector3(x,0,z)
			if not walls(at):check(journey(at), "grid approach %s" % at)
	for at in [Vector3(68.8,0,18.8),Vector3(68.8,0,-18.8),Vector3(41.8,0,19.5),Vector3(41.8,0,-19.5),Vector3(41.25,0,6),Vector3(41.25,0,-6),Vector3(92.914,0,-19.148)]:
		check(not walls(at) and journey(at), "edge/recovered save %s" % at)
	# Actual contact save is 0.000114m inside the nominal expanded AABB
	# owing to collision tolerance; its first outward step must be clear.
	check(journey(Vector3(68.6798858642578,0,11.0666809082031)), "actual east contact save")
	var direct := Vector3(69,0,11)
	var hit := false
	while direct.distance_to(BOSS) > 0.1:
		direct = direct.move_toward(BOSS,0.08)
		if walls(direct):
			hit = true
			break
	check(hit,"old direct marker intersects east wall")
	print("TOWER_ROUTE ", checks-failures, "/",checks," PASS, ",failures," failures")
	if failures==0: print("TOWER_ROUTE_PASS: all wall-routing fixture checks")
	quit(0 if failures==0 else 1)
