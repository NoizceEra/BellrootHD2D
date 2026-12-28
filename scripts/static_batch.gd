extends RefCounted
## Merges authored static boxes, cylinders, prisms and spheres that look the same into one mesh
## per material and 8 m map cell. Colliders are separate nodes and are not touched.
## A piece is left alone if code could find it again: named, grouped, carrying meta, hidden, or
## with a script or children. Cells stay small so culling and per-object light limits still work.
const CELL := 8.0
const MAX_SIZE := 14.0
static var _properties: Array[StringName] = []
static var _prop_meshes: Dictionary = {}

## Join a static multi-node prop GLB into one ArrayMesh, one surface per
## material — and since QA 2026-12-19, non-emissive materials that differ
## only in albedo collapse into one vertex-colour surface (fruit_tree
## 7 -> 2 surfaces: collapsed bark/leaf/fruit + emissive verbatim), the
## same trick scenery._collapse_scatter uses for MultiMesh patches.
## (QA 2026-12-18 orchard/roots draw slice: fruit_tree is 75
## MeshInstance3D nodes / 7 materials, arch 72/4, bell_tower 97/8 — each
## node a main-pass draw plus a shadow draw, unculled, and StaticBatch
## merge() cannot touch GLB instances). Cached per scene so repeated
## placements share the mesh. Returns null (caller instantiates the GLB
## as before) if the scene holds anything but plain opaque mesh nodes:
## scripts, lights, skeletons, overrides or transparent materials keep
## their authored structure. Relative transforms are baked; the caller
## still positions/scales/rotates the returned mesh's parent as before.
static func merged_prop_mesh(scene: PackedScene) -> ArrayMesh:
	var key := scene.resource_path
	if key.is_empty():
		return null
	if _prop_meshes.has(key):
		return _prop_meshes[key]
	var root := scene.instantiate() as Node3D
	if root == null:
		return null
	var groups := {}
	var order: Array = []
	var stack: Array = []
	for child in root.get_children():
		stack.append([child, Transform3D.IDENTITY])
	var ok := true
	while ok and not stack.is_empty():
		var entry: Array = stack.pop_back()
		var node: Node = entry[0]
		var parent_xform: Transform3D = entry[1]
		if not node is Node3D or node.get_script() != null:
			ok = false
			break
		var xform := parent_xform * (node as Node3D).transform
		for child in node.get_children():
			stack.append([child, xform])
		if not node is MeshInstance3D:
			if node.get_child_count() == 0:
				ok = false
			continue
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.material_override != null or mi.skin != null:
			ok = false
			break
		for s in mi.mesh.get_surface_count():
			var material := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				ok = false
				break
			var arrays := mi.mesh.surface_get_arrays(s)
			var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			if verts.is_empty():
				continue
			# Collapse key: materials identical except albedo_color and
			# safe to bake (opaque, untextured, non-emissive, no COLOR_0
			# of their own) share one vertex-colour surface. Anything
			# else keeps its own material group exactly as before.
			var surf_colours: Variant = arrays[Mesh.ARRAY_COLOR]
			var collapsible: bool = not material.emission_enabled \
					and material.albedo_texture == null and material.next_pass == null \
					and material.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED \
					and material.albedo_color.a >= 1.0 \
					and (surf_colours == null or surf_colours.is_empty())
			var emissive_key := "" if collapsible else emissive_atlas_key(material)
			var group_key: Variant = _collapse_key(material) if collapsible \
					else ("emissive:" + emissive_key if not emissive_key.is_empty() else material)
			if not groups.has(group_key):
				groups[group_key] = {
					"vertex": PackedVector3Array(), "normal": PackedVector3Array(),
					"tangent": PackedFloat32Array(), "uv": PackedVector2Array(),
					"index": PackedInt32Array(), "color": PackedColorArray(),
					"material": material, "collapsed": collapsible,
					"emissive": not emissive_key.is_empty(),
					"pairs": [], "pair_index": {}, "materials": {},
					"has_color": collapsible or (emissive_key.is_empty()
						and surf_colours != null and not surf_colours.is_empty()),
				}
				order.append(group_key)
			var emissive_uv := Vector2.ZERO
			if not emissive_key.is_empty():
				var pair := [material.albedo_color,
					material.emission * material.emission_energy_multiplier,
					material.roughness]
				var pair_key := var_to_str(pair)
				var known: Dictionary = groups[group_key]
				if not known.pair_index.has(pair_key):
					known.pair_index[pair_key] = known.pairs.size()
					known.pairs.append(pair)
				known.materials[material.get_instance_id()] = true
				groups[group_key] = known
				emissive_uv = Vector2(known.pair_index[pair_key] + 0.5, 0.5)
			# Packed arrays are value types: accumulate in locals pulled
			# from the group, then store them back once per surface.
			var g: Dictionary = groups[group_key]
			var out_vertex: PackedVector3Array = g.vertex
			var out_normal: PackedVector3Array = g.normal
			var out_tangent: PackedFloat32Array = g.tangent
			var out_uv: PackedVector2Array = g.uv
			var out_index: PackedInt32Array = g.index
			var out_color: PackedColorArray = g.color
			if collapsible:
				for i in verts.size():
					out_color.append(material.albedo_color)
			elif surf_colours != null and not surf_colours.is_empty():
				out_color.append_array(surf_colours)
			var base := out_vertex.size()
			var normal_xform := xform.basis.inverse().transposed()
			var flip := xform.basis.determinant() < 0.0
			for v in verts:
				out_vertex.append(xform * v)
			var normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
			for i in verts.size():
				var n := normal_xform * normals[i] if i < normals.size() else Vector3.UP
				out_normal.append(n.normalized())
			var tangents := arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array
			for i in verts.size():
				if tangents.size() >= (i + 1) * 4:
					var t := (xform.basis * Vector3(tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2])).normalized()
					out_tangent.append_array(PackedFloat32Array([t.x, t.y, t.z, -tangents[i * 4 + 3] if flip else tangents[i * 4 + 3]]))
				else:
					out_tangent.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			var uvs := arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
			for i in verts.size():
				# Emissive-atlas groups: UV is the atlas texel (x still in
				# texel units; divided by the pair count once known).
				out_uv.append(emissive_uv if not emissive_key.is_empty()
					else (uvs[i] if i < uvs.size() else Vector2.ZERO))
			var indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
			if indices.is_empty():
				for i in verts.size():
					out_index.append(base + i)
			else:
				for index in indices:
					out_index.append(base + index)
			g["vertex"] = out_vertex
			g["normal"] = out_normal
			g["tangent"] = out_tangent
			g["uv"] = out_uv
			g["index"] = out_index
			g["color"] = out_color
			groups[group_key] = g
	root.free()
	if not ok or order.is_empty():
		return null
	var mesh := ArrayMesh.new()
	for group_key in order:
		var g: Dictionary = groups[group_key]
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		if g.emissive and g.pairs.size() > 1:
			var scaled_uv := PackedVector2Array()
			for uv in g.uv:
				scaled_uv.append(Vector2(uv.x / g.pairs.size(), uv.y))
			g["uv"] = scaled_uv
		data[Mesh.ARRAY_VERTEX] = g.vertex
		data[Mesh.ARRAY_NORMAL] = g.normal
		data[Mesh.ARRAY_TANGENT] = g.tangent
		data[Mesh.ARRAY_TEX_UV] = g.uv
		data[Mesh.ARRAY_INDEX] = g.index
		if g.has_color and (g.color as PackedColorArray).size() == (g.vertex as PackedVector3Array).size():
			data[Mesh.ARRAY_COLOR] = g.color
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
		var surface_material: Material = g.material
		if g.emissive and g.materials.size() > 1 and g.pairs.size() > 1:
			surface_material = emissive_atlas_material(g.material, g.pairs)
		elif g.collapsed:
			# Duplicate, never mutate the imported material: albedo now
			# lives per-vertex, everything else authored-identical.
			var baked := (g.material as BaseMaterial3D).duplicate() as BaseMaterial3D
			baked.albedo_color = Color.WHITE
			baked.vertex_color_use_as_albedo = true
			surface_material = baked
		mesh.surface_set_material(mesh.get_surface_count() - 1, surface_material)
	# Wave 40: body+glow pair -> one unified surface when safe.
	var unified := unify_body_glow(mesh)
	if unified != null:
		mesh = unified
	_prop_meshes[key] = mesh
	return mesh

## Fingerprint of every stored material property except albedo_color:
## two materials with the same key render identically once albedo is
## baked per-vertex, so they may share a surface.
static func _collapse_key(material: BaseMaterial3D) -> String:
	if _properties.is_empty():
		for p in material.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and not str(p.name).begins_with("resource_"):
				_properties.append(StringName(p.name))
	var values := PackedStringArray()
	for name in _properties:
		if name == &"albedo_color":
			continue
		var value: Variant = material.get(name)
		values.append(str(value.get_instance_id()) if value is Object else var_to_str(value))
	return "collapsed:" + "|".join(values)

