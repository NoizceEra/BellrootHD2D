extends SceneTree
## Actual boot-only Web PCK regression for globally refreshed SideTales
## figure IDs. Baseline is deliberately missing the two authored textures;
## repaired candidate must show them before mount and after real travel.
## Synthetic unlock keys, isolated offline QA only.
const EXPECTED:={
    "ferry_cushion":["Pebble's aunt","turtle_hesh_festival","willowmere_tide_crossing"],
    "ribbon_name":["Lamplighter owl","owl_wayfinder_rain","cloudgrove_ring_of_ears_seal"],
}
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("SIDE_TALE_WEB_ART_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func inspect_figures(game:Node,negative:bool)->void:
    var root_node:Node=game.world.get_node_or_null("SideTales")
    check(is_instance_valid(root_node),"actual SideTales scene built")
    if not is_instance_valid(root_node):return
    for key in EXPECTED:
        var spec:Array=EXPECTED[key]
        var who:String=spec[0]
        var path:String="res://art/heroes/"+spec[1]+".png"
        var sprite:=root_node.get_node_or_null("Figure_"+who.validate_node_name()) as Sprite3D
        check(sprite!=null,"live named figure "+who)
        if sprite==null:continue
        var tx:=sprite.texture as AtlasTexture
        var original:bool=tx!=null and tx.atlas!=null and tx.atlas.resource_path==path
        check(not original if negative else original,("baseline missing " if negative else "actual original atlas ")+who)
        if not negative:
            check(tx.region==Rect2(0,0,80,80) and is_equal_approx(sprite.pixel_size,.025) and sprite.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"original figure scale, frame and filtering "+who)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var negative:bool="--negative" in args
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("side-tale-web-hero.json")
    var attempt:=scratch.path_join("side-tale-web-far.pck")
    if FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):
        quit(2)
        return
    var source:=args[0]
    var f:=FileAccess.open(source,FileAccess.READ)
    if f==null:
        quit(2)
        return
    var size:=f.get_length()
    f.close()
    for k in EXPECTED:
        var path:String="res://art/heroes/"+EXPECTED[k][1]+".png"
        check(ResourceLoader.exists(path,"Texture2D")!=negative,("baseline absent " if negative else "boot authored texture present ")+path)
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("bellstaff","SideTaleWebQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    var tales:GDScript=load("res://scripts/side_tales.gd")
    var quests:Dictionary={}
    for q in tales.QUESTS:
        if q.id in EXPECTED:quests[q.id]=q
    check(quests.size()==2,"both actual side tales exist")
    for id in EXPECTED:
        check(not tales.unlocked(game.flags,quests[id]),"starter does not unlock "+id)
        check(EXPECTED[id][2] in quests[id].needs,"actual authored unlock key "+id)
        check(quests[id].figures[EXPECTED[id][0]]==EXPECTED[id][1],"actual authored sprite ID "+id)
        game.flags.chests.append(EXPECTED[id][2])
        check(tales.unlocked(game.flags,quests[id]),"synthetic fixture unlocks "+id)
    tales.refresh(game)
    check(not pack.mounted and not world.region_stream.live.has("willowmere") and not world.region_stream.live.has("cloudgrove"),"both remote figures refreshed globally with pack absent")
    inspect_figures(game,negative)
    if negative:
        world.queue_free()
        await process_frame
        print("SIDE_TALE_WEB_NEGATIVE ",checks," checks; ",fails," failures (expected original atlases missing)")
        quit(0 if fails==0 else 1)
        return
    var hero:GDScript=load("res://scripts/hero.gd")
    for id in EXPECTED:
        var sheet:String=EXPECTED[id][1]
        var frame:=hero.sheet_frame(sheet,0,0) as AtlasTexture
        check(frame!=null and frame.atlas!=null and frame.atlas.resource_path=="res://art/heroes/"+sheet+".png","exact original boot sheet frame "+sheet)
        check(frame!=null and frame.atlas!=null and frame.atlas.get_width()>0 and frame.atlas.get_height()>0,"original image dimensions "+sheet)
    var cloud:GDScript=load("res://scripts/cloudgrove.gd")
    var willow:GDScript=load("res://scripts/willowmere.gd")
    game.flags.chests.append("cloudgrove_test_road_open")
    game.player.level=maxi(12,cloud.LEVEL)
    game.player.refresh_stats()
    game.flags.coins=500
    for id in ["cloudgrove","willowmere"]:
        var p:Vector3=willow.FERRY if id=="willowmere" else game.town.npc_position("hopper")+Vector3(0,0,.7)
        game.dungeon._move(p)
        check(game.save_game(),"checkpoint "+id)
        var hash:=FileAccess.get_sha256(save_path)
        var before:Vector3=game.player.global_position
        var coins:int=game.flags.coins
        if id=="cloudgrove":check(not game.sky_ferry(true),"Sky Ferry refuse with far withheld")
        else:game.interact()
        check(game.player.global_position==before and game.flags.coins==coins and FileAccess.get_sha256(save_path)==hash,"blocked "+id+" preserves hero/save/fee")
        check(not world.region_stream.live.has(id),"actual "+id+" still absent")
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far pack copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact original far pack")
    var hash_before:=FileAccess.get_sha256(save_path)
    pack.request()
    pack._process(.2)
    check(pack.mounted and pack.state=="mounted","far pack actually mounted")
    check(FileAccess.get_sha256(save_path)==hash_before,"mount leaves checkpoint unchanged")
    # Actual ferry and optional story interactions. Only synthetic unlock,
    # not earned achievement or campaign proof.
    game.interact()
    check(game.player.global_position.is_equal_approx(willow.landing()) and world.region_stream.live.has("willowmere"),"actual Willowmere ferry")
    if world.arrival.locked():world.arrival.finish()
    inspect_figures(game,false)
    game.dungeon._move(quests.ferry_cushion.steps[0][0])
    check(tales.prompt(game).contains("Side quest:"),"actual ferry tale prompt")
    check(tales.interact(game) and tales.stage(game.flags,quests.ferry_cushion)==1,"actual ferry tale receipt")
    inspect_figures(game,false)
    game.hud.close_menus()
    game.dungeon._move(willow.landing())
    check(willow.interact(game) and game.player.global_position.is_equal_approx(willow.return_spot()),"actual Willow return")
    game.dungeon._move(game.town.npc_position("hopper")+Vector3(0,0,.7))
    var coins:int=game.flags.coins
    check(game.sky_ferry(true) and game.player.global_position.is_equal_approx(cloud.landing()) and game.flags.coins==coins-cloud.FEE,"actual Sky Ferry exact fare")
    if world.arrival.locked():world.arrival.finish()
    inspect_figures(game,false)
    game.dungeon._move(quests.ribbon_name.steps[0][0])
    check(tales.prompt(game).contains("Side quest:"),"actual ribbon tale prompt")
    check(tales.interact(game) and tales.stage(game.flags,quests.ribbon_name)==1,"actual ribbon tale receipt")
    inspect_figures(game,false)
    world.queue_free()
    await process_frame
    print("SIDE_TALE_WEB ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
