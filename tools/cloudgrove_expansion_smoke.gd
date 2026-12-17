extends SceneTree
const Cloud := preload("res://scripts/cloudgrove.gd")
func _initialize() -> void:
	var west := Vector2(Cloud.CENTRE.x - 50.0, Cloud.CENTRE.z - 4.0)
	var east := Vector2(Cloud.CENTRE.x + 50.0, Cloud.CENTRE.z - 4.0)
	var connectors := [
		Vector2(Cloud.CENTRE.x - 39, Cloud.CENTRE.z - 4),
		Vector2(Cloud.CENTRE.x + 39, Cloud.CENTRE.z - 4)
	]
	if not Cloud.walkable(west.x, west.y) or not Cloud.walkable(east.x, east.y):
		push_error("CLOUD_EXPANSION_FAIL: new islands are not walkable")
		quit(1)
		return
	for point in connectors:
		if not Cloud.walkable(point.x, point.y):
			push_error("CLOUD_EXPANSION_FAIL: new island bridge disconnected")
			quit(1)
			return
	for i in Cloud.ISLES.size():
		for j in range(i + 1, Cloud.ISLES.size()):
			if Cloud.ISLES[i].intersects(Cloud.ISLES[j]):
				push_error("CLOUD_EXPANSION_FAIL: land rectangles overlap")
				quit(1)
				return
	# The east side is no longer an edge: later districts continue the land past x+84,
	# so only the west rim is still open sky. The old x+84 probe had gone stale.
	if Cloud.walkable(Cloud.CENTRE.x - 62, Cloud.CENTRE.z - 4):
		push_error("CLOUD_EXPANSION_FAIL: outside edge became walkable")
		quit(1)
		return
	print("CLOUD_EXPANSION_PASS: two walkable islands, connected bridges, no overlapping land")
	quit(0)
