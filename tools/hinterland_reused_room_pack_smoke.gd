extends SceneTree
## Actual starter room + gated later pack mount, then exact authored geometry
## and collider checks for original and shared thin-room placements. Synthetic
## ferry eligibility only; never a claimed earned playthrough.
const KITS := {
    "hinterland_interiors":"hinterland_interior_props",
    "hinterland_interiors_b2":"hinterland_b2_interior_props",
    "hinterland_interiors_b3":"hinterland_b3_interior_props",
}
const LATE := [
    "shellsong_tablet_shelf","shellsong_listening_shells","tideglass_host_tea_shelf","tideglass_guestbook_stand",
    "nimbus_upside_down_map_board","nimbus_coppercoil_pack",
    "moonreed_highwater_mark_post","moonreed_woven_mat_rack","shellsong_undated_drawing_easel","shellsong_thimblecrab_shell_perch","tideglass_guest_hammock_frame"
]
const MAINLAND := ["bramble_cabin","clover_pavilion","oldroot_shrine","sunleaf_tailor","lodge_amber","lodge_star","lodge_root"]
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("HINTERLAND_REUSE_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("hinterland-hero.json")
    var attempt:=scratch.path_join("hinterland-far.pck")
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
    var rooms:GDScript=load("res://scripts/interiors.gd")
    var expect_resident := "--expect-resident" in args
    var all_plans:Dictionary={}
    var found:Dictionary={}
    for kit in KITS:
        var builder:GDScript=load("res://scripts/"+KITS[kit]+".gd")
        for room in builder.PLAN:
            check(rooms.LIST.has(room),"actual plan room "+room)
            if not all_plans.has(room):all_plans[room]=[]
            for row in builder.PLAN[room]:
                var asset:String="res://art/models/"+kit+"/"+row[0]+".glb"
                found[row[0]]=true
                check(ResourceLoader.exists(asset,"PackedScene")== (row[0] not in LATE or expect_resident),"initial membership "+row[0])
                all_plans[room].append([asset,row])
    check(found.size()==36,"36 original models across three source kits")
    var thin:GDScript=load("res://scripts/thin_room_interior_props.gd")
    for plan in [thin.PLAN,thin.PLAN2,thin.PLAN3]:
        for room in plan:
            for row in plan[room]:
                if not KITS.has(row[0]):continue
                var asset:String="res://art/models/"+row[0]+"/"+row[1]+".glb"
                if not all_plans.has(room):all_plans[room]=[]
                all_plans[room].append([asset,[row[1],row[2],row[3],row[4],row[5],0.0,row[6]]])
                if row[1] in LATE:check(room not in MAINLAND,"no moved asset in mainland "+room)
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("bellstaff","HinterlandQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    # Genuine pre-mount ordinary starter room via normal action.
    game.dungeon._move(rooms.LIST.sunleaf_tailor.door+Vector3(0,0,0.6))
    check(rooms.action(game)==["enter","sunleaf_tailor"],"actual mainland Tailor gate")
    check(rooms.interact(game),"ordinary starter interior entrance")
    _check_room(world,rooms,"sunleaf_tailor",all_plans.sunleaf_tailor)
    for room in MAINLAND:
        if room=="sunleaf_tailor":continue
        world.room_stream.ensure(room)
        _check_room(world,rooms,room,all_plans[room])
        world.room_stream.trim_for_travel()
        await process_frame
    game.flags.chests.append("cloudgrove_test_road_open")
    var cloud:GDScript=load("res://scripts/cloudgrove.gd")
    game.player.level=cloud.LEVEL
    game.player.refresh_stats()
    game.flags.coins=cloud.FEE+200
    game.dungeon._move(game.town.npc_position("hopper")+Vector3(0,0,0.7))
    check(game.town.nearby()=="hopper","actual Sky Ferry departure")
    check(game.save_game(),"isolated checkpoint saved")
    var hash_before:=FileAccess.get_sha256(save_path)
    var departure:Vector3=game.player.global_position
    var coins:int=game.flags.coins
    check(not game.sky_ferry(true),"ferry refuses absent pack")
    check(game.player.global_position==departure and game.flags.coins==coins and FileAccess.get_sha256(save_path)==hash_before,"blocked route preserves hero, fee and save")
    check(not world.region_stream.live.has("cloudgrove"),"no Cloudgrove before mount")
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far bytes copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact far PCK content")
    pack.request()
    pack._process(0.2)
    check(pack.mounted and pack.state=="mounted","actual far pack mounted")
    check(FileAccess.get_sha256(save_path)==hash_before,"mount does not alter checkpoint")
    check(game.sky_ferry(true),"actual ferry succeeds after mount")
    check(game.player.global_position.is_equal_approx(cloud.landing()) and game.flags.coins==coins-cloud.FEE,"arrival and fee preserved")
    check(world.region_stream.live.has("cloudgrove"),"actual Cloudgrove built")
    if world.arrival.locked():world.arrival.finish()
    var fen:GDScript=load("res://scripts/willowmere_fen.gd")
    var city:GDScript=load("res://scripts/lebellia.gd")
    for room in all_plans:
        if room in MAINLAND:continue
        # Assert physical ownership of every selected placement; unrelated
        # kept props in other areas may also be inspected without a gate claim.
        var has_late:=false
        for asset_row in all_plans[room]:
            if asset_row[1][0] in LATE:has_late=true
        if has_late:
            var door:Vector3=rooms.LIST[room].door
            check(cloud.holds(door) or fen.holds(door) or city.holds(door),"detached door ownership "+room)
        world.room_stream.ensure(room)
        _check_room(world,rooms,room,all_plans[room])
        world.room_stream.trim_for_travel()
        await process_frame
    world.queue_free()
    await process_frame
    print("HINTERLAND_REUSE ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)

func _check_room(world:Node, rooms:GDScript, room:String, plan:Array)->void:
    check(world.room_stream.live.has(room),"real room stream "+room)
    if not world.room_stream.live.has(room):return
    var group:Node3D=world.room_stream.live[room]
    var center:Vector3=rooms.centre(room)
    var kinds:Array=[]
    for child in group.get_children():
        if child.has_meta("room_props_joined"):
            check(child is MeshInstance3D and child.mesh!=null and child.mesh.get_surface_count()>0,"original joined geometry "+room)
            kinds.append_array(child.get_meta("room_props_joined"))
        else:
            for key in child.get_meta_list():
                if str(key).ends_with("_kind"):
                    kinds.append(child.get_meta(key))
    var expected:Dictionary={}
    for asset_row in plan:
        var row:Array=asset_row[1]
        expected[row[0]]=int(expected.get(row[0],0))+1
        check(ResourceLoader.exists(asset_row[0],"PackedScene"),"original GLB present "+row[0])
        if row[6]==Vector3.ZERO:continue
        var at:Vector3=center+Vector3(row[1],.5,row[2])
        var matched:=false
        for body in group.find_children("*","StaticBody3D",true,false):
            if not body.global_position.is_equal_approx(at):continue
            for shape in body.find_children("*","CollisionShape3D",true,false):
                if shape.shape is BoxShape3D and shape.shape.size.is_equal_approx(row[6]):
                    matched=true
                    break
        check(matched,"exact authored collider "+room+" "+row[0])
    for kind in expected:
        check(kinds.count(kind)==expected[kind],"original prop rendered expected multiplicity "+room+" "+kind)
