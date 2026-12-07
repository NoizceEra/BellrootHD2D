extends SceneTree
## QA gallery made entirely from the game project's actual pixelfx sprite sheets.
const CallingVFX := preload("res://scripts/calling_vfx.gd")
const PixelFX := preload("res://scripts/pixelfx.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var stage := Node3D.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	camera.current = true
	camera.position = Vector3(0, 15.0, 17.0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14.5
	stage.add_child(camera)
	camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1d1722")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a39280")
	env.ambient_light_energy = 0.7
	environment.environment = env
	stage.add_child(environment)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(32, 25)
	floor.mesh = floor_mesh
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("493630")
	floor_mat.roughness = 1.0
	floor.material_override = floor_mat
	stage.add_child(floor)
	var cls_ids := ["bellstaff", "bow", "blades", "hammer", "windhook"]
	var names := ["LUMI / BELLSTAFF", "FERN / BOW", "ZAPPA / BLADES", "BRAM / HAMMER", "PIP / WINDHOOK"]
	var types := ["bolt", "chain", "strike", "strike", "pull"]
	for col in 5:
		for tier in 3:
			var x: float = (float(col) - 2.0) * 3.7
			var z: float = (float(tier) - 1.0) * 4.0
			var fx_id: String = CallingVFX.resolved(cls_ids[col], tier, types[col])
			if fx_id.is_empty():
				push_error("SKILL_VFX_CAPTURE_FAIL missing effect " + cls_ids[col])
				quit(1)
				return
			var fx := PixelFX.spawn(stage, fx_id, Vector3(x, 0.0, z), {"height": 2.7, "additive": true})
			if fx == null:
				push_error("SKILL_VFX_CAPTURE_FAIL cannot render " + fx_id)
				quit(1)
				return
			var label := Label3D.new()
			label.text = names[col] + "\n" + (["TIER I", "TIER II", "TIER III"][tier])
			label.font_size = 36
			label.pixel_size = 0.012
			label.outline_size = 5
			label.modulate = Color("ffe0ac")
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.position = Vector3(x, 2.55, z)
			stage.add_child(label)
	for i in 10:
		await process_frame
	var png: Image = root.get_texture().get_image()
	if png == null or png.is_empty() or png.save_png("D:/tmp/bellroot_skills_all_tiers_vfx.png") != OK:
		push_error("SKILL_VFX_CAPTURE_FAIL screenshot")
		quit(1)
		return
	print("SKILL_VFX_CAPTURE_PASS: 15 actual pixelfx animations across five callings and three tiers")
	quit(0)
