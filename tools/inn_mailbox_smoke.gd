extends SceneTree
## Inn mailbox (Ch I): village post before the chorus, Wren's first letter
## after it, reread line after. Transactional save, no duplicate key, no
## reward, legacy save without the key still loads. Also pins Wren's
## party-of-two opening wording (I-01).
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/inn_mailbox_smoke.gd
const Main = preload("res://main.tscn")
const Mailbox = preload("res://scripts/inn_mailbox.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("INN_MAILBOX_FAIL " + label)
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
	g.save_path = folder.path_join("inn_mailbox.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Before the chorus: village post only, nothing committed.
	check(Mailbox.stage(g.flags) == "before", "before stage pre-chorus")
	g.dungeon._move(Mailbox.MAILBOX_AT)
	check(g.nearby_prompt().contains("inn mailbox"), "mailbox prompt pre-chorus")
	g.interact()
	check(g.hud.dialog_panel.visible, "before dialogue shown")
	g.hud.dialog_panel.hide()
	check(not Mailbox.LETTER_READ in g.flags.chests, "no letter key pre-chorus")

	# After the chorus: Wren's letter waits; save fault rolls back.
	g.flags.chorus = true
	check(Mailbox.stage(g.flags) == "waiting", "waiting stage after chorus")
	check(g.nearby_prompt().contains("letter from Wren"), "letter prompt after chorus")
	check(g.save_game(), "pre-letter checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Mailbox.LETTER_READ in g.flags.chests, "letter rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Mailbox.LETTER_READ in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Mailbox.LETTER_READ in g.flags.chests, "letter committed on retry")
	check(g.hud.dialog_panel.visible, "letter dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Mailbox.LETTER_READ in saved.flags.chests, "letter durable in save")
	check(Mailbox.stage(g.flags) == "read", "read stage after letter")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Mailbox.LETTER_READ) == 1, "no duplicate letter key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Wren's opening line carries the party-of-two wording (I-01).
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_src.contains("Walk as a party of two"), "wren party-of-two wording")
	check(not game_src.contains("take companions with you"), "old companions wording gone")

	# Legacy save without the key loads; letter still waiting after chorus.
	g.flags.chests.erase(Mailbox.LETTER_READ)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Mailbox.stage(g.flags) == "waiting", "letter waiting on legacy save")

	print("inn mailbox smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
