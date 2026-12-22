extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
const Weather := preload("res://scripts/weather.gd")
func _initialize() -> void:
    call_deferred("_run")
func fail(reason: String) -> void:
    push_error("M18_FAIL: " + reason)
    quit(1)
func _run() -> void:
    var main: Node = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    game.save_path = ProjectSettings.globalize_path("user://bellroot_m18_smoke_temp.json")
    game.new_game("bellstaff")
    # Witnesses sit 124-244m from spawn; town distance-culls actors at 40m,
    # so stand at the first witness or the reveal assert can never see them.
    game.player.global_position = Items.NPCS["cinder"].at
    var trail: Dictionary = Moments.TRAILS["emberdeep"]
    if trail.steps.size() != 3 or not Moments.valid_sites():
        fail("invalid sites or stage count")
        return
    for id in ["cinder","ashen"]:
        if not Items.NPCS.has(id) or not game.town.sprites.has(id) or Weather.zone_at(Items.NPCS[id].at) != trail.zone:
            fail("witness placement " + id)
            return
        if game.town.sprites[id].visible or Moments.witness_response(game.flags,id) != "":
            fail("witness visible too early")
            return
    if game.town.quest_of("cinder") != "":
        fail("premature commission")
        return
    for i in 3:
        var site: Dictionary = trail.steps[i]
        if Weather.zone_at(site.at) != trail.zone or Moments.take_clue(game.flags,"emberdeep",i+1) != {}:
            fail("site outside region or stage skip")
            return
        if Moments.near_clue(site.at,game.flags) != ["emberdeep",i]:
            fail("clue interaction/sequence")
            return
        if Moments.take_clue(game.flags,"emberdeep",i).is_empty() or not Moments.take_clue(game.flags,"emberdeep",i).is_empty():
            fail("claim paid twice")
            return
        var loaded: Variant = JSON.parse_string(JSON.stringify(game.flags))
        if Moments.clue_count(loaded,"emberdeep") != i+1:
            fail("save JSON roundtrip")
            return
        game.town._process(0.016)
        if i == 0 and (not game.town.sprites["cinder"].visible or game.town.sprites["ashen"].visible):
            fail("first witness reveal")
            return
        if i == 1 and (not game.town.sprites["ashen"].visible or Moments.witness_response(game.flags,"ashen") == ""):
            fail("second witness reveal")
            return
    if Moments.witness_response(game.flags,"cinder") == Moments.witness_response(game.flags,"ashen"):
        fail("identical witness accounts")
        return
    if game.town.quest_of("cinder") != "kiln_safety" or not game.town.accept("kiln_safety"):
        fail("commission unlock")
        return
    Items.add(game.flags,"pith",5)
    var before: int = Items.count(game.flags,"pith")
    if not game.town.finish("kiln_safety") or Items.count(game.flags,"pith") != before-5:
        fail("real payment")
        return
    # Follow-on errands from this giver are intentional; only the
    # finished commission itself must never be reoffered.
    if game.town.finish("kiln_safety") or game.town.quest_of("cinder") == "kiln_safety":
        fail("repeated commission reward")
        return
    print("M18_PASS: three staged clues, two voices, one-time material commission, JSON persistence")
    quit(0)
