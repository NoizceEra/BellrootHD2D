extends SceneTree

const MAIN=preload("res://main.tscn")
const ROUTES=preload("res://scripts/underroot/routes.gd")
const LEBELLIA=preload("res://scripts/lebellia.gd")
const PATTERNS=preload("res://scripts/underroot/attack_patterns.gd")
const REGION:="underroot_lumenwater"
const ID:="dripglass_choir"
var game:Node
var failures:=0
var count:=0

func _initialize()->void:call_deferred("_run")

func verify(label:String,ok:bool)->void:
	count+=1
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1

func frames(n:int=2)->void:
	for i in n:await physics_frame

func choir()->Array:
	return game.enemies.filter(func(e):return is_instance_valid(e) and e.get_meta("deep_foe","")==ID)

func route(to:String)->void:
	var from:=ROUTES.at(game.player.global_position)
	if from!="":game.dungeon._move(ROUTES.arrival(from,to))
	verify("real route "+to,game.underroot_route(to))
	await frames(3)
	verify("stream registered "+to,game.world.region_stream.current==to and game.world.region_stream.live.has(to))

func _run()->void:
	var path:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if path.is_empty() or not DirAccess.dir_exists_absolute(path):quit(2);return
	var main:Node=MAIN.instantiate()
	root.add_child(main)
	await process_frame
	game=main.game
	game.save_path=path.path_join("underroot-wave03.json")
	var ranged:bool="--qa-dripglass-bow" in OS.get_cmdline_user_args()
	game.new_game("bow" if ranged else "blades")
	game.started=true
	game.hud.close_menus()
	if game.world.arrival.locked():game.world.arrival.finish()
	game.world.arrival.story_available=false
	game.flags.quests["m24_lantern"]={"n":1,"done":true}
	game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=LEBELLIA.npc("watch")
	game.dungeon._move(LEBELLIA.at(float(desk.x),float(desk.z)))
	await frames()
	verify("optional enemy absent in Lebellia",choir().is_empty())
	game.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	verify("real charter",game.accept_underroot_charter())
	await route("underroot_landing")
	verify("optional enemy absent in Landing",choir().is_empty())
	await route("underroot_refuge")
	verify("optional enemy absent in Refuge",choir().is_empty())
	await route(REGION)
	var expected:bool="--regional-exclusive-preview" in OS.get_cmdline_user_args()
	verify("preview has exact opt-in state",game.dripglass_enabled()==expected)
	verify("single enemy in exact region only",choir().size()==(1 if expected else 0))
	if not expected or choir().is_empty():
		await finish(main)
		return
	var foe:Node3D=choir()[0]
	var origin:Vector3=foe.home
	verify("real shelf spawn",origin==ROUTES.CENTERS[REGION]+Vector3(14,0,-10))
	verify("no quest reward before kill",not game.deep_progress.bag.has("choir_glass"))
	var normal_before:Dictionary=game.flags.duplicate(true)
	var story_before:Dictionary=game.deep_progress.done.duplicate(true)
	verify("native combat body and atlas",foe.sprite!=null and foe.sprite.texture is AtlasTexture and foe.alive)
	for other in game.enemies:
		if other!=foe:
			other.process_mode=Node.PROCESS_MODE_DISABLED
	var spec:=PATTERNS.spec(ID)
	verify("cone matches front vs side/rear",PATTERNS.contains(spec,origin,Vector3.LEFT,origin+Vector3.LEFT*2.0) and not PATTERNS.contains(spec,origin,Vector3.LEFT,origin+Vector3.BACK*2.0) and not PATTERNS.contains(spec,origin,Vector3.LEFT,origin+Vector3.RIGHT*2.0))
	game.dungeon._move(origin+Vector3.LEFT*2.0)
	foe.slam_cd=0.0
	foe.facing=Pixel.dir_from(Vector2.RIGHT)
	await frames(4)
	verify("first wind-up faces locked cone",foe.facing==Pixel.dir_from(Vector2.LEFT))
	verify("real first wind-up",foe.winding>1.0 and game.combat.find_child("FallingDripglassBead",true,false)!=null)
	var life:float=game.player.hp
	await create_timer(.55).timeout
	verify("visible cone after physical droplet",game.combat.find_child("DripglassLockedCone",true,false)!=null)
	await create_timer(1.03).timeout
	verify("staying in displayed cone loses health",game.player.hp<life)
	verify("warning cleaned on resolution",game.combat.find_child("DripglassLockedCone",true,false)==null)
	foe.slam_cd=0.0
	await frames(4)
	verify("second real wind-up",foe.winding>1.0)
	game.dungeon._move(origin+Vector3.BACK*2.0)
	var life_after_move:float=game.player.hp
	await create_timer(1.55).timeout
	verify("stepping sideways avoids the original lock",game.player.hp>=life_after_move)
	verify("stationary enemy stays off routes",foe.global_position.distance_to(origin)<.05)
	game.dungeon._move(origin+Vector3.BACK*(4.2 if ranged else 1.75))
	game.hud.close_menus()
	game.target=foe
	var before:float=foe.hp
	verify("native class cast accepted",game.cast_slot(0))
	await create_timer(.55).timeout
	verify("real "+("bow" if ranged else "melee")+" hit damage",foe.hp<before)
	for i in 8:
		if not foe.alive:break
		game.player.cooldowns[0]=0.0
		game.target=foe
		game.cast_slot(0)
		await create_timer(.2).timeout
	verify("defeated by class skills",not foe.alive)
	verify("exactly one Choir Glass",game.deep_progress.bag.get("choir_glass",0)==1)
	verify("reject repeat reward",not game.deep_progress.record_defeat(ID) and game.deep_progress.bag.get("choir_glass",0)==1)
	verify("no required story flag changed",game.flags.quests==normal_before.quests and game.flags.testimonies==normal_before.testimonies and game.deep_progress.done==story_before)
	await route("underroot_refuge")
	verify("removed when leaving Lumenwater",choir().is_empty())
	await route(REGION)
	verify("no repeat spawn after defeat",choir().is_empty())
	await finish(main)

func finish(main:Node)->void:
	print("DRIPGLASS: %d checks, %d failures" % [count,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	game.sfx.music_on=false
	game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.4).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
