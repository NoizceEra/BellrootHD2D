## Automated checks, run with:  godot --path . -- --selftest

const Data := preload("res://scripts/data.gd")
const Skills := preload("res://scripts/skills.gd")
const Weather := preload("res://scripts/weather.gd")

var world: Node3D
var game: Node
var fails := 0

func check(ok: bool, what: String) -> void:
	fails += 0 if ok else 1
	print("PASS " if ok else "FAIL ", what)

## Test-only: get_region() cannot read compressed Images. Decode a private
## copy once, validate the exact atlas grid and then inspect all 120 frames.
## Never mutate an imported texture or treat a failed pixel read as visible.
static func atlas_frame_coverage(image: Image, expected_tile: int = 0) -> Dictionary:
	var result := {"ok": false, "why": "", "checked": 0, "blank": [], "opaque": [],
		"compressed": false, "tile": 0}
	if image == null or image.is_empty():
		result.why = "missing or empty image"
		return result
	var w := image.get_width()
	var h := image.get_height()
	var tile := floori(float(h) / 8.0)
	result.tile = tile
	if tile <= 0 or h != tile * 8 or w != tile * 15 or (expected_tile > 0 and tile != expected_tile):
		result.why = "invalid 15-column/8-direction atlas dimensions: %dx%d" % [w, h]
		return result
	var decoded := image
	result.compressed = image.is_compressed()
	if result.compressed:
		decoded = image.duplicate() as Image
		if decoded == null:
			result.why = "could not make a private decode copy"
			return result
		var decode_error := decoded.decompress()
		if decode_error != OK or decoded.is_compressed():
			result.why = "image decompression failed: %s" % error_string(decode_error)
			return result
	if decoded.is_empty() or decoded.get_size() != Vector2i(w, h):
		result.why = "decoded image missing or resized"
		return result
	for dir in 8:
		for col in 15:
			var coord := Vector2i(col, dir)
			var frame := decoded.get_region(Rect2i(coord * tile, Vector2i(tile, tile)))
			if frame == null or frame.is_empty() or frame.get_size() != Vector2i(tile, tile):
				result.why = "invalid image read for frame %s" % str(coord)
				return result
			result.checked += 1
			if frame.is_invisible() or not frame.get_used_rect().has_area():
				result.blank.append(coord)
			elif frame.detect_alpha() == Image.ALPHA_NONE:
				# These are transparent sprite sheets: an entirely opaque tile
				# is also corrupt, even if every pixel would appear visible.
				result.opaque.append(coord)
	result.ok = result.checked == 120 and result.blank.is_empty() and result.opaque.is_empty()
	result.why = "ok" if result.ok else "frames lack a visible sprite or transparent background"
	return result

static func atlas_texture_coverage(sheet: Texture2D, expected_tile: int = 0) -> Dictionary:
	if sheet == null:
		return atlas_frame_coverage(null, expected_tile)
	var image := sheet.get_image()
	var result := atlas_frame_coverage(image, expected_tile)
	if image != null and image.get_size() != Vector2i(sheet.get_width(), sheet.get_height()):
		result.ok = false
		result.why = "texture dimensions differ from sampled image"
	return result

func check_atlas(path: String, id: String, expected_tile: int = 0) -> void:
	var sheet: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path, "Texture2D") else null
	var coverage := atlas_texture_coverage(sheet, expected_tile)
	if not coverage.ok:
		print("ATLAS_COVERAGE_DETAIL ", path, " ", coverage)
	check(coverage.ok, "%s sheet has all 120 frames" % id)

func wait(seconds: float) -> void:
	await world.get_tree().create_timer(seconds).timeout

func walk(from: Vector3, input: Vector2, seconds: float) -> Vector3:
	var p: Node = game.player
	p.position = from
	p.forced_input = input
	for i in int(seconds * Engine.physics_ticks_per_second):
		await world.get_tree().physics_frame
	p.forced_input = Vector2.ZERO
	return p.position

func frames(count: int) -> void:
	for i in count:
		await world.get_tree().process_frame

## Player auto-run/follow cancel rules run in _physics_process. Headless
## process frames may outrun physics, causing the known-red #846/#849
## flake. The physics_frame signal fires before callbacks; count+1
## signals guarantees count completed ticks. Both external #856 and
## draft QA use this same contract, with the stronger nearby actor test.
func physics_steps(count: int) -> void:
	for i in range(count+1):
		await world.get_tree().physics_frame

func party_follow_checks() -> void:
	var p: Node = game.player
	var presence: Node = game.shared_presence
	var peer_id := "__selftest_follow_peer"
	# A visual fixture only, never create or replace a hosted peer.
	var isolated: bool = is_instance_valid(presence) and presence.endpoint.is_empty() and not presence.connected and not presence.connecting and not presence.peers.has(peer_id)
	check(isolated,"follow fixture owns an unused offline peer id")
	if not isolated:
		return
	check(not game.input_locked() and not game.chat_typing() and p.alive and p.forced_input == Vector2.ZERO and p.manual_input() == Vector2.ZERO, "follow fixture has unlocked hands-off input")
	check(p.toggle_follow(peer_id, "Alice").begins_with("Following Alice"), "follow starts with a plain notice")
	check(p.follow_id == peer_id, "follow remembers the member")
	check(p.toggle_follow(peer_id, "Alice").begins_with("Stopped following"), "follow toggles off on the same member")
	p.toggle_follow(peer_id, "Alice")
	await physics_steps(3)
	check(p.follow_id == "" and p.follow_name == "", "follow ends when the member is not nearby")
	# The previous smoke targeted a nonexistent actor again, so _follow_input
	# could have cleared the latch even if the manual-input branch broke.
	var actor := preload("res://scripts/online_visual.gd").new()
	actor.presence_only = true
	actor.configure("Alice","bellstaff")
	presence.add_child(actor)
	actor.apply_snapshot({"x":p.global_position.x+1.0,"z":p.global_position.z})
	presence.peers[peer_id]=actor
	p.toggle_follow(peer_id,"Alice")
	await physics_steps(3)
	check(p.follow_id == peer_id and p.follow_name == "Alice", "nearby follow persists with no manual input")
	p.touch_input = Vector2.LEFT
	check(p.manual_input()==Vector2.LEFT and not game.input_locked() and not game.chat_typing(), "follow cancellation exercises manual touch, not a blocked panel")
	await physics_steps(3)
	check(p.follow_id == "" and p.follow_name == "" and is_instance_valid(actor) and presence.peers.get(peer_id)==actor and p.global_position.distance_to(actor.target_position)<5.0, "manual input cancels follow while the same peer is still nearby")
	p.touch_input = Vector2.ZERO
	p.stop_follow()
	presence.peers.erase(peer_id)
	actor.queue_free()
	await frames(1)

func pad_button(button: JoyButton) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await frames(2)

func pad_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	await frames(2)

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	await frames(2)

func gamepad_checks() -> void:
	var p: Node = game.player
	var hud: Node = game.hud
	var pad: Node = game.gamepad
	var win: Node = hud.windows
	hud.close_menus()
	var accept := InputEventJoypadButton.new()
	accept.button_index = JOY_BUTTON_A
	accept.pressed = true
	check(InputMap.event_is_action(accept, "ui_accept"), "controller A confirms in menus")

	p.position = Vector3(0, 0, 2)
	await pad_axis(JOY_AXIS_LEFT_X, 0.15)
	check(pad.move() == Vector2.ZERO, "stick drift stays inside the deadzone")
	await pad_axis(JOY_AXIS_LEFT_X, 1.0)
	await wait(0.4)
	await pad_axis(JOY_AXIS_LEFT_X, 0.0)
	check(p.position.x > 0.8 and pad.pad_active, "left stick walks the frog")
	p.position = Vector3(0, 0, 2)
	await key(KEY_D, true)
	await wait(0.4)
	await key(KEY_D, false)
	check(p.position.x > 0.8 and not pad.pad_active, "keyboard still walks and takes the hints back")

	p.position = game.villager.position + Vector3(0, 0, 1.0)
	p.dodge_cd = 0.0
	await pad_button(JOY_BUTTON_B)
	check(p.dodge_cd > 0.0, "controller B dodges")
	await wait(0.4)
	p.position = game.villager.position + Vector3(0, 0, 1.0)
	await frames(2)
	check(hud.prompt.text.begins_with("(A)"), "the interact prompt names the controller button")
	await pad_button(JOY_BUTTON_A)
	check(hud.dialog_panel.visible, "controller A talks")
	check(world.get_viewport().gui_get_focus_owner() == hud.dialog_continue, "a dialog focuses Continue")
	await pad_button(JOY_BUTTON_A)
	check(not hud.dialog_panel.visible, "controller A closes the dialog")

	await pad_button(JOY_BUTTON_BACK)
	var focus: Control = world.get_viewport().gui_get_focus_owner()
	check(win.visible and win.mode == "bag" and focus != null and win.is_ancestor_of(focus), "View opens the bag with a focused button")
	await pad_button(JOY_BUTTON_RIGHT_SHOULDER)
	check(win.mode != "bag" or not win.visible, "RB turns the menu page")
	await pad_button(JOY_BUTTON_B)
	if hud.skill_panel.visible or win.visible or hud.bigmap.visible:
		await pad_button(JOY_BUTTON_BACK)
	check(not win.visible and not hud.skill_panel.visible and not hud.bigmap.visible, "the controller closes menus")

	await pad_button(JOY_BUTTON_START)
	focus = world.get_viewport().gui_get_focus_owner()
	check(hud.pause_menu.visible and focus != null and hud.pause_menu.is_ancestor_of(focus), "Start pauses with a focused button")
	await pad_button(JOY_BUTTON_DPAD_DOWN)
	check(world.get_viewport().gui_get_focus_owner() != focus, "the d-pad moves menu focus")
	await pad_button(JOY_BUTTON_START)
	check(not hud.pause_menu.visible and not world.get_tree().paused, "Start resumes")

	var foe: Node = game.enemies[0]
	var mode: int = foe.process_mode
	var home: Vector3 = foe.global_position
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.reset()
	foe.global_position = p.global_position + Vector3(1.2, 0, 0)
	game.target = foe
	foe.target = p
	check(hud.target_of_line(foe) == "Hunting you", "target frame says when the foe is hunting you")
	foe.target = null
	check(hud.target_of_line(foe) == "Not hunting anyone yet", "target frame says when the foe hunts nobody")
	foe.target = p
	p.mana = p.max_mana
	p.cooldowns[0] = 0.0
	await pad_button(JOY_BUTTON_X)
	check(p.cooldowns[0] > 0.0, "controller X casts the first skill")
	check(hud.target_of.text == "Hunting you", "target-of-target line shows in the frame")
	await wait(0.5)
	foe.reset()
	foe.global_position = home
	foe.process_mode = mode
	game.target = null
	await key(KEY_SHIFT, true)
	await key(KEY_SHIFT, false)

func combat_feel_checks() -> void:
	var Feel = preload("res://scripts/camera_feel.gd")
	var smooth := true
	var moved := 0.0
	var last: Vector2 = Feel.offset(0.0, 0.5)
	for i in range(1, 120):
		var at: Vector2 = Feel.offset(i / 60.0, 0.5)
		smooth = smooth and at.distance_to(last) < 0.2 and at.length() < 0.5
		moved += at.distance_to(last)
		last = at
	check(smooth and moved > 0.5, "screen shake moves smoothly and stays small")
	check(Feel.offset(1.0, 0.1).length() < Feel.offset(1.0, 0.5).length() and Feel.offset(1.0, 0.0) == Vector2.ZERO, "shake scales with trauma and ends at rest")
	var p: Node = game.player
	var foe: Node = game.enemies[0]
	var mode: int = foe.process_mode
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.reset()
	p.tick_statuses(1.0)
	foe.tick_statuses(1.0)
	foe.take_damage(1.0, "none", p)
	check(foe.hold > 0.0 and p.hold > 0.0 and foe.hold < 0.1 and is_equal_approx(Engine.time_scale, 1.0), "a hit briefly holds both poses without slowing time")
	check(not foe.pose_held() and foe.pose_held(), "the struck pose is drawn once, then held")
	foe.tick_statuses(0.1)
	p.tick_statuses(0.1)
	check(foe.hold == 0.0 and not foe.pose_held(), "the hit pause ends on its own")
	foe.take_damage(1.0, "none", p)
	check(foe.hold == 0.0, "rapid hits cannot chain the pause")
	foe.tick_statuses(1.0)
	p.tick_statuses(1.0)
	foe.take_damage(1.0, "none")
	check(foe.hold == 0.0, "damage over time does not pause")
	game.options.reduced_motion = true
	foe.tick_statuses(1.0)
	foe.take_damage(1.0, "none", p)
	game.trauma = 0.0
	game.shake(0.5)
	check(foe.hold == 0.0 and game.trauma == 0.0, "reduced motion turns off hit pause and shake")
	game.options.reduced_motion = false
	foe.reset()
	foe.process_mode = mode

func audio_checks() -> void:
	var sfx: Node = game.sfx
	var Settings = preload("res://scripts/audio_settings.gd")
	check(sfx.BUSES.all(func(bus): return AudioServer.get_bus_index(bus) > 0 and AudioServer.get_bus_send(AudioServer.get_bus_index(bus)) == &"Master"), "music, ambience and effects have their own buses")
	check(sfx.music.bus == &"Music" and sfx.settlement_ambience.bus == &"Ambience" and sfx.steps.bus == &"SFX" and sfx.players.all(func(a): return a.bus == &"SFX"), "every voice is routed to its bus")
	var saved: Dictionary = game.options.duplicate()
	var level := func(bus: String) -> float: return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)))
	sfx.duck = 1.0
	game.options.music_volume = 0.5
	game.options.sfx_volume = 0.0
	game.options.ambience_volume = 1.0
	game.apply_options()
	check(is_equal_approx(level.call("Music"), 0.5) and is_equal_approx(level.call("Ambience"), 1.0) and AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "each slider drives only its own bus")
	game.options.sfx_volume = 1.0
	game.apply_options()
	sfx.play("level")
	for i in 30:
		sfx.update_duck(1.0 / 60.0)
	check(level.call("Music") < 0.3 and level.call("Ambience") < 0.6 and is_equal_approx(level.call("SFX"), 1.0), "a fanfare ducks music and ambience but not effects")
	for i in 300:
		sfx.update_duck(1.0 / 60.0)
	check(is_equal_approx(sfx.duck, sfx.duck_target()) and sfx.stinger_time == 0.0, "the mix recovers after the cue")
	var file := OS.get_environment("BELLROOT_QA_SAVE_ROOT").path_join("audio_roundtrip.cfg")
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty():
		file = "user://audio_roundtrip.cfg"
	var out := {"volume": 0.35, "music": false, "music_volume": 0.25, "ambience_volume": 0.5, "sfx_volume": 0.75, "ui_sounds": false}
	var back := {"volume": 1.0, "music": true, "shake": true}
	check(Settings.write(out, file), "sound settings can be written")
	Settings.read_into(back, file)
	check(back.volume == 0.35 and back.music == false and back.music_volume == 0.25 and back.ambience_volume == 0.5 and back.sfx_volume == 0.75 and back.ui_sounds == false and back.shake == true, "sound settings survive a round trip without touching other options")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	game.options = saved
	game.apply_options()

