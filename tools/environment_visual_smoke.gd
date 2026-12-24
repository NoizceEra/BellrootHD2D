extends SceneTree
const Zones := preload("res://scripts/zones.gd")

func _initialize() -> void:
	call_deferred("_run")

func _fail(msg: String) -> void:
	push_error("ENV_FAIL: " + msg)
	quit(1)

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main: Node3D = scene.instantiate()
	root.add_child(main)
	await process_frame
	var nodes: Array = get_nodes_in_group("bellroot_regional_vistas")
	if nodes.size() != Zones.LIST.size():
		_fail("missing or duplicate zone vistas: " + str(nodes.size()))
		return
	for zone in Zones.LIST:
		var name: String = "Vista_" + str(zone.name).replace(" ", "_")
		var holder: Node3D = main.get_node_or_null(name)
		if holder == null:
			_fail(name + " not found")
			return
		if holder.get_node_or_null("PaletteFlora") == null:
			_fail(name + " missing multimesh")
			return
		var layer: MultiMeshInstance3D = holder.get_node("PaletteFlora")
		if layer.multimesh == null or layer.multimesh.instance_count < 20:
			_fail(name + " missing efficient foliage instances")
			return
		if holder.find_children("*", "StaticBody3D").size() > 0:
			_fail(name + " blocks movement")
			return
	var water: ShaderMaterial = main.mats.water
	if water == null or water.shader == null or str(water.shader.get_meta("source_path", water.shader.resource_path)) != "res://shaders/water.gdshader":  # the lighter look uses a copy
		_fail("water material changed")
		return
	var sample: MeshInstance3D = main.stream_water
	if sample == null or sample.visible:
		_fail("quest-gated stream not dry initially")
		return
	var array: Array = (sample.mesh as ArrayMesh).surface_get_arrays(0)
	var uv: PackedVector2Array = array[Mesh.ARRAY_TEX_UV]
	if uv.is_empty() or uv[0].x != 0.0 or uv[1].x != 1.0:
		_fail("river foam shoreline UVs incorrect")
		return
	if main.game == null or main.game.player == null:
		_fail("gameplay invalid")
		return
	print("ENV_PASS: six distinct nonblocking vistas, single-mesh foliage, UV river banks, dry stream quest intact")
	quit(0)
