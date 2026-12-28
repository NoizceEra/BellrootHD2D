extends SceneTree
## Exact exported Web boot and far pack, native engine fixture.
## Actual Wayfarer Gate and capital roster in Standard and Lite; synthetic
## story gate receipt only, not earned campaign certification.
var checks:=0
var fails:=0
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("CAPITAL_CIVIC_PACK_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var save_path:=scratch.path_join("capital-civic-hero.json")
    var attempt:=scratch.path_join("capital-civic-far.pck")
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
    var baked:Array[String]=[]
    var legacy:Array[String]=[]
    for species in ["frog","owl","rat","turtle"]:
        for suit in ["aegis","marshal","watch"]:
            baked.append("roam_armor_"+species+"_"+suit)
        baked.append("roam_lebellia_guard_"+species)
        if species!="rat":legacy.append("lebellia_guard_"+species)
    for id in ["nella","clove","skip"]:
        baked.append("roam_npc_lebellia_"+id)
        legacy.append("npc_lebellia_"+id)
    check(baked.size()+legacy.size()==25,"25 explicit sources")
    for id in baked:
        check(not ResourceLoader.exists("res://art/capital_pixel/"+id+".png"),"boot excludes "+id)
    for id in legacy:
        check(not ResourceLoader.exists("res://art/heroes/"+id+".png"),"boot excludes legacy "+id)
    var models:GDScript=load("res://scripts/capital_species_3d.gd")
    var lite:GDScript=load("res://scripts/lite.gd")
    var hero:GDScript=load("res://scripts/hero.gd")
    for id in ["roam_farmer","roam_merchant","roam_brewer","roam_gatherer","roam_var_frog_jade","roam_var_owl_snow","roam_var_rat_silver","roam_var_turtle_jade"]:
        check(ResourceLoader.exists("res://art/capital_pixel/"+id+".png"),"common starter/Lite sheet stays boot "+id)
        var tex:AtlasTexture=models.frame(id,0,0)
        check(tex!=null and tex.atlas!=null,"common starter/Lite atlas loads "+id)
    var boot_start:=Time.get_ticks_msec()
    var world:Node=load("res://main.tscn").instantiate()
    root.add_child(world)
    await process_frame
    print("CAPITAL_CIVIC_BOOT_MS ",Time.get_ticks_msec()-boot_start," lite=",lite.on())
    var game:Node=world.game
    var pack:Node=world.later_pack
    pack.mount_path=attempt
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    game.save_path=save_path
    game.new_game("hammer","CapitalCivicQA")
    if world.arrival.locked():world.arrival.finish()
    game.hud.close_menus()
    game.flags.chests.append("lebellia_test_road_open")
    game.player.level=12
    game.player.refresh_stats()
    game.flags.coins=500
    var city:GDScript=load("res://scripts/lebellia.gd")
    game.dungeon._move(city.GATE)
    check(city.nearby(game.player.global_position)=="entry","actual Wayfarer Gate location")
    check(game.save_game(),"isolated checkpoint saved")
    var hash_before:=FileAccess.get_sha256(save_path)
    var departure:Vector3=game.player.global_position
    var coins:int=game.flags.coins
    check(city.interact(game),"actual gate interaction handled before mount")
    check(not city.move(game,city.ARRIVAL,10),"paid travel also refuses before mount")
    check(game.player.global_position==departure and game.flags.coins==coins and FileAccess.get_sha256(save_path)==hash_before,"blocked route preserves hero, fee and save")
    check(not world.region_stream.live.has("lebellia"),"no capital before mount")
    check(DirAccess.copy_absolute(source,attempt)==OK,"actual far bytes copied")
    check(FileAccess.get_sha256(source)==FileAccess.get_sha256(attempt),"exact far PCK content")
    var mount_start:=Time.get_ticks_msec()
    pack.request()
    pack._process(0.2)
    check(pack.mounted and pack.state=="mounted","actual far pack mounted")
    print("CAPITAL_CIVIC_MOUNT_MS ",Time.get_ticks_msec()-mount_start)
    check(FileAccess.get_sha256(save_path)==hash_before,"mount leaves checkpoint unchanged")
    check(city.interact(game),"actual Wayfarer Gate enters capital")
    check(game.player.global_position.is_equal_approx(city.ARRIVAL) and game.flags.coins==coins,"arrival and free gate cost preserved")
    check(world.region_stream.live.has("lebellia"),"actual capital built")
    if world.arrival.locked():world.arrival.finish()
    if not world.region_stream.live.has("lebellia"):
        world.queue_free()
        await process_frame
        quit(1)
        return
    var capital:Node3D=world.region_stream.live.lebellia.root
    var armours:Dictionary={}
    var seen:Dictionary={}
    var roster:=0
    for raw in capital.find_children("*","Sprite3D",true,false):
        var actor:=raw as Sprite3D
        var model_id:String=str(actor.get_meta("capital_model_id",""))
        check(not model_id.is_empty() and not actor.has_node("Citizen3D") and actor.modulate.a==1.0,"visible converted resident "+str(actor.name))
        if model_id.is_empty():continue
        roster+=1
        var source_id:String=models.atlas_id(model_id,lite.on())
        var frame:=actor.texture as AtlasTexture
        check(frame!=null and frame.atlas!=null and frame.atlas.resource_path=="res://art/capital_pixel/"+source_id+".png","original live atlas "+model_id)
        check(frame!=null and frame.region.size==Vector2(80,80) and actor.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"original pixel scale "+model_id)
        if model_id.begins_with("roam_armor_"):armours[model_id]=int(armours.get(model_id,0))+1
        if model_id.begins_with("roam_var_"):seen[model_id]=int(seen.get(model_id,0))+1
        for direction in 8:
            models.pose(actor,float(direction)*PI/4.0,.15,true)
            frame=actor.texture as AtlasTexture
            check(frame!=null and frame.region.position.y==direction*80 and frame.region.position.x>=320,"eight-way moving animation "+model_id)
            models.pose(actor,float(direction)*PI/4.0,.15,true,true)
            frame=actor.texture as AtlasTexture
            check(frame!=null and frame.region.position==Vector2(0,direction*80),"reduced motion animation "+model_id)
        models.select_frame(actor,0,0)
    check(roster==(91 if lite.on() else 111),"full original resident roster "+str(roster))
    check(armours.size()==(6 if lite.on() else 12),"original uniform coverage "+str(armours.size()))
    for id in armours:check(armours[id]==1,"unique uniform "+id)
    check(seen.size()==24,"all original civilian variants retained")
    for id in baked:
        var path:String="res://art/capital_pixel/"+id+".png"
        check(ResourceLoader.exists(path),"exact baked atlas mounted "+id)
        var frame:AtlasTexture=models.frame(id,0,0)
        check(frame!=null and frame.atlas!=null and frame.atlas.resource_path==path,"exact baked atlas decodes "+id)
    for id in legacy:
        var path:String="res://art/heroes/"+id+".png"
        check(ResourceLoader.exists(path),"exact original legacy sheet mounted "+id)
        var frame:Texture2D=hero.sheet_frame(id,0,0)
        check(frame is AtlasTexture and frame.atlas!=null and frame.atlas.resource_path==path,"original legacy sprite initializes "+id)
    check(city.move(game,city.RETURN),"return to starter succeeds")
    check(game.player.global_position.is_equal_approx(city.RETURN) and game.flags.coins==coins,"original return coordinates and coins")
    world.queue_free()
    await process_frame
    print("CAPITAL_CIVIC_PACK ",checks," checks; ",fails," failures")
    quit(0 if fails==0 else 1)
