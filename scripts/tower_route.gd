extends RefCounted
## Shared yard geometry and stateless field-note routing. This changes guidance,
## not collision, combat, movement, quest eligibility or saved progress.
const WEST_X := 42.0
const EAST_X := 68.0
const NORTH_Z := -18.0
const SOUTH_Z := 18.0
const GATE_Z := 1.2
const GATE_MIN_Z := 0.2
const GATE_MAX_Z := 2.2
const WALL_THICKNESS := 0.8
const WEST_CLEAR_X := 40.0
const EAST_CLEAR_X := 69.5
const NORTH_CLEAR_Z := -19.5
const SOUTH_CLEAR_Z := 19.5
const GATE_ALIGN := 0.35

static func objective(at: Vector3, boss_at: Vector3) -> Array:
	var text := "Silence the drought"
	var inside := at.x > WEST_X and at.x < EAST_X and at.z > NORTH_Z and at.z < SOUTH_Z
	if inside or (at.x <= WEST_X and absf(at.z - GATE_Z) <= GATE_ALIGN):
		return ["The Bell Tower", text, boss_at]
	if at.x <= WEST_X:
		# Do not cut diagonally across the west corner while rounding the wall.
		if absf(at.z) >= 18.0 and at.x > WEST_CLEAR_X + 0.7:
			var corner_z := NORTH_CLEAR_Z if at.z < 0.0 else SOUTH_CLEAR_Z
			return ["The Bell Tower", "Follow the outer wall west", Vector3(WEST_CLEAR_X, 0, corner_z)]
		return ["The Bell Tower", "Enter at the western gate", Vector3(WEST_CLEAR_X, 0, GATE_Z)]
	# Stay on this side until beyond the horizontal wall. A shortest-side
	# decision is stateless: saves and reconnects need no extra route flags.
	var clear_z := NORTH_CLEAR_Z if at.z < 0.0 else SOUTH_CLEAR_Z
	if at.x >= EAST_X and absf(at.z) < 19.0:
		return ["The Bell Tower", "Follow the outer wall", Vector3(EAST_CLEAR_X, 0, clear_z)]
	return ["The Bell Tower", "Follow the outer wall west", Vector3(WEST_CLEAR_X, 0, clear_z)]
