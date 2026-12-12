extends SceneTree
## Isolated playtest. Boots the actual scene and uses real Underroot travel links.
const Main := preload("res://main.tscn")
const Routes := preload("res://scripts/underroot/routes.gd")
const Lebellia := preload("res://scripts/lebellia.gd")
const Profile := preload("res://scripts/underroot/campaign_profile.gd")
const Skills := preload("res://scripts/skills.gd")
const KINDS := {"marmot":"flourpuffmarmot", "choir":"dripglass_choir"}
const NAMES := {"marmot":"Flourpuff Marmot", "choir":"Dripglass Choir"}

func _initialize() -> void:
	call_deferred("_run")

func _fail(reason:String) -> void:
	push_error("Regional exclusive preview: " + reason)
	quit(2)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var kind := OS.get_environment("BELLROOT_EXCLUSIVE_ENCOUNTER")
	var kit := OS.get_environment("BELLROOT_EXCLUSIVE_KIT")
	var is_check := OS.get_environment("BELLROOT_EXCLUSIVE_CHECK")=="1"
	var save := Profile.resolve(args,OS.get_cmdline_args(),folder,OS.get_environment("BELLROOT_WORLD_URL"),OS.has_feature("web"))
	if save.is_empty() or "--regional-exclusive-preview" not in args or kind not in KINDS or kit not in Skills.KITS:
		_fail("not a valid, isolated native preview")
		return
	var world := Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node = world.game
	if not is_instance_valid(game) or game.save_path != save or game.has_save():
		_fail("expected a fresh preview save")
		return
	if game.shared_presence.connected or not game.shared_presence.endpoint.is_empty():
		_fail("shared presence must be off")
		return
	game.new_game(kit)
	game.started=true
	game.hud.close_menus()
	if world.arrival.locked():
		world.arrival.finish()
	world.arrival.story_available=false
	var expected_zone:="Chimecross"
	if kind=="choir":
		# Only seed earlier story context inside the throwaway save.
		game.player.level=20
		game.player.xp=0
		game.player.refresh_stats()
		game.player.hp=game.player.max_hp
		game.player.mana=game.player.max_mana
		game.flags.quests["m24_lantern"]={"n":1,"done":true}
		game.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
		var desk := Lebellia.npc("watch")
		game.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
		await physics_frame
		if not game.accept_underroot_charter() or not game.underroot_route("underroot_landing"):
			_fail("isolated charter / landing travel refused")
			return
		await physics_frame
		game.dungeon._move(Routes.gate("underroot_landing",true))
		await physics_frame
		if not game.underroot_route("underroot_refuge"):
			_fail("isolated Refuge link refused")
			return
		await physics_frame
		game.dungeon._move(Routes.port("underroot_refuge","south"))
		await physics_frame
		if not game.underroot_route("underroot_lumenwater"):
			_fail("isolated Lumenwater link refused")
			return
		expected_zone=Routes.NAMES.underroot_lumenwater
		await physics_frame
		game.dungeon._move(Routes.CENTERS.underroot_lumenwater+Vector3(8,0,-9))
	else:
		game.dungeon._move(Vector3(0.0,0,-17.9))
	await physics_frame
	await process_frame
	if game.zone_at(game.player.global_position)!=expected_zone:
		_fail("preview start escaped its intended region: " + game.zone_at(game.player.global_position))
		return
	var title:String=NAMES[kind]
	var foe:Node
	for i in range(20):
		for e:Node in game.enemies:
			if is_instance_valid(e) and e.alive and (e.get("kind")==KINDS[kind] or e.get_meta("deep_foe","")==KINDS[kind]):
				foe=e
				break
		if is_instance_valid(foe):
			break
		await physics_frame
	if not is_instance_valid(foe) or game.zone_at(foe.global_position)!=expected_zone:
		_fail("expected live region-exclusive encounter in its assigned home")
		return
	if is_check:
		print("REGIONAL_EXCLUSIVE_PREVIEW PASS: ",title," in ",expected_zone,"; actual main scene, isolated save, and enemy registry.")
		game.sfx.music_on=false
		for child in world.find_children("*","AudioStreamPlayer",true,false):
			child.stop()
			child.stream=null
		world.queue_free()
		await process_frame
		quit(0)
		return
	var delta:Vector3=foe.global_position-game.player.global_position
	var toward:="east" if absf(delta.x)>absf(delta.z) and delta.x>0 else ("west" if absf(delta.x)>absf(delta.z) else ("south" if delta.z>0 else "north"))
	game.hud.banner(title+" Playtest","Head "+toward+" toward the marked pocket. This run does not touch your campaign save.")
