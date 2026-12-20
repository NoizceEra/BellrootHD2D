extends Node3D
## A Murmur: a shy fragment of the broken weather-song. Walk into it to gather it.

const Enemy := preload("res://scripts/enemy.gd")

var game: Node
var index := 0
var sprite := Sprite3D.new()
var anim := 0.0

func _ready() -> void:
	anim = index * 1.7
	Enemy.setup_sprite(sprite, Enemy.frame_of("murmur", 0, 0))
	sprite.pixel_size = 0.02
	sprite.offset = Vector2(0, 96 * 0.5 - 9)
	sprite.shaded = false
	# Opt 2026-12-19: scripted parent blocks the cull_unmerged walk, so
	# murmurs drew map-wide and cast a billboard-quad shadow (9-14
	# shadow surfaces <50 m/spot) despite being unshaded fragments.
	sprite.visibility_range_end = 58.0
	sprite.visibility_range_end_margin = 6.0
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	var light := OmniLight3D.new()
	light.light_color = Color("bfe8ff")
	light.light_energy = 0.7
	light.omni_range = 2.6
	light.position.y = 0.9
	game.world.tune_light(light)
	add_child(light)

func _process(delta: float) -> void:
	visible = not index in game.flags.murmurs
	if not visible or get_tree().paused:
		return
	anim += delta
	sprite.position.y = 0.15 + sin(anim * 2.4) * 0.15
	if game.started and game.player.alive and global_position.distance_to(game.player.global_position) < 1.2:
		game.gather_murmur(index)
