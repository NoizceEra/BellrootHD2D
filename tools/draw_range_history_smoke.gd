extends SceneTree
## What is drawn must not depend on where the camera was before. A hysteresis margin does that:
## a hidden piece only appears inside end - margin, a shown one stays to end + margin. On phones
## it left out house walls, plaza paving and the bell after Continue.
## Run: godot --headless --path . --script res://tools/draw_range_history_smoke.gd [-- --lite]
const Main = preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main = Main.instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame
	var ranged := 0
	var bad: Array[String] = []
	for n in main.find_children("*", "GeometryInstance3D", true, false):
		if n is Label3D or n is Sprite3D or n is AnimatedSprite3D or n.get_aabb().size.length() >= 40.0:
			continue
		if n.visibility_range_end > 0.0:
			ranged += 1
			if n.visibility_range_end_margin != 0.0:
				bad.append(str(n.get_path()))
	print("draw_range_history_smoke: %d ranged pieces, %d with a hysteresis margin %s" % [ranged, bad.size(), str(bad.slice(0, 3))])
	quit(1 if ranged == 0 or not bad.is_empty() else 0)
