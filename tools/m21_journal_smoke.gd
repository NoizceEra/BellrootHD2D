extends SceneTree
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m21_ui_smoke.json")
    game.new_game("bellstaff")
    game.player.global_position = Vector3(125,0,-36)
    var windows: PanelContainer = game.hud.windows
    windows.open("journal","",1)
    var found: Button = null
    for button in windows.find_children("*","Button",true,false):
        if button.text.contains("Practice Angling"):
            found = button
            break
    if found == null or not found.disabled:
        push_error("M21_UI_FAIL missing or enabled without bait")
        quit(1)
        return
    Items.add(game.flags,"feather",2)
    windows.redraw()
    found = null
    for button in windows.find_children("*","Button",true,false):
        if button.text.contains("Practice Angling") and not button.is_queued_for_deletion():
            found = button
            break
    if found == null or found.disabled:
        push_error("M21_UI_FAIL profession button did not become available")
        quit(1)
        return
    found.pressed.emit()
    if Items.count(game.flags,"feather") != 0 or Items.count(game.flags,"stew") != 1 or int(game.flags.get("professions",{}).get("angling",0)) != 1:
        push_error("M21_UI_FAIL action did not consume real bait")
        quit(1)
        return
    print("M21_UI_PASS: region-specific Field Journal button, disabled state, real inventory payment")
    quit(0)
