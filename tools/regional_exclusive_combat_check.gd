extends RefCounted
## Runs from the same launcher people use, with the real scene and native skills.
const Items := preload("res://scripts/items.gd")
const Save := preload("res://scripts/save_store.gd")
const Pixel := preload("res://scripts/pixel.gd")
const Rules := preload("res://scripts/regional_exclusive_rules.gd")
var checks := 0
var failures := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("REGIONAL FAIL: " + msg)

func _frames(tree: SceneTree, n: int) -> void:
	for i in n:
		await tree.physics_frame

func _wind(tree: SceneTree, foe: Node3D) -> bool:
	foe.recover_time = 0.0
	foe.next_tell = 0.0
	for i in 20:
		if foe.winding > 0.0:
			return true
		await tree.physics_frame
	return false

func _test_point(game: Node, foe: Node3D, seek_hit: bool) -> Vector3:
	var ray: Vector3 = game.player.global_position - foe.home
	ray.y = 0.0
	if ray.length_squared() < .01:
		ray = Vector3.FORWARD
	ray = ray.normalized()
	var eye: Vector3 = foe.home + Vector3.UP * .48
	var omit: Array[RID] = [foe.get_rid(), game.player.get_rid()]
	for length in [1.75, 1.2, 2.25, 2.8]:
		for step in 24:
			var pos: Vector3 = foe.home + ray.rotated(Vector3.UP, float(step) * TAU / 24.0) * float(length)
			var q := PhysicsRayQueryParameters3D.create(eye, pos + Vector3.UP * .48, 1, omit)
			if not seek_hit and foe.profile.pattern == "storm_stripes":
				var offset: Vector3 = pos - foe.home
				var axis: Vector3 = foe.locked_axis
				if not Rules.hit(foe.quiet_shapes,Vector2(offset.dot(Vector3(axis.z,0,-axis.x)),offset.dot(axis))):
					continue
			if foe._inside_local_pocket(pos) and (seek_hit or not foe.footprint_contains(pos)) and foe.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				return pos
	return Vector3.INF

