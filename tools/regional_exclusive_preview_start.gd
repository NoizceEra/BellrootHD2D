extends SceneTree
## Isolated playtest. Boots the actual scene and uses real Underroot travel links.
const Main := preload("res://main.tscn")
const Routes := preload("res://scripts/underroot/routes.gd")
const Lebellia := preload("res://scripts/lebellia.gd")
const Profile := preload("res://scripts/underroot/campaign_profile.gd")
const Skills := preload("res://scripts/skills.gd")
const Plains := preload("res://scripts/underroot/great_plains_story.gd")
const Rules := preload("res://scripts/regional_exclusive_rules.gd")
const CombatCheck := preload("res://tools/regional_exclusive_combat_check.gd")
const KINDS := {"marmot":"flourpuffmarmot", "choir":"dripglass_choir"}
const NAMES := {"marmot":"Flourpuff Marmot", "choir":"Dripglass Choir"}

func _initialize() -> void:
	call_deferred("_run")

func _fail(reason:String) -> void:
	push_error("Regional exclusive preview: " + reason)
	quit(2)

func _enter_floor(game: Node, destination: String) -> bool:
	# Seed only the prerequisites in the disposable save; actual gates still validate.
	game.flags.quests["m24_lantern"] = {"n":1, "done":true}
	game.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	var desk := Lebellia.npc("watch")
	game.dungeon._move(Lebellia.at(float(desk.x), float(desk.z)))
	await physics_frame
	game.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	if not game.accept_underroot_charter() or not game.underroot_route("underroot_landing"):
		return false
	await physics_frame
	game.dungeon._move(Routes.gate("underroot_landing", true))
	await physics_frame
	if not game.underroot_route("underroot_refuge"):
		return false
	await physics_frame
	if destination in ["underroot_accord","underroot_archive"]:
		for leg: Array in [["underroot_refuge", "east", "underroot_hushbell"], ["underroot_hushbell", "east", "underroot_accord"], ["underroot_accord", "east", "underroot_archive"]]:
			game.dungeon._move(Routes.port(leg[0], leg[1]))
			await physics_frame
			if not game.underroot_route(leg[2]):
				return false
			await physics_frame
			if leg[2] == destination:
				return true
	else:
		game.dungeon._move(Routes.port("underroot_refuge", "south"))
		await physics_frame
		if not game.underroot_route("underroot_lumenwater"):
			return false
		await physics_frame
	return true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var kind := OS.get_environment("BELLROOT_EXCLUSIVE_ENCOUNTER")
	var kit := OS.get_environment("BELLROOT_EXCLUSIVE_KIT")
	var newer: Dictionary = Rules.profiles().get(kind, {})
	var is_check := OS.get_environment("BELLROOT_EXCLUSIVE_CHECK")=="1"
	var save := Profile.resolve(args,OS.get_cmdline_args(),folder,OS.get_environment("BELLROOT_WORLD_URL"),OS.has_feature("web"))
	if save.is_empty() or "--regional-exclusive-preview" not in args or (kind not in KINDS and newer.is_empty()) or kit not in Skills.KITS:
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
		# The same real gates as the browser campaign, with QA-only prerequisites.
		game.player.level=20
		game.player.xp=0
		game.player.refresh_stats()
		game.player.hp=game.player.max_hp
		game.player.mana=game.player.max_mana
		if not await _enter_floor(game, "underroot_lumenwater"):
			_fail("isolated Lumenwater travel refused")
			return
		expected_zone=Routes.NAMES.underroot_lumenwater
		await physics_frame
		game.dungeon._move(Routes.CENTERS.underroot_lumenwater+Vector3(8,0,-9))
	elif not newer.is_empty():
		game.player.level = int(newer.level)
		game.player.refresh_stats()
		game.player.hp = game.player.max_hp
		game.player.mana = game.player.max_mana
		expected_zone = newer.zone
		if expected_zone == Lebellia.NAME:
			game.dungeon._move(Lebellia.GATE)
			await physics_frame
			if not Lebellia.interact(game) or not Lebellia.holds(game.player.global_position):
				_fail("capital travel refused")
				return
		elif expected_zone == Plains.NAME:
			# The ordinary Outer Watch gate still validates chapter prerequisites.
			game.flags.quests["m24_lantern"] = {"n":1, "done":true}
			game.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
			game.flags.underroot_charter = {"schema":"underroot-charter-v1", "accepted":true}
			game.flags.underroot_unaa = {"schema":1, "records":["boot", "accord_ledger", "memorial_register", "annex_index"]}
			game.flags.underroot_act = {"schema":1, "stage":4, "choice":"preserve"}
			game.dungeon._move(Plains.VAULT_EXIT)
			await physics_frame
			if not game.plains_travel(true):
				_fail("Outer Watch travel refused")
				return
		elif newer.get("stream", "") in ["underroot_accord","underroot_archive"]:
			if not await _enter_floor(game, newer.stream):
				_fail(expected_zone + " travel refused")
				return
		game.dungeon._move(newer.start)
		game.hud.close_menus()
	else:
		game.dungeon._move(Vector3(0.0,0,-17.9))
	await physics_frame
	await process_frame
	if game.zone_at(game.player.global_position)!=expected_zone:
		_fail("preview start escaped its intended region: " + game.zone_at(game.player.global_position))
		return
	var title: String = newer.get("name", NAMES.get(kind, ""))
	var foe: Node
	if not newer.is_empty():
		var fallback_stream: String = "lebellia" if expected_zone == Lebellia.NAME else (Plains.ID if expected_zone == Plains.NAME else "")
		var stream: String = newer.get("stream", fallback_stream)
		if not stream.is_empty() and not game.world.region_stream.live.has(stream):
			_fail("preview region did not stream")
			return
		foe = game.spawn_regional_exclusive_preview(kind)
	for i in range(20):
		if not newer.is_empty():
			break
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
		var ok := true
		if OS.get_environment("BELLROOT_EXCLUSIVE_COMBAT_CHECK")=="1":
			ok = await CombatCheck.new().run(self, game, foe)
		print("REGIONAL_EXCLUSIVE_PREVIEW PASS: ",title," in ",expected_zone,"; actual main scene, isolated save, and enemy registry.")
		game.sfx.music_on=false
		for child in world.find_children("*","AudioStreamPlayer",true,false):
			child.stop()
			child.stream=null
		world.queue_free()
		await process_frame
		quit(0 if ok else 1)
		return
	var delta:Vector3=foe.global_position-game.player.global_position
	var toward:="east" if absf(delta.x)>absf(delta.z) and delta.x>0 else ("west" if absf(delta.x)>absf(delta.z) else ("south" if delta.z>0 else "north"))
	var hint: String = newer.get("rule", "This run does not touch your campaign save.")
	game.hud.banner(title + " Playtest", "Head " + toward + ". " + hint)
	if not newer.is_empty():
		game._label3d(foe.home + Vector3.UP * 3.6, title, Color("ffe9ae"))
