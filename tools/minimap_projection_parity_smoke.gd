extends SceneTree
## Compare the live HUD's projection methods with their exact former branch
## ordering. This checks geometry and the real UI object, not GPU frame rate.
## Run source or external script with --main-pack and disposable save root.
const Atlas = preload("res://scripts/realm_atlas.gd")
const Ring = preload("res://scripts/lebellia_ring.gd")
const Outer = preload("res://scripts/lebellia_outskirts.gd")
const Routes = preload("res://scripts/underroot/routes.gd")
const Capital = preload("res://scripts/lebellia.gd")
var checks := 0
var failures := 0
var digest := HashingContext.new()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("MINIMAP_PROJECTION_FAIL " + message)

func _legacy_to(m: Control, p: Vector3) -> Vector2:
	var ring = load("res://scripts/lebellia_ring.gd")
	var rid: String = ring.at(m.game.player.global_position)
	if m.whole and rid != "":
		var rb: Rect2 = ring.bounds(rid)
		return (Vector2(p.x,p.z)-rb.position)/rb.size*m.size
	var outer = load("res://scripts/lebellia_outskirts.gd")
	var oid: String = outer.at(m.game.player.global_position)
	if m.whole and oid != "":
		var bounds: Rect2 = outer.bounds(oid)
		return (Vector2(p.x,p.z)-bounds.position)/bounds.size*m.size
	if m.whole and m._realm_id() != "":
		return Atlas.project(m._realm_id(),p,m.size)
	if m.whole:
		var bounds := Rect2(Vector2(Capital.CENTER.x,Capital.CENTER.z)-Capital.SIZE/2,Capital.SIZE) if Capital.holds(m.game.player.global_position) else Rect2(-30,-58,326,116)
		return (Vector2(p.x,p.z)-bounds.position)/bounds.size*m.size
	var c: Vector3 = m.game.player.global_position
	return m.size/2.0+Vector2(p.x-c.x,p.z-c.z)*(m.size.x/m.span)

func _legacy_from(m: Control, pos: Vector2) -> Vector3:
	if m.whole and Routes.at(m.game.player.global_position) != "":
		return Vector3.INF
	var ring = load("res://scripts/lebellia_ring.gd")
	var rid: String = ring.at(m.game.player.global_position)
	if m.whole and rid != "":
		var rb: Rect2 = ring.bounds(rid)
		var w := rb.position + pos/m.size*rb.size
		return Vector3(w.x,0,w.y)
	var outer = load("res://scripts/lebellia_outskirts.gd")
	var oid: String = outer.at(m.game.player.global_position)
	if m.whole and oid != "":
		var bounds: Rect2 = outer.bounds(oid)
		var w := bounds.position+pos/m.size*bounds.size
		return Vector3(w.x,0,w.y)
	if m.whole and m._realm_id() != "":
		var f := Atlas.fit(m._realm_id(),m.size)
		if not f.has_point(pos):
			return Vector3.INF
		var b := Atlas.bounds(m._realm_id())
		var w := b.position+(pos-f.position)/f.size*b.size
		return Vector3(w.x,0,w.y)
	if m.whole:
		var bounds := Rect2(Vector2(Capital.CENTER.x,Capital.CENTER.z)-Capital.SIZE/2,Capital.SIZE) if Capital.holds(m.game.player.global_position) else Rect2(-30,-58,326,116)
		var w := bounds.position+pos/m.size*bounds.size
		return Vector3(w.x,0,w.y)
	var c: Vector3 = m.game.player.global_position
	var d: Vector2 = (pos-m.size/2.0)/(m.size.x/m.span)
	return Vector3(c.x+d.x,0,c.z+d.y)

func _remember(v: Variant) -> void:
	digest.update(var_to_bytes(v))

