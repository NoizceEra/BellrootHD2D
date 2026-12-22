extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
const Weather := preload("res://scripts/weather.gd")
func _initialize() -> void:
    call_deferred("_run")
func fail(reason: String) -> void:
    push_error("M20_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var main: Node = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m20_smoke_temp.json")
    game.new_game("bellstaff")
    # Witnesses sit 124-244m from spawn; town distance-culls actors at 40m,
    # so stand at the first witness or the reveal assert can never see them.
    game.player.global_position = Items.NPCS["nima"].at
    var trail: Dictionary = Moments.TRAILS["silent_root"]
    if trail.steps.size() != 3 or not Moments.valid_sites():
        fail("invalid sites or stage count")
        return
    for id in ["nima","kell"]:
        if not Items.NPCS.has(id) or not game.town.sprites.has(id) or Weather.zone_at(Items.NPCS[id].at) != trail.zone:
            fail("witness placement " + id)
            return
        if game.town.sprites[id].visible or Moments.witness_response(game.flags,id) != "":
            fail("witness visible too early")
            return
    if game.town.quest_of("nima") != "":
        fail("premature commission")
        return
    for i in 3:
        var site: Dictionary = trail.steps[i]
        if Weather.zone_at(site.at) != trail.zone or Moments.take_clue(game.flags,"silent_root",i+1) != {}:
            fail("site outside region or stage skip")
            return
        if Moments.near_clue(site.at,game.flags) != ["silent_root",i]:
            fail("clue interaction/sequence")
            return
        if Moments.take_clue(game.flags,"silent_root",i).is_empty() or not Moments.take_clue(game.flags,"silent_root",i).is_empty():
            fail("claim paid twice")
            return
        var loaded: Variant = JSON.parse_string(JSON.stringify(game.flags))
        if Moments.clue_count(loaded,"silent_root") != i+1:
            fail("save JSON roundtrip")
            return
        game.town._process(0.016)
        if i == 0 and (not game.town.sprites["nima"].visible or game.town.sprites["kell"].visible):
            fail("first witness reveal")
            return
        if i == 1 and (not game.town.sprites["kell"].visible or Moments.witness_response(game.flags,"kell") == ""):
            fail("second witness reveal")
            return
    if Moments.witness_response(game.flags,"nima") == Moments.witness_response(game.flags,"kell"):
        fail("identical witness accounts")
        return
    if game.town.quest_of("nima") != "quiet_ledger" or not game.town.accept("quiet_ledger"):
        fail("commission unlock")
        return
    Items.add(game.flags,"mist",5)
    var before: int = Items.count(game.flags,"mist")
    if not game.town.finish("quiet_ledger") or Items.count(game.flags,"mist") != before-5:
        fail("real payment")
        return
    # Follow-on errands from this giver are intentional; only the
    # finished commission itself must never be reoffered.
    if game.town.finish("quiet_ledger") or game.town.quest_of("nima") == "quiet_ledger":
        fail("repeated commission reward")
        return
    print("M20_PASS: three staged clues, two voices, one-time material commission, JSON persistence")
    quit(0)
