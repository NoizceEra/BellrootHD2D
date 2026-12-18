extends SceneTree
## Fogwood clue bundle (Ch I): sender-less letter post, moss-wrapped quiet
## bell (Hushcap stillness variant), Veiled Chime shrine (sad-keeper framing,
## after-restoration variant). Transactional saves, no duplicate keys, no
## rewards, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/fogwood_clues_smoke.gd
const Main = preload("res://main.tscn")
const Clues = preload("res://scripts/fogwood_clues.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FOGWOOD_CLUES_FAIL " + label)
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
	g.save_path = folder.path_join("fogwood_clues.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)

	# Sender-less letter: prompt, save-fault rollback, durable commit.
	g.dungeon._move(Clues.LETTER_POST_AT)
	check(g.nearby_prompt().contains("letter post"), "letter post prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Clues.LETTER_READ in g.flags.chests, "letter read rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Clues.LETTER_READ in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Clues.LETTER_READ in g.flags.chests, "letter read committed on retry")
	check(g.hud.dialog_panel.visible, "letter dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Clues.LETTER_READ in saved.flags.chests, "letter read durable in save")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Clues.LETTER_READ) == 1, "no duplicate letter key")

	# Quiet bell without Hushcap, then Hushcap stillness variant on a fresh key.
	g.dungeon._move(Clues.QUIET_BELL_AT)
	check(g.nearby_prompt().contains("moss-wrapped"), "quiet bell prompt")
	g.interact()
	check(Clues.QUIET_BELL_SEEN in g.flags.chests, "quiet bell committed")
	g.hud.dialog_panel.hide()
	g.flags.chests.erase(Clues.QUIET_BELL_SEEN)
	g.flags.companion = "hushcap"
	if not "hushcap" in g.flags.chorlings:
		g.flags.chorlings.append("hushcap")
	check(Clues.QUIET_HUSHCAP_LINE.contains("Hushcap goes very still"), "hushcap stillness line exists")
	g.interact()
	check(Clues.QUIET_BELL_SEEN in g.flags.chests, "quiet bell recommitted with hushcap")
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Clues.QUIET_BELL_SEEN) == 1, "no duplicate quiet bell key")

	# Veiled Chime shrine: before and after the Fog Bell is restored.
	g.dungeon._move(Clues.SHRINE_AT)
	check(g.nearby_prompt().contains("Veiled Chime"), "shrine prompt")
	g.interact()
	check(Clues.SHRINE_SEEN in g.flags.chests, "shrine committed")
	g.hud.dialog_panel.hide()
	g.flags.chests.erase(Clues.SHRINE_SEEN)
	g.flags.bells_restored = ["fogwarden"]
	g.interact()
	check(Clues.SHRINE_SEEN in g.flags.chests, "shrine recommitted after restoration")
	g.hud.dialog_panel.hide()
	check(int(g.flags.coins) == coins, "no coin reward from clues")

	# Legacy save without the keys loads and validates; clues still available.
	for key in [Clues.LETTER_READ, Clues.QUIET_BELL_SEEN, Clues.SHRINE_SEEN]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Clues.LETTER_POST_AT)
	check(g.nearby_prompt().contains("letter post"), "clue available on legacy save")

	print("fogwood clues smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