func progression_depth_checks() -> void:
	var Paths = preload("res://scripts/paths.gd")
	var Items = preload("res://scripts/items.gd")
	var Encounters = preload("res://scripts/dungeon_encounters.gd")
	var Lodges = preload("res://scripts/lodge_life.gd")
	var Interiors = preload("res://scripts/interiors.gd")
	var Cloud = preload("res://scripts/cloudgrove.gd")
	var branched := 0
	var unlocked_ok := true
	for cls: String in Paths.LIST:
		for first in Paths.LIST[cls]:
			var first_build := {"attrs": {first.attr: 45}}
			unlocked_ok = Paths.take(cls, first_build, 16, first.id) and Paths.earned_skills(cls, first_build).size() == 4 and unlocked_ok
			for later in first.then:
				var branch: Dictionary = first_build.duplicate(true)
				branch.attrs[later.attr] = 45
				unlocked_ok = not Paths.meets(cls, branch, 39, later.id) and Paths.take(cls, branch, 40, later.id) and Paths.earned_skills(cls, branch).size() == 8 and unlocked_ok
				branched += 1
	check(unlocked_ok and branched == 30, "both advancements grant four skills on all 30 complete class paths")
	var plans := {}
	for floor_no in range(1, 9):
		var plan: Dictionary = Encounters.make_plan("belfry", floor_no, ["imp", "golem", "bat", "beetle", "wisp"], 7)
		plans[plan.profile] = true
	check(plans.size() == 4, "Belfry rotates four different encounter formations")
	check(Encounters.contains("runes", Vector3.ZERO, Vector3.ONE) and not Encounters.contains("runes", Vector3.ZERO, Vector3(5, 0, 0)), "dungeon telegraphs define dodgeable safe space")
	var p: Node = game.player
	p.global_position = Items.NPCS.tansy.at
	Items.add(game.flags, "w_staff1", 1)
	var raw_yield: Dictionary = Items.salvage_yield("w_staff1")
	var counts := {}
	for id in raw_yield:
		counts[id] = Items.count(game.flags, id)
	var staff_before: int = Items.count(game.flags, "w_staff1")
	var saved_gear: Dictionary = game.flags.gear.duplicate(true)
	game.hud.windows.open("salvage", "tansy")
	var salvaged: bool = game.town.dismantle("w_staff1")
	var correct := salvaged and not raw_yield.is_empty() and Items.count(game.flags, "w_staff1") == staff_before - 1
	for id in raw_yield:
		correct = correct and Items.count(game.flags, id) == counts[id] + raw_yield[id]
	check(correct and game.flags.gear == saved_gear, "forge dismantling consumes only a spare and returns exactly the previewed materials")
	game.hud.windows.close()
	var resin: Array = Items.RECIPES.filter(func(recipe): return recipe[1] == "ember_resin")[0]
	for id in resin[3]:
		Items.add(game.flags, id, resin[3][id])
		counts[id] = Items.count(game.flags, id)
	var resin_before: int = Items.count(game.flags, "ember_resin")
	game.flags.coins += resin[4]
	p.global_position = Items.NPCS.puddle.at
	var brewed: bool = game.town.craft(resin)
	for id in resin[3]:
		brewed = brewed and Items.count(game.flags, id) == counts[id] - int(resin[3][id])
	check(brewed and Items.count(game.flags, "ember_resin") == resin_before + int(resin[2]), "brewing turns monster drops into a refined material")
	var lodge := "lodge_marsh"
	p.global_position = Interiors.counter_spot(lodge)
	check(Lodges.LODGES.size() == 6 and Interiors.active_lodge_counter(game) == lodge, "all six lodges have counters and the Marsh lodge counter is reachable")
	game.interact()
	check(game.hud.windows.visible and game.hud.windows.mode == "lodge", "talking to a lodge keeper opens the real service panel")
	game.flags.erase(Lodges.DONE_KEY)
	Items.add(game.flags, "bark", 3)
	check(Lodges.fulfill(game, lodge) and not Lodges.fulfill(game, lodge), "regional lodge commissions pay once")
	game.hud.windows.close()
	var sky: Vector3 = Cloud.CENTRE
	check(Cloud.walkable(sky.x + 27.0, sky.z - 46.0) and Cloud.walkable(sky.x + 28.0, sky.z - 61.0) and not Cloud.walkable(sky.x + 23.0, sky.z - 46.0), "Cloudgrove's Galecrest Verge has a walkable bridge with safe edges")


func chapter_one_checks() -> void:
	var C1 = preload("res://scripts/chapter_one.gd")
	var SP = preload("res://scripts/story_pages.gd")
	var f: Dictionary = game.flags
	var done_before = f.done
	var chorus_before = f.chorus
	var chests_before: Array = f.chests.duplicate()
	var pos_before: Vector3 = game.player.global_position
	f.done = false
	game.player.global_position = C1.PEEK
	check(C1.prompt(game) == "", "the hedge gap stays closed until the rain returns")
	f.done = true
	check(C1.prompt(game).contains("gap"), "the hedge gap opens once the rain has returned")
	check(C1.interact(game) and SP.seen(f, "ch1_gap"), "looking through the gap records the beat")
	game.player.global_position = Vector3(0, 0, 5)
	check(C1.prompt(game) == "" and not C1.interact(game), "no gap prompt away from the hedge")
	var art_ok := true
	for id in SP.STORIES:
		for pg in SP.STORIES[id].pages:
			art_ok = art_ok and ResourceLoader.exists(String(pg.art)) and String(pg.text).length() > 60 and ResourceLoader.exists(String(pg.get("voice", "")))
	check(art_ok, "every Chapter I picture-book page has art and copy")
	f.chorus = true
	check(C1.drawer_ready(f) and C1.drawer_choice(f) == -1, "Wren's drawer is ready after the four bells")
	check(C1.choose_drawer(game, 1) and C1.drawer_choice(f) == 1, "the drawer choice is saved")
	check(not C1.choose_drawer(game, 0) and C1.drawer_choice(f) == 1, "only one drawer answer is kept")
	check(C1.echo(f).contains("sorry") and not C1.drawer_ready(f), "Wren remembers the answer and the scene does not repeat")
	game.sfx.play("rain_bell")
	check(game.sfx.players.is_empty() or game.sfx.streams.has("rain_bell"), "the crooked Rain Bell has its own sound")
	f.done = done_before
	f.chorus = chorus_before
	f.chests = chests_before
	game.player.global_position = pos_before

func field_wardrobe_checks() -> void:
	var Wardrobe = preload("res://scripts/field_wardrobe.gd")
	var Compositor = preload("res://scripts/look.gd")
	game.new_game("bellstaff")
	check(game.wren_call_left > 0.0, "a new journey leaves the village free to explore before Wren calls")
	check(game.tick_wren_call(100.0) and game.wren_call_left < 0.0, "Wren calls once after the wait")
	check(not game.tick_wren_call(100.0), "Wren does not call twice")
	var windows: Node = game.hud.windows
	windows.open("wardrobe")
	var original_gear: Dictionary = game.flags.gear.duplicate(true)
	var original_stats := [game.player.max_hp, game.player.max_mana]
	check(Wardrobe.read(game.flags.look).values().all(func(key): return key == ""), "old looks have empty Field Styles")
	windows.field_preset("Weeping Roots")
	windows.wear_field("face", "brass-spectacles")
	windows.wear_field("mouth", "grass-blade")
	windows.wear_field("head", "hollow-harvest")
	var decorated: Dictionary = Wardrobe.read(game.flags.look)
	check(decorated.top == "reedmantle" and decorated.pants == "reed-trousers" and decorated.feet == "mudstep-boots" and decorated.staff == "tidebell-staff", "Field Styles preset equips four independent layers")
	check(game.flags.gear == original_gear and [game.player.max_hp, game.player.max_mana] == original_stats, "Field Styles are cosmetic")
	var closed: Image = Compositor.compose(game.player.look_id(), 1, 5)
	windows.wear_field("face", "")
	windows.wear_field("mouth", "")
	check(closed.get_data() == Compositor.compose(game.player.look_id(), 1, 5).get_data(), "closed headwear conceals face and mouth sprite layers")
	windows.wear_field("face", "brass-spectacles")
	windows.wear_field("mouth", "grass-blade")
	game.flags.look = {}
	check(game.load_game() and Wardrobe.read(game.flags.look) == decorated, "Field Styles autosave and survive reload")
	windows.wear_field("head", "")
	var open_face: Image = Compositor.compose(game.player.look_id(), 1, 5)
	windows.wear_field("mouth", "")
	check(open_face.get_data() != Compositor.compose(game.player.look_id(), 1, 5).get_data(), "removing the helmet reveals saved mouth art")
	var pieces := 0
	var sheets_ok := true
	for slot: String in Wardrobe.SLOTS:
		for key: String in Wardrobe.OPTIONS[slot]:
			pieces += 1
			for pose: String in ([Compositor.POSES[Wardrobe.WEAPON_FAMILIES[key]]] if slot == "staff" else ["cast", "heavy", "melee", "shoot"]):
				var stem := ("res://art/heritage_wardrobe/" if key in Wardrobe.HERITAGE else ("res://art/renaissance_wardrobe/" if key in Wardrobe.RENAISSANCE else "res://art/field_wardrobe/"))+"%s_%s" % [pose,key]
				sheets_ok = sheets_ok and ResourceLoader.exists(stem + ".png") and ResourceLoader.exists(stem + "_d.png")
	# Four existing Lebellia Watch pieces raised the covered catalog from 83 to 87.
	check(pieces == 87 and sheets_ok, "all 87 Field Styles have color-depth sheets for their weapon poses")
	for skin in ["moonfire-staff","sunleaf-blade","moonweave-bow","amber-maul","silver-reedhook","lotus-oracle-staff","briar-rapier","galevine-hook","shellforge-hammer","thornsong-bow","starbloom-scepter","amberglass-sword","reedharvest-hook","bellfoundry-maul","silverwing-bow"]:
		var family: String=Wardrobe.WEAPON_FAMILIES[skin]
		var custom: Dictionary={}
		Wardrobe.set_slot(custom,"staff",skin)
		check(Wardrobe.encode(custom,family).ends_with(skin) and Wardrobe.encode(custom,"lance").is_empty(),"Weapon family filter: "+skin)
		var plain: Image=Compositor.compose("look:robe0.none."+family+"0",0,0)
		var styled: Image=Compositor.compose("look:robe0.none."+family+"0|"+Wardrobe.encode(custom,family),0,0)
		check(plain.get_data()!=styled.get_data(),"Weapon skin changes rendered pixels: "+skin)
	var Rooms=preload("res://scripts/interiors.gd")
	var ItemData=preload("res://scripts/items.gd")
	for room in ["sunleaf_tailor","moonweave_reading","reedwatch_house","amber_seedbank"]:
		var npc_id: String=room+"_keeper"
		check(Rooms.at(Rooms.entry_spot(room))==room and Rooms.INSCRIPTIONS.has(room),"New room and readable lore: "+room)
		check(Rooms.at(ItemData.NPCS[npc_id].at)==room and game.town.sprites.has(npc_id),"New resident instantiated: "+room)
		game.player.global_position=Rooms.LIST[room].door
		check(Rooms.action(game)==["enter",room],"New door interaction: "+room)
		game.player.global_position=Rooms.inspect_spot(room)
		var lore_action: String = "academy_research" if room == "moonweave_reading" else "inspect"
		check(Rooms.action(game)==[lore_action,room] and not Rooms.prompt(game).is_empty(),"New lore interaction: "+room)
		game.player.global_position=Rooms.entry_spot(room)
		check(Rooms.action(game)==["leave",room],"New room exit interaction: "+room)
	game.player.global_position=Vector3(.6,0,1.8)

	for ensemble in ["Pealwood Keeper","Starweave Pilgrim","Fogwarden","Amber Artisan","Moonweave Traveler","Rosewood Sentinel"]:
		windows.field_preset(ensemble)
		var appearance: String = game.player.look_id()
		check(appearance.contains("|") and not Compositor.compose(appearance,0,0).is_empty(), "Regional ensemble composes: "+ensemble)
		check(game.flags.gear == original_gear and [game.player.max_hp,game.player.max_mana] == original_stats, "Regional ensemble is cosmetic: "+ensemble)

	windows.field_preset("")
	check(not game.flags.look.has(Wardrobe.KEY), "clearing Field Styles preserves the classic look store")
	windows.close()


func chimecross_checks() -> void:
	var Items = preload("res://scripts/items.gd")
	var Bank = preload("res://scripts/bank.gd")
	var Profiles = preload("res://scripts/chorling_profiles.gd")
	game.flags.bank = {}
	game.flags.bank_chimes = 0
	game.flags.chorlings = []
	game.flags.companion = ""
	game.player.refresh_stats()
	var p: Node = game.player
	var town: Node = game.town
	var windows: Node = game.hud.windows
	var start: Vector3 = town.npc_position("market-runner")
	var moved := false
	for i in 8:
		await wait(0.5)
		moved = moved or town.npc_position("market-runner").distance_to(start) > 0.6
	check(moved, "Chimecross pedestrians walk a real route")
	var at: Vector3 = town.npc_position("market-runner")
	p.global_position = at
	check(town.interact() and windows.visible and windows.npc == "market-runner", "walking NPC can be greeted at its current position")
	await wait(1.0)
	check(windows.visible and town.npc_position("market-runner").distance_to(at) < 0.06, "townsfolk stop to talk")
	windows.close()
	var resumed := false
	for i in 10:
		await wait(0.5)
		resumed = resumed or town.npc_position("market-runner").distance_to(at) > 0.3
	check(resumed, "townsfolk resume their route after a conversation")
	check(town.npc_position("ledger") == Items.NPCS.ledger.at, "the banker remains at the counter")
	p.global_position = Items.NPCS.ledger.at
	check(town.interact() and windows.npc == "ledger", "Ledger gives access to the personal item bank")
	windows.open("bank", "ledger")
	var wallet: int = game.flags.coins
	var old_bark: int = Items.count(game.flags, "bark")
	Items.add(game.flags, "bark", 7)
	check(Bank.deposit(game.flags, "bark", 4) and Bank.stored(game.flags, "bark") == 4 and Items.count(game.flags, "bark") == old_bark + 3, "bank deposit transfers a stack without loss")
	check(not Bank.withdraw(game.flags, "bark", 9) and Bank.stored(game.flags, "bark") == 4, "bank rejects impossible transfers atomically")
	game.save_game()
	game.flags.bank = {}
	check(game.load_game() and Bank.stored(game.flags, "bark") == 4, "personal bank persists across reloads")
	check(Bank.withdraw(game.flags, "bark", 2) and Bank.stored(game.flags, "bark") == 2 and Items.count(game.flags, "bark") == old_bark + 5 and game.flags.coins == wallet, "bank withdrawal restores items without changing Chimes")
	check(Bank.deposit_chimes(game.flags, 7) and Bank.chimes_stored(game.flags) == 7 and game.flags.coins == wallet - 7, "Chimes can be deposited without taking an item slot")
	check(not Bank.withdraw_chimes(game.flags, 8) and Bank.chimes_stored(game.flags) == 7, "Chimes cannot be overdrawn")
	game.save_game()
	game.flags.bank_chimes = 0
	check(game.load_game() and Bank.chimes_stored(game.flags) == 7, "stored Chimes survive reload")
	check(Bank.withdraw_chimes(game.flags, 7) and game.flags.coins == wallet and Bank.chimes_stored(game.flags) == 0, "withdrawing Chimes conserves the full balance")
	windows.close()
	p.global_position = Items.NPCS["reed-tamer"].at
	check(town.interact() and windows.npc == "reed-tamer", "Reed is reachable in Chimecross")
	windows.open("tamer", "reed-tamer")
	var skills := {}
	var pros := {}
	for id: String in Data.CHORLINGS:
		var card: Dictionary = Profiles.info(id)
		skills[card.skill] = true
		pros[card.passive] = true
	check(skills.size() == Data.CHORLINGS.size() and pros.size() == skills.size(), "every Chorling has a distinct named skill and passive")
	check(not game.select_chorling("drizzlet"), "the tamer does not grant an unbefriended Chorling")
	game.flags.chorlings = ["mossbell", "puffernote"]
	var hp_base: float = p.max_hp
	check(game.select_chorling("mossbell") and p.max_hp > hp_base, "Mossbell grants a real maximum-health passive")
	check(game.select_chorling("puffernote") and is_equal_approx(game.chorling_speed(), 1.2), "Puffernote grants its movement passive")
	game.flags.companion = ""
	check(game.load_game() and game.flags.companion == "puffernote", "active companion persists across reloads")
	check(game.select_chorling("") and is_equal_approx(game.chorling_speed(), 1.0), "dismissing a companion withdraws its passive")
	windows.close()


