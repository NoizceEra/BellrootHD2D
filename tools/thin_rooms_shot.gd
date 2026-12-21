extends SceneTree
## QA shot: thin-room enrichment batches 1-14 (73 rooms, batch 14 second pass on six) with
## enrichment props (plus each room's existing bespoke prop).
## Run: godot --path . --script res://tools/thin_rooms_shot.gd -- <out.png>
const Props := preload("res://scripts/thin_room_interior_props.gd")
const Scenery := preload("res://scripts/scenery.gd")
const EXISTING := {
	"smithy": ["chimecross_interiors", "kettle_stove", 0.2, -3.85, 0.0, 1.0],
	"bramble_rootway": ["sunleaf_satellites", "bramble_seedroot_arch", -2.8, -3.7, 0.0, 1.0],
	"sky_rootway": ["sunleaf_satellites", "sky_root_gallery_rail", 2.8, -3.75, 0.0, 1.0],
	"fen_rootway": ["sunleaf_satellites", "fen_tide_cellar_shelf", 0.0, -3.75, 0.0, 1.0],
	"lebellia_observatory": ["lebellia_archive", "map_tube_rack", 0.0, -3.6, 0.0, 0.9],
	"lebellia_posthouse": ["lebellia_post", "senderless_letter_rack", 0.0, -3.4, 0.0, 0.8],
	"perch": ["cloudgrove_interiors", "perch_inn_counter", 5.2, -0.6, -PI / 2.0, 1.0],
	"kitefen": ["cloudgrove_interiors", "kitefen_kite_workbench", -5.0, 0.8, PI / 2.0, 1.0],
	"zephyr": ["cloudgrove_interiors", "zephyr_lens_telescope", 4.4, 2.3, -0.4, 1.0],
	"store": ["chimecross_interiors", "inn_counter_shelves", -1.9, -3.85, 0.0, 1.0],
	"brewery": ["chimecross_interiors", "hanging_herb_rack", 1.8, -3.95, 0.0, 1.0],
	"mill": ["chimecross_interiors", "inn_bed_quilt", 4.4, -0.2, -PI / 2.0, 1.0],
	"netmender": ["cloudgrove_interiors_b2", "netmender_net_frame", 2.6, -3.85, 0.0, 1.0],
	"reedwatch_house": ["sunleaf_satellites", "reedwatch_water_bells", -3.2, -3.8, 0.0, 1.0],
	"amber_seedbank": ["sunleaf_satellites", "amber_seed_sorting", -3.1, -3.8, 0.0, 1.0],
	"throne": ["cloudgrove_interiors", "skyhall_windscript_dais", 0.0, -3.2, 0.0, 0.8],
	"dewdrift": ["cloudgrove_interiors", "dewdrift_nursery_tray", 0.0, -3.6, 0.0, 1.0],
	"cloudbell": ["cloudgrove_interiors", "cloudbell_bell_frame", 5.0, 1.2, -PI / 2.0, 1.0],
	"driftglass": ["cloudgrove_interiors", "driftglass_route_shelf", 0.0, -3.6, 0.0, 1.0],
	"moonweave_reading": ["cloudgrove_interiors", "moonweave_reading_nook", 0.0, -3.2, 0.0, 1.0],
	"silverwind_herbarium": ["cloudgrove_interiors", "silverwind_herbarium_baskets", 0.0, -3.5, 0.0, 1.0],
	"lodge_marsh": ["lodge_interiors", "marsh_plank_rack", -5.15, 0.9, PI / 2.0, 1.0],
	"lodge_amber": ["lodge_interiors", "amber_chime_rack", -5.15, 1.35, PI / 2.0, 1.0],
	"lodge_glass": ["lodge_interiors", "glass_brewing_stand", -5.15, 0.25, PI / 2.0, 1.0],
	"lodge_ember": ["lodge_interiors", "ember_tonic_crates", -5.1, 0.9, PI / 2.0, 1.0],
	"lodge_star": ["lodge_interiors", "star_chart_desk", -5.05, 1.3, PI / 2.0, 1.0],
	"lodge_root": ["lodge_interiors", "root_shard_lamp_bench", -5.05, 0.4, PI / 2.0, 1.0],
	"bramble_cabin": ["hinterland_interiors", "bramble_seed_tally_board", -5.15, 0.9, PI / 2.0, 1.0],
	"clover_pavilion": ["hinterland_interiors", "clover_seed_sorting_table", -2.8, -3.65, 0.0, 1.0],
	"oldroot_shrine": ["hinterland_interiors", "oldroot_calendar_ring", -2.7, -3.65, 0.0, 1.0],
	"moonreed_hut": ["hinterland_interiors", "moonreed_loom_frame", -5.15, 0.3, PI / 2.0, 1.0],
	"shellsong_vault": ["hinterland_interiors", "shellsong_tablet_shelf", -2.7, -3.6, 0.0, 1.0],
	"tideglass_lodge": ["hinterland_interiors", "tideglass_host_tea_shelf", -5.15, 0.9, PI / 2.0, 1.0],
	"lebellia_court": ["lebellia_civic_interiors_b2", "court_petition_lectern", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_exchangehall": ["lebellia_civic_interiors_b2", "exchange_saffron_scales", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_foundry": ["lebellia_civic_interiors_b2", "foundry_bell_mould_rack", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_conservatory": ["lebellia_civic_interiors_b2", "conservatory_seed_tray_tower", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_embassyhall": ["lebellia_civic_interiors_b2", "embassy_banner_loom", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_freighthall": ["lebellia_civic_interiors_b2", "freight_seal_stamp_table", -5.1, 3.15, PI / 2.0, 0.9],
	"lebellia_hearth": ["lebellia_civic_interiors_b4", "hearth_teacup_shelf", 1.6, -3.85, 0.0, 0.85],
	"lebellia_guildhall": ["lebellia_civic_interiors_b4", "guild_expedition_shelf", -2.4, -3.85, 0.0, 0.85],
	"lebellia_archive": ["lebellia_civic_interiors_b4", "archive_scroll_cradle", -1.5, -3.85, 0.0, 0.85],
	"guild": ["cloudgrove_interiors_b2", "guild_banner_stand", 0.0, -3.8, 0.0, 1.0],
	"bellkeeper_cottage": ["chimecross_interiors", "picture_book_stand", -4.6, 3.4, 0.0, 1.0],
	"sunleaf_tailor": ["sunleaf_satellites", "sunleaf_pattern_wall", 0.0, -3.95, 0.0, 1.0],
	"reeve": ["cloudgrove_interiors_b2", "reeve_skyway_toll_desk", 0.0, -0.2, 0.0, 1.0],
	"seedroot_burrow": ["hinterland_interiors", "clover_petal_planters", 0.0, -3.0, 0.0, 0.8],
	"starweft_crypt": ["hinterland_interiors_b2", "starweft_skydew_still", 0.0, -3.0, 0.0, 0.8],
	"shellsong_grotto": ["hinterland_interiors_b3", "shellsong_thimblecrab_shell_perch", 0.0, -3.0, 0.0, 0.8],
	"bramble_archive": ["hinterland_interiors", "oldroot_calendar_ring", 0.0, -3.0, 0.0, 0.75],
	"wickbun_nest": ["chorling_habitats", "chorling_travel_cushion", 0.0, -3.0, 0.0, 0.8],
	"starweft_orrery": ["hinterland_interiors_b2", "starweft_star_chart_desk", 0.0, -3.0, 0.0, 0.8],
	"starpip_nest": ["chorling_habitats", "puffernote_wind_perch", 0.0, -3.0, 0.0, 0.8],
	"shellsong_cistern": ["hinterland_interiors", "shellsong_listening_shells", 0.0, -3.0, 0.0, 0.8],
	"inknewt_nest": ["chorling_habitats", "lilychime_lily_pad_ring", 0.0, -3.0, 0.0, 0.7],
	"cloudgrove_academy": ["cloudgrove_academy_interiors_b4", "academy_first_flight_slate", 0.0, -3.2, 0.0, 0.85],
	"cloudgrove_laboratory": ["cloudgrove_academy_interiors_b4", "lab_lens_grinding_bench", 0.0, -3.2, 0.0, 0.85],
	"cloudgrove_scriptorium": ["cloudgrove_academy_interiors_b4", "script_perch_copyist_desk", 0.0, -3.2, 0.0, 0.85],
	"cloudgrove_lapis_hearth": ["chimecross_interiors", "kettle_stove", 4.0, -2.8, 0.0, 1.0],
	"cloudgrove_sage_house": ["cloudgrove_interiors", "kitefen_kite_workbench", 4.0, -2.8, 0.0, 0.9],
	"cloudgrove_forgotten_citadel": ["cloudgrove_story", "rope_bridge_anchor", 3.8, -3.0, 0.0, 0.8],
	"cloudgrove_windwright_exchange": ["cloudgrove_interiors_b2", "reeve_skyway_toll_desk", 0.0, -2.8, 0.0, 0.9],
	"cloudgrove_wind_festival": ["cloudgrove_wave2", "wind_chime_cluster", -4.0, -2.8, 0.0, 1.15],
	"cloudgrove_celestial_harbor": ["cloudgrove_wave2", "rope_crate_stack", -4.0, -2.8, 0.0, 1.0],
	"cloudgrove_aerie_commons": ["cloudgrove_interiors_b2", "guild_meeting_perch_ring", 0.0, -2.8, 0.0, 0.7],
	"cloudgrove_hanging_gardens": ["cloudgrove_wave2", "hanging_planter", -4.0, -2.8, 0.0, 1.15],
	"cloudgrove_skyroot_archive": ["hinterland_interiors_b2", "nimbus_upside_down_map_board", 0.0, -2.8, 0.0, 0.9],
	"cloudgrove_convocation": ["cloudgrove_academy_interiors_b4", "academy_first_flight_slate", 0.0, -2.7, 0.0, 0.85],
	"cloudgrove_forbidden_library": ["cloudgrove_interiors_b3", "moonweave_blue_ink_desk", 0.0, -3.0, 0.0, 0.9],
	"cloudgrove_proving": ["hinterland_interiors_b2", "starweft_star_chart_desk", -3.0, -3.2, 0.0, 0.9],
	"cloudgrove_eternal_palace": ["cloudgrove_academy_interiors_b4", "lab_star_lens_cradle", 0.0, -3.2, 0.0, 0.85],
	"cloudgrove_royal_aerie": ["cloudgrove_story", "owl_perch_cluster", 0.0, -3.2, 0.0, 0.8],
	"cloudgrove_grandmaster": ["cloudgrove_academy_interiors_b4", "academy_first_flight_slate", 0.0, -3.2, 0.0, 0.85],
}

func _place(world: Node3D, c: Vector3, kit: String, kind: String,
		x: float, z: float, yaw: float, s: float) -> void:
	var scene := load("res://art/models/%s/%s.glb" % [kit, kind]) as PackedScene
	if scene == null:
		return
	var node := scene.instantiate() as Node3D
	node.position = c + Vector3(x, 0, z)
	node.rotation.y = yaw
	node.scale = Vector3.ONE * s
	world.add_child(node)
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = Scenery.vertex_material(false)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1b2438")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("cfd9e8")
	e.ambient_light_energy = 0.9
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	var rooms := Props.PLAN.keys()
	for i in rooms.size():
		var id: String = rooms[i]
		var c := Vector3((i % 5) * 13.5 - 27.0, 0, (i / 5) * 10.5 - 10.5)
		var floor_mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(12, 0.2, 9)
		floor_mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("8d7a5c") if i % 2 == 0 else Color("6f7d8a")
		floor_mi.material_override = mat
		floor_mi.position = c + Vector3(0, -0.1, 0)
		world.add_child(floor_mi)
		var wall := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(12, 2.8, 0.4)
		wall.mesh = wm
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color("c3cbd8")
		wall.material_override = wmat
		wall.position = c + Vector3(0, 1.4, -4.7)
		world.add_child(wall)
		var label := Label3D.new()
		label.text = id
		label.font_size = 64
		label.pixel_size = 0.01
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe9a8")
		label.position = c + Vector3(0, 3.4, -4.5)
		world.add_child(label)
		var old: Array = EXISTING[id]
		_place(world, c, old[0], old[1], old[2], old[3], old[4], old[5])
		for row in Props.PLAN[id]:
			_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
		if Props.PLAN2.has(id):
			for row in Props.PLAN2[id]:
				_place(world, c, row[0], row[1], row[2], row[3], row[4], row[5])
	var cam := Camera3D.new()
	cam.position = Vector3(0, 205, 195)
	cam.look_at_from_position(cam.position, Vector3(0, 0, 63), Vector3.UP)
	cam.fov = 42
	world.add_child(cam)
	cam.current = true
	for n in 8:
		await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/thin_rooms.png"
	root.get_texture().get_image().save_png(out)
	print("thin rooms shot: ", out)
	quit(0)
