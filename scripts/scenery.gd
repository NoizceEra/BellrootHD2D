extends RefCounted
## Dresses every region: instanced flora, solid trees, landmarks and glowing details.
## Models come from tools/build_scenery.py.

const Data := preload("res://scripts/data.gd")
const Zones := preload("res://scripts/zones.gd")
const Lite := preload("res://scripts/lite.gd")
const Biome := preload("res://scripts/biome.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")

var world: Node3D
var rng := RandomNumberGenerator.new()
var meshes := {}
## Points that solid scenery must leave open (items, spawns, creatures, waystones).
var keep: Array[Vector3] = []
var keep_cells: Dictionary={}
const KEEP_CELL:=8.0
## Phase A: authored Reedmarsh visual placements only. Assets remain resident
## and drawn eagerly in the original child order; this ledger owns no nodes,
## resources, gameplay state, or residency policy. Consumers get a read-only
## snapshot, including nested physical-effect rows.
var _reedmarsh_visual_records: Array[Dictionary] = []

func reedmarsh_visual_records() -> Array[Dictionary]:
	var snapshot: Array[Dictionary] = _reedmarsh_visual_records.duplicate()
	snapshot.make_read_only()
	return snapshot

## World-local union, calculated from the actual loaded mesh bounds, not the
## estimated authoring footprint. Phase A metadata only (no load/walk gate).
func reedmarsh_visual_bounds() -> AABB:
	var bounds := AABB()
	for i in _reedmarsh_visual_records.size():
		var box: AABB = _reedmarsh_visual_records[i]["bounds"]
		bounds = box if i == 0 else bounds.merge(box)
	return bounds

func build(w: Node3D, important: Array) -> void:
	world = w
	rng.seed = 77
	keep.clear()
	keep_cells.clear()
	_reedmarsh_visual_records.clear()
	for p in important:
		_remember(p)
	Biome.trees.clear()
	_backdrop()
	_forest_rim()
	_chimecross()
	_orchard()
	_roots()
	_fogwood()
	_rimeshelf()
	_storm()
	_tower_yard()
	_willowmere_batch2()  # before organic scatter: groves avoid it
	_willowmere_batch3()  # gaps batch2/story left; groves avoid it too
	_willowmere_batch4()  # ferry-day gaps batch3 left; groves avoid it too
	_willowmere_batch5()  # whisper-chain gaps batch4 left; groves avoid it too
	_willowmere_batch6()  # tide-letter gaps batch5 left; groves avoid it too
	_vfx_placement()  # remembered before far scatter
	_far_reaches()
	_willowmere_story()
	_lantern_chorling_placement()
	_witness_regions()
	_icons_placement()
	_inner_heritage()

## Lantern/bell family (#62) + Chorling habitats (#63) placement, coordinator-serialized.
## Tall pieces north of their roads, low pieces south; colliders on landmarks only,
## arch feet collided individually so the walk-through stays open. Chorling spots are
## open resting/perch/feeding places offered, never enclosures. Cabal clue props
## (moss quiet bell, chalk-hand switch, ear-ring postbox) sit where a player lingers.
func _lantern_chorling_placement() -> void:
	# Lantern/bell family
	_glowing("lantern_bell_family/roadside_lantern_post_tall", Vector3(-16, 0, -8), Color("ffc98a"), 1.2, 5.0, 1.15, 0.6)
	_glowing("lantern_bell_family/hanging_porch_lantern", Vector3(-9, 0, -14), Color("ffc98a"), 1.1, 4.5, 1.1, 0.6)
	landmark("lantern_bell_family/floating_water_lantern", Vector3(-9.5, 0, 16.5), 1.1, 0.3, 0.0)
	landmark("lantern_bell_family/hand_carry_lantern", Vector3(14, 0, 10), 1.1, -0.2, 0.5)
	landmark("lantern_bell_family/lantern_arch_gate", Vector3(-18, 0, 8), 1.15, 0.0, 0.0)
	for x in [-1.9, 1.9]:
		world._collider(Vector3(-18 + x, 0.5, 8), Vector3(0.6, 1, 0.6))
	world._light(Vector3(-18, 2.6, 8.5), Color("ffc98a"), 1.2, 5.0, false)
	landmark("lantern_bell_family/bell_post_small", Vector3(27, 0, -12), 1.15, 0.1, 0.7)  # east of cross road x~23.9 at z=-12 (was on it: selftest road block)
	landmark("lantern_bell_family/hand_bell_set", Vector3(18, 0, 14), 1.1, 0.2, 0.5)
	landmark("lantern_bell_family/wind_chime_bells", Vector3(34, 0, -13), 1.15, -0.1, 0.6)
	landmark("lantern_bell_family/moss_quiet_bell_post", Vector3(30, 0, -42), 1.15, 0.15, 0.7)
	landmark("lantern_bell_family/chalk_hand_switch_post", Vector3(52, 0, 30), 1.15, -0.2, 0.6)
	landmark("lantern_bell_family/ear_ring_seal_postbox", Vector3(-6, 0, -18), 1.1, 0.1, 0.7)
	landmark("lantern_bell_family/picture_book_page_frame", Vector3(2, 0, -16), 1.1, -0.15, 0.7)
	# Chorling habitats, near their element
	landmark("chorling_habitats/drizzlet_rain_basin", Vector3(-14, 0, 14), 1.15, 0.2, 0.8)
	landmark("chorling_habitats/puffernote_wind_perch", Vector3(36, 0, -16), 1.15, -0.2, 0.6)
	landmark("chorling_habitats/mossbell_moss_cradle", Vector3(16, 0, -44), 1.15, 0.3, 0.7)
	landmark("chorling_habitats/hushcap_quiet_nook", Vector3(44, 0, -44), 1.15, 0.0, 0.7)
	_glowing("chorling_habitats/cindersong_ember_hearth", Vector3(-18, 0, -6), Color("ffb84c"), 1.0, 4.0, 1.15, 0.8)
	landmark("chorling_habitats/knockroot_root_drum", Vector3(66, 0, 30), 1.15, -0.25, 0.8)
	landmark("chorling_habitats/thundersnoot_storm_post", Vector3(92, 0, -32), 1.15, 0.1, 0.6)
	_glowing("chorling_habitats/glimmermoth_lantern_perch", Vector3(58, 0, -42), Color("ffc98a"), 1.1, 4.5, 1.15, 0.6)
	landmark("chorling_habitats/lilychime_lily_pad_ring", Vector3(163, 0, -40), 1.15, 0.2, 0.0)
	landmark("chorling_habitats/dewberry_feeding_bowl", Vector3(12, 0, 16), 1.1, -0.3, 0.7)
	landmark("chorling_habitats/chorling_song_stones", Vector3(20, 0, 42), 1.15, 0.15, 0.0)
	landmark("chorling_habitats/chorling_travel_cushion", Vector3(-12, 0, -18), 1.1, 0.4, 0.6)

## Witness regions kit (#71, art/models/witness_regions, docs/WITNESS_REGIONS_KIT.md):
## the five Chapter II optional witness regions (zones.gd LIST rects). Amber shrine
## sits just north of the #73 speaking-scene point (137,23) between Ilex/Bram;
## Glasswater pool beside its scene point (198,-26.5), reeds/buoy on the real
## Biome.PONDS shores (184,-17) and (216,-14). Roads (z=+-36, cross x=140/200/260),
## dungeon doors, waystones and creature spawns kept clear; tall pieces north of
## their road or far enough south of the north road to never hide it; colliders
## on landmarks only (shrine, forge, telescope, bell frame), scale 1.1-1.25.
func _witness_regions() -> void:
	# Amber Fields (x 110-170, z 0-50, road z~36-38, cross x~140-146)
	landmark("witness_regions/amber_seed_shrine", Vector3(137, 0, 20.5), 1.25, 0.0, 1.1)
	world._light(Vector3(137, 1.8, 21.5), Color("ffc98a"), 1.1, 4.5, false)
	landmark("witness_regions/amber_grain_sheaf_cluster", Vector3(132.5, 0, 17.5), 1.15, 0.2, 0.0)
	landmark("witness_regions/amber_grain_sheaf_cluster", Vector3(130.5, 0, 26.5), 1.1, -0.3, 0.0)
	# Glasswater Shore (x 170-230, z -50-0, road z~-36, cross x~194-200)
	landmark("witness_regions/glasswater_mirror_pool_rim", Vector3(200.5, 0, -24), 1.2, 0.1, 0.0)
	landmark("witness_regions/glasswater_glass_reed_cluster", Vector3(188.5, 0, -14.5), 1.15, 0.2, 0.0)
	landmark("witness_regions/glasswater_glass_reed_cluster", Vector3(211, 0, -11), 1.1, -0.25, 0.0)
	landmark("witness_regions/glasswater_reflection_buoy", Vector3(184, 0, -17), 1.1, 0.3, 0.0)
	# Emberdeep craft yard (x 170-230, z 0-50, road z~36-38, forge door 210,31)
	_glowing("witness_regions/emberdeep_forge_heart", Vector3(186, 0, 14), Color("ff9a40"), 1.2, 5.0, 1.2, 1.1)
	landmark("witness_regions/emberdeep_bellows_workbench", Vector3(191, 0, 17.5), 1.15, -0.2, 0.0)
	landmark("witness_regions/emberdeep_ember_basket_cluster", Vector3(182, 0, 18), 1.15, 0.25, 0.0)
	landmark("witness_regions/emberdeep_ember_basket_cluster", Vector3(183, 0, 9), 1.1, -0.15, 0.0)
	# Starfall Heights (x 230-290, z -50-0, road z~-36, cross x~254-260)
	landmark("witness_regions/starfall_fallen_star_shard", Vector3(250, 0, -15), 1.2, 0.15, 0.0)
	landmark("witness_regions/starfall_observatory_telescope", Vector3(244, 0, -24), 1.2, -0.2, 0.8)
	# The Silent Root clearing (x 230-290, z 0-50, road z~36-38, cross x~260-266)
	landmark("witness_regions/silent_root_hushed_bell_frame", Vector3(248, 0, 14), 1.2, 0.1, 1.0)
	landmark("witness_regions/silent_root_listening_bench", Vector3(252.5, 0, 17.5), 1.15, -0.15, 0.0)

## Icons kit (#78, art/models/icons, docs/ICONS_KIT.md): 12 waymarker emblem
## stands placed spread across regions so no village frame gains more than
## ~2 draw calls (C04.8); each prop is 1 mesh / 1 material, ~0.85-1.2k tris.
## Chain of whispers in order (frog pond -> turtle ferry -> owl watch ->
## rat post -> salamander spring -> fox trail), bell at the Chimecross east
## entry, cabal hints sparingly where a player lingers (hints only, no
## reveal), open Chorling perch by the feeding bowl, garden gate by the
## garden wall. Tall pieces north of their road or well south of it so they
## never hide the road/camera line; plinth colliders only, scale 1.1-1.2.
func _icons_placement() -> void:
	landmark("icons/bell_emblem_stand", Vector3(6, 0, -7), 1.2, 0.0, 1.0)
	landmark("icons/frog_waymarker_emblem", Vector3(-6.5, 0, 14), 1.15, 0.15, 1.0)
	landmark("icons/turtle_ferry_emblem", Vector3(149, 0, -44.5), 1.15, -0.1, 1.0)
	landmark("icons/owl_watch_emblem", Vector3(75, 0, -44), 1.15, 0.1, 1.0)
	landmark("icons/rat_post_emblem", Vector3(124, 0, 28), 1.15, -0.15, 1.0)
	landmark("icons/salamander_spring_emblem", Vector3(62, 0, 27.5), 1.15, 0.1, 1.0)
	landmark("icons/fox_trail_emblem", Vector3(74, 0, -28), 1.15, -0.2, 1.0)
	landmark("icons/moss_bell_emblem", Vector3(58, 0, -47.5), 1.1, 0.1, 1.0)
	landmark("icons/chalk_hand_emblem", Vector3(258, 0, 27), 1.1, -0.1, 1.0)
	landmark("icons/ring_of_ears_seal_emblem", Vector3(238, 0, -44), 1.1, 0.1, 1.0)
	landmark("icons/chorling_perch_emblem", Vector3(20, 0, 20), 1.15, 0.2, 1.0)
	landmark("icons/garden_wall_gate_emblem", Vector3(-15.5, 0, -12), 1.15, 0.0, 1.0)

## Foundry kits carry all colour in COLOR_0; their GLB material baseColor is
## white and Godot's glTF import leaves vertex_color_use_as_albedo off, so
## placed kit props rendered grey/white (owner report 2026-12-18). Every kit
## material is identical (roughness 0.9, metallic 0, double-sided), so one
## shared vertex-colour material replaces 300+ imported duplicates: colour
## fixed for every current/future kit and fewer material state changes.
static var _vertex_material: StandardMaterial3D
static var _vertex_fade_material: StandardMaterial3D

static func vertex_material(fade: bool) -> StandardMaterial3D:
	if fade and _vertex_fade_material != null:
		return _vertex_fade_material
	if not fade and _vertex_material != null:
		return _vertex_material
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.9
	m.metallic = 0.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if fade:
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 14.0
		m.distance_fade_max_distance = 18.0
		_vertex_fade_material = m
	else:
		_vertex_material = m
	return m

