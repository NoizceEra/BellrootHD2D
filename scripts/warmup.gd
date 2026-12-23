extends Node
## Shader warm-up behind a storybook loading card.
## First-visit stalls (about 344 pipelines compiling on Windows Chromium) are moved to the start, where a progress
## bar can show them honestly. Every distinct mesh + material (and sprite, label, particle) in the world is shown once,
## in front of the camera and under an opaque card, a few at a time. The batch shrinks to one item when a frame was slow,
## so the bar keeps moving even when each compile is expensive. Capped at MAX_SECONDS: after that we just begin.
const BRIAR := preload("res://art/fonts/Briarhand-Bold.ttf")
const MAX_SECONDS := 45.0
const MAX_ITEMS := 600
const SLOW_FRAME_MS := 40.0
signal finished
var world: Node
var layer: CanvasLayer
var bar: ProgressBar
var label: Label
var tip: Label
var items: Array = []
var done_count := 0
var running := false
var started_ms := 0
var shown: Array = []
var stats := {"base_ms": 0.0, "items": 0, "slow_frames": 0, "seconds": 0.0, "capped": false}
const TIPS := [
	"Ringing the bells...",
	"Lighting the lanterns...",
	"Waking the Chorlings...",
	"Unrolling the map...",
	"Polishing the apples...",
	"Tuning the crooked bell..."]

static func wanted(args: PackedStringArray) -> bool:
	if "--no-warmup" in args:
		return false
	if "--force-warmup" in args:
		return true
	return DisplayServer.get_name() != "headless" and OS.get_environment("BELLROOT_QA_SAVE_ROOT") == ""

func start(w: Node) -> void:
	world = w
	_build_card()
	collect()
	running = true
	started_ms = Time.get_ticks_msec()
	_run.call_deferred()

## One representative node per distinct (mesh, material) or particle/sprite kind.
func collect() -> void:
	var seen := {}
	items.clear()
	var stack: Array = [world]
	while not stack.is_empty() and items.size() < MAX_ITEMS:
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var key := ""
		if n is MeshInstance3D and n.mesh != null:
			key = _mesh_key(n.mesh, n.material_override)
		elif n is MultiMeshInstance3D and n.multimesh != null and n.multimesh.mesh != null:
			key = "mm|" + _mesh_key(n.multimesh.mesh, n.material_override)
		elif n is Sprite3D:
			key = "sprite|%s|%s|%s" % [n.billboard, n.shaded, n.transparent]
		elif n is Label3D:
			key = "label|%s" % [n.billboard]
		elif n is GPUParticles3D:
			key = "gpu|%d" % (n.process_material.get_instance_id() if n.process_material != null else 0)
		elif n is CPUParticles3D:
			key = "cpu|%d" % (n.mesh.get_instance_id() if n.mesh != null else 0)
		if key != "" and not seen.has(key):
			seen[key] = true
			items.append(n)

func _mesh_key(mesh: Mesh, over: Material) -> String:
	var parts: Array = [mesh.get_class()]
	if over != null:
		parts.append(over.get_instance_id())
	for i in mesh.get_surface_count():
		var m := mesh.surface_get_material(i)
		parts.append(m.get_instance_id() if m != null else 0)
		if mesh is ArrayMesh:
			parts.append(mesh.surface_get_format(i))
	return "|".join(parts.map(func(p): return str(p)))

func _build_card() -> void:
	layer = CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var card := ColorRect.new()
	card.color = Color("efe2c3")
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	card.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title := Label.new()
	title.text = "Bellroot"
	title.add_theme_font_override("font", BRIAR)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("5a3b26"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	label = Label.new()
	label.text = "Waking the village..."
	label.add_theme_font_override("font", BRIAR)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("7a5a3a"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	var row := CenterContainer.new()
	box.add_child(row)
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(360, 18)
	bar.show_percentage = false
	bar.max_value = 1.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("8fb35e")
	fill.set_corner_radius_all(9)
	var back := StyleBoxFlat.new()
	back.bg_color = Color("d6c39a")
	back.set_corner_radius_all(9)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	row.add_child(bar)
	tip = Label.new()
	tip.add_theme_font_override("font", BRIAR)
	tip.add_theme_font_size_override("font_size", 20)
	tip.add_theme_color_override("font_color", Color("9a7a58"))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(tip)

func _camera() -> Camera3D:
	return get_viewport().get_camera_3d()

func _spawn(n: Node) -> Node3D:
	var cam := _camera()
	if cam == null:
		return null
	var holder := Node3D.new()
	var at := cam.global_transform * Vector3((done_count % 5 - 2) * 0.35, 0.2 * (done_count % 3 - 1), -5.0)
	var inst: Node = n.duplicate(Node.DUPLICATE_USE_INSTANTIATION | Node.DUPLICATE_SCRIPTS)
	if inst == null:
		return null
	inst.set("visibility_range_end", 0.0)
	inst.set("visibility_range_begin", 0.0)
	for c in inst.get_children():
		c.queue_free()
	if inst is GPUParticles3D:
		inst.emitting = true
		inst.one_shot = false
	world.add_child(holder)
	holder.add_child(inst)
	if inst is Node3D:
		inst.position = Vector3.ZERO
		inst.rotation = Vector3.ZERO
		if inst is MeshInstance3D or inst is MultiMeshInstance3D:
			var box: AABB = inst.get_aabb()
			var m := maxf(box.size.x, maxf(box.size.y, box.size.z))
			inst.scale = Vector3.ONE * clampf(1.2 / maxf(m, 0.001), 0.02, 3.0)
			inst.position = -box.get_center() * inst.scale.x
	holder.global_position = at
	holder.visible = true
	return holder

func _run() -> void:
	# The village renders under the card, so judge "slow" against a baseline measured here, not a fixed number.
	var base_ms := 16.0
	var best := 1.0e9
	for i in 8:
		var a := Time.get_ticks_msec()
		await get_tree().process_frame
		best = minf(best, float(Time.get_ticks_msec() - a))   ## startup frames hitch; the fastest one is the true cost
	base_ms = maxf(best, 8.0)
	stats.base_ms = base_ms
	var last_ms := Time.get_ticks_msec()
	var per_frame := 4
	while done_count < items.size():
		if (Time.get_ticks_msec() - started_ms) / 1000.0 > MAX_SECONDS:
			stats.capped = true
			break
		var holders: Array = []
		for i in per_frame:
			if done_count >= items.size():
				break
			var src: Node = items[done_count]
			done_count += 1
			if is_instance_valid(src):
				var h := _spawn(src)
				if h != null:
					holders.append(h)
		bar.value = float(done_count) / maxf(items.size(), 1)
		tip.text = TIPS[(done_count / 24) % TIPS.size()]
		await get_tree().process_frame
		for h in holders:
			if is_instance_valid(h):
				h.queue_free()
		var now := Time.get_ticks_msec()
		var dt := float(now - last_ms)
		last_ms = now
		if dt > base_ms * 4.0 + SLOW_FRAME_MS:
			stats.slow_frames += 1
			per_frame = 1
		else:
			per_frame = mini(per_frame + 1, 8)
	stats.items = done_count
	stats.seconds = (Time.get_ticks_msec() - started_ms) / 1000.0
	bar.value = 1.0
	label.text = "Ready"
	await get_tree().process_frame
	var t := create_tween()
	t.tween_property(layer.get_child(0), "modulate:a", 0.0, 0.6)
	await t.finished
	running = false
	layer.queue_free()
	finished.emit()
