extends SceneTree
## Tests weapon layers in the actual online character texture compositor.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var visual_script: GDScript = load("res://scripts/online_visual.gd")
	if visual_script == null:
		push_error("GEAR_SMOKE_FAIL: online renderer cannot load")
		quit(1)
		return
	var looks: Array[String] = [
		"look:robe0.hood.staff0",
		"look:robe0.hood.staff1",
		"look:leather0.none.sword0",
		"look:leather0.none.hook1",
		"look:leather0.none.bow0",
		"look:plate0.helm.hammer0",
		"look:boughwarden.boughcap.staff4"
	]
	var hashes: Array[String] = []
	for look in looks:
		var actor: Node3D = visual_script.new()
		root.add_child(actor)
		actor.configure("Gear Test", "bellstaff", false, look)
		var tex: Texture2D = actor.sprite.texture
		if tex == null or tex.get_width() != 80 or tex.get_height() != 80:
			push_error("GEAR_SMOKE_FAIL: missing 80-pixel composite for " + look)
			quit(1)
			return
		hashes.append(tex.get_image().get_data().hex_encode().sha256_text())
		print("GEAR_SMOKE_PASS: visible equipped sprite ", look)
		actor.queue_free()
	if hashes[0] == hashes[1]:
		push_error("GEAR_SMOKE_FAIL: changing staff tiers had no visible pixels")
		quit(1)
		return
	if hashes[0] == hashes[6]:
		push_error("GEAR_SMOKE_FAIL: Boughwarden looks like default equipment")
		quit(1)
		return
	print("GEAR_SMOKE_PASS: weapons and armor create distinct rendered appearance")
	quit(0)