## Pre-foundry scatter GLBs (willow, fern, great_trunk...) carry colour only
## in per-surface material albedo — no COLOR_0 — so a willow patch drew
## 5 surfaces (+5 shadow) per MultiMesh patch. Collapse the non-emissive
## surfaces into one vertex-colour surface, baking each material's albedo
## per-vertex (QA 2026-12-18 scatter slice: willow 5->2, fern/mossy_rock
## 2->1, great_trunk/windmill 4/5->2). Emissive surfaces differing
## only in albedo/emission collapse the same way via a constant-UV
## colour atlas (placement 2026-12-19: lantern_string 5->2,
## blossom/gold tree 4->2; StaticBatch.emissive_atlas_key) — vertex
## colour cannot drive emission, the atlas textures can. Anything
## unexpected (COLOR_0
## kits, textures, transparency, tangents/bones/custom arrays, multi-node
## scenes) returns null and the authored mesh is used exactly as before.
static func _collapse_scatter(found: Array) -> ArrayMesh:
	if found.size() != 1:
		return null
	var src := (found[0] as MeshInstance3D).mesh
	if src == null or src.get_surface_count() < 2:
		return null
	var buckets := {}
	var bucket_of := {}
	var glow_buckets := {}
	var glow_bucket_of := {}
	for s in src.get_surface_count():
		var arrays := src.surface_get_arrays(s)
		if arrays[Mesh.ARRAY_COLOR] != null \
				or arrays[Mesh.ARRAY_BONES] != null or arrays[Mesh.ARRAY_CUSTOM0] != null \
				or (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty() \
				or (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() != (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			return null
		var material := src.surface_get_material(s) as BaseMaterial3D
		if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or material.albedo_texture != null or material.next_pass != null \
				or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			return null
		if material.emission_enabled:
			var glow_key := StaticBatch.emissive_atlas_key(material)
			if not glow_key.is_empty():
				if not glow_buckets.has(glow_key):
					glow_buckets[glow_key] = []
				glow_buckets[glow_key].append(s)
				glow_bucket_of[s] = glow_key
			continue
		if material.albedo_color.a < 1.0:
			continue
		var key := [material.roughness, material.metallic, material.cull_mode,
			material.shading_mode, material.diffuse_mode, material.specular_mode]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(s)
		bucket_of[s] = key
	var merged_keys := {}
	for key in buckets:
		if buckets[key].size() > 1:
			merged_keys[key] = true
	var merged_glow := {}
	for key in glow_buckets:
		if glow_buckets[key].size() > 1:
			merged_glow[key] = true
	if merged_keys.is_empty() and merged_glow.is_empty():
		return null
	var out := ArrayMesh.new()
	var emitted := {}
	for s in src.get_surface_count():
		var glow_key: Variant = glow_bucket_of.get(s)
		if glow_key != null and merged_glow.has(glow_key):
			if emitted.has(glow_key):
				continue
			emitted[glow_key] = true
			# One atlas surface for the whole emissive bucket: pairs in
			# bucket order, every vertex UV pinned to its texel centre.
			# No COLOR_0 array: mesh_of() would swap in the shared
			# vertex-colour material and lose the emission.
			var members: Array = glow_buckets[glow_key]
			var pairs: Array = []
			var verts := PackedVector3Array()
			var normals := PackedVector3Array()
			var tangents := PackedFloat32Array()
			var uvs := PackedVector2Array()
			var indices := PackedInt32Array()
			for slot in members.size():
				var member: int = members[slot]
				var member_mat := src.surface_get_material(member) as BaseMaterial3D
				pairs.append([member_mat.albedo_color,
					member_mat.emission * member_mat.emission_energy_multiplier,
					member_mat.roughness])
				var arrays := src.surface_get_arrays(member)
				var member_verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
				var base := verts.size()
				verts.append_array(member_verts)
				normals.append_array(arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
				var member_tangents := arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array
				if member_tangents.size() == member_verts.size() * 4:
					tangents.append_array(member_tangents)
				else:
					for i in member_verts.size():
						tangents.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				var texel := Vector2((slot + 0.5) / members.size(), 0.5)
				for i in member_verts.size():
					uvs.append(texel)
				var member_indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
				if member_indices.is_empty():
					for i in member_verts.size():
						indices.append(base + i)
				else:
					for index in member_indices:
						indices.append(base + index)
			var data := []
			data.resize(Mesh.ARRAY_MAX)
			data[Mesh.ARRAY_VERTEX] = verts
			data[Mesh.ARRAY_NORMAL] = normals
			data[Mesh.ARRAY_TANGENT] = tangents
			data[Mesh.ARRAY_TEX_UV] = uvs
			data[Mesh.ARRAY_INDEX] = indices
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
			out.surface_set_material(out.get_surface_count() - 1,
				StaticBatch.emissive_atlas_material(
					src.surface_get_material(members[0]) as BaseMaterial3D, pairs))
			continue
		var key: Variant = bucket_of.get(s)
		if key != null and merged_keys.has(key):
			if emitted.has(key):
				continue
			emitted[key] = true
			var verts := PackedVector3Array()
			var normals := PackedVector3Array()
			var tangents := PackedFloat32Array()
			var uvs := PackedVector2Array()
			var colours := PackedColorArray()
			var indices := PackedInt32Array()
			for member in buckets[key]:
				var arrays := src.surface_get_arrays(member)
				var member_verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
				var base := verts.size()
				verts.append_array(member_verts)
				normals.append_array(arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
				# Godot import generates tangents even without textures.
				var member_tangents := arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array
				if member_tangents.size() == member_verts.size() * 4:
					tangents.append_array(member_tangents)
				else:
					for i in member_verts.size():
						tangents.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				var member_uvs := arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
				for i in member_verts.size():
					uvs.append(member_uvs[i] if i < member_uvs.size() else Vector2.ZERO)
				var albedo := (src.surface_get_material(member) as BaseMaterial3D).albedo_color
				for i in member_verts.size():
					colours.append(albedo)
				var member_indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
				if member_indices.is_empty():
					for i in member_verts.size():
						indices.append(base + i)
				else:
					for index in member_indices:
						indices.append(base + index)
			var data := []
			data.resize(Mesh.ARRAY_MAX)
			data[Mesh.ARRAY_VERTEX] = verts
			data[Mesh.ARRAY_NORMAL] = normals
			data[Mesh.ARRAY_TANGENT] = tangents
			data[Mesh.ARRAY_TEX_UV] = uvs
			data[Mesh.ARRAY_COLOR] = colours
			data[Mesh.ARRAY_INDEX] = indices
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
			# Per-id duplicate (never the shared vertex_material): preserves
			# authored roughness, and see_through() may mutate its fade.
			var material := (src.surface_get_material(buckets[key][0]) as BaseMaterial3D).duplicate() as BaseMaterial3D
			material.albedo_color = Color.WHITE
			material.vertex_color_use_as_albedo = true
			out.surface_set_material(out.get_surface_count() - 1, material)
		else:
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(s))
			out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(s))
	return out

func mesh_of(id: String) -> Mesh:
	if not meshes.has(id):
		var path:="res://art/inner_environment/%s.glb"%id if id.begins_with("field_") else "res://art/models/%s.glb"%id
		var n: Node = (load(path) as PackedScene).instantiate()
		var found: Array = n.find_children("*", "MeshInstance3D", true, false)
		var collapsed: ArrayMesh = null if id.begins_with("field_") or id.contains("/") else _collapse_scatter(found)
		meshes[id] = collapsed if collapsed != null else (found[0] as MeshInstance3D).mesh
		# Wave 40: body+glow pair -> one unified surface when safe
		# (grove/flora MultiMesh patches and landmarks alike). Kit and
		# field ids keep their authored/colour-shader path untouched.
		if not id.begins_with("field_") and not id.contains("/") \
				and meshes[id] is ArrayMesh:
			var unified := StaticBatch.unify_body_glow(meshes[id])
			if unified != null:
				meshes[id] = unified
		n.free()
		if id.begins_with("field_"):
			var material:=ShaderMaterial.new()
			material.shader=preload("res://shaders/capital_species_3d.gdshader")
			(meshes[id] as Mesh).surface_set_material(0,material)
		var mesh: Mesh = meshes[id]
		var tall := mesh.get_aabb().end.y > 1.6
		for s in mesh.get_surface_count():
			var surface_material := mesh.surface_get_material(s) as BaseMaterial3D
			# Collapsed scatter already has a per-id vertex-colour material.
			# Inspect only materials that could need the shared vertex material.
			if surface_material != null and not surface_material.vertex_color_use_as_albedo \
					and _surface_has_vertex_colours(mesh, s):
				mesh.surface_set_material(s, vertex_material(tall))
		if tall:
			see_through(meshes[id])
	return meshes[id]

## ArrayMesh stores channel presence in the surface format. Reading all
## vertex/index arrays just to ask for COLOR_0 forces GPU-backed mesh
## unpack/readback on native renderers. Valid nonempty ArrayMesh surfaces
## with the colour bit set have a nonempty per-vertex colour array.
## Other mesh implementations keep the original array-based answer.
static func _surface_has_vertex_colours(mesh: Mesh, surface: int) -> bool:
	if mesh is ArrayMesh:
		return mesh.surface_get_array_len(surface)>0 and (mesh.surface_get_format(surface) & Mesh.ARRAY_FORMAT_COLOR)!=0
	var arrays := mesh.surface_get_arrays(surface)
	if arrays.size() <= Mesh.ARRAY_COLOR:
		return false
	var colours: Variant = arrays[Mesh.ARRAY_COLOR]
	return colours != null and not colours.is_empty()

## Tall things dither away when they come between the camera and the party (about 19 units off).
static func see_through(mesh: Mesh) -> void:
	for i in mesh.get_surface_count():
		var m := mesh.surface_get_material(i) as BaseMaterial3D
		if m != null:
			# Duplicate first (wave 40): unified body+glow materials are
			# content-cached and shared across prop types, so mutating
			# in place would leak the fade to short props sharing it.
			var faded := m.duplicate() as BaseMaterial3D
			faded.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			faded.distance_fade_min_distance = 14.0
			faded.distance_fade_max_distance = 18.0
			mesh.surface_set_material(i, faded)

## Roads, the river and the village square stay walkable.
func walkway(at: Vector3, margin := 0.0) -> bool:
	if Biome.road_distance(Vector2(at.x, at.z)) < 1.4 + margin or absf(at.x - Biome.river_x(at.z)) < 1.4 + margin:
		return true
	if absf(at.z - 1.2) < 1.5 + margin and at.x > -13.0 and at.x < 8.0:
		return true
	return at.x > -5.0 - margin and at.x < 5.5 + margin and at.z > -4.0 - margin and at.z < 5.0 + margin

## Tall things just south of a road would hide the party from the camera.
func hides_road(at: Vector3, height: float) -> bool:
	if height < 1.6:
		return false
	for z in [Biome.road_z(at.x, -1.0), Biome.middle_z(at.x), Biome.road_z(at.x, 1.0)]:
		if at.z > z and at.z < z + height * 1.7:
			return true
	return false

func _keep_cell(at: Vector3)->Vector2i:
	return Vector2i(floori(at.x/KEEP_CELL),floori(at.z/KEEP_CELL))
func _remember(at: Vector3)->void:
	keep.append(at)
	var key:=_keep_cell(at)
	if not keep_cells.has(key):
		keep_cells[key]=[]
	keep_cells[key].append(at)
func _open(at: Vector3, radius: float) -> bool:
	var lo:=_keep_cell(at-Vector3(radius,0,radius))
	var hi:=_keep_cell(at+Vector3(radius,0,radius))
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			for p in keep_cells.get(Vector2i(x,z),[]):
				if Vector2(p.x-at.x,p.z-at.z).length()<radius:
					return false
	return true

func _tower_ground(at: Vector3) -> bool:
	return at.x > 40.5 and at.x < 69.5 and absf(at.z) < 19.5

## Low plants: many instances, no collision, no shadow.
## Lite keeps the first 24% of spots (was 35%, then 30% in the
## QA 2026-12-21 Lite prim diet; 24% pays the prim cost of the
## Lite draw diet's wide flora patches + absorb, flora is the
## lowest visual loss per prim).
func flora(id: String, count: int, area: Rect2, lo := 0.8, hi := 1.4) -> void:
	var spots: Array[Transform3D] = []
	var tries := 0
	while spots.size() < count and tries < count * 8:
		tries += 1
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if walkway(at, -0.4) or _tower_ground(at):
			continue
		spots.append(_xform(at, rng.randf_range(lo, hi)))
	# QA 2026-12-21 Lite draw diet: Lite flora patches widen
	# 24x25 -> 48x25 (draws bind on Lite; grove trees keep the
	# tight patch, their prims bind; grove widened 2026-12-22
	# once prims stopped binding). Same spots, fewer patches
	# intersect the fixed-camera frustum per species.
	_instances(id, spots.slice(0,int(spots.size()*0.24)) if Lite.on() else spots, false, Lite.on())

## Trees and boulders: scattered in clumps, solid, never over a path or something you need to reach.
func grove(id: String, count: int, area: Rect2, lo: float, hi: float, block: float) -> void:
	var spots: Array[Transform3D] = []
	var tries := 0
	var height: float = mesh_of(id).get_aabb().end.y
	while spots.size() < count and tries < count * 30:
		tries += 1
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		var s := rng.randf_range(lo, hi)
		if walkway(at, 0.8) or _tower_ground(at) or hides_road(at, height * s) or not _open(at, 2.2 + block):
			continue
		_remember(at)
		spots.append(_xform(at, s))
		_chart(id, at)
		world._collider(at + Vector3(0, 0.5, 0), Vector3(block, 1, block) * s)
	# QA 2026-12-22 Lite draws vs 200: grove patches widen 24x25 ->
	# 48x25 on Lite like flora (prims no longer bind mainland Lite:
	# 43-67k vs 180k budget; the canvas HUD was the binding term).
	_instances(id, spots, true, Lite.on())

## Notes a tree for the world map, in its land's colour.
func _chart(id: String, at: Vector3) -> void:
	if id.ends_with("tree") or id == "willow":
		Biome.trees.append([at, Color(Biome.entry(at.x, at.z)[6]).darkened(0.45)])

func _xform(at: Vector3, s: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, rng.randf_range(-0.45, 0.45)).scaled(Vector3.ONE * s), at)

func _instances(id: String, spots: Array, shadows: bool, wide := false) -> void:
	var patch_w := 48.0 if wide else 24.0
	var patches := {}
	for t in spots:
		var key := Vector2i(floori(t.origin.x / patch_w), floori(t.origin.z / 25.0))
		if not patches.has(key):
			patches[key] = []
		patches[key].append(t)
	for key in patches:
		var centre := Vector3((key.x + 0.5) * patch_w, 0, (key.y + 0.5) * 25.0)
		# Register deterministic transforms; only nearby visual patches allocate MultiMeshes.
		world.world_stream.register_patch(centre,patches[key],mesh_of.bind(id),shadows and not Lite.on())

## One visual landmark. Keep these setters and insertion order identical to
## the eager authored path; no metadata or naming that would defeat batching.
func _place_landmark_visual(id: String, at: Vector3, s: float, yaw: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_of(id)
	mi.position = at
	mi.scale = Vector3.ONE * s
	mi.rotation.y = yaw
	if id.contains("/"):
		# Kit landmarks are local dressing: cull beyond the streamed-scenery
		# radius instead of drawing every placed kit across the whole map.
		mi.visibility_range_end = 58.0
		mi.visibility_range_end_margin = 6.0
		# Flat vertex-colour dressing: skip shadow pass (draw-call ratchet).
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif id != "great_trunk":
		# Draw-call ratchet: pre-foundry landmarks (observatory, windmill,
		# lantern strings...) get the same range cull; shadows stay, they
		# are solid structures. great_trunk is the far backdrop, exempt.
		mi.visibility_range_end = 58.0
		mi.visibility_range_end_margin = 6.0
	world.add_child(mi)
	return mi

## One placed landmark. Ordinary non-sector callers retain the existing
## visual-before-collider/keep order and return value.
func landmark(id: String, at: Vector3, s := 1.0, yaw := 0.0, block := 0.0) -> MeshInstance3D:
	var mi := _place_landmark_visual(id, at, s, yaw)
	if block > 0.0:
		world._collider(at + Vector3(0, 0.5, 0), Vector3(block, 1, block))
		_remember(at)
	return mi

## Store an immutable physical event. These value fields deliberately contain
## no Resource or Node reference; a future visual residency implementation
## must never replay these effects on mount/unmount.
func _reedmarsh_effect(kind: String, at: Vector3, size := Vector3.ZERO) -> Dictionary:
	var effect := {"kind": kind, "at": at, "size": size}
	effect.make_read_only()
	return effect

## Phase A only: eagerly draw and record the exact original 60 placements.
## Physical event order is compatibility-sensitive: positive blocks used
## landmark()'s collider and remember, THEN the plan's own remember (so the
## duplicate is intentional); negative rows remember before both arch feet.
## This order also preserves StaticBatch's scene-child indices and scatter.
func _place_reedmarsh_plan(kit: String, plan: Array, feet_offset: float) -> void:
	for row in plan:
		var id: String = kit + "/" + row[0]
		var at := Vector3(row[1], 0, row[2])
		var scale_value: float = row[3]
		var yaw: float = row[4]
		var block: float = row[5]
		var effects: Array[Dictionary] = []
		if block > 0.0:
			effects.append(_reedmarsh_effect("collider", at + Vector3(0, 0.5, 0), Vector3(block, 1, block)))
			effects.append(_reedmarsh_effect("keep", at))
		effects.append(_reedmarsh_effect("keep", at))
		if block < 0.0:
			for side in [-1.0, 1.0]:
				effects.append(_reedmarsh_effect("collider", at + Vector3(side * feet_offset, 0.5, 0), Vector3(0.6, 1, 0.9)))
		effects.make_read_only()
		var mi := _place_landmark_visual(id, at, scale_value, yaw)
		var local_bounds := mi.mesh.get_aabb()
		var record := {
			"id": id, "path": "res://art/models/%s.glb" % id,
			"at": at, "scale": scale_value, "yaw": yaw,
			"transform": mi.transform, "local_bounds": local_bounds,
			"bounds": mi.transform * local_bounds,
			"visibility_range_end": mi.visibility_range_end,
			"visibility_range_end_margin": mi.visibility_range_end_margin,
			"cast_shadow": mi.cast_shadow, "effects": effects,
		}
		record.make_read_only()
		_reedmarsh_visual_records.append(record)
		# Gameplay geometry and original keep order are independent of the draw
		# record; execute once now, never from the future visual mount path.
		for effect in effects:
			if effect["kind"] == "collider":
				world._collider(effect["at"], effect["size"])
			else:
				_remember(effect["at"])

## An arch over a road that runs north to south; its feet stay clear of the path.
func gateway(at: Vector3, s := 1.0) -> void:
	landmark("root_arch", at, s)
	for x in [-2.0, 2.0]:
		world._collider(at + Vector3(x * s, 0.5, 0), Vector3(0.7, 1, 0.7))

func _glowing(id: String, at: Vector3, color: Color, energy := 1.4, reach := 4.5, s := 1.0, block := 0.6) -> void:
	landmark(id, at, s, 0.0, block)
	world._light(at + Vector3(0, 1.4 * s, 0.5), color, energy, reach, false)

func pond(at: Vector3, radius: float) -> void:
	# the water itself is painted into the ground (Biome.PONDS)
	var pads: Array[Transform3D] = []
	for i in int(radius * 3.0):
		var a := rng.randf_range(0.0, TAU)
		var d := rng.randf_range(0.0, radius * 0.7)
		pads.append(_xform(at + Vector3(cos(a) * d, 0.04, sin(a) * d), rng.randf_range(0.6, 1.0)))
	_instances("lilypad", pads, false)
	_remember(at)

## The Bellroot itself, seen beyond the northern edge, and its roots at the village.
func _backdrop() -> void:
	for t in [[4.0, -62.0, 1.5], [62.0, -66.0, 1.2], [104.0, -60.0, 0.9]]:
		landmark("great_trunk", Vector3(t[0], -1.0, t[1]), t[2])
	landmark("great_trunk", Vector3(-20.5, -0.5, -20.5), 0.5, 0.3, 4.0)
	world._light(Vector3(-19, 3.0, -17), Color("ffd07a"), 1.6, 8.0, false)
	# a meadow shelf under the far trunks so they do not float
	world._box(Vector3(133, -0.6, -62), Vector3(330, 1, 24), world._mat(Pixel.noise_tex(Color("33485a"), "", 62), 0.3))

## Ancient trees outside the ground world's existing collision edge. Their roots
## frame the map without blocking the roads, and the backdrop borrows the same
## chunked MultiMeshes and camera fade as the rest of the forest.
func _forest_rim() -> void:
	var r := Biome.WORLD
	var dense := not Lite.on()
	var edge_rng := RandomNumberGenerator.new()
	edge_rng.seed = 6043
	var trunks: Array[Transform3D] = []
	var leaves := {"snow_tree": [], "willow": [], "blossom_tree": [], "gold_tree": []}
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var spacing := 17.0 if dense else 24.0
	for side in 4:
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var direction := (b - a).normalized()
		var outside := Vector2(direction.y, -direction.x)
		var segments := ceili(a.distance_to(b) / spacing)
		for j in segments:
			var along := a.lerp(b, (float(j) + 0.5) / segments)
			along += direction * edge_rng.randf_range(-2.0, 2.0)
			# The southern giants sit behind the camera even at the playable edge.
			var distance := 24.0 if side == 2 else 12.0
			var at := along + outside * (distance + edge_rng.randf_range(-1.0, 2.0))
			if side == 0 and [Vector2(4, -62), Vector2(62, -66), Vector2(104, -60)].any(func(t): return t.distance_to(at) < 10.5):
				continue # preserve the three original Bellroot landmark silhouettes
			var scale := edge_rng.randf_range(0.72, 1.12)
			trunks.append(Transform3D(Basis(Vector3.UP, edge_rng.randf_range(-PI, PI)).scaled(Vector3.ONE * scale), Vector3(at.x, -1.08, at.y)))
			# Short vegetation defines the nearer rim, not a foreground wall.
			var leaf: String = ["snow_tree" if along.x < 12.0 else "willow", "willow", "gold_tree", "blossom_tree"][side]
			var grove_at := along + outside * (5.4 + edge_rng.randf_range(-0.6, 1.8))
			var canopy := edge_rng.randf_range(1.16, 1.72)
			leaves[leaf].append(Transform3D(Basis(Vector3.UP, edge_rng.randf_range(-PI, PI)).scaled(Vector3.ONE * canopy), Vector3(grove_at.x, -0.82, grove_at.y)))
	_instances("great_trunk", trunks, false)
	for leaf in leaves:
		_instances(leaf, leaves[leaf], false)
	# Lower non-colliding terrain shelves ground the roots outside the painted map.
	var shelf: Material = world._mat(Pixel.noise_tex(Color("33485a"), "", 62), 0.3)
	world._box(Vector3(r.get_center().x, -1.1, r.end.y + 16.0), Vector3(r.size.x + 56.0, 1, 34.0), shelf)
	for x in [r.position.x - 12.0, r.end.x + 12.0]:
		world._box(Vector3(x, -1.1, r.get_center().y), Vector3(26.0, 1, r.size.y + 1.0), shelf)

## Home: blossom, flower beds, lantern strings and a mill pond.
func _chimecross() -> void:
	# Wren epilogue + homecoming first: their spots are remembered
	# so the groves below scatter around the placed props.
	_chimecross_wren_epilogue()
	_four_bells_homecoming()
	var area := Rect2(-23, -24, 29, 48)
	grove("blossom_tree", 16, Rect2(-23, -24, 28, 12), 0.8, 1.15, 0.7)
	grove("blossom_tree", 9, Rect2(-23, 5, 13, 19), 0.7, 1.0, 0.7)
	grove("mossy_rock", 8, area, 0.6, 1.0, 1.0)
	flora("flowers_pink", 140, area)
	flora("flowers_gold", 90, area)
	flora("flowers_blue", 70, area)
	flora("fern", 90, area)
	pond(Vector3(-11, 0, 18), 2.8)
	for at in [Vector3(-8.5, 0, 3.4), Vector3(0.0, 0, -9.5)]:
		landmark("lantern_string", at, 1.0)
		for x in [-2.0, 2.0]:
			world._collider(at + Vector3(x, 0.5, 0), Vector3(0.3, 1, 0.3))
		world._light(at + Vector3(0, 2.0, 0.4), Color("ffc98a"), 1.2, 4.5, false)
	_chimecross_story()
	_chimecross_market()
	_chimecross_picture_book()

## Warm farmland: golden and fruit boughs, a windmill, drifts of flowers.
func _orchard() -> void:
	var area := Rect2(9, -19.5, 32, 39)
	_orchard_boughs_batch2()
	_orchard_boughs_batch3()
	_orchard_boughs_batch4()
	_orchard_boughs_batch5()
	landmark("windmill", Vector3(36.5, 0, -17.0), 1.15, -0.3, 2.4)
	grove("gold_tree", 14, area, 0.75, 1.1, 0.7)
	grove("blossom_tree", 5, area, 0.7, 0.95, 0.7)
	grove("mossy_rock", 6, area, 0.6, 0.9, 1.0)
	flora("flowers_gold", 260, area, 0.9, 1.6)
	flora("flowers_pink", 70, area)
	flora("fern", 90, area)
	pond(Vector3(13, 0, 9), 2.0)
	for at in [Vector3(16, 0, -2.6), Vector3(28.5, 0, -8)]:
		landmark("lantern_string", at, 0.9, 0.0, 0.0)
	_orchard_boughs_story()

## Orchard Boughs story kit (art/models/orchard_boughs_story, docs/ORCHARD_BOUGHS_STORY_KIT.md):
## tall wind pieces north of the middle road (z~1), work pieces in southern clearings;
## cross road (x~22), windmill and pond kept clear, colliders on landmarks only.
func _orchard_boughs_story() -> void:
	landmark("orchard_boughs_story/streamer_pole_set", Vector3(14, 0, -14), 1.15, 0.1, 1.1)
	landmark("orchard_boughs_story/orchard_bell_post", Vector3(30, 0, -15), 1.2, -0.1, 0.8)
	landmark("orchard_boughs_story/windbent_sapling", Vector3(37, 0, -9), 1.15, 0.2, 0.8)
	landmark("orchard_boughs_story/kind_scarecrow", Vector3(16, 0, -8), 1.15, -0.15, 0.7)
	landmark("orchard_boughs_story/chorling_blossom_perch", Vector3(11.5, 0, -16), 1.1, 0.25, 0.9)
	landmark("orchard_boughs_story/wind_chime_post", Vector3(27, 0, -7), 1.15, 0.0, 0.6)
	landmark("orchard_boughs_story/harvest_ladder_cart", Vector3(15, 0, 6), 1.15, 0.3, 1.0)
	landmark("orchard_boughs_story/cider_press", Vector3(29, 0, 7), 1.15, -0.2, 1.0)
	landmark("orchard_boughs_story/fruit_crate_cluster", Vector3(17, 0, 13), 1.15, 0.1, 1.1)
	landmark("orchard_boughs_story/grafting_bench", Vector3(33, 0, 4), 1.15, -0.3, 0.9)
	landmark("orchard_boughs_story/harvest_basket_cluster", Vector3(11, 0, 15), 1.1, 0.4, 0.9)

## Orchard Boughs batch 2 kit (art/models/orchard_boughs_batch2,
## docs/ORCHARD_BOUGHS_BATCH2_KIT.md): [kind, x, z, scale, yaw, block].
## Festival/work row along the north edge, work pieces north-central,
## market pieces east, cozy pieces south; blossom arch straddles the
## cross road at its north end (feet colliders only, block -1).
## Middle road, cross road, pond, windmill, Barley, waystones, spawns
## and story-kit landmarks kept clear; colliders on landmarks only.
const ORCHARD_BOUGHS_BATCH2_PLAN := [
	["blossom_archway", 22.5, -18.0, 1.2, 0.0, -1.0],
	["sapling_nursery_row", 19.0, -18.5, 1.15, 0.1, 0.0],
	["apple_bobbing_tub", 26.0, -18.5, 1.15, -0.1, 0.0],
	["beehive_skep_row", 20.0, -9.5, 1.15, 0.15, 0.0],
	["pruning_tool_post", 32.5, -9.5, 1.15, -0.2, 0.0],
	["harvest_weigh_station", 40.0, -2.5, 1.15, 0.1, 0.9],
	["apple_sorting_table", 27.5, 3.5, 1.15, -0.15, 0.0],
	["pie_cooling_rack", 20.0, 8.0, 1.15, 0.1, 0.0],
	["windfall_wheelbarrow", 10.0, 11.5, 1.1, 0.3, 0.0],
	["cider_barrel_stand", 15.5, 18.0, 1.15, -0.1, 0.0],
	["chorling_song_swing", 19.5, 18.5, 1.15, 0.0, 0.9],
	["fox_offering_stump", 40.0, 13.0, 1.15, -0.25, 0.0],
]

func _orchard_boughs_batch2() -> void:
	for row in ORCHARD_BOUGHS_BATCH2_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("orchard_boughs_batch2/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Blossom arch: colliders on the two feet only
			# (half-width 1.81 m at scale 1.2, yaw 0); the cross
			# road stays walkable underneath.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.45, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Orchard Boughs batch 3 kit (art/models/orchard_boughs_batch3,
## docs/ORCHARD_BOUGHS_BATCH3.md): lean harvest/festival dressing.
## Tall pieces north (festival arch, owl perch, moss bells, ribbon
## pole, chapter-light stand, fox post), cozy pieces south (picnic,
## seed exchange, Chorling perch ring, drying rack, flower steps,
## hammock); middle road, cross road, pond, windmill, Barley,
## waystones, spawns and story/batch2 landmarks kept clear;
## colliders on landmarks only (festival arch feet only so the
## walk-under stays open, chapter-light stand + hammock solid);
## kit landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const ORCHARD_BOUGHS_BATCH3_PLAN := [
	["harvest_festival_arch", 20.0, -15.0, 1.2, 0.0, -1.0],
	["owl_whisper_perch", 30.0, -18.5, 1.15, -0.1, 0.0],
	["moss_bell_quiet_corner", 9.5, -10.0, 1.15, 0.1, 0.0],
	["ribbon_dance_pole", 40.5, -6.0, 1.15, -0.1, 0.0],
	["chapter_light_lantern_stand", 33.5, -6.0, 1.2, 0.0, 0.7],
	["fox_whisper_trail_post", 9.5, -5.5, 1.15, 0.15, 0.0],
	["harvest_picnic_blanket", 10.0, 8.0, 1.15, -0.1, 0.0],
	["seed_packet_exchange_stand", 19.0, 5.0, 1.15, 0.1, 0.0],
	["chorling_open_perch_ring", 20.5, 12.0, 1.15, 0.0, 0.0],
	["fruit_garland_drying_rack", 27.0, 12.5, 1.15, -0.15, 0.0],
	["pollinator_flower_steps", 31.0, 14.0, 1.15, 0.1, 0.0],
	["apple_shade_hammock", 37.0, 14.0, 1.15, -0.1, 0.9],
]

func _orchard_boughs_batch3() -> void:
	for row in ORCHARD_BOUGHS_BATCH3_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("orchard_boughs_batch3/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Festival arch: colliders on the two feet only
			# (feet at x +-1.15 m, scale 1.2, yaw 0); the
			# walk-under stays open.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.38, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Orchard Boughs batch 4 kit (art/models/orchard_boughs_batch4,
## docs/ORCHARD_BOUGHS_BATCH4.md): lean whisper-chain/cabal dressing
## in the remaining orchard gaps (orchard is saturated; spots keep
## >3 m from story/batch2/batch3 landmarks, NPCs, pond, windmill
## and waystones). Tall pieces north (moss-bell arch, chalk
## gatepost, ring-of-ears post, lantern tree, Chorling ring, tea
## stall), low whisper stones mid/south (frog, salamander, turtle,
## rat post, sundial, rain barrel); middle road, cross road, pond,
## windmill and spawns kept clear; colliders on landmarks only
## (moss-bell arch feet only so the walk-under stays open, lantern
## tree + tea stall solid); kit landmarks cull 58m/shadow-off in
## landmark(), no new lights. Rows: [kind, x, z, scale, yaw,
## collider block (0 = none, -1 = arch feet only)].
const ORCHARD_BOUGHS_BATCH4_PLAN := [
	["quiet_chorus_moss_bell_arch", 26.5, -14.75, 1.15, 0.0, -1.0],
	["hollow_hand_chalk_gatepost", 40.5, -15.5, 1.15, -0.1, 0.0],
	["listeners_ring_ear_post", 15.5, -18.5, 1.15, 0.1, 0.0],
	["chapter_light_lantern_tree", 36.75, -13.5, 1.2, 0.0, 0.7],
	["chorling_blossom_ring_perch", 15.0, -11.0, 1.15, 0.1, 0.0],
	["blossom_tea_stall", 40.5, -9.5, 1.15, -0.1, 0.9],
	["frog_whisper_pond_stone", 10.25, -2.5, 1.15, 0.15, 0.0],
	["salamander_whisper_warm_stone", 29.25, -4.75, 1.15, -0.1, 0.0],
	["turtle_whisper_sun_stone", 16.75, 9.0, 1.15, 0.1, 0.0],
	["rat_whisper_message_post", 31.75, 9.0, 1.15, -0.1, 0.0],
	["blossom_sundial", 25.75, 18.5, 1.15, 0.0, 0.0],
	["orchard_rain_barrel", 35.75, 18.5, 1.15, -0.1, 0.0],
]

func _orchard_boughs_batch4() -> void:
	for row in ORCHARD_BOUGHS_BATCH4_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("orchard_boughs_batch4/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Moss-bell arch: colliders on the two feet only
			# (feet at x +-0.85 m, scale 1.15, yaw 0); the
			# walk-under stays open.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 0.98, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Orchard Boughs batch 5 kit (art/models/orchard_boughs_batch5,
## docs/ORCHARD_BOUGHS_BATCH5.md): lean wind-and-harvest dressing
## in the last orchard gaps (spots keep >3 m from story/batch2/
## batch3/batch4 landmarks, NPCs, pond, windmill and waystones;
## soft points >2.5 m except one fruit tree at exactly 2.5 m
## from the lantern pole, asserted by the placement smoke). Tall
## wind pieces north (chime arch, moss-bell windbreak, chalk
## fence, ring-of-ears gate, Chorling ring), low windfall benches
## mid, harvest pieces south; middle road, cross road, pond,
## windmill and spawns kept clear; colliders on landmarks only
## (chime arch feet only so the walk-under stays open, chapter
## lantern pole solid); kit landmarks cull 58m/shadow-off in
## landmark(), no new lights. Rows: [kind, x, z, scale, yaw,
## collider block (0 = none, -1 = arch feet only)].
const ORCHARD_BOUGHS_BATCH5_PLAN := [
	["wind_chime_harvest_arch", 37.0, -5.25, 1.15, 0.0, -1.0],
	["moss_bell_windbreak_row", 9.5, -13.25, 1.1, 0.1, 0.0],
	["chalk_hand_windbreak_fence", 9.5, -18.5, 1.1, 0.1, 0.0],
	["ring_of_ears_harvest_gate", 39.5, -18.5, 1.1, -0.1, 0.0],
	["chorling_wind_song_ring", 12.5, -5.75, 1.15, 0.1, 0.0],
	["frog_windfall_pool_bench", 36.25, 3.0, 1.1, 0.1, 0.0],
	["rat_windfall_sorting_bench", 14.0, 2.25, 1.1, 0.1, 0.0],
	["owl_wind_vane_perch", 36.75, 6.5, 1.15, -0.1, 0.0],
	["salamander_cider_warmth_stone", 40.5, 7.5, 1.1, -0.1, 0.0],
	["fox_streamer_trail_shrine", 26.5, 9.5, 1.1, 0.1, 0.0],
	["turtle_harvest_basket_rest", 21.0, 15.5, 1.1, -0.1, 0.0],
	["chapter_light_wind_lantern_pole", 13.0, 12.5, 1.15, -0.1, 0.7],
]

func _orchard_boughs_batch5() -> void:
	for row in ORCHARD_BOUGHS_BATCH5_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("orchard_boughs_batch5/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Chime arch: colliders on the two feet only
			# (feet at x +-1.02 m, scale 1.15, yaw 0); the
			# walk-under stays open.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.17, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Glowing fungal wetland under willows, laced with sap pools and root arches.
func _roots() -> void:
	var area := Rect2(-23, 25.5, 98, 24)
	gateway(Vector3(22, 0, 24.5), 1.2)
	gateway(Vector3(22, 0, 44.0), 1.0)
	for p in [[-15, 31, 2.6], [4, 44, 3.2], [31, 45, 2.4], [44, 28, 3.0], [68, 33, 2.6], [-2, 29, 1.8]]:
		pond(Vector3(p[0], 0, p[1]), p[2])
	_weeping_roots_batch2()
	_weeping_roots_batch3()
	_weeping_roots_batch4()
	_weeping_roots_batch5()
	_weeping_roots_batch6()
	_weeping_roots_batch7()
	grove("willow", 22, area, 0.75, 1.15, 0.8)
	grove("shroom_violet", 16, area, 0.7, 1.5, 0.7)
	grove("shroom_teal", 14, area, 0.7, 1.4, 0.7)
	grove("shroom_amber", 8, area, 0.8, 1.2, 0.6)
	flora("shroom_teal_small", 90, area, 0.18, 0.38)
	flora("shroom_violet_small", 90, area, 0.18, 0.38)
	flora("fern", 420, area, 0.9, 1.8)
	flora("flowers_blue", 150, area)
	for at in [Vector3(-12, 0, 33), Vector3(17, 0, 40), Vector3(35, 0, 32), Vector3(58, 0, 40), Vector3(71, 0, 29)]:
		world._light(at + Vector3(0, 1.6, 0), Color("68ffd0"), 1.3, 7.0, false)
	_weeping_roots_story()

## Weeping Roots story kit (art/models/weeping_roots_story, docs/WEEPING_ROOTS_STORY_KIT.md):
## tall landmarks north of the z~36 road so they never hide it from the camera,
## low rain pieces south of it; cross road (x~22) and ponds kept clear.
func _weeping_roots_story() -> void:
	landmark("weeping_roots_story/morel_shelter", Vector3(12, 0, 29), 1.2, 0.1, 1.4)
	landmark("weeping_roots_story/wet_root_arch", Vector3(38, 0, 29), 1.15, -0.15, 1.4)
	landmark("weeping_roots_story/old_root_doorframe", Vector3(58, 0, 29), 1.2, 0.0, 1.3)
	landmark("weeping_roots_story/chorling_rain_perch", Vector3(72, 0, 29), 1.15, -0.2, 0.9)
	landmark("weeping_roots_story/rain_chain_post", Vector3(-8, 0, 31), 1.15, 0.2, 0.6)
	landmark("weeping_roots_story/rain_chain_post", Vector3(48, 0, 31), 1.1, -0.3, 0.6)
	_glowing("weeping_roots_story/root_lantern_post", Vector3(16, 0, 30), Color("ffc98a"), 1.2, 5.0, 1.15, 0.6)
	_glowing("weeping_roots_story/root_lantern_post", Vector3(64, 0, 29), Color("ffc98a"), 1.2, 5.0, 1.1, 0.6)
	landmark("weeping_roots_story/drip_basin_cluster", Vector3(-4, 0, 42), 1.15, 0.3, 0.9)
	landmark("weeping_roots_story/mushroom_umbrella_cluster", Vector3(-14, 0, 41), 1.15, -0.1, 1.0)
	landmark("weeping_roots_story/root_bench_moss", Vector3(10, 0, 42), 1.15, 0.15, 0.9)
	landmark("weeping_roots_story/sap_pool_rim", Vector3(27, 0, 42), 1.15, 0.0, 0.9)
	landmark("weeping_roots_story/rain_barrel_set", Vector3(52, 0, 42), 1.15, -0.2, 1.0)

## Weeping Roots batch 2 kit (art/models/weeping_roots_batch2,
## docs/WEEPING_ROOTS_BATCH2_KIT.md): cozy rain-village dressing around
## the story kit. Tall pieces north of the z~36 road, low/cozy pieces
## south of it far enough to never hide it from the authored camera;
## cross road (x~22), ponds, waystone, gateways, rainwick NPCs,
## Chorling spots, murmurs, sluice/cache/tablet and story-kit props
## kept clear. Placed before the groves so trees/shrooms avoid the
## props. Colliders on landmarks only (cellar hatch, Chorling swing
## solid; drip arch + root bridge feet only, walk-through open).
## Kit landmarks cull at 58 m, shared vertex-colour material, shadow
## off, no new lights: 12 draw calls only near the region (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH2_PLAN := [
	["root_hollow_reading_nook", -19.0, 28.5, 1.2, 0.1, 0.0],
	["moss_lantern_row", -11.0, 28.0, 1.15, -0.1, 0.0],
	["bark_message_board", 2.0, 28.0, 1.15, 0.05, 0.0],
	["drip_curtain_arch", 8.5, 28.5, 1.2, 0.0, -1.0],
	["rain_gauge_totem", 33.0, 28.5, 1.15, -0.1, 0.0],
	["root_cellar_hatch", 55.0, 28.0, 1.15, 0.1, 1.0],
	["puddle_mirror_stones", -13.0, 45.0, 1.15, 0.2, 0.0],
	["leaf_canopy_bench", -6.0, 45.5, 1.15, -0.1, 0.0],
	["spore_lamp_cluster", 14.0, 45.0, 1.15, 0.15, 0.0],
	["root_bridge_mini_span", 28.0, 46.0, 1.15, 0.0, -1.0],
	["fern_planter_row", 34.5, 47.5, 1.15, -0.15, 0.0],
	["chorling_rain_swing", 63.0, 44.5, 1.15, -0.1, 0.9],
]

func _weeping_roots_batch2() -> void:
	for row in WEEPING_ROOTS_BATCH2_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("weeping_roots_batch2/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Arch/bridge: colliders on the two feet only
			# (half-width ~1.85 m at scale 1.15-1.2, yaw 0);
			# the walk-through stays open.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.45, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Weeping Roots batch 3 kit (art/models/weeping_roots_batch3,
## docs/WEEPING_ROOTS_BATCH3_KIT.md): root-hollow set dressing in
## the clearings batch 2/story left: tea nook + rat post burrow +
## signpost on the north side (z 27-32.5, north of the z~36-38
## road), salamander stones + dew basin + whisper hollow low in
## the south clearings, lantern row / cushion bench / glowcaps /
## plank gate / Chorling perch swing on the far south row z 47.5
## (far enough south to never hide the road). Cross road (x~22),
## ponds, waystone, gateways, rainwick NPCs, Chorling spots,
## murmurs, sluice/cache/tablet and story/batch2 props kept clear
## (>=3.4 m). Placed before the groves so trees/shrooms avoid the
## props. Colliders on landmarks only (tea nook, shrine, bench,
## Chorling swing solid; plank gate feet only, walk-through open).
## Kit landmarks cull at 58 m, shared vertex-colour material,
## shadow off, no new lights: 12 draw calls only near the region.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH3_PLAN := [
	["root_arch_tea_nook", 42.0, 32.5, 1.15, 0.1, 0.9],
	["salamander_basking_stones", 58.0, 41.0, 1.15, -0.1, 0.0],
	["rat_post_burrow_mouth", 30.0, 32.5, 1.15, 0.05, 0.0],
	["hollow_root_lantern_row", 0.0, 47.5, 1.15, 0.0, 0.0],
	["moss_bell_root_shrine", 48.0, 27.0, 1.15, -0.1, 0.7],
	["dew_pool_basin", -9.0, 42.5, 1.15, 0.15, 0.0],
	["root_cushion_bench", 18.0, 47.5, 1.15, -0.1, 0.9],
	["chorling_root_perch_swing", 56.0, 47.5, 1.15, 0.1, 0.9],
	["whisper_reed_hollow", -20.5, 40.5, 1.1, 0.1, 0.0],
	["bark_signpost_blank", 61.0, 32.5, 1.15, -0.15, 0.0],
	["glowcap_root_cluster", 8.5, 47.5, 1.15, 0.1, 0.0],
	["root_bridge_plank_gate", 47.0, 47.5, 1.15, 0.0, -1.0],
]

func _weeping_roots_batch3() -> void:
	_place_plan("weeping_roots_batch3", WEEPING_ROOTS_BATCH3_PLAN)

## Weeping Roots batch 4 kit (art/models/weeping_roots_batch4,
## docs/WEEPING_ROOTS_BATCH4_KIT.md): whisper-chain and cabal-clue
## dressing in the clearings story/batch2/batch3 left. Tall pieces
## north of the z~36-38.8 road (moss bell bower, chapter-light
## stand, chalk hand board) or on the far south row z 47.5 (Chorling
## berry ring, drip harp, dewberry trellis) so they never hide the
## road; low/cozy pieces (turtle nook, rat sorting table north;
## salamander bath, ring-of-ears stone, listening bench, glowcap
## stall south) clear of cross road (x~22), ponds, waystone,
## gateways, rainwick NPCs, Chorling spots, murmurs, sluice/cache/
## tablet and story/batch2/batch3 props (>=3.4 m). Placed before
## the groves so trees/shrooms avoid the props. Colliders on
## landmarks only (chapter-light stand, listening bench, Chorling
## ring, market stall solid; moss bell bower + drip harp feet only,
## walk-through open). Kit landmarks cull at 58 m, shared
## vertex-colour material, shadow off, no new lights: 12 draw
## calls only near the region.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH4_PLAN := [
	["moss_bell_root_bower", -15.5, 27.5, 1.15, 0.0, -1.0],
	["turtle_tide_letter_nook", -4.5, 32.5, 1.15, 0.1, 0.0],
	["chapter_light_root_stand", 5.5, 32.0, 1.2, 0.0, 0.7],
	["rat_post_sorting_table", 36.0, 32.5, 1.15, -0.1, 0.0],
	["chalk_hand_root_board", 69.0, 27.5, 1.15, -0.15, 0.0],
	["salamander_steam_bath", 0.0, 43.0, 1.15, 0.1, 0.0],
	["ring_of_ears_seal_stone", 66.0, 43.5, 1.15, -0.1, 0.0],
	["chorling_berry_ring_perch", 42.0, 47.5, 1.15, 0.0, 0.9],
	["whisper_listening_bench", 51.0, 47.5, 1.15, -0.1, 0.9],
	["drip_harp_root_frame", 24.0, 47.5, 1.15, 0.0, -1.0],
	["glowcap_market_stall", -19.0, 47.0, 1.15, 0.1, 0.9],
	["dewberry_root_trellis", 60.0, 47.5, 1.15, -0.1, 0.0],
]

func _weeping_roots_batch4() -> void:
	_place_plan("weeping_roots_batch4", WEEPING_ROOTS_BATCH4_PLAN)

## --- Weeping Roots batch 5 (foundry slice A, 2026-12-19 06:00) ---
## Weeping Roots batch 5 kit (art/models/weeping_roots_batch5,
## docs/WEEPING_ROOTS_BATCH5_KIT.md): whisper-chain and cabal-clue
## dressing in the clearings story/batch2/batch3/batch4 left. Tall
## pieces north of the z~36-38.8 road (frog steps, owl roost, moss
## bell frame, chalk shelter, ring-of-ears shrine, Chorling dew
## ring, chapter-light lantern tree) or on the far south row
## z 47.5 (tea cart, glowcap library) so they never hide the road;
## low/cozy pieces (turtle bench, fox nook, drip basin) south clear
## of cross road (x~22), ponds, waystone, gateways, rainwick NPCs,
## Chorling spots, murmurs, sluice/cache/tablet and
## story/batch2/batch3/batch4 props (>=3.4 m). Placed before the
## groves so trees/shrooms avoid the props. Colliders on landmarks
## only (chapter-light tree, turtle bench, Chorling ring, tea cart
## solid; moss bell frame feet only, walk-through open). Kit
## landmarks cull at 58 m, shared vertex-colour material, shadow
## off, no new lights: 12 draw calls only near the region.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH5_PLAN := [
	["frog_whisper_rain_steps", -6.0, 27.5, 1.15, 0.1, 0.0],
	["owl_whisper_roost_post", 29.0, 28.5, 1.15, -0.1, 0.0],
	["moss_bell_rain_chain_frame", -20.0, 32.5, 1.15, 0.0, -1.0],
	["chalk_hand_rain_shelter", 1.0, 32.5, 1.15, 0.05, 0.0],
	["ring_of_ears_rain_shrine", 10.5, 32.5, 1.15, -0.1, 0.0],
	["chorling_dew_ring_stand", 56.0, 32.5, 1.15, 0.0, 0.9],
	["chapter_light_rain_lantern_tree", 72.0, 32.5, 1.2, -0.1, 0.7],
	["turtle_rain_shelter_bench", 33.0, 42.5, 1.15, 0.1, 0.9],
	["fox_whisper_fern_nook", 48.0, 40.5, 1.15, -0.1, 0.0],
	["rain_chain_drip_basin", 73.0, 42.5, 1.15, 0.1, 0.0],
	["root_tea_rain_cart", -10.0, 47.5, 1.15, 0.1, 0.9],
	["glowcap_rain_library", 67.0, 47.5, 1.15, -0.1, 0.0],
]

func _weeping_roots_batch5() -> void:
	_place_plan("weeping_roots_batch5", WEEPING_ROOTS_BATCH5_PLAN)
## --- end Weeping Roots batch 5 ---

## --- Weeping Roots batch 6 (foundry slice A, 2026-12-19 10:00) ---
## Weeping Roots batch 6 kit (art/models/weeping_roots_batch6,
## docs/WEEPING_ROOTS_BATCH6.md): lean rain/root whisper-chain and
## cabal-clue dressing in the clearings story/batch2-5 left. Tall
## pieces north of the z~36-38.8 road (owl roost, moss bell steps,
## chalk cairn, ring-of-ears well, Chorling ring, chapter-light
## arch) or on the far south row (Morel tea stand z 47.5) so they
## never hide the road; low/cozy pieces (frog log, salamander
## slab, turtle spiral, fox hollow, rat bench) south clear of
## cross road (x~22), ponds, waystone, gateways, rainwick NPCs,
## Chorling spots, murmurs, sluice/cache/tablet and
## story/batch2-5 props (>=3.1 m, placement smoke). Placed before
## the groves so trees/shrooms avoid the props. Colliders on
## landmarks only (moss bell steps, ring well, Chorling ring,
## Morel stand solid; chapter-light arch feet only, walk-through
## open). Kit landmarks cull at 58 m, shared vertex-colour
## material, shadow off, no new lights: 12 draw calls only near
## the region. Rows: [kind, x, z, scale, yaw, collider block
## (0 = none, -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH6_PLAN := [
	["frog_puddle_chorus_log", -17.0, 39.5, 1.15, 0.1, 0.0],
	["owl_root_roost_ladder", -11.5, 32.5, 1.15, -0.1, 0.0],
	["salamander_warm_root_slab", 7.5, 39.5, 1.15, 0.1, 0.0],
	["fox_fern_letter_hollow", 49.0, 44.0, 1.15, -0.1, 0.0],
	["rat_rain_post_bench", 54.5, 44.5, 1.15, 0.1, 0.0],
	["turtle_moss_herb_spiral", 43.0, 40.5, 1.15, -0.1, 0.0],
	["moss_bell_rain_steps", 14.5, 34.5, 1.15, 0.0, 0.9],
	["chalk_hand_root_cairn", 33.5, 34.5, 1.15, -0.1, 0.0],
	["ring_of_ears_drip_well", 51.0, 33.0, 1.15, 0.1, 0.9],
	["chorling_rain_song_ring", 64.5, 34.5, 1.15, -0.1, 0.9],
	["chapter_light_drip_arch", 5.0, 27.0, 1.15, 0.0, -1.0],
	["morel_spore_tea_stand", 71.5, 47.5, 1.15, -0.1, 0.9],
]

func _weeping_roots_batch6() -> void:
	_place_plan("weeping_roots_batch6", WEEPING_ROOTS_BATCH6_PLAN)
## --- end Weeping Roots batch 6 ---

## --- Weeping Roots batch 7 (foundry slice A, 2026-12-19 12:00) ---
## Weeping Roots batch 7 kit (art/models/weeping_roots_batch7,
## docs/WEEPING_ROOTS_BATCH7.md): lean rain-soaked rootside depth
## in the clearings story/batch2-6 left. Tall pieces north of the
## z~36-38.8 road (root arch drip chimes, moss bell post pair,
## lantern root cradle, Chorling rain bough perch) or far south
## (hollow log shelter, blank waymarker, root bridge span) so they
## never hide the road; low/cozy pieces (rain mirror circle,
## salamander ember shelf, barrel row, fern crowns, stepping
## discs) south clear of cross road (x~22), ponds, waystone,
## gateways, rainwick NPCs, Chorling spots, murmurs,
## sluice/cache/tablet and story/batch2-6 props (>=3.0 m,
## placement smoke). Placed before the groves so trees/shrooms
## avoid the props. Colliders on landmarks only (moss bell post
## pair, barrel row, hollow log shelter, lantern cradle,
## Chorling perch solid; root arch + bridge feet only,
## walk-through open, Chorling perch never caged). Kit landmarks
## cull at 58 m, shared vertex-colour material, shadow off, no
## new lights: 12 draw calls only near the region. Rows:
## [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WEEPING_ROOTS_BATCH7_PLAN := [
	["root_arch_drip_chimes", 40.5, 27.0, 1.15, 0.1, -1.0],
	["rain_mirror_stone_circle", -6.0, 39.5, 1.15, -0.1, 0.0],
	["moss_bell_post_pair", 45.5, 33.5, 1.15, 0.0, 0.9],
	["salamander_ember_rain_shelf", 22.5, 39.5, 1.15, 0.1, 0.0],
	["root_gutter_barrel_row", 30.0, 41.5, 1.15, -0.1, 0.9],
	["root_bridge_plank_span", 12.0, 47.5, 1.15, 0.1, -1.0],
	["dripping_fern_crown_cluster", 7.5, 44.0, 1.15, -0.1, 0.0],
	["hollow_log_rain_shelter", 58.0, 44.5, 1.15, 0.1, 0.9],
	["stepping_root_disc_path", 61.5, 41.5, 1.15, -0.1, 0.0],
	["lantern_root_cradle", 39.0, 35.0, 1.15, 0.0, 0.9],
	["chorling_rain_bough_perch", 58.5, 34.5, 1.15, -0.1, 0.9],
	["blank_root_waymarker", -15.5, 47.5, 1.15, 0.1, 0.0],
]

func _weeping_roots_batch7() -> void:
	_place_plan("weeping_roots_batch7", WEEPING_ROOTS_BATCH7_PLAN)
## --- end Weeping Roots batch 7 ---

## Fogwood batch 3 kit (art/models/fogwood_batch3, docs/FOGWOOD_BATCH3_KIT.md):
## cozy fog/pond/frog dressing complementing wave1/wave2. Tall pieces
## (dew gate, reading nook, spore cluster, moss bell arch, mist frame,
## open Chorling perch) on the north row z~-46..-47.5, north of the
## z~-36 road so they never hide it from the authored camera; low
## pieces (puddle basin, signpost, tea table, frog choir, reeds,
## buoy post) on the south row z~-24..-28, south of the road and
## clear of the cross road (x~22-24), pond (48,-45), spirit lanterns
## and wave1/wave2/habitat/icon props (>=3.8 m). Colliders per
## kit guidance: arch/frame/gate/perch feet only (walk-through open,
## perch never caged), reading nook solid, rest walk-through.
## Kit landmarks cull at 58 m, shared vertex-colour material, shadow
## off, no new lights: 12 draw calls only near Fogwood (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const FOGWOOD_BATCH3_PLAN := [
	["dew_web_gate", 11.5, -46.0, 1.2, 0.1, -1.0],
	["hollow_log_reading_nook", 24.5, -47.5, 1.15, -0.1, 1.2],
	["spore_glow_cluster", 31.0, -47.5, 1.15, 0.15, 0.0],
	["moss_bell_arch", 40.0, -47.5, 1.2, 0.0, -1.0],
	["mist_curtain_frame", 52.5, -47.5, 1.2, -0.05, -1.0],
	["chorling_fog_perch", 71.0, -46.5, 1.15, -0.15, -1.0],
	["puddle_mirror_basin", 20.5, -26.5, 1.15, 0.2, 0.0],
	["old_signpost_moss", 28.0, -24.0, 1.15, -0.1, 0.0],
	["toadstool_tea_table", 33.0, -27.0, 1.15, 0.1, 0.0],
	["frog_choir_stones", 43.0, -27.5, 1.2, -0.1, 0.0],
	["whisper_reed_cluster", 51.0, -27.8, 1.15, 0.15, 0.0],
	["fog_lantern_buoy_post", 65.0, -27.5, 1.15, -0.2, 0.0],
]

