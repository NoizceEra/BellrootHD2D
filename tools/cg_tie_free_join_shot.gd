extends SceneTree
## QA shot: Cloudgrove endings after in-place join, real runtime —
## CgTie tethers (4 prims -> 1 mesh) and CgFree sails (12 -> 2),
## same authored-style camera south of the landing, 2.5D frame.
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/cg_tie_free_join_shot.gd -- <out_prefix>
const Main := preload("res://main.tscn")
const Cloud := preload("res://scripts/cloudgrove.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	w.region_stream.ensure("cloudgrove")
	await process_frame
	for child in w.get_children():
		if child is CanvasLayer:
			child.visible = false
	var cam := Camera3D.new()
	cam.position = Cloud.CENTRE + Vector3(0, 17, 44)
	cam.look_at_from_position(cam.position, Cloud.CENTRE + Vector3(0, -1, 8), Vector3.UP)
	cam.fov = 46
	w.add_child(cam)
	cam.current = true
	var args := OS.get_cmdline_user_args()
	var prefix: String = args[0] if args.size() > 0 else "/tmp/cg_join"
	for ending in ["tie", "free"]:
		Cloud.apply(w, ending)
		for n in 10:
			await process_frame
		var out: String = prefix + "_" + ending + ".png"
		root.get_texture().get_image().save_png(out)
		print("cg join shot: ", out)
	quit(0)
