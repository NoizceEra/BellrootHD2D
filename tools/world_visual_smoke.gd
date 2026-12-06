extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	await process_frame
	var game: Node = world.game
	if game == null or game.world_moment_nodes.size() != 6 or game.village_event_nodes.size() != 2:
		push_error("VISUAL_FAIL: missing story scenery nodes")
		quit(1)
		return
	for region in Moments.TRAILS:
		for i in Moments.TRAILS[region].steps.size():
			var key: String = Moments.clue_key(region, i)
			var marker: Node3D = game.world_moment_nodes[key]
			if not is_instance_valid(marker) or marker.visible != (i == 0) or marker.get_child_count() < 3:
				push_error("VISUAL_FAIL: stage visibility/geometry " + key)
				quit(1)
				return
	for id in Moments.EVENTS:
		game.player.global_position = Moments.EVENTS[id].at
		if game.town.nearby() != "":
			push_error("VISUAL_FAIL: village gathering blocked by NPC interaction " + id)
			quit(1)
			return
		var marker: Node3D = game.village_event_nodes[id]
		for n in range(1, 4):
			var ribbon: MeshInstance3D = marker.get_node("Celebration_%d" % n)
			if ribbon.visible or ribbon.mesh == null:
				push_error("VISUAL_FAIL: default village decorations " + id)
				quit(1)
				return
	game.flags.community_gatherings["village_home"] = 2
	game.flags.community_gatherings["village_cloudgrove"] = 3
	game.update_world()
	if not game.village_event_nodes["home"].get_node("Celebration_1").visible or not game.village_event_nodes["home"].get_node("Celebration_2").visible or game.village_event_nodes["home"].get_node("Celebration_3").visible:
		push_error("VISUAL_FAIL: village ribbons stage 2")
		quit(1)
		return
	if not game.village_event_nodes["cloudgrove"].get_node("Celebration_3").visible:
		push_error("VISUAL_FAIL: Cloudgrove ribbons stage 3")
		quit(1)
		return
	var first := Moments.take_clue(game.flags, "fogwood", 0)
	game.update_world()
	if first.is_empty() or game.world_moment_nodes[Moments.clue_key("fogwood", 0)].visible or not game.world_moment_nodes[Moments.clue_key("fogwood", 1)].visible:
		push_error("VISUAL_FAIL: cliffhanger marker progression")
		quit(1)
		return
	print("VISUAL_PASS: six staged clues, two event markers, and restored visible decorations")
	quit(0)
