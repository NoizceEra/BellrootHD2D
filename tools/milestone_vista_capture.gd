extends SceneTree
## Native screenshot proof of M18/M19/M20 regional NPC and scenery integration.
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = "D:/tmp/bellroot_m18_m20_vista_temp.json"
    game.new_game("bellstaff")
    game.options.ui_skin = "storybook"
    game.apply_options()
    for detail in [
        ["emberdeep", "cinder"],
        ["starfall", "lyra"],
        ["silent_root", "nima"]
    ]:
        var region: String = detail[0]
        var npc: String = detail[1]
        for i in 3:
            Moments.take_clue(game.flags, region, i)
        game.update_world()
        game.town._process(0.016)
        game.player.global_position = Items.NPCS[npc].at + Vector3(0.0, 0.0, 2.8)
        main._follow(1.0)
        main._update_weather(0.016)
        game.hud.refresh(0.016)
        for i in 8:
            await process_frame
        var image: Image = root.get_texture().get_image()
        var path: String = "D:/tmp/bellroot-vista-" + region + ".png"
        if image.is_empty() or image.save_png(path) != OK:
            push_error("VISTA_FAIL: " + region)
            quit(1)
            return
        print("VISTA_PASS: " + region + " " + str(image.get_size()))
    quit(0)
