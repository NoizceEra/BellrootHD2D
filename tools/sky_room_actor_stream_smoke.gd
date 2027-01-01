extends SceneTree
## Actual Sunleaf door pre-pack (adjacent sky room coordinates), verified pack
## mount, then actual sky room entrances and their original resident sprites.
## No production saves/account; synthetic ferry eligibility only.
const Rooms=preload("res://scripts/interiors.gd")
const Items=preload("res://scripts/items.gd")
var checks:=0
var fails:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        print("SKY_ROOM_FAIL ",label)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("sky-room-hero.json")
    var attempt:=scratch.path_join("sky-room-far.pck")
    if FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):
        quit(2)
        return
    var source:=args[0]
    var f:=FileAccess.open(source,FileAccess.READ)
    if f==null:quit(2);return
    var size:=f.get_length()
    f.close()
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("bellstaff","SkyRoomQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    check(not pack.mounted,"withheld pack")
    var town:Node=game.town
    # Move to the legitimate exterior door then exercise the normal entry
    # action. The resulting room location is the authored x630, z170.
    game.dungeon._move(Rooms.LIST.sunleaf_tailor.door+Vector3(0,0,.6))
    check(Rooms.action(game)==["enter","sunleaf_tailor"],"actual Tailor door")
    check(Rooms.interact(game),"actual Tailor entry")
    await process_frame
    await process_frame
    check(Rooms.at(game.player.global_position)=="sunleaf_tailor","actual Tailor room")
    for id in ["sky-eris","sky-tavian"]:
        var actor:Sprite3D=town.sprites[id]
        check(actor.global_position.distance_squared_to(game.player.global_position)<1600.0,"within numerical visual radius "+id)
        check(not actor.visible and actor.texture==null and not town.names[id].visible and not town.marks[id].visible,"no unloaded adjacent sky actor "+id)
    check(town.nearby() not in ["sky-eris","sky-tavian"],"no adjacent reader interaction")
    game.flags.chests.append("cloudgrove_test_road_open")
    var cloud:GDScript=load("res://scripts/cloudgrove.gd")
    game.player.level=cloud.LEVEL
    game.player.refresh_stats()
    game.flags.coins=cloud.FEE+200
    game.dungeon._move(town.npc_position("hopper")+Vector3(0,0,.7))
    check(town.nearby()=="hopper","actual ferry departure")
    check(game.save_game(),"durable departure save")
    var before:=FileAccess.get_sha256(save_path)
    check(not game.sky_ferry(true),"ordinary ferry gate refuses withheld content")
    check(FileAccess.get_sha256(save_path)==before,"save unchanged while withheld")
    check(DirAccess.copy_absolute(source,attempt)==OK,"copy actual far PCK")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact pack bytes")
    pack.request()
    pack._process(.2)
    check(pack.mounted and pack.state=="mounted","actual verified far pack mounted")
    check(game.sky_ferry(true),"ordinary ferry after mount")
    if world.arrival.locked():world.arrival.finish()
    check(world.region_stream.live.has("cloudgrove"),"real sky geometry")
    # Exterior sky actor still visible and selectable, not a global hide.
    game.dungeon._move(town.npc_position("sky-silkwind-lyra")+Vector3(0,0,.5))
    await process_frame
    _present(town,"sky-silkwind-lyra")
    for pair in [["driftglass","sky-eris"],["moonweave_reading","sky-tavian"]]:
        var room:String=pair[0]
        var id:String=pair[1]
        game.dungeon._move(Rooms.LIST[room].door+Vector3(0,0,.6))
        check(Rooms.action(game)==["enter",room],"actual sky door "+room)
        check(Rooms.interact(game),"actual sky interior entry "+room)
        check(Rooms.at(game.player.global_position)==room,"actual authored room "+room)
        game.dungeon._move(town.npc_position(id)+Vector3(0,0,.5))
        await process_frame
        _present(town,id)
        check(town.interact(),"normal talk "+id)
        check(game.hud.windows.npc==id,"dialogue opens correct resident "+id)
        game.hud.windows.close()
    # Even after mount, unrelated adjacent room must not resolve/show sky
    # sprite; no change to source world coordinates or existing NPC art.
    game.dungeon._move(Rooms.LIST.sunleaf_tailor.door+Vector3(0,0,.6))
    check(Rooms.interact(game),"return through actual Tailor door")
    await process_frame
    for id in ["sky-eris","sky-tavian"]:
        var actor:Sprite3D=town.sprites[id]
        check(not actor.visible and actor.texture==null and not town.names[id].visible,"no mounted adjacent sky actor "+id)
    world.queue_free()
    await process_frame
    print("SKY_ROOM_ACTORS ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
func _present(town:Node,id:String)->void:
    var actor:Sprite3D=town.sprites[id]
    var texture:Texture2D=actor.texture
    check(actor.visible and texture is AtlasTexture and texture.atlas!=null and texture.atlas.get_width()>0,"original visible loaded atlas "+id)
    check(town.nearby()==id,"actual resident selectable "+id)