func run() -> void:
	world.region_stream.eager=true
	world.region_stream.ensure("cloudgrove")
	for id in preload("res://scripts/zones.gd").DUNGEONS:
		world.region_stream.ensure("dungeon:"+id)
	var qa_save_root := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	game.save_path = qa_save_root.path_join("progression_test_save.json") if not qa_save_root.is_empty() else "user://test_save.json"
	game.new_game("bellstaff")
	var p: Node = game.player
	for e in game.enemies:
		e.process_mode = Node.PROCESS_MODE_DISABLED
	check((await walk(Vector3(0, 0, 2), Vector2.RIGHT, 0.5)).x > 1.5, "walks on open ground")
	check((await walk(Vector3(-2.6, 0, -3.5), Vector2.UP, 2.0)).z > -5.2, "house blocks")
	check((await walk(Vector3(-1.6, 0, 1.5), Vector2.UP, 2.0)).z > -0.4, "bell post blocks")
	check((await walk(Vector3(5.0, 0, -1.0), Vector2.RIGHT, 2.0)).x < 6.5, "stream blocks")
	check((await walk(Vector3(5.0, 0, 1.2), Vector2.RIGHT, 3.0)).x > 14.0, "bridge leads into the orchard")
	check((await walk(Vector3(2.8, 0, 8.0), Vector2.RIGHT, 1.0)).x < 4.6, "Chimecross wall blocks movement outside an open gate")
	check((await walk(Vector3(5.0, 0, -36), Vector2.RIGHT, 2.0)).x > 9.0, "northern bridge crosses the stream")
	check((await walk(Vector3(5.0, 0, 36), Vector2.RIGHT, 2.0)).x > 9.0, "southern bridge crosses the stream")
	check((await walk(Vector3(22, 0, -16), Vector2.UP, 2.5)).z < -22.0, "road leads north into the Fogwood")
	check((await walk(Vector3(22, 0, 16), Vector2.DOWN, 2.5)).z > 22.0, "road leads south into the Weeping Roots")
	check((await walk(Vector3(72, 0, -36), Vector2.RIGHT, 2.0)).x > 77.0, "road leads east to the Storm Crown")
	check((await walk(Vector3(0, 0, 47), Vector2.DOWN, 2.0)).z < 49.8, "map edge blocks")
	check((await walk(Vector3(5.0, 0, 20), Vector2.RIGHT, 1.5)).x < 6.5, "raised bough blocks the shortcut")
	check((await walk(Vector3(40, 0, 1.2), Vector2.RIGHT, 1.5)).x < 41.8, "tower gate is shut")

	var places := {"Chimecross": Vector3(0, 0, 0), "Orchard Boughs": Vector3(20, 0, 0), "Weeping Roots": Vector3(30, 0, 35),
		"Fogwood": Vector3(30, 0, -35), "Rimeshelf": Vector3(-8, 0, -35), "Storm Crown": Vector3(90, 0, 0), "Bell Tower": Vector3(55, 0, 0)}
	var expected := {"Chimecross": "clear", "Orchard Boughs": "wind", "Weeping Roots": "rain", "Fogwood": "fog", "Rimeshelf": "frost", "Storm Crown": "storm", "Bell Tower": "drought"}
	for zone in places:
		check(game.zone_at(places[zone]) == zone and Weather.at(places[zone], false) == expected[zone], "%s has %s weather" % [zone, expected[zone]])
	check(Weather.at(places["Bell Tower"], true) == "rain" and Weather.at(places["Chimecross"], true) == "rain", "rain returns once the Warden falls")
	check(Weather.damage_mult("rain", "fire") < 1.0 and Weather.damage_mult("storm", "lightning") > 1.0, "rain damps fire and feeds lightning")
	await walk(Vector3(30, 0, 35), Vector2.ZERO, 0.2)
	check(world.weather_now == "rain" and world.rain.emitting, "walking into the Weeping Roots starts the rain")
	await walk(Vector3(-8, 0, -35), Vector2.ZERO, 0.2)
	check(world.weather_now == "frost" and world.snow.emitting and not world.rain.emitting, "the Rimeshelf snows")

	var vectors := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(1, -1), Vector2(0, -1), Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1)]
	check(range(8).all(func(i): return Pixel.dir_from(vectors[i]) == i), "8 directions resolve")
	await walk(Vector3(0, 0, 2), Vector2(1, 1).normalized(), 0.2)
	check(p.facing == 1, "diagonal input faces south-east")

	for id in ["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]:
		check_atlas("res://art/heroes/%s.png" % id, id, 80)
	p.attack_pose = 0.36
	p.animate(0.0, false)
	check((p.sprite.texture as AtlasTexture).region.position.x == 800.0, "attack starts on its wind-up frame")
	p.attack_pose = 0.0

	# every ability of every class, against a passive dummy
	for kind in Data.ENEMIES:
		check_atlas("res://art/enemies/%s.png" % kind, kind)
	var far: Array = game.enemies.filter(func(e): return e.global_position.x > 80.0)
	check(far.size() > 0 and far[0].level == 8, "far regions have higher level enemies")

	var dummy: Node = game.enemies[0]
	for id in Data.CLASSES:
		game.choose_class(id)
		for i in 4:
			var a: Dictionary = Data.CLASSES[id].abilities[i]
			p.global_position = Vector3(-2, 0, 10)
			dummy.reset()
			dummy.max_hp = 1000.0
			dummy.hp = 1000.0
			dummy.global_position = Vector3(0.0 if a.kind in ["strike", "nova", "resonance"] else 1.5, 0, 10)
			game.target = dummy
			p.mana = p.max_mana
			p.cooldowns[i] = 0.0
			p.hp = p.max_hp - 60.0
			p.shield = 0.0
			p.facing = 2 if a.kind == "leap" else 6
			var ok: bool = game.cast_slot(i)
			await wait(1.6)
			match a.kind:
				"heal", "party_heal": ok = ok and p.hp > p.max_hp - 45.0
				"shield", "party_shield": ok = ok and p.shield > 0.0
				"dash": ok = ok and p.global_position.x < -4.0
				_: ok = ok and dummy.hp < 1000.0
			check(ok, "%s: %s" % [id, a.name])

	for id in Data.CLASSES:
		game.choose_class(id)
		p.level = 8
		p.refresh_stats()
		for extra in ["4", "5"]:
			var a: Dictionary = Skills.base(id, extra)
			for e in game.enemies:
				e.reset()
			p.global_position = Vector3(-2, 0, 10)
			dummy.reset()
			dummy.max_hp = 1000.0
			dummy.hp = 1000.0
			dummy.global_position = Vector3(0.0 if a.kind in ["strike", "nova", "resonance"] else 1.5, 0, 10)
			game.target = dummy
			var slotted: bool = game.change_build(func(): return Skills.equip(p.build(), p.level, extra, 0))
			p.cooldowns[0] = 0.0
			p.mana = p.max_mana
			p.hp = p.max_hp - 60.0
			p.shield = 0.0
			p.facing = 6
			var ok: bool = slotted and game.cast_slot(0)
			await wait(1.6)
			match a.kind:
				"heal": ok = ok and p.hp > p.max_hp - 45.0
				"shield", "party_shield": ok = ok and p.shield > 0.0
				"dash": ok = ok and p.global_position.x < -4.0
				_: ok = ok and dummy.hp < 1000.0
			check(ok, "%s: %s" % [id, a.name])
		p.level = 1

	# build rules
	game.new_game("bellstaff")
	check(Skills.points(p.build(), p.level) == 1, "one skill point at level 1")
	check(not Skills.equip(p.build(), 1, "4", 0), "extra ability locked at level 1")
	check(not Skills.set_mod(p.build(), 1, "bellstaff", "0", "heavy"), "modifiers locked at level 1")
	p.level = 12
	p.refresh_stats()
	var base_hp: float = p.max_hp
	var plain: Dictionary = p.ability(0)
	check(game.change_build(func(): return Skills.rank_up(p.build(), p.level, "0")) and p.ability(0).dmg > plain.dmg and p.ability(0).cd < plain.cd, "rank raises damage and lowers cooldown")
	check(game.change_build(func(): return Skills.set_mod(p.build(), p.level, "bellstaff", "0", "heavy")) and p.ability(0).dmg > plain.dmg * 1.6, "heavy modifier applies")
	check(not Skills.set_mod(p.build(), p.level, "bellstaff", "0", "wide"), "bolt rejects an area modifier")
	check(not Skills.add_talent(p.build(), p.level, "ward"), "tier two talent needs path points")
	for i in 3:
		game.change_build(func(): return Skills.add_talent(p.build(), p.level, "vigor"))
	check(p.max_hp > base_hp * 1.25, "vigor raises health")
	game.change_build(func(): return Skills.add_talent(p.build(), p.level, "ward"))
	game.change_build(func(): return Skills.add_talent(p.build(), p.level, "second_wind"))
	p.hp = 100.0
	p.shield = 0.0
	p.take_damage(50, "none")
	check(is_equal_approx(p.hp, 53.0), "ward reduces damage taken")
	p.take_damage(99999, "none")
	check(p.alive and p.hp > 0.0, "second wind survives a killing blow")
	check(Skills.points(p.build(), p.level) == 12 - Skills.spent(p.build()), "points are accounted for")
	while Skills.points(p.build(), p.level) > 0:
		if not (Skills.add_talent(p.build(), p.level, "power") or Skills.add_talent(p.build(), p.level, "focus") or Skills.add_talent(p.build(), p.level, "precision") or Skills.add_talent(p.build(), p.level, "haste")):
			break
	check(Skills.points(p.build(), p.level) == 0 and not Skills.rank_up(p.build(), p.level, "1"), "cannot overspend")
	game.change_build(func(): return Skills.equip(p.build(), p.level, "4", 1))
	game.save_game()
	var saved: Dictionary = p.build().duplicate(true)
	game.new_game("windhook")
	check(game.load_game() and p.build().loadout == saved.loadout and Skills.spent(p.build()) == Skills.spent(saved) and p.ability(0).mod == "heavy", "build survives save and load")
	check(game.respec() and Skills.spent(p.build()) == 0 and p.build().loadout[1] == "4", "respec refunds points and keeps loadout")
	p.level = Skills.LEVEL_CAP
	p.gain_xp(100000)
	check(p.level == Skills.LEVEL_CAP, "level cap holds")

	# modifiers change what happens in the world
	game.new_game("hammer")
	p.level = 6
	p.refresh_stats()
	var a_foe: Node = game.enemies[0]
	var b_foe: Node = game.enemies[1]
	for e in [a_foe, b_foe]:
		e.reset()
		e.max_hp = 1000.0
		e.hp = 1000.0
	p.global_position = Vector3(-2, 0, 10)
	a_foe.global_position = Vector3(-0.5, 0, 10)
	b_foe.global_position = Vector3(-0.5, 0, 11.2)
	game.change_build(func(): return Skills.set_mod(p.build(), p.level, "hammer", "0", "cleave"))
	game.target = a_foe
	p.cooldowns[0] = 0.0
	game.cast_slot(0)
	await wait(0.2)
	check(a_foe.hp < 1000.0 and b_foe.hp < 1000.0, "cleave hits the foe beside the target")

	# waystones
	game.new_game("bellstaff")
	check(not game.has_method("travel"), "no fast travel from the map")
	p.global_position = game.WAYSTONES["Rimeshelf"] + Vector3(0, 0, 1.5)
	await wait(0.2)
	check("Rimeshelf" in game.waystones, "standing at a waystone unlocks it")
	var lotte: Vector3 = load("res://scripts/items.gd").NPCS.hopper.at
	game.flags.coins = 500
	check(not game.ferry("Rimeshelf"), "no travel without standing by the wayfarer")
	for e in game.enemies:
		e.reset()
	p.global_position = lotte + Vector3(0, 0, 1.0)
	check(game.town.nearby() == "hopper" and game.ferry_stops() == ["Rimeshelf"], "wayfarer offers only visited waystones")
	check(not game.ferry("Emberdeep"), "unvisited waystone refused")
	game.flags.coins = 0
	check(not game.ferry("Rimeshelf") and p.global_position.distance_to(lotte) < 2.0, "travel needs the fee")
	game.flags.coins = 500
	var fee: int = game.ferry_fee("Rimeshelf")
	check(game.ferry("Rimeshelf") and p.global_position.z < -25.0 and game.flags.coins == 500 - fee, "paying the wayfarer travels and takes the fee")
	for e in game.enemies:
		e.reset()

	dummy.reset()
	dummy.global_position = Vector3(0, 0, 10)
	p.global_position = Vector3(-2, 0, 10)
	dummy.weak = "ice"
	dummy.element = "fire"
	check(is_equal_approx(dummy.take_damage(10, "ice"), 16.0), "weakness x1.6")
	check(is_equal_approx(dummy.take_damage(10, "fire"), 5.0), "same element resisted")
	dummy.apply_status("freeze", 3.0)
	check(is_equal_approx(dummy.take_damage(10, "earth"), 15.0) and not dummy.has_status("freeze"), "frozen foe shatters")
	p.shield = 30.0
	p.hp = p.max_hp
	p.take_damage(20, "none")
	check(p.hp == p.max_hp and p.shield == 10.0, "shield absorbs")

	# party, quest chain, save and load
	game.new_game("bellstaff")
	# Backlog #52: no frog-calling recruits in the square any more;
	# the one companion slot belongs to the five species friends,
	# each gated on their ask-to-walk promise.
	check(game.allies.size() == Data.COMPANIONS.size() and game.allies.all(func(a): return a.class_id in Data.COMPANIONS), "allies are the five species companions only")
	check(game.party_count() == 0, "companion slot starts open")
	game.flags.chests.append("orra_ask_promised")
	game.flags["lebellia_intro_seen"] = true
	game.flags["chimecross_intro_seen"] = true
	game.flags["cloudgrove_intro_seen"] = true
	for a in game.allies:
		if a.class_id == "orra":
			p.global_position = a.global_position
			game.interact()
			game.hud.dialog_panel.visible = false
	check(game.party_count() == Data.PARTY_SIZE, "party capped at %d" % Data.PARTY_SIZE)
	var use := func(id: String):
		p.global_position = game._item_pos(id) + Vector3(0, 0, 0.8)
		game.interact()
	var talk := func():
		game.hud.dialog_panel.visible = false
		# Approach Elder Wren from the north. Mina's nearby lantern route can
		# otherwise intercept the interaction when her walk crosses the south side.
		p.global_position = game.villager.global_position + Vector3(0, 0, -1)
		game.interact()
		game.hud.dialog_panel.visible = false
	talk.call()
	check(game.flags.talked and game.quest_info()[0] == "Into the Boughs", "quest accepted")
	for i in 4:
		game.enemies[i].take_damage(9999, "none")
	check(game.flags.kills == 4 and game.quest_info()[0] == "Bellsmithing", "four creatures calmed")
	check(p.level > 1, "player levelled up")
	p.global_position = game.WORKBENCH
	check(not game.craft_rain_bell(), "cannot craft without materials")
	for id in ["wood1", "wood2", "wood3", "silver1", "silver2"]:
		use.call(id)
	check(game.flags.wood == 3 and game.flags.silver == 2, "materials gathered once")
	use.call("wood1")
	check(game.flags.wood == 3, "a gathered node is empty")
	p.global_position = game.WORKBENCH
	game.interact()
	check(game.flags.rain_bell and game.flags.wood == 0 and not game.tower_open(), "rain bell crafted, tower still shut")
	use.call("south")
	use.call("north")
	check(game.flags.sluices.size() == 2 and game.tower_open(), "sluices and bell open the tower")
	check((await walk(Vector3(40, 0, 1.2), Vector2.RIGHT, 1.5)).x > 43.0, "tower gate lets you in")
	use.call("winch")
	check((await walk(Vector3(5.0, 0, 20), Vector2.RIGHT, 1.5)).x > 9.0, "winch lowers the shortcut")

	check(game.flags.companion == "drizzlet" and game.flags.chorlings == ["drizzlet"], "a new journey starts with Drizzlet")
	check(game.wren_call_left < 0.0 or game.flags.talked, "Wren stops calling once you have spoken to her")
	# Re-open the Dewberry friendship path for coverage: start as if Drizzlet is still wild.
	game.flags.chorlings.clear()
	game.flags.companion = ""
	use.call("dew")
	p.global_position = game.chorlings.drizzlet.global_position + Vector3(0.8, 0, 0)
	game.interact()
	check(game.flags.companion == "drizzlet" and game.flags.dew == 0, "dewberry befriends Drizzlet")
	check("drizzlet_prologue_joined" in game.flags.chests and game.hud.dialog_panel.visible, "prologue join scene plays once")
	game.hud.dialog_panel.visible = false
	var cache: Dictionary = game.ITEMS.filter(func(it): return it.id == "cache")[0]
	p.global_position = Vector3(0, 0, 10)
	check(not game.item_available(cache), "hidden spring stays hidden from afar")
	use.call("cache")
	check(game.flags.cache and game.flags.silver == 2, "Drizzlet finds the hidden spring")

	var level: int = p.level
	p.global_position = Vector3(3, 0, 3)
	var party: int = game.party_count()
	game.save_game()
	game.new_game("bow")
	check(p.level == 1 and not game.flags.talked and not game.tower_open(), "new game starts fresh")
	check(game.load_game(), "save file loads")
	check(p.level == level and p.class_id == "bellstaff" and game.flags.rain_bell and game.flags.companion == "drizzlet" and game.tower_open(), "level, class and story restored")
	check(game.party_count() == party and p.global_position.distance_to(Vector3(3, 0, 3)) < 0.1, "party and position restored")

	game.boss.take_damage(99999, "none")
	check(game.flags.warden and game.quest_info()[0] == "Homecoming", "Warden defeated")
	check(world.stream_water.visible and world.wheel_speed > 0.0, "water returns and the wheel turns")
	talk.call()
	check(game.flags.done and game.quest_info()[0] == "The Other Bells", "story turned in, other bells open")

	for id in ["puffernote", "mossbell", "hushcap"]:
		use.call("dew")
		p.global_position = game.chorlings[id].global_position + Vector3(0.8, 0, 0)
		game.interact()
		check(id in game.flags.chorlings and game.flags.companion == id, "%s befriended" % id)
	check(game.chorling_aggro() < 1.0 and game.chorling_speed() == 1.0, "Hushcap quietens your steps")
	game.swap_chorling()
	check(game.flags.companion == "drizzlet", "Q cycles back to Drizzlet")
	game.swap_chorling()
	check(game.flags.companion == "puffernote" and game.chorling_speed() > 1.0, "Puffernote quickens you")
	game.swap_chorling()
	p.global_position = Vector3(0, 0, 10)
	p.hp = 20.0
	await wait(2.6)
	check(game.flags.companion == "mossbell" and p.hp > 20.0, "Mossbell mends")
	for id in ["cindersong", "knockroot", "thundersnoot", "glimmermoth"]:
		use.call("dew")
		p.global_position = game.chorlings[id].global_position + Vector3(0.8, 0, 0)
		game.interact()
		check(id in game.flags.chorlings and game.flags.companion == id, "%s befriended" % id)
		var prey: Node = game.enemies[3]
		prey.reset()
		prey.max_hp = 2000.0
		prey.hp = 2000.0
		p.global_position = Vector3(-2, 0, 10)
		prey.global_position = Vector3(1, 0, 10)
		prey.target = p
		game.target = prey
		game.chorlings[id].global_position = p.global_position
		game.chorlings[id].act_cd = 0.0
		await wait(0.4)
		check(prey.hp < 2000.0 or prey.has_status("break"), "%s helps in a fight" % id)
		prey.reset()
	var dews: Dictionary = game.ITEMS.filter(func(it): return it.id == "dew")[0]
	check(not game.item_available(dews), "dewberries stop once every Chorling is yours")

	for id in Data.GUARDIANS:
		var g: Node = game.guardians[id]
		check(game.zone_at(g.global_position) == {"fogwarden": "Fogwood", "rimewarden": "Rimeshelf", "stormwarden": "Storm Crown"}[id], "%s waits in its region" % id)
		g.target = p
		p.global_position = g.global_position + Vector3(-3, 0, 0)
		p.hp = p.max_hp
		p.shield = 0.0
		g._special()
		await wait(1.8)
		check(p.hp < p.max_hp, "%s special attack lands" % id)
		g.take_damage(999999, "none")
	check(game.flags.bells_restored.size() == 3 and game.quest_info()[0] == "The Chorus", "three bells restored")
	game.save_game()
	game.new_game("windhook")
	check(game.guardians.fogwarden.alive and game.flags.chorlings == ["drizzlet"], "new game revives guardians and starts with Drizzlet")
	check(game.load_game() and not game.guardians.fogwarden.alive and game.flags.chorlings.size() == 8, "bells and Chorlings survive loading")
	for id in preload("res://scripts/chapter_legwork.gd").CHAPTER_ONE: # Chapter I field work and quest, walked by tools/full_run_driver
		game.flags.chests.append(preload("res://scripts/chapter_legwork.gd").ACTIVITIES[id].done)
	talk.call()
	check(game.flags.chorus, "chorus turned in")

	# murmurs and their rewards
	game.new_game("bellstaff")
	var plain_hp: float = p.max_hp
	var plain_cost: float = p.ability(1).cost
	check(Data.MURMURS.size() == 24, "24 Murmurs hide on the map")
	p.global_position = Data.MURMURS[0]
	await wait(0.2)
	check(game.flags.murmurs == [0] and not game.gather_murmur(0), "walking into a Murmur gathers it once")
	for i in range(1, 12):
		game.gather_murmur(i)
	check(p.max_hp > plain_hp and p.ability(1).cost < plain_cost, "Murmur rewards raise health and cut costs")
	game.save_game()
	game.new_game("bow")
	check(game.flags.murmurs.is_empty() and game.load_game() and game.flags.murmurs.size() == 12 and 3 in game.flags.murmurs, "Murmurs survive loading")
	for i in Data.MURMURS.size():
		var spot: Vector3 = Data.MURMURS[i]
		var query := PhysicsPointQueryParameters3D.new()
		query.position = spot + Vector3(0, 0.5, 0)
		query.collision_mask = 1
		var inside: Array = world.get_world_3d().direct_space_state.intersect_point(query)
		if not inside.is_empty():
			check(false, "Murmur %d at %s is inside something solid" % [i, spot])

	# calling mechanics
	game.new_game("blades")
	var mark: Node = game.enemies[0]
	mark.reset()
	mark.max_hp = 2000.0
	mark.hp = 2000.0
	p.global_position = Vector3(-2, 0, 10)
	mark.global_position = Vector3(-0.5, 0, 10)
	p.dodge_time = 0.2
	p.take_damage(10, "none", mark)
	check(p.charged, "a perfect dodge charges the blades")
	p.dodge_time = 0.0
	game.target = mark
	p.cooldowns[0] = 0.0
	game.cast_slot(0)
	await wait(0.2)
	check(not p.charged and 2000.0 - mark.hp > 24.0, "the charged strike hits twice as hard")
	var before: float = mark.hp
	mark.apply_status("break", 3.0)
	mark.weak = ""
	check(is_equal_approx(mark.take_damage(10, "none"), 13.0), "broken armour takes 30% more")

	# Discords bend the rules
	for kind in ["snarl", "shrill", "knell"]:
		var found: Array = game.enemies.filter(func(e): return e.kind == kind)
		var d: Node = found[0]
		d.reset()
		p.statuses.clear()
		p.hp = p.max_hp
		p.shield = 0.0
		p.global_position = d.global_position + Vector3(-2.5, 0, 0)
		d.target = p
		d.discord_rule()
		await wait(1.0)
		match kind:
			"snarl": check(found.size() > 0 and d.global_position.distance_to(p.global_position) < 2.2, "Snarl bursts up beside you")
			"shrill": check(p.has_status("slow"), "Shrill's screech slows")
			"knell": check(p.hp < p.max_hp, "Knell's toll wears you down")
		d.reset()

	# a save from before the five callings still loads
	var old := FileAccess.open(game.save_path, FileAccess.WRITE)
	old.store_string(JSON.stringify({"class": "knight", "level": 5, "xp": 0, "flags": {}, "waystones": ["Chimecross"], "builds": {}, "pos": [0, 5], "party": ["priest", "archer"], "options": {}}))
	old.close()
	# Backlog #52: the old frog companions in that party retire on
	# load; the companion slot opens instead of breaking the save.
	check(game.load_game() and p.class_id == "hammer" and game.party_count() == 0, "old save moves to callings, frog companions retire")

	# town: inventory, gear, shops, crafting, quests, loot
	var Items = preload("res://scripts/items.gd")
	var town: Node = game.town
	var f: Dictionary = game.flags
	f.bag = {}
	f.gear = {}
	f.quests = {}
	f.bounty = 0
	f.coins = 0
	p.global_position = Vector3(0.6, 0, 1.8)
	check(not town.buy("potion_red"), "cannot buy without Chimes")
	f.coins = 1000
	check(town.buy("potion_red") and f.coins == 975 and Items.count(f, "potion_red") == 1, "buying takes Chimes and fills the bag")
	check(town.sell("potion_red") and f.coins == 985 and not f.bag.has("potion_red"), "selling pays 40%")
	check(town.buyback() and f.coins == 975 and Items.count(f, "potion_red") == 1, "buyback undoes a misclicked sale at exact proceeds")
	check(not town.buyback(), "buyback batch clears after one use")
	check(town.sell("potion_red") and f.coins == 985 and not f.bag.has("potion_red"), "selling again after buyback nets zero")
	var recipe: Array = Items.RECIPES.filter(func(r): return r[1] == "bell_0")[0]
	check(not town.craft(recipe), "cannot craft without materials")
	Items.add(f, "bark", 4)
	check(town.craft(recipe) and Items.count(f, "bell_0") == 1 and Items.count(f, "bark") == 0 and f.coins == 945, "crafting consumes materials and fee")
	Items.add(f, "potion_red", 5)
	check(town.sell("potion_red", 99) and f.coins == 995 and not f.bag.has("potion_red"), "selling a stack clamps to held and pays 40% each")
	check(town.buy("potion_red", "", 99) and f.coins == 20 and Items.count(f, "potion_red") == 39, "buying a stack clamps to affordable at unit price")
	Items.add(f, "potion_red", -39)
	f.coins = 995
	# Cauldron bench fee: brewing consumables is a named recurring Chime sink.
	# Every cauldron consumable pays a fee, brewing to sell never profits, and
	# brewing stays cheaper than buying outright.
	for r in Items.RECIPES:
		if r[0] != "cauldron" or Items.ITEMS[r[1]].get("kind", "") != "use":
			continue
		var mats := 0
		for ing in r[3]:
			mats += Items.sell_price(ing) * r[3][ing]
		check(r[4] > 0, "cauldron bench fee charged for " + r[1])
		check(r[2] * Items.sell_price(r[1]) <= r[4] + mats, "brewing " + r[1] + " to sell never profits")
		check(r[4] + mats < r[2] * Items.ITEMS[r[1]].value, "brewing " + r[1] + " stays cheaper than buying")
	var power_before: float = p.power()
	check(town.use("bell_0") and f.gear.bell == "bell_0" and p.power() > power_before, "a bell raises damage")
	var hp_before: int = p.max_hp
	Items.add(f, "cloak_1", 1)
	check(town.use("cloak_1") and p.max_hp > hp_before and p.bonus("ward") > 0.0, "a cloak adds health and ward")
	Items.add(f, "bell_1", 1)
	check(town.use("bell_1") and Items.count(f, "bell_0") == 1, "swapping gear returns the old piece")
	town.take_off("bell")
	check(not f.gear.has("bell") and Items.count(f, "bell_1") == 1, "gear can be taken off")
	Items.add(f, "potion_red", 2)
	p.hp = 1
	town.use_cd = 0.0
	check(town.quick(0) and p.hp > 1 and Items.count(f, "potion_red") == 1, "quick key drinks a tonic")
	check(not town.quick(0), "tonics share a cooldown")
	Items.add(f, "tonic", 1)
	town.use_cd = 0.0
	power_before = p.power()
	check(town.quick(2) and p.power() > power_before, "cordial raises damage")
	p.buff_time = 0.0
	check(town.marker("bramble") == "!" and town.accept("stall") and town.marker("bramble") == "", "quest can be accepted")
	check(not town.finish("stall"), "unfinished quest cannot be handed in")
	Items.add(f, "pith", 5)
	var coins_before: int = f.coins
	check(town.marker("bramble") == "?" and town.finish("stall") and f.coins == coins_before + 80 and Items.count(f, "pith") == 0 and Items.count(f, "stew") == 2, "hand-in pays and takes items")
	check(town.quest_of("bramble") == "bramble_second_shelf", "a finished quest is not offered again, its follow-up is")
	check(town.accept("bramble_second_shelf"), "road-keeper follow-up can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_second_shelf") and town.quest_of("bramble") == "bramble_parcel_lantern", "finished follow-up is not offered again, its third ask is")
	check(town.accept("bramble_parcel_lantern"), "third ask can be accepted")
	Items.add(f, "pith", 5)
	check(town.finish("bramble_parcel_lantern") and town.quest_of("bramble") == "bramble_gloves_claimed", "finished third ask is not offered again, its fourth ask is")
	check(town.accept("bramble_gloves_claimed"), "fourth ask can be accepted")
	Items.add(f, "mist", 5)
	check(town.finish("bramble_gloves_claimed") and town.quest_of("bramble") == "bramble_spare_glove_lantern", "finished fourth ask is not offered again, its fifth ask is")
	check(town.accept("bramble_spare_glove_lantern"), "fifth ask can be accepted")
	Items.add(f, "spark", 5)
	check(town.finish("bramble_spare_glove_lantern") and town.quest_of("bramble") == "bramble_glove_lining", "finished fifth ask is not offered again, its sixth ask is")
	check(town.accept("bramble_glove_lining"), "sixth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_lining") and town.quest_of("bramble") == "bramble_glove_wash_basin", "finished sixth ask is not offered again, its seventh ask is")
	check(town.accept("bramble_glove_wash_basin"), "seventh ask can be accepted")
	Items.add(f, "mist", 5)
	check(town.finish("bramble_glove_wash_basin") and town.quest_of("bramble") == "bramble_glove_drying_rack", "finished seventh ask is not offered again, its eighth ask is")
	check(town.accept("bramble_glove_drying_rack"), "eighth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_drying_rack") and town.quest_of("bramble") == "bramble_glove_warm_liners", "finished eighth ask is not offered again, its ninth ask is")
	check(town.accept("bramble_glove_warm_liners"), "ninth ask can be accepted")
	Items.add(f, "pith", 5)
	check(town.finish("bramble_glove_warm_liners") and town.quest_of("bramble") == "bramble_glove_hook_row", "finished ninth ask is not offered again, its tenth ask is")
	check(town.accept("bramble_glove_hook_row"), "tenth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_hook_row") and town.quest_of("bramble") == "bramble_glove_name_tags", "finished tenth ask is not offered again, its eleventh ask is")
	check(town.accept("bramble_glove_name_tags"), "eleventh ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_name_tags") and town.quest_of("bramble") == "bramble_glove_tag_basket", "finished eleventh ask is not offered again, its twelfth ask is")
	check(town.accept("bramble_glove_tag_basket"), "twelfth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_tag_basket") and town.quest_of("bramble") == "bramble_glove_tag_lid", "finished twelfth ask is not offered again, its thirteenth ask is")
	check(town.accept("bramble_glove_tag_lid"), "thirteenth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_tag_lid") and town.quest_of("bramble") == "bramble_glove_lid_rail", "finished thirteenth ask is not offered again, its fourteenth ask is")
	check(town.accept("bramble_glove_lid_rail"), "fourteenth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_lid_rail") and town.quest_of("bramble") == "bramble_glove_rail_hooks", "finished fourteenth ask is not offered again, its fifteenth ask is")
	check(town.accept("bramble_glove_rail_hooks"), "fifteenth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_rail_hooks") and town.quest_of("bramble") == "bramble_glove_hook_ties", "finished fifteenth ask is not offered again, its sixteenth ask is")
	check(town.accept("bramble_glove_hook_ties"), "sixteenth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_hook_ties") and town.quest_of("bramble") == "bramble_glove_tie_hooks", "finished sixteenth ask is not offered again, its seventeenth ask is")
	check(town.accept("bramble_glove_tie_hooks"), "seventeenth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_tie_hooks") and town.quest_of("bramble") == "bramble_glove_hook_rail", "finished seventeenth ask is not offered again, its eighteenth ask is")
	check(town.accept("bramble_glove_hook_rail"), "eighteenth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_hook_rail") and town.quest_of("bramble") == "bramble_glove_tie_rail_hooks", "finished eighteenth ask is not offered again, its nineteenth ask is")
	check(town.accept("bramble_glove_tie_rail_hooks"), "nineteenth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_tie_rail_hooks") and town.quest_of("bramble") == "bramble_glove_rail_tie_hooks", "finished nineteenth ask is not offered again, its twentieth ask is")
	check(town.accept("bramble_glove_rail_tie_hooks"), "twentieth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_rail_tie_hooks") and town.quest_of("bramble") == "bramble_glove_rail_hook_ties", "finished twentieth ask is not offered again, its twenty-first ask is")
	check(town.accept("bramble_glove_rail_hook_ties"), "twenty-first ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_rail_hook_ties") and town.quest_of("bramble") == "bramble_glove_hook_tie_rails", "finished twenty-first ask is not offered again, its twenty-second ask is")
	check(town.accept("bramble_glove_hook_tie_rails"), "twenty-second ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_hook_tie_rails") and town.quest_of("bramble") == "bramble_glove_rail_tie_row", "finished twenty-second ask is not offered again, its twenty-third ask is")
	check(town.accept("bramble_glove_rail_tie_row"), "twenty-third ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_rail_tie_row") and town.quest_of("bramble") == "bramble_glove_tie_row_hooks", "finished twenty-third ask is not offered again, its twenty-fourth ask is")
	check(town.accept("bramble_glove_tie_row_hooks"), "twenty-fourth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_tie_row_hooks") and town.quest_of("bramble") == "bramble_glove_row_hook_ties", "finished twenty-fourth ask is not offered again, its twenty-fifth ask is")
	check(town.accept("bramble_glove_row_hook_ties"), "twenty-fifth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_row_hook_ties") and town.quest_of("bramble") == "bramble_glove_row_tie_hooks", "finished twenty-fifth ask is not offered again, its twenty-sixth ask is")
	check(town.accept("bramble_glove_row_tie_hooks"), "twenty-sixth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_row_tie_hooks") and town.quest_of("bramble") == "bramble_glove_hook_tie_rows", "finished twenty-sixth ask is not offered again, its twenty-seventh ask is")
	check(town.accept("bramble_glove_hook_tie_rows"), "twenty-seventh ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_hook_tie_rows") and town.quest_of("bramble") == "bramble_glove_tie_hook_rows", "finished twenty-seventh ask is not offered again, its twenty-eighth ask is")
	check(town.accept("bramble_glove_tie_hook_rows"), "twenty-eighth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_tie_hook_rows") and town.quest_of("bramble") == "bramble_glove_hook_row_ties", "finished twenty-eighth ask is not offered again, its twenty-ninth ask is")
	check(town.accept("bramble_glove_hook_row_ties"), "twenty-ninth ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_hook_row_ties") and town.quest_of("bramble") == "bramble_glove_hook_row_tie", "finished twenty-ninth ask is not offered again, its thirtieth ask is")
	check(town.accept("bramble_glove_hook_row_tie"), "thirtieth ask can be accepted")
	Items.add(f, "feather", 5)
	check(town.finish("bramble_glove_hook_row_tie") and town.quest_of("bramble") == "bramble_glove_row_hook_tie", "finished thirtieth ask is not offered again, its thirty-first ask is")
	check(town.accept("bramble_glove_row_hook_tie"), "thirty-first ask can be accepted")
	Items.add(f, "bark", 5)
	check(town.finish("bramble_glove_row_hook_tie") and town.quest_of("bramble") == "", "finished thirty-first ask is not offered again, chain ends")
	town.accept("pests")
	var imp: Node = game.enemies.filter(func(e): return e.kind == "imp")[0]
	coins_before = f.coins
	for i in 5:
		town.on_kill(imp)
	check(town.can_finish("pests") and f.coins > coins_before, "kills count and drop Chimes")
	town.accept("bounty")
	var discord: Node = game.enemies.filter(func(e): return e.is_discord())[0]
	for i in 3:
		town.on_kill(discord)
	check(Items.count(f, "shard") == 3 and town.finish("bounty") and f.bounty == 1 and not f.quests.has("bounty"), "bounties repeat with a new target")
	for id in Items.NPCS:
		# Patrols can move after the world starts; greet their actual position.
		p.global_position = town.npc_position(id) + Vector3(0, 0, 1.0)
		var unlocked: bool = preload("res://scripts/world_moments.gd").marsh_npc_available(f, id)
		check(town.nearby() == (id if unlocked else ""), ("can reach " if unlocked else "locked NPC hidden: ") + id)
	p.global_position = Items.NPCS.tansy.at + Vector3(0, 0, 1.0)
	for mode in ["bag", "journal"]:
		game.hud.windows.open(mode)
		check(game.hud.windows.visible and game.hud.windows.body.get_child_count() > 2, mode + " window opens")
	for mode in ["talk", "shop", "craft"]:
		game.hud.windows.open(mode, "tansy")
		check(game.hud.windows.body.get_child_count() > 2, mode + " window opens")
	game.hud.escape()
	check(not game.hud.windows.visible, "Esc closes the window")
	game.save_game()
	var saved_coins: int = f.coins
	f.coins = 0
	f.bag = {}
	check(game.load_game() and game.flags.coins == saved_coins and Items.count(game.flags, "shard") == 3 and game.flags.gear.cloak == "cloak_1", "bag, gear and Chimes are saved")
	game.flags.gear = {}
	p.refresh_stats()

	# free-mix builds
	game.save_game()
	var before_builds: String = FileAccess.get_file_as_string(game.save_path)
	var Sk = preload("res://scripts/skills.gd")
	game.choose_class("bellstaff")
	p.builds = {}
	game.flags.gear = {}
	game.flags.bag = {}
	game.flags.look = {}
	p.level = 8
	p.refresh_stats()
	for e in game.enemies:
		e.target = null
	var b: Dictionary = p.build()
	check(p.weapon() == "staff" and p.armour() == "light" and p.attr("spirit") == 4 and p.look_id() == "bellstaff", "a calling is a starting kit")
	check(Sk.attr_points(b, 8) == 14, "attribute points come with levels")
	check(not Sk.equip(b, 8, "blades:0", 0), "another kit's skill must be learned")
	check(game.change_build(func(): return Sk.learn(b, 8, "blades:0")) and game.change_build(func(): return Sk.equip(b, 8, "blades:0", 0)), "a healer learns a blade skill")
	check(p.ability(0).kind == "strike" and p.ability(0).element == "lightning", "learned skill keeps its element")
	var weak: float = p.ability(0).dmg
	game.change_build(func(): return Sk.add_attr(b, 8, "might", 10))
	var strong: float = p.ability(0).dmg
	check(strong > weak * 1.3, "Might raises close-range damage")
	Items.add(game.flags, "w_sword0", 1)
	town.use("w_sword0")
	check(p.ability(0).dmg > strong, "matching weapon adds a bonus")
	check(p.look_id() == "look:robe0.hood.sword0", "avatar shows the weapon and armour")
	var light_hp: float = p.max_hp
	var light_cd: float = p.ability(0).cd
	Items.add(game.flags, "a_heavy0", 1)
	town.use("a_heavy0")
	check(p.max_hp > light_hp and p.ability(0).cd > light_cd and p.bonus("ward") > 0.1 and p.look_id() == "look:plate0.hood.sword0", "heavy armour trades speed for health")
	var chime_foe: Node = game.enemies[0]
	chime_foe.reset()
	chime_foe.max_hp = 5000.0
	chime_foe.hp = 5000.0
	p.chimes = 0
	for i in 3:
		game.combat._hit(p, chime_foe, p.ability(0), 1.0)
	check(p.chimes == 3, "melee hits store chimes")
	game.combat.cast(p, p.ability(1), null)
	check(p.chimes == 0, "a heal spends the chimes")
	chime_foe.reset()
	game.save_game()
	p.builds = {}
	check(game.load_game() and p.weapon() == "sword" and p.armour() == "heavy" and p.attr("might") == 10 and p.build().loadout[0] == "blades:0", "free-mix build is saved")
	check(game.respec() and p.build().loadout[0] == "0" and p.build().learned.is_empty() and p.attr("might") == 10, "respec forgets learned skills and keeps attributes")
	var restore := FileAccess.open(game.save_path, FileAccess.WRITE)
	restore.store_string(before_builds)
	restore.close()
	check(game.load_game(), "state restored after build checks")

	# wardrobe layers
	var Look = preload("res://scripts/look.gd")
	var drawn := 0
	for o in Look.OUTFITS:
		for kind in Look.POSES.keys().filter(func(k): return k != "lance"):
			for t in Look.TIERS:
				var img: Image = Look.compose("look:%s.none.%s%d" % [o, kind, t], 0, 0)
				drawn += 1 if img.get_used_rect().size.y > 30 else 0
	check(drawn == Look.OUTFITS.size() * 15, "every outfit and weapon draws")
	# R1 species layers (art-only): every outfit, hat and tool draws, mixes differ, and no species NPC is registered
	var sp_look = preload("res://scripts/species_look.gd")
	var sp_seen := {}
	var sp_ok := true
	for sp_name in sp_look.CATALOG:
		var sp_kit: Array = sp_look.CATALOG[sp_name]
		for sp_i in 3:
			var sp_id: String = sp_look.id_of(sp_name, sp_kit[1][sp_i], sp_kit[2][sp_i], sp_kit[3][sp_i])
			var sp_img: Image = sp_look.compose(sp_id, 0, 0)
			sp_ok = sp_ok and sp_look.is_valid(sp_id) and sp_img.get_used_rect().size.y > 30
			sp_seen[hash(sp_img.get_data())] = true
		sp_ok = sp_ok and sp_look.compose(sp_look.id_of(sp_name, "none", "none", "none"), 4, 9).get_used_rect().size.y > 30
	check(sp_ok and sp_seen.size() == 12, "four species draw 12 distinct dressed looks, bare body included")
	check(not sp_look.is_valid("species:fox.nonsense.cap.wand") and sp_look.compose("species:ghost.a.b.c", 0, 0).get_used_rect().size.y == 0, "unknown species looks draw nothing")
	check(preload("res://scripts/hero.gd").sheet_frame(sp_look.default_id("beetle"), 2, 5) != null and not Items.NPCS.has("rowan") and not Items.NPCS.has("brindle"), "species frames load through the hero sheet path and are not NPCs")
	# Cloudgrove townsfolk wear their own drawn looks (tools folk0 to folk8 fall back to the cast pose)
	var folk_ids := ["gale", "brisa", "pip", "osier", "aurel", "zephyra", "cirro", "tamsin", "sedge"]
	var folk_seen := {}
	var folk_ok := true
	for fid in folk_ids:
		var folk_img: Image = Look.compose(Items.NPCS[fid].sheet, 0, 0)
		folk_ok = folk_ok and Items.NPCS[fid].sheet.begins_with("look:") and folk_img.get_used_rect().size.y > 30
		folk_seen[hash(folk_img.get_data())] = true
	check(folk_ok and folk_seen.size() == folk_ids.size(), "nine Cloudgrove townsfolk each have their own drawn look")
	var bare: PackedByteArray = Look.compose("look:robe0.none.staff0", 0, 0).get_data()
	check(bare != Look.compose("look:plate0.none.staff0", 0, 0).get_data(), "armour weights look different")
	check(bare != Look.compose("look:robe2.none.staff0", 0, 0).get_data(), "armour tiers look different")
	check(bare != Look.compose("look:robe0.none.staff2", 0, 0).get_data(), "weapon tiers look different")
	check(bare != Look.compose("look:robe0.helm.staff0", 0, 0).get_data(), "hats differ")
	var missing: Array = []
	for id in Items.ITEMS:
		if Items.ITEMS[id].get("slot", "") in ["weapon", "armour"]:
			if not ResourceLoader.exists("res://art/icons/%s.png" % Items.ITEMS[id].icon):
				missing.append(id)
	check(missing.is_empty(), "weapons and armour have icons")

	# weapons and armour as items
	game.save_game()
	var before_gear: String = FileAccess.get_file_as_string(game.save_path)
	game.new_game("hammer")
	check(game.flags.gear.weapon == "w_hammer0" and game.flags.gear.armour == "a_heavy0" and p.look_id() == "hammer", "a new frog wears its starting set")
	town.take_off("weapon")
	check(game.flags.gear.weapon == "w_hammer0", "the weapon slot cannot be emptied")
	game.flags.coins = 5000
	var plain_power: float = p.power()
	check(town.buy("w_hook0") and town.use("w_hook0") and p.weapon() == "hook" and Items.count(game.flags, "w_hammer0") == 1, "buy and swap weapons")
	check(p.look_id().ends_with(".hook0"), "the avatar holds the hook")
	var upgrade: Array = Items.RECIPES.filter(func(r): return r[1] == "w_hook1")[0]
	Items.add(game.flags, "w_hook0", 1)
	Items.add(game.flags, "mist", 5)
	check(town.craft(upgrade) and town.use("w_hook1") and p.power() > plain_power and p.look_id().ends_with(".hook1"), "forging a better weapon raises damage and changes its look")
	var found: String = town.drop_gear()
	check(Items.ITEMS[found].tier == 1 and Items.count(game.flags, found) >= 1, "treasure matches the player's gear")
	game.save_game()
	game.flags.gear = {}
	check(game.load_game() and game.flags.gear.weapon == "w_hook1", "worn gear is saved")
	game.flags.gear.erase("weapon")
	game.flags.gear.erase("armour")
	game.save_game()
	check(game.load_game() and game.flags.gear.weapon == "w_hammer0" and game.flags.gear.armour == "a_heavy0", "older saves are given their set")
	for id in ["w_sword0", "w_bow0", "a_light0"]:
		Items.add(game.flags, id, 1)
	for mode in ["bag", "wardrobe"]:
		game.hud.windows.open(mode)
		check(game.hud.windows.body.get_child_count() > 2, mode + " window handles gear")
	for mode in ["shop", "craft"]:
		game.hud.windows.open(mode, "tansy")
		check(game.hud.windows.body.get_child_count() > 3, mode + " window pages gear")
	game.hud.windows.close()
	game.hud.toggle_skills()
	game.hud.skill_panel.show_tab(2)
	game.hud.toggle_skills()
	var undo := FileAccess.open(game.save_path, FileAccess.WRITE)
	undo.store_string(before_gear)
	undo.close()
	check(game.load_game(), "state restored after gear checks")

	# more slots, the tabbed menu and touch controls
	game.save_game()
	var before_menu: String = FileAccess.get_file_as_string(game.save_path)
	game.flags.gear = {}
	game.flags.bag = {}
	game.choose_class("bellstaff")
	game.ensure_gear()
	check(Items.SLOTS.size() == 10, "ten equipment slots")
	var no_icon: Array = Items.ITEMS.keys().filter(func(id): return not ResourceLoader.exists("res://art/icons/%s.png" % Items.ITEMS[id].icon))
	check(no_icon.is_empty(), "every item has an icon")
	var slot_ok := true
	for slot in ["head", "gloves", "boots", "ring", "amulet"]:
		Items.add(game.flags, slot + "_0", 1)
		slot_ok = slot_ok and town.use(slot + "_0") and game.flags.gear.get(slot, "") == slot + "_0"
		slot_ok = slot_ok and Items.SHOPS.smith.has(slot + "_0") and Items.RECIPES.any(func(r): return r[1] == slot + "_2")
	check(slot_ok, "new slots can be bought, forged and worn")
	check(p.bonus("crit") >= 0.029 and p.bonus("haste") >= 0.029 and p.bonus("speed") >= 0.039, "new pieces add their stats")
	check(Items.compare(game.flags, "ring_2").power > 0.0, "compare shows the gain over the worn piece")
	town.take_off("ring")
	check(not game.flags.gear.has("ring") and Items.count(game.flags, "ring_0") == 1, "a ring can be taken off")
	var win: Node = game.hud.windows
	win.open("bag")
	win.pick("ring_0")
	win.act("ring_0")
	check(game.flags.gear.get("ring", "") == "ring_0", "inventory equips the selected item")
	Items.add(game.flags, "potion_red", 1)
	Items.add(game.flags, "ring_2", 1)
	win.filter = "Supplies"
	check(win.bag_items() == ["potion_red"], "inventory filters by kind")
	win.filter = "All"
	win.sort = "Value"
	check(win.bag_items()[0] == "ring_2", "inventory sorts by value")
	win.sort = "Type"
	for page in game.hud.MENU:
		game.hud.open_menu(page[0])
		var shown: bool = game.hud.skill_panel.visible if page[0] in ["hero", "skills"] else (game.hud.bigmap.visible if page[0] == "map" else win.visible and win.mode == page[0])
		check(shown, "menu opens " + page[1])
	check(game.hud.flip_menu(1) and win.mode == "bag", "menu pages wrap around")
	game.hud.close_menu_pages()
	check(not win.visible and not game.hud.skill_panel.visible and not world.get_tree().paused, "closing the menu resumes play")

	var pad: Node = game.hud.touch
	game.options.touch = "on"
	game.apply_options()
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	check(pad.active and pad.visible and not game.hud.dock.visible, "touch mode swaps the dock for finger controls")
	var keys: Array = pad.buttons().keys()
	var clear := true
	for i in keys.size():
		for j in range(i + 1, keys.size()):
			var one: Array = pad.buttons()[keys[i]]
			var two: Array = pad.buttons()[keys[j]]
			clear = clear and one[0].distance_to(two[0]) >= one[1] + two[1]
	check(clear, "touch buttons do not overlap")
	var thumb := Vector2(150, pad.size.y - 120)
	check(pad.finger_down(0, thumb), "stick takes the left thumb")
	pad.finger_move(0, thumb + Vector2(200, 0))
	check(p.touch_input.x > 0.98, "stick moves the frog")
	p.dodge_cd = 0.0
	check(pad.finger_down(1, pad.buttons().dodge[0]) and p.dodge_cd > 0.0 and p.touch_input.x > 0.98, "a second finger dodges while moving")
	pad.finger_up(1)
	pad.finger_up(0)
	check(p.touch_input == Vector2.ZERO, "lifting the thumb stops")
	pad.press("menu")
	check(win.visible and win.mode == "bag", "touch menu button opens the inventory")
	game.hud.close_menu_pages()
	game.options.touch = "off"
	game.apply_options()
	check(not pad.active and game.hud.dock.visible, "mouse and keyboard layout returns")
	var redo := FileAccess.open(game.save_path, FileAccess.WRITE)
	redo.store_string(before_menu)
	redo.close()
	check(game.load_game(), "state restored after menu checks")
	await gamepad_checks()
	check(game.load_game(), "state restored after controller checks")
	combat_feel_checks()
	audio_checks()

	# the Hollow Belfry
	game.save_game()
	var before_climb: String = FileAccess.get_file_as_string(game.save_path)
	var climb: Node = game.dungeon
	game.flags.belfry = 0
	game.flags.bells_restored = []
	var outdoor: int = game.enemies.size()
	for e in game.enemies:
		e.target = null
	p.alive = true
	p.global_position = climb.DOOR + Vector3(0, 0, 1.0)
	check(game.nearby_prompt().contains("Hollow Belfry"), "the belfry door offers a climb")
	game.interact()
	check(climb.floor_no == 1 and climb.remaining() == 3 and game.zone_at(p.global_position) == "Hollow Belfry", "entering starts floor one")
	var purse: int = game.flags.coins
	for echo in climb.foes:
		echo.take_damage(999999.0, "none")
	await wait(0.2)
	check(climb.cleared and game.flags.belfry == 1 and game.flags.coins > purse, "clearing a floor pays and is recorded")
	p.global_position = climb.STAIR
	game.interact()
	check(climb.floor_no == 2 and not climb.cleared, "the stair leads up")
	climb.build_floor(5)
	check(climb.foes.size() == 1 and climb.foes[0].is_guardian(), "every fifth floor is a guardian")
	climb.foes[0].take_damage(999999.0, "none")
	await wait(0.2)
	check(game.flags.belfry == 5 and not game.flags.warden and game.flags.bells_restored.is_empty(), "guardian echoes restore no bells")
	check(Items.ITEMS[climb.prize_of(1)].tier == 1 and Items.ITEMS[climb.prize_of(4)].tier == 4, "deeper floors give better gear")
	game.save_game()
	check(JSON.parse_string(FileAccess.get_file_as_string(game.save_path)).pos[1] < 20.0, "saving inside resumes at the door")
	p.global_position = climb.EXIT
	game.interact()
	check(not climb.inside() and p.global_position.z < 20.0 and game.enemies.size() == outdoor, "leaving removes the echoes")
	check(climb.start_floor() == 6, "the next climb starts past the last guardian")
	climb.enter()
	p.alive = false
	game.respawn_player()
	check(not climb.inside() and p.global_position.z < 20.0, "a knockout ends the climb")
	await wait(3.2)
	var back := FileAccess.open(game.save_path, FileAccess.WRITE)
	back.store_string(before_climb)
	back.close()
	check(game.load_game(), "state restored after climb checks")

	# proficiency, caps, previews and the graphical pages
	game.save_game()
	var before_graphs: String = FileAccess.get_file_as_string(game.save_path)
	var Prof = preload("res://scripts/mastery.gd")
	var Draw = preload("res://scripts/graphs.gd")
	game.flags.gear = {}
	game.flags.mastery = {}
	game.choose_class("hammer")
	game.ensure_gear()
	var untrained: float = p.bonus("power")
	check(Prof.rank(game.flags, "hammer") == 0 and not Prof.gain(game.flags, "hammer", 100) and Prof.gain(game.flags, "hammer", 100), "practice raises a proficiency rank")
	check(is_equal_approx(p.bonus("power"), untrained + 0.03), "a rank adds damage with that weapon")
	Prof.gain(game.flags, "hammer", 99999)
	check(Prof.rank(game.flags, "hammer") == 5 and Prof.progress(game.flags, "hammer") == 1.0 and p.bonus("crit") >= 0.049, "mastery tops out with a crit bonus")
	game.flags.mastery = {}
	var quarry: Node = game.enemies[0]
	quarry.reset()
	quarry.take_damage(999999.0, "none")
	check(Prof.points(game.flags, "hammer") > 0, "kills practise the held weapon")
	Prof.gain(game.flags, "hammer", 99999)
	game.flags.gear = {"weapon": "w_hammer2", "armour": "a_heavy2", "cloak": "cloak_2", "amulet": "amulet_2", "head": "head_2", "bell": "bell_2", "charm": "charm_2", "ring": "ring_2", "gloves": "gloves_2", "boots": "boots_2"}
	p.refresh_stats()
	check(p.bonus("ward") <= Items.CAPS.ward and p.bonus("power") <= Items.CAPS.power and p.bonus("speed") <= Items.CAPS.speed, "bonuses stop at their limits")
	game.flags.gear.erase("cloak")
	p.refresh_stats()
	p.hp = p.max_hp
	var full: float = p.hp
	var seen: Dictionary = Draw.preview(game, "cloak_2")
	check(seen.health > p.max_hp and p.hp == full and not game.flags.gear.has("cloak"), "previewing gear changes nothing")
	var panel: Node = game.hud.skill_panel
	game.hud.open_menu("skills")
	for i in 4:
		panel.show_tab(i)
		check(panel.visible and panel.tab==i and panel.nav_strip.get_child_count()>0 and panel.body.get_child_count()>=3 and (i!=2 or panel.attribute_buttons.size()==Sk.ATTRS.size()), "character page %d draws with direct navigation" % i)
	p.level = 6
	p.builds = {}
	panel.talent_path="Guard"
	panel.show_tab(1)
	panel.tap_talent("vigor")
	var learned_before := Sk.talent(p.build(), "vigor")
	panel.tap_talent("vigor")
	check(learned_before==0 and Sk.talent(p.build(),"vigor")==0,"repeated talent inspection spends nothing")
	panel.redraw()
	var buy:Button
	for child in panel.body.find_children("*","Button",true,false):
		if child.get_meta("talent_id","")=="vigor":buy=child
	check(is_instance_valid(buy) and not buy.disabled,"explicit talent purchase visible")
	if is_instance_valid(buy) and not buy.disabled:buy.pressed.emit()
	check(Sk.talent(p.build(),"vigor")==1,"explicit talent purchase spends one point")
	game.hud.close_menu_pages()
	game.save_game()
	game.flags.mastery = {}
	check(game.load_game() and Prof.rank(game.flags, "hammer") == 5, "proficiency is saved")
	var rewind := FileAccess.open(game.save_path, FileAccess.WRITE)
	rewind.store_string(before_graphs)
	rewind.close()
	check(game.load_game(), "state restored after graph checks")

	# advanced classes
	game.save_game()
	var before_paths: String = FileAccess.get_file_as_string(game.save_path)
	var Way = preload("res://scripts/paths.gd")
	var Lk = preload("res://scripts/look.gd")
	var reachable := true
	var castable := true
	var dressed := true
	var seen_looks := {}
	for cls in Way.LIST:
		game.choose_class(cls)
		for first in Way.LIST[cls]:
			for second in first.then:
				p.builds = {}
				p.level = Way.LEVEL2
				for entry in [[first, Way.NEED], [second, Way.NEED2]]:
					var job: Dictionary = entry[0]
					Sk.add_attr(p.build(), p.level, job.attr, maxi(0, entry[1] - Sk.attr(p.build(), job.attr)))
					reachable = reachable and Way.take(cls, p.build(), p.level, job.id)
					var sig: String = Way.skill_id(cls, job.id)
					castable = castable and Sk.equip(p.build(), p.level, sig, 0) and p.ability(0).name == job.skill.name and p.ability(0).cost > 0
				seen_looks[str(Way.regalia(cls, second.id))] = true
				for piece in Way.regalia(cls, second.id):
					dressed = dressed and ResourceLoader.exists("res://art/layers/cast_%s.png" % piece.get_slice("~", 0))
	check(reachable, "all fifteen first and thirty second advancements can be taken")
	check(castable, "every signature skill can be slotted and cast")
	check(dressed and seen_looks.size() == 30, "each second class has its own regalia")
	var bare_look: Image = Lk.compose("look:robe0.none.staff0", 0, 0)
	var crowned: Image = Lk.compose("look:robe0.none.staff0.crown~ff0000", 0, 0)
	check(bare_look.get_data() != crowned.get_data(), "regalia changes the frog's look")

	game.flags = game.fresh_flags()
	game.choose_class("hammer")
	game.ensure_gear()
	p.builds = {}
	p.level = 15
	Sk.add_attr(p.build(), 15, "vigor", 17)
	check(not Way.take("hammer", p.build(), 15, "great_toller"), "no advancement before level 16")
	p.level = 16
	p.refresh_stats()
	var path_hp: float = p.max_hp
	check(not Way.take("hammer", p.build(), 16, "belfry_colossus"), "second advancements wait for the first")
	check(Way.take("hammer", p.build(), 16, "great_toller") and p.path().name == "Great Toller", "an advancement is taken")
	p.refresh_stats()
	check(p.max_hp > path_hp and p.look_id().contains("mantle"), "it adds bonuses and regalia")
	check(not Way.take("hammer", p.build(), 16, "knellbreaker"), "the choice is permanent")
	var sig_id: String = Way.skill_id("hammer", "great_toller")
	Sk.equip(p.build(), 16, sig_id, 3)
	game.respec()
	check(p.build().path == "great_toller" and p.build().loadout[3] == sig_id, "respec keeps the class")
	check(Way.options("hammer", p.build()).size() == 2, "two second classes follow")
	game.flags.coins = 10
	check(not game.reclass("bow"), "a reclass needs its fee")
	game.flags.coins = 1500
	check(game.reclass("bow") and game.flags.coins == 500 and p.level == 1 and p.class_id == "bow" and p.path().is_empty() and p.weapon() == "bow", "a reclass starts again")
	check(game.flags.roster.size() == 1 and game.flags.roster[0].level == 16 and game.earned_classes().has("great_toller"), "the old class is saved")
	game.hud.windows.wear("regalia", "great_toller")
	check(p.look_id().contains("mantle"), "earned regalia can be worn by any class")
	game.save_game()
	game.flags.roster = []
	check(game.load_game() and game.flags.roster.size() == 1 and p.class_id == "bow", "saved classes persist")
	check(game.switch_class(0) and p.class_id == "hammer" and p.level == 16 and p.path().name == "Great Toller" and p.weapon() == "hammer", "a saved class can be taken up again")
	check(game.flags.roster[0]["class"] == "bow", "the other class takes its place")
	game.hud.open_menu("skills")
	var sp: Node = game.hud.skill_panel
	sp.show_tab(3)
	check(sp.body.get_child_count() >= 4, "the paths page draws")
	sp.reclassing = true
	sp.redraw()
	check(sp.body.get_child_count() >= 6, "the reclass page draws")
	p.builds = {}
	p.level = 16
	Sk.add_attr(p.build(), 16, "might", 20)
	sp.show_tab(3)
	sp.choose_path("knellbreaker")
	var first_tap: bool = p.path().is_empty()
	sp.choose_path("knellbreaker")
	check(first_tap and p.path().name == "Knellbreaker", "taking a path asks twice")
	game.hud.close_menu_pages()
	var path_save := FileAccess.open(game.save_path, FileAccess.WRITE)
	path_save.store_string(before_paths)
	path_save.close()
	check(game.load_game(), "state restored after path checks")

	# the Far Reaches, their dungeons and companions that keep pace
	game.save_game()
	var before_far: String = FileAccess.get_file_as_string(game.save_path)
	var Far = preload("res://scripts/zones.gd")
	var far_ok := true
	var stones_ok := true
	for zone in Far.LIST:
		var mid := Vector3(zone.at.x + 30.0, 0, zone.at.y + 25.0)
		far_ok = far_ok and game.zone_at(mid) == zone.name and Weather.at(mid, false) == zone.weather and game.ZONE_LEVEL[zone.name] == zone.level
		far_ok = far_ok and game.enemies.filter(func(e): return Far.at(e.home) == zone and e.level >= zone.level).size() >= 9
		stones_ok = stones_ok and game.WAYSTONES[zone.name].distance_to(Far.waystone(zone)) < 0.1
	check(far_ok, "six far zones have their own weather and creatures of their level")
	check(stones_ok, "each far zone has a waystone")
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var walkable := true
	var spots: Array = Far.LIST.map(func(z): return game.WAYSTONES[z.name] + Vector3(0, 0.5, 1.2))
	for d in Far.DUNGEONS.values():
		spots.append(d.door + Vector3(0, 0.5, 1.4))
	for at in spots:
		var query := PhysicsPointQueryParameters3D.new()
		query.position = at
		for hit in space.intersect_point(query):
			walkable = walkable and not hit.collider is StaticBody3D
	check(walkable, "far roads, waystones and dungeon doors are walkable")
	var Bag = load("res://scripts/items.gd")
	var tiers_ok := true
	for t in [3, 4]:
		for stem in ["bell_", "cloak_", "charm_", "head_", "gloves_", "boots_", "ring_", "amulet_", "w_staff", "w_sword", "w_bow", "w_hammer", "w_hook", "a_light", "a_medium", "a_heavy"]:
			var now: Dictionary = Bag.ITEMS.get(stem + str(t), {})
			var lower: Dictionary = Bag.ITEMS.get(stem + str(t - 1), {})
			tiers_ok = tiers_ok and not now.is_empty() and now.value > lower.value
			for key in lower.get("stats", {}):
				tiers_ok = tiers_ok and now.stats[key] > lower.stats[key]
	check(tiers_ok, "two higher gear tiers, each stronger than the last")
	var Folk = load("res://scripts/town.gd")
	check(Folk.gear_tier(10) == 1 and Folk.gear_tier(22) == 2 and Folk.gear_tier(34) == 3 and Folk.gear_tier(44) == 4, "drops improve with foe level")
	check(Bag.ITEMS[game.town.drop_gear(4)].tier == 4, "a high foe drops high gear")
	for e in game.enemies:
		e.reset()
	var away: Vector3 = game.player.global_position
	game.player.global_position = Vector3(135, 0, -36)
	Bag.add(game.flags, "home_chime", 1)
	check("home_chime" in Bag.SHOPS.general and game.town.use("home_chime") and game.player.global_position.distance_to(game.HOME) < 0.5 and Bag.count(game.flags, "home_chime") == 0, "the Homeward Chime takes you home and is used up")
	game.player.global_position = away
	var Rooms = load("res://scripts/interiors.gd")
	print("overworld creatures: ", game.enemies.filter(func(e): return e.home.z < 80.0).size())
	check(game.enemies.filter(func(e): return e.home.z < 80.0).size() >= 150, "the overworld is well populated")
	var buried: Array = []
	for e in game.enemies:
		if e.home.z < 80.0:
			var probe := PhysicsPointQueryParameters3D.new()
			probe.position = e.home + Vector3(0, 0.5, 0)
			if space.intersect_point(probe).any(func(hit): return hit.collider is StaticBody3D):
				buried.append(e.home)
	if not buried.is_empty():
		print("inside scenery: ", buried)
	check(buried.is_empty(), "no creature stands inside scenery")
	for e in game.enemies:
		e.reset()
	var was: Vector3 = game.player.global_position
	var rooms_ok := true
	var house_before: Dictionary = game.flags.get("renaissance",{}).duplicate(true)
	var house_coins: int = game.flags.coins
	var Ren = preload("res://scripts/renaissance_journeys.gd")
	var direct_count:=0
	var gated_rooms: Array = [Rooms.Proving.ROOM, Rooms.Grand.ROOM, Rooms.Eternal.ROOM, Rooms.Forgotten.ROOM]
	var gates_tested := 0
	for room in Rooms.LIST:
		# Hidden rooms have recovery coordinates, not exterior entrances.
		if Rooms.HiddenSites.PASSAGES.has(room) or Rooms.Bark.ROOMS.has(room):continue
		direct_count+=1
		game.player.global_position = Rooms.LIST[room].door + Vector3(0, 0, 0.3)
		for e in game.enemies:
			e.target = null
		if room == "bellkeeper_cottage" and not Ren.home_owned(game.flags):
			check(Rooms.interact(game) and Rooms.at(game.player.global_position)=="" and game.hud.windows.mode=="home","unowned cottage requires a deed")
			game.hud.windows.close()
			game.flags.coins = maxi(game.flags.coins,Ren.HOME_PRICE)
			check(Ren.buy_home(game.flags),"purchased cottage deed")
		# Exercise both denial and eligible traversal for progression-gated chambers.
		var gate_level: int = game.player.level
		var gate_builds: Dictionary = game.player.builds.duplicate(true)
		var gate_chests: Array = game.flags.chests.duplicate(true)
		if room in gated_rooms:
			var outside: Vector3 = game.player.global_position
			game.player.level = 1
			check(Rooms.interact(game) and game.player.global_position == outside, "progression gate denies early entry: "+room)
			game.player.global_position = outside
			game.player.level = 100
			var cls: String = game.player.class_id
			var gate_build: Dictionary = game.player.build()
			gate_build[Rooms.Orders.CERT] = cls
			for skill_id in [str(Rooms.Proving.Mastery.ID), str(Rooms.Grand.Arts.ID)]:
				if not skill_id in gate_build.learned:gate_build.learned.append(skill_id)
			# Completed encounter records prevent unrelated combat during the geometry check.
			for n in 2:
				game.flags.chests.append(Rooms.Proving.key(cls,n))
				game.flags.chests.append(Rooms.Eternal.key(cls,n))
				game.flags.chests.append(Rooms.Forgotten.key(n))
			for n in 3:game.flags.chests.append(Rooms.Grand.key(cls,n))
			for id in Rooms.Eternal.SOURCES:game.flags.chests.append(Rooms.Bark.claim_key(id))
			game.flags.chests.append(Rooms.Eternal.research_key(cls))
			game.flags.chests.append(Rooms.Skyroot.SOLVED)
			gates_tested += 1
		var went: bool = Rooms.interact(game) and Rooms.at(game.player.global_position) == room and game.zone_at(game.player.global_position) == Rooms.LIST[room].name
		var spot := PhysicsPointQueryParameters3D.new()
		spot.position = game.player.global_position + Vector3(0, 0.5, 0)
		went = went and not space.intersect_point(spot).any(func(hit): return hit.collider is StaticBody3D)
		game.player.global_position = Rooms.entry_spot(room)
		went = went and Rooms.interact(game) and game.player.global_position.distance_to(Rooms.LIST[room].door) < 1.5
		if not went:
			print("room failed: ", room)
		rooms_ok = rooms_ok and went
		if room in gated_rooms:
			game.player.level = gate_level
			game.player.builds = gate_builds
			game.flags.chests = gate_chests
	game.flags.renaissance = house_before
	game.flags.coins = house_coins
	check(rooms_ok and direct_count==71 and gates_tested==4, "all 71 exterior buildings can be entered and left when eligible")
	var hidden_ok:=true
	var hidden_count:=0
	for room in Rooms.HiddenSites.PASSAGES:
		var links:Array=Rooms.HiddenSites.PASSAGES[room]
		for i in 2:
			game.dungeon._move(Rooms.root_stair(links[i]))
			for e in game.enemies:e.target=null
			var entered:bool=Rooms.interact(game) and Rooms.at(game.player.global_position)==room
			game.player.global_position=Rooms.root_exit(room,1-i)
			var exited:bool=Rooms.interact(game) and Rooms.at(game.player.global_position)==links[1-i]
			hidden_ok=hidden_ok and entered and exited
			hidden_count+=1
	check(hidden_ok and hidden_count==6,"all hidden root passages work in both directions")
	var caverns_ok:=true
	var cavern_edges:=0
	for room in Rooms.Bark.ROOMS:
		var links:Array=Rooms.Bark.ROOMS[room].links
		for i in links.size():
			game.dungeon._move(Rooms.Bark.exit_spot(Rooms.centre(room),i))
			for e in game.enemies:e.target=null
			var reached:bool=Rooms.interact(game) and Rooms.at(game.player.global_position)==links[i]
			caverns_ok=caverns_ok and reached
			cavern_edges+=1
	check(caverns_ok and cavern_edges==24,"every cavern exit reaches its authored destination")
	game.dungeon._move(was)
	game.player.global_position = Rooms.rest_spot("inn")
	game.player.hp = 1.0
	check(Rooms.interact(game) and game.player.hp == game.player.max_hp, "resting at the inn restores the party")
	var lodge_before: int = game.flags.coins
	game.player.global_position = Rooms.chest_spot("lodge_marsh")
	check(Rooms.interact(game) and game.flags.coins == lodge_before + 60 and not Rooms.interact(game), "a lodge chest opens once")
	var folk = load("res://scripts/items.gd").NPCS
	var indoors := true
	for pair in [["marigold", "inn"], ["sorrel", "store"], ["flint", "smithy"], ["nettle", "brewery"], ["miller", "mill"]]:
		indoors = indoors and Rooms.at(folk[pair[0]].at) == pair[1]
	check(indoors, "each keeper stands in their own room")
	game.player.global_position = was
	var cg_sky = load("res://scripts/cloudgrove.gd")
	var cg_people = load("res://scripts/items.gd").NPCS
	var cg_stood: Vector3 = game.player.global_position
	var cg_level_was: int = game.player.level
	var cg_money_was: int = game.flags.coins
	game.flags.chests.append("cg2b_test_road_open") # story gates have their own smoke (story_chain_smoke)
	for e in game.enemies:
		e.reset()
	game.player.global_position = cg_people.hopper.at + Vector3(0.4, 0, 1.2)
	game.flags.coins = 100
	game.player.level = 3
	check(not game.sky_ferry(true) and game.flags.coins == 100, "Cloudgrove needs level 8")
	game.player.level = 8
	check(game.sky_ferry(true) and game.flags.coins == 60 and game.zone_at(game.player.global_position) == "Cloudgrove", "the seed-pod flies to Cloudgrove for 40")
	check(game.enemies.all(func(e): return not cg_sky.holds(e.home) or cg_sky.WILDS.any(func(r): return r.has_point(Vector2(e.home.x - cg_sky.CENTRE.x, e.home.z - cg_sky.CENTRE.z)))), "only the wild islands hold creatures")
	# walk the islands in half steps from the landing
	var cg_start := Vector2i(Vector2(cg_sky.landing().x, cg_sky.landing().z) * 2.0)
	var cg_seen := {cg_start: true}
	var cg_queue: Array = [cg_start]
	var cg_probe_sky := PhysicsPointQueryParameters3D.new()
	var cg_strayed := false
	# A half-unit lattice can contain at most this many cells across all
	# authored rectangles, including their boundaries. Expansion increases
	# the finite budget but never permits cells beyond the walkable union.
	var cg_cell_budget:=0
	for rect in cg_sky.rects():
		cg_cell_budget+=ceili(rect.size.x*2.0+1.0)*ceili(rect.size.y*2.0+1.0)
	while not cg_queue.is_empty():
		var cell: Vector2i = cg_queue.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if cg_seen.has(next) or cg_seen.size() > cg_cell_budget:
				continue
			cg_probe_sky.position = Vector3(next.x * 0.5, 0.5, next.y * 0.5)
			if space.intersect_point(cg_probe_sky).any(func(hit): return hit.collider is StaticBody3D):
				continue
			if not [Vector2(-0.1, -0.1), Vector2(-0.1, 0.1), Vector2(0.1, -0.1), Vector2(0.1, 0.1)].any(func(o): return cg_sky.walkable(next.x * 0.5 + o.x, next.y * 0.5 + o.y)):
				print("strayed at ", Vector2(next) * 0.5) if not cg_strayed else null
				cg_strayed = true
				continue
			cg_seen[next] = true
			cg_queue.append(next)
	print("CLOUDGROVE_FLOOD_CELLS ",cg_seen.size(),"/",cg_cell_budget)
	check(not cg_strayed and cg_seen.size() <= cg_cell_budget, "nobody can walk off the islands")
	var cg_cut_off: Array = []
	var cg_goals := {}
	var cg_rooms2 = load("res://scripts/interiors.gd")
	for room in cg_rooms2.LIST:
		if cg_rooms2.HiddenSites.PASSAGES.has(room) or cg_rooms2.Bark.ROOMS.has(room):continue
		if cg_sky.holds(cg_rooms2.LIST[room].door):
			cg_goals[room] = [cg_rooms2.LIST[room].door, 1.4]
	for id in cg_people:
		if cg_sky.holds(cg_people[id].at):
			cg_goals[id] = [cg_people[id].at, 1.9]
	for id in cg_goals:
		if not cg_seen.keys().any(func(c): return Vector2(c.x * 0.5, c.y * 0.5).distance_to(Vector2(cg_goals[id][0].x, cg_goals[id][0].z)) < cg_goals[id][1]):
			cg_cut_off.append(id)
	if not cg_cut_off.is_empty():
		print("unreachable in Cloudgrove: ", cg_cut_off)
	var new_sky_doors: Array = cg_rooms2.LIST.keys().filter(func(id): return str(id).begins_with("cloudgrove_"))
	check(new_sky_doors.size() == 18 and new_sky_doors.all(func(id): return cg_goals.has(id)) and cg_goals.size() >= 50 and cg_cut_off.is_empty(), "every Cloudgrove door and person is reachable")
	check(["luma", "finch", "mira", "bellin", "aster"].all(func(n): return cg_sky.walkable(cg_people[n].at.x, cg_people[n].at.z)), "five new Cloudgrove townsfolk stand on walkable islands")
	var cloud_walks_valid := true
	for id in ["luma", "bellin", "finch", "aster", "mira"]:
		var route: Dictionary = game.town.WALKS.get(id, {})
		cloud_walks_valid = cloud_walks_valid and route.has("points") and route.has("speed")
		for point in route.get("points", []):
			cloud_walks_valid = cloud_walks_valid and cg_sky.walkable(point.x, point.z)
	check(cloud_walks_valid, "five Cloudgrove residents have fully walkable daily routes")
	var echoes = load("res://scripts/sky_secrets.gd")
	check(echoes.SITES.size() == 8 and echoes.valid_positions(), "all eight disputed sky records are on walkable Cloudgrove islands")
	var echo_flags := {"chests": []}
	var echo_unique := true
	for id in echoes.SITES:
		var site: Dictionary = echoes.SITES[id]
		echo_unique = echo_unique and echoes.nearby(site.at, echo_flags) == id
		echo_unique = echo_unique and not echoes.discover(echo_flags, id).is_empty()
		echo_unique = echo_unique and echoes.nearby(site.at, echo_flags) == ""
		echo_unique = echo_unique and echoes.discover(echo_flags, id).is_empty()
	check(echo_unique and echoes.discovered(echo_flags).size() == 8, "sky records can be found once, persist and cannot pay twice")
	check(["luma", "bellin", "finch", "aster", "mira"].all(func(id): return echoes.keeper_response(echo_flags, id) != ""), "five sky keepers acknowledge recovered local histories")
	check(echoes.keeper_response({"chests": []}, "mira") == "", "sky keepers do not spoil undiscovered histories")
	check(echoes.discovered({"chests": []}).is_empty() and echoes.discovered({}).is_empty(), "new saves and old saves hide undiscovered sky histories")
	check(game.sky_secret_nodes.size() == 8 and game.sky_secret_nodes.keys().all(func(id): return is_instance_valid(game.sky_secret_nodes[id])), "each sky record has a visible in-world marker")
	var moments = load("res://scripts/world_moments.gd")
	check(moments.valid_sites(), "historical clue trails and village events belong to their authored regions")
	var trace_flags: Dictionary = {"chests": [], "bag": {"feather": 4, "kite_silk": 4}, "community_gatherings": {}}
	var trace_ok := true
	for key in moments.TRAILS:
		var steps: Array = moments.TRAILS[key].steps
		trace_ok = trace_ok and moments.clue_count(trace_flags, key) == 0
		for index in steps.size():
			var near: Array = moments.near_clue(steps[index].at, trace_flags)
			trace_ok = trace_ok and near == [key, index]
			trace_ok = trace_ok and not moments.take_clue(trace_flags, key, index).is_empty()
			trace_ok = trace_ok and moments.take_clue(trace_flags, key, index).is_empty()
		trace_ok = trace_ok and moments.clue_count(trace_flags, key) == steps.size()
	check(trace_ok, "Fogwood and Weeping Roots clue trails reveal in order and never reward twice")
	var events_ok := true
	for event_id in moments.EVENTS:
		events_ok = events_ok and moments.near_event(moments.EVENTS[event_id].at) == event_id
		events_ok = events_ok and not moments.hold_event(trace_flags, event_id).is_empty()
		events_ok = events_ok and moments.event_count(trace_flags, event_id) == 1
		events_ok = events_ok and moments.event_available(trace_flags, event_id)
		events_ok = events_ok and not moments.hold_event(trace_flags, event_id).is_empty()
		events_ok = events_ok and moments.event_count(trace_flags, event_id) == 2
		events_ok = events_ok and not moments.event_available(trace_flags, event_id)
		events_ok = events_ok and moments.hold_event(trace_flags, event_id).is_empty()
	check(events_ok, "village gatherings consume resources, repeat when funded and cannot give free rewards")
	var total_trail_clues := 0
	for trail in moments.TRAILS.values():
		total_trail_clues += trail.steps.size()
	check(game.world_moment_nodes.size() == total_trail_clues and game.village_event_nodes.size() == 2, "regional clues and two gatherings render in-world interaction scenery")



	var cg_quests8: Array = ["cg_nursery", "cg_silks", "cg_routes", "cg_bellhouse", "cg_stargap"]
	check(cg_quests8.all(func(q): return Items.QUESTS.has(q) and Items.NPCS.has(Items.QUESTS[q].giver)), "five new Cloudgrove quest givers have registered quests")
	check(["dewdrift", "kitefen", "driftglass"].all(func(id): return cg_rooms2.FINDS.has(id) and cg_rooms2.gather_spot(id, 0).distance_to(cg_rooms2.gather_spot(id, 1)) > 2.0), "three Cloudgrove interiors have paired discoverable caches")
	var sky_new_rooms := ["dewdrift", "cloudbell", "kitefen", "zephyr", "driftglass"]
	var sky_inspections := true
	for room_id in sky_new_rooms:
		game.player.global_position = cg_rooms2.inspect_spot(room_id)
		var lore_action: String = "academy_mastery_record" if room_id in cg_rooms2.Orders.SOURCES else ("academy_research" if room_id in cg_rooms2.Dissertation.SOURCES else "inspect")
		sky_inspections = sky_inspections and cg_rooms2.INSCRIPTIONS.has(room_id) and cg_rooms2.action(game) == [lore_action, room_id] and not cg_rooms2.prompt(game).is_empty()
	check(sky_inspections, "five new Cloudgrove interiors have readable local lore")
	check([["aurel", "throne"], ["zephyra", "guild"], ["cirro", "perch"], ["tamsin", "reeve"], ["sedge", "netmender"]].all(func(p): return cg_rooms2.at(cg_people[p[0]].at) == p[1]), "each Cloudgrove keeper stands indoors")
	game.player.global_position = cg_people.gale.at + Vector3(0, 0, 1.2)
	check(game.sky_ferry(false) and game.zone_at(game.player.global_position) == "Chimecross", "the pod brings you home free")
	game.player.global_position = cg_stood
	game.player.level = cg_level_was
	game.flags.coins = cg_money_was
	var Story = load("res://scripts/cloudgrove.gd")
	var story_was: Dictionary = game.flags.duplicate(true)
	var xp_was := [game.player.level, game.player.xp]
	game.flags.quests = {}
	game.flags.sky = ""
	game.flags.sky_rep = 0
	check(game.town.quest_of("aurel") == "" and game.town.quest_of("hale") == "cg_watch", "the Regent waits for the island quests")
	check(not game.town.choose_sky("tie"), "no choice before the anchor is free")
	var low_bat: Node = game.enemies.filter(func(e): return e.kind == "bat" and e.home.z > -100.0)[0]
	var high_bat: Node = game.enemies.filter(func(e): return e.kind == "bat" and Story.holds(e.home))[0]
	game.town.accept("cg_watch")
	game.town.on_kill(low_bat)
	var low_count: int = game.town.progress("cg_watch")
	high_bat.global_position = high_bat.home
	game.town.on_kill(high_bat)
	check(low_count == 0 and game.town.progress("cg_watch") == 1, "only sky creatures count for sky quests")
	for q in ["cg_watch", "cg_chimes"]:
		game.flags.quests[q] = {"n": 5, "done": false}
		game.town.finish(q)
	check(game.flags.sky_rep >= 200 and game.town.quest_of("aurel") == "cg_anchor", "quests earn reputation and open the Regent's")
	check(Story.dye_open("skyweave", game.flags) and not Story.dye_open("mistmint", game.flags), "dyes unlock with reputation")
	game.flags.quests["cg_anchor"] = {"n": 1, "done": false}
	game.town.finish("cg_anchor")
	check(game.town.choose_sky("free") and not game.town.choose_sky("tie") and game.flags.sky == "free", "the choice is made once")
	check(Story.dye_open("unbound", game.flags) and not Story.dye_open("rootbound", game.flags), "each ending has its own dye")
	game.flags.look = {}
	var plain_id: String = game.player.look_id()
	game.flags.look = {"dye": "unbound"}
	var dyed_id: String = game.player.look_id()
	check(dyed_id != plain_id and "~c8a0ff" in dyed_id and load("res://scripts/look.gd").compose(dyed_id, 0, 0) != null, "a dye changes the look of any class")
	var door: Vector3 = load("res://scripts/zones.gd").DUNGEONS.undercroft.door
	check([0.0, 0.6, 1.2].all(func(dz): return Story.walkable(door.x - 1.4, door.z + 1.4 + dz)), "leaving the Undercroft keeps the whole party on the island")
	game.flags = story_was
	game.player.level = xp_was[0]
	game.player.xp = xp_was[1]
	game.update_world()
	var Knights = load("res://scripts/items.gd").NPCS
	var Layers = load("res://scripts/look.gd")
	var armoured: Array = Knights.keys().filter(func(id): return "skyguard" in Knights[id].sheet)
	var knight_ref: Image = Layers.compose("look:plate0.helm.hammer0", 0, 0)
	check(armoured.size() == 5 and armoured.all(func(id): return Layers.compose(Knights[id].sheet, 0, 0).get_data() != knight_ref.get_data()), "five Skyguard knights wear their own armour")
	var Wares = load("res://scripts/items.gd")
	var Fit = load("res://scripts/look.gd")
	var stock: Array = Wares.SHOPS.sky
	check(stock.size() == 10 and Wares.NPCS.zephyra.shop == "sky" and stock.all(func(id): return Wares.ITEMS[id].req == 8 and ResourceLoader.exists("res://art/icons/%s.png" % Wares.ITEMS[id].icon)), "Zephyra sells ten level 8 pieces with icons")
	var kinds_sold: Array = stock.filter(func(id): return Wares.ITEMS[id].slot == "weapon").map(func(id): return Wares.ITEMS[id].type)
	check(load("res://scripts/skills.gd").KITS.values().all(func(k): return k.weapon in kinds_sold), "there is a new weapon for every class")
	var all_draw := true
	for id in stock:
		var it: Dictionary = Wares.ITEMS[id]
		if it.slot == "armour":
			for weapon in ["staff3", "sword3", "bow3", "hammer3", "hook3"]:
				for dir in [0, 4]:
					all_draw = all_draw and Fit.compose("look:%s.%s.%s" % [it.art, it.hat, weapon], dir, 11).get_used_rect().size.y > 30
	check(all_draw, "every new armour draws with every new weapon")
	var keep_flags: Dictionary = game.flags.duplicate(true)
	var keep_level: int = game.player.level
	for e in game.enemies:
		e.reset()
	Wares.add(game.flags, "a_sky_plate", 1)
	game.player.level = 5
	check(not game.town.use("a_sky_plate"), "level 8 gear cannot be worn early")
	game.player.level = 8
	game.flags.look = {}
	check(game.town.use("a_sky_plate") and "sky_plate.skybastion" in game.player.look_id(), "worn armour brings its own helm")
	game.flags = keep_flags
	game.player.level = keep_level
	game.player.refresh_stats()
	var Land = load("res://scripts/biome.gd")
	var fresh: Array = Land.ground_images()
	var current := true
	for i in 4:
		var path: String = Land.BAKED % ["tone_a", "tone_b", "flecks", "mask"][i]
		current = current and ResourceLoader.exists(path) and load(path).get_data() == fresh[i].get_data()
	check(current, "baked map textures match biome.gd (rerun with --bake if not)")
	var solid := func(spot: Vector3) -> bool:
		var probe := PhysicsPointQueryParameters3D.new()
		probe.position = spot
		return space.intersect_point(probe).any(func(hit): return hit.collider is StaticBody3D)
	var blocked: Array = []
	for road in Land.roads():
		for pt in road:
			var here := Vector3(pt.x, 0.5, pt.y)
			var gated: bool = absf(pt.x - 42.0) < 1.5      # the tower gate
			if not gated and solid.call(here):
				blocked.append(pt)
	if not blocked.is_empty():
		print("blocked road points: ", blocked)
	check(blocked.is_empty(), "winding roads are walkable")
	# without fast travel everything must be reachable on foot from the village
	var cell := 0.5
	var start := Vector2i(Vector2(0.6, 3.0) / cell)
	var reached := {start: true}
	var queue: Array = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		for step in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var next: Vector2i = at + step
			if reached.has(next) or not Land.WORLD.has_point(Vector2(next) * cell):
				continue
			reached[next] = not solid.call(Vector3(next.x * cell, 0.5, next.y * cell))
			if reached[next]:
				queue.append(next)
	var goals: Array = game.WAYSTONES.values().map(func(v): return v + Vector3(0, 0, 1.2))
	# Disconnected crownland entrances have their own real streamed-region flood fill in crownlands_smoke.
	goals.append_array(load("res://scripts/zones.gd").DUNGEONS.values().filter(func(d): return d.door.z > -100.0 and load("res://scripts/lebellia_ring.gd").at(d.door)=="").map(func(d): return d.door + Vector3(0, 0, 1.0)))
	var cut_off: Array = goals.filter(func(v): return not reached.get(Vector2i((Vector2(v.x, v.z) / cell).round()), false))
	if not cut_off.is_empty():
		print("unreachable: ", cut_off)
	check(cut_off.is_empty(), "every mainland waystone and dungeon door is reachable on foot")
	var moved: Array = []
	for e in game.enemies:
		var p3: Vector3 = e.home
		if p3.z > 80.0:
			continue
		var home_land := ""
		for entry in Land.LANDS:
			if (entry[1] as Rect2).has_point(Vector2(p3.x, p3.z)):
				home_land = entry[0]
				break
		if home_land != "" and Land.land(p3) != home_land:
			moved.append([p3, home_land, Land.land(p3)])
	if not moved.is_empty():
		print("moved by borders: ", moved)
	check(moved.is_empty(), "the wandering borders leave every creature in its own land")
	game.flags = game.fresh_flags()
	game.choose_class("hammer")
	game.ensure_gear()
	var buddy: Node = game.allies[0]
	p.level = 1
	buddy.match_level(true)
	var young_hp: float = buddy.max_hp
	var young_power: float = buddy.power()
	p.level = 30
	buddy.match_level(true)
	check(buddy.level == 30 and buddy.max_hp > young_hp * 3.0 and buddy.power() > young_power * 5.0, "companions keep the level of the frog who recruits them")
	var run: Node = game.dungeon
	var quiet := true
	for which in Far.DUNGEONS:
		if which == "belfry":
			continue
		var d: Dictionary = Far.DUNGEONS[which]
		p.level = d.level
		p.alive = true
		p.hp = p.max_hp
		p.global_position = d.door + Vector3(0, 0, 1.0)
		if which=="siltvault":
			check(not run.enter(which),"Siltbound Vault requires the Willowmere chapter")
			game.flags.willowmere_journey={"phase":3,"defeated":[],"sluices":["west","east"],"choice":"share","patrol":false,"patrols":0}
		quiet = quiet and run.prompt().contains(d.name) and run.interact() and run.floor_no == 1 and game.zone_at(p.global_position) == d.name
		for n in range(1, d.floors + 1):
			if n > 1:
				p.global_position = run.stair()
				quiet = quiet and run.interact() and run.floor_no == n
			for echo in run.foes:
				echo.take_damage(9999999.0, "none")
			run._process(0.1)
		quiet = quiet and run.final_floor() and run.cleared and game.flags.dungeons.get(which, 0) == 1
		p.global_position = run.stair()
		quiet = quiet and not run.interact()
		p.global_position = run.exit_spot()
		quiet = quiet and run.interact() and not run.inside() and p.global_position.distance_to(d.door) < 2.0
	check(quiet, "all %d finite dungeons run to their guardian and back" % (Far.DUNGEONS.size()-1))
	game.save_game()
	game.flags.dungeons = {}
	check(game.load_game() and game.flags.dungeons.size() == Far.DUNGEONS.size()-1, "dungeon victories are saved")
	var far_save := FileAccess.open(game.save_path, FileAccess.WRITE)
	far_save.store_string(before_far)
	far_save.close()
	check(game.load_game(), "state restored after far checks")

	game.hud.windows.wear("hat", "wizard")
	check(p.look_id().begins_with("look:") and p.look_id().contains(".wizard."), "wardrobe changes the avatar")
	game.save_game()
	game.flags.look = {}
	check(game.load_game() and game.flags.look.get("hat", "") == "wizard", "look is saved")
	game.hud.windows.plain_look()
	check(p.look_id() == p.class_id, "original look can be restored")

	game.hud.set_paused(true)
	check(world.get_tree().paused and game.input_locked(), "pause stops the game")
	game.hud.set_paused(false)

	# Wave 69 unstuck: hop back to safe ground, solo and out of combat only
	for e in game.enemies:
		e.target = null
	var coins_before_unstuck: int = game.flags.coins
	game.last_safe_ground = Vector3(0.6, 0, 1.8)
	p.global_position = Vector3(6.6, 0, 1.8)
	check(game.unstuck() == "" and p.global_position == Vector3(0.6, 0, 1.8), "unstuck returns the frog to safe ground")
	check(game.flags.coins == coins_before_unstuck, "unstuck never touches Chimes")
	p.global_position = Vector3(6.6, 0, 1.8)
	check(game.unstuck() != "" and p.global_position == Vector3(6.6, 0, 1.8), "unstuck cooldown refuses a second hop")
	game._unstuck_at_msec = -100000
	game.dungeon.floor_no = 1
	check(game.unstuck() != "" and p.global_position == Vector3(6.6, 0, 1.8), "unstuck refuses inside a dungeon")
	game.dungeon.floor_no = 0
	game.last_safe_ground = Vector3(100.6, 0, 1.8)
	check(game.unstuck() != "" and p.global_position == Vector3(6.6, 0, 1.8), "unstuck cannot stand in for a ferry")
	game.last_safe_ground = Vector3(0.6, 0, 1.8)

	# Wave 70 auto-run: latched direction walks hands-free, hands cancel it
	p.position = Vector3(0, 0, 2)
	p.face(Vector3(1, 0, 0))
	p.toggle_auto_run()
	check(p.auto_run.length() > 0.99 and p.auto_run.x > 0.9, "auto-run latches the facing direction standing still")
	await wait(0.5)
	check(p.position.x > 1.0, "auto-run walks with no hands on the keys")
	p.toggle_auto_run()
	check(p.auto_run == Vector2.ZERO, "auto-run toggles off")
	p.auto_run = Vector2.RIGHT
	p.touch_input = Vector2.LEFT
	await physics_steps(3)
	check(p.auto_run == Vector2.ZERO, "manual input cancels auto-run")
	p.touch_input = Vector2.ZERO
	p.auto_run = Vector2.RIGHT
	game.hud.set_paused(true)
	await frames(3)
	check(p.auto_run == Vector2.ZERO, "pause clears auto-run so it cannot resume itself")
	game.hud.set_paused(false)
	p.auto_run = Vector2.RIGHT
	p.dodge()
	check(p.auto_run == Vector2.ZERO, "dodge cancels auto-run")
	p.position = Vector3(6.6, 0, 1.8)

	# Wave 73 party Follow: toggle, steering, cancellation on real ticks.
	await party_follow_checks()
	p.position = Vector3(6.6, 0, 1.8)

	# live fight: enemy attacks, allies help, knockout and respawn
	# (backlog #52: the ally is a species companion now, not a frog)
	for a in game.allies:
		a.process_mode = Node.PROCESS_MODE_PAUSABLE
		a.recruited = a.class_id == "orra"
		a.visible = a.recruited
	var foe: Node = game.enemies[2]
	foe.process_mode = Node.PROCESS_MODE_PAUSABLE
	foe.reset()
	foe.max_hp = 2000.0
	foe.hp = 2000.0
	foe.home = Vector3(0, 0, 10)
	foe.global_position = foe.home
	p.global_position = foe.global_position + Vector3(-1.0, 0, 0)
	for a in game.allies:
		if a.recruited:
			a.global_position = p.global_position + Vector3(-1.0, 0, 0.6)
	p.shield = 0.0
	p.hp = p.max_hp
	var hit := false
	for i in 40:
		await wait(0.1)
		hit = hit or p.hp < p.max_hp or p.shield > 0.0 or game.allies.any(func(a): return a.recruited and a.hp < a.max_hp)
	check(hit, "enemy attacks the party")
	check(foe.hp < foe.max_hp, "allies fight back")
	p.take_damage(99999, "none")
	check(not p.alive, "player can be knocked out")
	await wait(3.5)
	check(p.alive and p.global_position.x < 6.0, "player respawns in village")
	game.hud.toggle_skills()
	check(world.get_tree().paused and game.input_locked(), "skill screen pauses the game")
	game.hud.toggle_skills()
	field_wardrobe_checks()
	await chimecross_checks()
	chapter_one_checks()
	progression_depth_checks()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("selftest failures: ", fails)
	world.get_tree().quit(1 if fails else 0)
