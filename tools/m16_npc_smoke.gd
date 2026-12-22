extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
const Weather := preload("res://scripts/weather.gd")
func _initialize() -> void:
    call_deferred("_run")
func fail(reason: String) -> void:
    push_error("AMBER_NPC_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var world: Node = load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game: Node = world.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m16_npc_temp.json")
    game.new_game("bellstaff")
    # Witnesses sit 124-244m from spawn; town distance-culls actors at 40m,
    # so stand at the first witness or the reveal assert can never see them.
    game.player.global_position = Items.NPCS["ilex"].at
    for id in ["ilex", "bram"]:
        if not Items.NPCS.has(id) or not game.town.sprites.has(id) or Weather.zone_at(Items.NPCS[id].at) != "Amber Fields":
            fail("missing placed NPC " + id)
            return
        if game.town.sprites[id].visible or Moments.witness_response(game.flags,id) != "":
            fail("unseen witness shown too early " + id)
            return
    if game.town.quest_of("ilex") != "":
        fail("commission unlocked before evidence")
        return
    Moments.take_clue(game.flags,"amber",0)
    game.town._process(0.016)
    if not game.town.sprites["ilex"].visible or game.town.sprites["bram"].visible:
        fail("first clue reveal")
        return
    Moments.take_clue(game.flags,"amber",1)
    game.town._process(0.016)
    if not game.town.sprites["bram"].visible or Moments.witness_response(game.flags,"bram") == "":
        fail("second witness unavailable")
        return
    Moments.take_clue(game.flags,"amber",2)
    if game.town.quest_of("ilex") != "seed_notes":
        fail("commission not offered after evidence")
        return
    if not game.town.accept("seed_notes"):
        fail("commission not accepted")
        return
    Items.add(game.flags,"bark",5)
    if not game.town.can_finish("seed_notes"):
        fail("real materials not accepted")
        return
    var before: int = Items.count(game.flags,"bark")
    if not game.town.finish("seed_notes") or Items.count(game.flags,"bark") != before - 5 or game.town.finish("seed_notes"):
        fail("commission material/repeat reward incorrect")
        return
    # Follow-on errands from this giver are intentional; only the
    # finished commission itself must never be reoffered.
    if game.town.quest_of("ilex") == "seed_notes":
        fail("finished commission reoffered")
        return
    print("AMBER_NPC_PASS: staged NPC reveal, conflicting voices, finite paid field commission")
    quit(0)
