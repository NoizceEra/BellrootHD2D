extends SceneTree
## Exact split export smoke: nine exclusively Cloudgrove kits, actual
## Sky Ferry, actual room builders and unchanged authored collision.
## Synthetic gate-opening receipt, not earned campaign certification.
const KITS := {
    "aerie_windwright_interiors_b22":"aerie_windwright_b22_interior_props",
    "celestial_gardens_interiors_b23":"celestial_gardens_b23_interior_props",
    "convocation_proving_interiors_b24":"convocation_proving_b24_interior_props",
    "grandmaster_aerie_interiors_b26":"grandmaster_aerie_b26_interior_props",
    "lapis_sage_interiors_b21":"lapis_sage_b21_interior_props",
    "library_palace_interiors_b25":"library_palace_b25_interior_props",
    "perch_zephyr_interiors_b20":"perch_zephyr_b20_interior_props",
    "silverwind_kitefen_interiors_b15":"silverwind_kitefen_b15_interior_props",
    "driftglass_moonweave_interiors_b12":"driftglass_moonweave_b12_interior_props",
}
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("CLOUD_ROOM_KIT_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()!=3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("cloud-room-hero.json")
    var attempt:=scratch.path_join("cloud-room-far.pck")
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
    var all_plans:Dictionary={}
    var rooms:GDScript=load("res://scripts/interiors.gd")
    for kit in KITS:
        var builder:GDScript=load("res://scripts/"+KITS[kit]+".gd")
        check(builder.PLAN.size()==2,"two planned rooms "+kit)
        for room in builder.PLAN:
            check(rooms.LIST.has(room) and not all_plans.has(room),"unique actual room "+room)
            check(builder.PLAN[room].size()==6,"six planned props "+room)
            all_plans[room]=[kit,builder.PLAN[room]]
            for row in builder.PLAN[room]:
                check(not ResourceLoader.exists("res://art/models/"+kit+"/"+row[0]+".glb"),"boot excludes "+row[0])
    check(all_plans.size()==18,"18 audited Cloudgrove rooms")
    var before:=Time.get_ticks_msec()
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    print("CLOUD_ROOM_BOOT_MS ",Time.get_ticks_msec()-before)
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("bellstaff","CloudRoomQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    # Verify a real starter interior remains available while withheld.
    game.dungeon._move(rooms.LIST.inn.door+Vector3(0,0,0.6))
    check(rooms.action(game)==["enter","inn"],"actual starter inn door")
    check(rooms.interact(game),"actual starter interior entrance")
    check(world.room_stream.live.has("inn"),"starter room built with pack withheld")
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
    for room in all_plans:
        check(not world.room_stream.live.has(room),"late room not built early "+room)
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far bytes copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact far PCK content")
    var mount_started:=Time.get_ticks_msec()
    pack.request()
    pack._process(0.2)
    check(pack.mounted and pack.state=="mounted","actual later pack mounted")
    print("CLOUD_ROOM_MOUNT_MS ",Time.get_ticks_msec()-mount_started)
    check(FileAccess.get_sha256(save_path)==hash_before,"mount does not alter checkpoint")
    check(game.sky_ferry(true),"actual ferry succeeds after mount")
    check(game.player.global_position.is_equal_approx(cloud.landing()) and game.flags.coins==coins-cloud.FEE,"arrival and fee preserved")
    check(world.region_stream.live.has("cloudgrove"),"actual Cloudgrove built")
    if world.arrival.locked():world.arrival.finish()
    # Enter a normal Cloudgrove room through the real action. Others are
    # built through the real stream manager without bypassing trial
    # progression or awarding anything; only geometry is inspected.
    game.dungeon._move(rooms.LIST.perch.door+Vector3(0,0,0.6))
    check(rooms.action(game)==["enter","perch"],"actual Perch Inn door")
    check(rooms.interact(game),"actual Perch Inn entrance")
    check(world.room_stream.live.has("perch"),"real room stream from actual door")
    for room in all_plans:
        var plan:Array=all_plans[room][1]
        var kit:String=all_plans[room][0]
        world.room_stream.ensure(room)
        check(world.room_stream.live.has(room),"real room stream "+room)
        if not world.room_stream.live.has(room):continue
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
        for row in plan:
            var asset:String="res://art/models/"+kit+"/"+row[0]+".glb"
            check(ResourceLoader.exists(asset,"PackedScene"),"original GLB present "+row[0])
            check(kinds.count(row[0])==1,"original prop rendered exactly once "+row[0])
            if row[6]==Vector3.ZERO:continue
            var expected:Vector3=center+Vector3(row[1],.5,row[2])
            var matched:=false
            for body in group.find_children("*","StaticBody3D",true,false):
                if not body.global_position.is_equal_approx(expected):continue
                for shape in body.find_children("*","CollisionShape3D",true,false):
                    if shape.shape is BoxShape3D and shape.shape.size.is_equal_approx(row[6]):
                        matched=true
                        break
            check(matched,"exact authored collider size and placement "+row[0])
        # Prevent accumulating 18 rooms at once in this geometry fixture.
        world.room_stream.trim_for_travel()
        await process_frame
    world.queue_free()
    await process_frame
    print("CLOUD_ROOM_KIT ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
