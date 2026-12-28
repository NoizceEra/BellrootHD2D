extends SceneTree
## Thin-room interior enrichment: batch 1 smithy + bramble/sky/fen
## rootways, batch 2 lebellia_observatory/posthouse + perch/
## kitefen/zephyr, batch 3 store/brewery/mill/netmender/
## reedwatch_house/amber_seedbank, batch 4 throne/dewdrift/
## cloudbell/driftglass/moonweave_reading/silverwind_herbarium,
## batch 5 the six lodges, batch 6 the hinterland resident
## six, batch 7 the Lebellia civic six, batch 8 lebellia_hearth/
## guildhall/archive + guild + bellkeeper_cottage + sunleaf_tailor,
## batch 9 reeve + five bark caverns (seedroot_burrow/
## starweft_crypt/shellsong_grotto/bramble_archive/wickbun_nest),
## batch 10 remaining bark four (starweft_orrery/starpip_nest/
## shellsong_cistern/inknewt_nest) + academy trio
## (cloudgrove_academy/laboratory/scriptorium), batch 11
## Cloudgrove art-kit six (lapis_hearth/sage_house/
## forgotten_citadel/windwright_exchange/wind_festival/
## celestial_harbor), batch 12 next Cloudgrove art-kit six
## (aerie_commons/hanging_gardens/skyroot_archive/convocation/
## forbidden_library/proving), batch 13 last Cloudgrove
## art-kit three (eternal_palace/royal_aerie/grandmaster),
## batch 34 PLAN3 next tier five (smithy/perch/kitefen/
## zephyr/store, room gaps, +10; PLAN3 57/114),
## batch 33 PLAN3 next tier five (dewdrift/cloudbell/
## driftglass/moonweave/silverwind, inner flanks, +10;
## PLAN3 52/104), batch 32 PLAN3 last 10-GLB tier five (aerie/windwright/
## proving/library/palace, south corners, +10; PLAN3 47/94),
## batch 31 PLAN3 10-GLB tier five (lapis/sage/celestial/
## gardens/convocation, south corners, +10; PLAN3 42/84),
## batch 30 PLAN3 cloudgrove art-kit five (citadel/grandmaster/
## royal_aerie/skyroot_archive/wind_festival, inner north
## flanks, +10; PLAN3 37/74), batch 29 PLAN3 observatory/posthouse + six lodges
## (inner north flanks, +16; PLAN3 32/64), batch 28 PLAN3 Lebellia civic six (inner north flanks,
## +12; PLAN3 24/48), batch 27 PLAN3 hinterland four + reeve/sunleaf
## (oldroot/moonreed/shellsong/tideglass wall gaps, reeve
## NE/west, sunleaf south flanks, +12; PLAN3 18/36),
## batch 26 PLAN3 bark remainder + rootways (starweft_orrery/
## shellsong_cistern/inknewt_nest north flanks, bramble/sky/fen
## rootways south corners, +12; PLAN3 12/24),
## batch 25 third pass (PLAN3) on the bark six
## (seedroot_burrow/starweft_crypt/shellsong_grotto south
## corners, bramble_archive/wickbun_nest/starpip_nest north
## flanks, +12; PLAN3 6/12),
## batch 24 second pass on the last 11 rooms
## (lebellia_observatory/posthouse, perch, zephyr, guild,
## cloudgrove academy/laboratory/scriptorium/eternal_palace/
## royal_aerie/grandmaster, +22; PLAN2 complete 73/146),
## batch 23 second pass on the bark nine
## (seedroot_burrow/starweft_crypt/shellsong_grotto/
## bramble_archive/starweft_orrery/shellsong_cistern/
## wickbun_nest/starpip_nest/inknewt_nest, +18), batch 22
## second pass on Chimecross store/brewery/mill +
## bramble/sky/fen rootways (+12), batch 21 second pass on
## the Lebellia civic six
## (court/exchangehall/foundry/conservatory/embassyhall/
## freighthall, +12), batch 14 second pass (PLAN2) on the 5-GLB tier six
## (smithy/throne/netmender/cloudbell/forgotten_citadel/
## dewdrift, +12), batch 18 second pass on lodges
## amber/glass/ember/star/root + reeve (+12; lodge_marsh pair
## relocated off the lodge b3 north flanks), batch 15 second
## pass on the remaining
## 5-GLB tier five + kitefen (amber_seedbank/reedwatch_house/
## driftglass/moonweave_reading/silverwind_herbarium/kitefen,
## +12), each gain +2 second-instance area props (146, no
## new kit). Footprints (manifest size, yaw, scale) inside the
## 12x9 room and clear of entry corridor, entry/rest/inspect/
## chest/gather spots, root exits, and smithy forge/anvil/table.
## Also builds each room through Props.build and checks nodes,
## metas, shared vertex-colour material, shadow-off, colliders.
## Run: godot --headless --path . --script res://tools/thin_room_interior_placement_smoke.gd
const Rooms := preload("res://scripts/interiors.gd")
const Scenery := preload("res://scripts/scenery.gd")
const Props := preload("res://scripts/thin_room_interior_props.gd")

