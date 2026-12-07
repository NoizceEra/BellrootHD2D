extends SceneTree
const Dungeons := preload("res://scripts/dungeon.gd")
const Items := preload("res://scripts/items.gd")
const Zones := preload("res://scripts/zones.gd")
func _initialize() -> void:
    call_deferred("_run")
func fail(reason: String) -> void:
    push_error("M22_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var main: Node3D = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m22_bonus_smoke.json")
    game.new_game("bellstaff")
    for which in Dungeons.FIRST_CLEAR_BONUSES:
        game.dungeon.id = which
        game.dungeon.floor_no = int(Zones.DUNGEONS[which].floors)
        game.dungeon.cleared = false
        var material: String = Dungeons.FIRST_CLEAR_BONUSES[which].keys()[0]
        var amount: int = Dungeons.FIRST_CLEAR_BONUSES[which][material]
        var old_count: int = Items.count(game.flags, material)
        if Dungeons.first_clear_bonus(which, 0).is_empty() or not Dungeons.first_clear_bonus(which, 1).is_empty():
            fail("helper gave bonus on repeat " + which)
            return
        game.dungeon._reward()
        if not game.dungeon.cleared or int(game.flags.dungeons.get(which,0)) != 1 or Items.count(game.flags, material) != old_count + amount:
            fail("first-clear bonus missing " + which)
            return
        var after: int = Items.count(game.flags, material)
        game.dungeon.cleared = false
        game.dungeon._reward()
        if Items.count(game.flags, material) != after or int(game.flags.dungeons.get(which,0)) != 2:
            fail("duplicate first-clear reward " + which)
            return
        var reloaded: Variant = JSON.parse_string(JSON.stringify(game.flags))
        if int(reloaded.dungeons.get(which,0)) != 2:
            fail("clear count missing after save " + which)
            return
        print("M22_PASS: " + which)
    if not Dungeons.first_clear_bonus("belfry",0).is_empty():
        fail("endless Belfry received finite first-clear material")
        return
    print("M22_DUNGEON_PASS: six first-clear caches, safe repeat clears and serialized legacy counters")
    quit(0)
