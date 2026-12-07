extends SceneTree
## Native visual QA: show advanced V2 ability artwork in the real Skills panel.
const Paths := preload("res://scripts/paths.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    DisplayServer.window_set_size(Vector2i(1280, 720))
    var main: Node = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = ProjectSettings.globalize_path("user://v2_advancement_capture_qa.json")
    game.new_game("bellstaff")
    game.options.ui_skin = "storybook"
    game.apply_options()
    var p: Node = game.player
    p.level = 40
    var build: Dictionary = p.build()
    var first: Dictionary = Paths.LIST["bellstaff"][0]
    build.path = str(first.id)
    build.path2 = str(first.then[0].id)
    game.hud.rebuild_hotbar()
    game.hud.skill_panel.tab = 0
    game.hud.skill_panel.picked = "8"
    game.hud.skill_panel.open()
    for i in 20:
        await process_frame
    game.hud.skill_panel.scroll_box.scroll_vertical = 275
    for i in 12:
        await process_frame
    var image: Image = root.get_texture().get_image()
    if image == null or image.is_empty() or image.save_png("D:/tmp/bellroot_v2_220_advanced_in_game.png") != OK:
        push_error("V2_ADVANCED_CAPTURE_FAIL")
        quit(1)
        return
    for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
        if FileAccess.file_exists(game.save_path + suffix):
            DirAccess.remove_absolute(game.save_path + suffix)
    print("V2_ADVANCED_CAPTURE_PASS: real advanced Bellstaff icons in native Skills UI")
    quit(0)
