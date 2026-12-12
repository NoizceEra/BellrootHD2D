extends SceneTree
func _initialize() -> void:
    call_deferred("_run")
func _fail(reason: String) -> void:
    push_error("TOUCH_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
        quit(2)
        return
    game.save_path = scratch.path_join("touch-qa.json")
    game.new_game("bellstaff")
    var hud: CanvasLayer = game.hud
    var touch: Control = hud.touch
    game.options.touch = "on"
    game.apply_options()
    if not touch.active or touch._controls_blocked():
        _fail("touch mode not enabled")
        return
    var point: Vector2 = Vector2(72, touch.size.y - 90.0)
    if not touch.finger_down(7, point) or touch.stick_finger != 7:
        _fail("joystick touch not claimed")
        return
    touch.finger_move(7, point + Vector2(65, -4))
    if game.player.touch_input == Vector2.ZERO:
        _fail("touch stick movement not propagated")
        return
    hud.windows.open("bag")
    if not touch._controls_blocked() or touch.finger_down(8, point):
        _fail("game controls pass through the inventory")
        return
    await process_frame
    if game.player.touch_input != Vector2.ZERO or touch.stick_finger != -1:
        _fail("joystick not released while menu opens")
        return
    hud.windows.close()
    if not touch.finger_down(9, point):
        _fail("joystick could not be reacquired after menu")
        return
    touch.finger_move(9, point + Vector2(50, 0))
    hud.set_paused(true)
    await process_frame
    if game.player.touch_input != Vector2.ZERO or touch.stick_finger != -1:
        _fail("pause leaves movement held without further input")
        return
    if not touch._controls_blocked() or touch.finger_down(8, point):
        _fail("game controls active during pause")
        return
    hud.set_paused(false)
    touch._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    if touch.stick_finger != -1:
        _fail("focus loss leaves movement held")
        return
    touch.size = Vector2(640, 360)
    var controls: Dictionary = touch.buttons()
    var ids: Array = controls.keys()
    for i in ids.size():
        for j in range(i + 1, ids.size()):
            var a: Array = controls[ids[i]]
            var b: Array = controls[ids[j]]
            if (a[0] as Vector2).distance_to(b[0]) < float(a[1]) + float(b[1]):
                _fail("compact touchscreen targets overlap: %s / %s" % [ids[i], ids[j]])
                return
    print("TOUCH_PASS: joystick, input blocking, pause, focus release and 640px nonoverlapping controls")
    main.process_mode=Node.PROCESS_MODE_DISABLED
    game.sfx.music_on=false
    game.sfx.set_process(false)
    for child in main.find_children("*","AudioStreamPlayer",true,false):
        child.stop()
        child.stream=null
    await create_timer(.5).timeout
    main.queue_free()
    await process_frame
    quit(0)
