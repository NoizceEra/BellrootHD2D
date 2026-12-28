extends SceneTree
## Exact boot/far scenery parity through all three real detached gates.
## Synthetic story gate receipts only. No production hero or account.
const AMENITIES:={
    "cloudgrove":{
        "cloudfall_gardens":["cloudfall_cascade","cloudfall_garden","cloudfall_rill"],
        "hinterland_environment":["wagon_sky","district_sail_wheel","district_star_armillary","district_cloud_mooring","station_sail","station_chart","station_parcel"],
        "storybook_courts":["court_sky"],"storybook_retreats":["retreat_wind"],
        "hospitality":["meal_sky"],"hospitality_architecture":["garden_sky","canopy_sky"]},
    "willowmere_fen":{
        "hinterland_environment":["wagon_fen","station_reed","station_shell","station_tea"]},
    "willowmere":{
        "storybook_courts":["court_marsh"],"storybook_retreats":["retreat_pond"],
        "hospitality":["meal_marsh","market_marsh"],"hospitality_architecture":["garden_marsh"]},
    "lebellia":{
        "storybook_courts":["court_royal"],"storybook_retreats":["retreat_reading"],
        "hospitality":["market_royal","poetry_table"],"hospitality_architecture":["garden_royal","canopy_royal"]},
}
const ROOMS:={
    "perch":{"hospitality":["inn_sky"],"hospitality_architecture":["shelf_sky","panel_sky"],"hospitality_lodgings":["bed_sky","window_arched"]},
    "lebellia_hearth":{"hospitality":["inn_royal"],"hospitality_architecture":["shelf_royal","panel_royal","hearth_royal"],"hospitality_lodgings":["bed_royal"]},
}
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("LATE_AMENITY_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func paths(plan:Dictionary)->Array[String]:
    var result:Array[String]=[]
    for folder in plan:
        for id in plan[folder]:
            result.append("res://art/"+folder+"/"+id+".glb")
    return result
func live_art(group:Node3D,path:String)->bool:
    # An original PackedScene instance must exist in the actual region or
    # room tree, with its original mesh surfaces; not merely a resource
    # that could load. All selected props retain their authored holders.
    for raw in group.find_children("*","Node3D",true,false):
        var node:=raw as Node3D
        if node.scene_file_path!=path:continue
        for child in node.find_children("*","MeshInstance3D",true,false):
            if child.mesh!=null and child.mesh.get_surface_count()>0:
                return true
    return false
func audit(group:Node3D,plan:Dictionary,region:String)->void:
    for path in paths(plan):
        check(ResourceLoader.exists(path,"PackedScene"),"exact original scene delivered "+path)
        check(live_art(group,path),"live original mesh in "+region+" "+path)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("amenity-hero.json")
    var attempt:=scratch.path_join("amenity-far.pck")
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
    var all:Array[String]=[]
    for region in AMENITIES:all.append_array(paths(AMENITIES[region]))
    for id in ROOMS:all.append_array(paths(ROOMS[id]))
    check(all.size()==40,"40 explicit late art scenes")
    for path in all:check(not ResourceLoader.exists(path),"boot excludes "+path)
    for path in ["res://art/storybook_courts/court_woodland.glb","res://art/storybook_retreats/retreat_tea.glb","res://art/hospitality/inn_marsh.glb","res://art/hospitality_lodgings/bed_marsh.glb","res://art/hospitality_architecture/shelf_marsh.glb"]:
        check(ResourceLoader.exists(path,"PackedScene"),"starter/shared mainland original remains "+path)
    var boot_started:=Time.get_ticks_msec()
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var lite:GDScript=load("res://scripts/lite.gd")
    print("LATE_AMENITY_BOOT_MS ",Time.get_ticks_msec()-boot_started," lite=",lite.on())
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("bellstaff","AmenityQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    check(live_art(world,"res://art/storybook_courts/court_woodland.glb"),"actual starter court unchanged")
    check(live_art(world,"res://art/storybook_retreats/retreat_tea.glb"),"actual starter quiet corner unchanged")
    game.flags.chests.append("cloudgrove_test_road_open")
    game.flags.chests.append("lebellia_test_road_open")
    var city:GDScript=load("res://scripts/lebellia.gd")
    var cloud:GDScript=load("res://scripts/cloudgrove.gd")
    var willow:GDScript=load("res://scripts/willowmere.gd")
    var rooms:GDScript=load("res://scripts/interiors.gd")
    game.player.level=maxi(12,cloud.LEVEL)
    game.player.refresh_stats()
    game.flags.coins=500
    # Save each actual departure separately; every blocked action must
    # preserve exact checkpoint bytes, location, coins and unbuilt region.
    for id in ["cloudgrove","lebellia","willowmere"]:
        var departure:Vector3=city.GATE if id=="lebellia" else (willow.FERRY if id=="willowmere" else game.town.npc_position("hopper")+Vector3(0,0,.7))
        game.dungeon._move(departure)
        check(game.save_game(),"checkpoint at "+id)
        var hash:=FileAccess.get_sha256(save_path)
        var before:Vector3=game.player.global_position
        var coins:int=game.flags.coins
        if id=="cloudgrove":check(not game.sky_ferry(true),"real Sky Ferry blocked")
        elif id=="lebellia":
            check(city.interact(game),"actual Wayfarer Gate handled")
            check(not city.move(game,city.ARRIVAL,10),"paid capital travel blocked")
        else:game.interact()
        check(game.player.global_position==before and game.flags.coins==coins and FileAccess.get_sha256(save_path)==hash,"blocked "+id+" preserves hero/fee/save")
        check(not world.region_stream.live.has(id),"no "+id+" before mount")
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far pack copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact original far pack")
    var prior_hash:=FileAccess.get_sha256(save_path)
    var started:=Time.get_ticks_msec()
    pack.request()
    pack._process(.2)
    check(pack.mounted and pack.state=="mounted","actual far pack mounted")
    print("LATE_AMENITY_MOUNT_MS ",Time.get_ticks_msec()-started)
    check(FileAccess.get_sha256(save_path)==prior_hash,"mount does not mutate save")
    # Willowmere actual ferry entry and return.
    var before_coins:int=game.flags.coins
    game.interact()
    check(game.player.global_position.is_equal_approx(willow.landing()) and game.flags.coins==before_coins,"real Willowmere free ferry arrival")
    check(world.region_stream.live.has("willowmere"),"live Willowmere")
    if world.region_stream.live.has("willowmere"):audit(world.region_stream.live.willowmere.root,AMENITIES.willowmere,"willowmere")
    if world.arrival.locked():world.arrival.finish()
    # The fen's hinterland wagon and waystations live in its separate
    # streamed scene, reached through the real local skiff.
    var fen:GDScript=load("res://scripts/willowmere_fen.gd")
    game.dungeon._move(fen.GATE)
    check(willow.interact(game),"real Fen skiff")
    check(game.player.global_position.is_equal_approx(fen.landing()) and world.region_stream.live.has("willowmere_fen"),"real Fen arrival")
    if world.region_stream.live.has("willowmere_fen"):audit(world.region_stream.live.willowmere_fen.root,AMENITIES.willowmere_fen,"willowmere_fen")
    check(willow.interact(game),"real Fen return skiff")
    check(game.player.global_position.is_equal_approx(fen.GATE+Vector3(0,0,1.1)),"real Fen return position")
    game.dungeon._move(willow.landing())
    check(willow.interact(game),"real Willowmere return ferry")
    check(game.player.global_position.is_equal_approx(willow.return_spot()),"real Willowmere return")
    # Sky Ferry and actual Perch Inn.
    game.dungeon._move(game.town.npc_position("hopper")+Vector3(0,0,.7))
    before_coins=game.flags.coins
    check(game.sky_ferry(true),"real Sky Ferry arrival")
    check(game.player.global_position.is_equal_approx(cloud.landing()) and game.flags.coins==before_coins-cloud.FEE,"Sky Ferry location/fee exact")
    check(world.region_stream.live.has("cloudgrove"),"live Cloudgrove")
    if world.region_stream.live.has("cloudgrove"):audit(world.region_stream.live.cloudgrove.root,AMENITIES.cloudgrove,"cloudgrove")
    if world.arrival.locked():world.arrival.finish()
    game.dungeon._move(rooms.LIST.perch.door+Vector3(0,0,.6))
    check(rooms.action(game)==["enter","perch"],"real Perch Inn door")
    check(rooms.interact(game) and world.room_stream.live.has("perch"),"real Perch Inn built")
    if world.room_stream.live.has("perch"):audit(world.room_stream.live.perch,ROOMS.perch,"perch")
    game.dungeon._move(game.town.npc_position("gale")+Vector3(0,0,.7))
    check(game.sky_ferry(false),"real Sky Ferry return")
    # Wayfarer Gate and actual Hearthroot Inn.
    game.dungeon._move(city.GATE)
    before_coins=game.flags.coins
    check(city.interact(game),"actual Wayfarer Gate entry")
    check(game.player.global_position.is_equal_approx(city.ARRIVAL) and game.flags.coins==before_coins,"free capital entry location/fee exact")
    check(world.region_stream.live.has("lebellia"),"live capital")
    if world.region_stream.live.has("lebellia"):audit(world.region_stream.live.lebellia.root,AMENITIES.lebellia,"lebellia")
    if world.arrival.locked():world.arrival.finish()
    game.dungeon._move(rooms.LIST.lebellia_hearth.door+Vector3(0,0,.6))
    check(rooms.action(game)==["enter","lebellia_hearth"],"real Hearthroot Inn door")
    check(rooms.interact(game) and world.room_stream.live.has("lebellia_hearth"),"real Hearthroot Inn built")
    if world.room_stream.live.has("lebellia_hearth"):audit(world.room_stream.live.lebellia_hearth,ROOMS.lebellia_hearth,"lebellia_hearth")
    world.queue_free()
    await process_frame
    print("LATE_AMENITY ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
