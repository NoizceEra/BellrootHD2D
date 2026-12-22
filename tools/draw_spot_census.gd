extends SceneTree
## QA draw-call spot census: boot the real world, stand at a --shot spot,
## and break the visible GeometryInstance3D population down by family,
## distance band, shadow mode and visibility-range cull. Runtime draw
## calls (main.gd --shot print) say HOW MANY; this says WHO, so a cull /
## batching slice targets the dominant family instead of guessing.
## Usage: godot --headless --path . -s tools/draw_spot_census.gd -- --orchard
## Family = mesh resource path (kit dir for art/models/<kit>/..., file stem
## otherwise): scenery adds MeshInstances straight to the world root, so
## ancestry names attribute everything to "(world root)" and say nothing.
## Frustum test uses the world AABB, not the node origin: MultiMesh patches
## and merged props have origins far from their geometry. The headless
## window is resized to the authored 1280x720 framing first, otherwise the
## camera aspect collapses and almost nothing tests in-frustum.
const Main := preload("res://main.tscn")
const SPOTS := {
	"--orchard": Vector3(20, 0, 1.5), "--roots": Vector3(20, 0, 34.5),
	"--fogwood": Vector3(30, 0, -34), "--village": Vector3(0.6, 0, 2.2),
	"--rime": Vector3(-6, 0, -35), "--storm": Vector3(88, 0, 2),
	"--reedmarsh": Vector3(140, 0, -25), "--amber": Vector3(140, 0, 25),
	# Shot --village is the Cloudgrove village view (CENTRE+(-27,-3)),
	# NOT the Chimecross spawn above; census it under its own name.
	"--cgvillage": Vector3(3, 0, -173),
}

func _initialize() -> void:
	call_deferred("_run")

func _family(gi: GeometryInstance3D, world: Node) -> String:
	var mesh: Mesh = null
	if gi is MeshInstance3D:
		mesh = (gi as MeshInstance3D).mesh
	elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null:
		mesh = (gi as MultiMeshInstance3D).multimesh.mesh
	if mesh != null and not mesh.resource_path.is_empty():
		# Imported GLB sub-resources: res://art/models/<kit>/<prop>.glb::...
		var path := mesh.resource_path.get_slice("::", 0)
		var kit := path.get_slice("/models/", 1).get_slice("/", 0) if "/models/" in path else ""
		if not kit.is_empty() and not kit.ends_with(".glb"):
			return "kit:" + kit
		return path.get_file().get_basename()
	if gi is Sprite3D and (gi as Sprite3D).texture != null \
			and not (gi as Sprite3D).texture.resource_path.is_empty():
		return "sprite:" + (gi as Sprite3D).texture.resource_path.get_file().get_basename()
	if not str(gi.name).begins_with("@") and not str(gi.name).is_empty():
		return "node:" + str(gi.name).rstrip("0123456789_")
	var n := gi.get_parent()
	while n != null and n != world:
		if n.get_script() != null:
			return str(n.get_script().resource_path).get_file()
		if not str(n.name).begins_with("@"):
			return str(n.name)
		n = n.get_parent()
	return "(world root)"

## Camera3D has no is_aabb_in_frustum; test the world AABB's bounding
## sphere against the frustum planes (normals point inward, so a centre
## further than the radius along any normal is fully outside).
func _aabb_in_frustum(frustum: Array[Plane], aabb: AABB) -> bool:
	var centre := aabb.get_center()
	var radius := aabb.size.length() * 0.5
	for plane in frustum:
		if plane.distance_to(centre) > radius:
			return false
	return true