func _fogwood_batch3() -> void:
	for row in FOGWOOD_BATCH3_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("fogwood_batch3/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Arch/frame/gate/perch: colliders on the two feet only
			# (half-width ~1.85 m at scale 1.15-1.2, yaw ~0);
			# the walk-through stays open.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.45, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## A hush of pale willows, spirit lanterns and violet mushrooms.
func _fogwood() -> void:
	var area := Rect2(9, -49.5, 66, 29)
	gateway(Vector3(22, 0, -22.0), 1.1)
	for at in [Vector3(19.5, 0, -33.8), Vector3(24.8, 0, -38.2), Vector3(35, 0, -34), Vector3(44, 0, -38.4), Vector3(53, 0, -33.8), Vector3(61, 0, -38.2), Vector3(72, 0, -34), Vector3(57, 0, -45), Vector3(70, 0, -41)]:
		_glowing("spirit_lantern", at, Color("9ae8ff"), 1.3, 5.0)
	grove("willow", 14, area, 0.8, 1.2, 0.8)
	grove("shroom_violet", 12, area, 0.8, 1.8, 0.7)
	grove("mossy_rock", 12, area, 0.7, 1.3, 1.0)
	flora("fern", 170, area, 0.8, 1.4)
	flora("flowers_blue", 160, area)
	flora("shroom_violet_small", 80, area, 0.15, 0.3)
	pond(Vector3(48, 0, -45), 2.8)
	# Batch 3 after the groves: remembering its spots earlier shifts
	# the shared scatter RNG and drops a tree on a creature at (132,-8).
	_fogwood_batch3()
	_fogwood_wave1(area)
	_fogwood_wave2(area)

## Fogwood wave 2 kit (art/models/fogwood_wave2, docs/FOGWOOD_CHIMECROSS_KITS.md).
## Tall landmarks sit north of the trail (away from the camera); colliders on landmarks only.
func _fogwood_wave2(area: Rect2) -> void:
	landmark("fogwood_wave2/veiled_chime_shrine", Vector3(48, 0, -47.5), 1.25, 0.0, 1.1)
	landmark("fogwood_wave2/wick_lantern_workbench", Vector3(27, 0, -30.5), 1.2, 0.15, 1.0)
	landmark("fogwood_wave2/quiet_bell_moss", Vector3(63, 0, -45), 1.2, -0.2, 0.8)
	landmark("fogwood_wave2/senderless_letter_post", Vector3(38, 0, -30.8), 1.15, 0.1, 0.5)
	landmark("fogwood_wave2/spiderweb_arch", Vector3(16, 0, -43), 1.2, 0.3, 1.3)
	landmark("fogwood_wave2/drowned_signpost", Vector3(56, 0, -30.5), 1.2, -0.15, 0.5)
	landmark("fogwood_wave2/fog_brazier", Vector3(33, 0, -44), 1.2, 0.0, 0.7)
	landmark("fogwood_wave2/fog_brazier", Vector3(69, 0, -31), 1.1, 0.4, 0.7)
	flora("fogwood_wave2/mushroom_ring", 14, area, 1.0, 1.4)
	flora("fogwood_wave2/footprint_stones", 10, Rect2(14, -40, 56, 12), 1.1, 1.3)

## Chimecross story kit (art/models/chimecross_story): garden wall, Rain Bell, inn mailbox.
## Wall pieces dress the west/north garden edge; the gate stands open, roads/square clear.
func _chimecross_story() -> void:
	landmark("chimecross_story/garden_wall_gate", Vector3(-19.5, 0, -15), 1.2, 0.0, 1.6)
	landmark("chimecross_story/garden_wall_segment", Vector3(-19.5, 0, -19.5), 1.2, 0.0, 1.4)
	landmark("chimecross_story/garden_wall_segment", Vector3(-14.5, 0, -20.5), 1.2, 0.0, 1.4)
	landmark("chimecross_story/garden_wall_segment", Vector3(-9.5, 0, -20.5), 1.2, 0.0, 1.4)
	landmark("chimecross_story/rain_bell_shrine", Vector3(-17, 0, 11), 1.25, 0.2, 1.1)
	landmark("chimecross_story/inn_mailbox", Vector3(-7.5, 0, -6.5), 1.2, 0.1, 0.5)
	landmark("chimecross_story/chime_lantern_post", Vector3(-12, 0, -3), 1.2, 0.0, 0.4)
	landmark("chimecross_story/chime_lantern_post", Vector3(3, 0, -15), 1.2, -0.3, 0.4)
	landmark("chimecross_story/sluice_gate", Vector3(-16.5, 0, 18.5), 1.2, 0.4, 1.2)
	landmark("chimecross_story/route_map_table", Vector3(-9, 0, 7.5), 1.15, 0.15, 0.9)
	grove("chimecross_story/dewberry_bush", 8, Rect2(-22, -12, 18, 30), 1.0, 1.3, 0.6)
	flora("chimecross_story/cracked_earth_mound", 12, Rect2(-6, 10, 12, 12), 1.0, 1.35)

## Chimecross Market & Harvest kit (art/models/chimecross_market,
## docs/CHIMECROSS_MARKET_KIT.md): market green south/west of the cobbled
## square, harvest pieces by the north garden wall. Stall/jam/flower
## carts ring the green off the road line (middle road z~1.2, west cobble
## path z~1.2), pepper arch at the green's west entrance, lantern poles
## on the south way out, well at the green's south-east edge, bread oven
## behind the square by the north houses, rain barrel under the south-west
## cottage eave, notice board on the west path's north side, Chorling
## perch out of the walkway, harvest cart + scarecrow toward the garden
## plots. Spawn/square centre, bell post, gates, houses, NPC routes
## (farmer/brewer/merchant/gatherer) and existing story props stay clear;
## colliders on landmarks only, arch/poles collide on feet only.
## Kit landmarks cull at 58 m, shared vertex-colour material, no new
## lights: 12 draw calls only near the village (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const CHIMECROSS_MARKET_PLAN := [
	["bell_pepper_garland_arch", -5.5, 5.2, 1.15, 0.0, -1.0],
	["market_stall_canopy_crates", -7.0, 10.5, 1.15, 0.25, 1.6],
	["dewberry_jam_stand", -11.5, 5.0, 1.15, -0.2, 1.4],
	["flower_cart_umbrella", 4.9, 7.8, 1.15, -0.3, 1.4],
	["lantern_string_market_poles", 0.5, 10.8, 1.15, 0.0, -1.0],
	["village_well_bucket", 3.8, 11.8, 1.15, 0.1, 1.3],
	["bread_oven_outdoor", -4.2, -9.6, 1.15, 0.0, 1.4],
	["rain_barrel_gutter_spout", -15.0, 10.8, 1.1, 0.15, 0.9],
	["notice_board_blank_ribbons", -11.0, -1.1, 1.1, 0.1, 0.7],
	["chorling_market_perch", -2.5, 12.2, 1.1, -0.15, 0.9],
	["harvest_cart_wheelbarrow", -11.5, -13.8, 1.15, 0.3, 1.2],
	["harvest_scarecrow_friendly", -17.0, -12.8, 1.15, -0.1, 0.8],
]

