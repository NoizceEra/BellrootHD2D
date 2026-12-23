extends Node
## Shader warm-up behind a storybook loading card.
## A browser compiles each shader program the first time something using it is drawn (about 155 programs, over two
## minutes on a first visit on Windows Chromium). Drawing the whole village in the first frame froze the page before
## any card could appear. So all geometry starts on a hidden render layer and is revealed in place, one group at a
## time, under an opaque card with an honest progress bar. In place matters: lamp count and fog pick the program.
## Groups with nothing in view are then shown once in front of the camera, for at most EXTRA_SECONDS.
const Lite := preload("res://scripts/lite.gd")
const BRIAR := preload("res://art/fonts/Briarhand-Bold.ttf")
const MAX_SECONDS := 300.0   # safety net only: what is still hidden at this point compiles in one frame
const EXTRA_SECONDS := 20.0  # out-of-view groups, shown in front of the camera
const LITE_EXTRA_SECONDS := 8.0   # phones: keep the first visit short
const HIDDEN_LAYER := 1 << 18
const CHUNK := 4             # instances revealed per frame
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
var reveal: Array = []    # groups in view, each an Array of [node, original layers]
var hidden: Array = []    # every [node, original layers] still to restore
var view: Camera3D = null
var view_mask := 0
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
	_hide_world()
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
		var key := _key(n)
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

## Move every drawable off the camera's layers, grouped so one group is about one new program.
func _hide_world() -> void:
	view = _camera()
	reveal.clear()
	hidden.clear()
	if view == null:
		return
	view_mask = view.cull_mask
	view.cull_mask = view_mask & ~HIDDEN_LAYER
	var planes := view.get_frustum()
	var groups := {}
	var in_view := {}
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is GeometryInstance3D) or not n.is_visible_in_tree():
			continue
		var key := _key(n)
		if key == "":
			key = "other|%s" % n.get_class()
		var entry: Array = [n, n.layers]
		hidden.append(entry)
		n.layers = HIDDEN_LAYER
		if not groups.has(key):
			groups[key] = []
		groups[key].append(entry)
		if _in_view(n, planes):
			in_view[key] = true
	# Lamp count and fog can differ within a group, each a program of its own, so a
	# large group is split: fewer compiles per frame means shorter pauses.
	for key in groups:
		if in_view.has(key):
			for from in range(0, groups[key].size(), CHUNK):
				reveal.append(groups[key].slice(from, from + CHUNK))
	# Items already proved in place need no second showing in front of the camera.
	items = items.filter(func(n): return is_instance_valid(n) and not in_view.has(_key(n)))

func _in_view(n: GeometryInstance3D, planes: Array[Plane]) -> bool:
	var box: AABB = n.global_transform * n.get_aabb()
	if n.visibility_range_end > 0.0 and view.global_position.distance_to(box.get_center()) > n.visibility_range_end:
		return false
	for plane in planes:
		var inside := false
		for i in 8:
			if not plane.is_point_over(box.get_endpoint(i)):
				inside = true
				break
		if not inside:
			return false
	return true

static func _restore(entries: Array) -> void:
	for entry in entries:
		if is_instance_valid(entry[0]):
			entry[0].layers = entry[1]

func _key(n: Node) -> String:
	if n is MeshInstance3D and n.mesh != null:
		return _mesh_key(n.mesh, n.material_override)
	if n is MultiMeshInstance3D and n.multimesh != null and n.multimesh.mesh != null:
		return "mm|" + _mesh_key(n.multimesh.mesh, n.material_override)
	if n is Sprite3D:
		return "sprite|%s|%s|%s" % [n.billboard, n.shaded, n.transparent]
	if n is Label3D:
		return "label|%s" % [n.billboard]
	if n is GPUParticles3D:
		return "gpu|%d" % (n.process_material.get_instance_id() if n.process_material != null else 0)
	if n is CPUParticles3D:
		return "cpu|%d" % (n.mesh.get_instance_id() if n.mesh != null else 0)
	return ""

func _camera() -> Camera3D:
	return get_viewport().get_camera_3d()

func _spawn(n: Node) -> Node3D:
	var cam := _camera()
	if cam == null:
		return null
	var holder := Node3D.new()
	var at := cam.global_transform * Vector3((done_count % 5 - 2) * 0.35, 0.2 * (done_count % 3 - 1), -5.0)
	var inst: Node = n.duplicate(Node.DUPLICATE_USE_INSTANTIATION)   ## no scripts: they expect the children removed below
	if inst == null:
		return null
	inst.set("layers", 1)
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

func _progress(done: int, total: int) -> void:
	bar.value = float(done) / maxf(total, 1)
	label.text = "Waking the village... %d of %d" % [done, total]
	tip.text = TIPS[(done / 20) % TIPS.size()] + "  (the first visit takes a few minutes)"

func _run() -> void:
	# The world is hidden, so these frames are cheap: judge "slow" against them.
	var base_ms := 16.0
	var best := 1.0e9
	for i in 4:
		var a := Time.get_ticks_msec()
		await get_tree().process_frame
		best = minf(best, float(Time.get_ticks_msec() - a))   ## startup frames hitch; the fastest one is the true cost
	base_ms = maxf(best, 8.0)
	stats.base_ms = base_ms
	var total := reveal.size() + items.size()
	var shown_groups := 0
	var last_ms := Time.get_ticks_msec()
	# Phase 1: reveal what the first view needs, where it really stands.
	while shown_groups < reveal.size():
		if (Time.get_ticks_msec() - started_ms) / 1000.0 > MAX_SECONDS:
			stats.capped = true
			break
		_restore(reveal[shown_groups])
		shown_groups += 1
		_progress(shown_groups, total)
		# The bar set above is painted with this frame, and the chunk is drawn in it.
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		if float(now - last_ms) > base_ms * 4.0 + SLOW_FRAME_MS:
			stats.slow_frames += 1
		last_ms = now
	stats.in_view_seconds = (Time.get_ticks_msec() - started_ms) / 1000.0
	_restore(hidden)
	if view != null and is_instance_valid(view):
		view.cull_mask = view_mask
	await get_tree().process_frame
	# Phase 2: whatever was not in view, one at a time.
	var extra_from := Time.get_ticks_msec()
	var extra_limit := LITE_EXTRA_SECONDS if Lite.on() else EXTRA_SECONDS
	while done_count < items.size() and not stats.capped:
		if (Time.get_ticks_msec() - extra_from) / 1000.0 > extra_limit:
			break
		var src: Node = items[done_count]
		done_count += 1
		var h: Node3D = _spawn(src) if is_instance_valid(src) else null
		_progress(shown_groups + done_count, total)
		await get_tree().process_frame
		if h != null and is_instance_valid(h):
			h.queue_free()
	stats.items = shown_groups + done_count
	stats.seconds = (Time.get_ticks_msec() - started_ms) / 1000.0
	print("Warm-up: ", stats)
	bar.value = 1.0
	label.text = "Ready"
	await get_tree().process_frame
	var t := create_tween()
	t.tween_property(layer.get_child(0), "modulate:a", 0.0, 0.6)
	await t.finished
	running = false
	layer.queue_free()
	finished.emit()
