extends SceneTree
## Actual arrival layer with lightweight camera/game/HUD fixtures.
const Arrival = preload("res://scripts/town_arrival.gd")

class MockPlayer extends Node3D:
	var velocity := Vector3.ONE
	var dodge_time := 1.0
	var touch_input := Vector2.ONE

class MockHud extends CanvasLayer:
	var banner_time := 1.0

class MockGame extends Node:
	var flags: Dictionary = {}
	var player: Node3D
	var hud: CanvasLayer
	var saves := 0
	func save_game() -> bool:
		saves += 1
		return true

class MockWorld extends Node3D:
	var camera: Camera3D
	func _follow(_delta: float) -> void:
		pass

var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ARRIVAL_LAZY_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1280, 720)
	check(not ResourceLoader.has_cached(Arrival.CREST_PATH), "Chimecross illustration not eagerly loaded")
	check(not ResourceLoader.has_cached(Arrival.SKY_CREST_PATH), "Cloudgrove illustration not eagerly loaded")
	var world := MockWorld.new()
	root.add_child(world)
	world.camera = Camera3D.new()
	world.add_child(world.camera)
	world.camera.make_current()
	var game := MockGame.new()
	world.add_child(game)
	game.player = MockPlayer.new()
	game.add_child(game.player)
	game.hud = MockHud.new()
	game.add_child(game.hud)
	var marker := Label3D.new()
	marker.layers = 1
	world.add_child(marker)
	var arrival := Arrival.new()
	world.add_child(arrival)
	arrival.setup(world, game)
	check(arrival.crest.texture == null and not arrival.root.visible, "hidden setup needs no illustration")
	arrival._layout()
	check(arrival.skip.size.x > 0, "layout safe before texture load")
	arrival._open("story", Arrival.CHIME)
	check(arrival.crest.texture != null and arrival.crest.texture.resource_path == Arrival.CREST_PATH, "correct Chimecross plate")
	check(not ResourceLoader.has_cached(Arrival.SKY_CREST_PATH), "Cloudgrove still deferred")
	check(arrival.locked() and not game.hud.visible and marker.layers == Arrival.GAME_LABEL_LAYER, "story modal and label handling preserved")
	check(game.player.velocity == Vector3.ZERO and game.player.touch_input == Vector2.ZERO, "player input reset")
	check(arrival.crest.texture == arrival.CREST, "legacy Chimecross accessor")
	arrival.finish()
	check(not arrival.locked() and game.hud.visible and marker.layers == 1, "story restoration")
	check(game.flags.get("chimecross_intro_seen", false), "viewed flag preserved")
	check(game.saves == 0, "Chimecross does not add save calls")
	arrival._open("return", Arrival.CHIME)
	check(not arrival.locked() and game.hud.visible, "return remains nonmodal")
	check(arrival.crest.texture.resource_path == Arrival.CREST_PATH, "same-town return uses correct plate")
	arrival.finish()
	arrival._open("story", Arrival.SKY)
	check(arrival.crest.texture != null and arrival.crest.texture.resource_path == Arrival.SKY_CREST_PATH, "correct Cloudgrove plate")
	check(arrival.crest.texture == arrival.SKY_CREST, "legacy Cloudgrove accessor")
	root.size = Vector2i(428, 926)
	arrival._layout()
	check(arrival.crest.size.x > 0 and arrival.crest.size.y > 0, "portrait plate layout")
	arrival.finish()
	check(game.flags.get("cloudgrove_intro_seen", false) and game.saves == 1, "Cloudgrove flag and save preserved")
	check(game.hud.visible and marker.layers == 1, "Cloudgrove restores HUD and labels")
	world.queue_free()
	await process_frame
	print("ARRIVAL_LAZY_CONTRACT %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
