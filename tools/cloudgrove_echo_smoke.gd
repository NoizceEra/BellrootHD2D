extends SceneTree
const Echoes := preload("res://scripts/sky_secrets.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
const Items := preload("res://scripts/items.gd")

func _initialize() -> void:
	# Five keeper echoes were the original set; pilot echoes were added later, so require
	# the five keeper sites to exist rather than an exact total.
	for keeper_site in ["dewdrift", "cloudbell", "kitefen", "zephyr", "driftglass"]:
		if not Echoes.SITES.has(keeper_site):
			push_error("ECHO_FAIL: missing keeper site " + keeper_site)
			quit(1)
			return
	if Echoes.SITES.size() < 5 or not Echoes.valid_positions():
		push_error("ECHO_FAIL: five walkable sites required")
		quit(1)
		return
	var flags := {"chests": []}
	var seen := {}
	for id in Echoes.SITES:
		var site: Dictionary = Echoes.SITES[id]
		if not Cloudgrove.walkable(site.at.x, site.at.z) or not Items.ITEMS.has(site.item):
			push_error("ECHO_FAIL: missing reward or off-island site " + id)
			quit(1)
			return
		if not Echoes.nearby(site.at, flags) == id:
			push_error("ECHO_FAIL: missing interaction " + id)
			quit(1)
			return
		var result: Dictionary = Echoes.discover(flags, id)
		if result.is_empty() or not Echoes.discover(flags, id).is_empty() or Echoes.nearby(site.at, flags) != "":
			push_error("ECHO_FAIL: double collection " + id)
			quit(1)
			return
		seen[id] = true
		print("ECHO_PASS: recorded " + site.name)
	if Echoes.discovered(flags).size() != Echoes.SITES.size() or Echoes.discovered({"chests": []}).size() != 0:
		push_error("ECHO_FAIL: journal discovery is not private")
		quit(1)
		return
	for npc in Echoes.KEEPERS:
		if not seen.has(Echoes.KEEPERS[npc][0]) or Echoes.keeper_response(flags, npc).is_empty() or not Echoes.keeper_response({"chests": []}, npc).is_empty():
			push_error("ECHO_FAIL: keeper spoilers " + npc)
			quit(1)
			return
	print("ECHO_PASS: %d/%d secrets, one-time rewards, private field notes and keeper reactions" % [seen.size(), Echoes.SITES.size()])
	quit(0)