func _chimecross_market() -> void:
	for row in CHIMECROSS_MARKET_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("chimecross_market/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		if block < 0.0:
			# Arch / lantern poles: colliders on the two feet only.
			var feet: float = 1.45 if row[0] == "bell_pepper_garland_arch" else 1.7
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * feet, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Picture Book kit (art/models/picture_book, docs/PICTURE_BOOK.md):
## cozy story circle on the grass just south of the Chimecross south
## wall / Roots Gate, south-east of the market green (the walled
## village is full: market, houses, NPC routes). Story rug at the
## centre (-1.2, 21.2), the other eleven props in an ellipse ring
## (rx 5.6, rz 5.0) angled in toward it, tall pieces on the north /
## east / west arc so they never hide the circle from the camera,
## low seats and the book stack on the south arc. Clear of the
## middle road (z~1.2), market rows, spawn/square, south gate lane
## (x~-8.1), pond (-11, 18), river and fallen-log gate (7.5, 20).
## Pages stay blank / cozy motifs; the Chorling perch is open,
## never caged. Colliders on landmarks only (docs/PICTURE_BOOK.md);
## rug, seats and dressing stay walk-through. Kit landmarks cull
## at 58 m and skip the shadow pass inside landmark(): 12 draw
## calls only near the village, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const PICTURE_BOOK_PLAN := [
	["story_circle_rug", -1.2, 21.2, 1.15, 0.0, 0.0],
	["open_picture_book_stand", -1.2, 16.2, 1.15, 0.0, 0.9],
	["page_turning_lectern", 1.83, 16.99, 1.1, -0.2, 0.9],
	["picture_frame_easel", 3.89, 19.12, 1.1, -0.35, 0.0],
	["chorling_story_perch", 4.34, 21.91, 1.1, -0.35, 0.9],
	["dewberry_snack_bowl_table", 3.03, 24.47, 1.1, -0.25, 0.0],
	["cushion_ring_seat", 0.38, 26.0, 1.1, -0.1, 0.0],
	["closed_picture_book_stack", -2.78, 26.0, 1.1, 0.1, 0.0],
	["bookmark_ribbon_stand", -5.43, 24.47, 1.1, 0.25, 0.0],
	["inkwell_quill_desk", -6.74, 21.91, 1.1, 0.35, 0.0],
	["garden_wall_story_gate_miniature", -6.29, 19.12, 1.1, 0.35, 0.8],
	["lantern_reading_post", -4.23, 16.99, 1.1, 0.2, 0.7],
]

