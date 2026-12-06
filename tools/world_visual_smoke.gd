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
	var total_clues: int = 0
	for trail in Moments.TRAILS.values():
		total_clues += trail.steps.size()
	if game == null or game.world_moment_nodes.size() != total_clues or game.village_event_nodes.size() != 2:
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
	for region in Moments.TRAILS:
		var last: int = Moments.TRAILS[region].steps.size() - 1
		for i in range(1 if region == "fogwood" else 0, last + 1):
			Moments.take_clue(game.flags, region, i)
		game.update_world()
		var final_marker: Node3D = game.world_moment_nodes[Moments.clue_key(region, last)]
		var caption: Label3D = final_marker.get_child(2) as Label3D
		if not final_marker.visible or caption.text != "*" or Moments.near_recollection(Moments.TRAILS[region].steps[last].at, game.flags) != region:
			push_error("VISUAL_FAIL: completed trail recollection marker " + region)
			quit(1)
			return
	if game.fieldwork_nodes.size() != 2:
		push_error("VISUAL_FAIL: missing regional care sites")
		quit(1)
		return
	for region in Moments.FIELDWORK:
		var site: Node3D = game.fieldwork_nodes[region]
		game.player.global_position = site.position
		if not site.visible or game.town.nearby() != "" or Moments.near_fieldwork(game.player.global_position, game.flags) != region:
			push_error("VISUAL_FAIL: regional care site activation " + region)
			quit(1)
			return
		game.flags.community_gatherings["field_" + region] = 2
	game.update_world()
	for region in Moments.FIELDWORK:
		var site: Node3D = game.fieldwork_nodes[region]
		if not site.get_node("Celebration_2").visible or site.get_node("Celebration_3").visible:
			push_error("VISUAL_FAIL: restored fieldwork decoration stages " + region)
			quit(1)
			return
	if not is_instance_valid(game.marsh_record_node) or not game.marsh_record_node.visible:
		push_error("VISUAL_FAIL: missing fresh Reedmark site")
		quit(1)
		return
	game.player.global_position = Moments.MARSH_RECORD.at
	if not Moments.near_marsh_record(game.player.global_position, game.flags) or game.town.nearby() != "":
		push_error("VISUAL_FAIL: Reedmark interaction location")
		quit(1)
		return
	if not is_instance_valid(game.marsh_reply_node) or game.marsh_reply_node.visible:
		push_error("VISUAL_FAIL: letter shown before Reedmark")
		quit(1)
		return
	Moments.claim_marsh_record(game.flags)
	game.update_world()
	if game.marsh_record_node.visible or not game.marsh_reply_node.visible:
		push_error("VISUAL_FAIL: Reedmark did not reveal correspondence")
		quit(1)
		return
	game.player.global_position = Moments.MARSH_REPLY.at
	if game.town.nearby() != "" or not Moments.near_marsh_reply(game.player.global_position, game.flags):
		push_error("VISUAL_FAIL: correspondence site blocked")
		quit(1)
		return
	if not is_instance_valid(game.marsh_crossing_node) or game.marsh_crossing_node.visible:
		push_error("VISUAL_FAIL: crossing shown before correspondence")
		quit(1)
		return
	Moments.claim_marsh_reply(game.flags)
	game.update_world()
	if game.marsh_reply_node.visible or not game.marsh_crossing_node.visible:
		push_error("VISUAL_FAIL: crossing not unlocked after correspondence")
		quit(1)
		return
	game.player.global_position = Moments.MARSH_CROSSING.at
	if game.town.nearby() != "" or not Moments.near_crossing(game.player.global_position, game.flags):
		push_error("VISUAL_FAIL: crossing interaction blocked")
		quit(1)
		return
	Moments.check_crossing(game.flags)
	game.update_world()
	if game.marsh_crossing_node.visible:
		push_error("VISUAL_FAIL: inspected crossing still visible")
		quit(1)
		return
	var care: Node3D = game.marsh_care_node
	if not care.visible or not Moments.near_marsh_care(Moments.MARSH_CARE.at, game.flags) or game.town.nearby() != "":
		push_error("VISUAL_FAIL: safe passage activity invisible or blocked")
		quit(1)
		return
	for stage in 3:
		game.flags.community_gatherings["marsh_care"] = stage + 1
		game.update_world()
		for i in 3:
			var ribbon: Node3D = care.get_node("Celebration_%d" % (i + 1))
			if ribbon.visible != (i <= stage):
				push_error("VISUAL_FAIL: safe passage restoration stage")
				quit(1)
				return
	print("VISUAL_PASS: regional history, NPC-adjacent safe passage care and persistent ribbons")
	quit(0)
