extends SceneTree
## Storm Crown batch 9 kit placement: all 12 props placed exactly
## once as cozy storm-weather dressing east of the cross road,
## footprints (manifest size, scale) clear of the long roads
## (z~+-36), the cross road (x~80-82.5), Cog's stall, the
## observatories, the Stormglass Stand, the stormwarden and each
## other. Colliders on landmarks only (docs/STORMCROWN_BATCH9.md).
## Run: godot --headless --path . --script res://tools/stormcrown_batch9_placement_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")

const COLLIDER_KINDS := ["lantern_reply_mirror_post",
	"moss_bell_reply_chime_ladder", "ring_of_ears_answer_token_wreath_post"]
const ARCH_KINDS := []
## Authored points that must stay clear: [point, keep-out radius].
const KEEP_CLEAR := [
	[Vector2(83.2, 7.0), 3.0], # Cog the Storm Tinker
	[Vector2(85.4, 6.4), 2.6], # Cog's stall
	[Vector2(93.3, 5.5), 2.6], # Silverwind gardener
	[Vector2(103.8, 5.5), 2.6], # visiting archivist
	[Vector2(104, 17), 5.0], # south observatory
	[Vector2(102, -39), 5.0], # north observatory
	[Vector2(92, 18), 3.4], # Stormglass Stand (heritage)
	[Vector2(101, 33), 4.5], # stormwarden
	[Vector2(93, -18), 3.0], # north sluice
	[Vector2(92, -20), 3.0], # Thundersnoot spot
	[Vector2(88, -18), 3.0], # wind vane post
	[Vector2(86, -8), 3.0], # cog marker
	[Vector2(98, -26), 3.0], # observatory dish
	[Vector2(104, -24), 3.0], # sky anchor rock
	[Vector2(93, 12), 2.8], # rain chain barrel
	[Vector2(89, 28), 3.0], # storm bell post (south)
	[Vector2(108, 8), 3.0], # east waystone/spawn point
	[Vector2(100, 2), 3.0], # creature spawn point
	[Vector2(96, -45), 3.4], # Thunder Toll shrine
	[Vector2(85, -44), 3.2], # lightning rod cluster
	[Vector2(107, -45), 3.2], # storm bell post (north)
	[Vector2(90, -4), 3.0], # storm rod
	[Vector2(103, -6), 3.0], # storm rod
	[Vector2(92, 44), 3.0], # storm rod (south)
	[Vector2(91.0, -13.0), 2.4], # wind_sock_mast (batch2)
	[Vector2(95.0, -10.0), 2.4], # rain_chime_post (batch2)
	[Vector2(99.0, -13.0), 2.4], # rain_gauge_garden (batch2)
	[Vector2(94.0, 0.0), 2.4], # kite_mending_bench (batch2)
	[Vector2(99.0, -4.0), 2.4], # thunder_drum_stand (batch2)
	[Vector2(90.0, 7.0), 2.4], # storm_shutter_lean_to (batch2)
	[Vector2(90.0, 11.0), 2.4], # umbrella_stand_cluster (batch2)
	[Vector2(95.0, 9.0), 2.4], # boot_and_cloak_drying_rack (batch2)
	[Vector2(88.0, 21.0), 2.4], # storm_lantern_tripod (batch2)
	[Vector2(97.0, 21.0), 2.4], # puddle_stepping_stones (batch2)
	[Vector2(106.0, 24.0), 2.4], # cloud_watching_perch (batch2)
	[Vector2(107.0, -14.0), 2.4], # dawn_after_storm_marker (batch2)
	[Vector2(88.0, -29.0), 2.4], # storm_jar_shelf (batch3)
	[Vector2(92.0, -29.0), 2.4], # barometer_kiosk (batch3)
	[Vector2(96.0, -30.0), 2.4], # anemometer_cup_post (batch3)
	[Vector2(103.0, -30.0), 2.4], # puddle_mirror_basin (batch3)
	[Vector2(90.0, -3.0), 2.4], # kite_spool_bench (batch3)
	[Vector2(88.0, 2.0), 2.4], # boot_wash_trough (batch3)
	[Vector2(99.0, 7.0), 2.4], # thunder_tea_cart (batch3)
	[Vector2(106.0, -2.0), 2.4], # storm_flag_gate (batch3)
	[Vector2(106.0, 12.0), 2.4], # wind_ribbon_fence (batch3)
	[Vector2(97.0, 15.0), 2.4], # cloud_wool_cart (batch3)
	[Vector2(100.0, 22.0), 2.4], # hailstone_sorting_table (batch3)
	[Vector2(101.0, 27.0), 2.4], # chorling_rain_perch (batch3)
	[Vector2(96.0, -20.0), 2.4], # rainbow_prism_arch (batch4)
	[Vector2(102.0, -18.0), 2.4], # storm_owl_whisper_roost (batch4)
	[Vector2(87.0, -24.0), 2.4], # salamander_warm_stone_nook (batch4)
	[Vector2(85.0, -31.5), 2.4], # frog_whisper_stones (batch4)
	[Vector2(92.0, 32.0), 2.4], # storm_story_circle_stools (batch4)
	[Vector2(96.0, 31.5), 2.4], # canvas_sail_shade (batch4)
	[Vector2(88.0, 33.0), 2.4], # rain_barrel_planter_row (batch4)
	[Vector2(106.0, 32.0), 2.4], # bell_rope_drying_frame (batch4)
	[Vector2(89.0, 41.0), 2.4], # cloud_seed_nursery_beds (batch4)
	[Vector2(96.0, 43.0), 2.4], # kite_tail_repair_table (batch4)
	[Vector2(100.5, 41.0), 2.4], # chorling_storm_swing (batch4)
	[Vector2(106.0, 41.0), 2.4], # lantern_lookout_steps (batch4)
	[Vector2(90.0, -47.0), 2.4], # storm_chapter_lantern (batch5)
	[Vector2(101.0, -46.0), 2.4], # wind_harp_frame (batch5)
	[Vector2(88.0, -41.5), 2.4], # fox_whisper_den_nook (batch5)
	[Vector2(93.0, -24.0), 2.4], # chalk_hand_storm_wall (batch5)
	[Vector2(86.0, -15.5), 2.4], # moss_bell_storm_shelf (batch5)
	[Vector2(107.0, -8.0), 2.4], # ring_of_ears_storm_post (batch5)
	[Vector2(101.0, 12.5), 2.4], # rat_post_storm_box (batch5)
	[Vector2(86.0, 17.0), 2.4], # turtle_rain_shelter (batch5)
	[Vector2(85.0, 27.0), 2.4], # chorling_storm_ring_perch (batch5)
	[Vector2(107.0, 27.5), 2.4], # thunder_soup_tripod (batch5)
	[Vector2(92.0, 47.5), 2.4], # puddle_boat_dock (batch5)
	[Vector2(101.0, 47.0), 2.4], # pinwheel_storm_garden (batch5)
	[Vector2(94.0, -41.0), 2.4], # lightning_rod_garden_post (batch6)
	[Vector2(99.0, -41.0), 2.4], # storm_bell_rope_pulley (batch6)
	[Vector2(108.0, -40.0), 2.4], # thunder_toll_bowl_stand (batch6)
	[Vector2(84.8, -39.0), 2.4], # fox_whisper_signpost (batch6)
	[Vector2(85.6, -20.5), 2.4], # chalk_hand_storm_cairn (batch6)
	[Vector2(107.0, -20.0), 2.4], # moss_bell_wind_frame (batch6)
	[Vector2(86.0, -1.5), 2.4], # rat_whisper_tunnel_door (batch6)
	[Vector2(86.0, 12.5), 2.4], # cog_tool_cart (batch6)
	[Vector2(108.0, 3.0), 2.4], # ring_of_ears_notice_ring (batch6)
	[Vector2(93.0, 25.5), 2.4], # turtle_whisper_pond_stones (batch6)
	[Vector2(85.0, 46.5), 2.4], # chorling_open_song_ring (batch6)
	[Vector2(107.0, 46.5), 2.4], # dawn_lantern_gateposts (batch6)
	[Vector2(86.0, -47.5), 2.4], # frog_dawn_chorus_log (batch7)
	[Vector2(104.0, -43.0), 2.4], # owl_dawn_roost_ladder (batch7)
	[Vector2(84.9, -27.5), 2.4], # salamander_sunbasking_slab (batch7)
	[Vector2(99.5, -22.5), 2.4], # fox_dawn_letter_cache (batch7)
	[Vector2(108.0, -26.0), 2.4], # rat_dawn_post_sack_bench (batch7)
	[Vector2(84.9, -12.0), 2.4], # turtle_dawn_herb_spiral (batch7)
	[Vector2(103.5, -4.5), 2.4], # moss_bell_dawn_shrine_steps (batch7)
	[Vector2(102.5, 9.0), 2.4], # chalk_hand_dawn_milestone (batch7)
	[Vector2(89.5, 15.5), 2.4], # ring_of_ears_dawn_well (batch7)
	[Vector2(108.0, 20.5), 2.4], # chorling_dawn_sun_ring (batch7)
	[Vector2(85.3, 23.5), 2.4], # dawn_chapter_lantern_arch (batch7)
	[Vector2(104.0, 44.5), 2.4], # storm_dawn_bell_cradle (batch7)
	[Vector2(94.0, -48.5), 2.4], # answering_lantern_beacon (batch9)
	[Vector2(104.4, -48.5), 2.4], # chorling_answering_lantern_perch (batch9)
	[Vector2(107.6, -31.0), 2.4], # moss_bell_answering_chime_stand (batch9)
	[Vector2(97.6, -16.5), 2.4], # owl_dawn_letter_desk (batch9)
	[Vector2(103.2, -11.0), 2.4], # ring_of_ears_listening_bench (batch9)
	[Vector2(90.8, -8.5), 2.4], # frog_lantern_raft (batch9)
	[Vector2(99.2, -8.5), 2.4], # rat_morning_bakery_cart (batch9)
	[Vector2(94.4, -5.5), 2.4], # turtle_answering_lantern_cart (batch9)
	[Vector2(104.0, 1.5), 2.4], # fox_sunrise_scarf_line (batch9)
	[Vector2(92.0, 22.0), 2.4], # salamander_warm_brick_kiln (batch9)
	[Vector2(96.8, 27.0), 2.4], # chalk_hand_waystone_pair (batch9)
	[Vector2(96.4, 48.0), 2.4], # sunrise_sundial_lantern (batch9)
]

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STORMCROWN_BATCH9_PLACEMENT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(
		"res://art/models/stormcrown_batch9/MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var sizes := {}
	for p in JSON.parse_string(f.get_as_text()).get("props", []):
		sizes[p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(sizes.size() == 12, "manifest has 12 props")
	var placed := {}
	var spots: Array[Vector2] = []
	for row in Scenery.STORMCROWN_BATCH9_PLAN:
		_check_row(row, sizes, placed, spots)
	check(placed.size() == 12, "all 12 props placed (%d)" % placed.size())
	for kind in sizes:
		check(placed.has(kind), kind + " placed")
	_finish()

func _finish() -> void:
	print("stormcrown batch9 placement smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(row: Array, sizes: Dictionary, placed: Dictionary,
		spots: Array[Vector2]) -> void:
	var kind: String = row[0]
	check(sizes.has(kind), kind + " in manifest")
	check(not placed.has(kind), kind + " placed once")
	placed[kind] = true
	var scene := load("res://art/models/stormcrown_batch9/%s.glb" % kind) \
		as PackedScene
	check(scene != null, kind + " GLB loads")
	var at := Vector2(row[1], row[2])
	var half: Vector2 = sizes.get(kind, Vector2.ZERO) * row[3] / 2.0
	# Inside the Storm Crown area, east of the cross road.
	check(at.x - half.x >= 83.0, kind + " east of cross road")
	check(at.x + half.x <= 110.0, kind + " inside region east edge")
	# Long roads (z~+-36, bending south) stay walkable and visible.
	check(Biome.road_distance(at) > half.length() + 1.0,
		"%s clear of roads (%.2f)" % [kind, Biome.road_distance(at)])
	for keep in KEEP_CLEAR:
		var point: Vector2 = keep[0]
		var radius: float = keep[1]
		check(at.distance_to(point) > radius,
			"%s clear of %s" % [kind, str(point)])
	for other in spots:
		check(at.distance_to(other) >= 3.4,
			"%s spaced from %s" % [kind, str(other)])
	spots.append(at)
	check(row[3] >= 1.1 and row[3] <= 1.3, kind + " scale in guidance")
	check(absf(row[4]) <= 0.35, kind + " yaw near camera-facing")
	if kind in COLLIDER_KINDS:
		check(row[5] > 0.0, kind + " landmark collider")
	elif kind in ARCH_KINDS:
		check(row[5] < 0.0, kind + " arch feet colliders only")
	else:
		check(row[5] == 0.0, kind + " walk-through dressing")