func _chimecross_picture_book() -> void:
	for row in PICTURE_BOOK_PLAN:
		landmark("picture_book/" + row[0], Vector3(row[1], 0, row[2]),
			row[3], row[4], row[5])

## Four Bells Homecoming kit (art/models/four_bells_homecoming,
## docs/FOUR_BELLS_HOMECOMING_KIT.md): Chapter V finale dressing for
## Chimecross (no dedicated homecoming region; Elder Wren's homecoming
## return is the village square). The walled village is full (market
## green, houses, NPC routes), so the celebration green sits just
## outside the Roots Gate on the south-west grass west of the mill
## pond: chorus risers on the north row facing south over the four
## bell stands centrepiece, welcome stepping stones on the arrival
## grass from the south gate (the wren_epilogue garden nook #212
## holds the grass south of the green). Garland arch straddles
## the west cobble arrival path inside the Westbank Gate (feet
## colliders only, walk-through open), bell-polishing bench on the
## west side, blank banner poles framing the square's north side
## (feet only), memory ribbon tree + root-heart planter as quiet
## corners in the north garden, open Chorling chorus perch outside
## the north wall. Market/picture-book props, pond, sluice, gates,
## houses, NPC routes, spawn/waystone/Wren, garden wall, Flourpuff
## pocket and story props kept clear. Colliders on landmarks only
## (arch/banner feet, bell stands, risers). Kit landmarks cull at
## 58 m, shared vertex-colour material, shadow off, no new lights:
## 12 draw calls only near the village (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const FOUR_BELLS_HOMECOMING_PLAN := [
	["chorus_risers_ribbons", -20.3, 16.5, 1.2, 0.0, 1.6],
	["four_bell_stands_blank", -20.6, 19.9, 1.25, 0.0, 1.4],
	["welcome_stepping_stones", -15.2, 15.9, 1.15, 0.1, 0.0],
	["feast_long_table", -11.3, -22.9, 1.15, 0.0, 0.0],
	["dawn_lantern_ring", 2.8, -10.8, 1.15, 0.0, 0.0],
	["lantern_choir_perch", -18.9, 4.8, 1.15, 0.1, 0.0],
	["homecoming_garland_arch", -17.5, 1.2, 1.2, 0.0, -1.0],
	["bell_polishing_bench", -16.2, -4.2, 1.15, 0.1, 0.0],
	["blank_banner_poles", -1.2, -13.8, 1.2, 0.0, -1.0],
	["memory_ribbon_tree", -19.0, -22.6, 1.2, 0.0, 0.0],
	["root_heart_planter", -6.0, -22.8, 1.15, 0.0, 0.0],
	["chorling_chorus_perch", -1.5, -17.9, 1.15, -0.1, 0.0],
]

func _four_bells_homecoming() -> void:
	for row in FOUR_BELLS_HOMECOMING_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("four_bells_homecoming/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Arch / banner poles: colliders on the feet only;
			# the walk-through / square stays open.
			var feet: float = 1.45 if row[0] == \
					"homecoming_garland_arch" else 1.7
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * feet, 0.5, 0),
					Vector3(0.6, 1, 0.9))


## Wren Epilogue kit (art/models/wren_epilogue, docs/WREN_EPILOGUE_KIT.md):
## epilogue garden nook in a west/south crescent around the Chimecross
## story circle (picture_book ring, centre -1.2, 21.2) and south wall:
## mended garden gate + garden bench on the home side, second lantern
## post glowing as the lit focal piece, mended rail, open Chorling
## carry-home perch (feet colliders only, walk-through open, never
## caged), letter tray + reading desk + picture-book frame + dewberry
## table + companion-swap bench along the south arc, crossing bell by
## the river crossing and dawn horizon marker facing the south-east
## light. Clear of the picture_book ring props, pond (-11, 18),
## sluice gate, south gate lane, river (x~7.5-10), south road
## (z~36+) and rain-chain post (-8, 31). Colliders on landmarks only
## (docs/WREN_EPILOGUE_KIT.md); desks/benches/tables stay walk-through.
## Kit landmarks cull at 58 m, shared vertex-colour material, shadow
## off: 12 draw calls only near the village, one new light (the
## second lantern). Rows: [kind, x, z, scale, yaw, collider block
## (0 = none, -1 = feet only, walk-through stays open)].
const WREN_EPILOGUE_PLAN := [
	["garden_wall_mended_gate", -18.0, 22.5, 1.2, 0.0, 1.6],
	["wren_garden_bench", -13.8, 23.0, 1.15, 0.15, 0.0],
	["second_lantern_post", -9.2, 25.8, 1.2, 0.0, 0.7],
	["mended_crossing_rail", -18.0, 27.0, 1.15, 0.0, 1.4],
	["chorling_carry_home_perch", -13.8, 27.5, 1.15, -0.1, -1.0],
	["crossing_bell_post", 5.6, 27.8, 1.15, -0.2, 0.8],
	["hero_letter_tray", -18.0, 31.5, 1.15, 0.1, 0.0],
	["wren_letter_reading_desk", -13.8, 32.0, 1.15, -0.1, 0.0],
	["picture_book_frame_stand", -9.3, 33.2, 1.15, 0.15, 0.0],
	["dewberry_bowl_table", -5.0, 33.0, 1.15, -0.15, 0.0],
	["companion_swap_bench", -0.8, 33.8, 1.15, 0.1, 0.0],
	["dawn_horizon_marker", 3.8, 31.0, 1.2, -0.2, 1.0],
]

func _chimecross_wren_epilogue() -> void:
	for row in WREN_EPILOGUE_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		if row[0] == "second_lantern_post":
			# The epilogue light: one lit lantern, the second waiting.
			_glowing("wren_epilogue/second_lantern_post", at,
				Color("ffc98a"), 1.3, 5.0, row[3], block)
		else:
			landmark("wren_epilogue/" + row[0], at, row[3], row[4],
				block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Chorling perch: colliders on the two feet only
			# (half-width ~1.9 m at scale 1.15); the arch stays
			# open — a perch offered, never a cage.
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.5, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Fogwood wave 1 kit (art/models/fogwood_wave1, docs/FOGWOOD_ASSET_KIT_WAVE1.md):
## trail furniture and violet-echo dressing; landmarks keep off the road/camera line.
func _fogwood_wave1(area: Rect2) -> void:
	for at in [Vector3(17, 0, -29), Vector3(31, 0, -41), Vector3(47, 0, -30), Vector3(63, 0, -42)]:
		landmark("fogwood_wave1/fog_bell_post", at, 1.15, 0.0, 0.5)
	for at in [Vector3(26, 0, -31.5), Vector3(55, 0, -36.5)]:
		landmark("fogwood_wave1/lantern_string_fog", at, 1.1)
		for x in [-1.85, 1.85]:
			world._collider(at + Vector3(x, 0.5, 0), Vector3(0.35, 1, 0.35))
		world._light(at + Vector3(0, 2.0, 0.4), Color("9ae8ff"), 1.1, 5.0, false)
	for at in [Vector3(21, 0, -44), Vector3(39, 0, -27), Vector3(68, 0, -30)]:
		landmark("fogwood_wave1/echo_stone", at, 1.25, 0.4, 0.8)
	for at in [Vector3(14, 0, -38), Vector3(58, 0, -27.5)]:
		landmark("fogwood_wave1/root_bench", at, 1.15, 0.2, 0.9)
	landmark("fogwood_wave1/hollow_log", Vector3(36, 0, -46), 1.1, 0.5, 1.2)
	landmark("fogwood_wave1/hollow_log", Vector3(66, 0, -46.5), 0.95, -0.4, 1.1)
	landmark("fogwood_wave1/mist_catcher", Vector3(44, 0, -41.5), 1.1, 0.0, 0.9)
	landmark("fogwood_wave1/waymarker_shard", Vector3(24.5, 0, -25.5), 1.2, -0.3, 0.7)
	landmark("fogwood_wave1/waymarker_shard", Vector3(60, 0, -33), 1.05, 0.6, 0.7)
	grove("fogwood_wave1/pale_willow_sapling", 10, area, 0.85, 1.25, 0.45)
	flora("fogwood_wave1/fog_moss_tuft", 130, area, 0.9, 1.5)
	flora("fogwood_wave1/fog_reed_cluster", 40, Rect2(42, -49, 14, 9), 0.85, 1.25)

## Snow shelf: silver-blue trees, crystal spires and frozen pools.
func _rimeshelf() -> void:
	var area := Rect2(-23, -49.5, 29, 23.5)
	# Batch 2 first: its spots are remembered so the groves below
	# scatter around the placed props instead of through them.
	_rimeshelf_batch2()
	_rimeshelf_batch3()
	_rimeshelf_batch4()
	_rimeshelf_batch5()
	_rimeshelf_batch6()
	grove("snow_tree", 20, area, 0.7, 1.15, 0.7)
	grove("ice_spire", 18, area, 0.6, 1.5, 1.0)
	flora("ice_spire", 90, area, 0.12, 0.3)
	flora("flowers_blue", 60, area, 0.7, 1.1)
	var ice := StandardMaterial3D.new()
	ice.albedo_color = Color("9cd0f0")
	ice.roughness = 0.05
	ice.metallic = 0.4
	for p in [[-14, -30, 2.4], [-5, -41, 1.8], [2, -29, 1.6]]:
		world._cyl(Vector3(p[0], 0.02, p[1]), p[2], p[2], 0.02, ice, 16)
	for at in [Vector3(-17, 0, -38), Vector3(-6, 0, -29), Vector3(3, 0, -40)]:
		_glowing("ice_spire", at, Color("8ad8ff"), 1.6, 6.0, 1.6, 1.4)
	_rimeshelf_story(area)

## Rimeshelf story kit (art/models/rimeshelf_story, docs/RIMESHELF_STORY_KIT.md):
## Frozen Peal shrine/waystone north of the trail (road z~-36), bell posts and
## Hoarwen's marker along the north edge, lanterns low south of the road where
## they cannot hide it; colliders on landmarks only.
func _rimeshelf_story(area: Rect2) -> void:
	landmark("rimeshelf_story/frozen_peal_shrine", Vector3(-12, 0, -45), 1.25, 0.0, 1.2)
	landmark("rimeshelf_story/glacier_waystone", Vector3(-2, 0, -45.5), 1.2, 0.2, 1.0)
	landmark("rimeshelf_story/hoarwen_marker", Vector3(-19, 0, -41), 1.2, 0.1, 0.8)
	landmark("rimeshelf_story/frost_bell_post", Vector3(-8, 0, -40), 1.2, -0.1, 0.6)
	landmark("rimeshelf_story/frost_bell_post", Vector3(4, 0, -44), 1.15, 0.15, 0.6)
	landmark("rimeshelf_story/ice_lantern", Vector3(-16, 0, -32), 1.2, 0.0, 0.5)
	landmark("rimeshelf_story/ice_lantern", Vector3(0, 0, -31), 1.15, -0.2, 0.5)
	landmark("rimeshelf_story/frozen_pool_rim", Vector3(-10, 0, -28), 1.2, 0.3, 1.0)
	grove("rimeshelf_story/rime_pine_sapling", 8, area, 1.0, 1.25, 0.5)
	grove("rimeshelf_story/snow_cairn", 6, area, 1.0, 1.2, 0.6)
	grove("rimeshelf_story/ice_sound_shard", 5, area, 1.0, 1.2, 0.7)
	flora("rimeshelf_story/snowdrift_mound", 10, area, 1.0, 1.3)

## Rimeshelf batch 2 kit (art/models/rimeshelf_batch2,
## docs/RIMESHELF_BATCH2_KIT.md): cozy snow dressing around the
## story kit, clear of the north road (z~-36, bending south to
## ~-33.3 near x=0), the Frozen Peal shrine (-12, -45), glacier
## waystone/rimewarden (-2, -45.5/-46), Hoarwen (-11.8, -37.8),
## the Listening Stone (-13, -42), the Rimeshelf waystone
## (-9, -34), Cindersong's spot (-12, -29), spawns and the camera
## line (tall pieces north of the road or well south of it).
## Echo stone + chime frame west on the shrine approach, icicle
## arch straddling that approach (feet collided, walk-under stays
## open), lantern post + fishing hole (on the frozen disc at
## (-5, -41)) north-centre, snow pines on the east edge, rime
## crystals + open Chorling perch on the west trail, and the
## lived-in south row (sled bench, snowshoe rack, wool line,
## kettle hearth) where the shelf meets Chimecross. Colliders on
## landmarks only (kit doc); the perch stays open and uncaged.
## Kit landmarks cull at 58 m and skip the shadow pass inside
## landmark(): 12 draw calls only near Rimeshelf, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const RIMESHELF_BATCH2_PLAN := [
	["ice_chime_frame", -20.5, -44.5, 1.15, 0.1, 0.0],
	["frozen_peal_echo_stone", -16.5, -44.5, 1.2, 0.15, 0.9],
	["icicle_arch_small", -8.0, -44.0, 1.2, 0.0, -1.0],
	["ice_fishing_hole", -5.0, -41.0, 1.15, 0.1, 0.0],
	["snow_lantern_post", -1.0, -40.0, 1.2, -0.1, 0.0],
	["pine_snow_cluster", 6.0, -41.0, 1.2, 0.1, 0.9],
	["rime_crystal_cluster", -21.5, -37.5, 1.2, 0.2, 0.0],
	["chorling_snow_perch", -20.5, -34.0, 1.15, 0.0, 0.0],
	["sled_bench", -18.0, -28.5, 1.15, -0.15, 0.0],
	["snowshoe_rack", -15.0, -26.5, 1.15, 0.1, 0.0],
	["wool_blanket_line", -4.0, -26.5, 1.15, -0.1, 0.0],
	["frost_kettle_hearth", 4.5, -26.8, 1.15, 0.1, 0.0],
]

