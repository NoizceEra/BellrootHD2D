extends SceneTree
## Emissive atlas collapse smoke (placement 2026-12-19 07:15 census:
## lantern_string 2 instances x 5 surfaces = 10 in-frustum at orchard,
## the largest named family; blossom/gold trees 3 emissive surfaces
## per MultiMesh patch; stall 5 glow hues). Emissive materials that
## differ only in albedo/emission/energy now share one surface with
## constant-UV albedo+emission atlas textures (StaticBatch.
## emissive_atlas_key), in both scenery._collapse_scatter (mesh_of)
## and StaticBatch.merged_prop_mesh (_prop/vistas/Lebellia).
## Guards locked here: geometry preserved exactly, atlas texels
## reproduce authored albedo and emission*energy, lone emissive
## surfaces stay verbatim, textured emissive never collapses,
## see-through fade still covers lanterns. Wave 35: roughness-
## mismatched emissive pairs (flower petal 0.7/eye 0.5, shroom cap
## 0.5/spot 0.4) collapse via a linear roughness atlas on the same
## constant UVs, 3 -> 2 surfaces per flora MultiMesh patch.
const Scenery := preload("res://scripts/scenery.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + label)


func _close(a: Color, b: Color, tol := 0.02) -> bool:
	return absf(a.r - b.r) < tol and absf(a.g - b.g) < tol and absf(a.b - b.b) < tol


func _raw_mesh(id: String) -> Mesh:
	var raw := (load("res://art/models/%s.glb" % id) as PackedScene).instantiate()
	var mesh: Mesh = (raw.find_children("*", "MeshInstance3D", true, false)[0]
		as MeshInstance3D).mesh
	raw.free()
	return mesh


func _totals(mesh: Mesh) -> Array:
	var verts := 0
	var indices := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		verts += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		indices += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
	return [verts, indices]


func _initialize() -> void:
	var scenery = Scenery.new()

	# Scatter/landmark path: lantern_string 5 -> 2 (wood + atlas),
	# blossom/gold trees 4 -> 2 (vertex-colour body + atlas).
	for row in [["lantern_string", 2], ["blossom_tree", 2], ["gold_tree", 2],
			["snow_tree", 2]]:
		var id: String = row[0]
		var mesh: Mesh = scenery.mesh_of(id)
		check(mesh != null, id + " mesh loads")
		if mesh == null:
			continue
		check(mesh.get_surface_count() == row[1],
			"%s surfaces %d == %d" % [id, mesh.get_surface_count(), row[1]])
		var raw := _raw_mesh(id)
		check(_totals(mesh) == _totals(raw), id + " verts/indices preserved")
		check(mesh.get_aabb().is_equal_approx(raw.get_aabb()), id + " AABB preserved")

	# Lantern atlas: 4 texels reproduce the authored lantern hues and
	# emission strength (energy 3 x albedo), UVs pinned per texel.
	var lantern: Mesh = scenery.mesh_of("lantern_string")
	var raw_lantern := _raw_mesh("lantern_string")
	var atlas_surf := -1
	for s in lantern.get_surface_count():
		var m := lantern.surface_get_material(s) as BaseMaterial3D
		if m != null and m.emission_enabled and m.emission_texture != null:
			atlas_surf = s
	check(atlas_surf >= 0, "lantern atlas surface exists")
	if atlas_surf >= 0:
		var m := lantern.surface_get_material(atlas_surf) as BaseMaterial3D
		check(m.albedo_texture != null, "lantern atlas albedo texture")
		check(m.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST,
			"lantern atlas nearest filter")
		check(absf(m.roughness - 0.5) < 0.001, "lantern atlas roughness 0.5 kept")
		check(m.roughness_texture == null,
			"uniform-roughness atlas stays scalar, no roughness texture")
		check(m.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER,
			"lantern atlas keeps see-through fade")
		var albedo_img := m.albedo_texture.get_image()
		var emission_img := m.emission_texture.get_image()
		check(albedo_img.get_width() == 4, "lantern atlas 4 texels")
		var authored: Array = []
		for s in raw_lantern.get_surface_count():
			var rm := raw_lantern.surface_get_material(s) as BaseMaterial3D
			if rm != null and rm.emission_enabled:
				authored.append(rm)
		check(authored.size() == 4, "authored lantern 4 emissive materials")
		for i in mini(4, authored.size()):
			var rm: BaseMaterial3D = authored[i]
			var texel_albedo := albedo_img.get_pixel(i, 0).srgb_to_linear()
			check(_close(texel_albedo, rm.albedo_color),
				"texel %d albedo %s ~= %s" % [i, texel_albedo, rm.albedo_color])
			var texel_glow := emission_img.get_pixel(i, 0).srgb_to_linear() \
				* m.emission_energy_multiplier
			var want := rm.emission * rm.emission_energy_multiplier
			check(_close(texel_glow, want, 0.05),
				"texel %d emission %s ~= %s" % [i, texel_glow, want])
		var uvs := lantern.surface_get_arrays(atlas_surf)[Mesh.ARRAY_TEX_UV] \
			as PackedVector2Array
		var texels := {}
		for uv in uvs:
			texels[uv] = true
		check(texels.size() == 4, "lantern UVs pinned to 4 texels, got %d" % texels.size())
		var colours: Variant = lantern.surface_get_arrays(atlas_surf)[Mesh.ARRAY_COLOR]
		check(colours == null or colours.is_empty(),
			"atlas surface carries no COLOR_0 (mesh_of material swap guard)")

	# Verbatim guard: lone emissive (spirit_lantern) stays authored.
	var spirit: Mesh = scenery.mesh_of("spirit_lantern")
	check(spirit.get_surface_count() == 2, "spirit_lantern stays 2 surfaces")
	for s in spirit.get_surface_count():
		var m := spirit.surface_get_material(s) as BaseMaterial3D
		check(m == null or m.emission_texture == null,
			"spirit_lantern surface %d not atlas-ified" % s)
	# Wave 35 roughness atlas: every flower/shroom scatter mesh
	# collapses petal+eye / cap+spot into one emissive surface
	# (3 -> 2), geometry and authored roughness preserved per texel.
	for id in ["flowers_pink", "flowers_gold", "flowers_blue",
			"shroom_violet", "shroom_teal", "shroom_amber",
			"shroom_violet_small", "shroom_teal_small",
			"shroom_amber_small"]:
		var flora: Mesh = scenery.mesh_of(id)
		check(flora.get_surface_count() == 2,
			"%s surfaces %d == 2" % [id, flora.get_surface_count()])
		var raw_flora := _raw_mesh(id)
		check(_totals(flora) == _totals(raw_flora),
			id + " verts/indices preserved")
		check(flora.get_aabb().is_equal_approx(raw_flora.get_aabb()),
			id + " AABB preserved")
		var glow_m: BaseMaterial3D = null
		for s in flora.get_surface_count():
			var fm := flora.surface_get_material(s) as BaseMaterial3D
			if fm != null and fm.emission_enabled:
				glow_m = fm
		check(glow_m != null and glow_m.emission_texture != null,
			id + " one emissive atlas surface")
		if glow_m == null:
			continue
		check(glow_m.roughness_texture != null,
			id + " roughness atlas texture present")
		check(absf(glow_m.roughness - 1.0) < 0.001,
			id + " scalar roughness is 1.0 multiplier")
		check(glow_m.roughness_texture_channel
			== BaseMaterial3D.TEXTURE_CHANNEL_RED,
			id + " roughness reads red channel")
		if glow_m.roughness_texture == null:
			continue
		var rough_img := glow_m.roughness_texture.get_image()
		check(rough_img.get_width() == 2, id + " roughness atlas 2 texels")
		var authored_rough: Array = []
		for s in raw_flora.get_surface_count():
			var rm := raw_flora.surface_get_material(s) as BaseMaterial3D
			if rm != null and rm.emission_enabled:
				authored_rough.append(rm.roughness)
		check(authored_rough.size() == 2, id + " authored 2 emissive")
		for i in mini(2, authored_rough.size()):
			var texel := rough_img.get_pixel(i, 0).r * glow_m.roughness
			check(absf(texel - authored_rough[i]) < 0.01,
				"%s texel %d roughness %.3f ~= %.3f"
				% [id, i, texel, authored_rough[i]])

	# Merged-prop path (_prop / vistas / Lebellia): lantern_string and
	# stall collapse there too, cached and geometry-preserving.
	for row in [["lantern_string", 2], ["stall", 2],
			["flowers_pink", 2], ["shroom_teal", 2]]:
		var id: String = row[0]
		var scene: PackedScene = load("res://art/models/%s.glb" % id)
		var merged := StaticBatch.merged_prop_mesh(scene)
		check(merged != null, id + " merged_prop_mesh builds")
		if merged == null:
			continue
		check(merged.get_surface_count() == row[1],
			"%s merged surfaces %d == %d" % [id, merged.get_surface_count(), row[1]])
		check(StaticBatch.merged_prop_mesh(scene) == merged, id + " merged cached")
		var glow_surfaces := 0
		for s in merged.get_surface_count():
			var m := merged.surface_get_material(s) as BaseMaterial3D
			if m != null and m.emission_enabled:
				glow_surfaces += 1
				check(m.emission_texture != null, id + " glow surface is atlas")
		check(glow_surfaces == 1, id + " one emissive surface, got %d" % glow_surfaces)

	# Key guards, synthetic: colour-only and roughness-only
	# differences share a key; texture and non-emissive never do.
	var a := StandardMaterial3D.new()
	a.emission_enabled = true
	a.albedo_color = Color.RED
	a.emission = Color.RED
	a.emission_energy_multiplier = 3.0
	a.roughness = 0.5
	var b := a.duplicate() as StandardMaterial3D
	b.albedo_color = Color.GREEN
	b.emission = Color.GREEN
	b.emission_energy_multiplier = 2.0
	check(not StaticBatch.emissive_atlas_key(a).is_empty(), "emissive key present")
	check(StaticBatch.emissive_atlas_key(a) == StaticBatch.emissive_atlas_key(b),
		"colour-only emissive pair shares key")
	var c := b.duplicate() as StandardMaterial3D
	c.roughness = 0.9
	check(StaticBatch.emissive_atlas_key(a) == StaticBatch.emissive_atlas_key(c),
		"roughness-only mismatch shares key (roughness atlas)")
	var g := b.duplicate() as StandardMaterial3D
	g.roughness_texture = ImageTexture.create_from_image(
		Image.create(1, 1, false, Image.FORMAT_RGBA8))
	check(StaticBatch.emissive_atlas_key(g).is_empty(),
		"roughness-textured emissive refused")
	var d := b.duplicate() as StandardMaterial3D
	d.albedo_texture = ImageTexture.create_from_image(
		Image.create(1, 1, false, Image.FORMAT_RGBA8))
	check(StaticBatch.emissive_atlas_key(d).is_empty(), "textured emissive refused")
	var e := b.duplicate() as StandardMaterial3D
	e.emission_enabled = false
	check(StaticBatch.emissive_atlas_key(e).is_empty(), "non-emissive refused")
	var f := b.duplicate() as StandardMaterial3D
	f.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	check(StaticBatch.emissive_atlas_key(f).is_empty(), "transparent emissive refused")

	print("emissive_atlas_collapse_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
