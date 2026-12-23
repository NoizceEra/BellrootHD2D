extends SceneTree
## Chapter II-B post road: both crews, Quillan, the Chorling moment (every
## Chorling + none), delivery, Puffernote bond, walkable spots, touch "use",
## transactional saves, save/load and old saves.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2b_post_road_smoke.gd
const Main = preload("res://main.tscn")
const Post = preload("res://scripts/cloudgrove_post_road.gd")
const Skyway = preload("res://scripts/cloudgrove_skyway.gd")
const Cloud = preload("res://scripts/cloudgrove.gd")
const Data = preload("res://scripts/data.gd")
const Guide = preload("res://scripts/chorling_guide.gd")
var checks := 0
var failures := 0
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2B_POST_ROAD_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _go(at: Vector3) -> void:
	g.dungeon._move(at)

func _use() -> void:
	g.interact()
	g.hud.dialog_panel.hide()

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = folder.path_join("ch2b_post_road.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	for spot in [Post.PYLON_AT, Post.NETTER_AT, Post.RIGGER_AT]:
		check(Cloud.walkable(spot.x, spot.z), "walkable spot %s" % spot)

	# Chorling versions: all nine plus the wild one; Puffernote leads.
	check(Post.LISTEN.size() == Data.CHORLINGS.size() + 1, "a version per Chorling and none")
	for id in Data.CHORLINGS:
		var f := {"chorlings": [id], "companion": "", "chests": []}
		check(Post.listener(f) == id and Post.listen_line(f, "Pip").contains("Pip") and not Post.listen_line(f, "Pip").contains("%s"), "version for " + id)
	check(Post.listener({"chorlings": [], "companion": ""}) == "", "none: wild one")
	check(Post.listener({"chorlings": ["mossbell", "puffernote"], "companion": "mossbell"}) == "puffernote", "Puffernote leads")
	check(Post.listener({"chorlings": ["mossbell", "hushcap"], "companion": "mossbell"}) == "mossbell", "companion next")

	var node: Node = g.world.get_node_or_null("PostRoad")
	check(node != null, "scenery built")
	check(not node.get_node("Quillan").visible, "Quillan hidden before crews")
	_go(Post.PYLON_AT)
	check(g.nearby_prompt().contains("stuck skyway"), "pylon prompt")
	_use()
	check(g.flags.chests.is_empty() or not Post.DELIVERED in g.flags.chests, "overview writes nothing")

	_go(Post.RIGGER_AT)
	check(g.nearby_prompt().contains("winch crew"), "rigger prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	_use()
	check(not Post.RIGGERS in g.flags.chests, "rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	_use()
	check(Post.RIGGERS in g.flags.chests, "riggers heard")
	check(Post.objective(g.flags)[2] == Post.NETTER_AT, "objective points at the other crew")

	# Mid-quest save/load.
	check(g.load_game(), "mid-quest load")
	check(Post.RIGGERS in g.flags.chests and Post.step(g.flags) == "crews", "mid-quest flags persist")

	# Touch path for the second crew.
	_go(Post.NETTER_AT)
	check(g.nearby_prompt().contains("net crew"), "netter prompt")
	g.hud.touch.press("use")
	check(g.hud.dialog_label.text.contains("Quillan"), "Quillan introduces herself")
	g.hud.dialog_panel.hide()
	check(node.get_node("Quillan").visible, "Quillan appears")

	_go(Post.PYLON_AT)
	check(g.nearby_prompt().contains("Listen"), "listen prompt")
	# New games start with Drizzlet; empty the list to play the no-Chorling version.
	var friends: Array = g.flags.chorlings.duplicate()
	g.flags.chorlings.clear()
	_use()
	check(Post.LISTENED in g.flags.chests and g.hud.dialog_label.text.contains("wild Chorling"), "no-Chorling version plays")
	g.flags.chorlings.assign(friends)
	check(g.nearby_prompt().contains("both crews"), "gather prompt")
	check(not Post.DELIVERED in g.flags.chests, "not delivered yet")
	_use()
	check(Post.DELIVERED in g.flags.chests and Skyway.SKYWAY in g.flags.chests, "delivered, old key too")
	check(not g.hud.dialog_label.text.contains("little bottle"), "no bottle line without bottle")
	check(Guide.chapter_stage(g.flags) == 2, "chapter guide advances")
	check(not node.get_node("Quillan").visible, "Quillan runs the letters up")
	check(Post.objective(g.flags).is_empty(), "no objective after")
	check(Skyway.stage(g.flags) == "owl", "owl beat next")
	check(g.nearby_prompt().contains("post car"), "again prompt without Puffernote")
	check(Post.post_line({"chests": ["willow_bottle_sent"]}).contains("little bottle"), "bottle slip arrives")

	# Puffernote bond: one short scene, once.
	g.flags.chorlings.append("puffernote")
	check(g.nearby_prompt().contains("envelope"), "bond prompt")
	_use()
	check(Post.BOND in g.flags.chests, "bond saved")
	check(g.nearby_prompt().contains("post car"), "bond plays once")

	check(g.load_game(), "final load")
	check(Post.complete(g.flags) and Post.BOND in g.flags.chests, "flags persist")
	for key in [Post.NETTERS, Post.RIGGERS, Post.LISTENED, Post.DELIVERED, Post.BOND]:
		check(g.flags.chests.count(key) == 1, "no duplicate " + key)
	g.update_world()
	await create_timer(2.5).timeout
	check(g.world.get_node("PostRoad/PostCar").position.distance_to(Post.HOME_AT) < 0.1, "car arrives home")

	# Old save: has only the older skyway key. Loads, no forced objective,
	# post road still playable.
	for key in [Post.NETTERS, Post.RIGGERS, Post.LISTENED, Post.DELIVERED, Post.BOND]:
		g.flags.chests.erase(key)
	check(g.save_game() and g.load_game(), "old-shaped save loads")
	check(Skyway.skyway_done(g.flags) and Skyway.stage(g.flags) == "owl", "old save keeps skyway done")
	check(g.world.get_node("PostRoad/PostCar") != null and not node.get_node("Quillan").visible, "old save scenery safe")
	_go(Post.PYLON_AT)
	check(g.nearby_prompt().contains("stuck skyway"), "old save may still play it")

	# Quillan the companion is never doubled.
	check(String(Data.COMPANIONS.vega.name) == "Quillan", "companion named Quillan")

	print("CH2B_POST_ROAD checks=%d failures=%d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