class WorldStub:
	extends Node3D
	var colliders := []
	func _collider(at: Vector3, size: Vector3) -> void:
		colliders.append([at, size])

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("THIN_ROOM_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var sizes := {}
	for kit in ["lebellia_civic_interiors_b2", "hinterland_interiors", "hinterland_interiors_b2", "cloudgrove_interiors", "cloudgrove_interiors_b2", "cloudgrove_interiors_b3", "cloudgrove_story", "lebellia_post", "chimecross_interiors", "wardrobe", "willowmere_interiors", "willowmere_interiors_b2", "cloudgrove_wave2", "cloudgrove_academy_interiors_b4", "hinterland_interiors_b3", "chimecross_interiors_b2", "lebellia_charter", "lebellia_archive", "chorling_habitats", "cloudgrove_interiors_b5", "chimecross_interiors_b3", "cloudgrove_interiors_b7", "cloudgrove_interiors_b8", "cloudgrove_interiors_b9", "lebellia_civic_interiors_b4"]:
		var f := FileAccess.open("res://art/models/%s/MANIFEST.json" % kit, FileAccess.READ)
		check(f != null, kit + " manifest readable")
		if f == null:
			continue
		for p in JSON.parse_string(f.get_as_text()).get("props", []):
			sizes[kit + "/" + p.id] = Vector2(p.size_m[0], p.size_m[2])
	check(Props.PLAN.size() == 73, "plan covers 73 thin rooms (%d)" % Props.PLAN.size())
	var total := 0
	for room in Props.PLAN:
		check(Rooms.LIST.has(room), room + " is a real room")
		check(Props.PLAN[room].size() == 2, room + " gains exactly 2 props")
		for row in Props.PLAN[room]:
			total += 1
			_check_row(room, row, sizes)
		_check_build(room)
	check(total == 146, "146 second-instance props (%d)" % total)
	check(Props.PLAN2.size() == 73, "plan2 covers 73 second-pass rooms (%d)" % Props.PLAN2.size())
	var total2 := 0
	for room in Props.PLAN2:
		check(Rooms.LIST.has(room), room + " plan2 is a real room")
		check(Props.PLAN.has(room), room + " plan2 room already in plan")
		check(Props.PLAN2[room].size() == 2, room + " plan2 gains exactly 2 props")
		for row in Props.PLAN2[room]:
			total2 += 1
			_check_row(room, row, sizes)
			for first in Props.PLAN[room]:
				check(Vector2(row[2], row[3]).distance_to(Vector2(first[2], first[3])) > 1.6,
					"%s in %s clear of plan prop %s" % [row[1], room, first[1]])
	check(total2 == 146, "146 second-pass props (%d)" % total2)
	check(Props.PLAN3.size() == 57, "plan3 covers 57 third-pass rooms (%d)" % Props.PLAN3.size())
	var total3 := 0
	for room in Props.PLAN3:
		check(Rooms.LIST.has(room), room + " plan3 is a real room")
		check(Props.PLAN.has(room), room + " plan3 room already in plan")
		check(Props.PLAN2.has(room), room + " plan3 room already in plan2")
		check(Props.PLAN3[room].size() == 2, room + " plan3 gains exactly 2 props")
		for row in Props.PLAN3[room]:
			total3 += 1
			_check_row(room, row, sizes)
			for earlier in Props.PLAN[room] + Props.PLAN2[room]:
				check(Vector2(row[2], row[3]).distance_to(Vector2(earlier[2], earlier[3])) > 1.6,
					"%s in %s clear of earlier prop %s" % [row[1], room, earlier[1]])
		check(Vector2(Props.PLAN3[room][0][2], Props.PLAN3[room][0][3]).distance_to(
			Vector2(Props.PLAN3[room][1][2], Props.PLAN3[room][1][3])) > 1.6,
			room + " plan3 pair apart")
	check(total3 == 114, "114 third-pass props (%d)" % total3)
	# Bark rooms return early in Interiors._room, before the shared
	# prop builds: lock the thin build inside that branch or the
	# nine bark rooms' props silently never spawn (batch 9 gap).
	var src := FileAccess.get_file_as_string("res://scripts/interiors.gd")
	var bark_at := src.find("if Bark.ROOMS.has(id):")
	var thin_at := src.find("thin_room_interior_props.gd\").build(world,id,c)", bark_at)
	var return_at := src.find("\t\treturn", bark_at)
	check(bark_at >= 0 and thin_at > bark_at and return_at > thin_at,
		"thin props wired into bark early-return branch")
	print("thin room interior placement smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)

func _check_row(room: String, row: Array, sizes: Dictionary) -> void:
	var key: String = row[0] + "/" + row[1]
	check(sizes.has(key), key + " in manifest")
	var scene := load("res://art/models/%s.glb" % key) as PackedScene
	check(scene != null, key + " GLB loads")
	var at := Vector2(row[2], row[3])
	var size: Vector2 = sizes.get(key, Vector2.ZERO) * row[5]
	if absf(sin(row[4])) > 0.5:
		size = Vector2(size.y, size.x)
	var half := size / 2.0
	check(absf(at.x) + half.x <= 6.05, "%s in %s inside x walls" % [key, room])
	check(at.y - half.y >= -4.55 and at.y + half.y <= 4.55,
		"%s in %s inside z walls" % [key, room])
	check(not _overlaps(at, half, Vector2(0, 2.9), Vector2(1.4, 1.6)),
		"%s in %s clear of entry corridor" % [key, room])
	var c := Rooms.centre(room)
	for spot in [Rooms.entry_spot(room), Rooms.rest_spot(room),
			Rooms.inspect_spot(room), Rooms.chest_spot(room),
			Rooms.gather_spot(room, 0), Rooms.gather_spot(room, 1)]:
		var local := Vector2(spot.x - c.x, spot.z - c.z)
		check(not _contains(at, half, local),
			"%s in %s clear of spot %s" % [key, room, str(local)])
	if room.ends_with("_rootway"):
		for exit_at in [Vector2(-3.7, 2.7), Vector2(3.7, 2.7), Vector2(0, 1.1)]:
			check(not _contains(at, half, exit_at),
				"%s in %s clear of root exit %s" % [key, room, str(exit_at)])
	if room == "smithy":
		for fixed in [Vector2(-3.8, -3.2), Vector2(-1.2, -1.2),
				Vector2(3.6, -1.6), Vector2(1, -0.6), Vector2(0.2, -3.85)]:
			check(not _contains(at, half, fixed),
				"%s in smithy clear of fixed %s" % [key, str(fixed)])
	if room.begins_with("lebellia_"):
		for fixed in [Vector2(0, -2.15), Vector2(-3.7, -1.9), Vector2(3.7, -1.9),
				Vector2(-3.9, 2.2), Vector2(-4.5, -3.9), Vector2(4.5, -3.9)]:
			check(not _contains(at, half, fixed),
				"%s in %s clear of civic fixed %s" % [key, room, str(fixed)])
	if room == "perch":
		for fixed in [Vector2(5.2, -0.6), Vector2(-4.6, 2.6), Vector2(2.6, 1.2),
				Vector2(-4.9, -3.0), Vector2(2.4, -0.6)]:
			check(not _contains(at, half, fixed),
				"%s in perch clear of fixed %s" % [key, str(fixed)])
	if room == "kitefen":
		for fixed in [Vector2(-5.0, 0.8), Vector2(5.2, 0.6), Vector2(-3.9, -1.8),
				Vector2(3.9, -1.8), Vector2(-3.6, 3.45), Vector2(3.6, 3.45)]:
			check(not _contains(at, half, fixed),
				"%s in kitefen clear of fixed %s" % [key, str(fixed)])
	if room == "zephyr":
		for fixed in [Vector2(-4.2, 2.4), Vector2(4.4, 2.3), Vector2(3.7, -1.7),
				Vector2(-3.7, -2.8), Vector2(-2.2, -2.8)]:
			check(not _contains(at, half, fixed),
				"%s in zephyr clear of fixed %s" % [key, str(fixed)])

	const FIXED := {
		"store": [Vector2(1.6, -1.4), Vector2(-1.9, -3.85), Vector2(-5.1, 0.6), Vector2(5.1, -0.7), Vector2(4.9, 1.8), Vector2(-4.8, -3.2)],
		"brewery": [Vector2(-3.8, -3.0), Vector2(-1.9, -3.0), Vector2(5.1, -1.6), Vector2(5.1, 0.2), Vector2(5.1, 2.0), Vector2(1.8, -3.95), Vector2(-5.1, 0.4), Vector2(-5.1, 2.9)],
		"mill": [Vector2(-3.4, -2.2), Vector2(4.2, -3.0), Vector2(4.4, -0.2), Vector2(-5.1, 0.9), Vector2(5.1, 2.9)],
		"netmender": [Vector2(-4.6, -3.0), Vector2(2.8, -1.2), Vector2(2.6, -3.85), Vector2(-3.4, -0.6), Vector2(-5.2, 2.2)],
		"reedwatch_house": [Vector2(-3.2, -3.8), Vector2(-5.25, 0.8), Vector2(4.3, 0.9), Vector2(0, -3.35), Vector2(-3.8, -1.5), Vector2(3.8, -1.5)],
		"amber_seedbank": [Vector2(-3.1, -3.8), Vector2(3.0, -3.75), Vector2(0, 0.2), Vector2(-4.8, 2.4), Vector2(4.8, 2.4), Vector2(-4.8, 0.2), Vector2(4.8, 0.2)],
		"throne": [Vector2(0, -3.2), Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-4.4, -2.6), Vector2(4.4, -2.6), Vector2(-4.4, 0.8), Vector2(4.4, 0.8)],
		"dewdrift": [Vector2(0, -3.6), Vector2(-3.2, -3.55), Vector2(3.2, -3.55), Vector2(-4.8, 2.4), Vector2(4.8, 2.4), Vector2(-4.8, 0.2), Vector2(4.8, 0.2)],
		"cloudbell": [Vector2(5.0, 1.2), Vector2(-5.1, 2.9), Vector2(5.1, 3.55), Vector2(-3.8, -1.5), Vector2(3.8, -1.5), Vector2(0, -3.35)],
		"driftglass": [Vector2(0, -3.6), Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-4.5, 1.2), Vector2(4.5, 1.2), Vector2(3, -3)],
		"moonweave_reading": [Vector2(0, -3.2), Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-4.5, 1.2), Vector2(4.5, 1.2), Vector2(3, -3)],
		"silverwind_herbarium": [Vector2(0, -3.5), Vector2(-3.2, -3.55), Vector2(3.2, -3.55), Vector2(-4.8, 2.4), Vector2(4.8, 2.4), Vector2(-4.8, 0.2), Vector2(4.8, 0.2)],
		"bramble_cabin": [Vector2(-5.15, 0.9), Vector2(5.05, -0.2), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(-3.55, 2.65), Vector2(3, 2.15), Vector2(-4.6, -3.0), Vector2(2.8, -1.2)],
		"clover_pavilion": [Vector2(-2.8, -3.65), Vector2(2.8, -3.7), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(-4.8, 2.4), Vector2(4.8, 2.4), Vector2(-3.55, 2.65), Vector2(3, 2.15)],
		"oldroot_shrine": [Vector2(-2.7, -3.65), Vector2(5.1, 3.0), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(3, -3), Vector2(-4.5, 1.2), Vector2(-3.55, 2.65), Vector2(0, -2.1)],
		"moonreed_hut": [Vector2(-5.15, 0.3), Vector2(5.05, 0.5), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(-3.9, -1.8), Vector2(3.9, -1.8), Vector2(-3.55, 2.65), Vector2(3, 2.15)],
		"shellsong_vault": [Vector2(-2.7, -3.6), Vector2(5.05, 2.9), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(3, -3), Vector2(-4.5, 1.2), Vector2(-3.55, 2.65), Vector2(0, -2.1)],
		"tideglass_lodge": [Vector2(-5.15, 0.9), Vector2(5.05, 0.2), Vector2(-3.25, 3.55), Vector2(3.25, 3.55), Vector2(-3.55, 2.65), Vector2(3, 2.15), Vector2(-4.6, -3.0), Vector2(2.8, -1.2)],
		"lebellia_observatory": [Vector2(-5.15, -3.3), Vector2(5.15, -3.3), Vector2(-5.15, -0.6), Vector2(5.15, -0.6), Vector2(-3.0, 3.7), Vector2(3.0, 3.7)],
		"lebellia_posthouse": [Vector2(-5.15, -2.95), Vector2(5.15, -2.95), Vector2(-5.15, -0.6), Vector2(5.15, -0.6), Vector2(-3.0, 3.7), Vector2(3.0, 3.7)],
		"lebellia_court": [Vector2(-5.1, 3.15), Vector2(5.1, 1.7), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-3.6, -2.8), Vector2(3.6, -2.8), Vector2(-3.6, -0.9), Vector2(3.6, -0.9), Vector2(-5.15, -3.3), Vector2(5.15, -3.3)],
		"lebellia_exchangehall": [Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-3.7, -1.9), Vector2(3.7, -1.9), Vector2(-4.5, 0.1), Vector2(4.5, 0.1), Vector2(-5.15, -3.3), Vector2(5.15, -3.3)],
		"lebellia_foundry": [Vector2(-5.1, 3.15), Vector2(5.1, 1.7), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-3.7, -2.8), Vector2(3.7, -1.8), Vector2(-5.15, -3.3), Vector2(5.15, -3.3)],
		"lebellia_conservatory": [Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-4.6, -2.8), Vector2(4.6, -2.8), Vector2(-4.6, -0.9), Vector2(4.6, -0.9), Vector2(-4.95, -3.95), Vector2(4.95, -3.95)],
		"lebellia_embassyhall": [Vector2(-5.1, 3.15), Vector2(5.1, 1.7), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-3.7, -1.9), Vector2(3.7, -1.9), Vector2(-5.15, -3.3), Vector2(5.15, -3.3)],
		"lebellia_freighthall": [Vector2(-5.1, 3.15), Vector2(5.1, 3.15), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-3.7, -1.9), Vector2(3.7, -1.9), Vector2(-4.5, -0.3), Vector2(4.5, -0.3), Vector2(-5.15, -3.3), Vector2(5.15, -3.3)],
		"lebellia_hearth": [Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(1.6, -3.85), Vector2(5.15, 1.2), Vector2(2.6, 1.2), Vector2(-4.9, -3.0)],
		"lebellia_guildhall": [Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-2.4, -3.85), Vector2(2.4, -3.85), Vector2(-3, -1.8), Vector2(3, -1.8)],
		"lebellia_archive": [Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-1.5, -3.85), Vector2(1.5, -3.85), Vector2(-4.5, -2.7), Vector2(3, -3)],
		"guild": [Vector2(0, -3.8), Vector2(0, 0.2), Vector2(-4.3, 0.6), Vector2(5.1, -0.2), Vector2(-3, -1.8), Vector2(3, -1.8)],
		"bellkeeper_cottage": [Vector2(-4.6, 3.4), Vector2(-2.5, 3.2), Vector2(3.0, 3.3), Vector2(-5.1, 0.7), Vector2(5.1, 0.9), Vector2(-4.6, -3.0)],
		"sunleaf_tailor": [Vector2(0, -3.95), Vector2(0, 0.3), Vector2(5.15, 0.9), Vector2(-5.1, 0.3), Vector2(-5.15, 2.55), Vector2(-3.9, -1.8), Vector2(3.9, -1.8)],
		"reeve": [Vector2(0, -0.2), Vector2(-5.2, 0.2), Vector2(5.2, -0.4), Vector2(-3.6, 3.4), Vector2(3.9, 3.1), Vector2(-4.6, -3.0), Vector2(2.8, -1.2)],
		"cloudgrove_academy": [Vector2(0, -2.5), Vector2(-2.6, -0.4), Vector2(2.6, -0.4), Vector2(-2.6, 1.5), Vector2(2.6, 1.5), Vector2(4.3, -2.6), Vector2(-4.5, -2.8), Vector2(4.7, -0.6), Vector2(4.65, 0.6), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-2.2, -3.2), Vector2(2.2, -3.2)],
		"cloudgrove_laboratory": [Vector2(-3.8, -2.6), Vector2(3.8, -2.6), Vector2(0, -3.1), Vector2(-4.8, 1.8), Vector2(4.8, 1.8), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-1.9, -3.2), Vector2(1.9, -3.2)],
		"cloudgrove_scriptorium": [Vector2(-3.5, -3.4), Vector2(3.5, -3.4), Vector2(-2.8, -0.8), Vector2(2.8, -0.8), Vector2(-2.8, 1.5), Vector2(2.8, 1.5), Vector2(-3.0, 3.7), Vector2(3.0, 3.7), Vector2(-1.35, -3.2), Vector2(1.35, -3.2)],
		"cloudgrove_lapis_hearth": [Vector2(-4, -2.5), Vector2(0, -2.8), Vector2(4, -2.8), Vector2(-4, 1.4), Vector2(4, 1.4)],
		"cloudgrove_sage_house": [Vector2(-4, -2.5), Vector2(0, -2.8), Vector2(4, -2.8), Vector2(-4, 1.4), Vector2(4, 1.4)],
		"cloudgrove_forgotten_citadel": [Vector2(3.8, -3.0), Vector2(3.8, -1.55), Vector2(-4.65, 2.7), Vector2(4.65, 2.7)],
		"cloudgrove_windwright_exchange": [Vector2(0, -2.8), Vector2(-3.7, -2.7), Vector2(3.7, -2.7), Vector2(3.7, -1.35), Vector2(-3.7, 1.3)],
		"cloudgrove_wind_festival": [Vector2(-4, -2.8), Vector2(3.8, -2.8), Vector2(0, -2.8), Vector2(-4, 1.4), Vector2(4, 1.4)],
		"cloudgrove_celestial_harbor": [Vector2(-4, -2.8), Vector2(4, -2.8), Vector2(0, -2.8), Vector2(-4, 1.4), Vector2(4, 1.4)],
		"cloudgrove_aerie_commons": [Vector2(0, -2.8), Vector2(-3.6, -2.6), Vector2(3.6, -2.6), Vector2(-3.6, 0.8), Vector2(3.6, 0.8)],
		"cloudgrove_hanging_gardens": [Vector2(-4, -2.8), Vector2(4, -2.8), Vector2(0, -2.8), Vector2(-4, 1.4), Vector2(4, 1.4)],
		"cloudgrove_skyroot_archive": [Vector2(-3.6, -2.8), Vector2(0, -2.8), Vector2(3.6, -2.8), Vector2(-3.6, -1.5), Vector2(0, -1.5), Vector2(3.6, -1.5), Vector2(-3.9, 0.65), Vector2(-3.9, 1.9), Vector2(4, 3.55), Vector2(4, 2.7)],
		"cloudgrove_convocation": [Vector2(-4.4, -3.2), Vector2(4.4, -3.2), Vector2(-3.2, 0.2), Vector2(3.2, 0.2), Vector2(0, -2.7)],
		"cloudgrove_forbidden_library": [Vector2(-3.7, -3.0), Vector2(3.7, -3.0), Vector2(-3.7, 0.1), Vector2(3.7, 0.1), Vector2(0, -3.3)],
		"cloudgrove_proving": [Vector2(0, -0.1), Vector2(0, -3.7), Vector2(-4.6, -2.9), Vector2(4.6, -2.9), Vector2(-4.6, 1.7), Vector2(4.6, 1.7), Vector2(3, -3.2), Vector2(3, -1.95), Vector2(-2.1, -1.3), Vector2(2.1, -1.3)],
		"cloudgrove_eternal_palace": [Vector2(0, -0.1), Vector2(0, -3.7), Vector2(-4.6, -2.9), Vector2(4.6, -2.9), Vector2(-4.6, 1.7), Vector2(4.6, 1.7), Vector2(3, -3.2), Vector2(-3, -3.3), Vector2(3, -1.95), Vector2(0, -0.8)],
		"cloudgrove_royal_aerie": [Vector2(-3.8, -2.3), Vector2(3.8, -2.3), Vector2(-4.8, 1.5), Vector2(4.8, 1.5), Vector2(-3.3, -4.2), Vector2(0, -4.2), Vector2(3.3, -4.2), Vector2(0, -2.8)],
		"cloudgrove_grandmaster": [Vector2(0, -0.1), Vector2(0, -3.7), Vector2(-4.6, -2.9), Vector2(4.6, -2.9), Vector2(-4.6, 1.7), Vector2(4.6, 1.7), Vector2(3, -3.2), Vector2(-4.9, -3.8), Vector2(-1.1, -3.8), Vector2(3, -1.95), Vector2(0, -0.8)],
	}
	var bark_fixed := [Vector2(0, -3.0), Vector2(-1.85, 1.0), Vector2(1.85, 1.0), Vector2(-3.7, 2.8), Vector2(3.7, 2.8), Vector2(-2.6, -1.6), Vector2(2.6, -1.6), Vector2(-4.4, -3.75), Vector2(4.4, -3.75), Vector2(-1.47, -3.75), Vector2(1.47, -3.75), Vector2(-4.65, 0), Vector2(4.65, 0), Vector2(3.3, -1.35)]
	if room in ["seedroot_burrow", "starweft_crypt", "shellsong_grotto"]:
		bark_fixed.append_array([Vector2(-4.65, 0), Vector2(4.65, 0), Vector2(-4.75, -3.3), Vector2(4.75, -3.3), Vector2(-4.75, -0.3), Vector2(4.75, -0.3), Vector2(-4.75, 2.1), Vector2(4.75, 2.1)])
	elif room in ["bramble_archive", "starweft_orrery", "shellsong_cistern"]:
		bark_fixed.append_array([Vector2(-4.4, -3.2), Vector2(4.4, -3.2), Vector2(-4.4, -1.8), Vector2(4.4, -1.8), Vector2(-4.4, 2.0), Vector2(4.4, 2.0)])
	elif room in ["wickbun_nest", "starpip_nest", "inknewt_nest"]:
		bark_fixed.append_array([Vector2(3.3, -1.35), Vector2(-4.0, -2.8), Vector2(4.0, -2.8), Vector2(-4.0, 1.0), Vector2(4.0, 1.0)])
	else:
		bark_fixed = []
	for fixed in bark_fixed:
		check(not _contains(at, half, fixed),
			"%s in %s clear of bark fixed %s" % [key, room, str(fixed)])
	if room.begins_with("lodge_"):
		for fixed in [Vector2(-4.9, -3.0), Vector2(0, -2.22), Vector2(0, -3.2), Vector2(2.6, 1.2), Vector2(-3.5, 3.55), Vector2(3.5, 3.55), Vector2(-3.6, -3.8), Vector2(3.6, -3.8)]:
			check(not _contains(at, half, fixed),
				"%s in %s clear of lodge fixed %s" % [key, room, str(fixed)])
	if FIXED.has(room):
		for fixed in FIXED[room]:
			check(not _contains(at, half, fixed),
				"%s in %s clear of fixed %s" % [key, room, str(fixed)])
	check(row[6] != Vector3.ZERO, key + " has a collider")

