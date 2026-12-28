extends SceneTree
## Exact float32 tangent parity for StaticBatch's append optimization.
## Independent legacy reference uses the previous per-vertex packed allocation.
const Batch = preload("res://scripts/static_batch.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("STATIC_TANGENT_FAIL " + message)

func _arrays(count: int, mode: int) -> Array:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var tans := PackedFloat32Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var colours := PackedColorArray()
	for i in count:
		verts.append(Vector3(i % 17, i % 31, i % 7) * 0.03)
		norms.append(Vector3(0.5, 1.0, 0.25).normalized())
		if mode == 0:
			tans.append_array(PackedFloat32Array([0.5, 0.25, 1.0, -1.0 if i % 2 else 1.0]))
		elif mode == 2 and i < count - 1:
			tans.append_array(PackedFloat32Array([0.5, 0.25, 1.0, -1.0]))
		uvs.append(Vector2(float(i % 11) / 11.0, float(i % 13) / 13.0))
		colours.append(Color(0.3, 0.6, 0.8, 1.0))
		indices.append(i)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TANGENT] = tans if mode != 1 else null
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays

func _legacy_append(tangents: PackedFloat32Array, arrays: Array, place: Transform3D) -> PackedFloat32Array:
	var out := tangents.duplicate()
	var src: Variant = arrays[Mesh.ARRAY_TANGENT]
	var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	if src != null and src.size() >= count * 4:
		var flip := place.basis.determinant() < 0.0
		for i in count:
			var t := (place.basis * Vector3(src[i * 4], src[i * 4 + 1], src[i * 4 + 2])).normalized()
			out.append_array(PackedFloat32Array([t.x, t.y, t.z, -src[i * 4 + 3] if flip else src[i * 4 + 3]]))
	else:
		for i in count:
			out.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
	return out

func _run() -> void:
	var transforms: Array[Transform3D] = [
		Transform3D.IDENTITY,
		Transform3D(Basis.from_euler(Vector3(0.4, 0.7, 0.2)).scaled(Vector3(1.7, 0.5, 2.1)), Vector3(3.0, 8.0, -4.0)),
		Transform3D(Basis.from_scale(Vector3(-2.0, 0.7, 1.2)), Vector3(-1.0, 5.0, 2.0)),
	]
	for n in [0, 3, 3000]:
		for mode in [0, 1, 2]:
			var arrays := _arrays(n, mode)
			var before := var_to_bytes(arrays)
			var acc := Batch._empty_join_acc()
			var expected := PackedFloat32Array()
			for tr in transforms:
				expected = _legacy_append(expected, arrays, tr)
				Batch._append_join_entry(acc, [null, 0, tr, arrays], Vector3(1.0, -2.0, 3.0))
				_check(var_to_bytes(expected) == var_to_bytes(acc.tangent), "exact bytes count=%d mode=%d basis=%s" % [n, mode, tr.basis])
				_check((acc.tangent as PackedFloat32Array).size() == (acc.vertex as PackedVector3Array).size() * 4, "tangent geometry stays aligned")
			_check(before == var_to_bytes(arrays), "source arrays unchanged")
	print("STATIC_TANGENT_COVERAGE %d/%d failures=%d" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
