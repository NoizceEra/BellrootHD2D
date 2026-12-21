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
	# Newest kits (opt 2026-12-19 02:45 colour verification): packed at
	# build, placed; colour+AABB must survive through Godot import.
	"orchard_boughs_batch3/harvest_festival_arch",
	"orchard_boughs_batch3/apple_shade_hammock",
	"rimeshelf_batch3/aurora_lookout_stand",
	"weeping_roots_batch3/bark_signpost_blank",
	"stormcrown_batch4/rainbow_prism_arch",
	# Newest kits (opt 2026-12-19 03:45 colour verification).
	"rimeshelf_batch4/owl_snow_postbox",
	"rimeshelf_batch4/snow_chapter_lantern",
	"weeping_roots_batch4/chapter_light_root_stand",
	"weeping_roots_batch4/chalk_hand_root_board",
	# Newest kits (opt 2026-12-19 04:45 colour verification).
	"willowmere_batch3/dusk_ferry_lantern_mast",
	"willowmere_batch3/marsh_berry_pie_stand",
	"stormcrown_batch5/storm_chapter_lantern",
	"stormcrown_batch5/wind_harp_frame",
	# Newest kits (opt 2026-12-19 05:45 colour verification).
	"orchard_boughs_batch4/blossom_tea_stall",
	"orchard_boughs_batch4/chapter_light_lantern_tree",
	"great_plains_batch2/rat_courier_cart",
	"great_plains_batch2/waystation_bread_oven",
	# Newest kits (opt 2026-12-19 06:45 colour verification).
	"weeping_roots_batch5/chalk_hand_rain_shelter",
	"weeping_roots_batch5/chapter_light_rain_lantern_tree",
	"stormcrown_batch6/chalk_hand_storm_cairn",
	"stormcrown_batch6/dawn_lantern_gateposts",
	# Newest kits (opt 2026-12-19 08:45 colour verification).
	"willowmere_batch4/chalk_hand_ferry_sign",
	"willowmere_batch4/marsh_moth_lantern_garden",
	"rimeshelf_batch5/chalk_hand_snowman_pair",
	"rimeshelf_batch5/ice_mirror_aurora_panel",
	# Newest kit (opt 2026-12-19 09:45 colour verification).
	"stormcrown_batch7/dawn_chapter_lantern_arch",
	"stormcrown_batch7/moss_bell_dawn_shrine_steps",
	# Newest kits (opt 2026-12-19 10:45 colour verification).
	"orchard_boughs_batch5/chalk_hand_windbreak_fence",
	"orchard_boughs_batch5/chapter_light_wind_lantern_pole",
	"weeping_roots_batch6/chalk_hand_root_cairn",
	"weeping_roots_batch6/chapter_light_drip_arch",
	# Newest kits (opt 2026-12-19 11:45 colour verification, merged
	# mid-wave as #469/#464).
	"stormcrown_batch8/answering_lantern_beacon",
	"rimeshelf_batch6/chalk_hand_ice_window",
	"rimeshelf_batch6/snowmelt_bridgelet",
	# Newest kits (opt 2026-12-19 12:45 colour verification).
	"willowmere_batch6/chorling_reed_perch_arch",
	"willowmere_batch6/dew_collector_funnel",
	"weeping_roots_batch7/chorling_rain_bough_perch",
	"weeping_roots_batch7/rain_mirror_stone_circle",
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
	# Scatter surface collapse (QA 2026-12-18): pre-foundry GLBs carry
	# colour in material albedo only; mesh_of() merges non-emissive
	# surfaces into one vertex-colour surface (willow 5->2, fern 2->1)
	# and collapses emissive surfaces differing only in albedo/emission
	# into one atlas surface (blossom 4->2, placement 2026-12-19);
	# wave 40 unifies the body+glow pair into ONE surface.
	# Geometry must be preserved exactly (verts, indices, AABB).
	for row in [["willow", 1], ["fern", 1], ["mossy_rock", 1], ["great_trunk", 1],
			["windmill", 1], ["blossom_tree", 1], ["flowers_gold", 1], ["shroom_teal", 1]]:
		var id: String = row[0]
		var mesh: Mesh = scenery.mesh_of(id)
		check(mesh != null, id + " scatter mesh loads")
		if mesh == null:
			continue
		check(mesh.get_surface_count() == row[1],
			"%s surfaces %d == %d" % [id, mesh.get_surface_count(), row[1]])
		var raw := (load("res://art/models/%s.glb" % id) as PackedScene).instantiate()
		var raw_mesh: Mesh = (raw.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		var verts := 0
		var indices := 0
		var raw_verts := 0
		var raw_indices := 0
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			verts += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			indices += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		for s in raw_mesh.get_surface_count():
			var arrays := raw_mesh.surface_get_arrays(s)
			raw_verts += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			raw_indices += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		check(verts == raw_verts, "%s verts preserved %d == %d" % [id, verts, raw_verts])
		check(indices == raw_indices, "%s indices preserved %d == %d" % [id, indices, raw_indices])
		check(mesh.get_aabb().is_equal_approx(raw_mesh.get_aabb()), id + " AABB preserved")
		raw.free()
	# Willow merged surface: vertex colour varied (bark+3 leaf albedos),
	# material uses it as albedo, glow surface keeps emission, and the
	# tall see-through fade covers the unified surface.
	var willow: Mesh = scenery.mesh_of("willow")
	var willow_colours: Variant = willow.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var distinct := {}
	if willow_colours != null:
		for c in willow_colours:
			distinct[c] = true
	check(distinct.size() >= 4, "willow merged surface bakes >=4 albedos, got %d" % distinct.size())
	var willow_mat := willow.surface_get_material(0) as BaseMaterial3D
	check(willow_mat != null and willow_mat.vertex_color_use_as_albedo,
		"willow merged material uses vertex colour")
	# Unified: body roughness 0.85 is atlas texel 0 (scalar is the
	# 1.0 multiplier), glow emission lives on the same surface.
	check(willow_mat.roughness_texture != null
		and absf(willow_mat.roughness_texture.get_image().get_pixel(0, 0).r - 0.85) < 0.01,
		"willow body roughness texel preserved 0.85")
	check(willow_mat.emission_enabled
		and willow_mat.emission_texture.get_image().get_pixel(0, 0).r < 0.01,
		"willow glow emission intact, body texel dark")
	for s in willow.get_surface_count():
		var m := willow.surface_get_material(s) as BaseMaterial3D
		check(m != null and m.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER,
			"willow surface %d keeps see-through fade" % s)
	# Lean flowers (QA 2026-12-18): 1064 tris -> disc/eye/leaf heads.
	# QA 2026-12-21: 7->5 heads, 350->250 tris; cap-strip same day
	# 250->190 (hidden cone caps). Guard the diet so a rebuild
	# cannot silently re-bloat the scatter.
	for id in ["flowers_pink", "flowers_blue", "flowers_gold"]:
		var mesh: Mesh = scenery.mesh_of(id)
		var tris := 0
		for s in mesh.get_surface_count():
			tris += (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		check(tris == 160, "%s lean tris %d == 160 (5 heads, petal cap + 3-sided stem/leaf QA r2, was 190/250/350/1064)" % [id, tris])
		check(mesh.get_aabb().size.y > 0.2 and mesh.get_aabb().size.y < 0.6,
			"%s AABB height sane %s" % [id, mesh.get_aabb().size])
	# Lean tiny shrooms + lilypad (QA 2026-12-19): hero shroom is 984
	# tris scattered at 0.15-0.38 scale; flora/drift use the _small
	# variant (228 -> 174 cap-stripped QA 2026-12-21), lilypad
	# 600 -> 140 -> 101, fern 162 -> 108. Exact locks guard against
	# re-bloat; hero grove mesh stays full detail.
	for row in [["shroom_violet_small", 174], ["shroom_teal_small", 174],
			["shroom_amber_small", 174], ["lilypad", 101], ["fern", 81], ["ice_spire", 204]]:
		var lean_id: String = row[0]
		var lean_mesh: Mesh = scenery.mesh_of(lean_id)
		check(lean_mesh != null, lean_id + " lean mesh loads")
		if lean_mesh == null:
			continue
		var lean_tris := 0
		for s in lean_mesh.get_surface_count():
			lean_tris += (lean_mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		check(lean_tris == row[1],
			"%s lean tris %d == %d (cap-stripped)" % [lean_id, lean_tris, row[1]])
		check(lean_mesh.get_aabb().size.y > 0.1,
			"%s AABB height sane %s" % [lean_id, lean_mesh.get_aabb().size])
	# Tree/torus prim diet (QA 2026-12-21 village): crown ico-balls
	# were 840 of blossom/gold/snow 1260 tris and 1100 of fruit_tree
	# 1752, grove-scattered/joined at village+orchard (desktop prims
	# 377428 vs 350k budget); torus 28x8/24x6 -> 18x6/18x5. Fewer,
	# larger crown balls keep the 2.5D picture-book silhouette.
	# Exact locks guard against re-bloat on rebuild.
	for row in [["blossom_tree", 820], ["gold_tree", 820],
			["snow_tree", 820], ["willow", 696]]:
		var tree_mesh: Mesh = scenery.mesh_of(row[0])
		var tree_tris := 0
		for s in tree_mesh.get_surface_count():
			tree_tris += (tree_mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		check(tree_tris == row[1],
			"%s lean tris %d == %d (crown diet)" % [row[0], tree_tris, row[1]])
	for row in [["fruit_tree", 1078], ["waterwheel", 1916],
			["treehouse", 1548], ["bell_post", 1116],
			["bell_tower", 3892], ["observatory", 980],
			["storm_rod", 828]]:
		var raw := (load("res://art/models/%s.glb" % row[0]) as PackedScene).instantiate()
		var raw_tris := 0
		for mi in raw.find_children("*", "MeshInstance3D", true, false):
			var m: Mesh = (mi as MeshInstance3D).mesh
			for s in m.get_surface_count():
				var idx: Variant = m.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				raw_tris += (idx.size() if idx != null else (m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
		check(raw_tris == row[1],
			"%s lean tris %d == %d (crown/torus diet)" % [row[0], raw_tris, row[1]])
		raw.free()
	# Kit-landmark tri diet (QA 2026-12-21 village): four_bells/
	# market/wren/picture_book props (avg 1200-1400 tris, joined
	# cells) cap-stripped cone undersides + limb ends, cone
	# segments capped at 8, ring major at 10: 59192 -> 50380 tris
	# (-8812, -14.9%). Exact per-kit totals guard against re-bloat
	# on rebuild (MANIFEST alone regenerates with the bloat).
	for row in [["four_bells_homecoming", 14502],
			["chimecross_market", 14323], ["wren_epilogue", 12000],
			["picture_book", 9555]]:
		var kit_total := 0
		var manifest: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string(
				"res://art/models/%s/MANIFEST.json" % row[0]))
		for prop in manifest["props"]:
			var kit_mesh: Mesh = scenery.mesh_of(
				"%s/%s" % [row[0], prop["id"]])
			check(kit_mesh != null, "%s/%s loads" % [row[0], prop["id"]])
			if kit_mesh == null:
				continue
			for surf in kit_mesh.get_surface_count():
				kit_total += (kit_mesh.surface_get_arrays(surf)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		check(kit_total == row[1],
			"%s lean kit tris %d == %d (landmark diet)" % [row[0], kit_total, row[1]])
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