## Effective local AABB (QA 2026-12-21): MultiMeshInstance3D.get_aabb()
## ignores custom_aabb (probe-verified headless: stamped AABB reads
## back empty), so a build-site-stamped patch still point-tested at
## its origin here. Prefer a volumetric custom_aabb; that is also
## what the renderer frustum-culls against.
func _local_aabb(gi: GeometryInstance3D) -> AABB:
	if gi.custom_aabb.size.length() > 0.0:
		return gi.custom_aabb
	return gi.get_aabb()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var spot := Vector3(20, 0, 1.5)
	var label := "--orchard"
	for flag in SPOTS:
		if flag in args:
			spot = SPOTS[flag]
			label = flag
	root.size = Vector2i(1280, 720)
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var world: Node = Main.instantiate()
	root.add_child(world)
	await process_frame
	var game: Node = world.game
	if not qa.is_empty():
		game.save_path = qa.path_join("draw_census.json")
	game.new_game("bellstaff")
	game.started = true
	game.hud.close_menus()
	world.player.global_position = spot
	game.update_world()
	for i in 30:
		await process_frame
	# Snap streaming like a teleport does in play (region/room/world),
	# otherwise region-streamed props never spawn and the census
	# undercounts resident geometry vs the --shot runtime draws.
	world._follow(1.0)
	for i in 10:
		await process_frame
	var cam: Camera3D = world.get_viewport().get_camera_3d()
	if cam != null:
		# Headless has no live follow-cam; park it at the authored offset
		# (main.gd CAM_OFFSET, fov 30) looking at the spot.
		cam.global_position = spot + Vector3(0, 9.5, 17.0)
		cam.look_at(spot + Vector3(0, 0.8, 0))
	var frustum: Array[Plane] = cam.get_frustum() if cam != null else []
	var by_family := {}
	var by_family_prims := {}
	var frustum_prims := 0
	var by_family_far := {}
	var by_family_shadow := {}
	var by_family_shadow_prims := {}
	var top_casters: Array = []
	var empty_aabb_mm := 0
	var empty_aabb_prims := 0
	var by_band := {}
	var top_surfaces: Array = []
	var total := 0
	var surfaces := 0
	var in_frustum := 0
	var frustum_surfaces := 0
	var shadow_casters := 0
	var lights := 0
	var lights_far := 0
	var lights_shadow := 0
	var lights_faded := 0
	var stack: Array = [world]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is OmniLight3D and (node as Node3D).visible and (node as Node3D).is_visible_in_tree():
			lights += 1
			if (node as OmniLight3D).shadow_enabled:
				lights_shadow += 1
			if (node as OmniLight3D).distance_fade_enabled:
				lights_faded += 1
			if Vector2((node as Node3D).global_position.x - spot.x, (node as Node3D).global_position.z - spot.z).length() > 58.0:
				lights_far += 1
		if not node is GeometryInstance3D or not (node as Node3D).visible:
			continue
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var surf := 1
		# Prim estimate (QA 2026-12-18): base-LOD index tris x instance
		# count. A 260-instance flower patch and a 1-instance patch both
		# read as "3 surfaces"; prims say who actually costs. Estimate
		# only — LOD selection and shadow passes are not modelled.
		var prims := 0
		var gi_mesh: Mesh = null
		var instances := 1
		if gi is MeshInstance3D and (gi as MeshInstance3D).mesh != null:
			gi_mesh = (gi as MeshInstance3D).mesh
		elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null \
				and (gi as MultiMeshInstance3D).multimesh.mesh != null:
			gi_mesh = (gi as MultiMeshInstance3D).multimesh.mesh
			instances = (gi as MultiMeshInstance3D).multimesh.instance_count
		if gi_mesh != null:
			surf = gi_mesh.get_surface_count()
			for s in surf:
				var arrays := gi_mesh.surface_get_arrays(s)
				var index_array: Variant = arrays[Mesh.ARRAY_INDEX]
				var index_count: int = index_array.size() if index_array != null else 0
				var vert_array: Variant = arrays[Mesh.ARRAY_VERTEX]
				var vert_count: int = vert_array.size() if vert_array != null else 0
				prims += (index_count / 3 if index_count > 0 else vert_count / 3) * instances
		total += 1
		surfaces += surf
		var dist := Vector2(gi.global_position.x - spot.x, gi.global_position.z - spot.z).length()
		var band := "<30m" if dist < 30.0 else ("30-58m" if dist < 58.0 else ("58-82m" if dist < 82.0 else ">82m"))
		var culled := gi.visibility_range_end > 0.0 and dist > gi.visibility_range_end + gi.visibility_range_end_margin
		var key := band + (" culled" if culled else " drawn")
		by_band[key] = int(by_band.get(key, 0)) + surf
		if culled:
			continue
		# Shadow-pass redraws (opt 2026-12-19): the sun's 50 m shadow range
		# redraws every caster inside it into each PSSM split, so runtime
		# draws far exceed in-frustum surfaces. Attribute casters within
		# 50 m by family (mesh class when unattributed) to target them.
		if dist < 50.0 and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			var sh_fam := _family(gi, world)
			if sh_fam == "(world root)" and gi_mesh != null:
				sh_fam += ":" + gi_mesh.get_class()
			sh_fam += " [" + gi.get_class() + "]"
			by_family_shadow[sh_fam] = int(by_family_shadow.get(sh_fam, 0)) + surf
			# Shadow prim attribution (QA 2026-12-21): runtime prims run
			# ~117k over census frustum prims at village; surface counts
			# cannot size that delta. Caster prims x PSSM splits + lamp
			# redraws is the missing term, so attribute prims too.
			by_family_shadow_prims[sh_fam] = int(by_family_shadow_prims.get(sh_fam, 0)) + prims
			if prims > 0:
				var caabb := gi.global_transform * _local_aabb(gi)
				top_casters.append([prims, sh_fam, caabb.get_center(), caabb.size, dist])
		if dist > 82.0:
			# Unculled far geometry: GPU frustum-culls most of it, but it
			# still costs CPU culling + shadow-pass tests every frame.
			# Split by mesh class + world-AABB diagonal (QA 2026-12-19):
			# "(world root) MeshInstance3D" alone cannot tell a ground
			# plane (must stay) from a 1 m prop piece (should cull).
			var far_fam := _family(gi, world) + " [" + gi.get_class() + "]"
			if gi_mesh != null:
				var diag := (gi.global_transform * _local_aabb(gi)).size.length()
				var bucket := "<2m" if diag < 2.0 else ("2-14m" if diag < 14.0 else ">14m")
				far_fam += ":" + gi_mesh.get_class() + " " + bucket
				# Why StaticBatch left it: direct world child vs unnamed
				# group child, and the findable flags _is_static rejects.
				var parent := gi.get_parent()
				far_fam += " @world" if parent == world else " @group"
				if not str(gi.name).begins_with("@"):
					far_fam += " named"
				if not gi.get_meta_list().is_empty():
					far_fam += " meta"
				if not gi.get_groups().is_empty():
					far_fam += " grouped"
				if gi.get_child_count() > 0:
					far_fam += " kids"
			by_family_far[far_fam] = int(by_family_far.get(far_fam, 0)) + surf
		if cam != null and _aabb_in_frustum(frustum, gi.global_transform * _local_aabb(gi)):
			in_frustum += 1
			frustum_surfaces += surf
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadow_casters += surf
			# Empty-AABB MultiMesh (QA 2026-12-21): headless RS keeps no
			# instance buffer (get_instance_transform = identity), so an
			# unstamped patch tests as a point at its origin here while
			# the renderer frustum-culls it as that same point. Flag the
			# population so prim attribution knows its error term; the
			# fix is stamping custom_aabb at the build site.
			if gi is MultiMeshInstance3D and _local_aabb(gi).size.length() == 0.0:
				empty_aabb_mm += 1
				empty_aabb_prims += prims
			var fam := _family(gi, world) + " [" + gi.get_class() + "]"
			by_family[fam] = int(by_family.get(fam, 0)) + surf
			by_family_prims[fam] = int(by_family_prims.get(fam, 0)) + prims
			frustum_prims += prims
			# Top individual surfaces (QA 2026-12-21): family totals hide
			# which joined cell / patch carries the prims; AABB centre+size
			# locates it on the map so the source geometry can be fixed.
			var waabb := gi.global_transform * _local_aabb(gi)
			top_surfaces.append([prims, fam, waabb.get_center(), waabb.size,
				gi.visibility_range_end, gi.cast_shadow, instances, surf,
				gi_mesh.resource_path if gi_mesh != null else "", str(gi.name)])
	print("DRAW CENSUS ", label, " spot=", spot, " lite=", preload("res://scripts/lite.gd").on())
	print("geometry instances visible-in-tree=", total, " surfaces=", surfaces)
	print("in-frustum unculled instances=", in_frustum, " surfaces=", frustum_surfaces,
		" shadow_caster_surfaces=", shadow_casters, " frustum_prims_est=", frustum_prims)
	var bands := by_band.keys()
	bands.sort()
	for b in bands:
		print("  band ", b, " surfaces=", by_band[b])
	var fams := by_family.keys()
	fams.sort_custom(func(a: String, b: String) -> bool: return int(by_family[a]) > int(by_family[b]))
	for f in fams.slice(0, 25):
		print("  family ", f, " frustum_surfaces=", by_family[f], " prims_est=", by_family_prims.get(f, 0))
	var prim_fams := by_family_prims.keys()
	prim_fams.sort_custom(func(a: String, b: String) -> bool: return int(by_family_prims[a]) > int(by_family_prims[b]))
	for f in prim_fams.slice(0, 15):
		print("  prim family ", f, " prims_est=", by_family_prims[f])
	top_surfaces.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for t in top_surfaces.slice(0, 25):
		print("  top surface prims=", t[0], " ", t[1], " centre=", t[2],
			" size=", t[3], " vis_end=", t[4], " shadow=", t[5],
			" instances=", t[6], " surfaces=", t[7], " mesh=", t[8], " node=", t[9])
	var sh := by_family_shadow.keys()
	sh.sort_custom(func(a: String, b: String) -> bool: return int(by_family_shadow[a]) > int(by_family_shadow[b]))
	var sh_total := 0
	for f in sh:
		sh_total += int(by_family_shadow[f])
	print("omni lights visible=", lights, " far>58m=", lights_far, " shadow_enabled=", lights_shadow, " distance_fade=", lights_faded)
	print("shadow casters <50m surfaces=", sh_total)
	for f in sh.slice(0, 15):
		print("  shadow family ", f, " surfaces=", by_family_shadow[f],
			" prims_est=", by_family_shadow_prims.get(f, 0))
	top_casters.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for t in top_casters.slice(0, 15):
		print("  top caster prims=", t[0], " ", t[1], " centre=", t[2],
			" size=", t[3], " dist=", snappedf(float(t[4]), 0.1))
	print("empty-AABB MultiMesh in frustum=", empty_aabb_mm,
		" prims_est=", empty_aabb_prims, " (point-test at origin; stamp custom_aabb at build site)")
	var far := by_family_far.keys()
	far.sort_custom(func(a: String, b: String) -> bool: return int(by_family_far[a]) > int(by_family_far[b]))
	for f in far.slice(0, 15):
		print("  far-unculled ", f, " surfaces=", by_family_far[f])
	quit(0)
