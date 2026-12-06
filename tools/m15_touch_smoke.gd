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
    game.save_path = "D:/tmp/bellroot_m15_touch_qa.json"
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
    touch.release()
    if game.player.touch_input != Vector2.ZERO or touch.stick_finger != -1:
        _fail("joystick not released while menu opens")
        return
    hud.windows.close()
    hud.set_paused(true)
    if not touch._controls_blocked() or touch.finger_down(8, point):
        _fail("game controls active during pause")
        return
    hud.set_paused(false)
    touch._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    if touch.stick_finger != -1:
        _fail("focus loss leaves movement held")
        return
    print("TOUCH_PASS: joystick, input blocking, pause and focus release")
    quit(0)
