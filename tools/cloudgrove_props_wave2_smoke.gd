extends SceneTree
const Cloud := preload("res://scripts/cloudgrove.gd")
const Props := preload("res://scripts/cloudgrove_props_wave2.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Echoes := preload("res://scripts/sky_secrets.gd")
const SOUTH_MAX_H := 1.0
const BRIDGE_CLEAR := 1.6
const DOOR_CLEAR := 2.0
const MIN_GAP := 1.4
var checks := 0
var failures := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PROPS2_FAIL " + msg)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/models/cloudgrove_wave2/MANIFEST.json"))
	var info := {}
	for p in manifest.props:
		info[p.id] = p
	var doors := []
	for id in Rooms.LIST:
		doors.append(Rooms.LIST[id].door)
	for id in Echoes.SITES:
		doors.append(Echoes.SITES[id].at)
	var full := Props.placements(false)
	var lite := Props.placements(true)
	check(full.size() >= 40, "full has a meaningful number of pieces")
	check(lite.size() > 0 and lite.size() < full.size(), "lite is smaller than full")
	for i in full.size():
		var p: Dictionary = full[i]
		check(info.has(p.kind), "kind in manifest " + str(p.kind))
		if not info.has(p.kind):
			continue
		var size: Array = info[p.kind].size_m
		var k: float = float(Props.SCALE.get(p.kind, 1.0)); check(k >= 1.0 and k <= 1.5, "scale sane " + str(p.kind))
		var sx: float = float(size[0]) * k
		var sh: float = float(size[1]) * k
		var sz: float = float(size[2]) * k
		var hx := sx / 2.0
		var hz := sz / 2.0
		if absf(sin(p.yaw)) > .5:
			hx = sz / 2.0
			hz = sx / 2.0
		var wc: Vector3 = Cloud.CENTRE + p.local
		for c in [Vector2(0, 0), Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(-hx, hz), Vector2(hx, hz)]:
			check(Cloud.walkable(wc.x + c.x, wc.z + c.y), "footprint on land %s %s" % [p.kind, str(p.local)])
		var fp := Rect2(Vector2(p.local.x - hx, p.local.z - hz), Vector2(hx * 2.0, hz * 2.0))
		for b in Cloud.BRIDGES:
			check(not fp.intersects(Rect2(b.position - Vector2(BRIDGE_CLEAR, BRIDGE_CLEAR), b.size + Vector2(BRIDGE_CLEAR, BRIDGE_CLEAR) * 2.0)), "clear of bridge mouth %s isle%d %s %s" % [p.kind, p.island, p.edge, str(p.local)])
		if p.edge == "S":
			check(sh <= SOUTH_MAX_H, "south rim stays low %s h=%.2f" % [p.kind, sh])
		for d in doors:
			check(Vector2(wc.x, wc.z).distance_to(Vector2(d.x, d.z)) >= DOOR_CLEAR, "clear of door/site %s %s" % [p.kind, str(p.local)])
		for j in range(i + 1, full.size()):
			var q: Dictionary = full[j]
			if q.island == p.island:
				check(Vector2(p.local.x, p.local.z).distance_to(Vector2(q.local.x, q.local.z)) >= MIN_GAP, "pieces not stacked %s/%s" % [p.kind, q.kind])
	for is_lite in [false, true]:
		var host := Node3D.new()
		root.add_child(host)
		Props.dress(host, Cloud.CENTRE, Cloud.BRIDGES, is_lite)
		check(host.get_child_count() == 1, "one wrapper node")
		var wrap := host.get_child(0)
		var total := 0
		for n in wrap.get_children():
			check(n is MultiMeshInstance3D, "only multimeshes")
			if n is MultiMeshInstance3D:
				total += (n as MultiMeshInstance3D).multimesh.instance_count
				check((n as MultiMeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "no shadows")
		check(total == (lite.size() if is_lite else full.size()), "instance count matches plan lite=%s" % str(is_lite))
		check(wrap.get_child_count() > 10, "patch streaming splits kinds into bands: %d" % wrap.get_child_count())
		for n in wrap.get_children():
			var mmn := n as MultiMeshInstance3D
			check(mmn.visibility_range_end >= 58.0, "band patch culled " + str(n.name))
			check(mmn.visibility_range_end_margin == 6.0, "band patch margin " + str(n.name))
		check(host.find_children("*", "CollisionObject3D", true, false).is_empty(), "no collision")
		check(host.find_children("*", "Light3D", true, false).is_empty(), "no lights")
		host.free()
	print("PROPS2_SMOKE %d checks; %d failures; full=%d lite=%d" % [checks, failures, full.size(), lite.size()])
	quit(0 if failures == 0 else 1)
