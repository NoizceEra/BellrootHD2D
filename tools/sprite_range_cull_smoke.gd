extends SceneTree
## Actor Sprite3D range-cull + empty-plate smoke (wave 42 slice B).
## Before: ~27 resident Sprite3D with no visibility_range_end in the
## dressed world (all 8 wild Chorlings on desktop, ambient Citizen/
## Worker/festival/domestic-court actors), chorling sprites casting
## double-sided at 24-50 m (5/3/5 per census spot), and empty enemy
## nameplates / town quest marks submitting draws for no glyphs
## (9/4 empty plates in-frustum at orchard/roots).
## After: SpriteCull.sweep (main after game setup + region_stream on
## streamed builds) ranges un-authored sprites 48+2 (28+4 Lite)
## and, QA 2026-12-21, clamps authored 58+6 sprites to 28+4 on
## Lite (gardener/merchant/resident/murmur drew to 64 m); synthetic
## probes force both branches, census follows Lite.on(),
## chorlings use the 24 m enemy shadow profile, and plates/marks are
## visible only with text. Authored ranges and keep_far_sprite hold.
## Wave 44: world-root sprites were the last family casting at
## 24-50 m (chimecross_ecosystem willow_resident sprites kept the
## authored cast_shadow=ON, Elder Wren double-sided at any range;
## 2 orchard / 5 roots census casters). Residents + villager now use
## the same 24 m profile; locked below at both census spots.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . -s tools/sprite_range_cull_smoke.gd
const Main = preload("res://main.tscn")
const SpriteCull = preload("res://scripts/sprite_cull.gd")
const Lite = preload("res://scripts/lite.gd")
const WillowResident = preload("res://scripts/willow_resident.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("SPRITE_CULL_FAIL " + label)
		print("FAIL ", label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Synthetic classes.
	var host := Node3D.new()
	root.add_child(host)
	var plain := Sprite3D.new()
	host.add_child(plain)
	var anim := AnimatedSprite3D.new()
	host.add_child(anim)
	var authored := Sprite3D.new()
	authored.visibility_range_end = 9.0
	authored.visibility_range_end_margin = 1.5
	host.add_child(authored)
	var exempt := Sprite3D.new()
	exempt.set_meta("keep_far_sprite", true)
	host.add_child(exempt)
	var authored_far := Sprite3D.new()
	authored_far.visibility_range_end = 58.0
	authored_far.visibility_range_end_margin = 6.0
	host.add_child(authored_far)
	var exempt_far := Sprite3D.new()
	exempt_far.visibility_range_end = 58.0
	exempt_far.visibility_range_end_margin = 6.0
	exempt_far.set_meta("keep_far_sprite", true)
	host.add_child(exempt_far)
	var nested_host := Node3D.new()
	host.add_child(nested_host)
	var nested := Sprite3D.new()
	nested_host.add_child(nested)
	var result: Dictionary = SpriteCull.sweep(host, 0)
	check(int(result.seen) == 7, "sweep sees 7 sprites, got %s" % result.seen)
	check(int(result.ranged) == 3, "sweep ranges 3 sprites, got %s" % result.ranged)
	check(int(result.clamped) == 1, "desktop sweep clamps authored_far, got %s" % result.clamped)
	check(int(result.exempt) == 2, "sweep exempts 2 sprites, got %s" % result.exempt)
	check(plain.visibility_range_end > 0.0 and plain.visibility_range_end_margin > 0.0,
		"plain sprite ranged, got %s+%s" % [plain.visibility_range_end, plain.visibility_range_end_margin])
	check(anim.visibility_range_end == plain.visibility_range_end, "animated sprite ranged alike")
	check(nested.visibility_range_end == plain.visibility_range_end, "nested sprite ranged")
	check(authored.visibility_range_end == 9.0 and authored.visibility_range_end_margin == 1.5,
		"authored range untouched")
	check(exempt.visibility_range_end == 0.0, "keep_far_sprite exemption untouched")
	check(plain.visibility_range_end == 48.0
		and plain.visibility_range_end_margin == 2.0,
		"desktop plain sprite ranges 48+2 (QA draw ceilings)")
	check(authored_far.visibility_range_end == 48.0
		and authored_far.visibility_range_end_margin == 2.0,
		"desktop authored 58+6 clamps 48+2")
	var again: Dictionary = SpriteCull.sweep(host, 0)
	check(int(again.ranged) == 0, "second sweep is a no-op")
	# Lite branch: plain/anim/nested + authored 58+6 clamp to 28+4,
	# tight authored and both exemptions untouched.
	var lite_result: Dictionary = SpriteCull.sweep(host, 1)
	check(int(lite_result.clamped) == 4,
		"lite sweep clamps 4 sprites, got %s" % lite_result.clamped)
	check(plain.visibility_range_end == 28.0
		and plain.visibility_range_end_margin == 2.0,
		"lite plain sprite clamps 28+2 (desktop margin tighter)")
	check(authored_far.visibility_range_end == 28.0
		and authored_far.visibility_range_end_margin == 2.0,
		"lite authored 48+2 clamps 28+2 (margin never loosens)")
	check(authored.visibility_range_end == 9.0
		and authored.visibility_range_end_margin == 1.5,
		"lite tight authored range untouched")
	check(exempt_far.visibility_range_end == 58.0
		and exempt.visibility_range_end == 0.0,
		"lite keep_far_sprite exemptions untouched")
	var lite_again: Dictionary = SpriteCull.sweep(host, 1)
	check(int(lite_again.ranged) == 0 and int(lite_again.clamped) == 0,
		"second lite sweep is a no-op")
	host.queue_free()

	# Synthetic resident shadow profile (wave 44): far residents drop
	# out of the shadow pass even though animation early-returns
	# beyond 25 m; near residents keep double-sided grounding.
	var resident = WillowResident.new()
	root.add_child(resident)
	var fake_player := Node3D.new()
	root.add_child(fake_player)
	resident.player = fake_player
	resident.sheet_id = "sage"
	resident.anchor = Vector3.ZERO
	fake_player.global_position = Vector3(40, 0, 0)
	resident._process(0.016)
	check(resident.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"resident at 40 m does not cast, got %d" % resident.cast_shadow)
	fake_player.global_position = Vector3(10, 0, 0)
	resident._process(0.016)
	check(resident.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"resident at 10 m casts double-sided, got %d" % resident.cast_shadow)
	fake_player.global_position = Vector3(20, 0, 0)
	resident._process(0.016)
	check(resident.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"resident at exactly 20 m keeps casting")
	fake_player.global_position = Vector3(20.5, 0, 0)
	resident._process(0.016)
	check(resident.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"resident past 20 m stops casting")
	resident.queue_free()
	fake_player.queue_free()

	# Dressed world census.
	var main = Main.instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	var sprites: Array = main.find_children("*", "Sprite3D", true, false)
	sprites.append_array(main.find_children("*", "AnimatedSprite3D", true, false))
	check(sprites.size() >= 200, "dressed world has >=200 actor sprites, got %d" % sprites.size())
	var unculled := 0
	var chorling_ranged := 0
	for node in sprites:
		var s := node as GeometryInstance3D
		# Transient FX sprites spawn after the sweep, near the player.
		var parent := s.get_parent()
		var transient: bool = parent != null and parent.get_script() != null \
			and str(parent.get_script().resource_path).ends_with("pixelfx.gd")
		if s.visibility_range_end <= 0.0 and not s.has_meta("keep_far_sprite") and not transient:
			unculled += 1
		if parent != null and parent.get_script() != null \
				and str(parent.get_script().resource_path).ends_with("chorling.gd") \
				and s.visibility_range_end > 0.0:
			chorling_ranged += 1
	check(unculled == 0, "no unculled actor Sprite3D after sweep, got %d" % unculled)
	check(chorling_ranged >= 8, "wild chorling sprites ranged, got %d" % chorling_ranged)
	if Lite.on():
		var over_lite_cap := 0
		for node in sprites:
			var s := node as GeometryInstance3D
			var parent := s.get_parent()
			var transient: bool = parent != null and parent.get_script() != null \
				and str(parent.get_script().resource_path).ends_with("pixelfx.gd")
			if not transient and not s.has_meta("keep_far_sprite") \
					and s.visibility_range_end \
						+ s.visibility_range_end_margin > 32.001:
				over_lite_cap += 1
		check(over_lite_cap == 0,
			"lite no sprite past 28+4 cap, got %d" % over_lite_cap)

	# Empty plates/marks must not be visible (no draw for no glyphs).
	var labels: Array = main.find_children("*", "Label3D", true, false)
	var empty_visible := 0
	var plate_count := 0
	for node in labels:
		var l := node as Label3D
		var parent := l.get_parent()
		if parent == null or parent.get_script() == null:
			continue
		var script := str(parent.get_script().resource_path)
		if script.ends_with("enemy.gd") or script.ends_with("regional_exclusive_foe.gd"):
			plate_count += 1
			if l.visible and l.text.is_empty():
				empty_visible += 1
	check(plate_count >= 100, "enemy plates resident, got %d" % plate_count)
	check(empty_visible == 0, "no visible empty enemy plate, got %d" % empty_visible)

	# Wave 44 lock: no world-root Sprite3D casts at 24-50 m at either
	# census spot (was 2 orchard / 5 roots), and residents exist to
	# be locked (a vacuous pass would hide a placer regression).
	var resident_count := 0
	for node in sprites:
		if node.get_script() != null and str(node.get_script().resource_path).ends_with("willow_resident.gd"):
			resident_count += 1
	check(resident_count >= 4, "willow residents resident, got %d" % resident_count)
	for spot in [Vector3(20, 0, 1.5), Vector3(20, 0, 34.5)]:
		main.player.global_position = spot
		for i in 10:
			await process_frame
		var far_casters := 0
		for node in main.find_children("*", "Sprite3D", true, false):
			var s := node as Sprite3D
			if s.get_parent() != main or not s.is_visible_in_tree():
				continue
			var dist := Vector2(s.global_position.x - spot.x, s.global_position.z - spot.z).length()
			if dist > 24.0 and dist < 50.0 and s.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				far_casters += 1
		check(far_casters == 0, "no world-root sprite caster 24-50 m at %s, got %d" % [spot, far_casters])
	print("sprite_range_cull_smoke: %d checks, %d failures (sprites=%d chorling_ranged=%d plates=%d)" \
		% [checks, failures, sprites.size(), chorling_ranged, plate_count])
	quit(1 if failures > 0 else 0)
