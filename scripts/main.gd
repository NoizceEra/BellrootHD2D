extends Node3D
## Builds Bellroot's first region in code: Chimecross and the lower Orchard Boughs.

const SpeciesLook := preload("res://scripts/species_look.gd")
const DungeonArt := preload("res://scripts/dungeon_art.gd")
const Hero := preload("res://scripts/hero.gd")
const Look := preload("res://scripts/look.gd")
const Unit := preload("res://scripts/unit.gd")
const Player := preload("res://scripts/player.gd")
const Game := preload("res://scripts/game.gd")
const Data := preload("res://scripts/data.gd")
const Weather := preload("res://scripts/weather.gd")
const Items := preload("res://scripts/items.gd")
const Scenery := preload("res://scripts/scenery.gd")
const Zones := preload("res://scripts/zones.gd")
const Interiors := preload("res://scripts/interiors.gd")
const Skills := preload("res://scripts/skills.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
const Lite := preload("res://scripts/lite.gd")
const Biome := preload("res://scripts/biome.gd")
const PixelFX := preload("res://scripts/pixelfx.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")
const LabelCull := preload("res://scripts/label_cull.gd")
const SpriteCull := preload("res://scripts/sprite_cull.gd")
const ShadowCull := preload("res://scripts/shadow_cull.gd")
const RegionVistas := preload("res://scripts/region_vistas.gd")
const Arrival := preload("res://scripts/town_arrival.gd")
const VisualGrade := preload("res://scripts/visual_grade.gd")

const WorldStream := preload("res://scripts/world_stream.gd")
var world_stream := WorldStream.new()
const RoomStream := preload("res://scripts/room_stream.gd")
var room_stream := RoomStream.new()
const RegionStream := preload("res://scripts/region_stream.gd")
var region_stream := RegionStream.new()
var shadow_cull := ShadowCull.new()
const OptionalPacks:=preload("res://scripts/optional_packs.gd")
var optional_packs:=OptionalPacks.new()
var later_pack:Node=load("res://scripts/later_pack.gd").new()
var scenery_builder := Scenery.new()
var startup_stages: Dictionary={}
var startup_at:=0
var game: Node
var arrival: CanvasLayer
var tests: RefCounted

var rng := RandomNumberGenerator.new()
var mats := {}
var player: CharacterBody3D
var camera := Camera3D.new()
var cam_attr := CameraAttributesPractical.new()
var lamps: Array[OmniLight3D] = []
var clock := 0.0
var fireflies: GPUParticles3D
var mote_mat: StandardMaterial3D
var mote_zone := ""
## Session-only discovery presentation; never alters saved progression.
var region_arrivals := {}
## Petals at home, golden pollen, teal spores, violet wisps, frost glitter, sparks.
const MOTES := {"Chimecross": Color("ffb6d4"), "Orchard Boughs": Color("ffd86a"), "Weeping Roots": Color("6affd0"),
	"Fogwood": Color("c4a8ff"), "Rimeshelf": Color("d8f0ff"), "Storm Crown": Color("ffe35a"), "Bell Tower": Color("ffb060"), "Hollow Belfry": Color("c49cff"), "Willowmere": Color("d6ef8a")}
var env := Environment.new()
var sun := DirectionalLight3D.new()
var rain: GPUParticles3D
var gusts: GPUParticles3D
## id -> {"barrier": StaticBody3D, "visual": Node3D, "open": bool}
var gates := {}
var wheel: Node3D
var stream_water: MeshInstance3D
var wheel_speed := 0.0
var snow: GPUParticles3D
var weather_now := ""
var flash_in := 3.0
var flash := 0.0
var sun_base := 1.0
## below 1 on the web renderer, which lights much hotter
var light_scale := 1.0
const D_DOOR := Vector3(5.2, 0, 4.2)
const CAM_OFFSET := Vector3(0, 9.5, 17.0)
## Wave 61 camera zoom: live scale eases toward options.cam_zoom (wheel/
## pinch/+-, range in scripts/camera_feel.gd, zoom-in biased so culling
## tuned for the fixed camera still holds at max zoom-out).
var cam_zoom := 1.0

var warmup: Node = null
func _ready() -> void:
	var campaign=preload("res://scripts/underroot/campaign_profile.gd")
	var campaign_args:=OS.get_cmdline_user_args()
	var campaign_path:=""
	if campaign.requested(campaign_args):
		campaign_path=campaign.resolve(campaign_args,OS.get_cmdline_args(),OS.get_environment("BELLROOT_QA_SAVE_ROOT"),OS.get_environment("BELLROOT_WORLD_URL"),OS.has_feature("web"))
		if campaign_path.is_empty():
			push_error("World Tree Saga requires an isolated native profile with all campaign flags and no shared world URL.")
			get_tree().quit(2)
			return
	startup_at=Time.get_ticks_usec()
	var light_look:GDScript=load("res://scripts/light_look.gd")  # lighter look; ?look=classic switches it off
	if light_look.mode()!="":
		add_child(light_look.new())
	world_stream.setup(self)
	room_stream.setup(self)
	region_stream.setup(self)
	later_pack.setup(OS.get_cmdline_args()+OS.get_cmdline_user_args())  # the web page passes no "--"
	add_child(later_pack)
	add_child(optional_packs)
	optional_packs.setup_web()
	optional_packs.ready_pack.connect(_optional_weather_ready)
	Look.request_wardrobe_pack=optional_packs.request_pack
	if Lite.on():
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		get_viewport().scaling_3d_scale = 0.55 if Lite.capital_compact() else 0.7
	rng.seed = 11
	_materials()
	startup_stages["materials"]=Time.get_ticks_usec()-startup_at
	_environment()
	var static_from := get_child_count()
	_ground()
	startup_stages["ground"]=Time.get_ticks_usec()-startup_at
	_village()
	preload("res://scripts/lebellia.gd").build_entry(self)
	preload("res://scripts/cloudgrove.gd")._landmark_label(self,Vector3(-8,1.8,1.2),"Willowmere ferry")
	startup_stages["village"]=Time.get_ticks_usec()-startup_at
	preload("res://scripts/chimecross_walls.gd").build(self)
	preload("res://scripts/chapter_one.gd").build(self)
	load("res://scripts/cloudgrove_post_road.gd").build(self)  # already in the boot graph; load keeps main within its preload budget
	_regions()
	startup_stages["regions"]=Time.get_ticks_usec()-startup_at
	RegionVistas.build(self, Lite.on())
	_tower()
	_belfry()
	StaticBatch.merge(self, static_from)
	if region_stream.eager:
		region_stream.ensure("cloudgrove")
		for id in Zones.DUNGEONS:
			region_stream.ensure("dungeon:"+id)
	startup_stages["cloudgrove"]=Time.get_ticks_usec()-startup_at
	Interiors.build(self)
	startup_stages["interiors"]=Time.get_ticks_usec()-startup_at
	_scenery()
	startup_stages["scenery_registration"]=Time.get_ticks_usec()-startup_at
	_actors()
	# QA 2026-12-19: Interiors/scenery/actor-phase pieces arrive after
	# the StaticBatch.merge above; cull-only (nothing removed, held
	# references stay valid) so small unnamed primitives range-cull
	# at 58 m like merged cells instead of drawing at any distance.
	StaticBatch.cull_unmerged(self, static_from)
	# Placement 2026-12-19: kit landmarks (221 one-surface pieces, two
	# shared vertex-colour materials) join into 16 m cells here, after
	# scenery built them; same 58+6 range + shadow-off per cell. The
	# 06:15 other-ArrayMesh extension also joins shadow-on merged
	# props / pre-foundry landmarks per material + shadow (10 m clusters).
	StaticBatch.join_kit_landmarks(self, static_from, false, 58.0, -1.0, Lite.on())
	# QA 2026-12-21: Lite clamp (_lite_clamp) runs below, after the
	# join AND after game/ecosystem builders — clamping here left
	# 157 game-phase pieces at 58 and 20 unstamped (smoke census).
	# Opt wave 37: joined cells / scenery-phase pieces that hug the
	# ground (AABB top <= 0.35 m) skip the shadow pass; see
	# StaticBatch.shadow_off_ground_hugging.
	StaticBatch.shadow_off_ground_hugging(self, static_from)
	world_stream.update(player.position,true)
	startup_stages["initial_patches"]=Time.get_ticks_usec()-startup_at
	_particles()
	_camera()
	var args := OS.get_cmdline_user_args()
	game = Game.new()
	var playtest_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not campaign_path.is_empty():
		game.save_path=campaign_path
	elif not playtest_root.is_empty():
		if "--regional-exclusive-preview" in args:
			game.save_path = playtest_root.path_join("regional-exclusive-preview.json")
		elif "--storybook-preview" in args:
			game.save_path = playtest_root.path_join("storybook_preview.json")
		elif "--chimecross-playtest" in args:
			game.save_path = playtest_root.path_join("chimecross_playtest.json")
		elif "--field-playtest" in args:
			game.save_path = playtest_root.path_join("wardrobe_playtest.json")
		elif "--preview-level50" in args:
			game.save_path = playtest_root.path_join("level50_preview.json")
		elif "--progression-playtest" in args:
			game.save_path = playtest_root.path_join("progression_playtest.json")
	player.game = game
	add_child(game)
	game.setup(self, player)
	load("res://scripts/settlement_ecosystem.gd").build(self,"chimecross")
	_lite_clamp()
	# QA 2026-12-19: range-cull far Label3D (nameplates/signs with no
	# authored visibility_range_end drew map-wide; 82-86/spot >82 m).
	# After game setup so town/game-phase labels are included; cull-only.
	LabelCull.sweep(self)
	# Wave 42: same for actor billboards with no authored range
	# (wild Chorlings, ambient citizens/workers drew map-wide).
	SpriteCull.sweep(self)
	# QA 2026-12-19: game.setup builds its markers after the
	# cull_unmerged above (sky-secret sphere+torus, story-marker
	# pedestal+lamp under plain holders; their labels already cull
	# at 58/40 m) — census showed 30 far-unculled @group primitive
	# surfaces >82 m at every spot. Re-run the cull-only sweep now
	# that game-phase pieces exist; already-ranged/named/meta pieces
	# are untouched, and LabelCull ran first so label ranges stand.
	StaticBatch.cull_unmerged(self, static_from)
	StaticBatch.shadow_off_ground_hugging(self, static_from)
	# Wave 45: static casters get the actors' 24 m shadow profile
	# (origin distance); see scripts/shadow_cull.gd. Registered last
	# so joined cells carry their final authored cast mode.
	shadow_cull.register(self)
	# Wave 46: village lamp shadows gate on the camera trapezoid
	# (shadow_cull.gd); only authored shadow-on lamps register.
	for lamp in lamps:
		shadow_cull.register_lamp(lamp)
	shadow_cull.invalidate()
	shadow_cull.update(player.position)
	startup_stages["game_setup"]=Time.get_ticks_usec()-startup_at
	if OS.has_feature("web"):
		print("Startup stages (ms): ", JSON.stringify(startup_stages.keys().reduce(func(out, k): out[k] = startup_stages[k] / 1000; return out, {})))
	arrival = Arrival.new()
	add_child(arrival)
	arrival.setup(self, game)
	var Warm=preload("res://scripts/warmup.gd")
	# The browser already shows a loading bar (web/playtest.html); no second loading card there.
	if not OS.has_feature("web") and Warm.wanted(OS.get_cmdline_user_args()):
		warmup = Warm.new()
		add_child(warmup)
		warmup.start(self)
	player.set_physics_process(true)
	if "--preview-level50" in args and not playtest_root.is_empty() and not game.has_save():
		game.new_game("bellstaff")
		player.level = 50
		player.xp = 0
		player.refresh_stats()
		player.hp = player.max_hp
		player.mana = player.max_mana
		game.save_game()
		game.hud.toast("Level 50 preview. Press K for skills, talents, and advancements.")
	if "--bake" in args:
		Biome.bake()
		print("baked")
		get_tree().quit()
	if "--shot" in args:
		_screenshot(args[args.find("--shot") + 1])
	if "--balance" in args:
		game.save_path = "user://balance_save.json"
		preload("res://scripts/balance.gd").run(game)
		get_tree().quit()
	if "--storybook-ui-test" in args:
		var qa_dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
		game.save_path = qa_dir.path_join("storybook_test.json") if not qa_dir.is_empty() else "user://storybook_test.json"
		game.new_game("bellstaff")
		var checks: bool = game.options.ui_skin == "storybook" and game.hud.ui_skin == "storybook"
		game.hud.windows.open("wardrobe")
		checks = checks and game.hud.ui_skin == "storybook"
		checks = checks and game.hud.windows.get_theme_stylebox("panel").texture.resource_path == "res://art/storybook/panel.png"
		var storybook_sample: TextureRect = game.hud.picture("coin", 24)
		checks = checks and storybook_sample.texture.resource_path == "res://art/storybook/icon_coin.png"
		storybook_sample.free()
		game.save_game()
		game.options.ui_skin = "classic"
		game.apply_options()
		checks = checks and game.hud.windows.get_theme_stylebox("panel").texture.resource_path == "res://art/ui/panel.png"
		var classic_sample: TextureRect = game.hud.picture("coin", 24)
		checks = checks and classic_sample.texture.resource_path == "res://art/icons/coin.png"
		classic_sample.free()
		checks = checks and game.load_game() and game.hud.ui_skin == "storybook"
		game.options.ui_skin = "classic"
		game.save_game()
		game.options.ui_skin = "storybook"
		game.apply_options()
		checks = checks and game.load_game() and game.hud.ui_skin == "classic"
		game.options.erase("ui_skin")
		game.save_game()
		game.options.ui_skin = "classic"
		checks = checks and game.load_game() and game.hud.ui_skin == "storybook"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
		print("Storybook UI smoke: ", "PASS" if checks else "FAIL")
		get_tree().quit(0 if checks else 1)
	if "--field-wardrobe-test" in args:
		var save_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
		game.save_path = save_root.path_join("field_smoke.json") if not save_root.is_empty() else "user://field_smoke.json"
		tests = load("res://scripts/tests.gd").new()
		tests.world = self
		tests.game = game
		tests.field_wardrobe_checks()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
		print("field wardrobe failures: ", tests.fails)
		get_tree().quit(1 if tests.fails else 0)
	if "--selftest" in args:
		tests = load("res://scripts/tests.gd").new()
		tests.world = self
		tests.game = game
		tests.run()

func _mat(tex: Texture2D, scale_uv := 0.5, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale_uv
	m.roughness = rough
	return m

func _glow(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m

func _materials() -> void:
	mats.grass = _mat(Pixel.noise_tex(Color("4d7a38"), "", 1))
	mats.cobble = _mat(Pixel.noise_tex(Color("8d8279"), "cobble", 2), 0.6)
	mats.brick = _mat(Pixel.noise_tex(Color("a8745a"), "brick", 3), 0.7)
	mats.plaster = _mat(Pixel.noise_tex(Color("cdb894"), "", 4), 0.7)
	mats.wood = _mat(Pixel.noise_tex(Color("6e4628"), "plank", 5), 0.8)
	mats.roof_red = _mat(Pixel.noise_tex(Color("8e3530"), "roof", 6), 0.9)
	mats.roof_blue = _mat(Pixel.noise_tex(Color("394a78"), "roof", 7), 0.9)
	mats.stone = _mat(Pixel.noise_tex(Color("77757f"), "brick", 8), 0.8)
	mats.leaf = _mat(Pixel.noise_tex(Color("356b34"), "", 9), 1.0)
	mats.leaf2 = _mat(Pixel.noise_tex(Color("a3662c"), "", 10), 1.0)
	mats.window = _glow(Color("ffb347"), 2.6)
	var water := ShaderMaterial.new()
	water.shader = preload("res://shaders/water.gdshader")
	mats.water = water

func _mesh(mesh: Mesh, pos: Vector3, mat: Material, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _box(pos: Vector3, size: Vector3, mat: Material, solid := false) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	if solid:
		_collider(pos, size)
	return _mesh(m, pos, mat)

func _cyl(pos: Vector3, top: float, bottom: float, h: float, mat: Material, sides := 10) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = sides
	m.rings = 1
	return _mesh(m, pos, mat)

func _collider(pos: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	add_child(body)
	return body

func _environment() -> void:
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("1d2352")
	sm.sky_horizon_color = Color("e07a5f")
	sm.ground_horizon_color = Color("6b4a66")
	sm.ground_bottom_color = Color("14101f")
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("5a6cc4")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = not Lite.on()
	env.glow_intensity = 0.55
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.0
	# Compatibility (web) has no SSAO or volumetric fog; asking for them there
	# is at best ignored, so gate both the same way.
	env.ssao_enabled = not Lite.on() and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	env.volumetric_fog_enabled = not Lite.on() and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	env.volumetric_fog_density = 0.008
	env.volumetric_fog_albedo = Color("8f93c4")
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun.rotation_degrees = Vector3(-34, -48, 0)
	sun.light_color = Color("ffc7a6")
	sun.light_energy = 0.8
	sun.shadow_enabled = not Lite.on()
	# Draw-call ratchet (2026-12-19): the engine default is 4 PSSM splits,
	# so every shadow caster in range redraws into up to four shadow
	# maps — the roots profile (221 in-frustum surfaces vs 1437 runtime
	# draws) is mostly shadow-split redraws. Two splits halves that
	# redraw; web stays orthogonal (one pass instead of two). Range
	# 50 -> 36 m (opt 00:45): the fixed camera (CAM_OFFSET, fov 30, no
	# zoom) never shows ground past ~30 m, so casters at 36-50 m only
	# fed the splits. Orchard --shot draws 1106 -> 1000, prims
	# 417k -> 397k, screenshot visually identical (sharper near map).
	sun.directional_shadow_max_distance = 36.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	if OS.has_feature("web"):  # one shadow pass instead of two
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
	# the web renderer has no volumetric fog or depth blur and comes out much brighter
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		light_scale = 0.55
		env.tonemap_exposure = 0.8
		env.adjustment_saturation = 1.0

## The door in the village and the walled floor it leads to, far south of the map.
func _belfry() -> void:
	for id in Zones.DUNGEONS:
		var d: Dictionary = Zones.DUNGEONS[id]
		var door: Vector3 = d.door
		for side in [-0.9, 0.9]:
			_box(door + Vector3(side, 1.1, 0), Vector3(0.45, 2.2, 0.45), mats.stone, true)
		_box(door + Vector3(0, 2.35, 0), Vector3(2.5, 0.35, 0.55), mats.stone)
		_box(door + Vector3(0, 1.05, -0.1), Vector3(1.3, 2.0, 0.08), _glow(d.color, 1.3))
		_light(door + Vector3(0, 1.4, 0.8), d.color.lightened(0.3), 1.4, 4.0, false)

func build_arena(id: String) -> void:
	var d: Dictionary=Zones.DUNGEONS[id]
	var c: Vector3 = Zones.arena(id)
	var stair: Vector3 = c + Vector3(0, 0, -6.5)
	_box(c + Vector3(0, -0.3, 0), Vector3(44, 0.6, 34), mats.stone)
	var theme := DungeonArt.new(self, id, c)
	_box(c + Vector3(0, 0.02, 0), Vector3(20, 0.04, 16), theme.floor_mat)
	_box(c + Vector3(0, 1.5, -8.4), Vector3(21, 3.0, 0.8), theme.wall, true)
	_box(c + Vector3(0, 0.25, 8.4), Vector3(21, 0.5, 0.8), theme.wall, true)      # low, so the camera sees over it
	for side in [-10.4, 10.4]:
		_box(c + Vector3(side, 1.0, 0), Vector3(0.8, 2.0, 16.8), theme.wall, true)
	theme.dress()
	var gem := _glow(d.color.lightened(0.3), 2.4)
	for x in [-7.0, -2.8, 2.8, 7.0]:
		_box(c + Vector3(x, 1.7, -7.7), Vector3(0.7, 3.4, 0.7), mats.stone)
		_box(c + Vector3(x, 2.6, -7.3), Vector3(0.25, 0.4, 0.2), gem)
	for x in [-8.5, 8.5]:
		for z in [-4.0, 4.0]:
			_lamp(c + Vector3(x, 0, z), false)
			_light(c + Vector3(x, 2.3, z), d.color.lightened(0.5), 1.6, 7.0, false)
	for i in 3:
		_box(stair + Vector3(0, 0.1 + i * 0.18, -0.3 - i * 0.4), Vector3(2.4 - i * 0.3, 0.18, 0.5), mats.stone)
	_box(c + Vector3(-7.5, 0.05, 5.5), Vector3(1.6, 0.08, 1.6), _glow(Color("5ad08a"), 1.0))

## A barrier the story opens. `visual` appears when open, `closed_visual` while shut.
func _gate(id: String, pos: Vector3, size: Vector3, visual: Node3D, closed_visual: Node3D) -> void:
	gates[id] = {"barrier": _collider(pos, size), "visual": visual, "closed": closed_visual, "open": false}
	visual.visible = false

func set_gate(id: String, open: bool) -> void:
	var g: Dictionary = gates[id]
	g.open = open
	(g.barrier.get_child(0) as CollisionShape3D).set_deferred("disabled", open)
	g.visual.visible = open
	g.closed.visible = not open

func _group() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	return n

func _piece(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(m, pos, mat, parent)

func _slab(x0: float, x1: float, z0: float, z1: float, a: String, b: String, fleck: String, amount := 0.03, sparkle := 0.0) -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/ground.gdshader")
	m.set_shader_parameter("a", Color(a))
	m.set_shader_parameter("b", Color(b))
	m.set_shader_parameter("fleck", Color(fleck))
	m.set_shader_parameter("fleck_amount", amount)
	m.set_shader_parameter("sparkle", sparkle)
	_box(Vector3((x0 + x1) / 2.0, -0.5, (z0 + z1) / 2.0), Vector3(x1 - x0, 1, z1 - z0), m)

## A ribbon of water following the river's bends.
func _water(z0: float, z1: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := z0
	while z < z1:
		var next := minf(z + 1.0, z1)
		var a := Vector3(Biome.river_x(z), 0, z)
		var b := Vector3(Biome.river_x(next), 0, next)
		var side := Vector3(1.05, 0, 0)
		for pair in [[a - side, 0.0], [a + side, 1.0], [b + side, 1.0], [a - side, 0.0], [b + side, 1.0], [b - side, 0.0]]:
			var v: Vector3 = pair[0]
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(float(pair[1]), (v.z - z0) / (z1 - z0)))
			st.add_vertex(v)
		z = next
	return _mesh(st.commit(), Vector3(0, -0.22, 0), mats.water)

func _bridge(z: float) -> void:
	_box(Vector3(7.5, -0.04, z), Vector3(2.4, 0.1, 1.6), mats.wood)
	for side in [-0.75, 0.75]:
		_box(Vector3(7.5, 0.55, z + side), Vector3(2.4, 0.1, 0.1), mats.wood)
		for x in [6.4, 7.5, 8.6]:
			_box(Vector3(x, 0.3, z + side), Vector3(0.12, 0.6, 0.12), mats.wood)

func _big_prop(scene: PackedScene, at: Vector3, scale_by: float, block: float, yaw := 0.0) -> void:
	var prop := _prop(scene, at, scale_by, yaw)
	for mi in prop.find_children("*", "MeshInstance3D", true, false):
		Scenery.see_through((mi as MeshInstance3D).mesh)
	_collider(at + Vector3(0, 0.5, 0), Vector3(block, 1, block))

func _ground() -> void:
	_organic_ground()
	var bed := _mat(Pixel.noise_tex(Color("6a5642"), "cobble", 52), 0.6)
	_box(Vector3(9.0, -0.75, 0), Vector3(8, 0.5, 100), bed)
	_water(-50, -25)
	_water(25, 50)
	stream_water = _water(-25, 25)                          # dry until the drought ends
	stream_water.visible = false
	for span in [[-50.0, -36.8], [-35.2, 0.4], [2.0, 19.2], [20.8, 35.2], [36.8, 50.0]]:
		var pieces := int(ceil(span[1] - span[0]))
		var step: float = (span[1] - span[0]) / pieces
		for i in pieces:
			var z: float = span[0] + (i + 0.5) * step
			_collider(Vector3(Biome.river_x(z), 0.5, z), Vector3(2, 1, step))
	for z in Biome.BRIDGES:
		_bridge(z)
	var log_down := _group()
	_piece(log_down, Vector3(7.5, 0.02, 20), Vector3(2.8, 0.2, 1.4), mats.wood)
	var log_up := _group()
	_piece(log_up, Vector3(8.9, 1.2, 20), Vector3(0.45, 2.4, 0.9), mats.wood)
	_gate("log", Vector3(7.5, 0.5, 20), Vector3(2, 1, 1.6), log_down, log_up)
	# the village square is cobbled; every other road is part of the ground
	_box(Vector3(0, 0.01, 0.5), Vector3(9, 0.04, 7), mats.cobble)
	_box(Vector3(-8, 0.014, 1.2), Vector3(8, 0.04, 1.4), mats.cobble)
	_collider(Vector3(133, 1, -50), Vector3(316, 2, 0.5))
	_collider(Vector3(133, 1, 50), Vector3(316, 2, 0.5))
	# Keep the original western boundary except two wide woodland approaches.
	for edge in [[-50.0,-20.0],[-5.0,5.0],[20.0,50.0]]:
		_collider(Vector3(-23.5,1,(edge[0]+edge[1])*.5),Vector3(.5,2,edge[1]-edge[0]))
	preload("res://scripts/hinterland_scenery.gd").home(self,Lite.on())
	_collider(Vector3(Zones.EAST, 1, 0), Vector3(0.5, 2, 100))
	for zone in Zones.LIST:
		var lamp := Vector3(zone.at.x + 22.0, 0, Zones.road_z(zone) - 1.6)
		lamp.z = Biome.road_z(lamp.x, signf(lamp.z)) - 1.6
		_lamp(lamp, false)

## One floor for the whole overworld, painted from the biome textures.
func _organic_ground() -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/biome_ground.gdshader")
	var textures: Array = Biome.ground_textures()
	for i in 4:
		m.set_shader_parameter(["tone_a", "tone_b", "flecks", "mask"][i], textures[i])
	var r := Biome.WORLD
	m.set_shader_parameter("region", Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	m.set_shader_parameter("dirt", Color("8a6a45"))
	m.set_shader_parameter("water", Color("2f6a72"))
	var plane := PlaneMesh.new()
	plane.size = r.size
	_mesh(plane, Vector3(r.get_center().x, 0, r.get_center().y), m)

func _village() -> void:
	_house(Vector3(2.4, 0, -5.8), 3.2, 2.6, 2.8, mats.brick, mats.roof_blue)        # mill house
	_house(Vector3(-2.6, 0, -6.4), 3.4, 2.6, 2.4, mats.plaster, mats.roof_red)
	_house(Vector3(-13.5, 0, -2.5), 3.6, 2.8, 2.4, mats.plaster, mats.roof_blue)
	_house(Vector3(-15.0, 0, 7.5), 3.0, 2.6, 2.2, mats.brick, mats.roof_red)
	_house(Vector3(-5.0, 0, -13.0), 4.2, 3.0, 2.7, mats.plaster, mats.roof_red)
	_prop(preload("res://art/models/treehouse.glb"), Vector3(-8, 0, -3.4), 1.1)
	_collider(Vector3(-8, 0.8, -3.4), Vector3(3.5, 1.6, 2.2))
	_light(Vector3(-7.4, 1.8, -1.8), Color("ffb45e"), 1.6, 4.0, false)
	wheel = _prop(preload("res://art/models/waterwheel.glb"), Vector3(7.3, 1.55, -5.4))
	wheel.set_meta("keep_unjoined", true)  # rotates in _process; cell join must not bake it
	_collider(Vector3(7.2, 0.8, -5.4), Vector3(3.2, 1.6, 1.2))
	for z in [-6.2, -4.6]:
		_box(Vector3(5.9, 0.8, z), Vector3(0.22, 1.6, 0.22), mats.wood)
	_big_prop(preload("res://art/models/bell_post.glb"), Vector3(-1.6, 0, -0.8), 0.9, 1.3)
	for p in [Vector3(4.2, 0.35, -3.0), Vector3(4.95, 0.35, -2.8), Vector3(4.5, 1.0, -2.95)]:
		_box(p, Vector3(0.68, 0.68, 0.68), mats.wood).rotation.y = rng.randf_range(-0.3, 0.3)
	_collider(Vector3(4.55, 0.5, -2.9), Vector3(1.5, 1, 0.8))
	for p in [Vector3(-4.2, 0, -2.2), Vector3(4.4, 0, -0.4), Vector3(-3.6, 0, 3.9), Vector3(5.8, 0, 3.6), Vector3(1.5, 0, 6.2), Vector3(-11, 0, 3)]:
		_lamp(p)
	var fruit := preload("res://art/models/fruit_tree.glb")
	for at in [Vector3(-19, 0, -9), Vector3(-12, 0, -10), Vector3(-18, 0, 17), Vector3(-19.5, 0, 9), Vector3(1, 0, -15), Vector3(-20, 0, 1)]:
		_big_prop(fruit, at, rng.randf_range(0.8, 1.05), 1.1)
	_tufts()

func _regions() -> void:
	var fruit := preload("res://art/models/fruit_tree.glb")
	var dead_tree := preload("res://art/models/dead_tree.glb")
	var crystals := preload("res://art/models/crystals.glb")
	var arch := preload("res://art/models/arch.glb")
	# Orchard Boughs: immense fruit trees over dry scrub
	for at in [Vector3(12.5, 0, -8.5), Vector3(17, 0, -14), Vector3(29, 0, -7.5), Vector3(33, 0, -17), Vector3(39, 0, -12),
			Vector3(12, 0, -17), Vector3(11.5, 0, 17), Vector3(33.5, 0, 12), Vector3(39.5, 0, 17), Vector3(15, 0, 14), Vector3(31, 0, -2.8), Vector3(28, 0, 16)]:
		_big_prop(fruit, at, rng.randf_range(0.8, 1.15), 1.1)
	# knotted root arches
	for at in [Vector3(14, 0, 43), Vector3(34, 0, 28), Vector3(62, 0, 44), Vector3(-12, 0, 40)]:
		_prop(arch, at)
		for x in [-1.7, 1.7]:
			_collider(at + Vector3(x, 0.5, 0), Vector3(0.9, 1, 0.9))
	# Fogwood: dead trees and spirit crystals
	for at in [Vector3(13, 0, -26), Vector3(18, 0, -43), Vector3(30, 0, -29), Vector3(38, 0, -45), Vector3(45, 0, -27),
			Vector3(52, 0, -41), Vector3(60, 0, -30), Vector3(74, 0, -47), Vector3(72, 0, -26), Vector3(28, 0, -46)]:
		_big_prop(dead_tree, at, rng.randf_range(0.8, 1.2), 0.6, rng.randf_range(-PI, PI))
	for at in [Vector3(16, 0, -31), Vector3(34, 0, -40), Vector3(56, 0, -27), Vector3(66, 0, -39)]:
		_big_prop(crystals, at, rng.randf_range(0.8, 1.1), 0.9)
		_light(at + Vector3(0, 1.0, 0.5), Color("a884ff"), 1.5, 4.5, false)
	for at in [Vector3(-18, 0, -32), Vector3(0, 0, -44)]:
		_big_prop(crystals, at, 1.3, 1.2)
	for at in [Vector3(88, 0, -30), Vector3(100, 0, 2), Vector3(90, 0, 30)]:
		_big_prop(preload("res://art/models/throne.glb"), at, 0.6, 0.8)
		_light(at + Vector3(0, 2.0, 1.0), Color("8aa8ff"), 2.0, 9.0, false)
	for x in [12.0, 32.0, 48.0, 64.0, 86.0]:
		for z in [-37.6, 34.4]:
			_lamp(Vector3(x, 0, z), false)
	for at in [Vector3(11, 0, 3), Vector3(20, 0, -2), Vector3(31, 0, 3), Vector3(40, 0, 3.6)]:
		_lamp(at, false)

func _lite_clamp() -> void:
	# QA 2026-12-21 Lite clamp: after join_kit_landmarks so joined
	# 58+6 cells clamp under the Lite cap (end+margin <= 48 since
	# QA village-shadow round 3: cap 52 left Lite draws 230-266
	# vs 200 budget and village Lite prims 251987 vs 180k, while
	# the fixed camera shows ground ~22 m north — cells ranged
	# 48-52 m drew wholly off-screen; cap 44 ate orchard's north
	# backdrop in A/B shots, 48 kept it; QA Lite draw diet moved
	# the unjoined cap 48 -> 46, backdrop intact in A/B), and
	# after game/ecosystem
	# builders so their pieces are covered too. Tight authored
	# ranges survive via minf; un-ranged named pieces stamp 46.
	# Labels/sprites are LabelCull/SpriteCull's (Lite 40+4) —
	# never pre-stamp them. AABB diag >= 40 (ground, long walls,
	# backdrop) untouched.
	# QA 2026-12-22 desktop draw drift: desktop gets the same
	# height-gated clamp shape with looser caps (unjoined 54,
	# low 36, joined 54-spread) — all four desktop spots were
	# over ceiling from feature cost (wave59 nameplates,
	# wave64 minimap marker), ceilings never raised. Every
	# desktop cap is looser than the Lite cap A/B-proven to
	# keep the orchard backdrop, so backdrop stays intact.
	var lite := Lite.on()
	var unjoined_cap := 46.0 if lite else 54.0
	var low_cap := 32.0 if lite else 36.0
	var joined_cap := 42.0 if lite else 54.0
	for node in find_children("*", "GeometryInstance3D", true, false):
		if node is Label3D or node is Sprite3D or node is AnimatedSprite3D:
			continue
		var g := node as GeometryInstance3D
		if g.get_aabb().size.length() < 40.0:
			var cap := unjoined_cap - g.visibility_range_end_margin  # QA Lite draw diet: 48 -> 46 (joined cells already <=42-spread; unjoined far pieces only)
			# QA 2026-12-21: joined Lite cells range-test near their
			# centroid; compensate up to 12 m of member spread so far
			# pieces stop drawing past the 48 m cap. Margin is
			# hysteresis, not fade: shrink it to 4 for these cells
			# so pop-in is 38-spread; end-margin is effective range.
			# QA 2026-12-22 Lite draws vs 200: low unjoined pieces
			# (world top <= 2 m) cap at 32 m — the fixed camera
			# shows ground ~22 m north, so low dressing past 32 m
			# is off-screen; tall backdrop keeps the 46 m cap
			# (flat 40 ate orchard backdrop, A/B-rejected).
			if not g.has_meta("join_spread") and (g.global_transform * g.get_aabb()).end.y <= 3.0:
				cap = low_cap - g.visibility_range_end_margin
			if g.has_meta("join_spread"):
				g.visibility_range_end_margin = 4.0
				cap = joined_cap - minf(float(g.get_meta("join_spread")), 12.0)
			g.visibility_range_end = cap if g.visibility_range_end == 0.0 else minf(g.visibility_range_end, cap)

func _scenery() -> void:
	var important: Array = [Game.HOME, Game.BOSS_AT, Game.WORKBENCH, Vector3(2.8, 0, -1.4)]
	for s in Game.SPAWNS:
		important.append(Vector3(s[1], 0, s[2]))
	for w in Game.WAKING_TREE:
		important.append(w[1])
	for it in Game.ITEMS:
		important.append(it.pos)
	important.append_array(Game.WAYSTONES.values())
	for zone in Zones.LIST:
		for i in Zones.SPOTS.size():  # game spawns every SPOT, not just foes
			important.append(Zones.spawn_at(zone, i))
	for d in Zones.DUNGEONS.values():
		for off in [Vector3.ZERO, Vector3(0, 0, 2.0), Vector3(0, 0, 4.5), Vector3(-2.5, 0, 2.5), Vector3(2.5, 0, 2.5)]:
			important.append(d.door + off)
	important.append_array(Game.RECRUIT_SPOTS)
	for room in Interiors.LIST.values():
		for off in [Vector3.ZERO, Vector3(0, 0, 1.5), Vector3(0, 0, 3.5), Vector3(0, 0, -1.9), Vector3(-2.0, 0, -1.9), Vector3(2.0, 0, -1.9), Vector3(-2.2, 0, 2.0), Vector3(2.2, 0, 2.0)]:
			important.append(room.door + off)
	important.append_array(Data.MURMURS)
	for n in Items.NPCS.values():
		important.append(n.at)
		important.append(n.get("prop_at", n.at))
		for south in [Vector3(0, 0, 2.6), Vector3(0, 0, 5.2), Vector3(-2.4, 0, 3.6), Vector3(2.4, 0, 3.6)]:
			important.append(n.at + south)      # nothing tall between them and the camera
	for g in Data.GUARDIANS.values():
		for i in 8:                      # arenas stay wide
			important.append(g.at + Vector3(cos(i * TAU / 8.0), 0, sin(i * TAU / 8.0)) * 3.5)
		important.append(g.at)
	for c in Data.CHORLINGS.values():
		important.append(c.spot)
	# models placed by hand above
	for body in find_children("*", "StaticBody3D", false, false):
		important.append(Vector3((body as Node3D).position.x, 0, (body as Node3D).position.z))
	preload("res://scripts/world_scenic_pockets.gd").surface(self,important,Lite.on())
	scenery_builder.build(self, important)
	# QA 2026-12-21: no Lite sweep here. The old flat 52.0 assign ran
	# before cull_unmerged/join_kit_landmarks, raising tight authored
	# Lite ranges (28/32/36/40) and rewriting 58-range pieces to 52 so
	# they failed range==58 join eligibility (Lite join never ran).
	# The clamp now lives in _ready after the join.

## The walled bell tower yard, closed until the sluices run and the Rain Bell is forged.
func _tower() -> void:
	for span in [[-18.0, 0.2], [2.2, 18.0]]:
		_box(Vector3(42, 0.6, (span[0] + span[1]) / 2.0), Vector3(0.8, 1.2, span[1] - span[0]), mats.stone, true)
	for z in [-18.0, 18.0]:
		_box(Vector3(55, 0.6, z), Vector3(26.8, 1.2, 0.8), mats.stone, true)
	_box(Vector3(68, 0.6, 0), Vector3(0.8, 1.2, 36), mats.stone, true)
	var open := _group()
	_piece(open, Vector3(42, 0.04, 1.2), Vector3(1.6, 0.1, 1.9), mats.wood)
	var shut := _group()
	for z in [0.5, 1.2, 1.9]:
		_piece(shut, Vector3(42, 0.7, z), Vector3(0.18, 1.4, 0.18), mats.wood)
	_gate("tower", Vector3(42, 0.7, 1.2), Vector3(0.9, 1.4, 2.0), open, shut)
	_prop(preload("res://art/models/bell_tower.glb"), Vector3(55, 0, -7), 1.0, 0.0, true)
	_collider(Vector3(55, 1, -7), Vector3(3.8, 2, 3.0))
	_light(Vector3(55, 2.4, -4.8), Color("ff8a30"), 2.6, 8.0, false)
	for at in [Vector3(46, 0, -9), Vector3(46, 0, 8), Vector3(62, 0, -9), Vector3(62, 0, 8)]:
		_lamp(at, false)
	for stone_name in Game.WAYSTONES:
		var at: Vector3 = Game.WAYSTONES[stone_name]
		_cyl(at + Vector3(0, 0.08, 0), 0.8, 0.9, 0.16, mats.stone, 8)
		_cyl(at + Vector3(0, 0.75, 0), 0.14, 0.3, 1.2, mats.stone, 5)
		_cyl(at + Vector3(0, 1.62, 0), 0.0, 0.2, 0.34, _glow(Color("ffcf5e"), 2.5), 4)
		_collider(at + Vector3(0, 0.5, 0), Vector3(0.55, 1, 0.55))
		_light(at + Vector3(0, 1.8, 0.4), Color("ffcf5e"), 1.2, 4.0, false)

func _tufts() -> void:
	var blade := CylinderMesh.new()
	blade.top_radius = 0.0
	blade.bottom_radius = 0.06
	blade.height = 0.26
	blade.radial_segments = 4
	# QA 2026-12-21 orchard prim cut: rings=1 + caps made each blade
	# 20 prims (16 side in two bands + 4 cap); the top is a point and
	# the bottom sits underground, so one band, no caps = 8 prims,
	# visually identical. 2600 instances: -31200 prims at village/
	# orchard (402154 breached the 396466 ceiling).
	blade.rings = 0
	blade.cap_top = false
	blade.cap_bottom = false
	for set_ in [[blade, mats.leaf, 2600]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = set_[0]
		mm.instance_count = Lite.particles(set_[2],600)
		var placed := 0
		var spots: Array[Transform3D] = []
		# Place only the instances that exist: Lite used to rejection-sample
		# all 2600 positions and discard 2000, paying full startup cost.
		while placed < mm.instance_count:
			var at := Vector3(rng.randf_range(-23.0, 6.0), 0.1, rng.randf_range(-21.5, 21.5))
			if (absf(at.x) < 4.7 and at.z > -3.2 and at.z < 4.2) or absf(at.x - Biome.river_x(at.z)) < 1.2 or (absf(at.x) < 1.1 and at.z > 3) or absf(at.z - 1.2) < 1.0 :
				continue
			spots.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.7, 1.3)), at))
			placed += 1
		# QA 2026-12-21 tuft bands: one 29x43 m MultiMesh with no
		# custom_aabb was the last empty-AABB patch (census 20800 prims
		# point-tested at its centroid, drawn whole from anywhere in
		# range). The fixed camera (offset +17 z, fov 30) never shows
		# ground south of ~player z+9, so split into three z bands
		# (z<0 / 0..11 / >11), each recentred on its centroid with an
		# exact custom_aabb and plain 58 m range from the AABB near
		# edge (world_stream patch convention, #678). Every tuft's
		# world transform is identical (rng order untouched); bands
		# behind/below the frustum now cull instead of drawing.
		var bands: Array = [[], [], []]
		for t in spots:
			bands[0 if t.origin.z < 0.0 else (1 if t.origin.z < 11.0 else 2)].append(t)
		var band_names := ["VillageTufts", "VillageTuftsMid", "VillageTuftsSouth"]
		for b in bands.size():
			var band_spots: Array = bands[b]
			if band_spots.is_empty():
				continue
			var centre := Vector3.ZERO
			for t in band_spots:
				centre += t.origin
			centre /= float(band_spots.size())
			var band_mm := MultiMesh.new()
			band_mm.transform_format = MultiMesh.TRANSFORM_3D
			band_mm.mesh = set_[0]
			band_mm.instance_count = band_spots.size()
			var local_aabb := AABB()
			for i in band_spots.size():
				var t: Transform3D = band_spots[i]
				t.origin -= centre
				band_mm.set_instance_transform(i, t)
				local_aabb = local_aabb.merge(t * blade.get_aabb()) if i > 0 else t * blade.get_aabb()
			var mmi := MultiMeshInstance3D.new()
			mmi.name = band_names[b]
			mmi.position = centre
			mmi.set_meta("placed_instances", band_spots.size())  # headless RS keeps no multimesh buffer to read back
			mmi.multimesh = band_mm
			mmi.material_override = set_[1]
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.custom_aabb = local_aabb
			mmi.visibility_range_end = 58.0
			mmi.visibility_range_end_margin = 6.0
			add_child(mmi)

func _house(pos: Vector3, w: float, d: float, h: float, wall: Material, roof: Material) -> void:
	_box(pos + Vector3(0, 0.25, 0), Vector3(w + 0.15, 0.5, d + 0.15), mats.stone)
	_box(pos + Vector3(0, h / 2, 0), Vector3(w, h, d), wall)
	_collider(pos + Vector3(0, 1, 0), Vector3(w + 0.15, 2, d + 0.15))
	var prism := PrismMesh.new()
	prism.size = Vector3(d + 0.8, 1.6, w + 0.6)
	var r := _mesh(prism, pos + Vector3(0, h + 0.8, 0), roof)
	r.rotation_degrees.y = 90
	var front := pos.z + d / 2
	_box(Vector3(pos.x, 0.75, front + 0.04), Vector3(0.9, 1.5, 0.08), mats.wood)
	for sx in [-1.0, 1.0]:
		var wx: float = pos.x + sx * w * 0.3
		_box(Vector3(wx, 1.35, front + 0.03), Vector3(0.75, 0.75, 0.06), mats.window)
		_box(Vector3(wx, 1.35, front + 0.08), Vector3(0.08, 0.8, 0.04), mats.wood)
		_box(Vector3(wx, 1.35, front + 0.08), Vector3(0.8, 0.08, 0.04), mats.wood)
		_box(Vector3(wx, 0.9, front + 0.12), Vector3(0.95, 0.14, 0.25), mats.wood)
	for sx in [-0.5, 0.5]:
		_box(Vector3(pos.x + sx * w, h / 2, front), Vector3(0.18, h, 0.18), mats.wood)
	_box(Vector3(pos.x, h - 0.1, front + 0.02), Vector3(w, 0.18, 0.1), mats.wood)
	_box(pos + Vector3(w * 0.28, h + 1.3, -0.2), Vector3(0.45, 1.2, 0.45), mats.stone)
	_light(Vector3(pos.x, 1.3, front + 0.7), Color("ff9a3c"), 1.1, 3.5, false)

func _light(pos: Vector3, color: Color, energy: float, reach: float, shadows: bool) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy * light_scale
	l.omni_range = reach
	# Draw-call ratchet (opt 2026-12-19 01:45): desktop/web kept every
	# omni light live at any distance (only Lite hid far lamps), so far
	# lamps still cost light-list/shadow work each frame. Fade 42->58 m,
	# the standard placement cull range; omni reach is <=~7 m and the
	# fixed camera shows no ground past ~30 m, so nothing visible dims.
	l.distance_fade_enabled = true
	l.distance_fade_begin = 42.0
	l.distance_fade_length = 16.0
	# Browsers redraw every lit object once more for each shadow-casting lamp: six lamps
	# were nearly half the village frame. Lamp shadows are native-only.
	l.shadow_enabled = shadows and not Lite.on() and not OS.has_feature("web")
	if Lite.on():
		l.add_to_group("lite_light")
	l.light_volumetric_fog_energy = 2.0
	add_child(l)
	return l

## The same renderer scale and Lite distance culling for lights made outside _light().
## `cull` is what Lite hides; pass a holder when other code toggles the light itself.
func tune_light(l: OmniLight3D, cull: Node3D = null) -> void:
	l.light_energy *= light_scale
	l.distance_fade_enabled = true
	l.distance_fade_begin = 42.0
	l.distance_fade_length = 16.0
	if Lite.on():
		(cull if cull != null else l).add_to_group("lite_light")

func _lamp(pos: Vector3, shadows := true) -> void:
	_cyl(pos + Vector3(0, 1.1, 0), 0.06, 0.09, 2.2, mats.wood, 6)
	_box(pos + Vector3(0, 2.35, 0), Vector3(0.28, 0.34, 0.28), mats.window)
	_cyl(pos + Vector3(0, 2.62, 0), 0.0, 0.28, 0.22, mats.wood, 4)
	_collider(pos + Vector3(0, 0.5, 0), Vector3(0.25, 1, 0.25))
	lamps.append(_light(pos + Vector3(0, 2.3, 0.25), Color("ffb45e"), 2.2, 6.0, shadows))

## Models built by tools/build_art.py and build_bellroot.py in Blender.
## Static props join into one mesh per material (fruit_tree 75 nodes -> 7
## surfaces) and range-cull at 58 m like kit landmarks; far=true keeps a
## skyline piece (bell tower) drawing at any distance. Scenes the join
## refuses instantiate exactly as before.
func _prop(scene: PackedScene, pos: Vector3, scale_by := 1.0, yaw := 0.0, far := false) -> Node3D:
	var merged := StaticBatch.merged_prop_mesh(scene)
	var n: Node3D
	if merged != null:
		n = Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = merged
		if not far:
			mi.visibility_range_end = 58.0
			mi.visibility_range_end_margin = 6.0
		n.add_child(mi)
	else:
		n = scene.instantiate()
	n.position = pos
	n.scale = Vector3.ONE * scale_by
	n.rotation.y = yaw
	add_child(n)
	return n

func _actors() -> void:
	player = Player.new()
	player.position = Vector3(0.6, 0, 1.8)
	# game is assigned before the player first processes
	add_child(player)
	player.set_physics_process(false)

func _particles() -> void:
	var p := GPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # motes/weather never cast (wave 37)
	p.amount = Lite.particles(320, 100)
	p.local_coords = false
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.visibility_aabb = AABB(Vector3(-18, -3, -13), Vector3(36, 10, 26))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16, 1.4, 11)
	pm.gravity = Vector3(0.08, 0.02, 0)
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.25
	pm.spread = 180.0
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	var m := _glow(Color("ffe29a"), 3.0)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat = m
	q.material = m
	p.draw_pass_1 = q
	p.position = Vector3(0, 1.6, 0)
	add_child(p)
	fireflies = p
	rain = _weather_particles(Lite.particles(900, 320), Vector2(0.025, 0.45), Vector3(-1.0, -13, 0), Color(0.75, 0.85, 1.0, 0.55))
	gusts = _weather_particles(Lite.particles(120, 45), Vector2(0.55, 0.035), Vector3(9, -0.3, 0), Color(0.8, 1.0, 0.85, 0.5))
	snow = _weather_particles(Lite.particles(500, 180), Vector2(0.06, 0.06), Vector3(0.5, -2.2, 0), Color(0.95, 0.97, 1.0, 0.85))
	snow.lifetime = 4.0
	snow.preprocess = 4.0

func _weather_particles(amount: int, size: Vector2, velocity: Vector3, color: Color) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # motes/weather never cast (wave 37)
	p.amount = amount
	p.lifetime = 1.2
	p.preprocess = 1.2
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-20, -12, -16), Vector3(40, 24, 32))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(18, 1.0, 12)
	pm.gravity = Vector3.ZERO
	pm.direction = velocity.normalized()
	pm.spread = 3.0
	pm.initial_velocity_min = velocity.length() * 0.85
	pm.initial_velocity_max = velocity.length() * 1.15
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	q.material = m
	p.draw_pass_1 = q
	p.emitting = false
	add_child(p)
	return p

## Sky, fog, sun and particles for each weather. `instant` is used on load and for screenshots.
func set_atmosphere(w: String, instant := false) -> void:
	weather_now = w
	# ambient colour, ambient energy, sun colour, sun energy, fog density, fog colour
	var look: Array = Weather.look(w, Weather.zone_at(player.position))
	rain.emitting = w == "rain" or w == "storm"
	gusts.emitting = w == "wind" or w == "storm"
	snow.emitting = w == "frost"
	sun_base = look[3]
	var time := 0.01 if instant else 1.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(env, "ambient_light_color", look[0], time)
	tw.tween_property(env, "ambient_light_energy", look[1], time)
	tw.tween_property(sun, "light_color", look[2], time)
	tw.tween_property(env, "volumetric_fog_density", look[4], time)
	tw.tween_property(env, "volumetric_fog_albedo", look[5], time)
	_set_weather_fx(w)

var weather_fx: PixelFX

func _exit_tree() -> void:
	if weather_fx != null and is_instance_valid(weather_fx):
		weather_fx.free()
		weather_fx = null

## Camera-mounted pixelfx sheet for weathers the particle system does not cover
## (clear dusk, drought, fog banks, wind). Rain, snow and storm already have particles.
func _set_weather_fx(w: String) -> void:
	if weather_fx != null and is_instance_valid(weather_fx):
		weather_fx.queue_free()
		weather_fx = null
	# the full-screen weather sheets are 4000+ pixels wide: too big for phones
	if Lite.on() or not ["clear", "drought", "fog", "wind"].has(w):
		return
	var id: String = Weather.fx_sheet(w)
	if id.begins_with("optional/") and not PixelFX.has_sheet(id):
		optional_packs.request_pack(id.trim_prefix("optional/"))
	if id.is_empty() or not PixelFX.has_sheet(id):
		return
	weather_fx = PixelFX.spawn(camera, id, Vector3(0, 0, -6), {
		"loop": true, "height": 4.4, "alpha": 0.32, "face_camera": false, "additive": true,
	})

func _optional_weather_ready(id:String)->void:
	Look.optional_ready(id)
	if not id in OptionalPacks.Catalog.AMBIENT and is_instance_valid(game) and game.started:
		game.hud.portrait.texture=Hero.portrait(game.player.look_id())
	if Weather.fx_sheet(weather_now)=="optional/"+id and not is_instance_valid(weather_fx):
		_set_weather_fx(weather_now)

## Phones only light what is near the party.
var _light_wait := 0
func _near_lights() -> void:
	_light_wait -= 1
	if _light_wait > 0:
		return
	_light_wait = 15
	for l in get_tree().get_nodes_in_group("lite_light"):
		l.visible = l.global_position.distance_squared_to(player.position) < 144.0

## Follows the player's region, and flickers lightning in the storm.
func _update_weather(delta: float) -> void:
	if Lite.on():
		_near_lights()
	var zone := Weather.zone_at(player.position)
	# Cosmetic, gradually blended grading never changes the local weather.
	VisualGrade.apply(env, zone, Lite.on(), delta)
	var zone_changed:=false
	if zone != mote_zone:
		zone_changed=true
		mote_zone = zone
		var far := Zones.named(zone)
		# A restrained chapter card on first arrival, using the existing HUD.
		# Do not interrupt active quest banners or reveal undiscovered lore.
		if not far.is_empty() and clock > 3.0 and not region_arrivals.has(zone):
			if is_instance_valid(game.hud) and game.hud.banner_time <= 0.0:
				region_arrivals[zone] = true
				game.hud.banner(zone, "FIELD CHAPTER  /  LEVEL %d" % int(far.level))
		var c: Color = far.mote if not far.is_empty() else MOTES.get(zone, Color("c49cff"))
		mote_mat.albedo_color = c
		mote_mat.emission = c
	var w := Weather.at(player.position, game.flags.warden)
	if w != weather_now:
		set_atmosphere(w)
	elif zone_changed and weather_now=="fog":
		# Re-grade fog when crossing between fog zones (Willowmere <-> Fogwood / Silent Root).
		set_atmosphere(w)
	elif not Lite.on() and OS.has_feature("web") and Weather.fx_sheet(w).begins_with("optional/"):
		optional_packs.request_pack(Weather.fx_sheet(w).trim_prefix("optional/"))
	flash = maxf(0.0, flash - delta * 5.0)
	if w == "storm":
		flash_in -= delta
		if flash_in <= 0.0:
			flash_in = randf_range(2.5, 7.0)
			flash = 1.0
	sun.light_energy = lerpf(sun.light_energy, sun_base * light_scale, 1.0 - exp(-4.0 * delta)) + flash * 0.5

func _camera() -> void:
	camera.fov = 30.0
	# CameraAttributes blur does nothing in Compatibility; web_dof.gd fakes it there.
	var dof := not Lite.on() and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	cam_attr.dof_blur_far_enabled = dof
	cam_attr.dof_blur_near_enabled = dof
	cam_attr.dof_blur_amount = 0.07
	camera.attributes = cam_attr
	add_child(camera)
	preload("res://scripts/web_dof.gd").attach(self)
	_follow(1.0)

func _follow(weight: float) -> void:
	# Teleports and initial framing prepare destination visuals synchronously.
	if weight>=0.999:
		region_stream.update(player.position)
		room_stream.update(player.position)
		world_stream.update(player.position,true)
	var target := player.position + Vector3(0, 0.8, -0.6)
	var zoom_target := preload("res://scripts/camera_feel.gd").clamp_zoom(float(game.options.get("cam_zoom", 1.0))) if game != null else 1.0
	cam_zoom = zoom_target if weight >= 0.999 else lerpf(cam_zoom, zoom_target, weight)
	var offset := CAM_OFFSET * cam_zoom
	camera.position = camera.position.lerp(target + offset, weight)
	camera.look_at(camera.position - offset)
	var dist := camera.position.distance_to(player.position + Vector3(0, 0.8, 0))
	cam_attr.dof_blur_far_distance = dist + 3.5
	cam_attr.dof_blur_far_transition = 5.0
	cam_attr.dof_blur_near_distance = dist - 4.5
	cam_attr.dof_blur_near_transition = 3.0

func _process(delta: float) -> void:
	shadow_cull.update(player.position)
	region_stream.update(player.position)
	if game.started and not get_tree().paused:
		region_stream.prepare_near_ferry(player.position,player.level>=Cloudgrove.LEVEL and game.flags.coins>=Cloudgrove.FEE)
	room_stream.update(player.position)
	world_stream.update(player.position)
	clock += delta
	_follow(1.0 - exp(-6.0 * delta))
	fireflies.position = Vector3(player.position.x, 1.6, player.position.z)
	_update_weather(delta)
	snow.position = player.position + Vector3(0, 7, 0)
	rain.position = player.position + Vector3(0, 9, 0)
	gusts.position = player.position + Vector3(-6, 1.5, 0)
	wheel.rotation.z -= delta * wheel_speed
	# Checked here too, so turning the option off stops a shake already running.
	var shaking: bool = game.options.shake and not game.options.get("reduced_motion", false)
	var jolt: Vector2 = preload("res://scripts/camera_feel.gd").offset(clock, game.trauma if shaking else 0.0)
	camera.h_offset = jolt.x
	camera.v_offset = jolt.y
	for i in lamps.size():
		if lamps[i].visible:     # Lite hides far lamps; do not write them
			lamps[i].light_energy = (2.2 + sin(clock * 9.0 + i * 2.1) * 0.12 + sin(clock * 23.0 + i) * 0.06) * light_scale

func _party(at: Vector3, ids: Array) -> void:
	player.position = at
	var i := 0
	for a in game.allies:
		a.recruited = a.class_id in ids
		if a.recruited:
			a.slot = i
			a.position = at + Vector3(-1.5 + i * 1.4, 0, 1.3)
			i += 1
	_follow(1.0)

func _screenshot(path: String) -> void:
	var args := OS.get_cmdline_user_args()
	var qa_save_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	game.save_path = qa_save_root.path_join("town_shot_save.json") if not qa_save_root.is_empty() else "user://shot_save.json"
	var wait := 1.5
	if not "--title" in args:
		if "--select" in args:
			game.hud.show_select()
		else:
			game.new_game("hammer" if "--fight" in args else "bellstaff")
			game.hud.banner_time = 0.0
	var spots := {"--orchard": Vector3(20, 0, 1.5), "--roots": Vector3(20, 0, 34.5), "--fogwood": Vector3(30, 0, -34), "--rime": Vector3(-6, 0, -35),
		"--storm": Vector3(88, 0, 2), "--boss": Vector3(52, 0, 2.5), "--fogboss": Vector3(61, 0, -41), "--rimeboss": Vector3(-6, 0, -44), "--stormboss": Vector3(97, 0, 34),
		"--chorling": Vector3(18, 0, 33), "--fog-trail": Vector3(38, 0, -31), "--roots-trail": Vector3(25, 0, 30), "--sky-echo": Vector3(83, 0, -173), "--festival": Vector3(2.0, 0, 10.0), "--fight": Vector3(18, 0, 1), "--wheel": Vector3(3.5, 0, 0.0)}
	for flag in spots:
		if flag in args:
			_party(spots[flag], ["bow", "blades", "windhook"])
	if "--creatures" in args:
		_party(Vector3(16, 0, 9), [])
		var at := player.position
		var i := 0
		for kind in ["snarl", "shrill", "knell"]:
			var foe: Node3D = game.enemies.filter(func(e): return e.kind == kind)[0]
			foe.home = at + Vector3(-3.5 + i * 3.5, 0, -3.5)
			foe.global_position = foe.home
			foe.wake_art()
			foe.process_mode = Node.PROCESS_MODE_DISABLED
			i += 1
		i = 0
		for id in Data.CHORLINGS:
			game.chorlings[id].process_mode = Node.PROCESS_MODE_DISABLED
			game.chorlings[id].position = at + Vector3(-5.2 + i * 1.5, 0, 2.0)
			i += 1
		var m: Node3D = find_children("*", "Node3D", true, false).filter(func(n): return n.get("index") == 0)[0]
		m.process_mode = Node.PROCESS_MODE_DISABLED
		m.position = at + Vector3(2.2, 0, 0)
		m.visible = true
	if "--restored" in args:
		game.flags.sluices = ["north", "south"]
		game.flags.warden = true
		game.boss.alive = false
		game.boss.visible = false
	game.update_world()
	set_atmosphere(Weather.at(player.position, game.flags.warden), true)
	if "--title-art" in args:
		_party(Vector3(1.0, 0, 1.5), ["hammer", "bow", "windhook"])
		game.hud.visible = false
		for n in find_children("*", "Label3D", true, false):
			(n as Label3D).transparency = 1.0
			(n as Label3D).outline_modulate.a = 0.0
			(n as Label3D).modulate.a = 0.0
	if "--village" in args:
		_party(Vector3(0.6, 0, 2.2), [])
	if "--species-preview" in args:
		# Art-only review: the four R1 species dressed in two different kits. These are plain sprites, not NPCs.
		_party(Vector3(0.6, 0, 2.2), [])
		var species_at := player.position
		var column := 0
		for species in SpeciesLook.CATALOG:
			var kit: Array = SpeciesLook.CATALOG[species]
			for row in 2:
				var sprite := Sprite3D.new()
				Unit.setup_sprite(sprite, SpeciesLook.frame(SpeciesLook.id_of(species, kit[1][row], kit[2][row], kit[3][row]), 0, 0))
				sprite.pixel_size = Hero.PIXEL
				sprite.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
				sprite.position = species_at + Vector3(-3.0 + column * 2.0, 0, -1.2 + row * 2.2)
				game.world.add_child(sprite)
			column += 1
	if "--galecrest" in args:
		_party(Cloudgrove.CENTRE + Vector3(28, 0, -57), [])
	if "--lodge-counter" in args:
		_party(Interiors.counter_spot("lodge_marsh"), [])
		game.hud.windows.open("lodge")
	if "--chimecross-gate" in args:
		_party(Vector3(1.2, 0, 1.2), [])
	if "--chimecross-bank" in args or "--chimecross-tamer" in args:
		var who := "ledger" if "--chimecross-bank" in args else "reed-tamer"
		_party(Items.NPCS[who].at + Vector3(0.4, 0, 1.2), [])
		if who == "ledger":
			game.flags.bag["bark"] = 6
			game.flags.bag["mist"] = 3
			game.hud.windows.open("bank", who)
		else:
			game.flags.chorlings = ["drizzlet", "mossbell", "puffernote"]
			game.select_chorling("mossbell")
			game.hud.windows.open("tamer", who)

	if "--skills" in args:
		game.player.level = 9
		game.player.refresh_stats()
		game.hud.toggle_skills()
		if "--talents" in args:
			game.hud.skill_panel.show_tab(1)
	if "--town" in args:
		_party(Vector3(-5.5, 0, 10.2), [])
	if "--touch" in args:
		game.options.touch = "on"
		game.apply_options()
	else:
		game.options.touch = "off"
		game.apply_options()
	if "--bag" in args or "--options" in args or "--shop" in args or "--craft" in args or "--talk" in args or "--journal" in args or "--skyshop" in args:
		game.flags.coins = 640
		game.flags.bag = {"potion_red": 5, "potion_blue": 3, "stew": 2, "tonic": 1, "pith": 7, "bark": 9, "spark": 4, "feather": 6, "mist": 3, "shard": 2, "cloak_0": 1, "charm_1": 1}
		game.flags.gear = {"bell": "bell_0", "cloak": "cloak_1"}
		game.player.refresh_stats()
		var who := "zephyra" if "--skyshop" in args else "tansy"
		if "--skyshop" in args:
			game.player.level = 9
			game.player.refresh_stats()
			game.flags.coins = 2400
		_party(Items.NPCS[who].at + Vector3(0.4, 0, 1.2), [])
		if "--options" in args:
			game.hud.open_menu("options")
		elif "--bag" in args:
			game.hud.windows.open("bag")
			game.hud.windows.pick("cloak_0")
		elif "--journal" in args:
			game.town.accept("pests")
			game.town.accept("metal")
			game.hud.windows.open("journal")
		elif "--shop" in args or "--skyshop" in args:
			game.hud.windows.open("shop", who)
		elif "--craft" in args:
			game.hud.windows.open("craft", who)
		else:
			game.hud.windows.talk(who)
	if "--paths" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		game.player.level = 17
		game.player.build().attrs = {"spirit": 24, "vigor": 12, "agility": 1}
		game.player.refresh_stats()
		game.hud.toggle_skills()
		game.hud.skill_panel.show_tab(3)
	if "--paths2" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		game.player.level = 40
		game.player.build().attrs = {"spirit": 46, "vigor": 12, "agility": 1}
		game.player.build().path = "choirsage"
		game.player.build().granted = ["bellstaff:6"]
		game.player.refresh_stats()
		game.hud.toggle_skills()
		game.hud.skill_panel.show_tab(3)
	for zone in Zones.LIST:
		if "--zone%d" % Zones.LIST.find(zone) in args:
			game.player.level = zone.level
			_party(Vector3(zone.at.x + 20.0, 0, Zones.road_z(zone)), ["bow", "hammer"])
	if "--border" in args:
		game.player.level = 15
		_party(Vector3(Biome.cross_x(140.0, -3.0), 0, -3.0), ["bow", "hammer"])
	if "--ferry" in args:
		game.waystones = game.WAYSTONES.keys()
		game.flags.coins = 90
		_party(load("res://scripts/items.gd").NPCS.hopper.at + Vector3(0.4, 0, 1.2), [])
		game.hud.windows.open("travel", "hopper")
	for room in Interiors.LIST:
		if "--room=%s" % room in args:
			_party(Interiors.centre(room) + Vector3(0, 0, 1.6), ["bow", "hammer"])
	for view in [["--crown-grove", Vector3(0, 0, -68)], ["--sky", Vector3(0, 0, 14)], ["--market", Vector3(0, 0, -4)], ["--palace", Vector3(0, 0, -25)], ["--village", Vector3(-27, 0, -3)], ["--wilds", Vector3(-28, 0, -23)], ["--croft", Vector3(-8, 0, -23.6)]]:
		if view[0] in args:
			_party(Cloudgrove.CENTRE + view[1], ["bow", "hammer"])
	for ending in ["tie", "free"]:
		if "--ending=%s" % ending in args:
			game.flags.sky = ending
			game.update_world()
	if "--lodge" in args:
		_party(Interiors.LIST.lodge_amber.door + Vector3(0, 0, 0.8), [])
	if "--river" in args:
		game.player.level = 5
		_party(Vector3(Biome.river_x(-31.0) - 2.6, 0, -31.0), ["bow", "hammer"])
	if "--ember" in args:
		game.player.level = 28
		_party(Vector3(170.0, 0, 10.0), ["bow", "hammer"])
	if "--pond" in args:
		game.player.level = 12
		_party(Vector3(129.0, 0, -11.0), ["bow", "hammer"])
	if "--dungeon" in args:
		game.player.level = 25
		_party(Vector3(0.6, 0, 3.0), ["bow", "hammer"])
		game.dungeon.enter("caverns")
	for which in Zones.DUNGEONS:
		if "--dungeon=%s" % which in args:
			game.player.level = maxi(Zones.DUNGEONS[which].level, 10)
			_party(Vector3(0.6, 0, 3.0), ["bow", "hammer"])
			game.dungeon.enter(which)
	if "--worldmap" in args:
		game.waystones = game.WAYSTONES.keys()
		game.hud.toggle_map()
	if "--regalia" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		_lineup()
	if "--tree" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		game.player.level = 9
		game.player.build().talents = {"power": 2, "vigor": 3, "ward": 1}
		game.hud.toggle_skills()
		game.hud.skill_panel.talent = "ward"
		game.hud.skill_panel.show_tab(1)
	if "--character" in args or "--learn" in args:
		game.flags.mastery = {"hammer": 1200, "sword": 300, "staff": 80}
		_party(Vector3(0.6, 0, 3.0), [])
		game.player.level = 8
		var b: Dictionary = game.player.build()
		game.flags.gear.weapon = "w_hammer2"
		game.flags.gear.armour = "a_light1"
		game.flags.bag = {"w_staff0": 1, "w_sword1": 1, "w_hook2": 1, "w_bow1": 1, "a_heavy2": 1, "a_medium1": 1}
		b.attrs = {"might": 8, "spirit": 5, "vigor": 3}
		game.player.refresh_stats()
		game.hud.rebuild_hotbar()
		game.hud.toggle_skills()
		game.hud.skill_panel.show_tab(2 if "--character" in args else 0)
		if "--learn" in args:
			game.hud.skill_panel.show_kit("blades")
	if "--forge" in args:
		game.flags.coins = 900
		game.flags.bag = {"w_sword0": 1, "w_hammer1": 1, "spark": 8, "bark": 9, "shard": 6, "mist": 3}
		_party(Items.NPCS.tansy.at + Vector3(0.4, 0, 1.2), [])
		game.hud.windows.open("craft", "tansy")
	if "--field-wardrobe" in args or "--field-look" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		game.hud.windows.open("wardrobe")
		game.hud.windows.field_preset("Orchard Boughs")
		game.hud.windows.wear_field("face", "brass-spectacles")
		game.hud.windows.wear_field("mouth", "grass-blade")
		if "--field-pumpkin" in args:
			game.hud.windows.wear_field("head", "hollow-harvest")
		game.hud.windows.field_slot = "head" if "--field-pumpkin" in args else "mouth"
		game.hud.windows.redraw()
		if "--field-look" in args:
			game.hud.windows.close()
	if "--wardrobe" in args:
		_party(Vector3(0.6, 0, 3.0), [])
		game.hud.windows.open("wardrobe", "", 1)
		game.flags.bag = {"a_heavy2": 1, "a_medium1": 1}
		game.hud.windows.wear("outfit", "plate2")
		game.hud.windows.wear("hat", "wizard")
		game.hud.windows.redraw()
	if "--help" in args:
		game.hud.toggle_help()
	if "--belfry" in args:
		_party(D_DOOR + Vector3(0, 0, 1.4), ["bow", "blades", "hammer"])
		game.dungeon.enter()
		if "--bossfloor" in args:
			game.dungeon.build_floor(5)
		game.hud.banner_time = 0.0
	if "--door" in args:
		_party(D_DOOR + Vector3(0, 0, 1.4), [])
	if "--map" in args:
		game.waystones = game.WAYSTONES.keys()
		game.hud.toggle_map()
	if "--pause" in args:
		game.hud.set_paused(true)
	await get_tree().create_timer(wait, true).timeout
	if "--fight" in args or "--boss" in args:
		game.target = game.boss if "--boss" in args else game.nearest_foe(12.0)
		game.cast_slot(0)
		await get_tree().create_timer(0.35, true).timeout
	if "--perf" in args:
		var worst := 999.0
		for i in 8:
			player.cooldowns[1] = 0.0
			player.mana = player.max_mana
			player.hp = player.max_hp
			game.cast_slot(1)
			await get_tree().create_timer(1.0, true).timeout
			worst = minf(worst, Engine.get_frames_per_second())
			print("fps ", Engine.get_frames_per_second())
		print("worst fps ", worst)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("shot saved, lite=", Lite.on(), " fps=", Engine.get_frames_per_second(), " texMB=", Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, " videoMB=", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, " draws=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " staticMB=", OS.get_static_memory_usage() / 1048576.0, " boot_ms=", Time.get_ticks_msec())
	get_tree().quit()

## A sheet of advanced frogs, for checking their regalia.
func _lineup() -> void:
	var Way = load("res://scripts/paths.gd")
	var Lk = load("res://scripts/look.gd")
	var sheet := CanvasLayer.new()
	sheet.layer = 20
	add_child(sheet)
	var back := ColorRect.new()
	back.color = Color("2a2144")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.add_child(back)
	var kits := {"bellstaff": "robe1.none.staff1", "bow": "leather1.none.bow1", "blades": "leather1.none.sword1", "hammer": "plate1.none.hammer1", "windhook": "leather1.none.hook1"}
	var row := 0
	for cls in Way.LIST:
		var col := 0
		for first in Way.LIST[cls]:
			for job in [first, first.then[0], first.then[1]]:
				var id: String = "look:" + kits[cls]
				for piece in Way.regalia(cls, job.id):
					id += "." + piece
				var pic := TextureRect.new()
				pic.texture = Lk.frame(id, 0, 0)
				pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pic.position = Vector2(8 + col * 141, 4 + row * 141)
				pic.size = Vector2(128, 128)
				sheet.add_child(pic)
				var name_label := Label.new()
				name_label.text = job.name
				name_label.add_theme_font_size_override("font_size", 12)
				name_label.position = pic.position + Vector2(8, 124)
				sheet.add_child(name_label)
				col += 1
		row += 1
