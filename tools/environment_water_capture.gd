extends SceneTree
const Biome := preload("res://scripts/biome.gd")
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    main.game.save_path = "D:/tmp/bellroot_water_visual_temp.json"
    main.game.new_game("bellstaff")
    var bank_x: float = Biome.river_x(-38.0)
    main.player.global_position = Vector3(bank_x - 3.0, 0, -38.0)
    main._follow(1.0)
    main._update_weather(0.016)
    for i in 6:
        await process_frame
    var image: Image = root.get_texture().get_image()
    if image.is_empty() or image.save_png("D:/tmp/bellroot-env-river.png") != OK:
        push_error("RIVER_CAPTURE_FAIL")
        quit(1)
        return
    print("RIVER_CAPTURE_PASS: " + str(image.get_size()))
    quit(0)
