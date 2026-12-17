extends RefCounted
## Quiet positional ambience on storybook props (chimes, crickets, creaking sails). Presentation only: no game events,
## skipped in headless/QA, a few voices per zone, each audible only close by.
const LOOPS := {
	"chime": "res://art/ambience/props_chime_loop.ogg",
	"cricket": "res://art/ambience/props_cricket_loop.ogg",
	"windmill": "res://art/ambience/props_windmill_loop.ogg"}
const LEVEL := {"chime": -17.0, "cricket": -20.0, "windmill": -19.0}
const MAX_VOICES := 8
static func quiet() -> bool:
	return DisplayServer.get_name() == "headless" or OS.get_environment("BELLROOT_QA_SAVE_ROOT") != ""
static func attach(node: Node3D, kind: String, count: int) -> bool:
	if count >= MAX_VOICES or quiet() or not LOOPS.has(kind) or not ResourceLoader.exists(LOOPS[kind]):
		return false
	var stream := load(LOOPS[kind]) as AudioStreamOggVorbis
	if stream == null:
		return false
	stream = stream.duplicate()
	stream.loop = true
	var p := AudioStreamPlayer3D.new()
	p.name = "PropSound_" + kind
	p.stream = stream
	p.bus = "Ambience"
	p.volume_db = LEVEL[kind]
	p.unit_size = 3.0
	p.max_distance = 11.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.pitch_scale = randf_range(0.93, 1.07)
	p.position = Vector3(0, 1.4, 0)
	p.autoplay = true
	node.add_child(p)
	return true
