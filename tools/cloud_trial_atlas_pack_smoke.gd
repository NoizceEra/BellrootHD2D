extends SceneTree
## Exact exported boot and far-pack proof; isolated offline, synthetic
## gate-opening receipt is intentional and not campaign certification.
var checks := 0
var fails := 0
const ALIASES := {
    "forgotten_guardian_survey":"echoburl",
    "forgotten_guardian_warden":"starspool",
    "grand_guardian_wind":"cloudray",
    "grand_guardian_crown":"echoburl",
    "grand_guardian_star":"starspool",
    "eternal_guardian_echo":"cloudray",
    "eternal_guardian_root":"echoburl",
}
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("CLOUD_ATLAS_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()!=3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var root_path:=scratch.path_join("cloud-atlas-hero.json")
    var attempt:=scratch.path_join("cloud-atlas-far.pck")
    if FileAccess.file_exists(root_path) or FileAccess.file_exists(attempt):
        quit(2)
        return
    var source:=args[0]
    var f:=FileAccess.open(source,FileAccess.READ)
    if f==null:
        quit(2)
        return
    var size:=f.get_length()
    f.close()
    var enemy:GDScript=load("res://scripts/enemy.gd")
    for alias in ALIASES:
        check(not ResourceLoader.exists("res://art/enemies/"+alias+".png"), "alias absent from actual boot "+alias)
        check(ResourceLoader.exists("res://art/enemies/"+ALIASES[alias]+".png"),"ordinary sheet remains in boot "+ALIASES[alias])
        check(enemy.variant_for(ALIASES[alias],alias)==ALIASES[alias],"unavailable alias cannot masquerade as available "+alias)
    var before:=Time.get_ticks_msec()
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    print("CLOUD_ATLAS_BOOT_MS ",Time.get_ticks_msec()-before)
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=root_path
    game.new_game("bellstaff","CloudAtlasQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    game.flags.chests.append("cloudgrove_test_road_open")
    var cloud:GDScript=load("res://scripts/cloudgrove.gd")
    game.player.level=cloud.LEVEL
    game.player.refresh_stats()
    game.flags.coins=cloud.FEE+200
    var lotte:Vector3=game.town.npc_position("hopper")
    game.dungeon._move(lotte+Vector3(0,0,0.7))
    check(game.town.nearby()=="hopper","actual Sky Ferry departure")
    check(game.save_game(),"isolated checkpoint saved")
    var hash_before:=FileAccess.get_sha256(root_path)
    var departure:Vector3=game.player.global_position
    var coins:int=game.flags.coins
    check(not game.sky_ferry(true),"ferry refuses while later pack absent")
    check(game.player.global_position==departure and game.flags.coins==coins and FileAccess.get_sha256(root_path)==hash_before,"blocked route preserves hero, fee and save")
    check(not world.region_stream.live.has("cloudgrove"),"no Cloudgrove before mount")
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far bytes copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact far PCK content")
    var mount_started:=Time.get_ticks_msec()
    pack.request()
    pack._process(0.2)
    check(pack.mounted and pack.state=="mounted","actual later pack mounted")
    print("CLOUD_ATLAS_MOUNT_MS ",Time.get_ticks_msec()-mount_started)
    check(FileAccess.get_sha256(root_path)==hash_before,"mount did not alter checkpoint")
    check(game.sky_ferry(true),"actual ferry succeeds after mount")
    check(game.player.global_position.is_equal_approx(cloud.landing()) and game.flags.coins==coins-cloud.FEE,"arrival and fee preserved")
    check(world.region_stream.live.has("cloudgrove"),"actual Cloudgrove built")
    if world.arrival.locked():world.arrival.finish()
    for alias in ALIASES:
        var atlas_path:String="res://art/enemies/"+alias+".png"
        check(ResourceLoader.exists(atlas_path),"original alias delivered "+alias)
        check(enemy.variant_for(ALIASES[alias],alias)==alias,"original requested identity restored "+alias)
        var e:Node=game._spawn(ALIASES[alias],game.player.global_position+Vector3(0,0,-1),80,alias)
        check(e.visual_kind==alias,"real game spawn retains requested alias "+alias)
        var tex:Texture2D=enemy.sheet_of(alias)
        check(tex!=null and tex.get_width()>0 and tex.get_height()>0,"real original sheet loaded "+alias)
        e.wake_art()
        check(e.sprite.texture!=null and e.sprite.texture.atlas==tex,"original atlas rendered by enemy "+alias)
        game.enemies.erase(e)
        e.queue_free()
    world.queue_free()
    await process_frame
    print("CLOUD_ATLAS ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
