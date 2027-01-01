extends SceneTree
## Exact packed asset receipt. Real isolated starter load, blocked durable
## earned finale Continue while the pack is withheld, actual verified mount
## and normal Continue. Exercise original region builders with already earned
## eligibility; two post-campaign builders are explicitly asset-only probes.
## No synthetic quest flags, level grants or user saves.
const HERO_ROOT := "res://art/heroes/"
const EARNED_SHA := "cd285bdcaf72061da35d85e31874e0fe42fe1d019a4d9cc35461be7f23b3963b"
const IDS := ["fox_rowan_woodland_flowers_sword", "fox_rowan_festival_circlet_crook", "fox_rowan_courier_cap_wand", "fox_rowan_base", "salamander_marl_shell_mushroom_flute", "salamander_marl_leaf_lily_lantern", "beetle_brindle", "mouse_tuck", "turtle_orra_rain", "woodland_squirrel", "woodland_falcon", "woodland_raven"]
var checks := 0
var fails := 0
func _initialize() -> void: call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks += 1
    if not ok:
        fails += 1
        print("REGIONAL_ACTOR_FAIL ",label)
    else:
        print("REGIONAL_ACTOR_PASS ",label)
func _run()->void:
    var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    var source := OS.get_environment("BELLROOT_W35_FAR")
    var earned := OS.get_environment("BELLROOT_W35_EARNED")
    var baseline := OS.get_environment("BELLROOT_W35_BASELINE") == "1"
    if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty() or not "--qa-world-tree-saga" in OS.get_cmdline_user_args():
        quit(2)
        return
    var save_path := scratch.path_join("underroot-wave03.json")
    var attempt := scratch.path_join("late-actors-far.pck")
    if FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt) or FileAccess.get_sha256(earned)!=EARNED_SHA:
        quit(2)
        return
    var f := FileAccess.open(source,FileAccess.READ)
    if f==null: quit(2); return
    var size := f.get_length()
    f.close()
    for id in IDS:
        check(ResourceLoader.exists(_path(id),"Texture2D")==baseline,"initial packed membership "+id)
    var world:Node = load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game:Node = world.game
    var pack:Node = world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d" % size]))
    game.save_path=save_path
    game.new_game("bellstaff","ActorPackQA")
    if world.arrival.locked(): world.arrival.finish()
    game.hud.close_menus()
    check(not pack.mounted,"pack withheld during fresh starter")
    check(game.player.class_id=="bellstaff","actual new journey starter class")
    check(game.player.level==1,"actual new journey starts level one")
    check(game.shared_presence.endpoint.is_empty() and not game.shared_presence.connected,"no external multiplayer")
    for id in IDS:
        check(not ResourceLoader.has_cached(_path(id)),"no eager detached actor load "+id)
    check(DirAccess.copy_absolute(earned,save_path)==OK,"copied exact earned checkpoint into isolated save slot")
    check(FileAccess.get_sha256(save_path)==EARNED_SHA,"input checkpoint exact")
    check(not game.load_game(),"normal Continue denies withheld content")
    check(game.player.class_id=="bellstaff" and FileAccess.get_sha256(save_path)==EARNED_SHA,"denied Continue leaves hero and earned save intact")
    check(DirAccess.copy_absolute(source,attempt)==OK,"copy actual far pack")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"actual far pack byte SHA")
    pack.request()
    pack._process(.2)
    check(pack.mounted and pack.state=="mounted","actual verified far pack mount")
    for id in IDS:
        check(ResourceLoader.exists(_path(id),"Texture2D"),"original mounted atlas "+id)
    check(game.load_game(),"normal earned Continue after mount")
    await process_frame
    check(game.player.class_id=="bow" and game.player.level==38 and game.flags.coins==10887,"earned class level coins retained")
    check(game.flags.companion=="drizzlet","earned companion retained")
    var rs:RefCounted=world.region_stream
    check(rs.live.has("great_plains_windgrass"),"actual earned Windgrass resume builds region")
    _region(rs,"great_plains_windgrass",["fox_rowan_woodland_flowers_sword","fox_rowan_festival_circlet_crook"])
    check(game.plains_allowed(),"earned frontier gate")
    rs.ensure("great_plains_frontier")
    _region(rs,"great_plains_frontier",["fox_rowan_base","fox_rowan_courier_cap_wand","fox_rowan_woodland_flowers_sword"])
    check(game.underroot_region_allowed("underroot_refuge"),"earned refuge gate")
    rs.ensure("underroot_refuge")
    check(rs.live.has("underroot_refuge"),"actual refuge builder")
    if rs.live.has("underroot_refuge"):
        var group:Node=rs.live.underroot_refuge.root
        _refuge(group,"gardener","salamander_marl_shell_mushroom_flute")
        _refuge(group,"weaver","salamander_marl_leaf_lily_lantern")
    rs.ensure("willowmere")
    _region(rs,"willowmere",["turtle_orra_rain"])
    rs.ensure("willowmere_fen")
    _region(rs,"willowmere_fen",["mouse_tuck","beetle_brindle"])
    # The next two are direct mounted asset builders, not a certificate of
    # player progression beyond the already earned campaign finale.
    var exterior:GDScript = load("res://scripts/underroot/exterior_region.gd")
    for row in [["briarwood_commons",["woodland_squirrel","fox_rowan_courier_cap_wand"]],["highwind_ridge",["woodland_raven","woodland_falcon"]]]:
        var n:Node3D=exterior.build(row[0],false)
        check(is_instance_valid(n),"actual mounted exterior builder "+row[0])
        if is_instance_valid(n):
            root.add_child(n)
            _atlas_nodes(n,row[1],row[0])
            n.queue_free()
            await process_frame
    check(FileAccess.get_sha256(save_path)==EARNED_SHA,"mounted asset checks never mutate exact earned save")
    world.queue_free()
    await process_frame
    print("REGIONAL_ACTOR_PACK ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
func _path(id:String)->String: return HERO_ROOT+id+".png"
func _region(stream:RefCounted,id:String,expected:Array)->void:
    check(stream.live.has(id),"actual region builder "+id)
    if stream.live.has(id):_atlas_nodes(stream.live[id].root,expected,id)
func _atlas_nodes(group:Node,expected:Array,label:String)->void:
    var seen:Dictionary={}
    for sprite in group.find_children("*","Sprite3D",true,false):
        var tex:Texture2D=sprite.texture
        if tex is AtlasTexture and tex.atlas!=null:
            var path:String=tex.atlas.resource_path
            if path.begins_with(HERO_ROOT):
                var id:String=path.get_file().get_basename()
                if id in expected:
                    seen[id]=true
                    check(tex.atlas.get_width()>0 and tex.atlas.get_height()>0 and tex.region.size==Vector2(80,80),"authored atlas drawn "+label+" "+id)
    for id in expected:check(seen.has(id),"actual resident visible texture "+label+" "+id)
func _refuge(group:Node,resident:String,id:String)->void:
    var actor:=group.find_child("Resident_"+resident,true,false)
    var sprite:Sprite3D=actor.get_node_or_null("RegionalGarment") if actor else null
    check(is_instance_valid(sprite) and sprite.texture!=null,"actual refuge resident "+resident)
    if not is_instance_valid(sprite) or sprite.texture==null:return
    var raw:Texture2D=load(_path(id))
    var image:=raw.get_image() if raw!=null else null
    if image!=null and image.is_compressed():image.decompress()
    var drawn:=sprite.texture.get_image()
    check(image!=null and image.get_size()==Vector2i(1200,640) and drawn!=null and drawn.get_size()==Vector2i(80,80),"original refuge frame dimensions "+resident)
    if image!=null and drawn!=null and image.get_size()==Vector2i(1200,640):
        var expected:=image.get_region(Rect2i(0,0,80,80))
        expected.convert(Image.FORMAT_RGBA8)
        drawn.convert(Image.FORMAT_RGBA8)
        check(expected.get_data()==drawn.get_data(),"original refuge pixel-exact frame "+resident)