func _rimeshelf_batch2() -> void:
	for row in RIMESHELF_BATCH2_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("rimeshelf_batch2/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Icicle arch: colliders on the two feet only
			# (half-width 1.82 m at scale 1.2, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.45, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Rimeshelf batch 3 kit (art/models/rimeshelf_batch3,
## docs/RIMESHELF_BATCH3_KIT.md): lean cozy snow-day dressing
## placed at build, clear of the north road (z~-36 bending south
## to ~-33.3 near x=0), the Frozen Peal shrine (-12, -45),
## glacier waystone/rimewarden, Hoarwen, the Listening Stone,
## the Rimeshelf waystone, Cindersong's spot, spawns, frozen
## discs, batch-2/story props and the camera line (tall pieces
## north of the road, far south of it, or west of x=-9 where the
## road does not run). Aurora lookout NW, frost-bell arch +
## icicle ladder + sand barrels + whisper shelf along the north
## edge, owl roost west, seed feeder + snow figures on the west
## trail, Chorling swing open on the west edge, skate bench +
## cocoa sled + mitten tree in the lived-in south row.
## Colliders on landmarks only (kit doc); arch feet only
## (walk-under open), swing open and uncaged. Kit landmarks
## cull at 58 m and skip the shadow pass inside landmark():
## 12 draw calls only near Rimeshelf, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const RIMESHELF_BATCH3_PLAN := [
	["owl_whisper_roost", -22.2, -41.8, 1.15, 0.1, 0.8],
	["chorling_snow_swing", -22.0, -31.0, 1.15, 0.0, 0.0],
	["aurora_lookout_stand", -20.6, -47.6, 1.2, 0.1, 0.9],
	["frost_bell_garland_arch", -15.0, -47.8, 1.15, 0.0, -1.0],
	["seed_bell_feeder_post", -14.6, -35.4, 1.15, -0.1, 0.0],
	["snow_figure_pair", -12.0, -33.0, 1.15, 0.1, 0.0],
	["icicle_harvest_ladder", -5.0, -47.8, 1.15, 0.1, 0.0],
	["whisper_jar_shelf", -4.8, -44.2, 1.2, -0.1, 0.9],
	["ice_skate_bench", -2.8, -29.6, 1.15, 0.1, 0.0],
	["cocoa_sled_cart", -0.2, -26.8, 1.15, -0.1, 0.9],
	["path_sand_barrel_set", 1.0, -47.6, 1.15, 0.1, 0.0],
	["mitten_drying_tree", 6.0, -29.6, 1.15, -0.1, 0.0],
]

func _rimeshelf_batch3() -> void:
	for row in RIMESHELF_BATCH3_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("rimeshelf_batch3/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Frost-bell arch: colliders on the two feet only
			# (posts at x +-1.15 m, scale 1.15, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.32, 0.5, 0),
					Vector3(0.6, 1, 0.9))

## Rimeshelf batch 4 kit (art/models/rimeshelf_batch4,
## docs/RIMESHELF_BATCH4_KIT.md): lean cozy snow dressing in the
## gaps between story/batch-2/batch-3 props, clear of the north
## road (z~-36 bending south), Frozen Peal shrine, glacier
## waystone/rimewarden, Hoarwen, Listening Stone, Rimeshelf
## waystone, Cindersong, spawns, frozen discs and the camera
## line (tall pieces north of the road or west of x=-9, low
## pieces in the south row). Cabal hints only (moss bells, chalk
## hands, ring of ears); Chorling ice ring open and uncaged.
## Colliders on landmarks only; kit landmarks cull at 58 m and
## skip the shadow pass inside landmark(): 12 draw calls only
## near Rimeshelf, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const RIMESHELF_BATCH4_PLAN := [
	["moss_bell_snow_shelf", -18.0, -47.5, 1.15, 0.1, 0.9],
	["pinecone_wreath_stand", -7.5, -47.0, 1.15, -0.1, 0.0],
	["chorling_ice_ring_perch", -16.0, -40.5, 1.15, 0.0, 0.0],
	["chalk_hand_snow_wall", -11.0, -40.5, 1.15, 0.1, 0.9],
	["ring_of_ears_snow_post", -2.5, -42.5, 1.15, -0.1, 0.0],
	["snow_chapter_lantern", 2.0, -42.5, 1.2, 0.0, 0.8],
	["ice_shelf_stair_steps", 6.0, -45.5, 1.15, 0.1, 0.9],
	["fox_snow_den_nook", -17.5, -35.0, 1.15, 0.1, 0.0],
	["owl_snow_postbox", -11.0, -35.5, 1.15, -0.1, 0.0],
	["frozen_bubble_twigs", -9.5, -31.0, 1.1, 0.1, 0.0],
	["snow_soup_tripod", -12.0, -26.5, 1.15, -0.1, 0.0],
	["hot_spring_steam_rocks", -7.5, -26.5, 1.15, 0.1, 0.0],
]

func _rimeshelf_batch4() -> void:
	for row in RIMESHELF_BATCH4_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("rimeshelf_batch4/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Rimeshelf batch 5 kit (art/models/rimeshelf_batch5,
## docs/RIMESHELF_BATCH5_KIT.md): lean cozy snow dressing in the
## remaining gaps between story/batch-2/batch-3/batch-4 props,
## clear of the north road (z~-36 bending south), Frozen Peal
## shrine, glacier waystone/rimewarden, Hoarwen, Listening Stone,
## Rimeshelf waystone, Cindersong, spawns, frozen discs and the
## camera line (tall pieces north of the road or west of x=-9,
## low pieces in the south row). Cabal hints only (moss bells,
## chalk hands, ring of ears); Chorling snow arch open, walk-under
## and uncaged. Colliders on landmarks only; kit landmarks cull
## at 58 m and skip the shadow pass inside landmark(): 12 draw
## calls only near Rimeshelf, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const RIMESHELF_BATCH5_PLAN := [
	["chorling_snow_arch_perch", -22.5, -46.0, 1.15, 0.0, 0.0],
	["moss_bell_snow_chime_frame", -12.5, -48.75, 1.15, 0.1, 0.9],
	["frozen_berry_bush_lantern", -1.75, -48.75, 1.15, -0.1, 0.0],
	["snow_light_beacon_cairn", 6.5, -48.75, 1.2, 0.0, 0.8],
	["chalk_hand_snowman_pair", -10.5, -43.0, 1.15, -0.1, 0.0],
	["rat_snow_tunnel_gate", -14.25, -38.5, 1.15, 0.1, 0.0],
	["ice_mirror_aurora_panel", 5.0, -38.25, 1.15, -0.1, 0.9],
	["snowball_bunting_stack", -9.25, -37.5, 1.15, 0.1, 0.0],
	["owl_letter_snow_desk", -3.75, -37.25, 1.15, -0.1, 0.0],
	["ear_ring_snow_bench", 1.0, -36.25, 1.15, 0.1, 0.9],
	["salamander_ember_rock_nook", -7.0, -31.25, 1.15, -0.1, 0.0],
	["fox_scarf_snow_stand", -19.25, -26.25, 1.15, 0.1, 0.0],
]

func _rimeshelf_batch5() -> void:
	for row in RIMESHELF_BATCH5_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("rimeshelf_batch5/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Rimeshelf batch 6 kit (art/models/rimeshelf_batch6,
## docs/RIMESHELF_BATCH6_KIT.md): lean compact thaw-and-lantern
## dressing in the last gaps between story/batch-2..5 props,
## clear of the north road (z~-36 bending south), Frozen Peal
## shrine, glacier waystone/rimewarden, Hoarwen, Listening Stone,
## Rimeshelf waystone, Cindersong, spawns, frozen discs and the
## camera line (tall pieces north of the road or west of x=-9,
## low pieces south of it). Frozen Peal sound-in-ice, frog/turtle
## whisper chain, cabal hints only; Chorling thaw bough open and
## uncaged. Colliders on landmarks only; kit landmarks cull at
## 58 m and skip the shadow pass inside landmark(): 12 draw
## calls only near Rimeshelf, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const RIMESHELF_BATCH6_PLAN := [
	["frozen_sound_arc_sculpture", -22.8, -49.0, 1.15, 0.1, 0.8],
	["icicle_organ_pipe_frame", 2.0, -45.4, 1.15, -0.1, 0.9],
	["chalk_hand_ice_window", -6.4, -38.2, 1.15, 0.1, 0.9],
	["chorling_thaw_bough_perch", -19.1, -36.8, 1.15, 0.0, 0.0],
	["ear_ring_thaw_wreath", -1.6, -35.9, 1.15, -0.1, 0.0],
	["moss_bell_thaw_cradle", -22.8, -35.2, 1.15, 0.1, 0.0],
	["frog_frozen_pond_choir", 6.8, -33.4, 1.1, -0.1, 0.0],
	["turtle_lantern_sled", -4.2, -32.1, 1.1, 0.1, 0.0],
	["lantern_meltpond_raft", 2.4, -31.4, 1.1, -0.1, 0.0],
	["thaw_drip_bell_basin", -19.7, -30.3, 1.15, 0.1, 0.8],
	["whisper_trail_signpost", -22.8, -26.4, 1.15, -0.1, 0.0],
	["snowmelt_bridgelet", 6.8, -26.1, 1.1, 0.1, 0.0],
]

func _rimeshelf_batch6() -> void:
	for row in RIMESHELF_BATCH6_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("rimeshelf_batch6/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Observatories, lightning rods and rocks the storm holds aloft.
func _storm() -> void:
	var area := Rect2(77, -49.5, 32, 99)
	landmark("observatory", Vector3(102, 0, -39), 1.4, -0.4, 5.0)
	landmark("observatory", Vector3(104, 0, 17), 1.0, -0.5, 3.6)
	for at in [Vector3(77.8, 0, -24), Vector3(82.4, 0, -12), Vector3(77.8, 0, 12), Vector3(82.4, 0, 24), Vector3(90, 0, -4), Vector3(103, 0, -6), Vector3(92, 0, 44)]:
		_glowing("storm_rod", at, Color("ffe35a"), 1.2, 5.0)
	for p in [[87, -26, 1.0], [106, -20, 1.4], [94, 18, 0.8], [107, 40, 1.2], [86, 40, 0.9], [98, -44, 1.1], [91, -38, 0.7]]:
		var rock := landmark("float_rock", Vector3(p[0], p[2] * 0.4, p[1]), p[2], 0.0, 1.2)
		rock.set_meta("keep_unjoined", true)  # bobbing tween below; cell join must not bake it
		var tw := rock.create_tween().set_loops()
		tw.tween_property(rock, "position:y", rock.position.y + 0.45, rng.randf_range(1.8, 2.8)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(rock, "position:y", rock.position.y, rng.randf_range(1.8, 2.8)).set_trans(Tween.TRANS_SINE)
	grove("mossy_rock", 20, area, 0.7, 1.5, 1.0)
	grove("shroom_amber", 8, area, 0.6, 1.1, 0.6)
	flora("flowers_gold", 130, area, 0.7, 1.1)
	flora("flowers_blue", 130, area, 0.7, 1.1)
	flora("fern", 110, area, 0.7, 1.1)
	_stormcrown_story(area)
	_stormcrown_batch2()
	_stormcrown_batch3()
	_stormcrown_batch4()
	_stormcrown_batch5()
	_stormcrown_batch6()
	_stormcrown_batch7()
	_stormcrown_batch8()
	_stormcrown_batch9()

## Storm Crown story kit (art/models/stormcrown_story, docs/STORMCROWN_STORY_KIT.md):
## Thunder Toll shrine and tall rods/dish north of the roads, clear of the cross road
## (x~80-82.5), observatories and the camera line; colliders on landmarks only.
func _stormcrown_story(area: Rect2) -> void:
	landmark("stormcrown_story/thunder_toll_shrine", Vector3(96, 0, -45), 1.25, 0.0, 1.2)
	landmark("stormcrown_story/lightning_rod_cluster", Vector3(85, 0, -44), 1.2, 0.2, 1.0)
	landmark("stormcrown_story/storm_bell_post", Vector3(107, 0, -45), 1.2, -0.15, 0.7)
	landmark("stormcrown_story/storm_bell_post", Vector3(89, 0, 28), 1.15, 0.1, 0.7)
	landmark("stormcrown_story/observatory_dish_small", Vector3(98, 0, -26), 1.2, -0.3, 1.0)
	landmark("stormcrown_story/sky_anchor_rock", Vector3(104, 0, -24), 1.2, 0.25, 1.0)
	landmark("stormcrown_story/wind_vane_post", Vector3(88, 0, -18), 1.2, 0.0, 0.6)
	landmark("stormcrown_story/cog_marker", Vector3(86, 0, -8), 1.2, 0.15, 0.7)
	landmark("stormcrown_story/rain_chain_barrel", Vector3(93, 0, 12), 1.15, -0.1, 0.9)
	grove("stormcrown_story/charged_stone", 7, area, 1.0, 1.25, 0.7)
	grove("stormcrown_story/storm_cairn", 7, area, 1.0, 1.2, 0.6)

## Storm Crown batch 2 kit (art/models/stormcrown_batch2,
## docs/STORMCROWN_BATCH2.md): cozy storm-weather dressing as a
## village edge east of the cross road (x~80-82.5), clear of the
## long roads (z~+-36), Cog's stall (85.4, 6.4), the observatories
## (102, -39) / (104, 17), the Stormglass Stand (92, 18), the
## stormwarden (101, 33) and the camera line. Weather-watching
## trio north by the wind vane, festive kite bench + thunder drum
## mid-east, "coming in out of the rain" lean-to / umbrella stand /
## drying rack by Cog's approach, stepping stones and lantern
## tripod on the south path dip, cloud perch and dawn marker as
## lit east focal points. Colliders on landmarks only (kit doc);
## bench, stones and dressing stay walk-through. Kit landmarks
## cull at 58 m and skip the shadow pass inside landmark():
## 12 draw calls only near Storm Crown, no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH2_PLAN := [
	["wind_sock_mast", 91.0, -13.0, 1.2, 0.15, 0.7],
	["rain_chime_post", 95.0, -10.0, 1.15, -0.1, 0.0],
	["rain_gauge_garden", 99.0, -13.0, 1.15, 0.1, 0.0],
	["kite_mending_bench", 94.0, 0.0, 1.15, -0.15, 0.0],
	["thunder_drum_stand", 99.0, -4.0, 1.2, 0.1, 0.0],
	["storm_shutter_lean_to", 90.0, 7.0, 1.2, 0.0, 0.9],
	["umbrella_stand_cluster", 90.0, 11.0, 1.15, 0.2, 0.0],
	["boot_and_cloak_drying_rack", 95.0, 9.0, 1.15, -0.1, 0.0],
	["storm_lantern_tripod", 88.0, 21.0, 1.2, 0.0, 0.7],
	["puddle_stepping_stones", 97.0, 21.0, 1.15, 0.1, 0.0],
	["cloud_watching_perch", 106.0, 24.0, 1.2, -0.2, 0.9],
	["dawn_after_storm_marker", 107.0, -14.0, 1.25, 0.0, 0.9],
]

func _stormcrown_batch2() -> void:
	for row in STORMCROWN_BATCH2_PLAN:
		landmark("stormcrown_batch2/" + row[0], Vector3(row[1], 0, row[2]),
			row[3], row[4], row[5])

## Storm Crown batch 3 kit (art/models/stormcrown_batch3,
## docs/STORMCROWN_BATCH3.md): lean storm-keeper everyday dressing.
## Weather-watching row north (jar shelf/barometer/anemometer/
## puddle basin, z~-29 clear of long road z~-36 and observatory),
## kite spool + boot trough by Cog's approach, tea cart/flag gate/
## ribbon fence festive east, cloud wool + hailstone market pair,
## open Chorling rain perch south-east. Colliders landmarks only;
## kit landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH3_PLAN := [
	["storm_jar_shelf", 88.0, -29.0, 1.2, 0.0, 0.9],
	["barometer_kiosk", 92.0, -29.0, 1.2, -0.1, 0.9],
	["anemometer_cup_post", 96.0, -30.0, 1.2, 0.1, 0.7],
	["puddle_mirror_basin", 103.0, -30.0, 1.15, 0.0, 0.0],
	["kite_spool_bench", 90.0, -3.0, 1.15, -0.15, 0.0],
	["boot_wash_trough", 88.0, 2.0, 1.15, 0.1, 0.0],
	["thunder_tea_cart", 99.0, 7.0, 1.2, -0.1, 0.9],
	["storm_flag_gate", 106.0, -2.0, 1.2, 0.0, 0.7],
	["wind_ribbon_fence", 106.0, 12.0, 1.15, 0.1, 0.0],
	["cloud_wool_cart", 97.0, 15.0, 1.15, 0.15, 0.0],
	["hailstone_sorting_table", 100.0, 22.0, 1.15, -0.1, 0.0],
	["chorling_rain_perch", 101.0, 27.0, 1.2, -0.2, 0.0],
]

func _stormcrown_batch3() -> void:
	for row in STORMCROWN_BATCH3_PLAN:
		landmark("stormcrown_batch3/" + row[0], Vector3(row[1], 0, row[2]),
			row[3], row[4], row[5])


## Storm Crown batch 4 kit (art/models/stormcrown_batch4,
## docs/STORMCROWN_BATCH4.md): lean after-storm dressing.
## Rainbow arch + owl roost + salamander nook + frog stones
## north (z~-19..-33, clear of long road z~-36, dish/sky rock
## and weather row); story stools/sail shade/barrel planters/
## bell-rope frame south village edge (z~32-33, clear of
## stormwarden (101,33) and road z~36); nursery/kite-tail/
## Chorling swing/lookout steps far south (z~41, clear of the
## storm rod (92,44)). Colliders landmarks only; arch feet
## only (walk-under open), swing open and uncaged; kit
## landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const STORMCROWN_BATCH4_PLAN := [
	["rainbow_prism_arch", 96.0, -20.0, 1.2, 0.0, -1.0],
	["storm_owl_whisper_roost", 102.0, -18.0, 1.15, -0.1, 0.0],
	["salamander_warm_stone_nook", 87.0, -24.0, 1.15, 0.1, 0.0],
	["frog_whisper_stones", 85.0, -31.5, 1.15, 0.0, 0.0],
	["storm_story_circle_stools", 92.0, 32.0, 1.15, 0.1, 0.0],
	["canvas_sail_shade", 96.0, 31.5, 1.2, -0.1, 0.9],
	["rain_barrel_planter_row", 88.0, 33.0, 1.15, 0.0, 0.0],
	["bell_rope_drying_frame", 106.0, 32.0, 1.15, 0.1, 0.9],
	["cloud_seed_nursery_beds", 89.0, 41.0, 1.15, 0.0, 0.0],
	["kite_tail_repair_table", 96.0, 43.0, 1.15, -0.1, 0.0],
	["chorling_storm_swing", 100.5, 41.0, 1.15, 0.0, 0.0],
	["lantern_lookout_steps", 106.0, 41.0, 1.2, 0.1, 0.9],
]

