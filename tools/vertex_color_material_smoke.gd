extends SceneTree
## Foundry kits carry colour only in COLOR_0 (material baseColor is white).
## Every mesh handed out by scenery.mesh_of() for a kit prop must therefore
## render vertex colour as albedo, or placed props appear grey/white in game.
## Also checks the raw GLB surface really carries a colour array, so a future
## kit built without COLOR_0 fails here instead of shipping colourless.
const Scenery := preload("res://scripts/scenery.gd")
const KITS := [
	"fogwood_wave1/fog_bell_post",
	"lantern_bell_family/roadside_lantern_post_tall",
	"chorling_habitats/drizzlet_rain_basin",
	"witness_regions/amber_seed_shrine",
	"icons/bell_emblem_stand",
	"lebellia_charter/calendar_keeper_peg_counter",
	"willowmere_story/reedgate_arch",
	"chimecross_story/garden_wall_gate",
	# Kits merged after the colour fix: placed (northwatch, archive) and
	# unplaced (hollow_hand, lumenwater_silt) must inherit colour too.
	"northwatch/lower_road_gate_arch",
	"lebellia_archive/rolling_ladder",
	"hollow_hand/dark_switch_machine",
	"lumenwater_silt/underroot_waterwheel_small",
	"cloudgrove_interiors/cloudbell_bell_frame",
	"eastern_waystation/blank_note_board",
	# Batch pack 4 (opt/batch-pack-4): largest unpacked kits, colour+AABB
	# must survive gltfpack -vpf quantization through Godot import.
	"bell_tower_drought/cracked_bell_frame_arch",
	"chimecross_market/bell_pepper_garland_arch",
	"open_sky_bridge/ancient_bridge_deck_wide",
	"wardrobe/cloak_rack_bell_trim",
	# Meshopt-packed kit (gltfpack -cc -vpf): every prop, colour + AABB
	# must survive quantization/compression through Godot import.
	"four_bells_homecoming/bell_polishing_bench",
	"four_bells_homecoming/blank_banner_poles",
	"four_bells_homecoming/chorling_chorus_perch",
	"four_bells_homecoming/chorus_risers_ribbons",
	"four_bells_homecoming/dawn_lantern_ring",
	"four_bells_homecoming/feast_long_table",
	"four_bells_homecoming/four_bell_stands_blank",
	"four_bells_homecoming/homecoming_garland_arch",
	"four_bells_homecoming/lantern_choir_perch",
	"four_bells_homecoming/memory_ribbon_tree",
	"four_bells_homecoming/root_heart_planter",
	"four_bells_homecoming/welcome_stepping_stones",
	# Batch pack 5 (opt/batch-pack-5-draw-cull): final unpacked kits.
	"chimecross_story/chime_lantern_post",
	"hinterland_interiors/bramble_keeper_tool_wall",
	"hinterland_interiors_b2/aether_kite_silk_rack",
]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _init() -> void:
	var scenery = Scenery.new()
	for id in KITS:
		var mesh: Mesh = scenery.mesh_of(id)
		check(mesh != null, id + " mesh loads")
		if mesh == null:
			continue
		# mesh_of() discards node transforms, so a kit whose scale/offset
		# lives on the node (integer-quantized positions) would render
		# gigantic; the AABB must be prop-sized in mesh space.
		var aabb := mesh.get_aabb()
		check(aabb.size.length() > 0.05 and aabb.size.length() < 30.0,
			id + " AABB prop-sized, got " + str(aabb.size))
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			check(colours.size() > 0, id + " surface %d has COLOR_0" % s)
			var varied := false
			for c in colours:
				if c.r < 0.98 or c.g < 0.98 or c.b < 0.98:
					varied = true
					break
			check(varied, id + " surface %d colour is not all white" % s)
			var mat := mesh.surface_get_material(s)
			var uses_vertex := false
			if mat is BaseMaterial3D:
				uses_vertex = (mat as BaseMaterial3D).vertex_color_use_as_albedo
			elif mat is ShaderMaterial:
				uses_vertex = (mat as ShaderMaterial).shader != null
			print(id, " surface ", s, " material=", mat, " vertex_albedo=", uses_vertex,
				" albedo=", (mat as BaseMaterial3D).albedo_color if mat is BaseMaterial3D else "shader")
			check(uses_vertex, id + " surface %d material uses vertex colour as albedo" % s)
	# Environment pack 1 (opt/pack-environment-1): shipped non-kit COLOR_0
	# dirs packed with gltfpack -vpf; colour + AABB must survive import.
	for path in [
		"res://art/royal_architecture/facade_archive.glb",
		"res://art/capital_environment/plaza_fountain.glb",
		"res://art/hinterland_environment/district_root_bell.glb",
		"res://art/hospitality/lantern_pair.glb",
		# Environment pack 2 (opt/pack-environment-2): storybook/willowmere/
		# outer/cloudgrove/sky-isles dirs, same -vpf packing.
		"res://art/storybook_courts/court_marsh.glb",
		"res://art/willowmere_deep/deep_barrel.glb",
		"res://art/sky_isles/sky_garden.glb",
		"res://art/willowmere_quay/quay_hut.glb",
		# Environment pack 3 (opt/pack-environment-3): remaining shipped
		# COLOR_0 dirs, same -vpf packing.
		"res://art/frontier_polish/cottage_forest.glb",
		"res://art/inner_environment/field_amber.glb",
		"res://art/willowmere_marsh/marsh_mirror_pool.glb",
	]:
		var scene := load(path) as PackedScene
		check(scene != null, path + " loads")
		if scene == null:
			continue
		var inst := scene.instantiate()
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var m: Mesh = (mi as MeshInstance3D).mesh
			check(m.get_aabb().size.length() > 0.05, path + " AABB sane")
			for surf in m.get_surface_count():
				var cols: Variant = m.surface_get_arrays(surf)[Mesh.ARRAY_COLOR]
				check(cols != null and not cols.is_empty(), path + " COLOR_0 present")
				var varied := false
				if cols != null:
					for c in cols:
						if c.r < 0.98 or c.g < 0.98 or c.b < 0.98:
							varied = true
							break
				check(varied, path + " colour not all white")
		inst.free()
	# Draw-call ratchet: every placed-prop path range-culls at 58 m.
	var host := Node3D.new()
	get_root().add_child(host)
	scenery.world = host
	var kit_mi: MeshInstance3D = scenery.landmark("fogwood_wave1/fog_bell_post", Vector3.ZERO)
	check(kit_mi.visibility_range_end == 58.0, "kit landmark visibility_range_end 58")
	check(kit_mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "kit landmark shadow off")
	var plain_mi: MeshInstance3D = scenery.landmark("lantern_string", Vector3.ZERO)
	check(plain_mi.visibility_range_end == 58.0, "non-kit landmark visibility_range_end 58")
	var trunk_mi: MeshInstance3D = scenery.landmark("great_trunk", Vector3.ZERO)
	check(trunk_mi.visibility_range_end == 0.0, "great_trunk backdrop exempt from cull")
	var Env := preload("res://scripts/lebellia_environment.gd")
	var prop_node: Node3D = Env.prop(host, "flower_planter", Vector3.ZERO)
	check(prop_node != null, "lebellia_environment prop loads")
	if prop_node != null:
		for mesh in prop_node.find_children("*", "MeshInstance3D", true, false):
			check(mesh.visibility_range_end == 58.0, "environment prop visibility_range_end 58")
			check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "environment prop shadow off")
	# Draw-call ratchet (opt/pack-environment-2): story-kit placers that
	# build their own MeshInstance3D must range-cull like scenery/Env.
	var StoryKit := preload("res://scripts/underroot/story_kit_props.gd")
	var story_host := Node3D.new()
	get_root().add_child(story_host)
	StoryKit.dress_underroot(story_host, "underroot_landing", false)
	var story_meshes := story_host.find_children("*", "MeshInstance3D", true, false)
	check(not story_meshes.is_empty(), "story_kit_props places meshes")
	for mesh in story_meshes:
		check(mesh.visibility_range_end == 58.0, "story_kit prop visibility_range_end 58")
		check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "story_kit prop shadow off")
	var CloudStory := preload("res://scripts/cloudgrove_story_props.gd")
	var cloud_host := Node3D.new()
	get_root().add_child(cloud_host)
	CloudStory.dress(cloud_host, Vector3.ZERO, [], false)
	var cloud_meshes := cloud_host.find_children("*", "MeshInstance3D", true, false)
	check(not cloud_meshes.is_empty(), "cloudgrove_story_props places meshes")
	for mesh in cloud_meshes:
		check(mesh.visibility_range_end == 58.0, "cloudgrove story prop visibility_range_end 58")
		check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "cloudgrove story prop shadow off")
	print("vertex_color_material_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
