extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
const Weather := preload("res://scripts/weather.gd")
func _initialize() -> void:
    call_deferred("_run")
func fail(reason: String) -> void:
    push_error("GLASS_NPC_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var world: Node = load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game: Node = world.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m17_npc_temp.json")
    game.new_game("bellstaff")
    # Witnesses sit 124-244m from spawn; town distance-culls actors at 40m,
    # so stand at the first witness or the reveal assert can never see them.
    game.player.global_position = Items.NPCS["neri"].at
    for id in ["neri", "venn"]:
        if not Items.NPCS.has(id) or not game.town.sprites.has(id) or Weather.zone_at(Items.NPCS[id].at) != "Glasswater Shore":
            fail("missing NPC or wrong zone " + id)
            return
        if game.town.sprites[id].visible or Moments.witness_response(game.flags,id) != "":
            fail("undiscovered local testimony leaked " + id)
            return
    if game.town.quest_of("neri") != "":
        fail("charts commission offered before evidence")
        return
    Moments.take_clue(game.flags,"glasswater",0)
    game.town._process(0.016)
    if not game.town.sprites["neri"].visible or game.town.sprites["venn"].visible:
        fail("incorrect first witness visibility")
        return
    Moments.take_clue(game.flags,"glasswater",1)
    game.town._process(0.016)
    if not game.town.sprites["venn"].visible or Moments.witness_response(game.flags,"venn") == "":
        fail("second witness unavailable")
        return
    Moments.take_clue(game.flags,"glasswater",2)
    if game.town.quest_of("neri") != "shore_charts" or not game.town.accept("shore_charts"):
        fail("charts commission not available after proof")
        return
    Items.add(game.flags,"mist",5)
    if not game.town.can_finish("shore_charts"):
        fail("commission did not require real inventory")
        return
    var before: int = Items.count(game.flags,"mist")
    if not game.town.finish("shore_charts") or Items.count(game.flags,"mist") != before - 5 or game.town.finish("shore_charts"):
        fail("material payment or repeat reward")
        return
    # Follow-on errands from this giver are intentional; only the
    # finished commission itself must never be reoffered.
    if game.town.quest_of("neri") == "shore_charts":
        fail("finished commission reoffered")
        return
    print("GLASS_NPC_PASS: staged Neri/Venn dialogue, single paid chart-preservation quest")
    quit(0)