func _stormcrown_batch4() -> void:
	for row in STORMCROWN_BATCH4_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("stormcrown_batch4/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Rainbow arch: colliders on the two feet only
			# (feet at x +-1.15 m, scale 1.2, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.38, 0.5, 0),
					Vector3(0.7, 1, 0.9))

## Storm Crown batch 5 kit (art/models/stormcrown_batch5,
## docs/STORMCROWN_BATCH5.md): lean whisper-chain + cabal-motif
## dressing. Chapter lantern + wind harp + fox den far north
## (z~-41..-47, clear of shrine/rod cluster/bell post and long
## road z~-36); moss-bell shelf/chalk-hand wall/ring-of-ears
## post mid-north/east clear of batch2-4 rows; turtle shelter +
## rat post box mid, Chorling ring + soup tripod south-east,
## puddle boat dock + pinwheel garden far south (z~47, clear of
## batch4 row z~41-43 and storm rod (92,44)). Colliders
## landmarks only; Chorling ring open and uncaged; kit
## landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH5_PLAN := [
	["storm_chapter_lantern", 90.0, -47.0, 1.2, 0.0, 0.8],
	["wind_harp_frame", 101.0, -46.0, 1.15, -0.1, 0.0],
	["fox_whisper_den_nook", 88.0, -41.5, 1.15, 0.1, 0.0],
	["chalk_hand_storm_wall", 93.0, -24.0, 1.15, 0.0, 0.9],
	["moss_bell_storm_shelf", 86.0, -15.5, 1.15, 0.1, 0.9],
	["ring_of_ears_storm_post", 107.0, -8.0, 1.15, -0.1, 0.0],
	["rat_post_storm_box", 101.0, 12.5, 1.15, -0.1, 0.0],
	["turtle_rain_shelter", 86.0, 17.0, 1.15, 0.1, 0.0],
	["chorling_storm_ring_perch", 85.0, 27.0, 1.15, 0.0, 0.0],
	["thunder_soup_tripod", 107.0, 27.5, 1.15, 0.1, 0.0],
	["puddle_boat_dock", 92.0, 47.5, 1.15, 0.0, 0.0],
	["pinwheel_storm_garden", 101.0, 47.0, 1.15, 0.1, 0.0],
]

func _stormcrown_batch5() -> void:
	for row in STORMCROWN_BATCH5_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("stormcrown_batch5/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Storm Crown batch 6 kit (art/models/stormcrown_batch6,
## docs/STORMCROWN_BATCH6.md): lean thunderstorm + whisper-chain/
## cabal-motif dressing in new forms. Lightning rod post, bell
## rope pulley and Thunder Toll bowl far north (z~-40..-41, clear
## of shrine/observatory/rod cluster and long road); fox signpost
## north-west, chalk cairn west, moss-bell wind frame east;
## rat tunnel door west-mid, Cog tool cart by Cog's approach,
## ring-of-ears notice ring east, turtle pond stones south-mid;
## Chorling open song ring far south-west, dawn lantern gateposts
## far south-east (z~46.5, clear of batch4/5 rows). Colliders
## landmarks only; Chorling ring open and uncaged; kit landmarks
## cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH6_PLAN := [
	["lightning_rod_garden_post", 94.0, -41.0, 1.15, 0.0, 0.7],
	["storm_bell_rope_pulley", 99.0, -41.0, 1.15, -0.1, 0.9],
	["thunder_toll_bowl_stand", 108.0, -40.0, 1.15, 0.0, 0.8],
	["fox_whisper_signpost", 84.8, -39.0, 1.15, 0.1, 0.0],
	["chalk_hand_storm_cairn", 85.6, -20.5, 1.15, 0.0, 0.0],
	["moss_bell_wind_frame", 107.0, -20.0, 1.15, -0.1, 0.9],
	["rat_whisper_tunnel_door", 86.0, -1.5, 1.15, 0.1, 0.0],
	["cog_tool_cart", 86.0, 12.5, 1.15, -0.1, 0.9],
	["ring_of_ears_notice_ring", 108.0, 3.0, 1.15, 0.0, 0.0],
	["turtle_whisper_pond_stones", 93.0, 25.5, 1.15, 0.1, 0.0],
	["chorling_open_song_ring", 85.0, 46.5, 1.15, 0.0, 0.0],
	["dawn_lantern_gateposts", 107.0, 46.5, 1.2, 0.0, 0.0],
]

func _stormcrown_batch6() -> void:
	for row in STORMCROWN_BATCH6_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("stormcrown_batch6/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Storm Crown batch 7 kit (art/models/stormcrown_batch7,
## docs/STORMCROWN_BATCH7.md): lean dawn-after-storm dressing.
## Frog chorus log far south-west of the shrine row, owl roost
## ladder far north-east; salamander slab west, fox letter cache
## + rat post bench mid-north, turtle herb spiral west-mid;
## moss-bell shrine steps east, chalk milestone east-mid,
## ring-of-ears dawn well mid, Chorling dawn sun ring east,
## dawn chapter lantern arch west-south, storm bell cradle far
## south-east. All clear of batch2-6 rows, roads and authored
## points (placement smoke). Colliders landmarks only; arch
## feet only (walk-under open); Chorling ring open and uncaged;
## kit landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const STORMCROWN_BATCH7_PLAN := [
	["frog_dawn_chorus_log", 86.0, -47.5, 1.15, 0.1, 0.0],
	["owl_dawn_roost_ladder", 104.0, -43.0, 1.15, -0.1, 0.0],
	["salamander_sunbasking_slab", 84.9, -27.5, 1.15, 0.1, 0.0],
	["fox_dawn_letter_cache", 99.5, -22.5, 1.15, -0.1, 0.0],
	["rat_dawn_post_sack_bench", 108.0, -26.0, 1.15, 0.0, 0.0],
	["turtle_dawn_herb_spiral", 84.9, -12.0, 1.15, 0.1, 0.0],
	["moss_bell_dawn_shrine_steps", 103.5, -4.5, 1.15, -0.1, 0.9],
	["chalk_hand_dawn_milestone", 102.5, 9.0, 1.15, 0.0, 0.0],
	["ring_of_ears_dawn_well", 89.5, 15.5, 1.15, 0.1, 0.9],
	["chorling_dawn_sun_ring", 108.0, 20.5, 1.15, -0.1, 0.0],
	["dawn_chapter_lantern_arch", 85.3, 23.5, 1.15, 0.0, -1.0],
	["storm_dawn_bell_cradle", 104.0, 44.5, 1.15, 0.1, 0.9],
]

func _stormcrown_batch7() -> void:
	for row in STORMCROWN_BATCH7_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("stormcrown_batch7/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			# Lantern arch: colliders on the two feet only
			# (feet at x +-1.05 m, scale 1.15, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.21, 0.5, 0),
					Vector3(0.7, 1, 0.9))

## Storm Crown batch 8 kit (art/models/stormcrown_batch8,
## docs/STORMCROWN_BATCH8.md): lean answering-lantern dawn dressing.
## Beacon + Chorling perch far north (z=-48.5), moss-bell chime
## stand east-north; owl desk, ring-of-ears bench, frog raft,
## rat bakery, turtle cart mid-north; fox scarf line centre-east,
## salamander kiln + chalk waystones south-mid, sunrise sundial
## far south. All clear of batch2-7 rows, roads and authored
## points (placement smoke). Colliders landmarks only; Chorling
## perch open and uncaged; kit landmarks cull 58m/shadow-off in
## landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH8_PLAN := [
	["answering_lantern_beacon", 94.0, -48.5, 1.15, 0.0, 0.9],
	["chorling_answering_lantern_perch", 104.4, -48.5, 1.15, -0.1, 0.0],
	["moss_bell_answering_chime_stand", 107.6, -31.0, 1.15, 0.0, 0.9],
	["owl_dawn_letter_desk", 97.6, -16.5, 1.15, 0.1, 0.0],
	["ring_of_ears_listening_bench", 103.2, -11.0, 1.15, -0.1, 0.9],
	["frog_lantern_raft", 90.8, -8.5, 1.15, 0.1, 0.0],
	["rat_morning_bakery_cart", 99.2, -8.5, 1.15, -0.1, 0.0],
	["turtle_answering_lantern_cart", 94.4, -5.5, 1.15, 0.0, 0.0],
	["fox_sunrise_scarf_line", 104.0, 1.5, 1.15, 0.1, 0.0],
	["salamander_warm_brick_kiln", 92.0, 22.0, 1.15, -0.1, 0.0],
	["chalk_hand_waystone_pair", 96.8, 27.0, 1.15, 0.0, 0.0],
	["sunrise_sundial_lantern", 96.4, 48.0, 1.15, 0.1, 0.0],
]

func _stormcrown_batch8() -> void:
	for row in STORMCROWN_BATCH8_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("stormcrown_batch8/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Storm Crown batch 9 kit (art/models/stormcrown_batch9,
## docs/STORMCROWN_BATCH9.md): lean thunder-toll reply dressing.
## Mirror post + rainbow archlet + moss-bell ladder far north
## (z=-50), owl scroll rack + ring-of-ears wreath north-mid,
## frog dew stand, turtle tea stone, fox map table mid-north,
## token tray centre, salamander brazier + chalk easel mid-south,
## Chorling blanket nest south. Region saturated: spacing vs
## batch2-8 rows >=2.4m (rimeshelf b6 precedent), authored
## keep-clear radii unchanged, roads clear (placement smoke).
## Colliders landmarks only; Chorling nest open and uncaged;
## kit landmarks cull 58m/shadow-off in landmark(), no new lights.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none)].
const STORMCROWN_BATCH9_PLAN := [
	["lantern_reply_mirror_post", 89.0, -50.0, 1.15, 0.0, 0.9],
	["dawn_rainbow_ribbon_archlet", 96.5, -50.0, 1.15, 0.0, 0.0],
	["moss_bell_reply_chime_ladder", 106.5, -50.0, 1.15, 0.0, 0.9],
	["owl_reply_scroll_rack", 98.5, -29.0, 1.15, 0.1, 0.0],
	["ring_of_ears_answer_token_wreath_post", 105.5, -29.0, 1.15, -0.1, 0.9],
	["frog_dawn_dew_cup_stand", 90.0, -27.0, 1.15, 0.1, 0.0],
	["turtle_sunrise_tea_stone", 96.0, -23.5, 1.15, 0.0, 0.0],
	["fox_dawn_map_table", 102.0, -21.5, 1.15, -0.1, 0.0],
	["thunder_toll_token_tray_table", 96.0, -7.5, 1.15, 0.0, 0.0],
	["salamander_ember_keeper_brazier", 98.0, 9.5, 1.15, 0.1, 0.0],
	["chalk_hand_dawn_notice_easel", 96.0, 17.5, 1.15, -0.1, 0.0],
	["chorling_dawn_blanket_nest", 94.0, 28.0, 1.15, 0.0, 0.0],
]

func _stormcrown_batch9() -> void:
	for row in STORMCROWN_BATCH9_PLAN:
		var at := Vector3(row[1], 0, row[2])
		landmark("stormcrown_batch9/" + row[0], at, row[3], row[4], row[5])
		_remember(at)

## Parched gardens around the tower, waiting for rain.
func _tower_yard() -> void:
	for at in [Vector3(44.5, 0, -15), Vector3(65, 0, -15), Vector3(44.5, 0, 15.5), Vector3(65, 0, 15.5)]:
		_glowing("spirit_lantern", at, Color("ffc070"), 1.2, 5.0, 1.2)
	for at in [Vector3(49, 0, -13), Vector3(61, 0, -13), Vector3(49, 0, 13), Vector3(61, 0, 13)]:
		landmark("gold_tree", at, 0.8, 0.0, 0.7)
	_bell_tower_drought()

## Bell Tower Drought kit (art/models/bell_tower_drought,
## docs/BELL_TOWER_DROUGHT_KIT.md): the Chapter I arena ring inside
## the walled yard (walls x 42/68, z +-18; gate west at (42,1.2),
## tower (55,-7), Parched Warden spawn (55,1)). Empty bell frame as
## north backdrop west of the tower (never hidden behind it),
## Warden perch + resonance stone flanking;
## crafting side (rope post, log rack, ingot cradle) along the east
## wall; drought->rain gradient west to south/east (dry well + cracked
## field west, Chorling basin / puddle basin / rain barrel / sluice
## along the south and south-east). Arena centre, gate approach,
## lamps (46/62, z -9/8), gold trees and corner lanterns stay clear;
## tall pieces north so they never hide the arena from the camera.
## Kit landmarks cull at 58 m, shared vertex-colour material, no new
## lights: 12 draw calls only near the tower (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = arch feet only, walk-through stays open)].
const TOWER_DROUGHT_PLAN := [
	["cracked_bell_frame_arch", 51.5, -15.2, 1.25, 0.0, -1.0],
	["parched_warden_perch_ring", 46.5, -12.5, 1.15, 0.1, 1.2],
	["resonance_mark_stone", 62.5, -15.0, 1.15, -0.1, 1.0],
	["bell_rope_coil_post", 65.5, -5.0, 1.1, 0.0, 0.8],
	["resonant_wood_log_rack", 65.5, 0.0, 1.1, 0.0, 0.9],
	["cloudsilver_ingot_cradle", 65.5, 5.0, 1.1, 0.1, 0.8],
	["dry_well_bucket", 45.0, -6.0, 1.15, 0.15, 1.2],
	["drought_cracked_field_patch", 46.0, 11.0, 1.2, -0.1, 0.0],
	["chorling_drizzlet_perch_basin", 51.0, 15.0, 1.1, 0.2, 0.0],
	["rain_return_puddle_basin", 56.0, 14.5, 1.15, 0.0, 1.0],
	["first_rain_barrel", 60.5, 15.5, 1.1, -0.15, 0.9],
	["sluice_wheel_stand", 66.0, 11.0, 1.15, 0.0, 0.9],
]

func _bell_tower_drought() -> void:
	for row in TOWER_DROUGHT_PLAN:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark("bell_tower_drought/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		if block < 0.0:
			# Empty frame: colliders on the two posts only
			# (half-width 2.02 m at scale 1.25, yaw 0).
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.7, 0.5, 0),
					Vector3(0.7, 1, 1.2))

## Willowmere story set in Reedmarsh (turtles, tide-letters, kettle landing).
## Landmarks keep roads (z=-36, x=140) and spawns clear; clusters baked, no stacking.
func _willowmere_story() -> void:
	landmark("willowmere_story/reedgate_arch", Vector3(118, 0, -44), 1.2, 0.3, 1.4)
	landmark("willowmere_story/lilygate_sign", Vector3(121, 0, -41), 1.15, -0.2, 0.7)
	landmark("willowmere_story/stilt_cottage_cluster", Vector3(128, 0, -46), 1.2, 0.1, 2.2)
	landmark("willowmere_story/lantern_quay_post", Vector3(133, 0, -42), 1.2, 0.0, 0.7)
	landmark("willowmere_story/quay_desk", Vector3(135.5, 0, -44), 1.15, -0.4, 1.0)
	landmark("willowmere_story/kettle_landing_set", Vector3(131, 0, -39.5), 1.1, 0.5, 0.9)
	landmark("willowmere_story/ferry_bell_post", Vector3(146, 0, -43), 1.2, 0.2, 0.8)
	landmark("willowmere_story/choir_stone", Vector3(154, 0, -45), 1.25, 0.0, 1.6)
	landmark("willowmere_story/dew_basin", Vector3(160, 0, -41), 1.15, -0.3, 1.0)
	landmark("willowmere_story/waterline_marker", Vector3(150, 0, -29), 1.15, 0.4, 0.7)
	landmark("willowmere_story/chorling_lily_perch", Vector3(157, 0, -27), 1.1, 0.0, 0.8)
	flora("willowmere_story/tide_letter_bottle", 14, Rect2(116, -48, 48, 7), 0.9, 1.25)

## Willowmere batch 2 kit (art/models/willowmere_batch2,
## docs/WILLOWMERE_BATCH2.md): Reedmarsh chain-of-whispers dressing
## for the south marsh the story set never reached (that set holds
## the north strip z -39..-46). Water-edge cluster on the west pond
## (125,-14): turtle basking stones west shore, frog choir lily
## pads south shore, reed ferry dock post east shore. Moss bell
## buoy floats on the middle pond (146,-17), heron fishing perch
## on the east pond (162,-15) west shore, open Chorling reed swing
## on the east bank between the ponds. Neighbourly west-bank group:
## willow root bench + reed weaver frame + peat tea table. Marsh
## lantern row east of the cross road (cross_x bends to ~134.6 at
## z -24, row at 141.5). Pass-through markers: dew net gate swung
## open at the west threshold north of the road, owl roost arch at
## the east threshold toward Glasswater. Roads (z~-33..-36, cross
## x~134-140), waystone (135,-37.8), Sunken Hollow door (150,-41),
## every Reedmarsh creature spawn, ponds' open water (buoy only),
## story-set props and camera line kept clear: tall pieces sit
## north of the road or well south of it (z >= -26.5) so none hide
## it (2.5D). Colliders on landmarks only per kit doc (weaver,
## bench, perch, swing solid; arch/gate feet only, walk-through
## open). Kit landmarks cull at 58 m, shared vertex-colour
## material, shadow off, no new lights: 12 draw calls only near
## Reedmarsh (C04.7/C04.8).
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WILLOWMERE_BATCH2_PLAN := [
	["turtle_basking_stones", 120.5, -12.5, 1.15, -0.1, 0.0],
	["frog_choir_lily_pads", 127.5, -9.0, 1.2, 0.0, 0.0],
	["reed_ferry_dock_post", 130.0, -16.5, 1.15, 0.1, 0.0],
	["moss_bell_buoy", 145.0, -16.0, 1.15, 0.15, 0.0],
	["heron_fishing_perch", 158.0, -12.5, 1.15, -0.15, 0.8],
	["chorling_reed_swing", 152.0, -20.0, 1.15, 0.1, 0.9],
	["willow_root_bench", 115.0, -18.5, 1.15, -0.1, 0.9],
	["reed_weaver_frame", 115.0, -25.0, 1.15, 0.1, 0.9],
	["peat_tea_table", 121.0, -26.5, 1.15, 0.0, 0.0],
	["marsh_lantern_row", 141.5, -24.0, 1.2, 0.0, 0.0],
	["dew_net_gate", 113.5, -45.0, 1.15, 0.2, -1.0],
	["owl_roost_arch", 166.0, -43.0, 1.2, 0.0, -1.0],
]

