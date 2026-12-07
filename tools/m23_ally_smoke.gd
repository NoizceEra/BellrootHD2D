extends SceneTree
const Ally := preload("res://scripts/ally.gd")
const Data := preload("res://scripts/data.gd")
class TestPlayer extends Node:
    var level: int = 1
class TestGame extends Node:
    var player := TestPlayer.new()
func _initialize() -> void:
    for class_id in Data.CLASSES:
        var game := TestGame.new()
        var ally: Node = Ally.new()
        ally.game = game
        ally.class_id = class_id
        ally.level = 1
        ally.max_hp = float(Data.CLASSES[class_id].hp)
        ally.hp = ally.max_hp * 0.5
        game.player.level = 30
        ally.match_level(false)
        if ally.level != 30 or absf(ally.hp / ally.max_hp - 0.5) > 0.002:
            push_error("M23_FAIL: level-up healed wounded ally " + class_id)
            quit(1)
            return
        game.player.level = 1
        ally.match_level(false)
        if absf(ally.hp / ally.max_hp - 0.5) > 0.002:
            push_error("M23_FAIL: level down failed HP ratio " + class_id)
            quit(1)
            return
        ally.hp = 0
        ally.alive = false
        game.player.level = 30
        ally.match_level(false)
        if ally.hp != 0 or ally.alive:
            push_error("M23_FAIL: downed ally automatically revived " + class_id)
            quit(1)
            return
        ally.match_level(true)
        if ally.hp != ally.max_hp:
            push_error("M23_FAIL: explicit refill broken " + class_id)
            quit(1)
            return
        # This SceneTree smoke never enters build_body(), so the Unit's
        # detached Sprite3D/Label3D and the stub player are not node children.
        # Release them explicitly to avoid false-positive renderer/ObjectDB leaks.
        ally.sprite.free()
        ally.plate.free()
        ally.free()
        game.player.free()
        game.free()
        print("M23_PASS: " + class_id)
    print("M23_COMBAT_PASS: every class preserves injuries, downed status and explicit refill")
    quit(0)