func run(tree: SceneTree, game: Node, foe: Node3D) -> bool:
	var p: Dictionary = foe.profile
	var id: String = foe.region_id
	var start: Vector3 = p.start
	var material: String = p.material
	check(foe.alive and foe.global_position == p.home, "actual live enemy in intended pocket")
	check(foe.sprite.texture is AtlasTexture and foe.visual_kind == id and foe.cell in [64, 128], "real production atlas loaded")
	check(not foe._inside_local_pocket(start), "launcher starts outside active pocket")
	check(Items.ITEMS.has(material) and Items.count(game.flags, material) == 0, "new catalog material initially absent")
	check(game.spawn_regional_exclusive_preview(id) == foe and game.spawn_regional_exclusive_preview("nonexistent")==null, "only one selected foe")
	var flags: Dictionary = game.flags.duplicate(true)
	var held_xp: int = game.player.xp
	for other: Node3D in game.enemies:
		if other != foe:
			other.process_mode = Node.PROCESS_MODE_DISABLED
	check(foe.take_damage(100000, "none", game.player) == 0.0 and foe.hp == foe.max_hp, "outside ranged damage cannot farm this foe")
	await _frames(tree, 2)
	var forward := _test_point(game, foe, true)
	if not forward.is_finite():
		check(false, "no valid open position near the foe")
		return _finish(id)
	game.dungeon._move(forward)
	var started := await _wind(tree, foe)
	check(started, "entering pocket raises a real tell")
	if not started:
		return _finish(id)
	var bearing: Vector3 = foe.locked_axis
	check(foe.facing == Pixel.dir_from(Vector2(bearing.x, bearing.z)), "sprite faces the locked footprint")
	check(is_instance_valid(foe.warning) and foe.warning.get_child_count() >= 2 and foe.footprint_contains(forward), "drawn warning is backed by hit polygons")
	check(foe.warning.global_basis.z.normalized().dot(bearing) > .999, "warning mesh orientation agrees with the damage axis")
	var side := Vector3(bearing.z, 0.0, -bearing.x)
	var half := float(p.half_width)
	match p.pattern:
		"burrow", "globe":
			check(is_equal_approx(foe.locked_mark, foe.home.distance_to(forward)), "disk centers on the pinned player mark")
			check(not foe.footprint_contains(foe.home + bearing * .20), "visual path to the spot is not an extra hazard")
		"dash":
			check(not foe.footprint_contains(forward + side * (half + .45)), "only the marked dash stripe can hit")
		"beats":
			check(not foe.footprint_contains(forward - side * half), "opposite drum flank is quiet")
		"root_fork":
			check(not foe.footprint_contains(forward + side * (half + .425)), "there is a safe channel between the two root lanes")
			check(foe.footprint_contains(forward + side * (half * 2.0 + .85)), "parallel root lane has a real damaging strip")
		"broken_ring":
			var opening: Vector3 = foe.home + bearing * 2.0
			check(not foe.footprint_contains(opening) and not foe.footprint_contains(foe.home - bearing * 2.0), "the broken ring has two open gates")
			check(not foe.footprint_contains(foe.home + bearing * .2), "stomp does not damage the quiet inner circle")
		"scatter":
			check(foe.locked_shapes.size() == 3, "three visually distinct landing tiles")
			check(not foe.footprint_contains(forward + side * (half+.18)), "standing in the gap between tiles is safe")
		"storm_stripes":
			check(not foe.quiet_shapes.is_empty(), "a real, in-pocket quiet stripe was drawn")
			for poly in foe.quiet_shapes:
				check(not Rules.hit(foe.locked_shapes,foe._footprint_center(poly)), "quiet stripe uses no damaging geometry")
		"ripples":
			check(foe.locked_shapes.size()==2 and not foe.decoy_spots.is_empty(), "two real ripples and at least one fading decoy")
			for pos in foe.decoy_spots:
				check(not Rules.hit(foe.locked_shapes,pos), "visually lighter ripple is a harmless decoy")
		"hedge_fan":
			check(foe.locked_shapes.size()==3, "three hedge bands rise within the fan")
			check(not foe.footprint_contains(foe.home + bearing.rotated(Vector3.UP,1.03)*1.7), "blank hedge fan segment stays safe")
		"vein_tracks":
			check(not foe.footprint_contains(foe.home + bearing*.23) and not foe.footprint_contains(forward+side*(half+.27)), "only the marked emergence seam can hit")
		"dust_funnel":
			check(not foe.footprint_contains(forward + side * (half*1.45)), "dust outside the fixed funnel cannot hit")
	var life: float = game.player.hp
	await _frames(tree, 12)
	check(game.player.hp >= life, "windup is non-damaging")
	if p.pattern == "beats":
		await tree.create_timer(float(p.windup) * .57).timeout
		check(foe.phase_ticks == 2 and foe.winding > 0.0 and game.player.hp >= life, "both count-in beats complete without dealing damage")
		await tree.create_timer(float(p.windup) * .48).timeout
	else:
		await tree.create_timer(float(p.windup) + .12).timeout
	check(game.player.hp < life, "staying in the visible footprint takes damage")
	check(foe.warning == null and foe.recover_time > 0.0, "hit cleans warning and grants a recovery window")
	game.player.hp = game.player.max_hp
	started = await _wind(tree, foe)
	check(started, "second real attack")
	if not started:
		return _finish(id)
	if p.pattern == "spokes":
		check(is_equal_approx(bearing.dot(foe.locked_axis), .5), "Sailwhorl alternates spokes into old gaps")
	var fixed_axis: Vector3 = foe.locked_axis
	var safe := _test_point(game, foe, false)
	if not safe.is_finite():
		check(false, "no safe, in-pocket dodge point")
		return _finish(id)
	game.dungeon._move(safe)
	life = game.player.hp
	await _frames(tree, 8)
	check(foe.locked_axis == fixed_axis and not foe.footprint_contains(safe), "committed aim never follows dodge")
	await tree.create_timer(float(p.windup) + .12).timeout
	check(game.player.hp >= life and foe.recover_time > 0.0, "sidestep avoids damage while preserving recovery window")
	var third := await _wind(tree, foe)
	check(third, "third locked tell")
	game.dungeon._move(start)
	life = game.player.hp
	await _frames(tree, 3)
	check(foe.warning == null and foe.winding == 0.0 and foe.target == null and game.player.hp >= life, "retreat cancels the tell without bleeding onto the route")
	game.dungeon._move(safe)
	game.target = foe
	var before: float = foe.hp
	var cast := bool(game.cast_slot(0))
	check(cast, "real player class skill accepted")
	await tree.create_timer(.50).timeout
	check(foe.hp < before, "real class hit lands from safe side")
	for i in 24:
		if not foe.alive:
			break
		game.player.mana = game.player.max_mana
		game.player.cooldowns[0] = 0.0
		game.target = foe
		game.cast_slot(0)
		await tree.create_timer(.40).timeout
	check(not foe.alive, "player defeats foe with class skills")
	check(Items.count(game.flags, material) == 1 and foe.has_meta("regional_rewarded"), "one and only one material awarded")
	var persisted := Save.read(game.save_path)
	check(int(persisted.get("flags", {}).get("bag", {}).get(material, 0)) == 1, "material saved in isolated profile")
	game._on_enemy_died(foe)
	check(Items.count(game.flags, material) == 1, "duplicate handler cannot reward twice")
	check(game.player.xp == held_xp and game.flags.quests == flags.quests and game.flags.testimonies == flags.testimonies and game.flags.kills == flags.kills and game.flags.warden == flags.warden, "quest, starter kill count, XP and story unchanged")
	return _finish(id)

func _finish(id: String) -> bool:
	print("REGIONAL_COMBAT %s: %d checks, %d failures" % [id, checks, failures])
	return failures == 0