func _click(button: MouseButton, at: Vector2) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	event.position = at
	return event

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not "--world-url=off" in OS.get_cmdline_user_args():
		quit(2)
		return
	var save := scratch.path_join("minimap-projection.json")
	if FileAccess.file_exists(save):
		quit(2)
		return
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node = world.game
	game.save_path = save
	game.new_game("bellstaff", "MapQA")
	if world.arrival.locked():
		world.arrival.finish()
	game.hud.close_menus()
	var small: Control = game.hud.minimap
	var chart: Control = game.hud.bigmap
	_check(is_instance_valid(small) and is_instance_valid(chart) and not small.whole and chart.whole,"actual distinct HUD minimap and chart")
	var saved_at: Vector3 = game.player.global_position
	var small_size := small.size
	var chart_size := chart.size
	var small_min := small.custom_minimum_size
	var chart_min := chart.custom_minimum_size
	small.custom_minimum_size = Vector2.ZERO
	chart.custom_minimum_size = Vector2.ZERO
	var small_span: float = small.span
	var chart_local: bool = chart.local_atlas
	var silent: bool = small.visible
	small.visible = false
	chart.visible = false
	var centers: Array[Vector3] = [saved_at,Vector3.ZERO,Vector3(24,0,-160),Vector3(-120,0,-93),Vector3(420,0,0),Vector3(150,0,0),Vector3(1100,0,-900),Vector3(-24,0,-50),Vector3(76,0,50),Vector3(-70,0,-111)]
	for id in Ring.IDS:
		var b: Rect2 = Ring.bounds(id)
		centers.append(Vector3(b.get_center().x,0,b.get_center().y))
		centers.append(Vector3(b.position.x,0,b.position.y))
		centers.append(Vector3(b.end.x,0,b.end.y))
	for id in Outer.IDS:
		var b: Rect2 = Outer.bounds(id)
		centers.append(Vector3(b.get_center().x,0,b.get_center().y))
		centers.append(Vector3(b.position.x,0,b.position.y))
		centers.append(Vector3(b.end.x,0,b.end.y))
	for id in Routes.IDS:
		centers.append(Routes.CENTERS[id])
	digest.start(HashingContext.HASH_SHA256)
	for c in centers:
		game.player.global_position = c
		for pair in [[small, [Vector2(174,174),Vector2(128,128),Vector2(144,108)]],[chart,[Vector2(900,320),Vector2(844,390),Vector2(390,430)]]]:
			var m: Control = pair[0]
			for extent in pair[1]:
				m.size = extent
				_check(m.size == extent, "map uses exact requested viewport %s" % [extent])
				for span_value in [18.0,36.0,72.0]:
					m.span = span_value
					for local in [false,true]:
						m.local_atlas = local
						for p in [c,c+Vector3(2,0,-3),c+Vector3(-85,5,85),Vector3.ZERO,Vector3(420,12,0),Vector3(-120,0,-140)]:
							var projected: Vector2 = m._to_map(p)
							var exact := _legacy_to(m,p)
							_check(projected == exact,"world to map at %s -> %s" % [c,p])
							_remember(projected)
							var back: Vector3 = m._from_map(projected)
							_check(back == _legacy_from(m,exact),"inverse map projection at %s -> %s" % [c,p])
							_remember(back)
						for click in [Vector2.ZERO,m.size/2,m.size-Vector2.ONE,Vector2(-6,-6),m.size+Vector2.ONE]:
							var back: Vector3 = m._from_map(click)
							_check(back == _legacy_from(m,click),"actual map click at %s: %s" % [c,click])
							_remember(back)
	# Keep same scene and real map contracts: clicking minimap never drops a pin;
	# chart drops/clears pins; schematic Underroot still refuses one.
	game.player.global_position = Vector3(150,0,0)
	chart.local_atlas = false
	chart.size = Vector2(900,320)
	var spot := Vector3(60,0,-20)
	game.map_pin = Vector3.INF
	small._gui_input(_click(MOUSE_BUTTON_LEFT,small.size/2))
	_check(game.map_pin == Vector3.INF,"small map never drops a pin")
	chart._gui_input(_click(MOUSE_BUTTON_LEFT,chart._to_map(spot)))
	_check(game.map_pin.distance_to(spot)<0.5,"whole chart drops the same physical pin")
	chart._gui_input(_click(MOUSE_BUTTON_LEFT,chart._to_map(spot)))
	_check(game.map_pin == Vector3.INF,"whole chart click clears pin")
	game.player.global_position = Routes.CENTERS["underroot_landing"]
	chart._gui_input(_click(MOUSE_BUTTON_LEFT,chart.size/2))
	_check(game.map_pin == Vector3.INF,"schematic Underroot still refuses pin")
	# Small map projections are the hot operation for all dots/areas. These
	# repeated real HUD calls isolate that cost without claiming GPU savings.
	game.player.global_position = saved_at
	small.size = Vector2(174,174)
	small.span = 36.0
	var points: Array[Vector3] = []
	for i in range(160):
		points.append(saved_at+Vector3(float(i%17)-8.0,0,float(int(i/17))-4.0))
	var total := Vector2.ZERO
	for p in points:
		total += small._to_map(p)
	var samples: Array[float] = []
	for trial in range(5):
		var at := Time.get_ticks_usec()
		for n in range(80):
			for p in points:
				total += small._to_map(p)
		samples.append(float(Time.get_ticks_usec()-at)/1000.0)
	print("MINIMAP_PROJECT_COST: 12800 live HUD projections/trial, milliseconds=",samples," checksum=",total)
	game.player.global_position = saved_at
	small.custom_minimum_size = small_min
	small.size = small_size
	small.span = small_span
	small.local_atlas = false
	chart.custom_minimum_size = chart_min
	chart.size = chart_size
	chart.local_atlas = chart_local
	small.visible = silent
	chart.visible = false
	await process_frame
	world.queue_free()
	await process_frame
	await create_timer(0.5).timeout
	print("MINIMAP_PROJECTION_PARITY: ",checks," checks; ",failures," failures; sha256=",digest.finish().hex_encode())
	quit(1 if failures else 0)