func _willowmere_batch2() -> void:
	_place_reedmarsh_plan("willowmere_batch2", WILLOWMERE_BATCH2_PLAN, 1.7)

## Willowmere batch 3 kit (art/models/willowmere_batch3,
## docs/WILLOWMERE_BATCH3.md): Reedmarsh dusk dressing placed in
## the gaps the story set (north strip) and batch 2 (pond shores)
## left, replace/merge with no stacking: frog rain barrels and
## owl letter perch on the west south strip, chalk hand board and
## turtle shell shelter at the west thresholds, moss bell chimes
## and tea trolley mid-marsh, sorting table / mirror stones /
## Chorling open ring along the south strip, berry pie stand and
## ear ring post on the east bank, dusk ferry lantern mast on the
## west pond south shore. Roads (z~-33..-36, cross x~134-140),
## waystone (135,-37.8), Sunken Hollow door (150,-41), every
## Reedmarsh creature spawn, story/batch2 props, pond water and
## camera line kept clear. Colliders on landmarks only; Chorling
## open ring feet only, walk-through open, never caged. Kit
## landmarks cull at 58 m, shared vertex-colour material, shadow
## off, no new lights: 12 draw calls only near Reedmarsh.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WILLOWMERE_BATCH3_PLAN := [
	["turtle_tide_letter_sorting_table", 144.0, -7.5, 1.15, -0.1, 0.9],
	["frog_rain_barrel_choir", 117.0, -5.5, 1.15, 0.1, 0.0],
	["chalk_hand_waystone_board", 112.5, -30.8, 1.15, 0.15, 0.9],
	["ear_ring_listening_post", 167.0, -29.5, 1.15, -0.1, 0.9],
	["moss_bell_chime_stand", 133.0, -29.0, 1.15, 0.0, 0.9],
	["chorling_dusk_open_ring", 161.0, -5.0, 1.15, 0.1, -1.0],
	["three_reflections_mirror_stones", 149.0, -10.5, 1.2, 0.0, 0.0],
	["dusk_ferry_lantern_mast", 124.5, -20.5, 1.15, -0.1, 0.0],
	["owl_letter_perch_stand", 112.0, -10.5, 1.15, 0.1, 0.9],
	["willow_lily_tea_trolley", 138.5, -20.0, 1.15, -0.15, 0.9],
	["marsh_berry_pie_stand", 167.0, -20.0, 1.15, 0.1, 0.9],
	["turtle_shell_rain_shelter", 112.5, -39.5, 1.15, 0.2, 0.9],
]

func _willowmere_batch3() -> void:
	_place_reedmarsh_plan("willowmere_batch3", WILLOWMERE_BATCH3_PLAN, 0.95)

## Willowmere batch 4 kit (art/models/willowmere_batch4,
## docs/WILLOWMERE_BATCH4.md): Reedmarsh ferry-day dressing in
## the gaps story/batch2/batch3 left, replace/merge, no stacking:
## chalk hand ferry sign + moss bell rain chain on the west bank,
## metronome + moth lantern garden on the south strip, sun dial
## west-mid, ticket booth + flag rack mid-east, reading nook +
## Chorling lantern float on the east bank, owl letter locker +
## tea table + ear ring echo bench on the north strip clear of
## the long road. Roads (z~-33..-36, cross x~134-140), waystone
## (135,-37.8), Sunken Hollow door (150,-41), every Reedmarsh
## creature spawn, story/batch2/batch3 props, pond water and
## camera line kept clear. Colliders on landmarks only; Chorling
## lantern float feet only, walk-through open, never caged. Kit
## landmarks cull at 58 m, shared vertex-colour material, shadow
## off, no new lights: 12 draw calls only near Reedmarsh.
## Rows: [kind, x, z, scale, yaw, collider block (0 = none,
## -1 = feet only, walk-through stays open)].
const WILLOWMERE_BATCH4_PLAN := [
	["frog_croak_metronome_post", 130.0, -4.0, 1.15, 0.1, 0.0],
	["turtle_ferry_ticket_booth", 148.0, -24.0, 1.15, -0.1, 0.9],
	["owl_night_letter_locker", 138.0, -47.0, 1.15, 0.0, 0.9],
	["moss_bell_rain_chain", 113.0, -22.0, 1.15, -0.1, 0.0],
	["chalk_hand_ferry_sign", 112.0, -16.5, 1.15, 0.15, 0.9],
	["ear_ring_echo_bench", 163.0, -46.5, 1.15, -0.1, 0.9],
	["chorling_lantern_ferry_float", 166.0, -11.0, 1.15, 0.1, -1.0],
	["willow_shade_reading_nook", 155.0, -14.0, 1.15, -0.15, 0.9],
	["reed_umbrella_tea_table", 117.0, -48.0, 1.15, 0.1, 0.9],
	["lily_ferry_flag_rack", 160.0, -37.5, 1.15, 0.0, 0.9],
	["marsh_moth_lantern_garden", 121.0, -2.0, 1.15, -0.1, 0.0],
	["turtle_sun_dial_garden", 124.0, -29.0, 1.15, 0.1, 0.0],
]

func _willowmere_batch4() -> void:
	_place_reedmarsh_plan("willowmere_batch4", WILLOWMERE_BATCH4_PLAN, 0.85)

## Willowmere batch 5 kit (art/models/willowmere_batch5,
## docs/WILLOWMERE_BATCH5.md): Reedmarsh whisper-chain dressing
## in gaps story/batch2/batch3/batch4 left, replace/merge, no
## stacking. Roads, waystone, Sunken Hollow door, spawns, prior
## kits, pond water and camera line kept clear (placement smoke).
## Colliders on landmarks only; Chorling moon raft + moss bell
## gate feet only, walk-through open, never caged. 58 m cull,
## shared vertex-colour material, shadow off, no new lights.
const WILLOWMERE_BATCH5_PLAN := [
	["rat_reed_letter_sorter", 143.5, -3.0, 1.15, 0.1, 0.9],
	["salamander_ember_tea_stove", 149.0, -3.0, 1.15, -0.1, 0.9],
	["fox_scarf_marsh_stand", 163.0, -25.0, 1.15, 0.1, 0.9],
	["moss_bell_fog_chime_gate", 130.0, -23.0, 1.15, 0.0, -1.0],
	["chalk_hand_mudprint_path", 127.0, -17.0, 1.15, 0.15, 0.0],
	["ear_ring_whisper_well", 157.0, -19.0, 1.15, -0.1, 0.9],
	["chorling_moon_raft_nook", 167.0, -3.0, 1.15, 0.1, -1.0],
	["heron_lookout_perch", 113.0, -3.0, 1.15, 0.0, 0.0],
	["snail_post_box_garden", 143.0, -29.0, 1.15, -0.1, 0.9],
	["firefly_jar_library", 145.0, -47.5, 1.15, 0.1, 0.9],
	["willow_root_footbridge", 123.0, -47.5, 1.15, 0.0, 0.0],
	["chapter_lantern_causeway", 155.0, -39.0, 1.15, -0.1, 0.0],
]

func _willowmere_batch5() -> void:
	_place_reedmarsh_plan("willowmere_batch5", WILLOWMERE_BATCH5_PLAN, 0.95)

## Willowmere batch 6 kit (art/models/willowmere_batch6,
## docs/WILLOWMERE_BATCH6.md): tide-letter / kettle-landing /
## reedmarsh dressing in gaps story/batch2-5 left, replace/merge,
## no stacking. Roads, waystone, Sunken Hollow door, spawns, prior
## kits, pond water and camera line kept clear (placement smoke).
## Colliders on landmarks only; boardwalk + Chorling perch arch
## feet only, walk-through open, never caged. 58 m cull, shared
## vertex-colour material, shadow off, no new lights.
const WILLOWMERE_BATCH6_PLAN := [
	["tide_gauge_float_post", 166.5, -15.5, 1.15, 0.1, 0.9],
	["tide_letter_drying_rack", 153.5, -2.0, 1.15, -0.1, 0.9],
	["reed_harvest_rick", 126.0, -2.0, 1.15, 0.1, 0.9],
	["ferry_kettle_tripod", 150.0, -15.5, 1.15, -0.1, 0.9],
	["lily_lantern_float_trio", 161.5, -9.5, 1.15, 0.1, 0.0],
	["stilt_boardwalk_segment", 144.5, -20.5, 1.15, 0.0, -1.0],
	["dew_collector_funnel", 116.0, -13.5, 1.15, -0.1, 0.0],
	["three_voice_choir_stones", 133.0, -48.5, 1.15, 0.1, 0.9],
	["turtle_basking_log_ramp", 161.5, -20.5, 1.15, -0.1, 0.0],
	["frog_chorus_stepping_stones", 125.5, -24.5, 1.15, 0.1, 0.0],
	["ferry_rope_coil_bollard", 139.0, -10.0, 1.15, -0.1, 0.9],
	["chorling_reed_perch_arch", 158.0, -48.5, 1.15, 0.1, -1.0],
]

func _willowmere_batch6() -> void:
	_place_reedmarsh_plan("willowmere_batch6", WILLOWMERE_BATCH6_PLAN, 0.95)

## VFX kit (art/models/vfx, docs/VFX_KIT.md) anchors, placed #243 and
## animated by scripts/vfx_anchor_motion.gd (slow Y spin for the
## spirals/rings, lantern sway, base-anchored pulse; reduced-motion
## and 64 m range gated, transform-only). Effect proxies are
## non-physical ambient anchors at thematic shrine/region spots, no
## colliders, via landmark(): 58 m visibility cull + shadow off +
## shared vertex-colour material, no new lights (draw-call ratchet:
## 12 draws only within 58 m of each prop). Ember swirl sits SE of
## the Emberdeep forge heart (was exactly on it); lantern halo in
## the Chimecross north garden (was on the river line x~8).
## Rows: [kind, x, z, scale, yaw, block (0 = none)].
const VFX_PLAN := [
	["bell_chime_rings", -13.0, 14.0, 1.2, 0.0, 0.0],
	["rain_bell_splash", 60.0, -43.0, 1.15, 0.1, 0.0],
	["frost_peal_burst", -8.0, -47.0, 1.2, 0.0, 0.0],
	["thunder_toll_arc", 92.0, -38.0, 1.2, -0.1, 0.0],
	["moss_spore_puff", 11.0, -43.5, 1.15, 0.2, 0.0],
	["ember_spark_swirl", 189.0, 10.5, 1.15, 0.0, 0.0],
	["dew_mist_curl", 131.0, -11.0, 1.15, -0.15, 0.0],
	["leaf_gust_spiral", 30.0, 16.0, 1.15, 0.1, 0.0],
	["starfall_glimmer", 252.0, -24.0, 1.2, 0.0, 0.0],
	["root_growth_burst", 16.0, 42.0, 1.15, -0.2, 0.0],
	["tide_foam_ring", 190.0, -22.0, 1.15, 0.15, 0.0],
	["lantern_glow_halo", 4.0, -13.0, 1.15, 0.0, 0.0],
]

func _place_plan(kit: String, plan: Array) -> void:
	for row in plan:
		var at := Vector3(row[1], 0, row[2])
		var block: float = row[5]
		landmark(kit + "/" + row[0], at, row[3], row[4],
			block if block > 0.0 else 0.0)
		_remember(at)
		if block < 0.0:
			for side in [-1.0, 1.0]:
				world._collider(at + Vector3(side * 1.6, 0.5, 0),
					Vector3(0.6, 1, 0.9))

func _vfx_placement() -> void:
	const Motion := preload("res://scripts/vfx_anchor_motion.gd")
	for i in VFX_PLAN.size():
		var row: Array = VFX_PLAN[i]
		var at := Vector3(row[1], 0, row[2])
		var anchor := landmark("vfx/" + row[0], at, row[3], row[4], 0.0)
		anchor.name = "VFX_" + row[0]
		anchor.set_meta("vfx_anchor", row[0])
		Motion.attach(anchor, world, row[0], i, Lite.on())
		_remember(at)


## Each far zone is dressed from its own list of trees, plants and lights.
func _far_reaches() -> void:
	_organic()
	for zone in Zones.LIST:
		_zone_lights(zone)

func _zone_lights(zone: Dictionary) -> void:
	for off in [Vector2(12, 14), Vector2(36, 12), Vector2(24, 30), Vector2(50, 36)]:
		world._light(Vector3(zone.at.x + off.x, 1.8, zone.at.y + off.y), zone.light, 1.2, 7.0, false)

## Groves and clearings instead of an even sprinkle, thinning out across borders into the neighbours.
func _organic() -> void:
	for zone in Zones.LIST:
		var area := Zones.rect(zone).grow(5.0).intersection(Biome.WORLD.grow(-0.8))
		for id in zone.trees:
			var big: bool = id in ["willow", "gold_tree", "snow_tree", "dead_tree"]
			_stand(id, 30 if big else 14, area, zone.name, 0.55 if id == "root_arch" else 0.65, 0.8 if id == "root_arch" else 1.2, 0.8 if big else 1.0)
		for id in zone.flora:
			var small: bool = id in ["crystals", "ice_spire", "shroom_violet", "shroom_amber"]
			_drift(id, 30 if id == "lilypad" else (90 if small else 190), area, zone.name, 0.15 if small else 0.8, 0.35 if small else 1.4)
	# reeds round every bank
	var reeds: Array[Transform3D] = []
	for w in Biome.PONDS:
		for n in int(w.z * 4.0):
			var turn := rng.randf() * TAU
			var at: Vector3 = Vector3(w.x, 0, w.y) + Vector3(cos(turn), 0, sin(turn)) * (w.z + rng.randf_range(0.1, 0.9))
			if not walkway(at):
				reeds.append(_xform(at, rng.randf_range(0.7, 1.1)))
	for i in 150:
		var z := rng.randf_range(-49.0, 49.0)
		var at := Vector3(Biome.river_x(z) + rng.randf_range(1.2, 1.9) * (1.0 if rng.randf() > 0.5 else -1.0), 0, z)
		if Biome.road_distance(Vector2(at.x, at.z)) > 1.2 and (absf(at.z) > 8.0 or at.x > 8.0):
			reeds.append(_xform(at, rng.randf_range(0.5, 0.9)))
	_instances("fern", reeds, false)
	for w in Biome.PONDS.slice(0, 4):
		pond(Vector3(w.x, 0, w.y), w.z * 0.7)

## How much of a land grows here: all at home, a little just across the border.
func _belongs(at: Vector3, land: String) -> float:
	if Biome.land(at) == land:
		return 1.0
	for off in [Vector3(5, 0, 0), Vector3(-5, 0, 0), Vector3(0, 0, 5), Vector3(0, 0, -5)]:
		if Biome.land(at + off) == land:
			return 0.25
	return 0.0

func _stand(id: String, count: int, area: Rect2, land: String, lo: float, hi: float, block: float) -> void:
	var spots: Array[Transform3D] = []
	var tries := 0
	var height: float = mesh_of(id).get_aabb().end.y
	while spots.size() < count and tries < count * 60:
		tries += 1
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		var s := rng.randf_range(lo, hi)
		var thick := Biome.noise(at.x * 0.8 + land.length() * 90.0, at.z * 0.8) > 0.12      # inside a grove
		if walkway(at, 0.8) or Biome.water_distance(Vector2(at.x, at.z)) < 0.8 or hides_road(at, height * s) or not _open(at, (1.0 if thick else 2.2) + block):
			continue
		if rng.randf() > _belongs(at, land) * (1.0 if thick else 0.06):
			continue
		_remember(at)
		spots.append(_xform(at, s))
		_chart(id, at)
		world._collider(at + Vector3(0, 0.5, 0), Vector3(block, 1, block) * s)
	_instances(id, spots, true)

func _drift(id: String, count: int, area: Rect2, land: String, lo: float, hi: float) -> void:
	# Tiny far-zone shrooms render the lean variant (QA 2026-12-19);
	# id stays authored so scatter noise/belonging are unchanged.
	var mesh_id := id + "_small" if id in ["shroom_violet", "shroom_amber"] else id
	var spots: Array[Transform3D] = []
	var tries := 0
	while spots.size() < count and tries < count * 20:
		tries += 1
		var at := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		var wet := Biome.water_distance(Vector2(at.x, at.z))
		if walkway(at, -0.3) or (wet < 0.2 and id != "lilypad") or (id == "lilypad" and wet > -0.3):
			continue
		var thick := Biome.noise(at.x * 1.9 + id.hash() % 100, at.z * 1.9) > 0.18
		if rng.randf() > _belongs(at, land) * (1.0 if thick else 0.08):
			continue
		spots.append(_xform(at, rng.randf_range(lo, hi)))
	_instances(mesh_id, spots.slice(0,int(spots.size()*0.24)) if Lite.on() else spots, false, Lite.on())

## Low heritage clusters augment the existing far-zone flora. Deterministic,
## separately seeded and streamed; no added collision, lights or enemy changes.
func _inner_heritage()->void:
	var kinds:=["reed","amber","glass","ember","star","root"]
	var random:=RandomNumberGenerator.new()
	random.seed=314219
	var evidence:Dictionary={}
	for i in Zones.LIST.size():
		var zone:Dictionary=Zones.LIST[i]
		var area:=Zones.rect(zone).grow(-2.0)
		var spots:Array[Transform3D]=[]
		var points:Array[Vector3]=[]
		var goal:=12 if Lite.on() else 24
		for attempt in 800:
			if spots.size()>=goal:break
			var at:=Vector3(random.randf_range(area.position.x,area.end.x),0,random.randf_range(area.position.y,area.end.y))
			if Biome.land(at)!=zone.name or walkway(at,1.0) or Biome.water_distance(Vector2(at.x,at.z))<1.1 or not _open(at,2.1):continue
			if points.any(func(other):return other.distance_to(at)<2.5):continue
			if at.distance_to(Zones.waystone(zone))<3.0:continue
			var blocked:=false
			for d in Zones.DUNGEONS.values():
				if at.distance_to(d.door)<3.0:blocked=true;break
			if blocked:continue
			for j in Zones.SPOTS.size():
				if at.distance_to(Zones.spawn_at(zone,j))<3.0:blocked=true;break
			if blocked:continue
			points.append(at)
			spots.append(Transform3D(Basis(Vector3.UP,random.randf_range(-PI,PI)).scaled(Vector3.ONE*random.randf_range(.65,1.0)),at))
		var start:int=world.world_stream.records.size()
		_instances("field_"+kinds[i],spots,false)
		evidence[zone.name]={"id":"field_"+kinds[i],"points":points,"first":start,"end":world.world_stream.records.size()}
	world.set_meta("inner_heritage",evidence)
