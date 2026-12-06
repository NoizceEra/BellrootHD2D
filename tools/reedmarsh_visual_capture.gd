extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = "D:/tmp/bellroot_reedmarsh_visual_qa_save.json"
    game.new_game("bellstaff")
    Moments.claim_marsh_record(game.flags)
    Moments.claim_marsh_reply(game.flags)
    Moments.check_crossing(game.flags)
    game.update_world()
    game.player.global_position = Vector3(143, 0, -38)
    main._follow(1.0)
    game.town._process(0.016)
    for i in 4:
        await process_frame
    var shot: Image = root.get_texture().get_image()
    if shot == null or shot.is_empty():
        push_error("QA_FAIL: frame capture unavailable")
        quit(1)
        return
    var path := "D:/tmp/bellroot-reedmarsh-npc-qa.png"
    if shot.save_png(path) != OK:
        push_error("QA_FAIL: could not save frame")
        quit(1)
        return
    print("QA_SCREENSHOT: " + path + " size=" + str(shot.get_size()))
    game.player.global_position = Vector3(151, 0, -42)
    main._follow(1.0)
    game.hud.windows.talk("hesh")
    for i in 5:
        await process_frame
    var talk_image: Image = root.get_texture().get_image()
    var talk_path := "D:/tmp/bellroot-reedmarsh-hesh-dialogue.png"
    if talk_image.save_png(talk_path) != OK:
        push_error("QA_FAIL: Hesh dialogue capture unavailable")
        quit(1)
        return
    print("QA_SCREENSHOT: " + talk_path + " size=" + str(talk_image.get_size()))
    root.get_window().size = Vector2i(926, 428)
    for i in 8:
        await process_frame
    var small_image: Image = root.get_texture().get_image()
    var small_path := "D:/tmp/bellroot-reedmarsh-small-viewport.png"
    if small_image.save_png(small_path) != OK:
        push_error("QA_FAIL: small viewport capture unavailable")
        quit(1)
        return
    print("QA_SCREENSHOT: " + small_path + " size=" + str(small_image.get_size()))
    quit(0)