## Emissive atlas collapse (placement 2026-12-19 07:15 census:
## lantern_string was the largest named in-frustum family at the
## orchard spot, 2 instances x 5 surfaces = 10, four of them emissive
## lantern hues; blossom/gold trees carried 3 emissive surfaces per
## MultiMesh patch, stall 5). Vertex colour cannot drive emission,
## but a constant-UV atlas can: emissive materials identical in every
## stored property except albedo/emission/energy share one surface
## whose albedo_texture and emission_texture are 1-row atlases of the
## authored colours (sRGB-encoded texels, nearest filter, UV pinned
## to the texel centre, so sampling is exact up to 8-bit texel
## quantisation) and whose emission energy is the largest authored
## emission channel, factored out of the emission texels. Diffuse,
## emission hue/strength, culling and shadow behaviour are unchanged.
## Roughness may differ per member (wave 35: flower petal 0.7 vs eye
## 0.5, shroom cap 0.5 vs spot 0.4 kept every flora MultiMesh patch
## at 3 surfaces): it rides the same constant-UV atlas as a linear
## roughness_texture (red channel, scalar roughness 1.0 multiplier),
## so the pair collapses to one surface with authored roughness
## preserved to 8-bit texel quantisation. Anything textured,
## transparent, billboarded, triplanar,
## UV-transformed or vertex-colour-driven returns "" and stays
## verbatim, as does a lone emissive material (no win, no atlas).
static func emissive_atlas_key(material: BaseMaterial3D) -> String:
	if not material.emission_enabled or material.next_pass != null \
			or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
			or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
			or material.vertex_color_use_as_albedo \
			or material.emission_operator != BaseMaterial3D.EMISSION_OP_ADD \
			or material.emission_on_uv2 or material.uv1_triplanar \
			or material.uv1_scale != Vector3.ONE or material.uv1_offset != Vector3.ZERO \
			or material.albedo_color.a < 1.0 \
			or material.albedo_texture != null or material.emission_texture != null \
			or material.roughness_texture != null:
		return ""
	if _properties.is_empty():
		for prop in material.get_property_list():
			if prop.usage & PROPERTY_USAGE_STORAGE and not str(prop.name).begins_with("resource_"):
				_properties.append(StringName(prop.name))
	var values := PackedStringArray()
	for name in _properties:
		if name in [&"albedo_color", &"emission", &"emission_energy_multiplier",
				&"albedo_texture", &"emission_texture", &"texture_filter",
				&"roughness", &"roughness_texture", &"roughness_texture_channel"]:
			continue
		var value: Variant = material.get(name)
		if value is Texture2D:
			return ""
		values.append(str(value.get_instance_id()) if value is Object else var_to_str(value))
	return "|".join(values)


## Build the shared atlas material for one emissive group. pairs are
## [albedo, emission * energy, roughness] per distinct authored
## material, in
## texel order; the caller pins each vertex UV to (i + 0.5) / n, 0.5.
static func pair_roughness(pair: Array, template: BaseMaterial3D) -> float:
	return float(pair[2]) if pair.size() > 2 else template.roughness


static func emissive_atlas_material(template: BaseMaterial3D, pairs: Array) -> BaseMaterial3D:
	var peak := 0.0
	for pair in pairs:
		var glow: Color = pair[1]
		peak = maxf(peak, maxf(glow.r, maxf(glow.g, glow.b)))
	if peak <= 0.0:
		peak = 1.0
	var albedo_img := Image.create(pairs.size(), 1, false, Image.FORMAT_RGBA8)
	var emission_img := Image.create(pairs.size(), 1, false, Image.FORMAT_RGBA8)
	var roughness_img := Image.create(pairs.size(), 1, false, Image.FORMAT_RGBA8)
	var roughness_varies := false
	for i in pairs.size():
		var albedo: Color = pairs[i][0]
		var glow: Color = pairs[i][1]
		albedo_img.set_pixel(i, 0, Color(albedo.r, albedo.g, albedo.b).linear_to_srgb())
		emission_img.set_pixel(i, 0,
			Color(glow.r / peak, glow.g / peak, glow.b / peak).linear_to_srgb())
		# Roughness texels are linear data (no sRGB encode): the
		# shader multiplies scalar roughness by the red channel.
		var rough: float = pair_roughness(pairs[i], template)
		if absf(rough - pair_roughness(pairs[0], template)) > 0.001:
			roughness_varies = true
		roughness_img.set_pixel(i, 0, Color(rough, rough, rough))
	var baked := template.duplicate() as BaseMaterial3D
	baked.albedo_color = Color.WHITE
	baked.albedo_texture = ImageTexture.create_from_image(albedo_img)
	baked.emission = Color.WHITE
	# Multiply, not the authored Add (wave 40): Add sums the white
	# emission colour x peak ON TOP of the texel, blowing every glow
	# texel to white (pink petals rendered white); Multiply makes
	# texel x white x peak the authored emission exactly.
	baked.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	baked.emission_energy_multiplier = peak
	baked.emission_texture = ImageTexture.create_from_image(emission_img)
	baked.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if roughness_varies:
		baked.roughness = 1.0
		baked.roughness_texture = ImageTexture.create_from_image(roughness_img)
		baked.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	else:
		# Uniform authored roughness stays scalar (no extra texture
		# bind for lantern/tree atlases that never split on it).
		baked.roughness = pair_roughness(pairs[0], template)
		baked.roughness_texture = null
	return baked


## Unified body+glow surface (opt wave 40 census): after the collapses
## above, the largest remaining in-frustum family was two-surface
## meshes — a non-emissive body (vertex-colour collapsed or plain
## albedo) plus one emissive surface (atlas or lone verbatim) — 52
## shadow-off + 20 shadow-on MultiMesh patches and ~60 MeshInstances
## resident at the orchard spot, each surface a main draw and the
## shadow-on ones a draw per PSSM split. The pair unifies into ONE
## surface: the emissive atlas gains a leading body texel (albedo
## white, emission black, body roughness), body albedo rides vertex
## colour (already there for collapsed bodies; plain bodies fill it
## per-vertex), glow vertices get white vertex colour and their UVs
## shift one texel. Geometry, normals, tangents and winding are
## verbatim; authored albedo/emission/roughness are preserved to the
## same 8-bit texel quantisation the emissive atlas already accepts.
## Refuses (returns null, caller keeps the two surfaces) unless the
## materials are fingerprint-identical except albedo/emission/
## roughness/vertex-colour/texture-filter, both opaque non-billboard
## non-triplanar with no other UV-sampled texture (UVs are pinned to
## texels), and neither surface carries UV2/custom/bone arrays.
## Unified materials are cached by content so identical glow pairs
## share one material object and still join across prop types in
## join_kit_landmarks; see_through duplicates before mutating fade.
static var _unified_materials: Dictionary = {}

static func unify_body_glow(mesh: ArrayMesh) -> ArrayMesh:
	if mesh == null or mesh.get_surface_count() != 2:
		return null
	var body := -1
	var glow := -1
	for s in 2:
		var m := mesh.surface_get_material(s) as BaseMaterial3D
		if m == null or mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return null
		if m.emission_enabled:
			if glow >= 0:
				return null
			glow = s
		else:
			if body >= 0:
				return null
			body = s
	if body < 0 or glow < 0:
		return null
	var body_mat := mesh.surface_get_material(body) as BaseMaterial3D
	var glow_mat := mesh.surface_get_material(glow) as BaseMaterial3D
	for m in [body_mat, glow_mat]:
		if m.next_pass != null \
				or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
				or m.uv1_triplanar or m.emission_on_uv2 \
				or m.albedo_color.a < 1.0:
			return null
	if body_mat.albedo_texture != null or body_mat.emission_texture != null \
			or body_mat.roughness_texture != null or glow_mat.vertex_color_use_as_albedo:
		return null
	# Fingerprint-identical except the channels the atlas/vertex
	# colour now carry; any other texture would sample pinned UVs.
	if _properties.is_empty():
		for prop in body_mat.get_property_list():
			if prop.usage & PROPERTY_USAGE_STORAGE \
					and not str(prop.name).begins_with("resource_"):
				_properties.append(StringName(prop.name))
	var excluded := [&"albedo_color", &"albedo_texture", &"emission",
		&"emission_enabled", &"emission_energy_multiplier",
		&"emission_operator",
		&"emission_texture", &"roughness", &"roughness_texture",
		&"roughness_texture_channel", &"vertex_color_use_as_albedo",
		&"texture_filter"]
	var print_parts := PackedStringArray()
	for name in _properties:
		var bv: Variant = body_mat.get(name)
		var gv: Variant = glow_mat.get(name)
		if bv is Texture2D or gv is Texture2D:
			if name not in [&"albedo_texture", &"emission_texture",
					&"roughness_texture"]:
				return null
			continue
		if name in excluded:
			continue
		var bs := str(bv.get_instance_id()) if bv is Object else var_to_str(bv)
		var gs := str(gv.get_instance_id()) if gv is Object else var_to_str(gv)
		if bs != gs:
			return null
		print_parts.append(bs)
	# Glow texels: copy the atlas verbatim, or synthesise one texel
	# from the lone verbatim emissive material.
	var glow_albedo: Array[Color] = []
	var glow_emission: Array[Color] = []
	var glow_rough: Array[float] = []
	var peak := glow_mat.emission_energy_multiplier
	if glow_mat.emission_texture != null:
		if glow_mat.albedo_texture == null:
			return null
		var a_img := glow_mat.albedo_texture.get_image()
		var e_img := glow_mat.emission_texture.get_image()
		if a_img == null or e_img == null or a_img.get_height() != 1 \
				or e_img.get_width() != a_img.get_width() \
				or a_img.get_width() < 1:
			return null
		var r_img: Image = null
		if glow_mat.roughness_texture != null:
			r_img = glow_mat.roughness_texture.get_image()
			if r_img == null or r_img.get_width() != a_img.get_width():
				return null
		for i in a_img.get_width():
			glow_albedo.append(a_img.get_pixel(i, 0))
			glow_emission.append(e_img.get_pixel(i, 0))
			glow_rough.append(r_img.get_pixel(i, 0).r * glow_mat.roughness
				if r_img != null else glow_mat.roughness)
	else:
		if glow_mat.albedo_texture != null or glow_mat.roughness_texture != null:
			return null
		var glow_colour: Color = glow_mat.emission * peak
		peak = maxf(glow_colour.r, maxf(glow_colour.g, glow_colour.b))
		if peak <= 0.0:
			peak = 1.0
		glow_albedo.append(Color(glow_mat.albedo_color.r,
			glow_mat.albedo_color.g, glow_mat.albedo_color.b).linear_to_srgb())
		glow_emission.append(Color(glow_colour.r / peak,
			glow_colour.g / peak, glow_colour.b / peak).linear_to_srgb())
		glow_rough.append(glow_mat.roughness)
	# Vertex data: body first (UV texel 0), then glow (texels 1..n).
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	var texels := glow_albedo.size() + 1
	for s in [body, glow]:
		var arrays := mesh.surface_get_arrays(s)
		for extra in [Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0,
				Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3,
				Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
			var arr: Variant = arrays[extra]
			if arr != null and not arr.is_empty():
				return null
		var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var norms := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
		if verts.is_empty() or norms.size() != verts.size():
			return null
		var base := vertices.size()
		vertices.append_array(verts)
		normals.append_array(norms)
		var src_tangents: Variant = arrays[Mesh.ARRAY_TANGENT]
		if src_tangents != null and src_tangents.size() >= verts.size() * 4:
			tangents.append_array(src_tangents)
		else:
			for i in verts.size():
				tangents.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		var src_colours: Variant = arrays[Mesh.ARRAY_COLOR]
		var src_uvs: Variant = arrays[Mesh.ARRAY_TEX_UV]
		for i in verts.size():
			if s == body:
				uvs.append(Vector2(0.5 / texels, 0.5))
				if body_mat.vertex_color_use_as_albedo:
					if src_colours == null or src_colours.size() != verts.size():
						return null
					colours.append(src_colours[i] * body_mat.albedo_color)
				else:
					colours.append(body_mat.albedo_color)
			else:
				var slot := 0
				if glow_albedo.size() > 1:
					if src_uvs == null or src_uvs.size() != verts.size():
						return null
					slot = clampi(int(src_uvs[i].x * glow_albedo.size()),
						0, glow_albedo.size() - 1)
				uvs.append(Vector2((slot + 1.5) / texels, 0.5))
				colours.append(Color.WHITE)
		var src_indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
		if src_indices.is_empty():
			for i in verts.size():
				indices.append(base + i)
		else:
			for index in src_indices:
				indices.append(base + index)
	# Unified material, cached by content (fingerprint + texels).
	var key_parts := PackedStringArray(print_parts)
	key_parts.append(var_to_str([body_mat.roughness, peak, glow_albedo,
		glow_emission, glow_rough]))
	var cache_key := "|".join(key_parts)
	var material: BaseMaterial3D = _unified_materials.get(cache_key)
	if material == null:
		var albedo_img := Image.create(texels, 1, false, Image.FORMAT_RGBA8)
		var emission_img := Image.create(texels, 1, false, Image.FORMAT_RGBA8)
		albedo_img.set_pixel(0, 0, Color.WHITE)
		emission_img.set_pixel(0, 0, Color(0, 0, 0, 1))
		for i in glow_albedo.size():
			albedo_img.set_pixel(i + 1, 0, glow_albedo[i])
			emission_img.set_pixel(i + 1, 0, glow_emission[i])
		material = glow_mat.duplicate() as BaseMaterial3D
		material.albedo_color = Color.WHITE
		material.albedo_texture = ImageTexture.create_from_image(albedo_img)
		material.vertex_color_use_as_albedo = true
		material.emission_enabled = true
		material.emission = Color.WHITE
		# Multiply: the body texel is emission-black and must stay
		# dark; Add would sum white x peak over the whole surface.
		material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		material.emission_energy_multiplier = peak
		material.emission_texture = ImageTexture.create_from_image(emission_img)
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		var rough_varies := false
		for r in glow_rough:
			if absf(r - body_mat.roughness) > 0.001:
				rough_varies = true
		if rough_varies:
			var rough_img := Image.create(texels, 1, false, Image.FORMAT_RGBA8)
			rough_img.set_pixel(0, 0, Color(body_mat.roughness,
				body_mat.roughness, body_mat.roughness))
			for i in glow_rough.size():
				rough_img.set_pixel(i + 1, 0,
					Color(glow_rough[i], glow_rough[i], glow_rough[i]))
			material.roughness = 1.0
			material.roughness_texture = ImageTexture.create_from_image(rough_img)
			material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		else:
			material.roughness = body_mat.roughness
			material.roughness_texture = null
		_unified_materials[cache_key] = material
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TANGENT] = tangents
	data[Mesh.ARRAY_TEX_UV] = uvs
	data[Mesh.ARRAY_COLOR] = colours
	data[Mesh.ARRAY_INDEX] = indices
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	out.surface_set_material(0, material)
	out.surface_set_name(0, mesh.surface_get_name(body))
	return out


