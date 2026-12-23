extends SceneTree
## Server-held saves, client half: when the server copy replaces this device's save,
## when offline progress is kept, and that nothing replaced is lost.
## Server half: multiplayer/server/test/save_rules.test.js.
const World = preload("res://scripts/world_presence.gd")
const SaveStore = preload("res://scripts/save_store.gd")

class StubGame extends Node:
	var save_path := ""
	var hud: Node = null
	var fresh := false
	var loads := 0
	func fresh_journey() -> bool:
		return fresh
	func load_game() -> bool:
		loads += 1
		return true

var checks := 0
var failures := 0
var world: Node
var game: StubGame

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("SERVER_SAVE_FAIL: " + message)

func _save(coins: int, stamp: int) -> Dictionary:
	return {"class": "bow", "level": 3, "xp": 0, "flags": {"coins": coins}, "pos": [0, 0], "saved_at": stamp}

func _start(local: Dictionary, sync := {}) -> void:
	for suffix in ["", ".bak", ".bak.tmp", ".sync", ".replaced"]:
		if FileAccess.file_exists(game.save_path + suffix):
			DirAccess.remove_absolute(game.save_path + suffix)
	if not local.is_empty():
		SaveStore.write(game.save_path, local)
	if not sync.is_empty():
		FileAccess.open(game.save_path + ".sync", FileAccess.WRITE).store_string(JSON.stringify(sync))
	game.loads = 0
	game.fresh = false
	world._cloud_reset()
	world.cloud_character = "hero-1"

func _receive(server: Dictionary, revision: int) -> void:
	world._cloud_received({"data": JSON.stringify(server), "revision": revision, "updated_at": 0})

func _coins() -> int:
	return int(SaveStore.read(game.save_path).get("flags", {}).get("coins", -1))

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	world = World.new()
	root.add_child(world)
	world.set_process(false)
	world.set_physics_process(false)
	game = StubGame.new()
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	game.save_path = (folder if not folder.is_empty() else "user://").path_join("server_save_smoke.json")
	root.add_child(game)
	world.game = game

	_start(_save(10, 200))
	_receive(_save(5, 100), 4)
	_check(game.loads == 0 and _coins() == 10 and world.cloud_ready, "browser save from before server saves is offered once")

	_start(_save(10, 200), {"character": "hero-1", "revision": 4, "sent": 100})
	_receive(_save(5, 100), 4)
	_check(game.loads == 0 and _coins() == 10, "offline progress since the last sync is kept")

	_start(_save(10, 200), {"character": "hero-1", "revision": 3, "sent": 100})
	_receive(_save(5, 100), 4)
	_check(game.loads == 0 and _coins() == 10, "a lost save_ok does not discard this device's own progress")

	_start(_save(10, 200), {"character": "hero-1", "revision": 3, "sent": 90})
	_receive(_save(5, 100), 4)
	_check(game.loads == 1 and _coins() == 5, "another device moved on: the server copy wins")
	_check(FileAccess.file_exists(game.save_path + ".replaced"), "the replaced save is kept")

	_start(_save(10, 200), {"character": "guest-hero", "revision": 4, "sent": 100})
	_receive(_save(5, 100), 4)
	_check(game.loads == 1 and _coins() == 5, "signing in to another account never uploads this device's save over it")

	_start(_save(999999, 100), {"character": "hero-1", "revision": 4, "sent": 100})
	_receive(_save(5, 100), 4)
	_check(game.loads == 1 and _coins() == 5, "an edit that keeps the same stamp is replaced")

	_start(_save(5, 100), {"character": "hero-1", "revision": 4, "sent": 100})
	_receive(_save(5, 100), 4)
	_check(game.loads == 0 and world.cloud_ready, "an identical save is left alone")

	_start(_save(999999, 300), {"character": "hero-1", "revision": 4, "sent": 300})
	world.cloud_revision = 4
	world._save_rejected({"reason": "wealth_jump", "revision": 4})
	_receive(_save(5, 100), 4)
	_check(game.loads == 1 and _coins() == 5, "a refused upload restores the server copy")

	_start(_save(999999, 300))
	world._save_rejected({"reason": "wealth_out_of_range", "revision": 0})
	_check(world.cloud_blocked and _coins() == 999999, "a refused first import stays on the device")

	_start({})
	game.fresh = true
	_receive(_save(5, 100), 4)
	_check(game.loads == 1 and _coins() == 5, "a new device receives the server save")

	_start(_save(10, 200))
	world._cloud_received({"data": null, "revision": 0, "updated_at": 0})
	_check(world.cloud_ready and _coins() == 10, "no server save yet: the browser save will be imported")

	_start({})
	print("SERVER_SAVE_CHECK %d/%d" % [checks - failures, checks])
	world.game = null      # the stub has no world for the exit cleanup
	quit(1 if failures else 0)
