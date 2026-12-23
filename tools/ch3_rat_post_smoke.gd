extends SceneTree
## Chapter III rat post tunnels (backlog #30): gated on the council
## hearing, sender-less tray + warm ring-of-ears seal, recognition
## honest to what this save saw, transactional save, idempotent
## re-interact, no reward, legacy loads, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_rat_post_smoke.gd
const Main = preload("res://main.tscn")
const RatPost = preload("res://scripts/lebellia_rat_post.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_RAT_POST_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch3_rat_post.json")
	g.new_game("bellstaff")
	g.flags.chests.append("underroot_test_road_open") # beat order: story_chain_smoke
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(RatPost.objective(g.flags).is_empty(), "no objective before hearing")
	check(RatPost.seal_line(g.flags).contains("tune through a wall"), "honest unseen recognition")
	g.flags.chests.append(RatPost.FOGWOOD_LETTER)
	check(RatPost.seal_line(g.flags).contains("in Fogwood, on a letter"), "fogwood recognition")
	g.flags.chests.append(RatPost.CLOUDGROVE_SEAL)
	check(RatPost.seal_line(g.flags).contains("desk owl gave the mark a name"), "cloudgrove recognition")
	g.dungeon._move(RatPost.AT)
	check(RatPost.prompt(g) == "", "not offered before hearing")
	check(not g.nearby_prompt().contains("rat post"), "no rat post prompt before hearing")
	g.flags.chests.append(RatPost.HEARING_MANY)
	check(RatPost.objective(g.flags).size() == 3, "objective after hearing")
	check(g.nearby_prompt().contains("The rat post tunnels"), "tunnels prompt after hearing")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not RatPost.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("The tray with no senders"), "tray prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not RatPost.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not RatPost.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(RatPost.done(g.flags), "seal find committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(RatPost.DONE) == 1, "seal recorded once")
	check(RatPost.objective(g.flags).is_empty(), "objective clears after find")
	check(g.nearby_prompt().contains("Post-runner Wicket"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(RatPost.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [RatPost.DONE, RatPost.HEARING_MANY, RatPost.FOGWOOD_LETTER, RatPost.CLOUDGROVE_SEAL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(RatPost.INTRO.contains("sort by smell first"), "sorting by smell")
	check(RatPost.INTRO.contains("not a sender among them"), "sender-less tray")
	check(RatPost.seal_line(g.flags).contains("wax is never cold"), "warm wax oddity")
	check(RatPost.seal_line(g.flags).contains("seen a paw put them there"), "sender unrevealed")
	check(RatPost.seal_line(g.flags).contains("tunnel lamp up bright"), "ends on a light")
	check(RatPost.AGAIN.contains("Post is post"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged"]:
		check(not RatPost.INTRO.contains(word) and not RatPost.seal_line(g.flags).contains(word) and not RatPost.AGAIN.contains(word), "no mystery/cabal answer: " + word)
	print("ch3 rat post smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