## Join a visibility-toggle holder's prims in place (placement
## 2026-12-21): JOIN_EXCLUDE holders (LanternVigil, FenGather_) keep
## their named holder so refresh_* toggles work, but their unnamed
## prim children sat range-0/shadow-on because the streamed join
## must not bake them into the region group. Group direct prim
## children by material fingerprint only (no 8 m cell split — the
## holder is one small prop; merge() split the vigil's 4 posts
## across cells), bake via _join (58+6 range), shadow off (small
## lantern props, Lebellia festival #627 precedent). Non-mesh
## children (gather labels) stay; a mesh child that is not
## _is_static refuses the whole holder untouched. Returns meshes
## after joining, or -1 on refusal.
static func join_toggle_holder(holder: Node) -> int:
	var buckets := {}
	var prints := {}
	for child in holder.get_children():
		if not child is MeshInstance3D:
			continue
		if not _is_static(child):
			return -1
		var piece := child as MeshInstance3D
		var material := piece.material_override as StandardMaterial3D
		var id := material.get_instance_id()
		if not prints.has(id):
			prints[id] = _fingerprint(material)
		if not buckets.has(prints[id]):
			buckets[prints[id]] = []
		buckets[prints[id]].append(piece)
	for pieces: Array in buckets.values():
		_join(holder, pieces)
	var meshes := holder.find_children("*", "MeshInstance3D", true, false)
	for m in meshes:
		(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cull_unmerged(holder)  # stamps holder labels 58+6; joined meshes already ranged
	return meshes.size()


static func merge(parent: Node, first := 0) -> void:
	var buckets := {}
	var prints := {}
	for child in parent.get_children().slice(first):
		if not _is_static(child):
			continue
		var piece := child as MeshInstance3D
		var material := piece.material_override as StandardMaterial3D
		var id := material.get_instance_id()
		if not prints.has(id):
			prints[id] = _fingerprint(material)
		var key := [prints[id], piece.cast_shadow, floori(piece.position.x / CELL), floori(piece.position.z / CELL)]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(piece)
	for pieces: Array in buckets.values():
		if pieces.size() > 1:
			_join(parent, pieces)
		else:
			# Draw-call ratchet (foundry 22:00): a singleton bucket (one
			# piece alone in its material/shadow/8 m cell) used to stay
			# unculled forever, drawing at any distance on the mainland
			# (incl. dense Orchard/Roots), in Lebellia/Cloudgrove and in
			# streamed regions/rooms — while merged cells cull at 58 m.
			# _is_static already guarantees the piece is an unnamed,
			# opaque primitive under MAX_SIZE, so it is never a far
			# backdrop; give it the merged-cell range in place. Position,
			# shadow mode and visuals inside the range are unchanged.
			# Merge calls are one-shot per build step (later calls slice
			# from an offset past these children), so the range cannot
			# block a later intended merge.
			var piece := pieces[0] as MeshInstance3D
			piece.visibility_range_end = 58.0
			piece.visibility_range_end_margin = 6.0
	cull_unmerged(parent, first)
	shadow_off_ground_hugging(parent, first)

## Cull-only pass for pieces merge() must not touch (QA 2026-12-19
## census: 224 unnamed small primitives sat far-unculled at the orchard
## spot — shader/transparent/normal-mapped materials, non-uniform
## scale, or pieces built after the merge call, e.g. Interiors).
## Range-culling is material- and scale-agnostic and removes nothing,
## so held references stay valid and a moved piece still culls by its
## live distance. Same findable guards as _is_static (unnamed, no
## script/groups/meta/children) plus PrimitiveMesh under MAX_SIZE, so
## named landmarks, ground slabs and far backdrops keep their range.
## Nested pieces (opt 2026-12-19 02:45 census): the largest remaining
## far-unculled family at orchard/roots was unnamed small primitives
## under plain holder groups (Sphere/Torus/Cylinder/Prism, 30+ surfaces
## >82 m per spot) — direct-children-only passes never reached them.
## The walk therefore descends through plain unnamed Node3D holders
## (no script/groups/meta) and applies the same guards at any depth;
## scripted, named, grouped or meta holders are not descended into, so
## actor rigs and findable composites keep their authored range.
static func cull_unmerged(parent: Node, first := 0) -> void:
	var stack: Array = parent.get_children().slice(first)
	while not stack.is_empty():
		var child: Node = stack.pop_back()
		if child is Node3D and not child is GeometryInstance3D \
				and child.get_script() == null \
				and str(child.name).begins_with("@") \
				and child.get_groups().is_empty() \
				and child.get_meta_list().is_empty():
			stack.append_array(child.get_children())
			continue
		# Label3D signs (draw ratchet 2026-12-19): unnamed sign labels
		# placers add straight to the world/group (interior house signs
		# and kin) drew at any distance — 82 far-unculled Label3D
		# surfaces at the orchard spot. Same findable guards as pieces;
		# named labels (door plates, building directory) and
		# no-depth-test beacons keep their authored range.
		if child is Label3D:
			var sign := child as Label3D
			if sign.get_script() == null and sign.get_child_count() == 0 \
					and str(sign.name).begins_with("@") \
					and sign.get_groups().is_empty() \
					and sign.get_meta_list().is_empty() and sign.visible \
					and sign.visibility_range_end == 0.0 \
					and not sign.no_depth_test:
				sign.visibility_range_end = 58.0
				sign.visibility_range_end_margin = 6.0
			continue
		# Sprite3D markers (opt 2026-12-19 03:45 census): unnamed
		# marker/murmur-class sprites were the largest remaining
		# far-unculled family (marker_lore 6 + marker_quest 1 at every
		# spot, murmur 2-5) — cull_unmerged only knew primitives and
		# labels. Same findable guards; named actor sprites (residents,
		# chorlings), no-depth-test beacons and oversized backdrops keep
		# their authored range. Creation sites whose parent is scripted
		# or whose sprite is named (game._story_marker glyph, murmur)
		# set the same range themselves.
		if child is Sprite3D:
			var sprite := child as Sprite3D
			if sprite.get_script() == null and sprite.get_child_count() == 0 \
					and str(sprite.name).begins_with("@") \
					and sprite.get_groups().is_empty() \
					and sprite.get_meta_list().is_empty() and sprite.visible \
					and sprite.visibility_range_end == 0.0 \
					and not sprite.no_depth_test and sprite.texture != null:
				var drawn := Vector2(sprite.texture.get_size()) * sprite.pixel_size
				if drawn.length() < MAX_SIZE:
					sprite.visibility_range_end = 58.0
					sprite.visibility_range_end_margin = 6.0
			continue
		if not child is MeshInstance3D or child.get_script() != null or child.get_child_count() > 0:
			continue
		var piece := child as MeshInstance3D
		if not str(piece.name).begins_with("@") or not piece.get_groups().is_empty() \
				or not piece.get_meta_list().is_empty():
			continue
		if not piece.visible or piece.visibility_range_end > 0.0:
			continue
		var mesh := piece.mesh as PrimitiveMesh
		if mesh == null:
			continue
		# Rendered size, not local size: accumulate holder scales so a
		# nested piece under a scaled holder is measured as drawn.
		# (global_transform is not yet valid during early build calls.)
		var world_scale := piece.scale.abs()
		var ancestor := piece.get_parent()
		while ancestor is Node3D:
			world_scale *= (ancestor as Node3D).scale.abs()
			ancestor = ancestor.get_parent()
		var diag := (mesh.get_aabb().size * world_scale).length()
		if diag >= MAX_SIZE:
			continue
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0

## Ground-hugging shadow sweep (opt wave 37 census): the sun redraws
## every caster inside its 36 m / 2-split PSSM range, and ~23 surfaces
## at the orchard spot (10 roots) were pieces whose whole world AABB
## tops out at <= 0.35 m — flat path/road/rug slabs, puddle discs and
## ankle-high stones (merged_prop_mesh remainders and prim singletons
## that kept the authored default cast_shadow). Their cast shadow is
## a <= 0.35 m sliver mostly hidden under the piece itself, but each
## still costs a shadow-pass draw per split. Same findable guards as
## cull_unmerged (unnamed, no script/groups/children; our own joined
## cells may carry only their cell meta), descending plain unnamed
## holders with transforms accumulated, so a low piece on a raised
## holder (table, platform, interior floor) keeps its shadow — only
## pieces that hug the world ground plane lose it. Oversized pieces
## keep theirs unless truly flat (<= 0.08 m thick, top <= 0.12 m:
## river/ground sheets whose shadow lands under themselves). Named,
## grouped, meta-carrying or scripted pieces (actors, findable
## composites, movers) are never touched. Callers' parents sit at
## the world origin (main, region/room groups), so accumulated
## transforms are world transforms. Idempotent; returns pieces
## switched off. GPUParticles3D emitters get the same treatment at
## their creation sites (motes/weather never cast).
const GROUND_SHADOW_TOP := 0.35
static func shadow_off_ground_hugging(parent: Node, first := 0) -> int:
	var switched := 0
	var stack: Array = []
	for child in parent.get_children().slice(first):
		stack.append([child, Transform3D.IDENTITY])
	while not stack.is_empty():
		var entry: Array = stack.pop_back()
		var child: Node = entry[0]
		var holder_xform: Transform3D = entry[1]
		if child is Node3D and not child is GeometryInstance3D \
				and child.get_script() == null \
				and str(child.name).begins_with("@") \
				and child.get_groups().is_empty() \
				and child.get_meta_list().is_empty():
			var xform := holder_xform * (child as Node3D).transform
			for grandchild in child.get_children():
				stack.append([grandchild, xform])
			continue
		if not child is MeshInstance3D or child.get_script() != null \
				or child.get_child_count() > 0:
			continue
		var piece := child as MeshInstance3D
		if not str(piece.name).begins_with("@") \
				or not piece.get_groups().is_empty() or not piece.visible \
				or piece.layers != 1 or piece.mesh == null \
				or piece.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		var meta_ok := true
		for meta in piece.get_meta_list():
			if meta != "kit_landmark_cell" and meta != "arraymesh_cell":
				meta_ok = false
				break
		if not meta_ok:
			continue
		var wa: AABB = (holder_xform * piece.transform) * piece.mesh.get_aabb()
		var top := wa.position.y + wa.size.y
		if top > GROUND_SHADOW_TOP:
			continue
		if wa.size.length() >= MAX_SIZE \
				and not (wa.size.y <= 0.08 and top <= 0.12):
			continue
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		switched += 1
	return switched

## Join kit landmarks into 16 m cells (placement 2026-12-19 census:
## scenery.landmark() kit pieces are 221 unnamed direct-world-child
## MeshInstance3D, one ArrayMesh surface each, sharing just two
## vertex-colour materials, already range-culled 58 m + shadow-off —
## so they never draw far, but each still costs its own in-frustum
## draw: 17/20/12 surfaces at the orchard/roots/fogwood spots).
## Pieces matching that exact signature join per 16 m cell + surface
## material, transforms and vertex colours baked; the cell keeps the
## same 58+6 range and shadow-off, so nothing changes inside the
## range and far behaviour is identical. Named/meta/grouped/scripted
## pieces, primitives, material overrides and shadow casters are
## never touched, singleton cells stay as authored, and a piece with
## any unjoinable surface stays whole. Returns pieces joined.
##
## Other-ArrayMesh extension (placement 2026-12-19 06:15 census): the
## next in-frustum family was the remaining unnamed ArrayMesh pieces
## the kit signature excluded — 28 inst/53 surfaces orchard, 24/36
## roots, 15/27 fogwood. Dominant: two-surface merged_prop_mesh props
## (vertex-colour + emissive) under plain unnamed _prop holders and
## pre-foundry scenery landmarks, shadow ON; plus multi-surface GLB
## landmarks (lantern_string 5 surfaces). The same join now also
## walks plain unnamed holders (accumulating their transforms),
## groups by cast_shadow (shadow-off keep #356's 16 m grid;
## shadow-on cluster by 10 m proximity — 16 m grid AABBs regressed
## roots census surfaces 167 -> 180, 8 m grid joined ~nothing), and
## accepts surfaces without vertex colours when the material does
## not use them as albedo (white-filled in the bake). Guards:
## <14 m diagonal (backdrops stay), opaque non-billboard
## BaseMaterial3D only, no overrides, layers==1; animated pieces
## opt out with meta (waterwheel holder, float_rock) since a joined
## piece can no longer move on its own.
##
## Material-fingerprint grouping (placement 2026-12-19 08:15): the
## group key was the material's instance id, so identical materials
## owned by different prop types never joined — every kit ships its
## own vertex-colour material resource and merged_prop_mesh bakes a
## per-prop duplicate, all property-identical. Surfaces now group
## by full material fingerprint (every stored property incl.
## albedo/emission/energy; textures and next_pass by identity, so
## emissive-atlas surfaces with different atlases stay separate),
## and shadow-on groups also key cast_shadow (ON vs DOUBLE_SIDED
## previously baked into whichever mode seeded the group).
##
## Split-remainder join (placement 2026-12-19 10:15): a piece used to
## leave only if EVERY surface landed in a multi-piece group, and the
## fixpoint cascade then un-joined its partners too — one singleton
## surface (a unique emissive hue, a lone body material) blocked the
## whole prop. Census shifted since 08:15 (kits 821 -> 881 by the
## 10:00 foundry wave): 123 eligible-but-unjoined pieces / 217
## surfaces remained in the main scene. Now each multi-piece group bakes
## regardless; a partially joined piece stays in place with a fresh
## remainder ArrayMesh holding only its unjoined surfaces verbatim
## (arrays, materials, names), same transform/shadow/range. The
## authored mesh resource is never mutated — merged_prop_mesh meshes
## are cached and shared across placements, so the remainder is always
## a new resource assigned to that one piece. Prims and materials are
## identical; only the surface count drops (measured: eligible
## surfaces 217 -> 211, orchard in-frustum 161 -> 160, orchard shadow
## casters <50 m 399 -> 396, roots in-frustum 164 flat; frustum prims
## est +0.4% from cell AABBs, the usual join tradeoff). Returns pieces
## fully joined (removed), as before.
##
## Named scenic opt-in (placement 2026-12-19 11:15 census): region
## vista ScenicDetail (43 surfaces) / CulturalSilhouette (29) /
## IdentityLandmark (13) pieces are already merged_prop_mesh-joined
## per model, range-culled 58+6 and shadow-off, but their names and
## their named, grouped Vista_ holders excluded them from this join
## entirely — 36 pieces / 85 resident surfaces that never share a
## cell. Nothing looks them up by name (only the holder group is
## findable, and it stays), so region_vistas opts its own holder in
## with named_scenic: named/grouped holders are descended and named
## pieces accepted, every other guard (script/meta/children, layers,
## range, material, size) unchanged. Scenic pieces sit in authored
## pairs ~7-9 m apart that straddle 16 m cell borders (grid join
## measured only 85 -> 78), so named_scenic shadow-off pieces use
## the same 10 m proximity clusters as shadow-on pieces instead of
## the grid; range/shadow/material semantics identical. Measured:
## 85 -> 68 surfaces, prims identical. The default call (main world
## sweep) still never touches a named piece.
##
## Primitive extension (opt wave 33 census): interiors/scenery/actor
## phases build AFTER the one StaticBatch.merge in main, so their
## unnamed PrimitiveMesh pieces only ever got cull_unmerged's 58+6
## range and never joined — 727 resident primitives, ~106 shadow
## casters <50 m at orchard, every one refused by merge solely for
## arriving late (already_culled was the only refusal reason left).
## The same join now accepts a PrimitiveMesh piece whose material is
## its material_override (opaque, non-billboard, no surface override;
## normal-mapped only with baked tangents), baking get_mesh_arrays()
## as its single surface. Grouping, range, shadow and meta opt-out
## are identical to the ArrayMesh path; a primitive is single-surface
## so it joins whole or not at all (no remainder).
##
## Range-preserving opt-in (opt wave 34 census): the world scenic
## pockets (world_scenic_pockets, 11 named holders x ~10 unnamed
## shadow-off cylinders in two materials, range 48 / Lite 28, no
## margin) were the largest named in-frustum family at both the
## orchard and roots spots (10 surfaces each) — refused only by the
## hard-coded 58+6 range guard and their named holder. A caller may
## now pass its own range_end/range_margin: only pieces already
## ranged exactly so join, and the baked cell keeps that exact
## range, so far behaviour is unchanged (never widened to 58+6).
## range_margin < 0 (the default) keeps the historic behaviour:
## any margin joins and the cell fades at 58+6.
##
## Absorb-into-cell (opt wave 41 census): after the join, 108
## eligible single-surface vertex-colour pieces stayed unjoined
## (singleton 16 m cells / 10 m shadow clusters / fingerprint
## singletons), each its own main draw. A shadow-off piece whose
## material fingerprint and range match a cell baked in this same
## call now bakes into that cell when the union AABB stays tight
## (caps below); the cell count does not grow, so the piece's draw
## simply disappears. Best-growth-first greedy; shadow-on,
## multi-surface/remainder and guarded pieces are never absorbed.
const LANDMARK_CELL := 16.0
const ARRAYMESH_CLUSTER_RADIUS := 10.0  # shadow-on proximity cluster
# Absorb caps (opt wave 41 census): a fully-unjoined single-surface
# shadow-off piece may bake into a same-fingerprint/shadow/range
# joined cell from this same call when the union AABB diagonal
# stays <= 22 m and grows the cell diagonal by <= 6 m. Measured
# runtime --shot (Compatibility/xvfb, same build): orchard draws
# 627 -> 624, prims 592130 -> 592694 (+0.10%); roots draws
# 807 -> 806, prims 648810 -> 649342 (+0.08%); village/fogwood
# flat. Tighter caps (union <= 20/growth <= 2, <= 22/<= 4) absorbed
# pieces outside the spot frustums and moved nothing; looser
# (<= 24/<= 8) bought one more orchard draw for +1.0% prims.
# Shadow-on absorb is excluded: expanding a caster cell's AABB
# pulls it into both PSSM splits (orchard prims +3624, draws flat).
# Singleton pair-joining was measured and rejected the same wave:
# union <= 18/14/12 all raised orchard runtime draws (627 ->
# 631/633/628) despite fewer resident surfaces.
const ABSORB_MAX_UNION_DIAG := 22.0
const ABSORB_MAX_GROWTH := 6.0
# Prim-heavy landmark cell split (QA 2026-12-21, village 369719 vs
# 350k budget): a 16 m shadow-off cell draws every member whenever
# its AABB intersects the fixed-camera frustum, including members
# a full cell south/east/west of the visible ground. Cells over
# the prim threshold split in half along the cell's longer
# member-spread axis (exact frustum
# culling, no visual change); prim-light cells stay 16 m so draw
# count only grows where prims bind. Extra resident cells are
# capped per join call, heaviest cells first. Singleton subcells
# stay unjoined (own exact culling) and are absorb-excluded so
# absorb cannot bake them back into a fat cell.
const SPLIT_CELL_PRIMS := 6000
const SPLIT_MAX_EXTRA_CELLS := 32

static func join_kit_landmarks(parent: Node, first := 0,
		named_scenic := false, range_end := 58.0,
		range_margin := -1.0, lite := false) -> int:
	# QA 2026-12-21 Lite join cells: prims bind in Lite, draws on
	# desktop. Lite keeps desktop cells/clusters
	# (draw ceilings are at actual) and stamps join_spread (max XZ distance
	# centre->piece) so _lite_clamp can spread-compensate the range:
	# a joined cell's origin otherwise pulls far pieces ~11 m past
	# the 52 m Lite cap (orchard prims 161582 vs 143532 ceiling).
	var landmark_cell := LANDMARK_CELL
	# QA 2026-12-21 Lite draw diet: Lite shadow-on clusters widen
	# 10 -> 14 m (no Lite shadow pass to pull into splits; fewer
	# cluster cells intersect the frustum). QA 2026-12-22 Lite
	# draws vs 200: cluster 14 -> 20 and absorb caps 22/6 ->
	# 28/10 on Lite only (draws bind, prims have headroom;
	# paired --shot --lite orchard/roots/fogwood draws
	# -2/-1/-2 from cluster, absorb prims paid back by the
	# low-piece clamp in main/region_stream). Round 2 A/B rejected:
	# cluster 20 -> 26 / absorb 34/14 (fogwood +2 draws, village flat).
	var cluster_radius := 20.0 if lite else ARRAYMESH_CLUSTER_RADIUS
	var absorb_union := 28.0 if lite else ABSORB_MAX_UNION_DIAG
	var absorb_growth := 10.0 if lite else ABSORB_MAX_GROWTH
	var groups := {}
	var shadow_groups := {}
	var prints := {}
	var pieces: Array[MeshInstance3D] = []
	var piece_entries := {}  # instance id -> [[surf, place, arrays, print_key]]
	# [node, transform from parent] — descend plain unnamed holders
	# only, exactly like cull_unmerged; named/meta/grouped/scripted
	# holders (festival stations, heartroot, waterwheel) keep theirs.
	var stack: Array = []
	for child in parent.get_children().slice(first):
		stack.append([child, Transform3D.IDENTITY])
	while not stack.is_empty():
		var entry: Array = stack.pop_back()
		var child: Node = entry[0]
		var holder_xform: Transform3D = entry[1]
		if child is Node3D and not child is GeometryInstance3D \
				and child.get_script() == null \
				and (named_scenic or (str(child.name).begins_with("@") \
					and child.get_groups().is_empty())) \
				and child.get_meta_list().is_empty() \
				and (child as Node3D).visible:
			var xform := holder_xform * (child as Node3D).transform
			for grandchild in child.get_children():
				stack.append([grandchild, xform])
			continue
		if not child is MeshInstance3D or child.get_script() != null \
				or child.get_child_count() > 0:
			continue
		var piece := child as MeshInstance3D
		if (not named_scenic and not str(piece.name).begins_with("@")) \
				or not piece.get_groups().is_empty() \
				or not piece.get_meta_list().is_empty() or not piece.visible \
				or piece.layers != 1 \
				or not is_equal_approx(piece.visibility_range_end, range_end) \
				or (range_margin >= 0.0 and not is_equal_approx(
					piece.visibility_range_end_margin, range_margin)):
			continue
		var array_mesh := piece.mesh as ArrayMesh
		var prim_mesh := piece.mesh as PrimitiveMesh
		if array_mesh == null and prim_mesh == null:
			continue
		# ArrayMesh pieces carry material per surface (an override
		# would be lost in the bake); primitive pieces carry it as
		# the override, which becomes the baked surface material.
		if array_mesh != null and (piece.material_override != null \
				or array_mesh.get_surface_count() == 0):
			continue
		if prim_mesh != null and not piece.material_override is BaseMaterial3D:
			continue
		var place := holder_xform * piece.transform
		if (piece.mesh.get_aabb().size * place.basis.get_scale().abs()).length() >= MAX_SIZE:
			continue
		var surf_materials: Array = []
		var surf_arrays: Array = []
		var joinable := true
		if prim_mesh != null:
			var material := piece.material_override as BaseMaterial3D
			var arrays := prim_mesh.get_mesh_arrays()
			var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
			var normals: Variant = arrays[Mesh.ARRAY_NORMAL]
			var tangents: Variant = arrays[Mesh.ARRAY_TANGENT]
			if piece.get_surface_override_material(0) != null \
					or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
					or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
					or (material.uv1_triplanar and not material.uv1_world_triplanar) \
					or verts == null or verts.is_empty() \
					or normals == null or normals.is_empty() \
					or (material is StandardMaterial3D \
						and (material as StandardMaterial3D).normal_enabled \
						and (tangents == null or tangents.is_empty())):
				joinable = false
			else:
				surf_materials.append(material)
				surf_arrays.append(arrays)
		else:
			for s in array_mesh.get_surface_count():
				var material := array_mesh.surface_get_material(s) as BaseMaterial3D
				var arrays := array_mesh.surface_get_arrays(s)
				var colours: Variant = arrays[Mesh.ARRAY_COLOR]
				var normals: Variant = arrays[Mesh.ARRAY_NORMAL]
				var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
				if material == null or piece.get_surface_override_material(s) != null \
						or array_mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES \
						or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
						or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED \
						or (material.uv1_triplanar and not material.uv1_world_triplanar) \
						or verts == null or verts.is_empty() \
						or normals == null or normals.is_empty() \
						or (material.vertex_color_use_as_albedo \
							and (colours == null or colours.is_empty())):
					joinable = false
					break
				surf_materials.append(material)
				surf_arrays.append(arrays)
		if not joinable:
			continue
		pieces.append(piece)
		piece_entries[piece.get_instance_id()] = []
		for s in surf_materials.size():
			var material := surf_materials[s] as BaseMaterial3D
			var print_key := _join_material_key(material, prints)
			piece_entries[piece.get_instance_id()].append(
				[s, place, surf_arrays[s], print_key])
			if prim_mesh != null and range_margin < 0.0:
				# Primitives are dense small pieces, not sparse props:
				# merge()'s 8 m grid (both shadow modes) keeps baked
				# AABBs tight. The 16 m cell / 10 m cluster schemes
				# measured orchard runtime draws 784 -> 788 (cell AABBs
				# pulled into frustum/shadow splits) despite -175
				# resident surfaces; the grid is the proven prim scheme.
				# Range opt-in callers (wave 34 pockets) join a small
				# holder in local coords instead, where the grid would
				# split one 1.3 m pocket across cell borders at the
				# origin — those fall through to proximity clusters.
				var cell := Vector2i(floori(place.origin.x / CELL),
					floori(place.origin.z / CELL))
				var key := ["prim", cell, print_key, piece.cast_shadow]
				if not groups.has(key):
					groups[key] = {"cell": cell, "cell_size": CELL,
						"material": material, "print_key": print_key,
						"cast_shadow": piece.cast_shadow,
						"entries": [], "pieces": {}}
				groups[key].entries.append([piece, s, place, surf_arrays[s]])
				groups[key].pieces[piece.get_instance_id()] = piece
			elif piece.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
					and not named_scenic and range_margin < 0.0:
				var cell := Vector2i(floori(place.origin.x / landmark_cell),
					floori(place.origin.z / landmark_cell))
				var key := [cell, print_key]
				if not groups.has(key):
					groups[key] = {"cell": cell, "cell_size": landmark_cell,
						"material": material, "print_key": print_key,
						"cast_shadow": piece.cast_shadow,
						"entries": [], "pieces": {}}
				groups[key].entries.append([piece, s, place, surf_arrays[s]])
				groups[key].pieces[piece.get_instance_id()] = piece
			else:
				var key := print_key + "|shadow:" + str(piece.cast_shadow)
				if not shadow_groups.has(key):
					shadow_groups[key] = {"material": material,
						"print_key": print_key,
						"cast_shadow": piece.cast_shadow,
						"entries": [], "pieces": {}, "places": {}}
				shadow_groups[key].entries.append([piece, s, place, surf_arrays[s]])
				shadow_groups[key].pieces[piece.get_instance_id()] = piece
				shadow_groups[key].places[piece.get_instance_id()] = place.origin
	# Shadow-on pieces cluster by proximity, not grid cell: a 16 m
	# grid cell's AABB pulled whole cells into the roots frustum
	# (census surfaces 167 -> 180) and 8 m grid joined ~nothing
	# (same-type props sit >8 m apart). Greedy seed clusters within
	# ARRAYMESH_CLUSTER_RADIUS keep the baked AABB tight to the
	# actual pieces. Deterministic: pieces sorted by x, then z.
	for key in shadow_groups:
		var pool: Dictionary = shadow_groups[key]
		var ordered: Array = pool.pieces.values()
		ordered.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool:
			var pa: Vector3 = pool.places[a.get_instance_id()]
			var pb: Vector3 = pool.places[b.get_instance_id()]
			return pa.x < pb.x or (is_equal_approx(pa.x, pb.x) and pa.z < pb.z))
		var assigned := {}
		var cluster_index := 0
		for seed: MeshInstance3D in ordered:
			if assigned.has(seed.get_instance_id()):
				continue
			var seed_at: Vector3 = pool.places[seed.get_instance_id()]
			var members: Array = []
			for piece: MeshInstance3D in ordered:
				if assigned.has(piece.get_instance_id()):
					continue
				var at: Vector3 = pool.places[piece.get_instance_id()]
				if Vector2(at.x - seed_at.x, at.z - seed_at.z).length() \
						<= cluster_radius:
					members.append(piece)
					assigned[piece.get_instance_id()] = true
			var centre := Vector3.ZERO
			for piece: MeshInstance3D in members:
				centre += pool.places[piece.get_instance_id()]
			centre /= members.size()
			centre.y = 0.0
			var group := {"centre": centre, "material": pool.material,
				"print_key": pool.print_key,
				"cast_shadow": pool.cast_shadow, "entries": [], "pieces": {}}
			for piece: MeshInstance3D in members:
				group.pieces[piece.get_instance_id()] = piece
			for entry: Array in pool.entries:
				if group.pieces.has((entry[0] as MeshInstance3D).get_instance_id()):
					group.entries.append(entry)
			groups[[key, cluster_index]] = group
			cluster_index += 1
	# Prim-heavy landmark cell split (see SPLIT_* above): re-key
	# heavy 16 m shadow-off groups into 8 m subcells before baking.
	# QA 2026-12-21 Lite prim diet: Lite skips the split. Subcells
	# carry smaller join_spread, so _lite_clamp's 42-spread cap
	# lets far subcells draw that the whole cell's spread held
	# back (orchard Lite 69521 vs 63249 ceiling, roots 78773 vs
	# 72805, fogwood 45407 vs 45319 at c816fefd); singleton
	# halves also escape to the generic clamp. Desktop keeps
	# the split (frustum-exact, prims bind there); Lite binds
	# range, and the unsplit cell is what its ceilings measured.
	var split_pids := {}
	var heavy: Array = []
	for key in groups if not lite else []:
		var group: Dictionary = groups[key]
		if group.get("cell_size", 0.0) != landmark_cell \
				or group.pieces.size() < 2:
			continue
		var prims := 0
		for entry: Array in group.entries:
			prims += ((entry[3] as Array)[Mesh.ARRAY_VERTEX] \
					as PackedVector3Array).size() / 3
		if prims > SPLIT_CELL_PRIMS:
			heavy.append([prims, key])
	heavy.sort_custom(func(a: Array, b: Array) -> bool:
		return int(a[0]) > int(b[0]))
	var extra_cells := 0
	for item: Array in heavy:
		var key: Variant = item[1]
		var group: Dictionary = groups[key]
		var lo := Vector2.INF
		var hi := -Vector2.INF
		for entry: Array in group.entries:
			var at: Vector3 = (entry[2] as Transform3D).origin
			lo = lo.min(Vector2(at.x, at.z))
			hi = hi.max(Vector2(at.x, at.z))
		var split_x := hi.x - lo.x >= hi.y - lo.y
		var mid := (lo.x + hi.x) * 0.5 if split_x \
			else (lo.y + hi.y) * 0.5
		var subs := {}
		for entry: Array in group.entries:
			var at: Vector3 = (entry[2] as Transform3D).origin
			var sub := Vector2i(1 if (at.x if split_x else at.z) \
					>= mid else 0, 0)
			if not subs.has(sub):
				subs[sub] = {"centre": Vector3.ZERO,
					"cell": sub, "cell_size": CELL,
					"material": group.material,
					"print_key": group.print_key,
					"cast_shadow": group.cast_shadow,
					"entries": [], "pieces": {}}
			subs[sub].entries.append(entry)
			subs[sub].pieces[(entry[0] as MeshInstance3D) \
					.get_instance_id()] = entry[0]
		for sub: Vector2i in subs:
			var sum := Vector3.ZERO
			var seen := {}
			for entry: Array in subs[sub].entries:
				var pid: int = (entry[0] as MeshInstance3D) \
						.get_instance_id()
				if seen.has(pid):
					continue
				seen[pid] = true
				sum += (entry[2] as Transform3D).origin
			var centroid := sum / seen.size()
			centroid.y = 0.0
			subs[sub].centre = centroid
		if subs.size() < 2 \
				or extra_cells + subs.size() - 1 > SPLIT_MAX_EXTRA_CELLS:
			continue
		extra_cells += subs.size() - 1
		groups.erase(key)
		for sub: Vector2i in subs:
			groups[[key, sub]] = subs[sub]
			if subs[sub].pieces.size() < 2:
				for pid: int in subs[sub].pieces:
					split_pids[pid] = true
	# Split-remainder: every multi-piece group bakes; per piece, record
	# which surface indices were baked so the rest can stay behind as a
	# remainder mesh instead of blocking (and cascading) the join.
	var baked := {}  # instance id -> {surface index: true}
	for key in groups:
		if groups[key].pieces.size() < 2:
			continue
		for entry: Array in groups[key].entries:
			var pid: int = (entry[0] as MeshInstance3D).get_instance_id()
			if not baked.has(pid):
				baked[pid] = {}
			baked[pid][entry[1]] = true
	var count := 0
	var baked_cells: Array = []  # {node, centre, aabb, print_key, cast_shadow, members}
	for key in groups:
		var group: Dictionary = groups[key]
		if group.pieces.size() < 2:
			continue
		var centre: Vector3
		if group.has("centre"):
			centre = group.centre
		else:
			var cell: Vector2i = group.cell
			var cell_size: float = group.cell_size
			centre = Vector3((cell.x + 0.5) * cell_size, 0.0,
				(cell.y + 0.5) * cell_size)
		var spread := 0.0
		if lite:
			# Origin at the member centroid (not grid centre) so the
			# range test tracks the actual pieces; spread records how
			# far the farthest piece sits from that origin.
			var seen := {}
			var sum := Vector3.ZERO
			for entry: Array in group.entries:
				var pid: int = (entry[0] as MeshInstance3D).get_instance_id()
				if seen.has(pid):
					continue
				seen[pid] = true
				sum += (entry[2] as Transform3D).origin
			centre = sum / seen.size()
			centre.y = 0.0
			for entry: Array in group.entries:
				var at: Vector3 = (entry[2] as Transform3D).origin
				spread = maxf(spread,
					Vector2(at.x - centre.x, at.z - centre.z).length())
		var acc := _empty_join_acc()
		var members := 0
		for entry: Array in group.entries:
			members += 1
			_append_join_entry(acc, entry, centre)
		if members < 2 or (acc.vertex as PackedVector3Array).is_empty():
			continue
		var mesh := _join_acc_mesh(acc, group.material)
		var cell_node := MeshInstance3D.new()
		cell_node.mesh = mesh
		cell_node.cast_shadow = group.cast_shadow
		cell_node.visibility_range_end = range_end
		cell_node.visibility_range_end_margin = range_margin \
				if range_margin >= 0.0 else 6.0
		cell_node.position = centre
		cell_node.set_meta("kit_landmark_cell", members)
		cell_node.set_meta("arraymesh_cell", members)
		# QA 2026-12-22: stamp on desktop too — the desktop
		# clamp spread-compensates joined cells like Lite.
		cell_node.set_meta("join_spread", spread)
		parent.add_child(cell_node)
		baked_cells.append({"node": cell_node, "centre": centre,
			"aabb": Transform3D(Basis.IDENTITY, centre) * mesh.get_aabb(),
			"print_key": group.print_key, "cast_shadow": group.cast_shadow,
			"members": members, "absorbed": []})
	# Absorb fully-unjoined single-surface pieces into tight-matching
	# cells baked above (wave 41; caps at ABSORB_*). Candidates are
	# scored by AABB-diagonal growth and assigned best-first; the
	# union is recomputed against the cell's growing AABB, so a cell
	# can never creep past the caps one small piece at a time.
	var absorb_candidates: Array = []
	var cell_buckets := {}
	for ci in baked_cells.size():
		var centre: Vector3 = baked_cells[ci].centre
		var bucket := Vector2i(floori(centre.x / ABSORB_MAX_UNION_DIAG),
			floori(centre.z / ABSORB_MAX_UNION_DIAG))
		if not cell_buckets.has(bucket):
			cell_buckets[bucket] = []
		cell_buckets[bucket].append(ci)
	for piece in pieces:
		# QA 2026-12-21 Lite draw diet: absorb re-enabled on Lite.
		# It was dropped when Lite prims bound and draws were at
		# actual; now Lite draws breach (nameplate era) and prims
		# sit at ceilings with flora keep% as the compensating
		# lever. Desktop absorb measured orchard -3/roots -1 draws
		# for +0.10%/+0.08% prims.
		var pid := piece.get_instance_id()
		if baked.has(pid) or split_pids.has(pid) \
				or piece_entries[pid].size() != 1 \
				or piece.cast_shadow \
					!= GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		var pentry: Array = piece_entries[pid][0]
		var piece_aabb: AABB = (pentry[1] as Transform3D) * piece.mesh.get_aabb()
		var at: Vector3 = (pentry[1] as Transform3D).origin
		var bucket := Vector2i(floori(at.x / ABSORB_MAX_UNION_DIAG),
			floori(at.z / ABSORB_MAX_UNION_DIAG))
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for ci in cell_buckets.get(bucket + Vector2i(dx, dz), []):
					var cell_info: Dictionary = baked_cells[ci]
					if cell_info.print_key != pentry[3] \
							or cell_info.cast_shadow != piece.cast_shadow:
						continue
					var union: AABB = (cell_info.aabb as AABB).merge(piece_aabb)
					var growth := union.size.length() \
						- (cell_info.aabb as AABB).size.length()
					if union.size.length() <= absorb_union \
							and growth <= absorb_growth:
						absorb_candidates.append([growth, pid, ci, piece_aabb])
	absorb_candidates.sort_custom(
		func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var absorbed_pids := {}
	for cand in absorb_candidates:
		var pid: int = cand[1]
		if absorbed_pids.has(pid):
			continue
		var cell_info: Dictionary = baked_cells[cand[2]]
		var union: AABB = (cell_info.aabb as AABB).merge(cand[3])
		var growth := union.size.length() \
			- (cell_info.aabb as AABB).size.length()
		if union.size.length() > absorb_union \
				or growth > absorb_growth:
			continue
		absorbed_pids[pid] = true
		cell_info.aabb = union
		cell_info.absorbed.append(pid)
		baked[pid] = {0: true}
	for cell_info in baked_cells:
		if (cell_info.absorbed as Array).is_empty():
			continue
		var cell_node := cell_info.node as MeshInstance3D
		var acc := _join_acc_from_mesh(cell_node.mesh as ArrayMesh)
		for pid in cell_info.absorbed:
			var pentry: Array = piece_entries[pid][0]
			_append_join_entry(acc,
				[null, pentry[0], pentry[1], pentry[2]], cell_info.centre)
		cell_node.mesh = _join_acc_mesh(acc,
			(cell_node.mesh as ArrayMesh).surface_get_material(0))
		var members: int = cell_info.members + cell_info.absorbed.size()
		cell_node.set_meta("kit_landmark_cell", members)
		cell_node.set_meta("arraymesh_cell", members)
	for piece in pieces:
		var pid := piece.get_instance_id()
		if not baked.has(pid):
			continue
		var src := piece.mesh as ArrayMesh
		# Primitive pieces are single-surface: baked means whole.
		if src == null or baked[pid].size() >= src.get_surface_count():
			count += 1
			piece.get_parent().remove_child(piece)
			piece.queue_free()
		else:
			# Remainder: unjoined surfaces verbatim in a NEW ArrayMesh
			# (src may be the shared merged_prop_mesh cache entry —
			# never mutate it). Transform, shadow mode and range live
			# on the piece and are untouched.
			var remainder := ArrayMesh.new()
			for surf in src.get_surface_count():
				if baked[pid].has(surf):
					continue
				remainder.add_surface_from_arrays(
					src.surface_get_primitive_type(surf),
					src.surface_get_arrays(surf))
				var at := remainder.get_surface_count() - 1
				remainder.surface_set_material(at, src.surface_get_material(surf))
				remainder.surface_set_name(at, src.surface_get_name(surf))
			piece.mesh = remainder
	return count

## Room-props join (placement 2026-12-21): interior kit props are the
## one family no join ever reached. All 31 *_interior_props hooks
## spawn raw GLB holders — named, exactly *_kind/*_room meta, every
## mesh on the shared vertex-colour material_override, shadow off,
## range 0 — and merge() cannot touch GLB instances, so each of the
## 566 prop rows across 83 rooms (median 8/room, max 14) stayed its
## own main-pass draw in the room the player stands in. This joins
## holders matching that exact signature into one surface per
## material. Anything else (scripted/grouped/invisible/extra-meta
## holders, non-ArrayMesh or colour-less surfaces, surface
## overrides, negative-determinant transforms, shadow casters,
## ranged pieces) is refused whole and left as authored. Colliders
## are separate bodies and room spots are coordinate functions, so
## neither is touched; no runtime code looks props up by name/meta
## (placement smokes call the builders directly, bypassing
## room_stream). Range stays 0 and shadow stays off: behaviour
## identical, prims/tris identical, draws -(props-1) per room.
## Returns the number of prop holders joined.
static func join_room_props(parent: Node) -> int:
	var buckets := {}  # material instance id -> {material, holders, kinds, entries, centre}
	for child in parent.get_children():
		if not child is Node3D or child is GeometryInstance3D \
				or child.get_script() != null \
				or not child.get_groups().is_empty() \
				or not (child as Node3D).visible:
			continue
		var meta := child.get_meta_list()
		if meta.size() != 2:
			continue
		var kind_key := ""
		var room_key := ""
		for key in meta:
			if str(key).ends_with("_kind"):
				kind_key = str(key)
			elif str(key).ends_with("_room"):
				room_key = str(key)
		if kind_key.is_empty() or room_key.is_empty() \
				or kind_key.trim_suffix("_kind") != room_key.trim_suffix("_room"):
			continue
		var holder := child as Node3D
		var entries: Array = []
		var material: Material = null
		var ok := true
		var stack: Array = []
		for grandchild in holder.get_children():
			stack.append([grandchild, holder.transform])
		while ok and not stack.is_empty():
			var entry: Array = stack.pop_back()
			var node: Node = entry[0]
			var place: Transform3D = entry[1]
			if not node is Node3D or node.get_script() != null \
					or not node.get_groups().is_empty() \
					or not node.get_meta_list().is_empty() \
					or not (node as Node3D).visible:
				ok = false
				break
			place = place * (node as Node3D).transform
			if not node is MeshInstance3D:
				if node.get_child_count() == 0:
					ok = false
					break
				for grandchild in node.get_children():
					stack.append([grandchild, place])
				continue
			var piece := node as MeshInstance3D
			var mesh := piece.mesh as ArrayMesh
			if piece.get_child_count() > 0 or mesh == null \
					or piece.layers != 1 \
					or piece.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
					or piece.visibility_range_end != 0.0 \
					or not piece.material_override is BaseMaterial3D \
					or not (piece.material_override as BaseMaterial3D).vertex_color_use_as_albedo \
					or place.basis.determinant() <= 0.0:
				ok = false
				break
			if material == null:
				material = piece.material_override
			elif piece.material_override != material:
				ok = false
				break
			for s in mesh.get_surface_count():
				if mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES \
						or piece.get_surface_override_material(s) != null:
					ok = false
					break
				var arrays := mesh.surface_get_arrays(s)
				var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
				var normals: Variant = arrays[Mesh.ARRAY_NORMAL]
				var colours: Variant = arrays[Mesh.ARRAY_COLOR]
				if verts == null or verts.is_empty() \
						or normals == null or normals.size() != verts.size() \
						or colours == null or colours.size() != verts.size():
					ok = false
					break
				entries.append([null, s, place, arrays])
		if not ok or entries.is_empty() or material == null:
			continue
		var id := material.get_instance_id()
		if not buckets.has(id):
			buckets[id] = {"material": material, "holders": [],
				"kinds": [], "entries": [], "centre": Vector3.ZERO}
		var bucket: Dictionary = buckets[id]
		(bucket.holders as Array).append(holder)
		(bucket.kinds as Array).append(str(holder.get_meta(kind_key)))
		(bucket.entries as Array).append_array(entries)
		bucket.centre = (bucket.centre as Vector3) + holder.position
		buckets[id] = bucket
	var joined := 0
	for bucket: Dictionary in buckets.values():
		var holders: Array = bucket.holders
		if holders.size() < 2:
			continue
		var centre: Vector3 = (bucket.centre as Vector3) / holders.size()
		var acc := _empty_join_acc()
		for entry: Array in bucket.entries:
			_append_join_entry(acc, entry, centre)
		var node := MeshInstance3D.new()
		node.name = "RoomPropsJoined"
		node.mesh = _join_acc_mesh(acc, bucket.material)
		node.material_override = bucket.material
		node.position = centre
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.set_meta("room_props_joined", bucket.kinds)
		parent.add_child(node)
		for holder: Node3D in holders:
			parent.remove_child(holder)
			holder.queue_free()
		joined += holders.size()
	return joined


## Join-bake accumulator: packed surface arrays a group/absorb bake
## appends entries into (value types, so they live in a Dictionary).
static func _empty_join_acc() -> Dictionary:
	return {"vertex": PackedVector3Array(), "normal": PackedVector3Array(),
		"tangent": PackedFloat32Array(), "uv": PackedVector2Array(),
		"color": PackedColorArray(), "index": PackedInt32Array()}


## Seed an accumulator from a baked cell's single surface verbatim
## (absorb rebuild: existing geometry is never re-transformed).
static func _join_acc_from_mesh(mesh: ArrayMesh) -> Dictionary:
	var arrays := mesh.surface_get_arrays(0)
	var acc := _empty_join_acc()
	acc.vertex = arrays[Mesh.ARRAY_VERTEX]
	acc.normal = arrays[Mesh.ARRAY_NORMAL]
	acc.tangent = arrays[Mesh.ARRAY_TANGENT]
	acc.uv = arrays[Mesh.ARRAY_TEX_UV]
	acc.color = arrays[Mesh.ARRAY_COLOR]
	acc.index = arrays[Mesh.ARRAY_INDEX]
	return acc


## Bake one join entry ([piece, surf, place, arrays], place in
## parent coords) into acc relative to the cell centre. Transforms
## and vertex colours are baked; the authored mesh is never mutated.
static func _append_join_entry(acc: Dictionary, entry: Array,
		centre: Vector3) -> void:
	# Pull locals and drop the acc references first: packed arrays
	# are copy-on-write, so appending while acc also holds them
	# would copy the whole accumulated surface per entry.
	var vertices: PackedVector3Array = acc.vertex
	var normals: PackedVector3Array = acc.normal
	var tangents: PackedFloat32Array = acc.tangent
	var uvs: PackedVector2Array = acc.uv
	var colours: PackedColorArray = acc.color
	var indices: PackedInt32Array = acc.index
	acc.vertex = PackedVector3Array()
	acc.normal = PackedVector3Array()
	acc.tangent = PackedFloat32Array()
	acc.uv = PackedVector2Array()
	acc.color = PackedColorArray()
	acc.index = PackedInt32Array()
	var arrays: Array = entry[3]
	var place: Transform3D = entry[2]
	place.origin -= centre
	var base := vertices.size()
	vertices.append_array(place * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	var normal_xform := place.basis.inverse().transposed()
	var src_normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
	for n in src_normals:
		normals.append((normal_xform * n).normalized())
	var src_tangents: Variant = arrays[Mesh.ARRAY_TANGENT]
	var vert_count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	# Reserve one contiguous tangent block per surface. The old loop
	# allocated one temporary PackedFloat32Array (four floats) per vertex.
	# Indexed writes preserve the exact transform, handedness and float32
	# values without those hundreds of thousands of tiny allocations.
	var tangent_base := tangents.size()
	tangents.resize(tangent_base + vert_count * 4)
	if src_tangents != null and src_tangents.size() >= vert_count * 4:
		var authored: PackedFloat32Array = src_tangents
		var flip := place.basis.determinant() < 0.0
		for i in vert_count:
			var j := i * 4
			var at := tangent_base + j
			var t := (place.basis * Vector3(authored[j],
				authored[j + 1], authored[j + 2])).normalized()
			tangents[at] = t.x
			tangents[at + 1] = t.y
			tangents[at + 2] = t.z
			tangents[at + 3] = -authored[j + 3] if flip else authored[j + 3]
	else:
		for i in vert_count:
			var at := tangent_base + i * 4
			tangents[at] = 1.0
			tangents[at + 1] = 0.0
			tangents[at + 2] = 0.0
			tangents[at + 3] = 1.0
	var src_uvs: Variant = arrays[Mesh.ARRAY_TEX_UV]
	if src_uvs != null and src_uvs.size() == vert_count:
		uvs.append_array(src_uvs)
	else:
		for i in vert_count:
			uvs.append(Vector2.ZERO)
	var src_colours: Variant = arrays[Mesh.ARRAY_COLOR]
	if src_colours != null and src_colours.size() == vert_count:
		colours.append_array(src_colours)
	else:
		# Material does not read vertex colour as albedo (join guard);
		# white keeps the array well-formed beside coloured pieces
		# sharing the material.
		for i in vert_count:
			colours.append(Color.WHITE)
	var src_indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if src_indices != null and not src_indices.is_empty():
		for index in src_indices:
			indices.append(base + index)
	else:
		for i in vert_count:
			indices.append(base + i)
	acc.vertex = vertices
	acc.normal = normals
	acc.tangent = tangents
	acc.uv = uvs
	acc.color = colours
	acc.index = indices


static func _join_acc_mesh(acc: Dictionary, material: Material) -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = acc.vertex
	data[Mesh.ARRAY_NORMAL] = acc.normal
	data[Mesh.ARRAY_TANGENT] = acc.tangent
	data[Mesh.ARRAY_TEX_UV] = acc.uv
	data[Mesh.ARRAY_COLOR] = acc.color
	data[Mesh.ARRAY_INDEX] = acc.index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	mesh.surface_set_material(0, material)
	return mesh


static func _is_static(node: Node) -> bool:
	if not node is MeshInstance3D or node.get_script() != null or node.get_child_count() > 0:
		return false
	var piece := node as MeshInstance3D
	if not str(piece.name).begins_with("@") or not piece.get_groups().is_empty() or not piece.get_meta_list().is_empty():
		return false
	var material := piece.material_override as StandardMaterial3D
	if not piece.visible or piece.visibility_range_end > 0.0 or material == null or material.next_pass != null:
		return false
	# Object-space effects would change once the vertices move into a shared mesh.
	if material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.normal_enabled \
			or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or (material.uv1_triplanar and not material.uv1_world_triplanar):
		return false
	var mesh := piece.mesh as PrimitiveMesh
	if mesh == null or mesh.material != null:
		return false
	var s := piece.scale
	return is_equal_approx(s.x, s.y) and is_equal_approx(s.y, s.z) and s.x > 0.0 and mesh.get_aabb().size.length() * s.x < MAX_SIZE

## Group key for join_kit_landmarks: full fingerprint for
## StandardMaterial3D (identical materials from different prop types
## share a surface), instance identity for other BaseMaterial3D
## subclasses whose extra properties the fingerprint does not cover.
## prints caches one fingerprint per material object for the call.
static func _join_material_key(material: BaseMaterial3D, prints: Dictionary) -> String:
	if not material is StandardMaterial3D:
		return "id:" + str(material.get_instance_id())
	var id := material.get_instance_id()
	if not prints.has(id):
		prints[id] = "fp:" + _fingerprint(material as StandardMaterial3D)
	return prints[id]

static func _fingerprint(material: StandardMaterial3D) -> String:
	if _properties.is_empty():
		for p in material.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and not str(p.name).begins_with("resource_"):
				_properties.append(StringName(p.name))
	var values := PackedStringArray()
	for name in _properties:
		var value: Variant = material.get(name)
		values.append(str(value.get_instance_id()) if value is Object else var_to_str(value))
	return "|".join(values)

static func _join(parent: Node, pieces: Array) -> void:
	var centre := Vector3.ZERO
	for piece: MeshInstance3D in pieces:
		centre += piece.position
	centre /= pieces.size()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for piece: MeshInstance3D in pieces:
		var arrays := (piece.mesh as PrimitiveMesh).get_mesh_arrays()
		var place := piece.transform
		place.origin -= centre
		var base := vertices.size()
		vertices.append_array(place * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		normals.append_array(Transform3D(place.basis.orthonormalized()) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		uvs.append_array(arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
		for index in arrays[Mesh.ARRAY_INDEX] as PackedInt32Array:
			indices.append(base + index)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TEX_UV] = uvs
	data[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var merged := MeshInstance3D.new()
	merged.mesh = mesh
	merged.material_override = (pieces[0] as MeshInstance3D).material_override
	merged.cast_shadow = (pieces[0] as MeshInstance3D).cast_shadow
	# Draw-call ratchet (foundry 20:00): merged 8 m cells were the last
	# unculled placement family — every cell on the mainland / in Lebellia /
	# Cloudgrove / streamed rooms drew at any distance, while single-prop
	# placers range-cull at 58 m. Same range + fade margin as scenery
	# landmarks; pieces are <14 m in an 8 m cell, so nothing here is a
	# far backdrop. Guarded by tools/draw_call_cull_smoke.gd and
	# tools/draw_call_census.py.
	merged.visibility_range_end = 58.0
	merged.visibility_range_end_margin = 6.0
	merged.position = centre
	parent.add_child(merged)
	for piece: MeshInstance3D in pieces:
		parent.remove_child(piece)
		piece.queue_free()

## District MultiMesh cell split (QA 2026-12-21): backdrop patches
## (CloudRim 275k prims, canopy lobes/vines, IslandRoots) baked every
## instance into ONE MultiMesh whose AABB spans the district, so any
## frustum touch drew every prim — village runtime 369,719 prims vs
## 42,623 census frustum prims, CloudRim alone 275,280. Heavy patches
## now half-split by instance-origin median along the longer XZ axis
## until each cell is under MM_SPLIT_PRIMS (depth-capped), each cell
## recentred with an exact custom_aabb (union of transformed mesh
## AABBs) and the house 58 m/spread range cull; instance world
## transforms are identical, so the picture is unchanged and far
## cells stop paying prims. Light patches keep one recentred node.
## Returns nodes created.
const MM_SPLIT_PRIMS := 160000
const MM_SPLIT_DEPTH := 4

static func multimesh_cells(parent: Node, node_name: String, mesh: Mesh,
		transforms: Array, material_override: Material = null) -> int:
	if transforms.is_empty() or mesh == null:
		return 0
	var per_instance := 0
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
		per_instance += (idx.size() / 3) if idx != null and idx.size() > 0 else (verts.size() / 3 if verts != null else 0)
	var cells: Array = []
	_mm_split(transforms, per_instance, 0, cells)
	var mesh_aabb := mesh.get_aabb()
	var made := 0
	for list in cells:
		var centre := Vector3.ZERO
		for t in list:
			centre += (t as Transform3D).origin
		centre /= float(list.size())
		var spread := 0.0
		var bounds := AABB()
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = mesh
		many.instance_count = list.size()
		for i in list.size():
			var t: Transform3D = list[i]
			spread = maxf(spread, Vector2(t.origin.x - centre.x, t.origin.z - centre.z).length())
			t.origin -= centre
			many.set_instance_transform(i, t)
			var inst_aabb := t * mesh_aabb
			bounds = inst_aabb if i == 0 else bounds.merge(inst_aabb)
		var node := MultiMeshInstance3D.new()
		node.name = node_name if made == 0 else node_name + "_" + str(made + 1)
		node.position = centre
		node.multimesh = many
		node.custom_aabb = bounds
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if material_override != null:
			node.material_override = material_override
		node.visibility_range_end = 58.0 + ceilf(spread)
		node.visibility_range_end_margin = 6.0
		parent.add_child(node)
		made += 1
	return made

static func _mm_split(list: Array, per_instance: int, depth: int, out: Array) -> void:
	if per_instance * list.size() <= MM_SPLIT_PRIMS or depth >= MM_SPLIT_DEPTH or list.size() < 16:
		out.append(list)
		return
	var lo := (list[0] as Transform3D).origin
	var hi := lo
	for t in list:
		lo = lo.min((t as Transform3D).origin)
		hi = hi.max((t as Transform3D).origin)
	var axis := 0 if hi.x - lo.x >= hi.z - lo.z else 2
	var sorted := list.duplicate()
	sorted.sort_custom(func(a: Transform3D, b: Transform3D) -> bool:
			return a.origin[axis] < b.origin[axis])
	var half := sorted.size() / 2
	_mm_split(sorted.slice(0, half), per_instance, depth + 1, out)
	_mm_split(sorted.slice(half), per_instance, depth + 1, out)
