extends SceneTree
## C04 test-only, no production call. Exercise exact material factories and
## batching against the shipped packed scripts, without adding Main to the tree.
const Main := preload("res://scripts/main.gd")
const LightLook := preload("res://scripts/light_look.gd")
const Batch := preload("res://scripts/static_batch.gd")
var passes := 0
var fails := 0
var results := {}

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok:
		passes += 1
		print("MATERIAL_VARIANT_PASS ", label)
	else:
		fails += 1
		printerr("MATERIAL_VARIANT_FAIL ", label)

func factory(world: Node3D, kind: String, texture: Texture2D) -> StandardMaterial3D:
	if kind == "textured":
		return world._mat(texture, 0.6, 0.85)
	return world._glow(Color("ffd36a"), 0.7)

func early(material: StandardMaterial3D, mode: String) -> void:
	# Candidate under investigation, NOT applied to game code.
	if mode == "vertex":
		material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX

func mesh_fixture(parent: Node3D, mat: Material, x: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = BoxMesh.new()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 58.0
	mi.visibility_range_end_margin = 6.0
	mi.position = Vector3(x, 0, 2)
	parent.add_child(mi)
	return mi

func fixture_pair(world: Node3D, texture: Texture2D, kind: String, mode: String) -> void:
	LightLook.cached = mode
	var before := factory(world, kind, texture)
	var candidate := factory(world, kind, texture)
	early(candidate, mode)
	# Reference each same-kind material on a separate real MeshInstance3D.
	var original_node := MeshInstance3D.new()
	var early_node := MeshInstance3D.new()
	original_node.mesh = BoxMesh.new()
	early_node.mesh = BoxMesh.new()
	original_node.material_override = before
	early_node.material_override = candidate
	# Main._ready never attaches LightLook for classic. The painted branch
	# still applies cast-shadow semantics, but doesn't convert materials.
	var converter := LightLook.new()
	if not mode.is_empty():
		converter._apply(original_node)
		converter._apply(early_node)
	var lhs: Material = original_node.material_override
	var rhs: Material = early_node.material_override
	var equal := false
	if lhs is StandardMaterial3D and rhs is StandardMaterial3D:
		equal = Batch._fingerprint(lhs) == Batch._fingerprint(rhs)
	elif lhs is ShaderMaterial and rhs is ShaderMaterial:
		# Storybook shares one shader per variant key and same uniform values.
		equal = lhs.shader == rhs.shader
		for p in lhs.shader.get_shader_uniform_list():
			if lhs.get_shader_parameter(p.name) != rhs.get_shader_parameter(p.name):
				equal = false
	else:
		equal = false
	check(equal, kind + " " + mode + " final material value parity")
	check(original_node.cast_shadow == early_node.cast_shadow, kind + " " + mode + " final shadow parity")
	results[kind + "_" + mode] = {
		"class": lhs.get_class(),
		"final_equal": equal,
		"final_mode": lhs.shading_mode if lhs is BaseMaterial3D else -1,
		"same_shadow_setting": original_node.cast_shadow == early_node.cast_shadow,
	}
	original_node.free()
	early_node.free()
	converter.free()

func batch_fixture(world: Node3D, texture: Texture2D, kind: String, lite: bool, use_early: bool) -> Dictionary:
	LightLook.cached = "vertex"
	var holder := Node3D.new()
	root.add_child(holder)
	# Identical storage fields and shared texture, but distinct resources.
	# The second stands for another authoring factory that still uses the
	# default per-pixel mode until the normal deferred conversion.
	var a := factory(world, kind, texture)
	var b := factory(world, kind, texture)
	if use_early:
		early(a, "vertex")
	var key_equal := Batch._join_material_key(a, {}) == Batch._join_material_key(b, {})
	var first := mesh_fixture(holder, a, 1.0)
	var second := mesh_fixture(holder, b, 2.0)
	var before_count := holder.get_child_count()
	var joined := Batch.join_kit_landmarks(holder, 0, false, 58.0, -1.0, lite)
	var after_count := holder.get_child_count()
	var material_picture := []
	for node in holder.get_children():
		if node is MeshInstance3D:
			var mesh_node := node as MeshInstance3D
			var mat: Material = mesh_node.get_active_material(0)
			material_picture.append({
				"material": mat.get_class() if mat != null else "null",
				"range": mesh_node.visibility_range_end,
				"position": str(mesh_node.position),
				"queued_for_deletion": mesh_node.is_queued_for_deletion(),
			})
	holder.free()
	return {"same_key_before_join": key_equal, "before_children": before_count,
		"after_children": after_count, "joined": joined, "objects": material_picture}

func _run() -> void:
	var world := Main.new()
	# Nothing calls Main._ready or touches a game save in this test.
	var img := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color("729557"))
	var tex := ImageTexture.create_from_image(img)
	for kind in ["textured", "glow"]:
		for mode in ["", "painted", "vertex", "storybook"]:
			fixture_pair(world, tex, kind, mode)
		for lite in [false, true]:
			var baseline := batch_fixture(world, tex, kind, lite, false)
			var candidate := batch_fixture(world, tex, kind, lite, true)
			var key: String = kind + ("_lite" if lite else "_standard")
			results[key] = {"baseline": baseline, "candidate": candidate}
			check(baseline.same_key_before_join, key + " equal original keys")
			check(not candidate.same_key_before_join, key + " early vertex key changes")
			check(baseline.joined > candidate.joined, key + " actual join reduction negative control")
	# Avoid unattached Nodes leaked from Main's property initializers.
	for child_name in ["world_stream", "room_stream", "region_stream", "shadow_cull", "optional_packs", "later_pack", "camera", "sun"]:
		var obj: Variant = world.get(child_name)
		if obj is Node and is_instance_valid(obj) and obj.get_parent() == null:
			obj.free()
	world.free()
	LightLook.cached = "?"
	var file := FileAccess.open("material-variant-result.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"scope": "actual packed factory/micro-fixture only; not full-world layout or timing", "results": results, "pass": passes, "fail": fails}, "  "))
		file.close()
	else:
		check(false, "receipt file")
	print("MATERIAL_VARIANT_RESULT passes=", passes, " fails=", fails)
	quit(1 if fails else 0)