func _check_build(room: String) -> void:
	var world := WorldStub.new()
	root.add_child(world)
	Props.build(world, room, Rooms.centre(room))
	var rows: Array = []
	rows.append_array(Props.PLAN[room])
	if Props.PLAN2.has(room):
		rows.append_array(Props.PLAN2[room])
	if Props.PLAN3.has(room):
		rows.append_array(Props.PLAN3[room])
	for row in rows:
		var node := world.get_node_or_null("ThinRoomInterior_" + row[1]) as Node3D
		check(node != null, "%s built in %s" % [row[1], room])
		if node == null:
			continue
		check(node.get_meta("thin_room_interior_kind", "") == row[1], row[1] + " kind meta")
		check(node.get_meta("thin_room_interior_room", "") == room, row[1] + " room meta")
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(not meshes.is_empty(), row[1] + " has meshes")
		for mesh in meshes:
			check(mesh.material_override == Scenery.vertex_material(false),
				row[1] + " shared vertex material")
			check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				row[1] + " shadow off")
	check(world.get_child_count() == rows.size(), room + " builds exactly its %d props" % rows.size())
	check(world.colliders.size() == rows.size(), room + " collider count %d" % world.colliders.size())
	world.queue_free()

func _overlaps(at: Vector2, half: Vector2, other: Vector2, other_half: Vector2) -> bool:
	return absf(at.x - other.x) < half.x + other_half.x \
		and absf(at.y - other.y) < half.y + other_half.y

func _contains(at: Vector2, half: Vector2, point: Vector2) -> bool:
	return absf(point.x - at.x) <= half.x and absf(point.y - at.y) <= half.y
