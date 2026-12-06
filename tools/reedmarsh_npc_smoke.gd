extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Items := preload("res://scripts/items.gd")
const Weather := preload("res://scripts/weather.gd")
const Hero := preload("res://scripts/hero.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var main: Node = load("res://main.tscn").instantiate()
    root.add_child(main)
    await process_frame
    var game: Node = main.game
    if game == null:
        push_error("TURTLE_FAIL: game missing")
        quit(1)
        return
    for id in ["orra", "hesh"]:
        if not Items.NPCS.has(id) or not game.town.sprites.has(id):
            push_error("TURTLE_FAIL: NPC missing: " + id)
            quit(1)
            return
        if Weather.zone_at(Items.NPCS[id].at) != "Reedmarsh":
            push_error("TURTLE_FAIL: NPC outside the marsh: " + id)
            quit(1)
            return
        if game.town.sprites[id].visible or game.town.names[id].visible:
            push_error("TURTLE_FAIL: undiscovered NPC visible: " + id)
            quit(1)
            return
        game.player.global_position = Items.NPCS[id].at
        if game.town.nearby() != "":
            push_error("TURTLE_FAIL: undiscovered NPC interactable: " + id)
            quit(1)
            return
        for outfit in ["work", "rain", "festival"]:
            var sheet: String = "turtle_%s_%s" % [id, outfit]
            if Hero.sheet_frame(sheet, 0, 0) == null or Hero.sheet_frame(sheet, 7, 14) == null:
                push_error("TURTLE_FAIL: missing art frame " + sheet)
                quit(1)
                return

    Moments.claim_marsh_record(game.flags)
    Moments.claim_marsh_reply(game.flags)
    if not Moments.marsh_npc_available(game.flags, "orra") or Moments.marsh_npc_available(game.flags, "hesh"):
        push_error("TURTLE_FAIL: staged character reveal")
        quit(1)
        return
    game.town._process(0.016)
    if not game.town.sprites["orra"].visible or game.town.sprites["hesh"].visible:
        push_error("TURTLE_FAIL: Orra first contact not revealed")
        quit(1)
        return
    game.player.global_position = Items.NPCS["orra"].at
    if game.town.nearby() != "orra" or Moments.marsh_npc_response(game.flags, "orra") == "":
        push_error("TURTLE_FAIL: Orra first-contact dialogue")
        quit(1)
        return

    Moments.check_crossing(game.flags)
    game.town._process(0.016)
    game.player.global_position = Items.NPCS["hesh"].at
    if game.town.nearby() != "hesh" or not game.town.sprites["hesh"].visible or Moments.marsh_npc_response(game.flags, "hesh") == "":
        push_error("TURTLE_FAIL: Hesh post-inspection dialogue")
        quit(1)
        return
    var saved: Variant = JSON.parse_string(JSON.stringify(game.flags))
    if not saved is Dictionary or not Moments.marsh_npc_available(saved, "hesh"):
        push_error("TURTLE_FAIL: post-inspection reloading NPC gate")
        quit(1)
        return
    if game.flags.has("species_id") or game.flags.has("origin_id"):
        push_error("TURTLE_FAIL: playable species fields were added")
        quit(1)
        return
    print("TURTLE_PASS: artwork variants, in-world reveal, gated dialogue, persistence, frog-only saves")
    quit(0)
