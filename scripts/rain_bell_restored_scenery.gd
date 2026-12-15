extends Node
const CLEARED = preload("res://art/chimecross_rain_bell_assets/cleared_sluice_cue.tscn")
const APPROACH_YAW := {"south": PI, "north": -PI / 2.0}
var restored := {}

func _ready() -> void:
	get_parent().ready.connect(_mount, CONNECT_ONE_SHOT)

func _mount() -> void:
	var game: Node = get_parent().game
	for id in APPROACH_YAW:
		var blocked: Node3D = game.item_nodes[id]
		var cue := CLEARED.instantiate() as Node3D
		cue.name = "ClearedSluice_" + id
		cue.position = blocked.position
		cue.rotation.y = APPROACH_YAW[id]
		cue.hide()
		blocked.get_parent().add_child(cue)
		restored[id] = cue
		blocked.visibility_changed.connect(_sync.bind(game, id, cue))
		_sync(game, id, cue)

func _sync(game: Node, id: String, cue: Node3D) -> void:
	cue.visible = id in game.flags.sluices
