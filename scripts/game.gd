extends Node
## Rules: party, enemies, targeting, story, gathering, crafting, saving, respawn.

const Data := preload("res://scripts/data.gd")
const Renaissance := preload("res://scripts/renaissance_journeys.gd")
const Skills := preload("res://scripts/skills.gd")
const Hero := preload("res://scripts/hero.gd")
const Unit := preload("res://scripts/unit.gd")
const Ally := preload("res://scripts/ally.gd")
const Enemy := preload("res://scripts/enemy.gd")
const Combat := preload("res://scripts/combat.gd")
const Hud := preload("res://scripts/hud.gd")
const Sfx := preload("res://scripts/sfx.gd")
const AudioSettings := preload("res://scripts/audio_settings.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Weather := preload("res://scripts/weather.gd")
const Chorling := preload("res://scripts/chorling.gd")
const ChorlingProfiles := preload("res://scripts/chorling_profiles.gd")
const ChorlingGuide := preload("res://scripts/chorling_guide.gd")
const ChorlingAbilities := preload("res://scripts/chorling_abilities.gd")
const DrizzletPrologue := preload("res://scripts/drizzlet_prologue.gd")
const CompanionSwap := preload("res://scripts/companion_swap.gd")
const LivingWorld := preload("res://scripts/living_world.gd")
const Murmur := preload("res://scripts/murmur.gd")
const Town := preload("res://scripts/town.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")
const Mastery := preload("res://scripts/mastery.gd")
const Dungeon := preload("res://scripts/dungeon.gd")
const Zones := preload("res://scripts/zones.gd")
const Interiors := preload("res://scripts/interiors.gd")
const Cloudgrove := preload("res://scripts/cloudgrove.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Willowmere := preload("res://scripts/willowmere.gd")
const Lebellia := preload("res://scripts/lebellia.gd")
const M24 := preload("res://scripts/m24_finale.gd")
const Look := preload("res://scripts/look.gd")
const Items := preload("res://scripts/items.gd")
const Lore := preload("res://scripts/lore.gd")
const Heritage := preload("res://scripts/heritage.gd")
const Community := preload("res://scripts/community.gd")
const ChorusEncounter := preload("res://scripts/chorus_encounter.gd")
const Online := preload("res://scripts/online.gd")
const WorldPresence := preload("res://scripts/world_presence.gd")
const SkySecrets := preload("res://scripts/sky_secrets.gd")
const WorldMoments := preload("res://scripts/world_moments.gd")
const SaveStore := preload("res://scripts/save_store.gd")
const PlayerName := preload("res://scripts/player_name.gd")
## Saves from before the five callings.
const OLD_CLASSES := {"priest": "bellstaff", "fire": "bellstaff", "archer": "bow", "lightning": "blades", "knight": "hammer", "earth": "hammer", "ice": "windhook"}

const HOME := Vector3(0.6, 0, 1.8)
const FLOURPUFF_KIND := "flourpuffmarmot"
const FLOURPUFF_HOME := Vector3(0.0, 0.0, -21.2)
const FLOURPUFF_POCKET := Rect2(-4.5, -23.8, 8.6, 4.3)
const BOSS_AT := Vector3(55, 0, 1)
const ChapterOne := preload("res://scripts/chapter_one.gd")
const StoryPages := preload("res://scripts/story_pages.gd")
const WORKBENCH := Vector3(-8, 0, -1.6)
## Waystones are remembered when touched. Travel itself will come from an NPC or an item.
const WAYSTONES := {
	"Chimecross": Vector3(-3.4, 0, 5.2), "Orchard Boughs": Vector3(24.5, 0, -2.4), "Tower Gate": Vector3(39.5, 0, 4.6),
	"Weeping Roots": Vector3(24.5, 0, 33), "Fogwood": Vector3(24.5, 0, -33), "Rimeshelf": Vector3(-9, 0, -34), "Storm Crown": Vector3(83, 0, 3.5),
	"Reedmarsh": Vector3(135, 0, -37.8), "Amber Fields": Vector3(135, 0, 34.2), "Glasswater Shore": Vector3(195, 0, -37.8),
	"Emberdeep": Vector3(195, 0, 34.2), "Starfall Heights": Vector3(255, 0, -37.8), "The Silent Root": Vector3(255, 0, 34.2),
}
## Enemies in these regions start at a higher level.
const ZONE_LEVEL := {"Chimecross": 1, "Orchard Boughs": 1, "Weeping Roots": 3, "Fogwood": 5, "Rimeshelf": 6, "Bell Tower": 5, "Storm Crown": 8,
	"Reedmarsh": 12, "Amber Fields": 17, "Glasswater Shore": 22, "Emberdeep": 28, "Starfall Heights": 34, "The Silent Root": 42}
## kind, x, z, elite
const SPAWNS := [
	["imp", 13, -3], ["imp", 16, 4], ["imp", 19, -5], ["imp", 27, -3], ["imp", 31, 6], ["bat", 24, -11], ["bat", 29, 10], ["golem", 36, -8], ["golem", 34, 15, true],
	["golem", 14, 31], ["imp", 29, 40], ["beetle", 36, 31], ["beetle", 47, 40], ["golem", 55, 33], ["imp", 62, 41], ["golem", 48, 30, true],
	["wisp", 13, -33], ["wisp", 30, -31], ["bat", 38, -39], ["wisp", 46, -34], ["bat", 55, -43], ["wisp", 63, -31], ["wisp", 28, -43, true],
	["golem", -4, -31], ["wisp", -16, -33], ["wisp", 3, -33], ["golem", -19, -46, true],
	["beetle", 85, -10], ["beetle", 94, 8], ["bat", 88, 18], ["golem", 99, -22], ["beetle", 97, 36], ["bat", 84, -34], ["golem", 96, -14, true],
	["snarl", 34, 7], ["snarl", 20, 42], ["snarl", 66, 33], ["knell", 40, -42], ["knell", 69, -29],
	["shrill", -18, -37], ["shrill", 90, 26], ["shrill", 106, -27], ["knell", 105, 6], ["snarl", 95, -34],
]
## Critters that grew out of lost bells, old roots and trapped echoes.
const WAKING_TREE := [
	["pealbud", Vector3(17, 0, -13)], ["pealbud", Vector3(29, 0, -13)], ["pealbud", Vector3(34, 0, 11)],
	["rainwick", Vector3(16, 0, 28)], ["rainwick", Vector3(26, 0, 39)], ["rainwick", Vector3(45, 0, 43)],
	["echoburl", Vector3(17, 0, -28)], ["echoburl", Vector3(34, 0, -26)], ["echoburl", Vector3(50, 0, -39)],
]
## World items.
const ITEMS := [
	{"id": "wood1", "type": "wood", "pos": Vector3(15, 0, -6)}, {"id": "wood2", "type": "wood", "pos": Vector3(26, 0, 7)},
	{"id": "wood3", "type": "wood", "pos": Vector3(35, 0, -3)},
	{"id": "silver1", "type": "silver", "pos": Vector3(22, 0, -41)}, {"id": "silver2", "type": "silver", "pos": Vector3(-14, 0, -42)},
	{"id": "dew", "type": "dew", "pos": Vector3(-16, 0, 12)},
	{"id": "north", "type": "sluice", "pos": Vector3(93, 0, -18)}, {"id": "south", "type": "sluice", "pos": Vector3(52, 0, 40)},
	{"id": "winch", "type": "winch", "pos": Vector3(9.8, 0, 21.6)},
	{"id": "cache", "type": "cache", "pos": Vector3(40, 0, 43)},
]
## Legacy square keep-clear points (main.gd scenery): the frog
## recruits who stood here retired in backlog #52, but the square
## stays open ground either way.
const RECRUIT_SPOTS := [Vector3(-3.0, 0, 1.8), Vector3(2.6, 0, 3.0), Vector3(-0.2, 0, -2.4), Vector3(-3.2, 0, -2.2), Vector3(3.6, 0, 0.4), Vector3(-1.6, 0, 3.6), Vector3(1.4, 0, 4.4)]

var world: Node3D
var player: Node3D
var combat: Node3D
var hud: CanvasLayer
var sfx: Node
var allies: Array = []
var enemies: Array = []
var dungeon: Node
var villager := Sprite3D.new()
var target: Node3D
var target_ring: MeshInstance3D
var boss: Node3D
## Story, inventory and world progress. Everything here is saved.
var flags := {}
var chorlings := {}
## Session-only hear/show-map cooldowns (backlog #45); never saved.
var chorling_ability_state := {}
## Session-only map marker left by the last show-map ask; drawn by
## minimap.gd, expires on its own, never saved.
var chorling_map_marker := {}
## Session-only player map pin (Wave 71): click the big chart to drop
## it, drawn by minimap.gd on chart + minimap. INF = no pin. Never saved.
var map_pin := Vector3.INF
var town: Node
var guardians := {}
var item_nodes := {}
var waystones: Array = ["Chimecross"]
## Session-only unstuck anchor (Wave 69): the last ground the frog
## demonstrably walked to while safe. Never saved, never a travel verb:
## the hop back is short, gated, and cannot stand in for a ferry.
var last_safe_ground := HOME
var _safe_sample := 0.0
var _unstuck_at_msec := -100000
var death_timer := 0.0
var trauma := 0.0
var gamepad: Node
var heritage_nodes := {}
var sky_secret_nodes := {}
var world_moment_nodes := {}
var village_event_nodes := {}
var fieldwork_nodes := {}
var marsh_record_node: Node3D
var marsh_reply_node: Node3D
var marsh_crossing_node: Node3D
var marsh_care_node: Node3D
var chorus_active := ""
var chorus_phase := -1
var chorus_foes: Array = []
var online
var shared_presence
var last_discovery_zone := "Chimecross"

var started := false
var save_path := "user://save.json"
# A realm launch is always separate from local archive and solo progression.
# Even invalid or refused explicit realm configuration cannot fall into solo.
var persistent_realm := WorldPresence.realm_requested()
var realm_next_level_xp := 1

func realm_apply_character(calling: String, handle: String) -> void:
	if not persistent_realm or not Data.CLASSES.has(calling): return
	flags.gear = {}
	player.set_class(calling)
	flags.player_name = handle
	ensure_gear()
	player.refresh_stats()
	hud.rebuild_hotbar()

func realm_apply_progression(snapshot: Dictionary) -> void:
	if not persistent_realm or snapshot.get("scope") != "verified_character": return
	player.level = clampi(WorldPresence._num(snapshot.get("level"), 1), 1, Skills.LEVEL_CAP)
	player.xp = maxi(0, WorldPresence._num(snapshot.get("xp")))
	realm_next_level_xp = maxi(1, WorldPresence._num(snapshot.get("next_level_xp"), 1))
	flags.coins = maxi(0, WorldPresence._num(snapshot.get("coins")))
	# The local bag, quests, builds and companion data never represent or
	# seed the online ledger. Full server inventory UI is a later gate.
	player.refresh_stats()

func _realm_start_calling(id: String, chosen_name: String) -> void:
	if started or not Data.CLASSES.has(id): return
	flags = fresh_flags()
	flags.bag = {}
	flags.coins = 0
	flags.player_name = chosen_name
	waystones = ["Chimecross"]
	player.level = 1
	player.xp = 0
	player.builds = {}
	player.alive = true
	player.global_position = HOME
	player.set_class(id)
	ensure_gear() # Starter visuals only, no account equipment mutation.
	# Local quest monsters/pickups are not actors in this server-led slice.
	for foe in enemies:
		if is_instance_valid(foe):
			foe.hide()
			foe.collision_layer = 0
			foe.collision_mask = 0
			foe.set_physics_process(false)
	for item in item_nodes.values():
		if is_instance_valid(item): item.hide()
	started = true
	hud.close_menus()
	hud.rebuild_hotbar()
	hud.banner("Chimecross realm candidate", "Account progress only. Local archive unchanged.")
	shared_presence.activate()

var last_save_notice_msec := -300000
var last_save_fail_notice_msec := -300000
const DEFAULT_UI_SKIN := "storybook"

var options := {"volume": 0.7, "music": true, "shake": true, "numbers": true, "touch": "auto", "ui": 1.0, "ui_skin": DEFAULT_UI_SKIN, "compact_hud": false, "hud_profile": "adaptive", "reduced_motion": false, "readable_text": false, "ui_sounds": true, "music_volume": 1.0, "ambience_volume": 1.0, "sfx_volume": 1.0, "touch_hand": "right", "touch_size": "normal", "touch_opacity": "full", "cam_zoom": 1.0, "minimap_span": 36.0}

func setup(w: Node3D, p: Node3D) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = w
	player = p
	flags = fresh_flags()
	sfx = Sfx.new()
	add_child(sfx)
	combat = Combat.new()
	combat.game = self
	combat.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.add_child(combat)
	# QA 2026-12-21 prim diet: default TorusMesh is 64x32 = 4096
	# prims for a 1 m ground ring, shadow-casting into both PSSM
	# splits. 24x6 = 288 prims, glow ring casts no shadow (target
	# ring precedent), silhouette identical at authored camera.
	var mark := TorusMesh.new()
	mark.inner_radius = 0.42
	mark.outer_radius = 0.52
	mark.rings = 24
	mark.ring_segments = 6
	var mi := MeshInstance3D.new()
	mi.mesh = mark
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = combat.glow(Color.WHITE, 1.4)
	mi.scale.y = 0.2
	mi.position.y = 0.06
	player.add_child(mi)
	# Wave 43: one gold ground ring marks the current target foe (the
	# nameplate alone was easy to lose in a crowd); hidden with no target,
	# so it costs a draw call only while something is targeted.
	var tring := TorusMesh.new()
	tring.inner_radius = 0.5
	tring.outer_radius = 0.62
	tring.rings = 24
	tring.ring_segments = 6
	target_ring = MeshInstance3D.new()
	target_ring.mesh = tring
	target_ring.material_override = combat.glow(Color("ffd84a"), 1.4)
	target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target_ring.scale.y = 0.2
	target_ring.visible = false
	world.add_child(target_ring)
	player.died.connect(_on_player_died)
	Unit.setup_sprite(villager, Hero.sheet_frame("sage", 0, 0))
	villager.pixel_size = Hero.PIXEL
	villager.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
	villager.position = Vector3(2.8, 0, -1.4)
	world.add_child(villager)
	_label3d(Vector3(2.8, 2.1, -1.4), "Elder Wren", Color("ffe9a8"))
	_label3d(Vector3(-8, 2.9, -2.2), "Treehouse workbench", Color("bfe8c0"))
	for i in SPAWNS.size():
		var e: Array = SPAWNS[i]
		var at := Vector3(e[1], 0, e[2])
		var foe := _spawn(e[0], at, ZONE_LEVEL[zone_at(at)])
		if e.size() > 3:
			foe.make_elite()
		elif i % 2 == 0:       # every other creature has a packmate
			var beside := at + Vector3(2.0, 0, 1.4)
			if zone_at(beside) == zone_at(at):
				_spawn(e[0], beside, ZONE_LEVEL[zone_at(at)])
	var hinterland=preload("res://scripts/hinterland_data.gd")
	for f in hinterland.HOME_FOES:
		var e:=_spawn(f[0],f[1],f[2])
		e.local_pocket=(hinterland.HOME[f[3]][1] as Rect2).grow(-1)
		e.local_zone="Chimecross"
	for f in hinterland.SKY_FOES:
		var e:=_spawn(f[0],Cloudgrove.CENTRE+Vector3(f[1],0,f[2]),f[3])
		var r:Rect2=hinterland.SKY[f[4]][1]
		e.local_pocket=Rect2(r.position+Vector2(Cloudgrove.CENTRE.x,Cloudgrove.CENTRE.z),r.size).grow(-1)
		e.local_zone="Cloudgrove"
	for f in WAKING_TREE:
		_spawn(f[0], f[1], ZONE_LEVEL[zone_at(f[1])])
	for zone in Zones.LIST:
		for i in Zones.SPOTS.size():
			var foe := _spawn(Zones.foe_at(zone, i), Zones.spawn_at(zone, i), Zones.spawn_level(zone, i))
			if not Data.ENEMIES[foe.kind].get("wild", false):
				foe.title = "%s %s" % [zone.prefix, foe.title]
				foe.base_tint = zone.tint
			if i == Zones.ELDER:
				foe.make_elite()
	for f in Cloudgrove.FOES:
		var sky_foe := _spawn(f[0], Cloudgrove.CENTRE + Vector3(f[1], 0, f[2]), f[3])
		sky_foe.title = "Cloud %s" % sky_foe.title
		sky_foe.base_tint = Color(0.85, 1.0, 1.35)
		var style: Dictionary = Cloudgrove.foe_style(f)
		if not style.is_empty():
			sky_foe.title = style.title
			sky_foe.base_tint = style.tint
			if style.elite:
				sky_foe.make_elite()
	boss = _spawn("boss", BOSS_AT, 4)
	for it in ITEMS:
		item_nodes[it.id] = _item_node(it)
	for id in Heritage.SITES:
		heritage_nodes[id] = _heritage_marker(id)
	for id in SkySecrets.SITES:
		sky_secret_nodes[id] = _sky_secret_marker(id)
	for region in WorldMoments.TRAILS:
		for i in WorldMoments.TRAILS[region].steps.size():
			var key: String = WorldMoments.clue_key(region, i)
			var ink: Color = {"amber": Color("e9c478"), "glasswater": Color("8de8f7"), "emberdeep": Color("fa976b"), "starfall": Color("c1b0ff"), "silent_root": Color("c0aabf")}.get(region, Color("c4a0f9"))
			world_moment_nodes[key] = _story_marker(WorldMoments.TRAILS[region].steps[i].at, ink, "?")
	for id in WorldMoments.EVENTS:
		village_event_nodes[id] = _story_marker(WorldMoments.EVENTS[id].at, Color("f4d28e"), "!")
		_install_gathering_scenery(village_event_nodes[id])
	for region in WorldMoments.FIELDWORK:
		fieldwork_nodes[region] = _story_marker(WorldMoments.FIELDWORK[region].at, Color("9de6bd"), "+")
		_install_gathering_scenery(fieldwork_nodes[region])
	marsh_record_node = _story_marker(WorldMoments.MARSH_RECORD.at, Color("a3d8bb"), "?")
	marsh_reply_node = _story_marker(WorldMoments.MARSH_REPLY.at, Color("e6bb91"), "!")
	marsh_crossing_node = _story_marker(WorldMoments.MARSH_CROSSING.at, Color("b9d8f2"), "!")
	marsh_care_node = _story_marker(WorldMoments.MARSH_CARE.at, Color("a8dfc0"), "+")
	_install_gathering_scenery(marsh_care_node)
	for id in Data.GUARDIANS:
		var g: Dictionary = Data.GUARDIANS[id]
		guardians[id] = _spawn(id, g.at, g.level)
		_label3d(g.at + Vector3(0, 4.2, -1.0), g.bell, Color("ffd84a"))
	for id in Data.CHORLINGS:
		var c := Chorling.new()
		c.game = self
		c.id = id
		c.process_mode = Node.PROCESS_MODE_PAUSABLE
		world.add_child(c)
		chorlings[id] = c
	for i in Data.MURMURS.size():
		var m := Murmur.new()
		m.game = self
		m.index = i
		m.position = Data.MURMURS[i]
		m.process_mode = Node.PROCESS_MODE_PAUSABLE
		world.add_child(m)
	_make_allies()
	town = Town.new()
	town.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(town)
	town.setup(self)
	dungeon = Dungeon.new()
	dungeon.game = self
	dungeon.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(dungeon)
	for id in Interiors.LIST:
		if Interiors.LIST[id].get("hinterland_local",false):continue
		_label3d(Interiors.LIST[id].door + Vector3(0, 2.0, 0.1), Interiors.LIST[id].name, Color("ffe9a8"))
	for id in Zones.DUNGEONS:
		var d: Dictionary = Zones.DUNGEONS[id]
		_label3d(d.door + Vector3(0, 2.7, 0), d.name if id == "belfry" else "%s  Lv%d" % [d.name, d.level], d.color.lightened(0.5))
	_label3d(Dungeon.STAIR + Vector3(0, 2.4, 0), "Stair up", Color("ffe9a8"))
	_label3d(Dungeon.EXIT + Vector3(0, 2.0, 0), "Way out", Color("bfe8c0"))
	hud = Hud.new()
	hud.game = self
	add_child(hud)
	AudioSettings.read_into(options)
	hud.build()
	gamepad = Gamepad.new()
	gamepad.game = self
	add_child(gamepad)
	apply_options()
	# Optional F8 developer preview, never auto-connects or changes solo saves.
	online = Online.new()
	online.game = self
	online.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(online)
	shared_presence = WorldPresence.new()
	shared_presence.game = self
	shared_presence.process_mode = Node.PROCESS_MODE_ALWAYS
	world.add_child(shared_presence)
	_place_flourpuff_preview()
	update_world()

static func fresh_flags() -> Dictionary:
	return {"player_name": "", "talked": false, "kills": 0, "rain_bell": false, "wood": 0, "silver": 0, "dew": 0, "taken": [], "sluices": [],
		"branch": false, "chorlings": [], "companion": "", "bells_restored": [], "chorus": false, "cache": false, "murmurs": [], "bag": {"potion_red": 2, "potion_blue": 1}, "bank": {}, "bank_chimes": 0, "gear": {}, "look": {}, "coins": 40, "quests": {}, "bounty": 0, "belfry": 0, "mastery": {}, "roster": [], "dungeons": {}, "chests": [], "sky": "", "sky_rep": 0, "warden": false, "done": false,
		"discovered_regions": ["Chimecross"], "testimonies": [], "regional_resonance": {},
		"inspected_sites": [], "restored_sites": [], "community_tiers": {},
		"community_gatherings": {}, "chorus_encounters": {}, "renaissance": {}, "chorling_bond": {}, "chorling_stance": "auto", "chorling_names": {}}

func _item_node(it: Dictionary) -> Node3D:
	var n := Node3D.new()
	n.position = it.pos
	world.add_child(n)
	var look: Array = {"wood": [Color("c07a3a"), Vector3(0.7, 0.28, 0.3), "Resonant Wood"], "silver": [Color("cfe6ff"), Vector3(0.28, 0.6, 0.28), "Cloudsilver"],
		"dew": [Color("ff6a9a"), Vector3(0.5, 0.5, 0.5), "Dewberry bush"], "sluice": [Color("a07a52"), Vector3(1.5, 1.0, 0.4), "Choked sluice"],
		"winch": [Color("a0a0b0"), Vector3(0.4, 0.7, 0.4), "Winch"], "cache": [Color("7ac8ff"), Vector3(0.8, 0.45, 0.6), "Hidden spring"]}[it.type]
	var model: String = {"wood": "logs", "silver": "silver_ore", "dew": "dewbush", "sluice": "sluice", "winch": "winch", "cache": "chest"}[it.type]
	# Draw-call ratchet (opt 2026-12-19 02:45): raw multi-node GLB
	# instances bypassed merged_prop_mesh — 10 gatherables were 117
	# unculled surfaces (sluice alone 23). Join to one mesh per
	# material (albedo-collapsed) and range-cull 58+6 like _prop;
	# holder n still owns visible toggling. Fallback instantiates
	# exactly as before if the join ever refuses a model.
	var scene := load("res://art/models/%s.glb" % model) as PackedScene
	var merged := StaticBatch.merged_prop_mesh(scene)
	if merged != null:
		var mi := MeshInstance3D.new()
		mi.mesh = merged
		mi.visibility_range_end = 58.0
		mi.visibility_range_end_margin = 6.0
		n.add_child(mi)
	else:
		n.add_child(scene.instantiate())
	var shine := OmniLight3D.new()
	shine.light_color = look[0]
	shine.light_energy = 0.8
	shine.omni_range = 2.5
	shine.position = Vector3(0, 1.0, 0.5)
	world.tune_light(shine)
	n.add_child(shine)
	var label := Label3D.new()
	label.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	label.text = look[2]
	label.modulate = look[0].lightened(0.4)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 30
	label.outline_size = 10
	label.pixel_size = 0.006
	label.visibility_range_end = 58.0
	label.visibility_range_end_margin = 6.0
	label.position.y = look[1].y + (1.15 if it.type == "sluice" else 0.8)
	n.add_child(label)
	return n

func item_available(it: Dictionary) -> bool:
	if persistent_realm: return false
	match it.type:
		"dew":
			return flags.dew==0 and Data.CHORLINGS.keys().any(func(id):return id not in flags.chorlings and chorling_available(id))
		"sluice":
			return not it.id in flags.sluices
		"winch":
			return not flags.branch
		"cache":
			# only Drizzlet can find it
			return flags.companion == "drizzlet" and not flags.cache and player.global_position.distance_to(it.pos) < 7.0
	return not it.id in flags.taken

func tower_open() -> bool:
	return flags.warden or (flags.rain_bell and flags.sluices.size() >= 2)

## Gates, items, stream and waterwheel follow the story flags.
func update_world() -> void:
	ChapterOne.apply(world, flags)
	preload("res://scripts/cloudgrove_post_road.gd").apply(self)
	Cloudgrove.apply(world, flags.sky)
	update_heritage()
	for id in sky_secret_nodes:
		sky_secret_nodes[id].visible = not SkySecrets.claimed(flags, id)
	for region in WorldMoments.TRAILS:
		var active: int = WorldMoments.clue_count(flags, region)
		for i in WorldMoments.TRAILS[region].steps.size():
			var marker: Node3D = world_moment_nodes[WorldMoments.clue_key(region, i)]
			var completed: bool = active == WorldMoments.TRAILS[region].steps.size()
			marker.visible = i == active or (completed and i == active - 1)
			if completed and i == active - 1:
				var sign: Label3D = marker.get_child(2) as Label3D
				sign.text = "*"
	for region in fieldwork_nodes:
		fieldwork_nodes[region].visible = WorldMoments.fieldwork_unlocked(flags, region)
		for stage in 3:
			var pennant: Node = fieldwork_nodes[region].get_node_or_null("Celebration_%d" % (stage + 1))
			if pennant != null:
				pennant.visible = WorldMoments.fieldwork_count(flags, region) > stage
	if is_instance_valid(marsh_record_node):
		marsh_record_node.visible = not WorldMoments.marsh_record_claimed(flags)
	if is_instance_valid(marsh_reply_node):
		marsh_reply_node.visible = WorldMoments.marsh_record_claimed(flags) and not WorldMoments.marsh_reply_claimed(flags)
	if is_instance_valid(marsh_crossing_node):
		marsh_crossing_node.visible = WorldMoments.marsh_reply_claimed(flags) and not WorldMoments.crossing_checked(flags)
	if is_instance_valid(marsh_care_node):
		marsh_care_node.visible = WorldMoments.marsh_care_unlocked(flags)
		for stage in 3:
			var ribbon: Node = marsh_care_node.get_node_or_null("Celebration_%d" % (stage + 1))
			if ribbon != null:
				ribbon.visible = WorldMoments.marsh_care_count(flags) > stage
	for id in village_event_nodes:
		for stage in 3:
			var pennant: Node = village_event_nodes[id].get_node_or_null("Celebration_%d" % (stage + 1))
			if pennant != null:
				pennant.visible = WorldMoments.event_count(flags, id) > stage
	world.set_gate("log", flags.branch)
	world.set_gate("tower", tower_open())
	world.stream_water.visible = flags.warden
	world.wheel_speed = 1.1 if flags.warden else 0.0
	for it in ITEMS:
		item_nodes[it.id].visible = item_available(it)

func can_craft_rain() -> bool:
	return not flags.rain_bell and flags.wood >= Data.RAIN_BELL.wood and flags.silver >= Data.RAIN_BELL.silver

func craft_rain_bell() -> bool:
	if not can_craft_rain():
		return false
	flags.wood -= Data.RAIN_BELL.wood
	flags.silver -= Data.RAIN_BELL.silver
	flags.rain_bell = true
	if not save_game():
		flags.wood += Data.RAIN_BELL.wood
		flags.silver += Data.RAIN_BELL.silver
		flags.rain_bell = false
		hud.toast("The Rain Bell could not be saved. Materials retained.")
		return false
	sfx.play("rain_bell")
	hud.banner("Rain Bell crafted", "It will answer at the tower gate")
	update_world()
	if not StoryPages.seen(flags, "ch1_bell") and StoryPages.mark(self, "ch1_bell"):
		hud.open_story.call_deferred("ch1_bell")
	return true

func gather_murmur(i: int) -> bool:
	if i in flags.murmurs:
		return false
	flags.murmurs.append(i)
	var n: int = flags.murmurs.size()
	var at: Vector3 = Data.MURMURS[i]
	combat.burst(at + Vector3(0, 0.8, 0), Color("bfe8ff"), 40, 3.0)
	combat.ring(at, 1.6, Color("fff4be"))
	sfx.play("bell")
	player.gain_xp(25)
	if Data.MURMUR_REWARDS.has(n):
		player.refresh_stats()
		hud.banner("%d Murmurs gathered" % n, Data.MURMUR_REWARDS[n].text)
		hud.rebuild_hotbar()
	else:
		hud.toast("A Murmur joins your song  (%d/%d)" % [n, Data.MURMURS.size()])
	save_game()
	return true

func chorling_available(id:String)->bool:
	if not Data.CHORLINGS.has(id):
		return false
	return not Data.CHORLINGS[id].get("willow",false) or Fen.phase(flags)==3

## The wild Chorling within reach, or "".
func wild_chorling() -> String:
	for id in chorlings:
		if chorling_available(id) and not id in flags.chorlings and player.global_position.distance_to(chorlings[id].global_position) < 2.2:
			return id
	return ""

func befriend() -> bool:
	var id := wild_chorling()
	if id == "" or flags.dew < 1:
		return false
	var previous:Dictionary=flags.duplicate(true)
	# Prologue join beat (backlog #2): Drizzlet's first Dewberry is a
	# join scene, recorded in the same transaction so a failed save
	# rolls back the Dewberry, the companion and the scene key together.
	var prologue_join: bool = DrizzletPrologue.first_join(flags, id)
	flags.dew -= 1
	flags.chorlings.append(id)
	flags.companion = id
	if prologue_join:
		flags.chests.append(DrizzletPrologue.KEY)
	chorlings[id].act_cd=2.0
	player.refresh_stats()
	if not save_game():
		flags=previous
		player.refresh_stats()
		return _deny("Friendship could not be saved")
	sfx.play("level")
	if prologue_join:
		hud.banner(DrizzletPrologue.JOIN_BANNER, DrizzletPrologue.JOIN_BANNER_SUB)
		hud.show_dialog(DrizzletPrologue.JOIN_TITLE, DrizzletPrologue.JOIN_LINE)
	else:
		hud.banner("%s joins you" % Data.CHORLINGS[id].name, Data.CHORLINGS[id].tip)
	return true

func select_chorling(id: String) -> bool:
	if id != "" and (id not in flags.chorlings or not chorlings.has(id)):
		return false
	if flags.companion == id:
		return true
	var previous:String=flags.companion
	flags.companion = id
	if id != "":
		chorlings[id].global_position = player.global_position + Vector3(0.9, 0, 0.7)
		chorlings[id].act_cd = maxf(2.0,chorlings[id].act_cd)
		chorlings[id].assist_probe=0.0
	player.refresh_stats()
	if not save_game():
		flags.companion=previous
		player.refresh_stats()
		return _deny("Companion selection could not be saved")
	sfx.play("ui")
	hud.toast("Companion resting" if id == "" else "%s is following you" % chorling_name(id))
	if id != "":
		# Chapter guide commentary (backlog #45): the road-friend who
		# chose to walk with you says what it hears at this chapter.
		# Read-only derivation from existing beat keys; toast above
		# keeps its exact semantics.
		hud.banner("%s walks with you" % chorling_name(id),
			ChorlingGuide.guide_line(id, ChorlingGuide.chapter_stage(flags)))
	return true

# Local service actions are disallowed in authoritative shared play and during combat.
func living_service_allowed(npc:String)->bool:
	return started and player.alive and not in_combat() and not dungeon.inside() and not (is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active())) and player.global_position.distance_to(town.npc_position(npc))<=3.0

## Campaign session gate (C02 flip 2026-12-18): on web the Ch IV-V campaign
## is live for solo play; the tagged standalone release uses the same campaign
## eligibility, while untagged native keeps the isolated QA preview exactly.
## Never grant travel or progression while shared presence is active.
func underroot_charter_preview()->bool:
	if preload("res://scripts/underroot/campaign_policy.gd").release_enabled():
		# Live campaign: shared presence may be auto-connected on the
		# surface; entering IV/V regions suspends it via the existing
		# solo-region/map-change close in world_presence, and progress
		# retention never depends on connection state.
		return not (is_instance_valid(shared_presence) and shared_presence.qa_expedition)
	if not "--qa-underroot-charter" in OS.get_cmdline_user_args():return false
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):return false
	# Two-client online test (tools/online_test): like the web build, the chapter
	# stays open while connected, for a save inside the scratch directory only.
	if "--qa-online-party" in OS.get_cmdline_user_args():
		return save_path.simplify_path().replace("\\","/").begins_with(scratch.simplify_path().replace("\\","/")+"/")
	# Exact isolated save filename; never write this experimental state into a normal save.
	if save_path.simplify_path().replace("\\","/")!=scratch.path_join("underroot-wave03.json").simplify_path().replace("\\","/"):return false
	if not OS.get_environment("BELLROOT_WORLD_URL").is_empty():return false
	if not is_instance_valid(shared_presence):return false
	return shared_presence._arg("world-url").is_empty() and shared_presence.endpoint.is_empty() and not shared_presence.connected and not shared_presence.connecting and not shared_presence.authed and not shared_presence.home_active()

func underroot_charter_available()->bool:
	return preload("res://scripts/story_chain.gd").underroot_open(flags) and underroot_charter_preview() and started and player.alive and not in_combat() and not dungeon.inside() and Lebellia.nearby(player.global_position)=="watch" and preload("res://scripts/underroot/charter.gd").propose(flags,"accept").ok

func accept_underroot_charter()->bool:
	if not underroot_charter_available():
		var chain:GDScript=load("res://scripts/story_chain.gd")
		return _deny("Survey charter unavailable" if chain.underroot_open(flags) else chain.underroot_lock(flags))
	var previous:=flags
	var proposal:=preload("res://scripts/underroot/charter.gd").propose(flags,"accept")
	flags=proposal.flags
	if not save_game():
		flags=previous
		return _deny("Charter could not be saved")
	hud.toast("Survey charter recorded. The Lower Roads are open." if underroot_route_allowed() else "Survey charter recorded. Await the survey route opening.")
	return true
## Native QA expansion travel uses real streaming and the real player.
func underroot_route_allowed()->bool:
	return preload("res://scripts/underroot/routes.gd").enabled() and underroot_charter_preview() and preload("res://scripts/underroot/charter.gd").state(flags)=="accepted" and Lebellia.Story.underroot_briefing_status(flags).briefing_available

## Single policy for entry, streaming and occupancy. A preview registry is not permission.
func underroot_region_allowed(id:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_region_allowed(id)
	var routes=preload("res://scripts/underroot/routes.gd")
	if not id in routes.IDS or not underroot_route_allowed():return false
	if id=="underroot_annex":return unaa_awake()
	if id=="underroot_vault":return vault_ready()
	return true

var refuge_shift:=0
var refuge_shift_timer:=0.0
func underroot_provisions_allowed()->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	var life=preload("res://scripts/underroot/refuge_life.gd")
	return underroot_region_allowed("underroot_refuge") and started and player.alive and not in_combat() and not dungeon.inside() and routes.at(player.global_position)=="underroot_refuge" and life.nearby(player.global_position-routes.CENTERS.underroot_refuge,refuge_shift,refuge_shift_timer)=="provisions"
func underroot_exchange(id:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_exchange(id)
	if not underroot_provisions_allowed():return false
	var persist:=underroot_persistence_enabled()
	if persist and not deep_progress.consistent():return false
	var before:Dictionary=deep_progress.snapshot()
	if not deep_progress.exchange(id):return false
	if persist and not save_game():
		var restored=deep_progress.replay(before)
		if restored!=null:deep_progress=restored
		hud.toast("Supply exchange checkpoint failed; supplies retained")
		return false
	sfx.play("refuge_exchange")
	return true
func underroot_steward_allowed(id:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	if not underroot_region_allowed("underroot_refuge") or not started or not player.alive or in_combat() or dungeon.inside() or not deep_progress.CARE.has(id):return false
	var routes=preload("res://scripts/underroot/routes.gd")
	if routes.at(player.global_position)!="underroot_refuge":return false
	var life=preload("res://scripts/underroot/refuge_life.gd")
	return life.nearby(player.global_position-routes.CENTERS.underroot_refuge,refuge_shift,refuge_shift_timer)==deep_progress.CARE[id].resident and deep_progress.can_steward(id)
func underroot_steward(id:String)->bool:
	if not underroot_steward_allowed(id):return false
	var before:Dictionary=deep_progress.snapshot()
	if not deep_progress.steward(id):return false
	if underroot_persistence_enabled() and not save_game():
		var restored=deep_progress.replay(before)
		if restored!=null:deep_progress=restored
		hud.toast("Stewardship checkpoint failed; supplies retained")
		return false
	hud.toast(deep_progress.CARE[id].name+" — recorded")
	return true
# Private shared Refuge is intentionally a day-phase survey. Its server
# merchant proximity contract is fixed; local clocks cannot move that target.
# Civic speech and the shared survey record are presentation-only.
func shared_refuge_service()->String:
	if not is_instance_valid(shared_presence) or not shared_presence.qa_expedition or not shared_presence.qa_ready or not shared_presence.qa_guard() or shared_presence.qa_region!="underroot_refuge" or not shared_presence.qa_pending.is_empty():return ""
	var routes=preload("res://scripts/underroot/routes.gd")
	if routes.at(player.global_position)!="underroot_refuge":return ""
	var local:Vector3=player.global_position-routes.CENTERS.underroot_refuge
	var refuge=preload("res://scripts/underroot/refuge.gd")
	if refuge.at_service("rest",local):return "hearth"
	if refuge.at_service("archive",local):return "survey_archive"
	return preload("res://scripts/underroot/refuge_life.gd").nearby(local,0,0.0)

func shared_refuge_interact()->bool:
	var service:=shared_refuge_service()
	if service=="" or service=="provisions":return false
	if service=="hearth":
		hud.toast("Shared rest is not enabled in this survey. Solo health is unchanged.")
	elif service=="survey_archive":
		sfx.play("refuge_archive")
		hud.show_dialog("Survey archive","Shared survey steps recorded: %d. This record is read-only." % shared_presence.qa_economy.get("done",[]).size())
	else:
		var person:Dictionary=preload("res://scripts/underroot/refuge_life.gd").PEOPLE[service]
		hud.show_dialog(person.name,person.speech)
	return true

func underroot_rest()->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	var routes=preload("res://scripts/underroot/routes.gd")
	var refuge=preload("res://scripts/underroot/refuge.gd")
	if not underroot_region_allowed("underroot_refuge") or not started or not player.alive or in_combat() or dungeon.inside():return false
	if routes.at(player.global_position)!="underroot_refuge" or not refuge.at_service("rest",player.global_position-routes.CENTERS.underroot_refuge):return false
	player.hp=player.max_hp
	player.mana=player.max_mana
	sfx.play("refuge_rest")
	hud.toast("Rested at Keeper Fen's hearth")
	return true

var deep_progress:=preload("res://scripts/underroot/deep_progress.gd").new()
const UNAA=preload("res://scripts/underroot/unaa.gd")
const ACT=preload("res://scripts/underroot/next_act.gd")
const ROADS=preload("res://scripts/underroot/roads.gd")
var navigator:=preload("res://scripts/underroot/navigator.gd").new()
func navigator_enabled()->bool:
	if not preload("res://scripts/underroot/campaign_policy.gd").release_enabled() and not "--qa-underroot-navigator" in OS.get_cmdline_user_args():return false
	return underroot_route_allowed() and ROADS.ready(flags.get("underroot_act",{}),flags.get("underroot_unaa",{}))
func navigator_zone()->String:
	if not started or not is_instance_valid(player) or not player.alive or dungeon.inside() or Interiors.at(player.global_position)!="":return ""
	var id:String=world.region_stream.destination(player.global_position)
	if not world.region_stream.live.has(id):return ""
	if id in preload("res://scripts/underroot/routes.gd").IDS:return id if underroot_region_allowed(id) else ""
	if id=="cloudgrove" and not Cloudgrove.walkable(player.global_position.x,player.global_position.z):return ""
	return id if id in ["willowmere","cloudgrove","lebellia"] else ""
func navigator_controls_allowed()->bool:
	return navigator_enabled() and navigator_zone()!="" and not in_combat()
func navigator_command(action:String)->bool:
	if not navigator_controls_allowed():return false
	if not navigator.command(action,navigator_zone(),player.global_position):return false
	navigator.tick(world,navigator_zone(),player.global_position,true)
	unaa_sync()
	return true
func navigator_lead()->String:
	if not navigator_controls_allowed() or navigator.mode!="follow":return ""
	var id:=ROADS.near(navigator_zone(),player.global_position)
	if id in flags.get("underroot_roads",{}).get("records",[]):return ""
	return id
func navigator_record(id:String)->bool:
	if id=="" or navigator_lead()!=id:return false
	var proposed:=ROADS.add(flags.get("underroot_roads",{}),id,flags.get("underroot_act",{}),flags.get("underroot_unaa",{}))
	if proposed.is_empty():return false
	var previous:Variant=flags.get("underroot_roads")
	flags.underroot_roads=proposed
	if not save_game():
		if previous==null:flags.erase("underroot_roads")
		else:flags.underroot_roads=previous
		hud.toast("Discovery could not be saved. Try again.")
		return false
	hud.show_dialog(UNAA.NAME,ROADS.RECORDS[id].observed+" "+ROADS.RECORDS[id].uncertainty+" "+ROADS.response(flags.underroot_act.choice))
	return true
func navigator_goal()->Array:
	if not navigator_enabled():return []
	var id:=ROADS.next_record(flags.get("underroot_roads",{}))
	if id=="":return ["The Roads That Remember","Three leads preserved. Their connection remains unknown.",player.global_position]
	var zone:=navigator_zone()
	if zone==ROADS.RECORDS[id].region:return ["The Roads That Remember",ROADS.RECORDS[id].title,ROADS.location(id)]
	var routes=preload("res://scripts/underroot/routes.gd")
	if zone in routes.IDS:
		if zone=="underroot_landing":return ["The Roads That Remember","Return to the surface via Survey Landing",routes.port(zone,"west")]
		var next:=routes.hop(zone,"underroot_landing",true,true)
		if next!="":return ["The Roads That Remember","Via "+routes.NAMES[next],routes.arrival(zone,next)]
	return ["The Roads That Remember","Travel by the existing route to "+ROADS.RECORDS[id].region.capitalize(),player.global_position]
func vault_ready()->bool:
	return unaa_awake() and ACT.ready(flags.get("underroot_unaa",{}))
func vault_stage()->int:
	return int(flags.get("underroot_act",{}).get("stage",0)) if vault_ready() else 0
func vault_site()->String:
	var routes=preload("res://scripts/underroot/routes.gd")
	if not unaa_archive_allowed() or not vault_ready() or routes.at(player.global_position)!=ACT.REGION:return ""
	return ACT.site_at(player.global_position-routes.CENTERS[ACT.REGION])
func vault_rest()->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	if not unaa_archive_allowed() or not vault_ready() or dungeon.inside() or routes.at(player.global_position)!=ACT.REGION or not ACT.rest_at(player.global_position-routes.CENTERS[ACT.REGION]):return false
	player.hp=player.max_hp
	player.mana=player.max_mana
	hud.toast("Rested at the Vault shelter. Completed chambers remain recorded.")
	return true
func vault_choice_allowed()->bool:
	return vault_site()=="custodian" and vault_stage()==3
func vault_advance(step:String)->bool:
	var site:=vault_site()
	if site=="" or (step!=site and not (site=="custodian" and step in ACT.CHOICES)):return false
	if preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled() and step in ["listen","relay","custodian"]:
		var required:=ACT.encounter(vault_stage())
		if required!="" and not deep_progress.defeated.has(required):return false
	var proposed:=ACT.propose(flags.get("underroot_act",{}),step,flags.get("underroot_unaa",{}))
	if proposed.is_empty():return false
	var old:Variant=flags.get("underroot_act")
	flags.underroot_act=proposed
	if not save_game():
		if old==null:flags.erase("underroot_act")
		else:flags.underroot_act=old
		hud.toast("The transcription could not be saved. Try again.")
		return false
	if step in ["listen","relay"]:
		var entry:Dictionary=world.region_stream.live.get(ACT.REGION,{})
		var group:Node3D=entry.get("root")
		if is_instance_valid(group):spawn_deep_foes(ACT.REGION,group)
	if step in ACT.CHOICES:
		hud.close_menus()
		hud.show_dialog(UNAA.NAME,"I cannot tell you who wrote this. I can make certain it is not lost again. A route is not a place. A route is a promise.")
	return true
func vault_interact()->void:
	var site:=vault_site()
	if site=="":return
	var owed:String=preload("res://scripts/chapter_legwork.gd").vault_wait(self)
	if owed!="":
		hud.show_dialog(UNAA.NAME,owed)
		return
	if vault_choice_allowed():
		hud.windows.open("unaa_preserve")
		return
	if vault_stage()==4:
		hud.show_dialog(UNAA.NAME,"The transcription is safe. Follow the eastern gate to the Great Plains; the roads beyond the Tree await." if plains_allowed() else "The transcription is safe. Three possible leads remain: Willowmere, Cloudgrove and Lebellia.")
		return
	if vault_advance(site):
		match site:
			"listen":hud.show_dialog(UNAA.NAME,"The same marks appear here. The route field is incomplete. Proceed to the relay.")
			"relay":hud.show_dialog(UNAA.NAME,"Relay aligned. The Custodian responds to the signal.")
			"custodian":hud.windows.open("unaa_preserve")
	else:
		var encounter:=ACT.encounter(vault_stage())
		if preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled() and encounter!="" and not deep_progress.defeated.has(encounter):
			hud.toast("Resolve the chamber encounter first")
		else:hud.toast(ACT.objective(vault_stage()))
# Exterior chapter: private native preview; not part of shared Vault protocol.
func plains_allowed()->bool:
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	return plains.enabled() and underroot_route_allowed() and plains.eligible(flags)

func plains_travel(outward:bool)->bool:
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	if not plains_allowed() or not started or not player.alive or in_combat() or dungeon.inside() or input_locked():return false
	var source:Vector3=plains.VAULT_EXIT if outward else plains.ARRIVAL
	if player.global_position.distance_to(source)>1.8:return false
	if not save_game():return _deny("Could not preserve the route checkpoint")
	if not world.region_stream.registry.enable_underroot_preview():return false
	var destination:String=plains.ID if outward else ACT.REGION
	world.region_stream.ensure(destination)
	if not world.region_stream.live.has(destination):return false
	hud.close_menus()
	dungeon._move(plains.ARRIVAL if outward else plains.VAULT_EXIT)
	hud.toast("Chapter V — The Great Plains" if outward else "Return to the Lantern Vault")
	return true

func windgrass_allowed()->bool:
	return plains_allowed() and load("res://scripts/underroot/windgrass_story.gd").eligible(flags)

func windgrass_travel(outward:bool)->bool:
	var w=load("res://scripts/underroot/windgrass_story.gd")
	var p=load("res://scripts/underroot/great_plains_story.gd")
	if not windgrass_allowed() or not started or not player.alive or in_combat() or dungeon.inside() or input_locked():return false
	var source:Vector3=w.FRONTIER_EXIT if outward else w.ARRIVAL
	if player.global_position.distance_to(source)>1.8 or not save_game():return false
	var destination:String=w.ID if outward else p.ID
	world.region_stream.ensure(destination)
	if not world.region_stream.live.has(destination):return false
	hud.close_menus()
	dungeon._move(w.ARRIVAL if outward else w.FRONTIER_EXIT)
	hud.toast("Windgrass Reach" if outward else "Outer Watch")
	return true

# The post-campaign catalog keeps the growing exterior separate from the
# original shared Underroot graph and its fixed eight-region protocol.
func exterior_allowed(id:String)->bool:
	return plains_allowed() and load("res://scripts/underroot/exterior_story.gd").eligible(id,flags)

func exterior_gate()->Dictionary:
	var e=load("res://scripts/underroot/exterior_story.gd")
	var w=load("res://scripts/underroot/windgrass_story.gd")
	var pos:Vector3=player.global_position
	var current:String=e.at(pos)
	if current=="":
		var first:String=e.ids()[0]
		if exterior_allowed(first) and pos.distance_to(w.CENTER+Vector3(45,0,0))<=1.8:
			return {"to":first,"at":e.arrival(first),"name":e.region(first).name}
		return {}
	if not exterior_allowed(current):return {}
	var r:Dictionary=e.region(current)
	if pos.distance_to(e.arrival(current))<=1.8:
		var prior:String=r.previous
		if prior==w.ID:return {"to":w.ID,"at":w.CENTER+Vector3(45,0,0),"name":w.NAME}
		return {"to":prior,"at":e.exit_at(prior),"name":e.region(prior).name}
	var next:String=e.next_id(current)
	if next!="" and exterior_allowed(next) and pos.distance_to(e.exit_at(current))<=1.8:
		return {"to":next,"at":e.arrival(next),"name":e.region(next).name}
	return {}

func exterior_interact()->bool:
	var e=load("res://scripts/underroot/exterior_story.gd")
	var id:String=e.at(player.global_position)
	if id!="" and not exterior_allowed(id):
		dungeon._move(Lebellia.RETURN)
		return true
	if not started or not player.alive or in_combat() or dungeon.inside() or input_locked():return false
	var gate:=exterior_gate()
	if not gate.is_empty():
		if not save_game():return true
		world.region_stream.ensure(gate.to)
		if not world.region_stream.live.has(gate.to):return true
		hud.close_menus()
		dungeon._move(gate.at)
		hud.toast(gate.name)
		return true
	if id=="":return false
	var site:Dictionary=e.site_at(id,player.global_position)
	if site.is_empty():return false
	var proposal:Dictionary=e.propose(flags,id,site.id)
	if not proposal.is_empty():
		var old:Variant=flags.get(e.KEY)
		flags[e.KEY]=proposal
		if not save_game():
			if old==null:flags.erase(e.KEY)
			else:flags[e.KEY]=old
			hud.toast("Could not preserve the route record.")
			return true
	hud.show_dialog(site.title,site.speech)
	return true

func windgrass_interact()->bool:
	if exterior_interact():return true
	var w=load("res://scripts/underroot/windgrass_story.gd")
	var pos:Vector3=player.global_position
	if not w.holds(pos):
		if windgrass_allowed() and pos.distance_to(w.FRONTIER_EXIT)<=1.8:
			windgrass_travel(true)
			return true
		return false
	if not windgrass_allowed():dungeon._move(Lebellia.RETURN);return true
	if not started or not player.alive or in_combat() or dungeon.inside():return true
	if pos.distance_to(w.ARRIVAL)<=1.8:windgrass_travel(false);return true
	var id:String=w.at_site(pos)
	if id=="":return false
	var proposal:Dictionary=w.propose(flags,id)
	var bridge=preload("res://scripts/plains_bridge_defence.gd")
	if id=="waystation" and not proposal.is_empty() and not bridge.done(flags):
		hud.show_dialog(load("res://scripts/underroot/plains_chapter.gd").speaker(id),bridge.BEFORE_REPORT)
		return true
	if not proposal.is_empty():
		var old:Variant=flags.get(w.KEY)
		flags[w.KEY]=proposal
		if not save_game():
			if old==null:flags.erase(w.KEY)
			else:flags[w.KEY]=old
			hud.toast("Route report could not be saved.")
			return true
		if id=="waystation" and preload("res://scripts/underroot/campaign_completion.gd").complete(flags):
			hud.toast("World Tree Saga complete — the Outer Realms await.")
			hud.dialog_panel.hide()
			hud.windows.open("campaign_epilogue")
			return true
	var chapter=preload("res://scripts/underroot/plains_chapter.gd")
	var wind_line:String=w.speech(id,flags) if id in chapter.records(flags) else chapter.blocked_line(flags)
	if id in chapter.records(flags):
		var wind_depth:=ch45_talk_line(id)
		if wind_depth!="":wind_line+=" "+wind_depth
	hud.show_dialog(chapter.speaker(id),wind_line)
	return true

func exterior_services_allowed()->bool:
	return plains_allowed() and load("res://scripts/underroot/great_plains_story.gd").first_contact(flags)

func exterior_shop_id()->String:
	if not exterior_services_allowed() or not started or not player.alive or in_combat() or dungeon.inside():return ""
	return load("res://scripts/underroot/exterior_services.gd").shop_at(flags,player.global_position)

func exterior_buy(region:String,item:String)->bool:
	if not hud.windows.visible or hud.windows.mode!="exterior_provisions" or region=="" or exterior_shop_id()!=region:return false
	var services=load("res://scripts/underroot/exterior_services.gd")
	var old_bag:Dictionary=flags.bag.duplicate(true)
	var old_coins:int=flags.coins
	if not services.buy(flags,region,item):return false
	if not save_game():
		flags.bag=old_bag
		flags.coins=old_coins
		hud.toast("Purchase failed; your Chimes and items are unchanged.")
		return false
	sfx.play("ui_page")
	hud.toast("Purchased "+Items.ITEMS[item].name)
	return true

func exterior_resume_profile()->bool:
	var profile=load("res://scripts/underroot/campaign_profile.gd")
	return profile.requested(OS.get_cmdline_user_args()) and underroot_charter_preview()

func exterior_service_prompt()->String:
	var shop:=exterior_shop_id()
	if shop!="":return "[E]  Shop at "+str(load("res://scripts/underroot/exterior_services.gd").spec(shop).shop.name)
	if not exterior_services_allowed() or not started or not player.alive or in_combat() or dungeon.inside():return ""
	var s=load("res://scripts/underroot/exterior_services.gd")
	var id:String=s.region(player.global_position)
	if not s.eligible(flags,id):return ""
	var site:Dictionary=s.site_at(id,player.global_position)
	if site.is_empty():return ""
	var r:Dictionary=s.row(flags,id)
	if r.completed>=s.LIMIT:return "[E]  Read service ledger"
	if s.next_site(flags,id).id!=site.id:return "[E]  Read "+str(site.name)
	return "[E]  "+("Accept commission" if r.stage==0 else "Complete commission" if r.stage==3 else "Service "+str(site.name))

func exterior_service_interact()->bool:
	if exterior_service_prompt()=="" or input_locked():return false
	if exterior_shop_id()!="":
		hud.windows.open("exterior_provisions")
		return true
	var s=load("res://scripts/underroot/exterior_services.gd")
	var id:String=s.region(player.global_position)
	var site:Dictionary=s.site_at(id,player.global_position)
	var prior:Dictionary=s.row(flags,id)
	var proposal:Dictionary=s.propose(flags,id,site.id)
	if proposal.is_empty():
		hud.show_dialog(s.spec(id).title,"Completed circuits: %d | %s. %s" % [int(prior.completed),s.rank(int(prior.completed)),"Service ledger full." if prior.completed>=s.LIMIT else "Next: "+str(s.next_site(flags,id).name)])
		return true
	var old:Variant=flags.get(s.KEY)
	var old_level:int=player.level
	var old_xp:int=player.xp
	var earned:int=s.circuit_xp(old_level,int(prior.completed)) if prior.stage==3 else 0
	var progress:=Skills.advance_xp(old_level,old_xp,earned) if earned>0 else Vector2i(old_level,old_xp)
	flags[s.KEY]=proposal
	player.level=progress.x
	player.xp=progress.y
	# XP and service ledger are committed together. Do not call gain_xp:
	# its intermediate level-up saves would break the transaction.
	if not save_game():
		if old==null:flags.erase(s.KEY)
		else:flags[s.KEY]=old
		player.level=old_level
		player.xp=old_xp
		hud.toast("Commission checkpoint failed; progress retained.")
		return true
	if player.level>old_level:
		player.refresh_stats()
		player.hp=player.max_hp
		player.mana=player.max_mana
		on_level_up(false)
	var current:Dictionary=s.row(flags,id)
	var reward_note:String=" | +%d XP" % earned if earned>0 else ""
	hud.show_dialog(s.spec(id).title,(s.spec(id).finish+" | Circuits: "+str(int(current.completed))+" — "+s.rank(int(current.completed))+reward_note) if prior.stage==3 else site.speech)
	return true

const Roadwork=preload("res://scripts/underroot/plains_roadwork.gd")
func plains_road_site()->Dictionary:
	if not plains_watch_enabled() or not started or not player.alive or in_combat() or dungeon.inside():return {}
	return Roadwork.at(flags,player.global_position)

func plains_road_interact()->bool:
	var site:=plains_road_site()
	if site.is_empty() or input_locked():return false
	if site.site==0:
		hud.windows.open("plains_roadwork")
		return true
	plains_road_inspect()
	return true

func plains_road_inspect()->bool:
	var site:=plains_road_site()
	if site.is_empty():return false
	if site.site==0 and (not hud.windows.visible or hud.windows.mode!="plains_roadwork"):return false
	if site.site!=0 and input_locked():return false
	var next:=Roadwork.inspect(flags,site.region,site.site)
	if next.is_empty():
		hud.toast(Roadwork.task(flags,site.region))
		return false
	var old:Variant=flags.get(Roadwork.KEY)
	var bag:Dictionary=flags.bag.duplicate(true)
	var finished:bool=int(next.stages[site.region])==4
	if finished and (Items.count(flags,"budbell_tea")>97 or Items.count(flags,"lantern_broth")>=99):
		hud.toast("Make room for road provisions.")
		return false
	flags[Roadwork.KEY]=next
	if finished:
		Items.add(flags,"budbell_tea",2)
		Items.add(flags,"lantern_broth",1)
	if not save_game():
		if old==null:flags.erase(Roadwork.KEY)
		else:flags[Roadwork.KEY]=old
		flags.bag=bag
		hud.toast("Inspection could not be saved.")
		return false
	hud.toast("Inspection complete — supplies recovered" if finished else Roadwork.task(flags,site.region))
	return true

func plains_road_craft(id:String)->bool:
	var site:=plains_road_site()
	if site.is_empty() or site.site!=0 or not hud.windows.visible or hud.windows.mode!="plains_roadwork":return false
	var old:Variant=flags.get(Roadwork.KEY)
	var bag:Dictionary=flags.bag.duplicate(true)
	var coins:int=flags.coins
	if not Roadwork.craft(flags,id,site.region):return false
	if not save_game():
		if old==null:flags.erase(Roadwork.KEY)
		else:flags[Roadwork.KEY]=old
		flags.bag=bag
		flags.coins=coins
		hud.toast("Crafting failed; materials and Chimes retained.")
		return false
	hud.toast("Crafted "+Items.ITEMS[Roadwork.RECIPES[id].item].name)
	return true

func plains_civic_action()->Dictionary:
	if not plains_allowed() or not started or not player.alive or in_combat() or dungeon.inside() or input_locked():return {}
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return {}
	return preload("res://scripts/underroot/plains_settlement.gd").nearby(flags,player.global_position)

func plains_civic_interact()->bool:
	var action:=plains_civic_action()
	if action.is_empty():return false
	match action.kind:
		"rest":
			player.hp=player.max_hp
			player.mana=player.max_mana
			sfx.play("refuge_rest")
			hud.toast("Rested at the road hearth")
		"archive":
			hud.show_dialog("Route Archive",preload("res://scripts/underroot/plains_settlement.gd").archive(flags))
		_:
			var civic_line:String=action.speech
			var civic_depth:=ch45_talk_line(str(action.get("key","")))
			if civic_depth!="":civic_line+=" "+civic_depth
			hud.show_dialog(action.name,civic_line)
	return true

## Solo-only neighbour talk for the Chapter V open-sky residents
## (ch5_open_sky_neighbours), mirroring annex_vault_accord_talk:
## shared sessions see the greeting only, state changes save or
## roll back whole. Positions are clear of every story prompt, so
## this never shadows a site, shrine, bench or travel gate.
func open_sky_neighbour_id()->String:
	if not started or not is_instance_valid(player) or not player.alive or in_combat() or dungeon.inside():return ""
	var depth=preload("res://scripts/ch5_open_sky_neighbours.gd")
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	var wind=load("res://scripts/underroot/windgrass_story.gd")
	if plains_allowed() and plains.holds(player.global_position):
		return depth.nearby(plains.ID,player.global_position-plains.CENTER)
	if windgrass_allowed() and wind.holds(player.global_position):
		return depth.nearby(wind.ID,player.global_position-wind.CENTER)
	return ""

func open_sky_talk()->bool:
	var resident_id:=open_sky_neighbour_id()
	if resident_id=="":return false
	var depth=preload("res://scripts/ch5_open_sky_neighbours.gd")
	var resident:Dictionary=depth.RESIDENTS[resident_id]
	var line:String=resident.name+" — "+resident.role+": "+resident.speech
	if not (is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active())):
		var before:Dictionary=flags.duplicate(true)
		var result:Dictionary=depth.converse(flags,resident_id)
		if result.changed:
			if not save_game():
				flags=before
				hud.toast("The conversation could not be saved.")
			else:
				if result.testimony:
					sfx.play("quest")
					hud.toast("An oral history was recorded in your journal")
				if str(result.line)!="":line+=" "+str(result.line)
	hud.show_dialog(resident.name,line)
	return true

func plains_interact()->bool:
	if plains_road_interact():return true
	if plains_civic_interact():return true
	if exterior_service_interact():return true
	if windgrass_interact():return true
	if open_sky_talk():return true
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	var pos:Vector3=player.global_position
	if not plains.holds(pos):
		if plains_allowed() and pos.distance_to(plains.VAULT_EXIT)<=1.8:
			plains_travel(true)
			return true
		return false
	if not plains_allowed():
		dungeon._move(Lebellia.RETURN)
		return true
	if not started or not player.alive or in_combat() or dungeon.inside():return true
	if pos.distance_to(plains.ARRIVAL)<=1.8:
		plains_travel(false)
		return true
	var id:String=plains.at_site(pos)
	if id=="":return false
	var proposal:Dictionary=plains.propose(flags,id)
	if not proposal.is_empty():
		var old:Variant=flags.get(plains.KEY)
		flags[plains.KEY]=proposal
		if not save_game():
			if old==null:flags.erase(plains.KEY)
			else:flags[plains.KEY]=old
			hud.toast("The frontier record could not be saved. Try again.")
			return true
		if id=="fox_scout" and plains.first_contact(flags):
			hud.toast("Final chapter — The Great Plains")
	var chapter=preload("res://scripts/underroot/plains_chapter.gd")
	var plains_line:String=plains.speech(id,flags) if id in chapter.records(flags) else chapter.blocked_line(flags)
	if id in chapter.records(flags):
		var plains_depth:=ch45_talk_line(id)
		if plains_depth!="":plains_line+=" "+plains_depth
	hud.show_dialog(chapter.speaker(id),plains_line)
	return true

func plains_sync_exit()->void:
	var entry:Dictionary=world.region_stream.live.get(ACT.REGION,{})
	var group:Node=entry.get("root")
	if not is_instance_valid(group):return
	var old:Node=group.get_node_or_null("OuterPlainsGate")
	if not plains_allowed():
		if is_instance_valid(old):old.queue_free()
		return
	if is_instance_valid(old):return
	var gate:=Node3D.new()
	gate.name="OuterPlainsGate"
	group.add_child(gate)
	gate.global_position=load("res://scripts/underroot/great_plains_story.gd").VAULT_EXIT
	preload("res://scripts/underroot/routes.gd").marker(gate,Vector3.ZERO,"Beyond the Tree — Great Plains")

func vault_goal(current:String)->Array:
	var stage:=vault_stage()
	var owed:String=preload("res://scripts/chapter_legwork.gd").current(self)
	# Match chapter_legwork.vault_wait: route players toward the actual prerequisite,
	# not a chamber whose interaction is still locked.
	if owed.begins_with("night_") or owed in ["lamps","valves","names","hushers","grates","voices"]:
		var spot:Dictionary=preload("res://scripts/chapter_legwork.gd").next_spot(flags,owed)
		return underroot_goal(current,spot.region,spot.at-preload("res://scripts/underroot/routes.gd").CENTERS[spot.region],preload("res://scripts/chapter_legwork.gd").next_line(flags,owed))
	if stage==4:
		if plains_allowed():
			return underroot_goal(current,ACT.REGION,Vector3(16,0,0),"Follow the recovered route to the Great Plains")
		return ["UNAA-XII","The Roads That Remember — next chapter",player.global_position]
	var site:String=["listen","relay","custodian","custodian"][stage]
	return underroot_goal(current,ACT.REGION,ACT.SITES[site],ACT.objective(stage))

func unaa_awake()->bool:
	return underroot_route_allowed() and UNAA.valid(flags.get("underroot_unaa",{}))
func unaa_archive_allowed()->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	return started and is_instance_valid(player) and player.alive and not in_combat() and unaa_awake() and (routes.at(player.global_position)!="" or navigator_controls_allowed())
func _unaa_commit(state:Dictionary)->bool:
	if not underroot_route_allowed() or not UNAA.valid(state):return false
	var old:Variant=flags.get("underroot_unaa")
	flags.underroot_unaa=state
	if save_game():return true
	if old==null:flags.erase("underroot_unaa")
	else:flags.underroot_unaa=old
	return false
func unaa_sync()->void:
	var entry:Dictionary=world.region_stream.live.get("underroot_archive",{})
	var group:Node=entry.get("root")
	if not is_instance_valid(group):return
	var nodes:=group.find_children("UNAA_XII","AnimatedSprite3D",true,false)
	if nodes.is_empty():return
	var robot:AnimatedSprite3D=nodes[0]
	var awake:=unaa_awake()
	robot.visible=not (navigator_enabled() and navigator.mode!="archive")
	robot.modulate=Color.WHITE if awake else Color("#898783")
	if awake and not robot.is_playing():robot.play("awake")
	elif not awake and robot.is_playing():robot.stop()
	var labels:=group.find_children("UNAA_Name","Label3D",true,false)
	if not labels.is_empty():
		labels[0].visible=robot.visible
		labels[0].text=UNAA.NAME if awake else "Dormant Navigator"
func unaa_record(id:String)->bool:
	if not unaa_archive_allowed():return false
	var routes=preload("res://scripts/underroot/routes.gd")
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	var region:=routes.at(player.global_position)
	var local:Vector3=player.global_position-routes.CENTERS[region]
	var source_ok:bool=(id=="accord_ledger" and region=="underroot_accord" and catalog.site_at(region,local)=="rook") or (id=="memorial_register" and region=="underroot_hushbell" and preload("res://scripts/underroot/hushbell.gd").resident(local)=="keeper") or (id=="annex_index" and region=="underroot_annex" and catalog.site_at(region,local)=="index")
	if not source_ok:return false
	var proposed:=UNAA.add(flags.underroot_unaa,id)
	if proposed.is_empty() or not _unaa_commit(proposed):return false
	hud.toast("UNAA-XII preserved: "+UNAA.RECORDS[id].title)
	return true
func unaa_interact_machine()->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	if not underroot_route_allowed() or not started or not player.alive or in_combat() or routes.at(player.global_position)!="underroot_archive" or catalog.site_at("underroot_archive",player.global_position-routes.CENTERS["underroot_archive"])!="machine":return false
	if unaa_awake():
		hud.windows.open("unaa_archive")
		return true
	if not deep_progress.done.has("report"):return false
	if int(deep_progress.bag.get("repair_key",0))<1:
		hud.show_dialog("Dormant Navigator","The repair socket is empty. Rook has a spare Harmonic Repair Key.")
		return true
	var before:=deep_progress.snapshot()
	if underroot_persistence_enabled() and not deep_progress.consume_repair_key():return false
	if not _unaa_commit(UNAA.initial()):
		if underroot_persistence_enabled():
			var restored=deep_progress.replay(before)
			if restored!=null:deep_progress=restored
		hud.toast("Archive save failed. Your repair key is safe.")
		return true
	if not underroot_persistence_enabled():deep_progress.consume_repair_key()
	unaa_sync()
	sfx.play("unaa_awake")
	hud.show_dialog(UNAA.NAME,UNAA.BOOT)
	return true
func unaa_goal()->Array:
	var routes=preload("res://scripts/underroot/routes.gd")
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	if not unaa_awake():
		if int(deep_progress.bag.get("repair_key",0))<1:return ["underroot_accord",catalog.SITES.underroot_accord.rook.at,"Collect Rook's Harmonic Repair Key"]
		return ["underroot_archive",catalog.SITES.underroot_archive.machine.at,"Awaken UNAA-XII"]
	match UNAA.next_record(flags.underroot_unaa):
		"accord_ledger":return ["underroot_accord",catalog.SITES.underroot_accord.rook.at,"Preserve the Accord ledger"]
		"memorial_register":return ["underroot_hushbell",preload("res://scripts/underroot/hushbell.gd").KEEPERS.keeper.at,"Preserve the lantern register"]
		"annex_index":return ["underroot_annex",catalog.SITES.underroot_annex.index.at,"Preserve the damaged index"]
	return []
func underroot_goal(current:String,dest:String,local:Vector3,caption:String)->Array:
	var routes=preload("res://scripts/underroot/routes.gd")
	if current==dest:return ["Deep Accord survey",caption,routes.CENTERS[dest]+local]
	var next:=routes.hop(current,dest,unaa_awake(),vault_ready())
	if next=="":return ["Deep Accord survey","No surveyed path to "+routes.NAMES.get(dest,dest),player.global_position]
	return ["Deep Accord survey","Via "+routes.NAMES[next]+" — "+caption,routes.arrival(current,next)]
func underroot_workbench_allowed()->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_economy_enabled and shared_presence.qa_economy_site()=="forge" and "lantern_craft" in shared_presence.qa_economy.get("done",[])
	var routes=preload("res://scripts/underroot/routes.gd")
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	var id:="underroot_accord"
	return underroot_route_allowed() and started and player.alive and not in_combat() and routes.at(player.global_position)==id and catalog.site_at(id,player.global_position-routes.CENTERS[id])=="forge" and deep_progress.done.has("lantern_craft")
## Save/load retention for Ch IV-V progress keys (C02 flip): keyed to the
## campaign policy + story eligibility in the flags themselves, never to
## the solo-session gate -- connecting to the shared world (or loading
## while connected) must not erase campaign progress. Native flagless
## still strips exactly as before; old web saves hold none of these keys
## and simply start the charter fresh (no migration).
func campaign_progress_retained(f:Dictionary)->Dictionary:
	var on:bool=preload("res://scripts/underroot/campaign_policy.gd").campaign_enabled()
	var plains=load("res://scripts/underroot/great_plains_story.gd")
	var plains_on:bool=on and plains.eligible(f)
	return {"campaign":on,
		"roads":on and ROADS.ready(f.get("underroot_act",{}),f.get("underroot_unaa",{})),
		"plains":plains_on,
		"windgrass":on and load("res://scripts/underroot/windgrass_story.gd").eligible(f),
		"exterior":on and load("res://scripts/underroot/exterior_story.gd").eligible("briarwood_commons",f),
		"services":plains_on and plains.first_contact(f)}
func underroot_persistence_enabled()->bool:
	if preload("res://scripts/underroot/campaign_policy.gd").release_enabled():return true
	return "--qa-underroot-persistence" in OS.get_cmdline_user_args() and underroot_route_allowed()
func underroot_checkpoint()->bool:
	if not underroot_persistence_enabled() or not underroot_workbench_allowed():return false
	var ok:=save_game()
	hud.toast("Expedition checkpoint preserved" if ok else "Checkpoint failed; previous save retained")
	return ok
func underroot_gear_active()->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	if not started or not is_instance_valid(player) or not player.alive or dungeon.inside():return false
	var region:=preload("res://scripts/underroot/routes.gd").at(player.global_position)
	return region!="" and underroot_region_allowed(region)
func underroot_equip(id:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_economy_action("equip",id)
	return underroot_workbench_allowed() and deep_progress.equip(id,player.class_id)
func underroot_unequip(slot:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_economy_action("unequip",slot)
	return underroot_workbench_allowed() and deep_progress.unequip(slot)
func underroot_craft(id:String)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return shared_presence.qa_economy_action("craft",id)
	if not underroot_workbench_allowed():return false
	return deep_progress.craft(id)
const DRIPGLASS_REGION:="underroot_lumenwater"
const DRIPGLASS_SHELF:=Vector3(14,0,-10)
const DRIPGLASS_ART:="res://art/enemies/dripglass_choir.png"
func dripglass_enabled()->bool:
	var args:=OS.get_cmdline_user_args()
	return not OS.has_feature("web") and "--regional-exclusive-preview" in args and "--qa-underroot-deep-combat" in args and underroot_route_allowed() and (ResourceLoader.exists(DRIPGLASS_ART,"Texture2D") or "--qa-dripglass-allow-placeholder" in args)
func spawn_deep_foes(id:String,group:Node3D)->void:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return
	if not underroot_route_allowed() or not preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled():return
	var routes=preload("res://scripts/underroot/routes.gd")
	var roster:Dictionary={"underroot_lumenwater":{"bonewatch":Vector3(-9,0,4),"root_husk":Vector3(9,0,4),"sporeling":Vector3(-14,0,-3),"root_crawler":Vector3(14,0,-4),"lantern_moth":Vector3(2,0,8)},"underroot_archive":{"brass_revenant":Vector3(8,0,-3)}}
	if id==DRIPGLASS_REGION and dripglass_enabled():
		roster[id]["dripglass_choir"]=DRIPGLASS_SHELF
	if id==ACT.REGION and vault_ready():
		var encounter:=ACT.encounter(vault_stage())
		if encounter!="":roster[id]={encounter:ACT.SPAWNS[encounter]}
	for foe in roster.get(id,{}):
		if deep_progress.defeated.has(foe) or group.get_children().any(func(n):return n.has_meta("deep_foe") and n.get_meta("deep_foe")==foe):continue
		var e:=Enemy.new()
		e.game=self
		e.process_mode=Node.PROCESS_MODE_PAUSABLE
		group.add_child(e)
		e.init_deep(foe,routes.CENTERS[id]+roster[id][foe])
		e.died.connect(_on_enemy_died)
		enemies.append(e)
func underroot_route(target_id:String)->bool:
	var routes=preload("res://scripts/underroot/routes.gd")
	if not underroot_route_allowed() or not started or not player.alive or in_combat() or dungeon.inside():return false
	var source:=routes.at(player.global_position)
	if source=="":
		var trade:bool=target_id=="underroot_accord" and player.global_position.distance_to(routes.TRADE_GATE)<=1.8 and deep_progress.done.has("report")
		var seal:bool=target_id==routes.IDS[0] and int(flags.dungeons.get("severedroot",0))>0 and player.global_position.distance_to(load("res://scripts/lebellia_ring.gd").BRIDGE)<1.4
		if not trade and not seal and (target_id!=routes.IDS[0] or Lebellia.nearby(player.global_position)!="watch"):return false
		if not save_game():return _deny("Could not save expedition checkpoint")
		if not world.region_stream.registry.enable_underroot_preview():return false
		if trade:source="lebellia_trade"
		elif not underroot_persistence_enabled():deep_progress.reset()
	elif not underroot_region_allowed(source) or routes.next_at(player.global_position)!=target_id:return false
	var arrival:Vector3
	if target_id=="lebellia_trade":
		if not deep_progress.done.has("report"):return _deny("Complete the Accord survey first")
		arrival=routes.TRADE_GATE
	elif target_id=="lebellia":
		var desk:=Lebellia.npc("watch")
		arrival=Lebellia.at(float(desk.x),float(desk.z))
	elif target_id in routes.IDS:
		if not underroot_region_allowed(target_id):return _deny("Survey destination is locked")
		arrival=routes.arrival(target_id,source)
		if not arrival.is_finite():return false
		world.region_stream.ensure(target_id)
		if not world.region_stream.live.has(target_id):return false
	else:return false
	hud.close_menus()
	dungeon._move(arrival)
	unaa_sync()
	hud.toast("Survey preview: "+str(routes.NAMES.get(target_id,"Lebellia")))
	return true

## Local field discovery models live under the streamed region root. They are
## deliberately decorative and never become owned pets or shared entitlement.
func underroot_sync_companion_views()->void:
	var entry:Dictionary=world.region_stream.live.get("underroot_lumenwater",{})
	var group:Node3D=entry.get("root")
	if not is_instance_valid(group):return
	var existing:=group.get_node_or_null("SurveyChorlings")
	var shared:bool=is_instance_valid(shared_presence) and shared_presence.qa_expedition
	var allowed:bool=underroot_region_allowed("underroot_lumenwater") and (not shared or shared_presence.qa_companions_enabled)
	if not allowed:
		if is_instance_valid(existing):existing.free()
		return
	var discovery=preload("res://scripts/underroot/companion_discovery.gd")
	var notes:Array=shared_presence.qa_companion_state.get("observations",[]) if shared else deep_progress.observations.keys()
	var clues:Array[Dictionary]=discovery.discover("underroot_lumenwater",notes)
	var ids:Array=[]
	for clue in clues:ids.append(clue.id)
	var owned:Array=shared_presence.qa_companion_state.get("owned",[]) if shared else []
	if is_instance_valid(existing) and existing.get_meta("ids",[])==ids and existing.get_meta("owned",[])==owned:return
	if is_instance_valid(existing):existing.free()
	if ids.is_empty():return
	var models: GDScript = load("res://scripts/underroot/companion_view.gd")  # only after a discovered regional companion exists
	var holder:=Node3D.new()
	holder.name="SurveyChorlings"
	holder.set_meta("ids",ids)
	holder.set_meta("owned",owned.duplicate())
	group.add_child(holder)
	for clue in clues:
		var model:Node3D=models.build(clue.id)
		if model==null:continue
		holder.add_child(model)
		model.position=Vector3(5,0,9) if clue.id=="chorling:gleamcoil" else Vector3(-5,0,-8)
		model.scale=Vector3.ONE*.65
		var label:=Label3D.new()
		label.text=clue.name+(" | Befriended" if clue.id in owned else " | Survey sighting")
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=30
		label.outline_size=8
		label.pixel_size=.009
		model.add_child(label)
		label.position.y=2.0

## Solo-only neighbour talk for the Accord/Annex/Vault residents
## (ch4_annex_vault_accord_depth), mirroring the Lumenwater/Brass
## block in underroot_interact: shared sessions see the greeting
## only, state changes save or roll back whole.
func annex_vault_accord_talk(id:String,local:Vector3)->bool:
	var depth=preload("res://scripts/ch4_annex_vault_accord_depth.gd")
	var resident_id:=depth.nearby(id,local)
	if resident_id=="":return false
	var resident:Dictionary=depth.RESIDENTS[resident_id]
	var line:String=resident.name+" — "+resident.role+": "+resident.speech
	if not (is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active())):
		var before:Dictionary=flags.duplicate(true)
		var result:Dictionary=depth.converse(flags,resident_id)
		if result.changed:
			if not save_game():
				flags=before
				hud.toast("The conversation could not be saved.")
			else:
				if result.testimony:
					sfx.play("quest")
					hud.toast("An oral history was recorded in your journal")
				if str(result.line)!="":line+=" "+str(result.line)
	hud.show_dialog(resident.name,line)
	return true

func underroot_interact()->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	if plains_interact():return true
	var routes=preload("res://scripts/underroot/routes.gd")
	var id:=routes.at(player.global_position)
	if id=="":
		if underroot_route_allowed() and player.global_position.distance_to(routes.TRADE_GATE)<=1.8:
			if not underroot_route("underroot_accord"):hud.toast("Old trade stair — complete the Accord survey")
			return true
		return false
	if not underroot_region_allowed(id):
		dungeon._move(routes.RETURN)
		return true
	if not started or not player.alive or in_combat() or dungeon.inside():return true
	var target_id:=routes.next_at(player.global_position)
	if target_id!="":
		underroot_route(target_id)
		return true
	if id==ACT.REGION:
		if annex_vault_accord_talk(id,player.global_position-routes.CENTERS[id]):pass
		elif ACT.rest_at(player.global_position-routes.CENTERS[id]):vault_rest()
		else:vault_interact()
	elif id==routes.IDS[1]:
		var refuge=preload("res://scripts/underroot/refuge.gd")
		var local:Vector3=player.global_position-routes.CENTERS[id]
		if refuge.at_service("rest",local):
			underroot_rest()
			return true
		if refuge.at_service("archive",local):
			sfx.play("refuge_archive")
			if unaa_awake():hud.windows.open("unaa_archive")
			else:hud.windows.open("journal","",3)
			return true
		var life=preload("res://scripts/underroot/refuge_life.gd")
		var resident:=life.nearby(player.global_position-routes.CENTERS[id],refuge_shift,refuge_shift_timer)
		if resident=="provisions":
			var provision_line:=ch45_talk_line(resident)
			if provision_line!="":hud.toast(provision_line)
			hud.windows.open("underroot_provisions")
		elif resident!="":
			var line:String=life.PEOPLE[resident].speech
			var depth_line:=ch45_talk_line(resident)
			if depth_line!="":line+=" "+depth_line
			for care in deep_progress.CARE:
				if deep_progress.CARE[care].resident==resident and underroot_steward_allowed(care):
					line+=" | Optional stewardship available in Journal > Expeditions."
			hud.show_dialog(life.PEOPLE[resident].name,line)
		else:preload("res://scripts/regional_festivals.gd").interact(self)
	elif id=="underroot_hushbell":
		var hollow=preload("res://scripts/underroot/hushbell.gd")
		var resident:=hollow.resident(player.global_position-routes.CENTERS[id])
		if resident!="":
			if resident=="keeper" and unaa_record("memorial_register"):
				hud.show_dialog(hollow.KEEPERS[resident].name,"Take a copy of our register. Keep the names we do not know as carefully as the names we do.")
			else:hud.show_dialog(hollow.KEEPERS[resident].name,hollow.KEEPERS[resident].speech)
	else:
		var catalog=preload("res://scripts/underroot/deep_catalog.gd")
		if id=="underroot_lumenwater":
			var field=preload("res://scripts/underroot/field_notes.gd")
			var record:=field.nearby(player.global_position-routes.CENTERS[id])
			if record!="":
				var fresh:bool=deep_progress.observe(record)
				if fresh:underroot_sync_companion_views()
				if record!="spring":
					var discovery=preload("res://scripts/underroot/companion_discovery.gd")
					var clues:Array[Dictionary]=discovery.discover(id,deep_progress.observations.keys())
					var note:String=field.RECORDS[record].note+(" | Field note recorded." if fresh else " | Already recorded.")
					for clue in clues:
						note+=" | Survey lead: "+str(clue.name)+". "+str(clue.description)
					hud.show_dialog(field.RECORDS[record].name,note)
					return true
		if id in ["underroot_lumenwater","underroot_archive"]:
			var depth=preload("res://scripts/ch4_lumen_brass_depth.gd")
			var resident_id:=depth.nearby(id,player.global_position-routes.CENTERS[id])
			if resident_id!="":
				var resident:Dictionary=depth.RESIDENTS[resident_id]
				var line:String=resident.name+" — "+resident.role+": "+resident.speech
				if not (is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active())):
					var before:Dictionary=flags.duplicate(true)
					var result:Dictionary=depth.converse(flags,resident_id)
					if result.changed:
						if not save_game():
							flags=before
							hud.toast("The conversation could not be saved.")
						else:
							if result.testimony:
								sfx.play("quest")
								hud.toast("An oral history was recorded in your journal")
							if str(result.line)!="":line+=" "+str(result.line)
				hud.show_dialog(resident.name,line)
				return true
		if id in ["underroot_accord","underroot_annex"]:
			if annex_vault_accord_talk(id,player.global_position-routes.CENTERS[id]):return true
		var site:=catalog.site_at(id,player.global_position-routes.CENTERS[id])
		if site!="":
			if site=="machine" and unaa_interact_machine():return true
			if site=="rook" and id=="underroot_accord" and deep_progress.done.has("report") and not unaa_awake() and not deep_progress.bag.has("repair_key"):
				if not deep_progress.grant_repair_key():return false
				hud.show_dialog("Rook, Rat Surveyor","Here is a spare Harmonic Repair Key. Try it in the navigator's socket.")
				return true
			if site=="rook" and unaa_record("accord_ledger"):
				hud.show_dialog("Rook, Rat Surveyor","Two copies, not one truth. UNAA-XII may keep both accounts.")
				return true
			if site=="index" and id=="underroot_annex":
				if unaa_record("annex_index"):hud.show_dialog(UNAA.NAME,"Index fragment preserved. Destination field absent. I will not invent it.")
				elif unaa_awake():hud.windows.open("unaa_archive")
				return true
			var line:=deep_progress.visit(id,site)
			if site=="forge" and underroot_workbench_allowed():
				hud.toast(line)
				hud.windows.open("underroot_workbench")
			else:hud.show_dialog(catalog.SITES[id][site].name,line+" | Next: "+deep_progress.objective())
	return true

func settlement_delivery(site:String)->bool:
	if not Community.WORKS.has(site) or not living_service_allowed(Community.WORKS[site].npc):return _deny("Speak to the local caretaker in solo play")
	var before:=flags.duplicate(true)
	var now:=Time.get_unix_time_from_system()
	var job:=LivingWorld.commission(flags,site,now)
	if not LivingWorld.deliver(flags,site,now):return _deny("Commission requirements not met")
	if not save_game():
		flags=before
		return _deny("Commission save failed; supplies returned")
	hud.banner("Settlement commission","+%d Chimes | %s" % [job.coins,LivingWorld.rank(flags,site)])
	return true

func secret_available(id:String)->bool:
	if not LivingWorld.secret_visible(flags,id) or LivingWorld.secret_solved(flags,id):return false
	if not started or not player.alive or in_combat() or dungeon.inside():return false
	if is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active()):return false
	return player.global_position.distance_to(LivingWorld.secret_anchor(id))<=2.1

func answer_secret(id:String,answer:String)->bool:
	if not secret_available(id):return _deny("Return to the local landmark outside combat")
	var before:=flags.duplicate(true)
	if not LivingWorld.solve_secret(flags,id,answer):return _deny("The clue does not match. Read the hint and try again.")
	if not save_game():
		flags=before
		return _deny("Discovery could not be saved")
	hud.banner("Optional discovery",LivingWorld.SECRETS[id].name+" recorded in your journal")
	return true

func evolve_chorling(id:String)->bool:
	if not Data.CHORLINGS.has(id) or not living_service_allowed("reed-tamer"):return _deny("Speak to Reed in solo play")
	var before:=flags.duplicate(true)
	if not LivingWorld.evolve(flags,id):return _deny("Kindred bond and supplies required")
	player.refresh_stats()
	if not save_game():
		flags=before
		player.refresh_stats()
		return _deny("Evolution save failed; supplies returned")
	hud.banner("Harmonic awakening",chorling_name(id)+" has awakened")
	return true

func set_chorling_stance(value:String)->bool:
	if value not in ["auto","manual"]:
		return false
	var previous:=ChorlingProfiles.stance(flags)
	flags.chorling_stance=value
	if not save_game():
		flags.chorling_stance=previous
		return _deny("Could not save companion preference")
	return true

func command_chorling(from_menu:=false)->bool:
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	if input_locked(from_menu):
		return false
	if is_instance_valid(shared_presence) and shared_presence.uses_authoritative_movement():
		return shared_presence.command_shared_chorling()
	var id:String=flags.companion
	if id=="" or not id in flags.chorlings or not chorlings.has(id) or not player.alive:
		return _deny("Choose a companion first")
	if chorlings[id].act_cd>0.0:
		return _deny("Companion skill is recharging")
	if not chorlings[id].assist():
		return _deny("No suitable target for this companion's skill")
	return true

func swap_chorling() -> void:
	var own: Array = flags.chorlings.filter(func(id): return chorlings.has(id))
	if own.is_empty() or (own.size() == 1 and flags.companion == own[0]):
		return
	select_chorling(own[(own.find(flags.companion) + 1) % own.size()])

## Hear / show-map (backlog #45): ask the Chorling walking with
## you what it hears nearby; it points at the map, too. Text
## only — no gates, no rewards, cooldown is session-only state
## (chorling_ability_state), never written to flags or the save.
func use_chorling_ability() -> bool:
	if input_locked():
		return false
	var id: String = flags.companion
	if id == "" or not id in flags.chorlings or not chorlings.has(id) or not player.alive:
		return _deny("Choose a companion first")
	var result := ChorlingAbilities.use(chorling_ability_state, id, flags,
		Time.get_ticks_msec() / 1000.0)
	chorling_ability_state = result.state
	if not result.ok:
		return _deny(str(result.hear))
	chorling_map_marker = result.marker
	sfx.play("ui")
	hud.banner("%s listens" % chorling_name(id),
		"%s\n%s\n%s" % [result.hear, result.map,
			ChorlingAbilities.compass_line(result.marker,
				player.global_position)])
	if not hud.bigmap.visible:
		hud.toggle_map()
	return true

func chorling_bonus(key: String) -> float:
	return ChorlingProfiles.bonus(flags, key)

func chorling_speed() -> float:
	return ChorlingProfiles.speed(flags)

func chorling_aggro() -> float:
	return ChorlingProfiles.aggro(flags)

## Picks up or works one world item.
func use_item(it: Dictionary) -> void:
	if persistent_realm: return
	if not item_available(it):return
	# The companion cache has an XP reward and its own existing path.
	if it.type=="cache":
		flags.cache = true
		flags.silver += 2
		hud.banner("Drizzlet found a hidden spring", "+2 Cloudsilver  +200 XP")
		player.gain_xp(200)
		sfx.play("quest")
		update_world()
		save_game()
		return
	var previous:Dictionary=flags.duplicate(true)
	var message:=""
	match it.type:
		"wood", "silver", "dew":
			flags[it.type] += 1
			if it.type != "dew":flags.taken.append(it.id)
			message="+1 %s" % Data.MATERIALS[it.type]
		"sluice":
			flags.sluices.append(it.id)
			message="The sluice groans open.  (%d/2)" % flags.sluices.size()
		"winch":
			flags.branch = true
			message="The fallen bough swings down across the stream."
		_:return
	if not save_game():
		flags=previous
		hud.toast("Progress could not be saved. Try again.")
		return
	say(message)
	if it.type=="sluice" and flags.sluices.size()==2:
		hud.banner("The channels are clear", "Water can flow again")
	sfx.play("quest")
	update_world()

func nearby_item() -> Dictionary:
	for it in ITEMS:
		if player.global_position.distance_to(it.pos) < 1.9 and item_available(it):
			return it
	return {}

func _label3d(at: Vector3, text: String, c: Color) -> void:
	var l := Label3D.new()
	l.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	l.text = text
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 36
	l.outline_size = 10
	l.pixel_size = 0.006
	l.position = at
	# Draw ratchet 2026-12-19: building/dungeon/bell signs drew at any
	# distance (73 far-unculled Label3D at the orchard spot, the largest
	# remaining far family). Same 58 m + 6 m fade as scenery landmarks;
	# 36 pt at pixel_size 0.006 is unreadable well before that.
	l.visibility_range_end = 58.0
	l.visibility_range_end_margin = 6.0
	world.add_child(l)

static func zone_at(p: Vector3) -> String:
	return Weather.zone_at(p)

func in_combat() -> bool:
	return enemies.any(func(e): return e.alive and e.target != null and e.global_position.distance_to(player.global_position) < 14.0)


## The first departure into streamed settlements must not build incomplete
## scenery. Keep the hero at the current checkpoint and let them retry the
## same interaction; never debit, advance a flag, or start travel on failure.
func require_later_pack() -> bool:
	var pack: Node = world.get("later_pack") if world != null else null
	if pack == null or pack.mounted:
		return true
	var retry: bool = pack.state == "failed"
	pack.request()
	return _deny("Retrying the journey download. Try again when ready." if retry else "Preparing the far lands. Try again when ready.")


## The seed-pod between Lotte and Cloudgrove. Going up costs Chimes and needs some experience; coming down is free.
func sky_ferry(up: bool) -> bool:
	if world.region_stream.capital_transition:return false
	if not player.alive or town.nearby() != ("hopper" if up else "gale"):
		return false
	if in_combat():
		return _deny("Cannot travel while in combat")
	if up:
		var chain:GDScript=load("res://scripts/story_chain.gd")
		if not chain.cloudgrove_open(flags):
			return _deny(chain.cloudgrove_lock(flags))
		if player.level < Cloudgrove.LEVEL:
			return _deny("Reach level %d first" % Cloudgrove.LEVEL)
		if flags.coins < Cloudgrove.FEE:
			return _deny("Not enough Chimes")
		if not require_later_pack():
			return false
	var staged:bool=OS.has_feature("web") or "--qa-staged-cloud" in OS.get_cmdline_user_args()
	if staged:
		if not save_game():return _deny("Could not preserve the travel checkpoint")
		if up and not world.region_stream.live.has("cloudgrove"):
			_staged_sky_ferry()
			return true
	var previous:Vector3=player.global_position
	var old_coins:int=flags.coins
	var had_intro:bool=flags.has("cloudgrove_intro_seen")
	var old_intro:Variant=flags.get("cloudgrove_intro_seen")
	if up:
		flags.coins -= Cloudgrove.FEE
		if arrival_enabled() and not had_intro:
			flags["cloudgrove_intro_seen"] = Cloudgrove.NAME in flags.get("discovered_regions", [])
		dungeon._move(Cloudgrove.landing())
	else:
		dungeon._move(Items.NPCS.hopper.at + Vector3(0.4, 0, 1.2))
	if not save_game():
		flags.coins=old_coins
		if had_intro:flags["cloudgrove_intro_seen"]=old_intro
		else:flags.erase("cloudgrove_intro_seen")
		dungeon._move(previous)
		return _deny("Could not save arrival; returned to the departure point")
	say("The seed-pod climbs into the clouds." if up else "The seed-pod sets you down in Chimecross.")
	sfx.play("quest")
	return true

func _staged_sky_ferry()->void:
	var stream=world.region_stream
	var tree:=get_tree()
	var was_paused:=tree.paused
	var source:Vector3=player.global_position
	stream.capital_transition=true
	tree.paused=true
	stream.travel_mark("cloudgrove","begin")
	await tree.process_frame
	stream.release_for_staged_travel("cloudgrove")
	await tree.process_frame
	await tree.process_frame
	var ready:bool=await stream.prepare_cloud()
	stream.capital_transition=false
	var ok:=false
	if ready and player.alive and player.global_position==source:
		stream.travel_mark("cloudgrove","loaded")
		ok=sky_ferry(true)
	if not ok:
		stream.cancel_prepared("cloudgrove")
		stream.update(player.global_position)
	stream.travel_mark("cloudgrove","saved" if ok else "failed")
	tree.paused=was_paused

## Skipper Lotte's fee grows with how dangerous the far end is.
func ferry_fee(stone: String) -> int:
	if not WAYSTONES.has(stone):
		return 10
	return 10 + 3 * int(ZONE_LEVEL.get(zone_at(WAYSTONES[stone]), 1))

## Where she can take you: every waystone you have visited, apart from the one beside her.
func ferry_stops() -> Array:
	return WAYSTONES.keys().filter(func(stone): return stone != "Chimecross" and stone in waystones)

## One way, paid in Chimes, and only from beside her.
func ferry(stone: String) -> bool:
	if not stone in ferry_stops() or not player.alive or town.nearby() != "hopper":
		return false
	if in_combat():
		return _deny("Cannot travel while in combat")
	var fee := ferry_fee(stone)
	if flags.coins < fee:
		return _deny("Not enough Chimes")
	if world.region_stream.capital_transition:return false
	if not save_game():return _deny("Could not preserve the travel checkpoint")
	var previous:Vector3=player.global_position
	var previous_coins:int=flags.coins
	flags.coins -= fee
	dungeon._move(WAYSTONES[stone] + Vector3(0, 0, 1.2))
	if not save_game():
		flags.coins=previous_coins
		dungeon._move(previous)
		return _deny("Could not save arrival; returned to the departure point")
	say("Skipper Lotte hops you to %s for %d Chimes." % [stone, fee])
	sfx.play("quest")
	return true

## Optional surface preview: native only, isolated save, no shared-world endpoint.
func _flourpuff_preview_allowed() -> bool:
	if OS.has_feature("web") or not "--regional-exclusive-preview" in OS.get_cmdline_user_args():
		return false
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		return false
	if save_path.get_base_dir().simplify_path().replace("\\", "/") != scratch.simplify_path().replace("\\", "/"):
		return false
	if not is_instance_valid(shared_presence) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		return false
	return shared_presence._arg("world-url").is_empty() and shared_presence.endpoint.is_empty() and not shared_presence.connected and not shared_presence.connecting and not shared_presence.authed and not shared_presence.home_active()

func _place_flourpuff_preview() -> void:
	if not _flourpuff_preview_allowed() or not ResourceLoader.exists("res://art/enemies/flourpuffmarmot.png", "Texture2D"):
		return
	if zone_at(FLOURPUFF_HOME) != "Chimecross":
		return
	if enemies.any(func(f): return is_instance_valid(f) and f.kind == FLOURPUFF_KIND):
		return
	var marmot := _spawn(FLOURPUFF_KIND, FLOURPUFF_HOME, 1)
	marmot.local_pocket = FLOURPUFF_POCKET
	marmot.local_zone = "Chimecross"
	marmot.rule_cd = 0.0
	_label3d(Vector3(-5.1, 1.52, -19.15), "Mill's flour patch →\nSidestep the sneeze", Color("efd59c"))

## Only the isolated launcher may opt into a Wave 2 encounter. It owns this single foe.
const PlainsWatch=preload("res://scripts/underroot/plains_watch.gd")
var plains_watch_actors:Dictionary={}

func plains_watch_enabled()->bool:
	if preload("res://scripts/underroot/campaign_policy.gd").release_enabled():return plains_allowed() and not "--regional-exclusive-preview" in OS.get_cmdline_user_args()
	if not exterior_resume_profile() or not plains_allowed() or "--regional-exclusive-preview" in OS.get_cmdline_user_args():return false
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or save_path.get_base_dir().simplify_path().replace("\\","/")!=scratch.simplify_path().replace("\\","/"):return false
	if not OS.get_environment("BELLROOT_WORLD_URL").is_empty() or not is_instance_valid(shared_presence):return false
	return shared_presence.endpoint.is_empty() and shared_presence._arg("world-url").is_empty() and not shared_presence.connected and not shared_presence.connecting and not shared_presence.authed and not shared_presence.qa_expedition and not shared_presence.home_active()

func plains_watch_remove(id:String)->void:
	var foe:Variant=plains_watch_actors.get(id)
	plains_watch_actors.erase(id)
	if not is_instance_valid(foe):return
	if target==foe:target=null
	foe._cancel_tell()
	enemies.erase(foe)
	foe.queue_free()

func plains_watch_clear()->void:
	for id in plains_watch_actors.keys():plains_watch_remove(id)

func plains_watch_sync()->void:
	var current:String=preload("res://scripts/underroot/plains_settlement.gd").region(player.global_position) if plains_watch_enabled() and started else ""
	for id in PlainsWatch.IDS:
		var foe:Variant=plains_watch_actors.get(id)
		var allowed:bool=current==PlainsWatch.region(id) and world.region_stream.live.has(current) and PlainsWatch.eligible(flags,id) and not id in PlainsWatch.cleared(flags)
		if not allowed:
			if is_instance_valid(foe):
				if not foe.alive and foe.dying>0.0 and current==PlainsWatch.region(id):continue
				plains_watch_remove(id)
			continue
		if is_instance_valid(foe):
			# Failed reward commit: allow the same encounter to be retried
			# only after the death animation; no free loot or XP.
			if not foe.alive and foe.dying<=0.0:plains_watch_remove(id)
			else:continue
		var row:Dictionary=PlainsWatch.profile(id)
		var e:=preload("res://scripts/regional_exclusive_foe.gd").new()
		e.game=self
		e.process_mode=Node.PROCESS_MODE_PAUSABLE
		world.add_child(e)
		if not e.init_regional(id,row):
			e.queue_free()
			continue
		e.set_meta("plains_watch",id)
		e.died.connect(_on_enemy_died)
		enemies.append(e)
		plains_watch_actors[id]=e

func plains_watch_reward(e:Node)->bool:
	var id:String=str(e.get_meta("plains_watch",""))
	if not plains_watch_enabled() or plains_watch_actors.get(id)!=e or e.alive or not e.reward_allowed() or not PlainsWatch.reward_possible(flags,id):return false
	var proposed:Dictionary=PlainsWatch.proposal(flags,id)
	var old:Variant=flags.get(PlainsWatch.KEY)
	var bag:Dictionary=flags.bag.duplicate(true)
	var coins:int=flags.coins
	var level:int=player.level
	var xp:int=player.xp
	var earned:int=PlainsWatch.XP[id]
	var next:=Skills.advance_xp(level,xp,earned)
	flags[PlainsWatch.KEY]=proposed
	Items.add(flags,e.profile.material,1)
	flags.coins+=PlainsWatch.COINS[id]
	player.level=next.x
	player.xp=next.y
	if not save_game():
		if old==null:flags.erase(PlainsWatch.KEY)
		else:flags[PlainsWatch.KEY]=old
		flags.bag=bag
		flags.coins=coins
		player.level=level
		player.xp=xp
		hud.toast("Watch report could not be saved. Encounter may be retried.")
		return false
	e.set_meta("regional_rewarded",true)
	if player.level>level:
		player.refresh_stats()
		player.hp=player.max_hp
		player.mana=player.max_mana
		on_level_up(false)
	hud.toast("Watch duty complete: "+e.profile.material_name+" • +%d Chimes" % PlainsWatch.COINS[id])
	return true

func spawn_regional_exclusive_preview(id: String) -> Node3D:
	if not _flourpuff_preview_allowed() or OS.get_environment("BELLROOT_EXCLUSIVE_ENCOUNTER") != id:
		return null
	var p: Dictionary = preload("res://scripts/regional_exclusive_rules.gd").profiles().get(id, {})
	if p.is_empty() or zone_at(p.home) != p.zone or zone_at(player.global_position) != p.zone:
		return null
	for foe in enemies:
		if is_instance_valid(foe) and foe.has_meta("regional_exclusive"):
			return foe if foe.get_meta("regional_exclusive") == id else null
	var e := preload("res://scripts/regional_exclusive_foe.gd").new()
	e.game = self
	e.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.add_child(e)
	if not e.init_regional(id, p):
		e.queue_free()
		return null
	e.died.connect(_on_enemy_died)
	enemies.append(e)
	return e

func _spawn(kind: String, at: Vector3, lvl: int, art:String="") -> Node3D:
	var e := Enemy.new()
	e.game = self
	e.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.add_child(e)
	e.init(kind, at, lvl, art)
	e.died.connect(_on_enemy_died)
	enemies.append(e)
	return e

## Species companions only (backlog #52): all five exist now
## (Orra/Rook/Rowan/Marl/Vega), so the old frog-calling recruits
## retire from the square, per the story bible's owner-confirmed
## party rules. Each companion waits at their home once their ask
## is promised; one companion slot for all of them, plus the
## Chorling, who never counts against it. The five callings stay
## exactly what they always were: the hero's own starting kits.
func _make_allies() -> void:
	for a in allies:
		a.queue_free()
	allies.clear()
	for id in Data.COMPANIONS:
		var a := Ally.new()
		a.game = self
		a.process_mode = Node.PROCESS_MODE_PAUSABLE
		world.add_child(a)
		a.init(id, Data.COMPANIONS[id].home)
		allies.append(a)

## The one companion walking with the hero, or null.
func current_companion() -> Node:
	for a in allies:
		if a.recruited:
			return a
	return null

## A companion can be met/swapped only once their gate flag is set.
func companion_available(a: Node) -> bool:
	var gate: String = Data.companion_def(a.class_id).get("gate", "")
	return a.recruited or gate.is_empty() or gate in flags.get("chests", [])

## Party of two: keep the first saved companion, the rest wait at
## home. Nothing is lost from an old, bigger party.
func _trim_party() -> void:
	var kept := false
	for a in allies:
		if a.recruited and kept:
			a.recruited = false
			a.global_position = a.home
		elif a.recruited:
			kept = true

## Player-chosen frog name, saved in flags; old saves fall back.
func hero_name() -> String:
	return PlayerName.display(flags.get("player_name", ""))

## Nickname for a befriended Chorling; empty raw restores species name.
func chorling_name(id: String) -> String:
	return ChorlingProfiles.display_name(flags, id)

func set_chorling_name(id: String, raw: String) -> String:
	if id not in flags.chorlings:
		return "Befriend this Chorling first."
	var problem := "" if PlayerName.clean(raw) == "" else PlayerName.problem(raw, "companion")
	if problem != "":
		return problem
	var previous: Dictionary = flags.chorling_names.duplicate() if flags.get("chorling_names", null) is Dictionary else {}
	flags.chorling_names = previous.duplicate()
	if PlayerName.clean(raw) == "":
		flags.chorling_names.erase(id)
	else:
		flags.chorling_names[id] = PlayerName.clean(raw)
	if not save_game():
		flags.chorling_names = previous
		return "Could not save that name."
	return ""

func set_player_name(raw: String) -> String:
	var problem := PlayerName.problem(raw)
	if problem == "":
		flags.player_name = PlayerName.clean(raw)
	return problem

func choose_class(id: String) -> void:
	player.set_class(id)
	player.shield = 0.0
	player.cooldowns = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	target = null
	if town != null:
		town.reset_bring_seen()
	_make_allies()
	started = true
	hud.close_menus()
	hud.rebuild_hotbar()
	say("You are %s, the %s." % [hero_name(), Data.CLASSES[id].title])
	# Connect presence to the actual game world after character selection.
	# The optional isolated training-room prototype remains developer-only (F8).
	if shared_presence != null:
		shared_presence.activate()

func new_game(id: String, chosen_name: String = "") -> void:
	if persistent_realm:
		_realm_start_calling(id, chosen_name)
		return
	plains_watch_clear()
	preload("res://scripts/chapter_legwork.gd").clear(self)
	preload("res://scripts/plains_bridge_defence.gd").clear(self)
	preload("res://scripts/willowmere_main.gd").reset()
	preload("res://scripts/side_tales.gd").refresh.call_deferred(self)
	preload("res://scripts/chapter_legwork.gd").refresh.call_deferred(self)
	preload("res://scripts/treehouse.gd").refresh.call_deferred(self)
	navigator.reset()
	refuge_shift=0
	refuge_shift_timer=0.0
	deep_progress.reset()
	dungeon.leave(false)
	player.level = 1
	player.xp = 0
	flags = fresh_flags()
	if chosen_name != "":
		set_player_name(chosen_name)
	waystones = ["Chimecross"]
	player.builds = {}
	player.charged = false
	player.alive = true
	player.global_position = HOME
	last_safe_ground = HOME
	map_pin = Vector3.INF
	for e in enemies:
		e.reset()
	for c in chorlings.values():
		c.position = Data.CHORLINGS[c.id].spot
		c.act_cd=2.0
		c.assist_probe=0.0
		c.skill_anim=0.0
	choose_class(id)
	## Chapter 0: Drizzlet took the hero's Dewberry and walks with them from the first step.
	if chorlings.has("drizzlet"):
		flags.chorlings = ["drizzlet"]
		flags.companion = "drizzlet"
		chorlings["drizzlet"].global_position = player.global_position + Vector3(0.9, 0, 0.7)
		ChorlingProfiles.normalize(flags)
	ensure_gear()
	update_world()
	var next_step := "The wheel has stopped. Look around the village; Elder Wren will call for you."
	wren_call_left = WREN_CALL_AFTER
	hud.banner("Chimecross", next_step)
	if is_instance_valid(world.arrival):
		world.arrival.begin_play(true, arrival_enabled())

## Every frog wears a weapon and armour. Older saves get their calling's set, or the type they had chosen.
func ensure_gear() -> void:
	var kit: Dictionary = Skills.KITS[player.class_id]
	var b: Dictionary = player.build()
	for slot in ["weapon", "armour"]:
		if not flags.gear.has(slot):
			flags.gear[slot] = "%s_%s0" % [slot.left(1), b.get(slot, kit[slot])]
		b.erase(slot)
	# Unknown gear ids (corrupt save, or an item this client predates) are
	# dereferenced unguarded by stat/bonus reads; drop them so the slot
	# falls back to the calling's starting piece instead of erroring on
	# every refresh and re-saving the corruption. Existence is not enough:
	# a known non-gear item (potion in the weapon slot), a piece filed
	# under the wrong slot (armour as weapon), or an invented slot key
	# (invisible duplicates stacking bonuses) all pass a has() check and
	# still error or exploit, so require slot, kind and slot match.
	for slot in flags.gear.keys():
		var worn: Variant = flags.gear[slot]
		if not slot in Items.SLOTS or not worn is String \
				or not Items.ITEMS.has(worn) \
				or Items.ITEMS[worn].get("kind", "") != "gear" \
				or Items.ITEMS[worn].get("slot", "") != slot:
			flags.gear.erase(slot)
	for slot in ["weapon", "armour"]:
		if not flags.gear.has(slot):
			flags.gear[slot] = "%s_%s0" % [slot.left(1), kit[slot]]
	for key in ["outfit", "hat"]:
		var allowed: Dictionary = Look.OUTFITS if key == "outfit" else Look.HATS.merged(Look.SET_HATS)
		if flags.look.has(key) and not allowed.has(flags.look[key]):
			flags.look.erase(key)
	flags.look.erase("weapon")
	player.refresh_stats()
	hud.rebuild_hotbar()

## Every build change goes through here so stats, hotbar and save stay in step.
func change_build(change: Callable, attributes_only:=false) -> bool:
	if in_combat():
		return _deny("Cannot change your build in combat")
	var before: Array = player.build().loadout.duplicate()
	if not change.call():
		sfx.play("deny")
		return false
	player.refresh_stats()
	for i in Skills.SLOT_COUNT:
		if player.build().loadout[i] != before[i]:
			# a freshly slotted ability starts on cooldown, so swapping cannot dodge cooldowns
			player.cooldowns[i] = player.ability(i).get("cd", 0.0) if started else 0.0
	if not attributes_only:
		hud.rebuild_hotbar()
	sfx.play("ui")
	save_game()
	return true

func respec() -> bool:
	return change_build(func():
		var keep: Array = player.build().loadout
		var fresh := Skills.blank()
		var old: Dictionary = player.builds.get(player.class_id, {})
		for key in ["attrs", "path", "path2", "granted", Skills.AcademyArts.Dissertation.KEY,"academy_mastery_records","academy_mastery_certified"]:
			if old.has(key):
				fresh[key] = old[key]
		# forgotten skills leave their slot to an unused one from the starting kit
		for i in Skills.SLOT_COUNT:
			if Skills.AcademyArts.includes(Skills.index(keep[i])) or (":" in keep[i] and not keep[i] in fresh.get("granted", [])):
				keep[i] = ""
		for i in 4:
			if keep[i] != "":
				continue
			for n in 4:
				if not str(n) in keep:
					keep[i] = str(n)
					break
			if keep[i] == "":
				for j in range(4, Skills.SLOT_COUNT):
					if keep[j] in ["0", "1", "2", "3"]:
						keep[i] = keep[j]
						keep[j] = ""
						break
		fresh.loadout = keep
		player.builds[player.class_id] = fresh
		return true)

# ---------- reclassing ----------

const RECLASS_FEE := 1000
const ROSTER_MAX := 4      # saved classes besides the one being played

## The class being played, as it will be kept.
func record() -> Dictionary:
	return {"class": player.class_id, "level": player.level, "xp": player.xp, "build": player.build().duplicate(true),
		"mastery": flags.mastery.duplicate(), "weapon": player.weapon_item(), "armour": player.armour_item()}

## Every advancement held by this save: id -> calling.
func earned_classes() -> Dictionary:
	var out := {}
	var kept: Array = flags.get("roster", []).map(func(r): return [r["class"], r.build])
	kept.append([player.class_id, player.build()])
	for entry in kept:
		for slot in ["path", "path2"]:
			var id: String = entry[1].get(slot, "")
			if id != "":
				out[id] = entry[0]
	return out

func _can_change_class() -> bool:
	if Interiors.at(player.global_position) in ["cloudgrove_proving","cloudgrove_grandmaster","cloudgrove_eternal_palace"]:
		return _deny("Leave the Astral Proving Grounds before changing calling.")
	if in_combat():
		return _deny("Not during combat")
	if dungeon.inside():
		return _deny("Leave the Belfry first")
	return true

## Why a reclass is refused, or "".
func reclass_block() -> String:
	if player.build().get("path", "") == "":
		return "Take an advancement first"
	if flags.roster.size() >= ROSTER_MAX:
		return "All %d saved class places are full" % ROSTER_MAX
	if flags.coins < RECLASS_FEE:
		return "Needs %d Chimes" % RECLASS_FEE
	return ""

## Pays the fee, keeps the present class, and starts the chosen calling afresh at level 1.
func reclass(cls: String) -> bool:
	if reclass_block() != "" or not Data.CLASSES.has(cls) or not _can_change_class():
		return false
	var kept := record()
	flags.coins -= RECLASS_FEE
	flags.roster.append(kept)
	var kit: Dictionary = Skills.KITS[cls]
	_become({"class": cls, "level": 1, "xp": 0, "build": {}, "mastery": {}, "weapon": "w_%s0" % kit.weapon, "armour": "a_%s0" % kit.armour}, true)
	hud.banner("A new beginning", "%s, level 1. Your old class is kept." % Data.CLASSES[cls].title)
	return true

## Returns to a saved class, keeping the present one in its place.
func switch_class(i: int) -> bool:
	if i < 0 or i >= flags.roster.size() or not _can_change_class():
		return false
	var next: Dictionary = flags.roster[i]
	flags.roster[i] = record()
	_become(next, false)
	hud.banner("Welcome back", "%s, level %d" % [Data.CLASSES[next["class"]].title, player.level])
	return true

func _become(r: Dictionary, fresh: bool) -> void:
	var party: Array = allies.filter(func(a): return a.recruited).map(func(a): return a.class_id)
	player.level = clampi(_bounded(r.level), 1, Skills.LEVEL_CAP)
	player.xp = _bounded(r.xp, XP_CAP)
	player.builds = {} if r.build.is_empty() else {r["class"]: r.build.duplicate(true)}
	flags.mastery = r.mastery.duplicate()
	for slot in ["weapon", "armour"]:
		var want: String = r[slot]
		if flags.gear.get(slot, "") == want:
			continue
		if fresh and Items.count(flags, want) < 1:
			Items.add(flags, want, 1)
		Items.equip(flags, want)      # a sold piece just leaves the present one on
	flags.look.erase("hat")
	flags.look.erase("outfit")
	choose_class(r["class"])
	ensure_gear()
	player.hp = player.max_hp
	player.mana = player.max_mana
	for a in allies:
		a.recruited = a.class_id in party
		if a.recruited:
			a.global_position = player.global_position + Vector3(-1.5, 0, 0.5)
	_trim_party()
	_reslot()
	hud.portrait.texture = Hero.portrait(player.look_id())
	save_game()

func arrival_enabled() -> bool:
	var args := OS.get_cmdline_user_args()
	# The web page always passes its pack settings; they are launch config, not a QA preview.
	return is_instance_valid(world.arrival) and ("--chimecross-arrival" in args or Array(args).all(func(arg:String): return arg in ["--lite", "--low-spec"] or arg.begins_with("--optional-packs=") or arg.begins_with("--later-pack=") or arg.begins_with("--world-url=") or arg.begins_with("--world-name=")))

## Typing in the shared chat dock: movement keys belong to the text
## entry, not the frog. Kept out of input_locked so mouse click-player
## and prompts still work while the entry keeps focus after sending.
func chat_typing() -> bool:
	return is_instance_valid(shared_presence) and shared_presence.chat_typing()

func input_locked(allow_companion_menu:=false) -> bool:
	if persistent_realm and not (is_instance_valid(shared_presence) and shared_presence.realm_can_play()): return true
	if world.region_stream.capital_transition:return true
	var menu_blocks:bool=hud.windows.visible and not (allow_companion_menu and hud.windows.mode in ["companions","tamer"])
	return not started or get_tree().paused or hud.blocking() or menu_blocks or hud.bigmap.visible or hud.help_panel.visible or hud.replace_save_panel.visible or (is_instance_valid(shared_presence) and (shared_presence.home_active() or shared_presence.housing_pending or shared_presence.settlement_open() or shared_presence.social_panel_open())) or (is_instance_valid(world.arrival) and world.arrival.locked())

func frogs() -> Array:
	return [player] + allies.filter(func(a): return a.recruited)

func party_count() -> int:
	return frogs().size() - 1

func enemies_near(at: Vector3) -> Array:
	# Separation reads live enemy positions in list order. Avoid a
	# per-entry lambda and a second transform lookup, not a spatial
	# cache: earlier enemies in this physics tick may have just moved.
	var nearby: Array = []
	for enemy in enemies:
		var pos: Vector3 = enemy.global_position
		if absf(pos.x - at.x) < 3.0 and absf(pos.z - at.z) < 3.0:
			nearby.append(enemy)
	return nearby

func most_wounded() -> Node:
	var best: Node = null
	for f in frogs():
		if f.alive and (best == null or f.hp / f.max_hp < best.hp / best.max_hp):
			best = f
	return best

func say(text: String) -> void:
	hud.add_line(text)

func shake(amount: float) -> void:
	if options.shake and not options.get("reduced_motion",false):
		trauma = minf(0.5, maxf(trauma, amount))

func on_player_hurt() -> void:
	sfx.play("hurt")
	shake(0.15)
	hud.hurt_flash()

func on_level_up(checkpoint:=true) -> void:
	for a in allies:
		a.match_level(true)
	sfx.play("level")
	combat.ring(player.global_position, 3.0, Color("ffd84a"), 0.7)
	combat.burst(player.global_position + Vector3(0, 1, 0), Color("ffd84a"), 50, 4.0)
	var unlocked := ""
	for i in Skills.EXTRA_LEVELS.size():
		if player.level == Skills.EXTRA_LEVELS[i]:
			unlocked = "  -  new ability: %s" % Skills.EXTRAS[player.class_id][i].name
	if player.level == Skills.MOD_LEVEL:
		unlocked = "  -  ability modifiers unlocked"
	var mastery_index:int=Skills.OuterArts.LEVELS.find(player.level)
	if mastery_index>=0:
		unlocked=" — Outer Mastery: "+Skills.OuterArts.skill(player.class_id,Skills.OuterArts.FIRST+mastery_index).name
	elif player.level in [60,80]:unlocked=" — new mastery talents available"
	elif player.level in Skills.FrontierArts.LEVELS:
		unlocked=" — Frontier cross-training and calling traits unlocked"
	var spend := "open the menu" if hud.touch != null and hud.touch.active else ("press View" if is_instance_valid(gamepad) and gamepad.pad_active else "press K")
	hud.banner("Level %d" % player.level, "Skill point gained, %s%s" % [spend, unlocked])
	if checkpoint:save_game()
	if player.level in [Skills.Paths.LEVEL, Skills.Paths.LEVEL2]:
		hud.banner("A new path opens", "Open Skills, then Paths, to choose an advanced class")
		say("An advancement is open to you. The choice is for good, so look before you take it.")

func float_text(at: Vector3, text: String, c: Color, size := 1.0) -> void:
	if not options.numbers:
		return
	var l := Label3D.new()
	l.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	l.text = text
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 10
	l.font_size = int(50 * size)
	l.outline_size = 14
	var storybook: bool = hud != null and hud.ui_skin == "storybook"
	var emphasis := text == "CRIT" or text.ends_with("SHATTER!")
	if storybook:
		l.font = hud.bellstrike
		l.font_size = roundi(54.0 * size)
		l.outline_size = roundi(12.0 * size)
		l.outline_modulate = Color("321317") if emphasis else Color("201726")
		if emphasis:
			l.scale = Vector3.ONE * 1.16
	l.pixel_size = 0.006
	world.add_child(l)
	l.global_position = at + Vector3(randf_range(-0.45, 0.45), 0.2, 0)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 1.1, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(l.queue_free)
	if storybook and emphasis:
		l.create_tween().tween_property(l, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func nearest_foe(reach: float) -> Node3D:
	var best: Node3D = null
	var d := reach
	for e in enemies:
		var dist: float = e.global_position.distance_to(player.global_position)
		if e.alive and dist <= d:
			best = e
			d = dist
	return best

func cycle_target() -> void:
	var near := enemies.filter(func(e): return e.alive and e.global_position.distance_to(player.global_position) < 15.0)
	near.sort_custom(func(a, b): return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
	target = null if near.is_empty() else near[(near.find(target) + 1) % near.size()]
	sfx.play("ui")

## Allies only join fights the player or an enemy has already started.
func ally_target() -> Node3D:
	if target != null and target.alive and target.target != null:
		return target
	for e in enemies:
		if e.alive and e.target != null:
			return e
	return null

func _deny(text: String) -> bool:
	hud.toast(text)
	sfx.play("deny")
	return false

func cast_slot(i: int) -> bool:
	if persistent_realm:
		if input_locked() or i < 0 or i > 5: return false
		shared_presence.shared_skill_cast(i)
		return true
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return i==0 and shared_presence.qa_attack_nearest()
	if input_locked() or not player.can_act() or i < 0 or i >= Skills.SLOT_COUNT:
		return false
	var c: Dictionary = Data.CLASSES[player.class_id]
	if Skills.AcademyArts.includes(Skills.index(str(player.build().loadout[i]))) and is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active()):
		return _deny("Academy arts are currently solo-only.")
	var a: Dictionary = player.ability(i)
	if a.is_empty():
		return false
	if player.cooldowns[i] > 0.0:
		return _deny("%s ready in %.1fs" % [a.name, player.cooldowns[i]])
	if player.mana < a.cost:
		return _deny("Not enough %s" % c.resource.to_lower())
	if a.has("range"):
		var reach: float = a.range * Weather.range_mult(player.local_weather(), a)
		var bad: bool = target == null or not target.alive or player.global_position.distance_to(target.global_position) > reach + target.sprite_scale * 0.5
		if bad:
			var found := nearest_foe(reach + 0.5)
			if found == null:
				return _deny("No target in range")
			target = found
		player.face(target.global_position - player.global_position)
	player.mana -= a.cost
	player.cooldowns[i] = a.cd
	combat.cast(player, a, target)
	# The shared trial receives only the slot; server alone calculates damage.
	if i < 4 and a.has("dmg") and str(player.build().loadout[i]) == str(i) and shared_presence != null and is_instance_valid(shared_presence):
		shared_presence.shared_skill_cast(i)
	return true

func _on_enemy_died(e: Node) -> void:
	if e.has_meta("bridge_wave"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		return
	if e.has_meta("forgotten_trial"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if preload("res://scripts/cloudgrove_forgotten.gd").defeat(self,e):
			hud.toast("Automaton recorded. Return to the anchor engine.")
		else:
			hud.toast("Encounter not saved; retry at the anchor engine.")
		return
	if e.has_meta("eternal_trial"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if preload("res://scripts/eternal_trial.gd").defeat(self,e):
			hud.toast("Eternal guardian recorded. Return to the reliquary.")
		else:
			hud.toast("Encounter not saved; retry at the reliquary.")
		return
	if e.has_meta("grand_trial"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if preload("res://scripts/grandmaster_trial.gd").defeat(self,e):
			hud.toast("Construct recorded. Return to the reliquary.")
		else:
			hud.toast("Encounter not saved; retry at the reliquary.")
		return
	if e.has_meta("astral_trial"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if preload("res://scripts/astral_proving.gd").defeat(self,e):
			hud.toast("Astral guardian recorded")
		else:
			hud.toast("Encounter not saved; return to retry")
		return
	if e.has_meta("bark_room"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if preload("res://scripts/bark_caverns.gd").defeat(self,e):
			hud.toast("Root encounter recorded")
		else:
			hud.toast("Encounter not saved; return to retry")
		return

	if e.has_meta("regional_exclusive"):
		e.dying = .5
		e.plate.text = ""
		if target == e:
			target = null
		if e.has_meta("plains_watch"):
			plains_watch_reward(e)
		elif _flourpuff_preview_allowed() and e.reward_allowed():
			var old_bag: Dictionary = flags.bag.duplicate(true)
			Items.add(flags, e.profile.material, 1)
			if save_game():
				e.set_meta("regional_rewarded", true)
				hud.toast("%s recovered" % e.profile.material_name)
			else:
				flags.bag = old_bag
				hud.toast("Preview loot could not be saved")
		sfx.play("die")
		combat.burst(e.global_position + Vector3(0, .6, 0), Data.COLORS[e.element], 30, 2.8)
		return
	if e.has_meta("deep_foe"):
		e.dying=.5
		e.plate.text=""
		e.respawn=1e9
		if target==e:target=null
		if e.get_meta("deep_foe")=="dripglass_choir":
			if dripglass_enabled() and e.global_position.distance_to(e.home)<.8 and is_instance_valid(player) and player.alive and player.global_position.distance_to(e.home)<=5.1 and preload("res://scripts/underroot/routes.gd").at(player.global_position)==DRIPGLASS_REGION and deep_progress.record_defeat("dripglass_choir"):
				hud.toast("Choir Glass recovered")
			return
		if underroot_route_allowed() and deep_progress.record_defeat(str(e.get_meta("deep_foe"))):
			hud.toast("Survey encounter recorded" if preload("res://scripts/underroot/deep_catalog.gd").FOES[str(e.get_meta("deep_foe"))].drop=="" else "Temporary survey material recovered")
		return
	e.dying = 0.5
	e.plate.text = ""
	e.respawn = 1e9 if e.has_meta("belfry") else 25.0
	sfx.play("die")
	combat.burst(e.global_position + Vector3(0, 0.6, 0), Data.COLORS[e.element], 40, 3.5)
	say("%s defeated  +%d XP" % [e.title, e.xp])
	if target == e:
		target = null
	if e.has_meta("belfry"):      # echoes restore no bells
		pass
	elif e == boss:
		shake(0.5)
		flags.warden = true
		hud.banner("The Parched Warden rings true again", "Rain returns to Chimecross")
		sfx.play("rain_bell")
		update_world()
		if not StoryPages.seen(flags, "ch1_rain") and StoryPages.mark(self, "ch1_rain"):
			hud.open_story.call_deferred("ch1_rain")
	elif e.is_guardian():
		shake(0.5)
		if not e.kind in flags.bells_restored:
			flags.bells_restored.append(e.kind)
		hud.banner("%s restored" % Data.GUARDIANS[e.kind].bell, "%d of %d bells ring again" % [flags.bells_restored.size(), Data.GUARDIANS.size()])
	elif e.kind != FLOURPUFF_KIND:
		# Calms before first talking to Wren count too: fighting across
		# the stream first must not leave the 0/4 goal untouched.
		flags.kills = mini(flags.kills + 1, 4)
	Renaissance.record(flags, e.kind)
	town.on_kill(e)
	var held: String = player.weapon()
	if Mastery.gain(flags, held, e.xp):
		player.refresh_stats()
		hud.banner("%s proficiency %d" % [Skills.WEAPONS[held].name, Mastery.rank(flags, held)], "+%d%% damage with it" % roundi(Mastery.bonus(flags, held, "power") * 100.0))
	player.gain_xp(e.xp)
	# A story defeat and its rewards must be written in the same checkpoint,
	# including when the XP does not trigger the level-up autosave.
	if not e.has_meta("belfry") and (e==boss or e.is_guardian()):
		save_game()
	if e.has_meta("fen_spawn") and Fen.holds(e.home):
		var old:Dictionary=Fen.state(flags).duplicate(true)
		if Fen.record(flags,str(e.get_meta("fen_spawn"))):
			if not save_game():
				flags.willowmere_journey=old
			else:
				hud.toast(Fen.objective(flags))

func _on_player_died(_p: Node) -> void:
	death_timer = 3.0
	target = null  # frame/ring drop now, not only at respawn (Wave 45)
	sfx.play("die")
	var at_bridge: bool = preload("res://scripts/plains_bridge_defence.gd").wake_point(self).is_finite()
	var at_field: bool = preload("res://scripts/chapter_legwork.gd").wake_point(self).is_finite()
	hud.banner("Knocked out", "You will wake where you stood your ground — nothing lost" if at_field else "You will wake at the bridgehead — nothing lost" if at_bridge else "You will wake in Chimecross — nothing lost")

func _item_pos(id: String) -> Vector3:
	for it in ITEMS:
		if it.id == id:
			return it.pos
	return Vector3.ZERO

## [title, objective, world position of the objective]. Derived from the flags, so any order works.
func quest_info() -> Array:
	# Keep all existing Underroot / exterior / dungeon objectives ahead of
	# the city handoff. The helper is only called below after those checks.
	if started and is_instance_valid(player) and exterior_services_allowed() and preload("res://scripts/underroot/campaign_completion.gd").complete(flags):
		var services=load("res://scripts/underroot/exterior_services.gd")
		var duty:Array=services.objective(flags,services.region(player.global_position))
		if not duty.is_empty():return duty
	if started and is_instance_valid(player) and plains_allowed():
		var plains=load("res://scripts/underroot/great_plains_story.gd")
		var wind=load("res://scripts/underroot/windgrass_story.gd")
		var exterior=load("res://scripts/underroot/exterior_story.gd")
		var id:String=exterior.at(player.global_position)
		if id!="" and exterior_allowed(id):return exterior.goal(flags,id)
		if wind.holds(player.global_position) and windgrass_allowed():
			if preload("res://scripts/plains_bridge_defence.gd").required_now(flags):
				var legwork=preload("res://scripts/chapter_legwork.gd")
				var owed:String=legwork.plains_owed(flags)
				if owed in ["posts","relay"]:return ["The Long Bridge",legwork.next_line(flags,owed),legwork.target(flags,owed)]
				return ["The Long Bridge","The far beacon is dark. Return to the Outer Watch and cross.",wind.ARRIVAL]
			var waystation_objective:Array=preload("res://scripts/plains_waystation_lantern.gd").objective(flags)
			if not waystation_objective.is_empty():return waystation_objective
			if exterior_allowed(exterior.ids()[0]):return ["Beyond the Plains","Follow the road into Briarwood Commons",wind.CENTER+Vector3(45,0,0)]
			return ["Chapter V — The Great Plains",wind.objective(flags),wind.goal(flags)]
		if plains.holds(player.global_position):
			if preload("res://scripts/plains_bridge_defence.gd").required_now(flags):
				var legwork=preload("res://scripts/chapter_legwork.gd")
				var owed:String=legwork.plains_owed(flags)
				if owed in ["posts","relay"]:return ["The Long Bridge",legwork.next_line(flags,owed),wind.FRONTIER_EXIT]
				if owed!="":return ["The Long Bridge",legwork.next_line(flags,owed),legwork.target(flags,owed)]
				return preload("res://scripts/plains_bridge_defence.gd").objective(flags)
			var court_objective:Array=preload("res://scripts/plains_court_proof.gd").objective(flags)
			if not court_objective.is_empty():return court_objective
			var rowan_objective:Array=preload("res://scripts/plains_rowan_companion.gd").objective(flags)
			if not rowan_objective.is_empty():return rowan_objective
			var bridge_objective:Array=preload("res://scripts/plains_bridge_defence.gd").objective(flags)
			if not bridge_objective.is_empty():return bridge_objective
			var wren_objective:Array=preload("res://scripts/chimecross_wren_letter.gd").objective(flags)
			if not wren_objective.is_empty():return wren_objective
			if windgrass_allowed():return ["Chapter V — The Great Plains","Follow the road into Windgrass Reach",wind.FRONTIER_EXIT]
			return ["Chapter V — The Great Plains",plains.objective(flags),plains.goal(flags)]
		var region:=preload("res://scripts/underroot/routes.gd").at(player.global_position)
		if region!="":return vault_goal(region)
	if started and is_instance_valid(player) and navigator_enabled() and navigator.mode!="archive" and navigator_zone()!="":
		return navigator_goal()
	var routes=preload("res://scripts/underroot/routes.gd")
	if is_instance_valid(player) and routes.at(player.global_position)!="" and underroot_route_allowed():
		var catalog=preload("res://scripts/underroot/deep_catalog.gd")
		var current:=routes.at(player.global_position)
		if unaa_awake():
			var memory_goal:=unaa_goal()
			if not memory_goal.is_empty():return underroot_goal(current,memory_goal[0],memory_goal[1],memory_goal[2])
			if vault_ready():return vault_goal(current)
		for q in catalog.QUESTS:
			if not deep_progress.done.has(q.id):
				return underroot_goal(current,q.region,catalog.SITES[q.region][q.site].at,q.name)
		var goal:=unaa_goal()
		if not goal.is_empty():return underroot_goal(current,goal[0],goal[1],goal[2])
		return ["UNAA-XII","Archive preserved. Further records await.",player.global_position]
	if dungeon != null and dungeon.inside():
		return dungeon.objective()
	if Fen.holds(player.global_position):
		if Fen.shared_active(self):
			return ["Shared Fen expedition","Use Field Notes to fight or attune the twin sluices. Solo progress is separate.",Fen.SHARED_DOCK]
		return ["The Listening Waters",Fen.objective(flags),Fen.goal(flags)]
	var f := flags
	if f.done:
		if f.bells_restored.size() < Data.GUARDIANS.size():
			for id in Data.GUARDIANS:
				if not id in f.bells_restored:
					return ["The Other Bells", "Restore bells  %d/%d\nNext: %s" % [f.bells_restored.size(), Data.GUARDIANS.size(), zone_at(Data.GUARDIANS[id].at)], Data.GUARDIANS[id].at]
		if not f.chorus:
			var legwork=preload("res://scripts/chapter_legwork.gd")
			var owed:String=legwork.current(self)
			if owed in legwork.CHAPTER_ONE:return ["The Chorus",legwork.next_line(f,owed),legwork.target(f,owed)]
			return ["The Chorus", "Return to Elder Wren", villager.position]
		if M24.unlocked(f):
			match M24.stage(f):
				"watch":
					if f.quests.has(M24.FIRST) and not town.can_finish(M24.FIRST):
						return ["The Last Lantern Watch", "Quiet Discords %d/3. Seek the road Discords near the eastern orchard." % town.progress(M24.FIRST), Vector3(34,0,7)]
					return ["The Last Lantern Watch", "Speak to Mina, the Chimecross Lantern Keeper.", Items.NPCS["lantern-keeper"].at]
				"lantern":
					if f.quests.has(M24.LAST) and not town.can_finish(M24.LAST):
						return ["A Crossing That Holds", "Gather Rootbark %d/4 from Root Wardens; elder variants guarantee two." % Items.count(f,"bark"), Vector3(34,0,15)]
					return ["A Crossing That Holds", "Bring four Rootbark to Mina and brace the lantern crossing.", Items.NPCS["lantern-keeper"].at]
				"complete":
					var chain_objective:Array=preload("res://scripts/story_chain.gd").objective(self)
					if not chain_objective.is_empty():return chain_objective
					if Willowmere.holds(player.global_position):
						var arrival_objective:Array=preload("res://scripts/willowmere_arrival.gd").objective(f)
						if not arrival_objective.is_empty():return arrival_objective
						var chorus_objective:Array=preload("res://scripts/willowmere_chorus.gd").objective(f)
						if not chorus_objective.is_empty():return chorus_objective
					if Cloudgrove.holds(player.global_position) and Cloudgrove.walkable(player.global_position.x,player.global_position.z):
						var skyway_objective:Array=preload("res://scripts/cloudgrove_skyway.gd").objective(f)
						if not skyway_objective.is_empty():return skyway_objective
						var seal_objective:Array=preload("res://scripts/cloudgrove_seal_wayfinder.gd").objective(f)
						if not seal_objective.is_empty():return seal_objective
						var rat_post_objective:Array=preload("res://scripts/lebellia_rat_post.gd").objective(f)
						if not rat_post_objective.is_empty():return rat_post_objective
						var rook_objective:Array=preload("res://scripts/lebellia_rook.gd").objective(f)
						if not rook_objective.is_empty():return rook_objective
					var northwatch_objective:Array=preload("res://scripts/lebellia_northwatch.gd").objective(f)
					if not northwatch_objective.is_empty():return northwatch_objective
					var lift_objective:Array=preload("res://scripts/lebellia_underroot_lift.gd").objective(f)
					if not lift_objective.is_empty():return lift_objective
					var marl_objective:Array=preload("res://scripts/rootside_marl_records.gd").objective(f)
					if not marl_objective.is_empty():
						marl_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,marl_objective)
						if not marl_objective.is_empty():return marl_objective
					var hushbell_objective:Array=preload("res://scripts/underroot_hushbell.gd").objective(f)
					if not hushbell_objective.is_empty():
						hushbell_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,hushbell_objective)
						if not hushbell_objective.is_empty():return hushbell_objective
					var schools_objective:Array=preload("res://scripts/underroot_two_schools.gd").objective(f)
					if not schools_objective.is_empty():
						schools_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,schools_objective)
						if not schools_objective.is_empty():return schools_objective
					var chalk_objective:Array=preload("res://scripts/underroot_chalk_hand.gd").objective(f)
					if not chalk_objective.is_empty():
						chalk_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,chalk_objective)
						if not chalk_objective.is_empty():return chalk_objective
					var survey_objective:Array=preload("res://scripts/underroot_survey_note.gd").objective(f)
					if not survey_objective.is_empty():
						survey_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,survey_objective)
						if not survey_objective.is_empty():return survey_objective
					var vault_objective:Array=preload("res://scripts/underroot_lantern_vault.gd").objective(f)
					if not vault_objective.is_empty():
						vault_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,vault_objective)
						if not vault_objective.is_empty():return vault_objective
					var hob_objective:Array=preload("res://scripts/underroot_hob_wickerby.gd").objective(f)
					if not hob_objective.is_empty():
						hob_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,hob_objective)
						if not hob_objective.is_empty():return hob_objective
					var unaa_wakes_objective:Array=preload("res://scripts/underroot_unaa_wakes.gd").objective(f)
					if not unaa_wakes_objective.is_empty():
						unaa_wakes_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,unaa_wakes_objective)
						if not unaa_wakes_objective.is_empty():return unaa_wakes_objective
					var lift_up_objective:Array=preload("res://scripts/underroot_lift_up.gd").objective(f)
					if not lift_up_objective.is_empty():
						lift_up_objective=preload("res://scripts/underroot/story_scenes.gd").routed(self,lift_up_objective)
						if not lift_up_objective.is_empty():return lift_up_objective
					if underroot_charter_preview():
						var next:Array=preload("res://scripts/underroot/campaign_guidance.gd").goal(f,player.global_position)
						if not next.is_empty():return next
					var pebble_objective:Array=preload("res://scripts/pebble_return.gd").objective(f)
					if not pebble_objective.is_empty() and preload("res://scripts/pebble_return.gd").stage(f)!="returned":return pebble_objective
					return ["Chimecross Holds", "The crossing is safer. Other roads, witnesses and unanswered questions remain.", Items.NPCS["lantern-keeper"].at]
		return ["Chimecross Rings Again", "Explore freely", villager.position]
	if f.warden:
		return ["Homecoming", "Return to Elder Wren", villager.position]
	if not f.talked:
		return ["The Stopped Wheel", "Talk to Elder Wren", villager.position]
	var parcel_objective:Array=preload("res://scripts/prologue_parcel.gd").objective(f)
	if not parcel_objective.is_empty():return parcel_objective
	var ferry_objective:Array=preload("res://scripts/prologue_ferry_bell.gd").objective(f)
	if not ferry_objective.is_empty():return ferry_objective
	var cup_objective:Array=preload("res://scripts/prologue_second_cup.gd").objective(f)
	if not cup_objective.is_empty():return cup_objective
	var dawn_objective:Array=preload("res://scripts/prologue_dawn_tending.gd").objective(f)
	if not dawn_objective.is_empty():return dawn_objective
	if f.kills < 4:
		return ["Into the Boughs", "Calm restless creatures  %d/4" % f.kills, Vector3(15, 0, 0)]
	if not f.rain_bell:
		if can_craft_rain():
			return ["Bellsmithing", "Craft the Rain Bell at the treehouse", WORKBENCH]
		var goal := _item_pos("silver1")
		for id in ["silver2", "silver1", "wood3", "wood2", "wood1"]:
			var wanted: bool = f.wood < 3 if id.begins_with("wood") else f.silver < 2
			if wanted and not id in f.taken:
				goal = _item_pos(id)
		var objective:="Wood %d/3 (orchard)\nCloudsilver %d/2 (Fogwood, Rimeshelf)" % [f.wood, f.silver]
		if f.wood>=3:objective+="\nCold roads: bring tonics."
		return ["Bellsmithing", objective, goal]
	if f.sluices.size() < 2:
		var where := "Weeping Roots" if not "south" in f.sluices else "Storm Crown"
		return ["Water Routes", "Open the sluices  %d/2\nNext: %s" % [f.sluices.size(), where], _item_pos("south" if not "south" in f.sluices else "north")]
	if is_instance_valid(player):
		return preload("res://scripts/tower_route.gd").objective(player.global_position, BOSS_AT)
	return ["The Bell Tower", "Silence the drought", BOSS_AT]

func _wren_priority() -> bool:
	var distance: float = villager.global_position.distance_to(player.global_position)
	if distance >= 2.2:return false
	# Quest dialogue is otherwise intercepted by walking residents and recruits.
	var due: bool = not flags.talked or (flags.warden and not flags.done) or (flags.done and not flags.chorus and flags.bells_restored.size() >= Data.GUARDIANS.size())
	if not due:return false
	var npc: String = town.nearby()
	if npc != "" and player.global_position.distance_to(town.npc_position(npc)) < distance:return false
	for ally in allies:
		if not ally.recruited and party_count() < Data.PARTY_SIZE and player.global_position.distance_to(ally.global_position) < minf(1.8, distance):return false
	return true

func nearby_prompt() -> String:
	if persistent_realm: return ""
	if input_locked():
		return ""
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:
		if not shared_presence.qa_ready:return ""
		var vault_action:Dictionary=shared_presence.qa_vault_action()
		if not vault_action.is_empty():return "[E]  "+str(vault_action.label)
		var companion_action:Dictionary=shared_presence.qa_companion_action()
		if not companion_action.is_empty():return "[E]  "+str(companion_action.label)
		if shared_presence.qa_exchange_enabled and underroot_provisions_allowed():return "[E]  Tiller Moss - supplies"
		var service:=shared_refuge_service()
		if service=="hearth":return "[E]  Hearth (shared rest unavailable)"
		if service=="survey_archive":return "[E]  Read shared survey record"
		if service!="" and service!="provisions":return "[E]  Speak to "+str(preload("res://scripts/underroot/refuge_life.gd").PEOPLE[service].name)
		var site:String=shared_presence.qa_economy_site()
		if site!="":return "[E]  "+preload("res://scripts/underroot/deep_catalog.gd").SITES[shared_presence.qa_region][site].name
		var target_id:String=preload("res://scripts/underroot/routes.gd").next_at(player.global_position)
		return "[E]  Travel to "+str(preload("res://scripts/underroot/routes.gd").NAMES.get(target_id,"")) if target_id in preload("res://scripts/underroot/routes.gd").IDS else ""
	if dungeon.inside() or dungeon.prompt() != "":
		return dungeon.prompt()
	var legwork_prompt:String=preload("res://scripts/chapter_legwork.gd").prompt(self)
	if legwork_prompt!="":return legwork_prompt
	var road:=plains_road_site()
	if not road.is_empty():return "[E]  Road service bench" if road.site==0 else "[E]  "+Roadwork.LABELS[road.site]
	var civic:=plains_civic_action()
	if not civic.is_empty():return "[E]  "+str(civic.name) if civic.kind!="person" else "[E]  Speak to "+str(civic.name)
	var service_prompt:=exterior_service_prompt()
	if service_prompt!="":return service_prompt
	var tale_prompt:String=preload("res://scripts/side_tales.gd").prompt(self)
	if tale_prompt!="":return tale_prompt
	var tree_prompt:String=preload("res://scripts/treehouse.gd").prompt(self)
	if tree_prompt!="":return tree_prompt
	if plains_allowed() and player.alive and not in_combat():
		var plains=load("res://scripts/underroot/great_plains_story.gd")
		var wind=load("res://scripts/underroot/windgrass_story.gd")
		var exterior=load("res://scripts/underroot/exterior_story.gd")
		var gate:=exterior_gate()
		if not gate.is_empty():return "[E]  Travel to "+str(gate.name)
		var id:String=exterior.at(player.global_position)
		if id!="" and exterior_allowed(id):
			var site:Dictionary=exterior.site_at(id,player.global_position)
			if not site.is_empty():return "[E]  "+("Survey " if site.kind=="survey" else "Speak to ")+str(site.title)
			return ""
		if windgrass_allowed():
			if player.global_position.distance_to(wind.FRONTIER_EXIT)<=1.8:return "[E]  Travel to Windgrass Reach"
			if wind.holds(player.global_position):
				# Match interact() priority: the optional shrine is actionable before
				# the regional contact fallback, including its settled reread.
				var shrine_action:String=preload("res://scripts/plains_waystation_lantern.gd").prompt(self)
				if shrine_action!="":return shrine_action
				if player.global_position.distance_to(wind.ARRIVAL)<=1.8:return "[E]  Return to Outer Watch"
				var contact:String=wind.at_site(player.global_position)
				if contact!="":return "[E]  Speak to "+preload("res://scripts/underroot/plains_chapter.gd").speaker(contact)
				var neighbour:String=open_sky_neighbour_id()
				if neighbour!="":return "[E]  Speak to "+str(preload("res://scripts/ch5_open_sky_neighbours.gd").RESIDENTS[neighbour].name)
				return ""
		if player.global_position.distance_to(plains.VAULT_EXIT)<=1.8:return "[E]  Beyond the World Tree"
		if plains.holds(player.global_position):
			if player.global_position.distance_to(plains.ARRIVAL)<=1.8:return "[E]  Return to Lantern Vault"
			var site:String=plains.at_site(player.global_position)
			if site!="":return "[E]  Speak to "+preload("res://scripts/underroot/plains_chapter.gd").speaker(site)
			var neighbour:String=open_sky_neighbour_id()
			if neighbour!="":return "[E]  Speak to "+str(preload("res://scripts/ch5_open_sky_neighbours.gd").RESIDENTS[neighbour].name)
			# No plains site here: fall through so Chapter V story
			# beats and companion recruiting (Rowan) can prompt.
	var lead:=navigator_lead()
	if lead!="":return "[E]  Preserve "+ROADS.RECORDS[lead].title
	var scene_prompt:String=preload("res://scripts/underroot/story_scenes.gd").prompt(self)
	if scene_prompt!="":return scene_prompt
	if underroot_route_allowed():
		var r=preload("res://scripts/underroot/routes.gd")
		var field=preload("res://scripts/underroot/field_notes.gd")
		if r.at(player.global_position)=="underroot_refuge" and player.alive and not in_combat() and not preload("res://scripts/underroot/story_scenes.gd").ally_near(self):
			var local:Vector3=player.global_position-r.CENTERS.underroot_refuge
			var gate_id:String=r.next_at(player.global_position)
			if gate_id!="":return "[E]  Travel to "+str(r.NAMES.get(gate_id,"Lebellia"))
			var refuge=preload("res://scripts/underroot/refuge.gd")
			if refuge.at_service("rest",local):return "[E]  Rest at the hearth"
			if refuge.at_service("archive",local):return "[E]  Read the survey archive"
			var life=preload("res://scripts/underroot/refuge_life.gd")
			var resident:String=life.nearby(local,refuge_shift,refuge_shift_timer)
			if resident=="provisions":return "[E]  Tiller Moss - supplies"
			if resident!="":return "[E]  Speak to "+str(life.PEOPLE[resident].name)
			return preload("res://scripts/regional_festivals.gd").prompt(self)
		# Mirror the solo Underroot interaction order: story scenes above,
		# allies first, then nearby gates and the authored survey sites.
		var deep_region:=r.at(player.global_position)
		if deep_region!="" and deep_region!="underroot_refuge" and underroot_region_allowed(deep_region) and player.alive and not in_combat() and not preload("res://scripts/underroot/story_scenes.gd").ally_near(self):
			var deep_local:Vector3=player.global_position-r.CENTERS[deep_region]
			var deep_gate:=r.next_at(player.global_position)
			if deep_gate!="":
				if deep_gate=="lebellia_trade":
					return "[E]  Old trade stair" if deep_progress.done.has("report") else "Old trade stair - complete the Accord survey"
				if deep_gate in r.IDS and not underroot_region_allowed(deep_gate):
					return "Survey destination locked: "+str(r.NAMES[deep_gate])
				return "[E]  Travel to "+str(r.NAMES.get(deep_gate,"Lebellia"))
			if deep_region=="underroot_hushbell":
				var hollow=preload("res://scripts/underroot/hushbell.gd")
				var keeper:=hollow.resident(deep_local)
				if keeper!="":return "[E]  Speak to "+str(hollow.KEEPERS[keeper].name)
			if deep_region==field.REGION:
				var record:=field.nearby(deep_local)
				if record!="":return "[E]  Examine "+field.RECORDS[record].name
			if deep_region in ["underroot_lumenwater","underroot_archive"]:
				var depth=preload("res://scripts/ch4_lumen_brass_depth.gd")
				var resident_id:=depth.nearby(deep_region,deep_local)
				if resident_id!="":return "[E]  Speak to "+str(depth.RESIDENTS[resident_id].name)
			if deep_region in ["underroot_accord","underroot_annex",ACT.REGION]:
				var depth=preload("res://scripts/ch4_annex_vault_accord_depth.gd")
				var resident_id:=depth.nearby(deep_region,deep_local)
				if resident_id!="":return "[E]  Speak to "+str(depth.RESIDENTS[resident_id].name)
			# The Vault uses its own authored sites, not the survey catalogue.
			# Match underroot_interact: residents, shelter, then the chamber.
			if deep_region==ACT.REGION:
				if ACT.rest_at(deep_local):return "[E]  Rest at the Vault shelter"
				var chamber:=vault_site()
				if chamber!="":
					var stage:=vault_stage()
					var legwork=preload("res://scripts/chapter_legwork.gd")
					if legwork.vault_wait(self)!="":
						return "[E]  Before the chamber: "+str(legwork.ACTIVITIES[legwork.current(self)].title)
					if stage==4:return "[E]  Speak to UNAA-XII"
					if vault_choice_allowed():return "[E]  Choose how to preserve the transcription"
					if stage>=0 and stage<4 and chamber==["listen","relay","custodian","custodian"][stage]:
						var required:=ACT.encounter(stage)
						if preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled() and required!="" and not deep_progress.defeated.has(required):
							return "Resolve "+preload("res://scripts/underroot/deep_catalog.gd").FOES[required].name+" first"
						return "[E]  "+ACT.objective(stage)
				return ""
			var catalog=preload("res://scripts/underroot/deep_catalog.gd")
			var site:=catalog.site_at(deep_region,deep_local)
			if site!="":
				if site=="machine" and unaa_awake():return "[E]  Open UNAA-XII archive"
				if site=="forge":return "[E]  Accord workbench"
				return "[E]  "+("Speak to " if str(catalog.SITES[deep_region][site].species)!="" else "Examine ")+str(catalog.SITES[deep_region][site].name)
	var festival_prompt:String=preload("res://scripts/regional_festivals.gd").prompt(self)
	if festival_prompt!="":return festival_prompt
	var garden_prompt:String=preload("res://scripts/hamlet_gardens.gd").prompt(self)
	if garden_prompt!="":return garden_prompt
	var parcel_prompt:String=preload("res://scripts/prologue_parcel.gd").prompt(self)
	if parcel_prompt!="":return parcel_prompt
	var pebble_prompt:String=preload("res://scripts/pebble_return.gd").prompt(self)
	if pebble_prompt!="":return pebble_prompt
	var ferry_prompt:String=preload("res://scripts/prologue_ferry_bell.gd").prompt(self)
	if ferry_prompt!="":return ferry_prompt
	var cup_prompt:String=preload("res://scripts/prologue_second_cup.gd").prompt(self)
	if cup_prompt!="":return cup_prompt
	var dawn_prompt:String=preload("res://scripts/prologue_dawn_tending.gd").prompt(self)
	if dawn_prompt!="":return dawn_prompt
	var fogwood_prompt:String=preload("res://scripts/fogwood_clues.gd").prompt(self)
	if fogwood_prompt!="":return fogwood_prompt
	var shrine_prompt:String=preload("res://scripts/guardian_shrines.gd").prompt(self)
	if shrine_prompt!="":return shrine_prompt
	var mailbox_prompt:String=preload("res://scripts/inn_mailbox.gd").prompt(self)
	if mailbox_prompt!="":return mailbox_prompt
	var picture_book_prompt:String=preload("res://scripts/picture_book.gd").prompt(self)
	if picture_book_prompt!="":return picture_book_prompt
	var tansy_prompt:String=preload("res://scripts/tansy_rain_return.gd").prompt(self)
	if tansy_prompt!="":return tansy_prompt
	var mina_prompt:String=preload("res://scripts/mina_resonance.gd").prompt(self)
	if mina_prompt!="":return mina_prompt
	var activity_prompt:String=preload("res://scripts/willowmere_main.gd").prompt(self)
	if activity_prompt!="":return activity_prompt
	var send_prompt:String=preload("res://scripts/story_chain.gd").prompt(self)
	if send_prompt!="":return send_prompt
	var arrival_prompt:String=preload("res://scripts/willowmere_arrival.gd").prompt(self)
	if arrival_prompt!="":return arrival_prompt
	var chorus_prompt:String=preload("res://scripts/willowmere_chorus.gd").prompt(self)
	if chorus_prompt!="":return chorus_prompt
	var skyway_prompt:String=preload("res://scripts/cloudgrove_skyway.gd").prompt(self)
	if skyway_prompt!="":return skyway_prompt
	var seal_prompt:String=preload("res://scripts/cloudgrove_seal_wayfinder.gd").prompt(self)
	if seal_prompt!="":return seal_prompt
	var witness_prompt:String=preload("res://scripts/witness_amber_glasswater.gd").prompt(self)
	if witness_prompt!="":return witness_prompt
	var witness2_prompt:String=preload("res://scripts/witness_ember_star_silent.gd").prompt(self)
	if witness2_prompt!="":return witness2_prompt
	var frog_prompt:String=preload("res://scripts/lantern_frog_travellers.gd").prompt(self)
	if frog_prompt!="":return frog_prompt
	var aftermath_prompt:String=preload("res://scripts/cloudgrove_aftermath.gd").prompt(self)
	if aftermath_prompt!="":return aftermath_prompt
	var orra_prompt:String=preload("res://scripts/orra_ask.gd").prompt(self)
	if orra_prompt!="":return orra_prompt
	var petition_prompt:String=preload("res://scripts/lebellia_petition.gd").prompt(self)
	if petition_prompt!="":return petition_prompt
	var hearing_prompt:String=preload("res://scripts/lebellia_hearing.gd").prompt(self)
	if hearing_prompt!="":return hearing_prompt
	var ledger_prompt:String=preload("res://scripts/lebellia_ledger.gd").prompt(self)
	if ledger_prompt!="":return ledger_prompt
	var rat_post_prompt:String=preload("res://scripts/lebellia_rat_post.gd").prompt(self)
	if rat_post_prompt!="":return rat_post_prompt
	var rook_prompt:String=preload("res://scripts/lebellia_rook.gd").prompt(self)
	if rook_prompt!="":return rook_prompt
	var northwatch_prompt:String=preload("res://scripts/lebellia_northwatch.gd").prompt(self)
	if northwatch_prompt!="":return northwatch_prompt
	var nine_days_prompt:String=preload("res://scripts/side_nine_days.gd").prompt(self)
	if nine_days_prompt!="":return nine_days_prompt
	var lift_prompt:String=preload("res://scripts/lebellia_underroot_lift.gd").prompt(self)
	if lift_prompt!="":return lift_prompt
	var marl_prompt:String=preload("res://scripts/rootside_marl_records.gd").prompt(self)
	if marl_prompt!="":return marl_prompt
	var hushbell_prompt:String=preload("res://scripts/underroot_hushbell.gd").prompt(self)
	if hushbell_prompt!="":return hushbell_prompt
	var schools_prompt:String=preload("res://scripts/underroot_two_schools.gd").prompt(self)
	if schools_prompt!="":return schools_prompt
	var chalk_prompt:String=preload("res://scripts/underroot_chalk_hand.gd").prompt(self)
	if chalk_prompt!="":return chalk_prompt
	var survey_prompt:String=preload("res://scripts/underroot_survey_note.gd").prompt(self)
	if survey_prompt!="":return survey_prompt
	var vault_prompt:String=preload("res://scripts/underroot_lantern_vault.gd").prompt(self)
	if vault_prompt!="":return vault_prompt
	var hob_prompt:String=preload("res://scripts/underroot_hob_wickerby.gd").prompt(self)
	if hob_prompt!="":return hob_prompt
	var waystation_prompt:String=preload("res://scripts/plains_waystation_lantern.gd").prompt(self)
	if waystation_prompt!="":return waystation_prompt
	var unaa_wakes_prompt:String=preload("res://scripts/underroot_unaa_wakes.gd").prompt(self)
	if unaa_wakes_prompt!="":return unaa_wakes_prompt
	var court_prompt:String=preload("res://scripts/plains_court_proof.gd").prompt(self)
	if court_prompt!="":return court_prompt
	var rowan_prompt:String=preload("res://scripts/plains_rowan_companion.gd").prompt(self)
	if rowan_prompt!="":return rowan_prompt
	var bridge_prompt:String=preload("res://scripts/plains_bridge_defence.gd").prompt(self)
	if bridge_prompt!="":return bridge_prompt
	var wren_prompt:String=preload("res://scripts/chimecross_wren_letter.gd").prompt(self)
	if wren_prompt!="":return wren_prompt
	var lift_up_prompt:String=preload("res://scripts/underroot_lift_up.gd").prompt(self)
	if lift_up_prompt!="":return lift_up_prompt
	var caravan_prompt:String=preload("res://scripts/hinterland_merchants.gd").prompt(self)
	if caravan_prompt!="":return caravan_prompt
	var wayside_prompt:String=preload("res://scripts/wayside_voices.gd").prompt(self)
	if wayside_prompt!="":return wayside_prompt
	var ring_prompt:String=load("res://scripts/lebellia_ring.gd").prompt(self)
	if ring_prompt!="":return ring_prompt
	var outskirts_prompt:String=load("res://scripts/lebellia_outskirts.gd").prompt(self)
	if outskirts_prompt!="":return outskirts_prompt
	var city_prompt:=Lebellia.prompt(self)
	if city_prompt!="":return city_prompt
	var willow_prompt := Willowmere.prompt(self)
	if willow_prompt != "":
		return willow_prompt
	var gap_prompt := ChapterOne.prompt(self)
	if gap_prompt != "":
		return gap_prompt
	var it := nearby_item()
	if not it.is_empty():
		return "[E]  " + {"wood": "Gather Resonant Wood", "silver": "Gather Cloudsilver", "dew": "Pick a Dewberry",
			"sluice": "Clear the sluice", "winch": "Turn the winch", "cache": "Dig where Drizzlet points"}[it.type]
	if player.global_position.distance_to(WORKBENCH) < 2.2:
		if flags.rain_bell:
			return "The workbench smells of fresh shavings"
		return "[E]  Craft the Rain Bell" if can_craft_rain() else "Rain Bell needs 3 Resonant Wood, 2 Cloudsilver"
	if _wren_priority():return "[E]  Talk to Elder Wren"
	var wild := wild_chorling()
	if wild != "":
		if flags.dew <= 0:
			return "The %s sniffs for a Dewberry" % Data.CHORLINGS[wild].name
		# Name the starting companion's first offer; others stay generic.
		return "[E]  Offer a Dewberry to Drizzlet" if DrizzletPrologue.first_join(flags, wild) else "[E]  Offer a Dewberry"
	if WorldMoments.near_marsh_record(player.global_position, flags):
		return "[E]  Examine the Reedmark Tally"
	if WorldMoments.near_marsh_reply(player.global_position, flags):
		return "[E]  Read the folded marsh chart"
	if WorldMoments.near_crossing(player.global_position, flags):
		return "[E]  Inspect the Reedmarsh crossing"
	if WorldMoments.near_marsh_care(player.global_position, flags):
		return "[E]  View restored crossing" if WorldMoments.marsh_care_count(flags) >= 3 else "[E]  Help mark the safe passage (1 Bark, 1 Mist)"
	var echo: String = SkySecrets.nearby(player.global_position, flags)
	if echo != "":
		return "[E]  Examine " + SkySecrets.SITES[echo].name
	var fragment: Array = WorldMoments.near_clue(player.global_position, flags)
	if not fragment.is_empty():
		return "[E]  Examine " + WorldMoments.TRAILS[fragment[0]].steps[fragment[1]].name
	var remembered: String = WorldMoments.near_recollection(player.global_position, flags)
	if remembered != "":
		return "[E]  Revisit " + WorldMoments.TRAILS[remembered].title
	var field: String = WorldMoments.near_fieldwork(player.global_position, flags)
	if field != "":
		var care: Dictionary = WorldMoments.FIELDWORK[field]
		return "[E]  %s (%d %s)" % [care.name, int(care.cost), Items.ITEMS[care.item].name]
	var gathering: String = WorldMoments.near_event(player.global_position)
	if gathering != "":
		var work: Dictionary = WorldMoments.EVENTS[gathering]
		return "[E]  %s (%d %s)" % [work.name, int(work.cost), Items.ITEMS[work.item].name]
	for a in allies:
		if a.global_position.distance_to(player.global_position) < 1.8 and companion_available(a):
			var c: Dictionary = Data.companion_def(a.class_id)
			if a.recruited:
				if player.global_position.distance_to(a.home) <= 6.0:
					return "[E]  %s waits here" % a.title
				continue
			var current: Node = current_companion()
			if current == null:
				return "[E]  Walk with %s the %s (%s)" % [a.title, c.title, c.role]
			return "[E]  Swap: %s walks, %s waits" % [a.title, current.title]
	if villager.global_position.distance_to(player.global_position) < 2.2 and town.nearby() == "": # interact() opens a nearby resident first
		return "[E]  Talk to Elder Wren"
	if town.nearby() != "":
		return town.prompt()
	if heritage_prompt() != "":
		return heritage_prompt()
	if Interiors.prompt(self) != "":
		return Interiors.prompt(self)
	return ""

## Recruit/swap/dismiss the one companion. Runs before town NPCs
## so E always does what the prompt says (prompt lists allies first).
func _ally_interact() -> bool:
	var wren_near: bool = villager.global_position.distance_to(player.global_position) <= 2.2
	for a in allies:
		if a.global_position.distance_to(player.global_position) < 1.8 and companion_available(a):
			if ally_target() != null:
				_deny("Not mid-fight. Companions swap in a safe place.")
				return true
			var current: Node = current_companion()
			var swapping: bool = not a.recruited and current != null and CompanionSwap.is_swap(current.class_id, a.class_id)
			var dismissing: bool = a.recruited and player.global_position.distance_to(a.home) <= 6.0 and not wren_near
			if a.recruited and not dismissing:
				continue
			# Transactional (backlog #46): snapshot everyone the swap
			# touches so a failed save rolls the whole arrangement
			# back -- nobody half-moves, nobody is lost.
			var first_swap: bool = swapping and not CompanionSwap.explained(flags)
			var before: Array = []
			for who in ([a, current] if swapping else [a]):
				before.append([who, who.recruited, who.global_position, who.hp])
			var chests_before: Array = flags.chests.duplicate()
			if swapping:
				current.recruited = false
				current.global_position = current.home
				if first_swap:
					flags.chests.append(CompanionSwap.KEY)
			if not a.recruited:
				a.recruited = true
				a.hp = a.max_hp
			else:
				a.recruited = false
				a.global_position = a.home
			_reslot()
			if not save_game():
				for row in before:
					row[0].recruited = row[1]
					row[0].global_position = row[2]
					row[0].hp = row[3]
				flags.chests = chests_before
				_reslot()
				_deny("That could not be saved -- nobody has moved.")
				return true
			sfx.play("quest")
			if swapping:
				hud.banner(CompanionSwap.banner_title(a.title), CompanionSwap.banner_sub(current.title))
				hud.show_dialog(current.title, CompanionSwap.farewell_line(current.title, a.title, first_swap))
			elif dismissing:
				hud.banner("%s waits here" % a.title, "By the home lantern -- ask anytime and they will walk again")
				hud.show_dialog(a.title, CompanionSwap.waiting_line(a.title))
			else:
				say("%s walks with you now. Party of two, plus management." % a.title)
			return true
	return false

func interact() -> void:
	if persistent_realm:
		if not input_locked() and is_instance_valid(shared_presence.bell_ui) and shared_presence.bell_ui.action.visible and not shared_presence.bell_ui.action.disabled and shared_presence.bell_ui.panel.visible:
			shared_presence.bell_ui.ring_requested.emit()
		return
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:
		if hud.dialog_panel.visible:
			hud.dialog_panel.hide()
		elif hud.windows.visible:
			hud.close_menus()
		elif shared_presence.qa_exchange_enabled and underroot_provisions_allowed() and not input_locked():
			hud.windows.open("underroot_provisions")
		elif not input_locked() and shared_presence.qa_vault_interact():pass
		elif not input_locked() and shared_presence.qa_companion_interact():pass
		elif not input_locked() and shared_refuge_interact():pass
		elif shared_presence.qa_economy_enabled and not input_locked() and shared_presence.qa_economy_site()!="":
			var site:String=shared_presence.qa_economy_site()
			if underroot_workbench_allowed():hud.windows.open("underroot_workbench")
			else:shared_presence.qa_economy_action("visit",site)
		else:shared_presence.qa_travel_at_gate()
		return
	if is_instance_valid(shared_presence) and (shared_presence.home_active() or shared_presence.housing_pending):return
	if hud.dialog_panel.visible:
		hud.advance_dialog()
		return
	if input_locked():return
	if dungeon.interact() or dungeon.inside():
		return
	var lead:=navigator_lead()
	if lead!="":
		navigator_record(lead)
		return
	if preload("res://scripts/chapter_legwork.gd").interact(self):return
	if preload("res://scripts/plains_court_proof.gd").interact(self):return
	if preload("res://scripts/plains_rowan_companion.gd").interact(self):return
	if preload("res://scripts/plains_bridge_defence.gd").interact(self):return
	if preload("res://scripts/chimecross_wren_letter.gd").interact(self):return
	if preload("res://scripts/plains_waystation_lantern.gd").interact(self):return
	if preload("res://scripts/underroot/story_scenes.gd").interact(self):return
	if preload("res://scripts/side_tales.gd").interact(self):return
	if preload("res://scripts/treehouse.gd").interact(self):return
	if preload("res://scripts/underroot/routes.gd").at(player.global_position)!="" and preload("res://scripts/underroot/story_scenes.gd").ally_near(self) and _ally_interact():return
	if underroot_interact():return
	if preload("res://scripts/regional_festivals.gd").interact(self):return
	if preload("res://scripts/hamlet_gardens.gd").interact(self):return
	if preload("res://scripts/prologue_parcel.gd").interact(self):return
	if preload("res://scripts/pebble_return.gd").interact(self):return
	if preload("res://scripts/prologue_ferry_bell.gd").interact(self):return
	if preload("res://scripts/prologue_second_cup.gd").interact(self):return
	if preload("res://scripts/prologue_dawn_tending.gd").interact(self):return
	if preload("res://scripts/fogwood_clues.gd").interact(self):return
	if preload("res://scripts/guardian_shrines.gd").interact(self):return
	if preload("res://scripts/inn_mailbox.gd").interact(self):return
	if preload("res://scripts/picture_book.gd").interact(self):return
	if preload("res://scripts/tansy_rain_return.gd").interact(self):return
	if preload("res://scripts/mina_resonance.gd").interact(self):return
	if preload("res://scripts/story_chain.gd").interact(self):return
	if preload("res://scripts/willowmere_main.gd").interact(self):return
	if preload("res://scripts/willowmere_arrival.gd").interact(self):return
	if preload("res://scripts/willowmere_chorus.gd").interact(self):return
	if preload("res://scripts/cloudgrove_skyway.gd").interact(self):return
	if preload("res://scripts/cloudgrove_seal_wayfinder.gd").interact(self):return
	if preload("res://scripts/witness_amber_glasswater.gd").interact(self):return
	if preload("res://scripts/witness_ember_star_silent.gd").interact(self):return
	if preload("res://scripts/lantern_frog_travellers.gd").interact(self):return
	if preload("res://scripts/cloudgrove_aftermath.gd").interact(self):return
	if preload("res://scripts/orra_ask.gd").interact(self):return
	if preload("res://scripts/lebellia_petition.gd").interact(self):return
	if preload("res://scripts/lebellia_hearing.gd").interact(self):return
	if preload("res://scripts/lebellia_ledger.gd").interact(self):return
	if preload("res://scripts/lebellia_rat_post.gd").interact(self):return
	if preload("res://scripts/lebellia_rook.gd").interact(self):return
	if preload("res://scripts/lebellia_northwatch.gd").interact(self):return
	if preload("res://scripts/lebellia_underroot_lift.gd").interact(self):return
	if preload("res://scripts/side_nine_days.gd").interact(self):return
	if preload("res://scripts/hinterland_merchants.gd").interact(self):return
	if preload("res://scripts/wayside_voices.gd").interact(self):return
	if load("res://scripts/lebellia_ring.gd").interact(self):return
	if load("res://scripts/lebellia_outskirts.gd").interact(self):return
	if Lebellia.interact(self):return
	# Willowmere is an independent content lane. Guard just its existing
	# mainland departure here, without editing the region or its story.
	if not Willowmere.holds(player.global_position) and player.global_position.distance_to(Willowmere.FERRY)<1.55 and Willowmere.open(flags,player.level) and not dungeon.inside() and player.alive and not in_combat():
		if not require_later_pack():return
	if Willowmere.interact(self):
		return
	if ChapterOne.interact(self):
		return
	var it := nearby_item()
	if not it.is_empty():
		use_item(it)
		return
	if player.global_position.distance_to(WORKBENCH) < 2.2 and craft_rain_bell():
		return
	if _wren_priority():
		_talk_wren()
		return
	if befriend():
		return
	if _ally_interact():
		return
	if town.interact():
		return
	if interact_heritage():
		return
	if collect_sky_secret():
		return
	if interact_world_moment():
		return
	if Interiors.interact(self):
		return
	var wren_near: bool = villager.global_position.distance_to(player.global_position) <= 2.2
	if not wren_near:
		return
	_talk_wren()

## Commit the story step and all earned XP before any level-up presentation.
func _commit_wren_step(key:String,earned:int)->bool:
	var old_level:int=player.level
	var old_xp:int=player.xp
	var old_flag:bool=flags[key]
	var next:=Skills.advance_xp(old_level,old_xp,earned)
	flags[key]=true
	player.level=next.x
	player.xp=next.y
	if not save_game():
		flags[key]=old_flag
		player.level=old_level
		player.xp=old_xp
		hud.toast("Wren's report could not be saved. Please try again.")
		return false
	if player.level>old_level:
		player.refresh_stats()
		player.hp=player.max_hp
		player.mana=player.max_mana
		on_level_up(false)
	return true

func _talk_wren() -> void:
	var text := ""
	if not flags.talked:
		if not _commit_wren_step("talked",0):return
		sfx.play("quest")
		text = "No rain since the tower bell cracked, and the wheel stands still. You are a Bellkeeper now. Calm what stirs across the stream. Walk as a party of two: one companion at your side, and a Chorling humming along beside you both. That is how Bellkeepers have always travelled."
		if not StoryPages.seen(flags, "ch1_wheel") and StoryPages.mark(self, "ch1_wheel"):
			hud.open_story("ch1_wheel", func(): hud.show_dialog("Elder Wren", text))
			return
	elif flags.warden and not flags.done:
		if not _commit_wren_step("done",600):return
		sfx.play("quest")
		text = "Hear that? The wheel. You gave Chimecross its rain back. (+600 XP) Past the wall, somebody is listening for news of it."
	elif flags.done and flags.bells_restored.size() >= Data.GUARDIANS.size() and not flags.chorus and preload("res://scripts/chapter_legwork.gd").current(self) in preload("res://scripts/chapter_legwork.gd").CHAPTER_ONE:
		text = "Four bells, and I want to hear them properly. Before that, look after the little things. " + preload("res://scripts/chapter_legwork.gd").next_line(flags, preload("res://scripts/chapter_legwork.gd").current(self))
	elif flags.done and flags.bells_restored.size() >= Data.GUARDIANS.size() and not flags.chorus:
		if not _commit_wren_step("chorus",1500):return
		sfx.play("quest")
		text = "Four bells in chorus. I never thought I would hear it again.  (+1500 XP) Then, quietly, almost to herself: \"I heard it once before. With someone else. We were younger.\" She does not say who."
	elif flags.chorus and ChapterOne.drawer_ready(flags):
		ChapterOne.play_drawer(self)
		return
	elif flags.chorus:
		text = "Listen to them. Rest, Bellkeeper, you have earned it. If you wish, take the wayfarer gate to Lebellia. Tell their archive what we repaired, not what we cannot yet explain."
		if not preload("res://scripts/story_chain.gd").lebellia_open(flags):
			text = "Listen to them. " + preload("res://scripts/story_chain.gd").wren_line(flags)
		elif str(flags.sky) != "":
			text += "\n\n" + ('"The owls tied their branch," Wren says. "Some knots are worth keeping."' if flags.sky == "tie" else '"The owls fly free now," Wren says. "Leave a lamp out. Free things like to visit."')
		var echo := ChapterOne.echo(flags)
		if echo != "":
			text += "\n\n" + echo
	elif flags.done:
		text = "Hear the gaps? Three more bells are cracked: in the Fogwood, on the Rimeshelf and on the Storm Crown. Each has a guardian. Take a Chorling with you."
	elif not flags.rain_bell:
		text = "A Rain Bell needs resonant wood from the orchard and cloudsilver from the cold places: the Fogwood to the north-east, the Rimeshelf to the north-west. Forge it on your treehouse bench. Bring Berry Tonics from Bramble, and take your Chorling with you on the cold roads."
	elif flags.sluices.size() < 2:
		text = "Rain is no use with the sluices choked. One lies south in the Weeping Roots, one far east on the Storm Crown."
	else:
		text = DrizzletPrologue.wren_tower_line(flags)
	hud.show_dialog("Elder Wren", text)

func _reslot() -> void:
	var n := 0
	for a in allies:
		if a.recruited:
			a.slot = n
			n += 1

## Why unstuck cannot help right now, in plain words; "" when it can.
func unstuck_blocker() -> String:
	if not started or not is_instance_valid(player) or not player.alive:
		return "Start your journey first."
	if world.region_stream.capital_transition:
		return "Wait for the crossing to finish."
	if is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active() or shared_presence.qa_expedition):
		return "In the shared world, ask a friend to nudge you free — unstuck is solo-only for now."
	if online != null and (online.connected or online.connecting or online.reconnecting):
		return "In the shared world, ask a friend to nudge you free — unstuck is solo-only for now."
	if dungeon.inside():
		return "Dungeons have their own way out — look for the stair."
	if Interiors.at(player.global_position) != "":
		return "Step outside first, then unstuck can help."
	if in_combat():
		return "Cannot unstuck while in combat."
	if Time.get_ticks_msec() - _unstuck_at_msec < 10000:
		return "Give it a moment before unstucking again."
	if player.global_position.distance_to(last_safe_ground) > 40.0:
		return "Safe ground is too far behind you now."
	if player.global_position.distance_to(last_safe_ground) < 0.5:
		return "You are already on safe ground."
	return ""

## Wave 69: a frog wedged on scenery had no way out but quit/reload,
## and the save could restore the wedge. Hop back to the last ground
## the frog walked to while safe — short, solo, out of combat, never
## a ferry substitute (40 m cap, no heal, Chimes untouched).
func unstuck() -> String:
	var blocker := unstuck_blocker()
	if blocker != "":
		return blocker
	var previous: Vector3 = player.global_position
	dungeon._move(last_safe_ground)
	if not save_game():
		dungeon._move(previous)
		return "Could not save; you are back where you were."
	_unstuck_at_msec = Time.get_ticks_msec()
	say("Back on safe ground.")
	sfx.play("quest")
	return ""

func respawn_player() -> void:
	var wake: Vector3 = preload("res://scripts/plains_bridge_defence.gd").wake_point(self)
	if not wake.is_finite():
		wake = preload("res://scripts/chapter_legwork.gd").wake_point(self)
	player.auto_run = Vector2.ZERO
	player.stop_follow()
	dungeon.leave(false)
	player.alive = true
	player.hp = player.max_hp
	player.mana = player.max_mana
	player.global_position = HOME
	last_safe_ground = HOME
	target = null
	for e in enemies:
		if e.alive:
			e.reset()
	for a in allies:
		if a.recruited:
			a.revive(1.0)
			a.global_position = HOME + Vector3(-1.5, 0, a.slot - 1)
	if wake.is_finite():
		dungeon._move(wake)
		last_safe_ground = wake
		for a in allies:
			if a.recruited:
				a.global_position = wake + Vector3(-1.5, 0, a.slot - 1)
		say("You wake at the bridgehead. The deck is waiting.")
		return
	say("You wake up in the village square.")

func has_save() -> bool:
	return not persistent_realm and SaveStore.available(save_path)

## Who and where Continue would resume, read without loading or mutating
## anything. {} when there is no valid save. The title screen and the
## replace-save dialog share this one reading so they never disagree.
func save_summary() -> Dictionary:
	if persistent_realm: return {}
	var d: Dictionary = SaveStore.read(save_path)
	if d.is_empty():
		return {}
	var saved_flags: Dictionary = d.get("flags", {}) if d.get("flags") is Dictionary else {}
	var pos: Array = d.get("pos", []) if d.get("pos") is Array else []
	# The stored mainland position is a compatibility fallback for exterior
	# camps. Preview the same validated destination Continue will request,
	# without enabling the region registry, mounting assets or applying a save.
	var resume_region := ""
	if pos.size() == 2:
		var resume_position := Vector3(float(pos[0]), 0.0, float(pos[1]))
		if absf(resume_position.x) > 4096.0 or absf(resume_position.z) > 4096.0:
			resume_position = HOME
		if saved_flags.has("exterior_camp") and (exterior_resume_profile() or preload("res://scripts/underroot/campaign_policy.gd").campaign_enabled()):
			var services = load("res://scripts/underroot/exterior_services.gd")
			var camp: Variant = saved_flags.get(services.CAMP_KEY)
			if services.camp_valid(camp, saved_flags):
				resume_position = services.camp_point(camp)
		if preload("res://scripts/underroot/routes.gd").at(resume_position) != "":
			resume_position = Lebellia.RETURN
		resume_region = zone_at(resume_position)
	var class_id := str(OLD_CLASSES.get(str(d.get("class", "")), str(d.get("class", ""))))
	return {
		"name": PlayerName.display(saved_flags.get("player_name", "")),
		"level": clampi(int(d.get("level", 1)), 1, Skills.LEVEL_CAP),
		"calling": str(Data.CLASSES.get(class_id, {}).get("title", "")),
		"region": resume_region,
	}

## True for a journey that has not progressed yet (safe to replace with a cloud save).
func fresh_journey() -> bool:
	return player.level <= 1 and player.xp <= 0 and int(flags.get("kills", 0)) == 0 and not bool(flags.get("talked", false))

func save_game(manual := false) -> bool:
	if persistent_realm: return false
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:return false
	if not started:
		return false
	var pos: Vector3 = player.global_position if player.alive else HOME
	if dungeon.inside():      # a reload starts at the door
		pos = dungeon.info().door + Vector3(0, 0, 1.4)
	if Interiors.at(pos) != "":
		pos = Interiors.LIST[Interiors.at(pos)].door + Vector3(0, 0, 0.7)
	# Older clients cannot safely load an unknown disconnected island.
	if preload("res://scripts/underroot/routes.gd").at(pos)!="" or load("res://scripts/underroot/great_plains_story.gd").holds(pos) or load("res://scripts/underroot/windgrass_story.gd").holds(pos) or load("res://scripts/underroot/exterior_story.gd").at(pos)!="":pos=Lebellia.RETURN
	if Lebellia.holds(pos) or load("res://scripts/lebellia_outskirts.gd").at(pos)!="" or load("res://scripts/lebellia_ring.gd").at(pos)!="":pos=Lebellia.RETURN
	if Willowmere.holds(pos):
		pos = Willowmere.return_spot()
	var album:=preload("res://scripts/local_gear_album.gd").history(flags)
	var save_flags:Dictionary=flags.duplicate(false)
	var exterior_camp=load("res://scripts/underroot/exterior_services.gd")
	var camp:String=exterior_camp.region(player.global_position) if player.alive and (exterior_resume_profile() or preload("res://scripts/underroot/campaign_policy.gd").campaign_enabled()) and not dungeon.inside() else ""
	save_flags.erase(exterior_camp.CAMP_KEY)
	if exterior_camp.camp_valid(camp,flags):save_flags[exterior_camp.CAMP_KEY]=camp
	save_flags.gear_seen=album
	save_flags.erase("underroot_expedition")
	var kept:=campaign_progress_retained(save_flags)
	if not kept.roads:save_flags.erase("underroot_roads")
	if not kept.plains:
		save_flags.erase("underroot_plains")
		save_flags.erase(PlainsWatch.KEY)
		save_flags.erase(Roadwork.KEY)
	if not kept.windgrass:save_flags.erase("underroot_windgrass")
	if not kept.exterior:save_flags.erase("exterior_expansion")
	if not kept.services:save_flags.erase("exterior_services")
	# Snapshot only once the charter exists: save_store rejects an
	# expedition journal without underroot_charter (pre-charter web saves
	# must stay loadable).
	if underroot_persistence_enabled() and preload("res://scripts/underroot/charter.gd").state(save_flags)=="accepted":
		if deep_progress.consistent():save_flags.underroot_expedition=deep_progress.snapshot()
		elif not preload("res://scripts/underroot/campaign_policy.gd").release_enabled():return false
		# Released campaign: an inconsistent expedition journal omits only itself; it
		# must never block saving the rest of the player's progress.
	if not kept.campaign:
		save_flags.erase("underroot_unaa")
		save_flags.erase("underroot_act")
	var payload: Dictionary = {"class": player.class_id, "level": player.level, "xp": player.xp, "flags": save_flags,
		"waystones": waystones, "builds": player.builds, "pos": [pos.x, pos.z],
		"party": allies.filter(func(a): return a.recruited).map(func(a): return a.class_id), "options": options,
		"saved_at": int(Time.get_unix_time_from_system())}
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.('save:attempt')")
	var committed := SaveStore.write(save_path, payload)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.bellrootMark?.('save:"+("committed" if committed else "failed")+"')")
	if committed:
		flags.gear_seen=album
		# Quiet proof progress is safe: first checkpoint of a session, then
		# at most every five minutes. Manual saves already toast, and the
		# log/dock line never clobbers a purchase or companion toast.
		var now_msec := Time.get_ticks_msec()
		if manual:
			last_save_notice_msec = now_msec
		elif now_msec - last_save_notice_msec >= 300000 and is_instance_valid(hud):
			last_save_notice_msec = now_msec
			hud.add_line("Progress saved")
	else:
		push_warning("Bellroot save could not be committed; previous checkpoint retained")
		# Wave 66: bare autosaves ignore the return value, so a failed save
		# must tell the player itself - throttled like "Progress saved",
		# own stamp so it still surfaces right after a success notice.
		var fail_now_msec := Time.get_ticks_msec()
		if fail_now_msec - last_save_fail_notice_msec >= 300000 and is_instance_valid(hud):
			last_save_fail_notice_msec = fail_now_msec
			hud.add_line("Save failed - your last checkpoint is safe. We will keep trying.")
			hud.toast("Save failed - last checkpoint kept")
	if committed:
		preload("res://scripts/side_tales.gd").refresh(self)
		preload("res://scripts/chapter_legwork.gd").refresh(self)
		preload("res://scripts/treehouse.gd").refresh(self)
	return committed

## Store.valid proves counters are whole and nonnegative, not that they
## fit an int: JSON 1e20 is whole, but int(1e20) wraps to INT64_MIN, so a
## shape-valid save loaded with negative coins/xp/counts and could never
## re-save (negative counters fail valid on write). Clamp magnitudes at
## load -- caps sit orders above any legit grind, known progress below
## them is preserved exactly.
const COUNT_CAP := 1_000_000_000
const XP_CAP := 1_000_000
static func _bounded(value: Variant, cap: int = COUNT_CAP) -> int:
	return int(clampf(float(value), 0.0, float(cap)))

## Starter snapshots are the only safe offline exception to the far-lands
## Continue fence. Every uncertain/legacy/late snapshot takes the old wait
## path; the saved progress is never changed to make it eligible.
const STARTER_ZONES := ["Chimecross", "Orchard Boughs", "Weeping Roots", "Fogwood", "Rimeshelf", "Bell Tower", "Tower Gate"]
const STARTER_BOUNDS := Rect2(-24.0, -50.0, 100.0, 100.0)

func _resume_offline() -> bool:
	# Mirror WorldPresence._arg's precedence, including the Web bootstrap.
	var endpoint_arg := ""
	var endpoint_arg_found := false
	for args in [OS.get_cmdline_user_args(), OS.get_cmdline_args()]:
		for arg in args:
			if arg.begins_with("--world-url="):
				endpoint_arg = arg.trim_prefix("--world-url=")
				endpoint_arg_found = true
				break
		if endpoint_arg_found:
			break
	# Keep authenticated/ambiguous sessions on the mounted path: a later
	# cloud save may arrive after local Continue, and must not be stranded
	# by an in-flight pack. No cloud-sync behaviour is changed here.
	if is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting):
		return false
	return WorldPresence.resolve_endpoint(endpoint_arg, OS.get_environment("BELLROOT_WORLD_URL"), OS.has_feature("web")).is_empty()

static func starter_resume_safe(d: Dictionary, offline: bool) -> bool:
	if not offline or d.is_empty() or not SaveStore.valid(d):
		return false
	if int(d.level) >= Cloudgrove.LEVEL or not Data.CLASSES.has(d.get("class", "")):
		return false
	var pos: Array = d.pos
	var point := Vector2(float(pos[0]), float(pos[1]))
	if not STARTER_BOUNDS.has_point(point) or zone_at(Vector3(point.x, 0.0, point.y)) not in STARTER_ZONES:
		return false
	if not d.get("waystones", []).all(func(id): return id in STARTER_ZONES) or not d.get("party", []).is_empty():
		return false
	var f: Dictionary = d.flags
	# Unknown state can be a newly introduced or legacy progression marker.
	var known: Array = fresh_flags().keys() + ["gear_seen", "chimecross_intro_seen", "cloudgrove_intro_seen", "lebellia_intro_seen"]
	if not f.keys().all(func(id): return id in known):
		return false
	for id in ["warden", "done", "chorus", "cloudgrove_intro_seen", "lebellia_intro_seen"]:
		if f.get(id, false) != false:
			return false
	if f.get("sky", "") != "" or f.get("sky_rep", 0) != 0 or f.get("belfry", 0) != 0:
		return false
	for id in ["bells_restored", "dungeons", "roster", "testimonies", "regional_resonance", "renaissance"]:
		if not f.get(id, [] if id in ["bells_restored", "roster", "testimonies"] else {}).is_empty():
			return false
	if not f.get("discovered_regions", ["Chimecross"]).all(func(id): return id in STARTER_ZONES):
		return false
	# Chapter I book receipts and ordinary companion joins are safe; every
	# other chest/quest-module receipt keeps the conservative pack fence.
	for chest in f.get("chests", []):
		if not chest in [DrizzletPrologue.KEY, CompanionSwap.KEY, "story_ch1_wheel", "story_ch1_bell", "story_ch1_rain"]:
			return false
	if not f.get("chorlings", []).all(func(id): return id in Data.CHORLINGS and id != "lilychime"):
		return false
	if f.get("companion", "") != "" and (not Data.CHORLINGS.has(f.companion) or f.companion == "lilychime"):
		return false
	# A legacy build can resolve to missing late armour layers. Require
	# explicit known starter gear, and defer custom/unknown wardrobe choices.
	var gear: Dictionary = f.get("gear", {})
	if not gear.has("weapon") or not gear.has("armour") or not f.get("look", {}).is_empty():
		return false
	for item in gear.values():
		var spec: Dictionary = Items.ITEMS.get(item, {})
		if spec.get("kind", "") != "gear" or int(spec.get("tier", 99)) > 1 or str(spec.get("art", "")).begins_with("sky") or str(spec.get("art", "")).begins_with("order_"):
			return false
	return true

func saved_hero_requires_later_pack() -> bool:
	return not starter_resume_safe(SaveStore.read(save_path), _resume_offline())

func load_game() -> bool:
	if persistent_realm: return false
	# Classify the exact validated snapshot about to be applied; title UI
	# hints never authorize a changed snapshot or a remote cloud restore.
	var d: Dictionary = SaveStore.read(save_path)
	if d.is_empty():
		return false
	var pack: Node = world.get("later_pack") if world != null else null
	if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):
		if not require_later_pack():
			return false
	plains_watch_clear()
	preload("res://scripts/chapter_legwork.gd").clear(self)
	preload("res://scripts/plains_bridge_defence.gd").clear(self)
	preload("res://scripts/willowmere_main.gd").reset()
	preload("res://scripts/side_tales.gd").refresh.call_deferred(self)
	preload("res://scripts/chapter_legwork.gd").refresh.call_deferred(self)
	preload("res://scripts/treehouse.gd").refresh.call_deferred(self)
	navigator.reset()
	refuge_shift=0
	refuge_shift_timer=0.0
	deep_progress.reset()
	d["class"] = OLD_CLASSES.get(d.get("class", ""), d.get("class", ""))
	if not Data.CLASSES.has(d["class"]):
		return false
	dungeon.leave(false)
	d["party"] = d.get("party", []).map(func(id): return OLD_CLASSES.get(id, id))
	player.level = clampi(int(d.level), 1, Skills.LEVEL_CAP)
	player.xp = _bounded(d.xp, XP_CAP)
	player.alive = true
	# Saves made before interface styles inherit the current default.
	options.ui_skin = DEFAULT_UI_SKIN
	options.merge(d.get("options", {}), true)
	# options.ui is only >=0-checked by the store; 1e6 sets a huge
	# content_scale_factor and the UI never recovers. Clamp to sane.
	options.ui = clampf(float(options.get("ui", 1.0)), 0.25, 4.0)
	# Same guard for camera zoom: a corrupt save must not strand the camera.
	options.cam_zoom = preload("res://scripts/camera_feel.gd").clamp_zoom(float(options.get("cam_zoom", 1.0)))
	# Same guard for minimap zoom: snap any stored span to a real step.
	options.minimap_span = preload("res://scripts/minimap.gd").clamp_span(float(options.get("minimap_span", 36.0)))
	# Sound preferences belong to the player, not to the checkpoint being loaded.
	AudioSettings.read_into(options)
	apply_options()
	player.builds = d.get("builds", {})
	choose_class(d["class"])
	flags = fresh_flags()
	flags.merge(d.get("flags", {}), true)
	if underroot_persistence_enabled() and flags.has("underroot_expedition"):
		var restored=deep_progress.replay(flags.underroot_expedition)
		if restored!=null:deep_progress=restored
	flags.erase("underroot_expedition")
	var kept:=campaign_progress_retained(flags)
	if kept.campaign:world.region_stream.registry.enable_underroot_preview()
	if not kept.roads:flags.erase("underroot_roads")
	if not kept.plains:
		flags.erase("underroot_plains")
		flags.erase(PlainsWatch.KEY)
		flags.erase(Roadwork.KEY)
	if not kept.windgrass:flags.erase("underroot_windgrass")
	if not kept.exterior:flags.erase("exterior_expansion")
	if not kept.services:flags.erase("exterior_services")
	if not kept.campaign:
		flags.erase("underroot_unaa")
		flags.erase("underroot_act")
	# Murmurs are indices into Data.MURMURS (24); duplicates/unknowns
	# inflate size() past every MURMUR_REWARDS threshold. Sluices are
	# north/south only -- ["x","x"] satisfied tower_open's size()>=2.
	var murmurs: Array = []
	for i in flags.murmurs:
		var idx := _bounded(i)
		if idx < Data.MURMURS.size() and not idx in murmurs:
			murmurs.append(idx)
	flags.murmurs = murmurs
	var sluices: Array = []
	for id in flags.sluices:
		if not id in ["north", "south"]:
			continue
		if not id in sluices:
			sluices.append(id)
	flags.sluices = sluices
	flags.coins = _bounded(flags.coins)
	flags.bounty = _bounded(flags.bounty)
	flags.belfry = _bounded(flags.belfry)
	flags.sky_rep = _bounded(flags.sky_rep)
	for id in flags.dungeons:
		flags.dungeons[id] = _bounded(flags.dungeons[id])
	for r in flags.roster:
		r.level = clampi(_bounded(r.level), 1, Skills.LEVEL_CAP)
		r.xp = _bounded(r.xp, XP_CAP)
		for id in r.mastery:
			r.mastery[id] = _bounded(r.mastery[id])
	# Shape-valid saves can still carry ids this client does not know
	# (corruption, or a newer client's content). Unknown bag/bank entries
	# are invisible to every window yet re-save forever -- and an unknown
	# bag id is what lets a corrupt roster weapon reach equip()'s deref.
	# Unknown quest ids are worse: journal/on_kill dereference QUESTS[q]
	# unguarded. Unknown bells inflate bells_restored.size() past the
	# guardian count and can fake the chorus gate. Prune all of them at
	# load, preserving every known entry exactly ("bounty" is the
	# notice-board pseudo-quest, kept).
	for id in flags.bag.keys():
		if not Items.ITEMS.has(id):
			flags.bag.erase(id)
	if flags.get("bank") is Dictionary:
		for id in flags.bank.keys():
			if not Items.ITEMS.has(id):
				flags.bank.erase(id)
	for id in flags.bag:
		flags.bag[id] = _bounded(flags.bag[id])
	if flags.get("bank") is Dictionary:
		for id in flags.bank:
			flags.bank[id] = _bounded(flags.bank[id])
	flags.bank_chimes = _bounded(flags.get("bank_chimes", 0))
	for map_id in ["regional_resonance", "community_tiers",
			"community_gatherings", "chorus_encounters", "chorling_bond"]:
		if flags.get(map_id) is Dictionary:
			for id in flags[map_id]:
				flags[map_id][id] = _bounded(flags[map_id][id])
	for id in flags.mastery:
		flags.mastery[id] = _bounded(flags.mastery[id])
	for q in flags.quests.keys():
		if q != "bounty" and not Items.QUESTS.has(q):
			flags.quests.erase(q)
	for q in flags.quests:
		flags.quests[q].n = _bounded(flags.quests[q].n)
	var bells: Array = []
	for id in flags.bells_restored:
		if Data.GUARDIANS.has(id) and not id in bells:
			bells.append(id)
	flags.bells_restored = bells
	ensure_gear()
	player.refresh_stats()
	player.hp = player.max_hp
	for key in ["kills", "wood", "silver", "dew"]:
		flags[key] = _bounded(flags[key])
	# Normalize like chorlings: known stones only, no duplicates, and
	# Chimecross always attuned so the walk home can never soft-lock.
	waystones = ["Chimecross"]
	for stone in d.get("waystones", []):
		if stone in WAYSTONES and not stone in waystones:
			waystones.append(stone)
	for e in enemies:
		e.reset()
	# saves from before there were several Chorlings
	if flags.get("drizzlet", false) and not "drizzlet" in flags.chorlings:
		flags.chorlings.append("drizzlet")
		flags.companion = "drizzlet"
	flags.erase("drizzlet")
	ChorlingProfiles.normalize(flags)
	for c in chorlings.values():
		c.act_cd=2.0
		c.assist_probe=0.0
		c.skill_anim=0.0
	var fallen: Array = flags.bells_restored.duplicate()
	if flags.warden:
		fallen.append("boss")
	for e in enemies:
		if e.kind in fallen:
			e.alive = false
			e.visible = false
	update_world()
	# pos is only finite-checked by the store; authored world coords stay
	# under ~1500, so anything past 4096 is corruption stranding the
	# player in the void (streaming/camera at 1e30) -- wake up at HOME.
	var saved_position:=Vector3(d.pos[0],0,d.pos[1])
	if absf(saved_position.x) > 4096.0 or absf(saved_position.z) > 4096.0:
		saved_position = HOME
	var services=load("res://scripts/underroot/exterior_services.gd")
	var camp:Variant=flags.get(services.CAMP_KEY)
	flags.erase(services.CAMP_KEY)
	if (exterior_resume_profile() or preload("res://scripts/underroot/campaign_policy.gd").campaign_enabled()) and services.camp_valid(camp,flags) and world.region_stream.registry.enable_underroot_preview():
		world.region_stream.ensure(camp)
		if world.region_stream.live.has(camp):saved_position=services.camp_point(camp)
	if preload("res://scripts/underroot/routes.gd").at(saved_position)!="":saved_position=Lebellia.RETURN
	world.region_stream.update(saved_position)
	world.room_stream.update(saved_position)
	player.global_position = saved_position
	last_safe_ground = saved_position
	var joined := 0
	for a in allies:
		a.recruited = a.class_id in d.party and joined < Data.PARTY_SIZE
		if a.recruited:
			joined += 1
			a.global_position = player.global_position + Vector3(-1.5, 0, 0.5)
	_trim_party()
	_reslot()
	player.refresh_stats()
	player.hp = player.max_hp
	# Backlog #52: an old save whose companion was a frog calling
	# loads with the slot open, not broken -- the fellow keeper
	# keeps the home lantern in Chimecross now, and the road's one
	# companion place belongs to the five species friends.
	if party_count() == 0 and d.party.any(func(id): return id in Data.CLASSES):
		say("Your fellow keeper keeps the home lantern in Chimecross now. When a friend of another shore asks to walk with you, the place beside you is theirs.")
	hud.banner("Welcome back", "%s, level %d" % [hero_name(), player.level])
	# Quitting in the first minute must not lose Wren's call for good.
	wren_call_left = WREN_CALL_AFTER if not flags.talked else -1.0
	if is_instance_valid(world.arrival):
		world.arrival.begin_play(false, arrival_enabled())
	return true

## A sound setting changed by the player: apply it and remember it at once.
func set_audio_option(key: String, value: Variant) -> void:
	options[key] = value
	apply_options()
	AudioSettings.write(options)

func apply_options() -> void:
	# Wave 81: a loaded minimap span applies even though the HUD built
	# the minimap before the save was read (guarded: hud may not exist yet).
	if hud != null and hud.minimap != null:
		hud.minimap.span = preload("res://scripts/minimap.gd").clamp_span(float(options.get("minimap_span", 36.0)))
		hud.minimap.queue_redraw()
	sfx.set_volume(options.volume)
	for pair in [["Music", "music_volume"], ["Ambience", "ambience_volume"], ["SFX", "sfx_volume"]]:
		sfx.set_bus_volume(pair[0], float(options.get(pair[1], 1.0)))
	sfx.set_music(options.music)
	sfx.ui_enabled=bool(options.get("ui_sounds",true))
	if hud != null and hud.touch != null:
		hud.touch.apply_mode()
		hud.apply_ui_skin(str(options.get("ui_skin", DEFAULT_UI_SKIN)))
		hud.apply_accessibility()
		hud.apply_layout()

## Chapter I opens with free exploring. After a short while Wren calls, once, until the hero has spoken to her.
const WREN_CALL_AFTER := 60.0
var wren_call_left := -1.0
func tick_wren_call(delta: float) -> bool:
	if wren_call_left < 0.0 or flags.talked:
		wren_call_left = -1.0
		return false
	# The call waits while a menu/dialog/map/help is up: a one-shot banner
	# fired behind a panel is guidance the player never sees.
	if get_tree().paused or hud.blocking() or hud.windows.visible or hud.bigmap.visible or hud.help_panel.visible:
		return false
	wren_call_left -= delta
	if wren_call_left > 0.0:
		return false
	wren_call_left = -1.0
	hud.banner("Elder Wren", "Bellkeeper! To me! The wheel has stopped.")
	return true

func _process(delta: float) -> void:
	if persistent_realm:
		# No local quest discovery, loot, autosave, respawn or campaign ticks.
		hud.refresh(delta)
		return
	tick_wren_call(delta)
	if world.region_stream.capital_transition:return
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:
		# Shared QA uses the fixed server-authored day spot; do not run
		# local discovery, reward or progression handlers here.
		if shared_presence.qa_ready:
			if shared_presence.qa_region=="underroot_lumenwater":underroot_sync_companion_views()
			sfx.set_region(zone_at(player.global_position))
			if shared_presence.qa_region=="underroot_refuge":
				refuge_shift=0
				refuge_shift_timer=0.0
				var entry:Dictionary=world.region_stream.live.get("underroot_refuge",{})
				if is_instance_valid(entry.get("root")):
					preload("res://scripts/underroot/refuge_life.gd").update_shift(entry.root,0,0.0,hud.access_motion)
		hud.refresh(delta)
		return
	if started and is_instance_valid(player):
		var region:=preload("res://scripts/underroot/routes.gd").at(player.global_position)
		if region!="" and not underroot_region_allowed(region):
			dungeon._move(Lebellia.RETURN)
		if region=="underroot_lumenwater":underroot_sync_companion_views()
		if region==ACT.REGION:plains_sync_exit()
		if load("res://scripts/underroot/great_plains_story.gd").holds(player.global_position) and not plains_allowed():dungeon._move(Lebellia.RETURN)
		if load("res://scripts/underroot/windgrass_story.gd").holds(player.global_position) and not windgrass_allowed():dungeon._move(Lebellia.RETURN)
		var beyond:String=load("res://scripts/underroot/exterior_story.gd").at(player.global_position)
		if beyond!="" and not exterior_allowed(beyond):dungeon._move(Lebellia.RETURN)
	if started and is_instance_valid(player):
		navigator.tick(world,navigator_zone() if navigator_enabled() else "",player.global_position,navigator_enabled(),delta,hud.access_motion)
		if navigator.mode!="archive":unaa_sync()
	if get_tree().paused:
		# Physics is halted, so the auto-run latch cannot clear itself
		# here; a pause/skill panel must not leave it running on resume.
		if is_instance_valid(player):
			player.auto_run = Vector2.ZERO
			player.stop_follow()
		hud.refresh(delta)
		return
	if started and is_instance_valid(player) and underroot_region_allowed("underroot_refuge") and preload("res://scripts/underroot/routes.gd").at(player.global_position)=="underroot_refuge":
		var life=preload("res://scripts/underroot/refuge_life.gd")
		# Hold the schedule only during an actual service interaction, not a stale mode.
		if not (hud.windows.visible and hud.windows.mode=="underroot_provisions"):
			refuge_shift_timer+=clampf(delta,0.0,.25)
			if refuge_shift_timer>=life.SHIFT_SECONDS:
				refuge_shift_timer=0.0
				refuge_shift=1-refuge_shift
		var entry:Dictionary=world.region_stream.live.get("underroot_refuge",{})
		if is_instance_valid(entry.get("root")):life.update_shift(entry.root,refuge_shift,refuge_shift_timer,hud.access_motion)
	if started and is_instance_valid(player) and plains_allowed():
		var civic=preload("res://scripts/underroot/plains_settlement.gd")
		var id:String=civic.region(player.global_position)
		if id!="":
			var entry:Dictionary=world.region_stream.live.get(id,{})
			if is_instance_valid(entry.get("root")):civic.animate(entry.root,id,player.global_position,hud.access_motion)
	if started and is_instance_valid(player):plains_watch_sync()
	trauma = maxf(0.0, trauma - delta * 1.2)
	# Elder Wren breathes and turns to whoever is close
	var to: Vector3 = player.global_position - villager.position
	var look := Pixel.dir_from(Vector2(to.x, to.z)) if to.length() < 3.5 else 0
	villager.texture = Hero.sheet_frame("sage", look, int(Time.get_ticks_msec() / 330) % 4)
	# Wave 44: Elder Wren was the last world-root sprite casting
	# double-sided at any distance (39.8 m caster at the roots census
	# spot); same 24 m actor shadow profile as town NPCs.
	Unit.apply_shadow_profile(villager, villager.global_position.distance_squared_to(player.global_position))
	if target != null and not target.alive:
		target = null
	if is_instance_valid(target_ring):
		target_ring.visible = target != null and is_instance_valid(target)
		if target_ring.visible:
			target_ring.global_position = target.global_position + Vector3(0, 0.06, 0)
			var rs: float = maxf(1.0, target.sprite_scale)
			target_ring.scale = Vector3(rs, 0.2, rs)
	for it in ITEMS:
		item_nodes[it.id].visible = item_available(it)
	player.sprite.rotation.z = 0.0 if player.alive else PI / 2.0
	sfx.set_festival(preload("res://scripts/regional_festivals.gd").music_key(self) if started else "")
	if started and player.alive:
		# Wave 69 unstuck anchor: record only ground the frog actually
		# displaced to while safe, so a standstill wedge never overwrites
		# safe ground with itself.
		_safe_sample -= delta
		if _safe_sample <= 0.0:
			_safe_sample = 1.0
			if not dungeon.inside() and Interiors.at(player.global_position) == "" and not in_combat() and not (is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active())) and player.global_position.distance_to(last_safe_ground) >= 1.5:
				last_safe_ground = player.global_position
		var current_zone: String = zone_at(player.global_position)
		if current_zone != last_discovery_zone:
			last_discovery_zone = current_zone
			sfx.set_region(current_zone)
			discover_region(current_zone)
		for stone in WAYSTONES:
			if not stone in waystones and player.global_position.distance_to(WAYSTONES[stone]) < 3.0:
				waystones.append(stone)
				sfx.play("quest")
				hud.banner("Waystone attuned", stone)
				save_game()
	if started and not player.alive:
		death_timer -= delta
		if death_timer <= 0.0:
			respawn_player()
	hud.refresh(delta)

func _unhandled_input(event: InputEvent) -> void:
	if persistent_realm and started:
		# Movement polling remains active. Only shared actions and neutral
		# UI are available, not local quests, teleport, training-room or gear.
		if event is InputEventKey and event.pressed and not event.echo and not chat_typing():
			var k: Key = event.physical_keycode
			if k == KEY_ESCAPE: hud.escape()
			elif k == KEY_H: hud.toggle_help()
			elif k == KEY_M: hud.toggle_map()
			elif k == KEY_E: interact()
			elif k >= KEY_1 and k <= KEY_6: cast_slot(int(k - KEY_1))
		get_viewport().set_input_as_handled()
		return
	if world.region_stream.capital_transition:
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(shared_presence) and shared_presence.qa_expedition:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode==KEY_E:interact()
			elif event.physical_keycode==KEY_1:cast_slot(0)
			elif event.physical_keycode==KEY_ESCAPE:shared_presence.qa_end()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(shared_presence) and shared_presence.settlement_open():
		if event is InputEventKey and event.pressed and event.physical_keycode==KEY_ESCAPE:shared_presence.settlement_view.close()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(shared_presence) and (shared_presence.home_active() or shared_presence.housing_pending):return
	if is_instance_valid(world.arrival) and world.arrival.locked():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: Key = event.physical_keycode
		if started and online != null and online.connected and online.chat_typing():
			if k == KEY_ESCAPE:
				online.close_chat()
			return
		if k == KEY_ESCAPE:
			hud.escape()
		elif started and k == KEY_F8:
			online.toggle()
		elif started and k == KEY_F9:
			online.toggle_chat()
		elif started and k == KEY_F3:
			online.interact_noticeboard()
		elif started and k == KEY_F7:
			online.event_action()
		elif started and k == KEY_F6:
			online.attack_echo()
		elif started and k == KEY_F5:
			online.respawn_online()
		elif started and k == KEY_F4:
			online.bell_pulse()
		elif started and (k == KEY_F12 or k == KEY_F10) and not chat_typing():
			capture_screenshot()
		elif started and (k == KEY_Q or k == KEY_E) and hud.flip_menu(-1 if k == KEY_Q else 1):
			pass
		elif started and k == KEY_O:
			hud.open_menu("options")
		elif started and k == KEY_K:
			hud.toggle_skills()
		elif k == KEY_H and not started:
			hud.toggle_help()
		elif not started or get_tree().paused:
			return
		elif k == KEY_I or k == KEY_B:
			hud.windows.toggle("bag")
		elif k == KEY_P:
			hud.windows.toggle("companions")
		elif k == KEY_T and not hud.windows.visible and not hud.bigmap.visible:
			command_chorling()
		elif k == KEY_Y and not hud.windows.visible and not hud.bigmap.visible:
			use_chorling_ability()
		elif k == KEY_V and event.alt_pressed and not chat_typing():
			hud.toggle_nameplates() # wave 79: before plain V, or Alt+V opens wardrobe
		elif k == KEY_V:
			hud.windows.toggle("wardrobe")
		elif k == KEY_J:
			hud.windows.toggle("journal")
		elif k == KEY_M:
			hud.toggle_map()
		elif k == KEY_H:
			hud.toggle_help()
		elif k == KEY_Z and event.alt_pressed and not chat_typing():
			hud.toggle_hud()
		elif (k == KEY_X or k == KEY_NUMLOCK) and not input_locked() and not chat_typing():
			player.toggle_auto_run()
		elif started and (k == KEY_EQUAL or k == KEY_KP_ADD):
			zoom_camera(1)
		elif started and (k == KEY_MINUS or k == KEY_KP_SUBTRACT):
			zoom_camera(-1)
		elif started and k == KEY_BRACKETRIGHT and not chat_typing():
			zoom_minimap(1) # wave 81: ] zooms the minimap in, [ out
		elif started and k == KEY_BRACKETLEFT and not chat_typing():
			zoom_minimap(-1)
		elif input_locked() and not (k==KEY_E and hud.dialog_panel.visible):
			return
		elif k == KEY_R:
			town.quick(0)
		elif k == KEY_F:
			town.quick(1)
		elif k == KEY_G:
			town.quick(2)
		elif k == KEY_E:
			player.auto_run = Vector2.ZERO
			player.stop_follow()
			interact()
		elif k == KEY_Q:
			swap_chorling()
		elif k >= KEY_1 and k <= KEY_6:
			cast_slot(k - KEY_1)
		elif k == KEY_TAB:
			cycle_target()
		elif k == KEY_SPACE:
			player.dodge()
	elif started and not get_tree().paused and event is InputEventMagnifyGesture:
		zoom_camera(0, event.factor)
	elif started and not get_tree().paused and event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		# _unhandled_input: scroll containers (bag/journal/chat) already ate
		# wheel events over them, so what reaches here is world zoom. Menus
		# open over the world still block it — the wheel belongs to them.
		if not hud.windows.visible and not hud.bigmap.visible and not hud.dialog_panel.visible:
			zoom_camera(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
	elif not input_locked() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# a finger on a touch button also arrives as a click; it is not a target pick
		if not (hud.touch.visible and hud.touch.covers(event.position)):
			pick_target(event.position)

## Wave 61: wheel/pinch/+- camera zoom. Persists in options (saved with the
## journey); main.gd eases the live camera scale toward it.
## Wave 77: F12/F10 saves a screenshot (F10 because browsers may claim
## F12 for devtools on web). Works paused/in menus; toast fires after
## frame_post_draw so it never lands in the shot. Web saves land in
## browser game storage — no download path yet, and the message says so.
var _shot_busy := false
func capture_screenshot() -> void:
	if _shot_busy:
		return
	_shot_busy = true
	await RenderingServer.frame_post_draw
	var dir := "user://screenshots"
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var stamp := Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
	var path := "%s/bellroot_%s_%d.png" % [dir, stamp, Time.get_ticks_msec() % 1000]
	var img := get_viewport().get_texture().get_image()
	var ok := img != null and img.save_png(path) == OK
	if ok and OS.has_feature("web") and OS.is_userfs_persistent():
		JavaScriptBridge.force_fs_sync()
	_shot_busy = false
	if not ok:
		hud.toast("Screenshot failed")
	elif OS.has_feature("web"):
		hud.add_line("Screenshot saved in this browser's game storage (downloads coming later)")
		hud.toast("Screenshot saved (browser storage)")
	else:
		hud.add_line("Screenshot saved: " + ProjectSettings.globalize_path(path))
		hud.toast("Screenshot saved")

func zoom_camera(dir: int, pinch_factor := 0.0) -> void:
	if input_locked():
		return
	const CameraFeel = preload("res://scripts/camera_feel.gd")
	var current := float(options.get("cam_zoom", 1.0))
	options.cam_zoom = CameraFeel.magnify_zoom(current, pinch_factor) if dir == 0 else CameraFeel.step_zoom(current, dir)

## Wave 81: minimap zoom (wheel over it, [ ], or its +/− buttons).
## Stepped 18/36/72 span, persists in options like cam_zoom; the
## minimap redraws on its poll, queue_redraw just makes it instant.
func zoom_minimap(dir: int) -> void:
	if input_locked():
		return
	const MinimapZoom = preload("res://scripts/minimap.gd")
	options.minimap_span = MinimapZoom.step_span(float(options.get("minimap_span", 36.0)), dir)
	if hud != null and hud.minimap != null:
		hud.minimap.span = float(options.minimap_span)
		hud.minimap.queue_redraw()

func pick_target(at: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	var best := 80.0
	var picked: Node3D = null
	for e in enemies:
		if e.alive:
			var d := cam.unproject_position(e.global_position + Vector3(0, 0.7 * e.sprite_scale, 0)).distance_to(at)
			if d < best:
				best = d
				picked = e
	# Wave 43: clicking/tapping empty ground clears the target instead of
	# leaving a stale foe pinned in the target frame.
	target = picked

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _heritage_marker(id: String) -> Node3D:
	var data: Dictionary = Heritage.SITES[id]
	var root := Node3D.new()
	root.position = data.at
	world.add_child(root)
	var plinth := MeshInstance3D.new()
	var base := CylinderMesh.new()
	base.top_radius = 0.55
	base.bottom_radius = 0.7
	base.height = 0.35
	base.radial_segments = 16
	plinth.mesh = base
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("67665f")
	stone.roughness = 1.0
	plinth.material_override = stone
	plinth.position.y = 0.18
	# Opt 2026-12-19: heritage marker pieces drew map-wide (meta holder
	# is exempt from cull_unmerged; census far-unculled prism+cylinder
	# 2-4/spot). 58+6 like placement cull; caption already LabelCull'd.
	plinth.visibility_range_end = 58.0
	plinth.visibility_range_end_margin = 6.0
	root.add_child(plinth)
	var sigil := MeshInstance3D.new()
	var shape := PrismMesh.new()
	shape.size = Vector3(0.6, 1.0, 0.38)
	sigil.mesh = shape
	var gem := StandardMaterial3D.new()
	gem.albedo_color = data.color
	gem.emission_enabled = true
	gem.emission = data.color
	gem.emission_energy_multiplier = 0.3
	sigil.material_override = gem
	sigil.position.y = 0.85
	sigil.visibility_range_end = 58.0
	sigil.visibility_range_end_margin = 6.0
	root.add_child(sigil)
	var glow := OmniLight3D.new()
	glow.light_color = data.color
	glow.light_energy = 0.4
	glow.omni_range = 2.8
	glow.position.y = 1.1
	world.tune_light(glow)
	root.add_child(glow)
	var caption := Label3D.new()
	caption.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	caption.text = data.name
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.modulate = Color("ffdd98")
	caption.font_size = 32
	caption.outline_size = 12
	caption.pixel_size = 0.006
	caption.position.y = 2.0
	root.add_child(caption)
	root.set_meta("sigil", sigil)
	root.set_meta("light", glow)
	root.set_meta("caption", caption)
	# Three lightweight community additions appear only when the player funds them.
	# No physics collision, no edits to existing roads or fixed weather.
	var additions: Array = []
	for phase in 3:
		var group := Node3D.new()
		root.add_child(group)
		var ornament := MeshInstance3D.new()
		if phase == 0:
			var bed := CylinderMesh.new()
			bed.top_radius = 0.38
			bed.bottom_radius = 0.5
			bed.height = 0.28
			bed.radial_segments = 12
			ornament.mesh = bed
			group.position = Vector3(-1.45, 0.21, -0.5)
		elif phase == 1:
			var stand := CylinderMesh.new()
			stand.top_radius = 0.09
			stand.bottom_radius = 0.17
			stand.height = 1.25
			stand.radial_segments = 12
			ornament.mesh = stand
			group.position = Vector3(1.45, 0.65, -0.55)
		else:
			var banner := PrismMesh.new()
			banner.size = Vector3(0.55, 1.15, 0.14)
			ornament.mesh = banner
			group.position = Vector3(-0.6, 0.75, -1.5)
		var finish := StandardMaterial3D.new()
		finish.albedo_color = data.color if phase != 0 else Color("6b9951")
		finish.roughness = 0.75
		ornament.material_override = finish
		ornament.visibility_range_end = 58.0
		ornament.visibility_range_end_margin = 6.0
		group.add_child(ornament)
		group.visible = false
		additions.append(group)
	root.set_meta("community_additions", additions)
	return root

func update_heritage() -> void:
	for id in heritage_nodes:
		var mark: Node3D = heritage_nodes[id]
		var state: String = Heritage.site_state(flags, id)
		var sigil: MeshInstance3D = mark.get_meta("sigil")
		var glow: OmniLight3D = mark.get_meta("light")
		var caption: Label3D = mark.get_meta("caption")
		var active: bool = state == "Restored"
		var mat: StandardMaterial3D = sigil.material_override
		mat.emission_energy_multiplier = 2.4 if active else (0.8 if state == "Discovered" else 0.3)
		glow.light_energy = 1.8 if active else (0.8 if state == "Discovered" else 0.4)
		caption.text = Heritage.SITES[id].name + ("  [restored]" if active else "")
		caption.modulate = Color("a8ffd3") if active else Color("ffdd98")
		var funded: int = Community.tier(flags, id)
		var additions: Array = mark.get_meta("community_additions")
		for phase in additions.size():
			(additions[phase] as Node3D).visible = active and phase < funded

func chorus_party_ids() -> Array:
	var ids: Array = [player.class_id]
	for a in allies:
		if a.recruited and a.alive:
			ids.append(a.class_id)
	return ids

func chorus_remaining() -> int:
	return chorus_foes.filter(func(e): return is_instance_valid(e) and e.alive).size()

func chorus_prompt(id: String) -> String:
	if not ChorusEncounter.eligible(flags, id):
		return ""
	if chorus_active != "" and chorus_active != id:
		return "A Chorus is underway elsewhere"
	if chorus_active == id:
		if chorus_remaining() > 0:
			return "Clear the Discords (%d remaining)" % chorus_remaining()
		return "[E]  Answer the Chorus (%d/%d)" % [chorus_phase + 1, ChorusEncounter.MAX_WAVES]
	return "[E]  Begin the Chorus encounter"

func chorus_advance(id: String) -> bool:
	if not ChorusEncounter.eligible(flags, id) or (chorus_active != "" and chorus_active != id):
		return false
	if chorus_active == "":
		chorus_active = id
		chorus_phase = -1
	if chorus_remaining() > 0:
		hud.toast("Quiet the Discords before answering.")
		return true
	# Remove finished event enemies so repeated encounters do not accumulate nodes.
	for e in chorus_foes:
		if is_instance_valid(e):
			enemies.erase(e)
			if target == e:
				target = null
			e.queue_free()
	chorus_foes.clear()
	chorus_phase += 1
	if chorus_phase >= ChorusEncounter.MAX_WAVES:
		var result: Dictionary = ChorusEncounter.completion(flags, id, chorus_party_ids())
		add_resonance(Heritage.SITES[id].zone, int(result.resonance))
		player.gain_xp(int(result.xp))
		hud.banner("Chorus complete", "%d XP  +%d resonance" % [int(result.xp), int(result.resonance)])
		sfx.play("bell")
		chorus_active = ""
		chorus_phase = -1
		chorus_foes.clear()
		save_game()
		return true
	chorus_foes.clear()
	var at: Vector3 = Heritage.SITES[id].at
	var kinds: Array = ChorusEncounter.WAVE_KINDS
	var number: int = ChorusEncounter.wave_count(chorus_phase, party_count())
	for n in number:
		var angle: float = float(n) * TAU / float(number)
		var offset := Vector3(cos(angle) * 4.2, 0, sin(angle) * 4.2)
		var foe := _spawn(kinds[chorus_phase], at + offset, maxi(2, ZONE_LEVEL.get(Heritage.SITES[id].zone, 2)))
		foe.title = "Chorus Discord " + foe.title
		foe.set_meta("chorus_event", true)
		foe.respawn = 1e9
		chorus_foes.append(foe)
	sfx.play("bell")
	hud.banner(ChorusEncounter.WAVE_NAMES[chorus_phase], "Quiet %d Discords, then return to the monument" % number)
	return true

func community_gathering(id: String) -> bool:
	if not Community.ready(flags, id) or Community.tier(flags, id) < Community.MAX_TIER:
		return false
	if chorus_active != "":
		hud.toast("Finish the active Chorus encounter first.")
		return false
	var result: Dictionary = Community.contribute(flags, id)
	if result.is_empty():
		hud.toast("The gathering needs %d %s" % [Community.cost(flags, id), Items.ITEMS[Community.material(id)].name])
		return false
	add_resonance(Heritage.SITES[id].zone, int(result.resonance))
	player.gain_xp(int(result.xp))
	hud.banner("Community Chorus", "The neighbors gather.  +%d XP" % int(result.xp))
	sfx.play("bell")
	save_game()
	return true

func chorus_cancel() -> void:
	if chorus_active == "":
		return
	for e in chorus_foes:
		if is_instance_valid(e):
			enemies.erase(e)
			e.queue_free()
	chorus_foes.clear()
	chorus_active = ""
	chorus_phase = -1

func heritage_prompt() -> String:
	var id: String = Heritage.site_at(player.global_position)
	if id == "":
		return ""
	var state: String = Heritage.site_state(flags, id)
	var data: Dictionary = Heritage.SITES[id]
	if state == "Unknown":
		return "[E]  Examine " + data.name
	if state == "Restored":
		if Community.tier(flags, id) == Community.MAX_TIER:
			return chorus_prompt(id)
		var stage: int = Community.tier(flags, id)
		var cost: int = Community.cost(flags, id)
		var item: String = Items.ITEMS[Community.material(id)].name
		return "[E]  %s (%d %s)" % ["Host a Community Chorus" if stage == Community.MAX_TIER else "Build local community works", cost, item]
	return "[E]  Restore %s (%d %s)" % [data.name, data.count, Items.ITEMS[data.material].name]

func interact_heritage() -> bool:
	var id: String = Heritage.site_at(player.global_position)
	if id == "":
		return false
	var data: Dictionary = Heritage.SITES[id]
	var state: String = Heritage.site_state(flags, id)
	if state == "Unknown":
		flags.inspected_sites.append(id)
		discover_region(data.zone)
		hud.show_dialog(data.name, data.record)
		sfx.play("quest")
		update_heritage()
		save_game()
	elif state == "Discovered":
		if Heritage.restore(flags, id):
			add_resonance(data.zone, 20)
			player.gain_xp(125)
			hud.banner(data.name + " restored", "The local song settles.  +125 XP")
			combat.ring(data.at, 2.2, data.color)
			sfx.play("bell")
			update_heritage()
			save_game()
		else:
			hud.toast("Needs %d %s to repair" % [data.count, Items.ITEMS[data.material].name])
	else:
		if Community.tier(flags, id) == Community.MAX_TIER:
			return chorus_advance(id)
		var progress: Dictionary = Community.contribute(flags, id)
		if progress.is_empty():
			hud.toast("Community needs %d %s" % [Community.cost(flags, id), Items.ITEMS[Community.material(id)].name])
		else:
			add_resonance(data.zone, int(progress.resonance))
			player.gain_xp(int(progress.xp))
			sfx.play("bell")
			combat.ring(data.at, 2.2, data.color)
			hud.banner(str(progress.title), "+%d XP  -  neighbors join the song" % int(progress.xp))
			update_heritage()
			save_game()
	return true

func discover_region(zone: String) -> bool:
	if not Lore.NOTES.has(zone) or zone in flags.discovered_regions:
		return false
	flags.discovered_regions.append(zone)
	sfx.play("quest")
	hud.banner("New region: %s" % zone, "A field note was added to your journal (J)")
	save_game()
	return true

func record_testimony(id: String) -> bool:
	if not Lore.VOICES.has(id) or id in flags.testimonies:
		return false
	flags.testimonies.append(id)
	sfx.play("quest")
	hud.toast("An oral history was recorded in your journal")
	save_game()
	return true

## Chapter IV/V module neighbours (refuge / Outer Watch / Windgrass)
## converse through ch4_ch5_depth: first talk records their oral
## history, later talks carry after-gated follow-up errands. Solo only;
## shared sessions keep presentation-only speech. Returns extra
## dialogue to append to the neighbour's own line.
func ch45_talk_line(source_id: String) -> String:
	if is_instance_valid(shared_presence) and (shared_presence.connected or shared_presence.connecting or shared_presence.home_active()):
		return ""
	var depth = preload("res://scripts/ch4_ch5_depth.gd")
	if depth.voice_for(source_id) == "":
		return ""
	var before: Dictionary = flags.duplicate(true)
	var result: Dictionary = depth.converse(flags, source_id)
	if result.changed:
		if not save_game():
			flags = before
			hud.toast("The conversation could not be saved.")
			return ""
		if result.testimony:
			sfx.play("quest")
			hud.toast("An oral history was recorded in your journal")
	return str(result.line)

func add_resonance(zone: String, amount: int) -> void:
	if amount <= 0 or not Lore.NOTES.has(zone):
		return
	var old: int = Lore.resonance(flags, zone)
	var now: int = mini(100, old + amount)
	if now == old:
		return
	flags.regional_resonance[zone] = now
	if Lore.resonance_state(old) != Lore.resonance_state(now):
		hud.toast("%s is now %s" % [zone, Lore.resonance_state(now)])
	save_game()

## Small non-colliding, discoverable environmental records in the sky kingdom.
func _sky_secret_marker(id: String) -> Node3D:
	var site: Dictionary = SkySecrets.SITES[id]
	var node := Node3D.new()
	node.position = site.at
	world.add_child(node)
	var bulb := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.32
	mesh.height = 0.64
	mesh.radial_segments = 12
	mesh.rings = 6
	bulb.mesh = mesh
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bulb.position.y = 0.6
	bulb.material_override = combat.glow(Color("9ce9e0"), 0.8)
	node.add_child(bulb)
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.4
	torus.outer_radius = 0.54
	torus.rings = 24
	torus.ring_segments = 6
	rim.mesh = torus
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rim.position.y = 0.15
	rim.material_override = combat.glow(Color("ffe5a2"), 0.7)
	node.add_child(rim)
	var label := Label3D.new()
	label.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	label.text = "?"
	label.position.y = 1.65
	label.font_size = 65
	label.pixel_size = 0.006
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("fff0c5")
	label.visibility_range_end = 58.0
	label.visibility_range_end_margin = 6.0
	node.add_child(label)
	return node

## Discover once; recording a disputed memory never resolves the Tree's history.
func collect_sky_secret() -> bool:
	var id: String = SkySecrets.nearby(player.global_position, flags)
	if id == "":
		return false
	var record: Dictionary = SkySecrets.discover(flags, id)
	if record.is_empty():
		return false
	Items.add(flags, record.item, 1)
	player.gain_xp(int(record.xp))
	sfx.play("quest")
	hud.show_dialog(record.name, record.record + "\n\nFound: " + Items.ITEMS[record.item].name + "  |  +%d XP\nRecorded in Field Notes." % int(record.xp))
	if sky_secret_nodes.has(id):
		sky_secret_nodes[id].visible = false
	save_game()
	return true

## Reusable small, non-colliding story marker for optional clues and gatherings.
func _story_marker(position: Vector3, color: Color, symbol: String) -> Node3D:
	var node := Node3D.new()
	node.position = position
	world.add_child(node)
	var pedestal := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.3
	cylinder.bottom_radius = 0.43
	cylinder.height = 0.32
	cylinder.radial_segments = 12
	pedestal.mesh = cylinder
	pedestal.position.y = 0.15
	pedestal.material_override = combat.glow(color.darkened(0.35), 0.35)
	node.add_child(pedestal)
	var lamp := MeshInstance3D.new()
	# Default SphereMesh is 64x32 = 4224 prims for a 0.5 m lamp,
	# shadow-casting (census top caster at village). 12x6 glow
	# lamp, no shadow: identical read, ~4k prims/marker saved.
	var sphere := SphereMesh.new()
	sphere.radius = 0.25
	sphere.height = 0.5
	sphere.radial_segments = 12
	sphere.rings = 6
	lamp.mesh = sphere
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.position.y = 0.52
	lamp.material_override = combat.glow(color, 0.75)
	node.add_child(lamp)
	var sign := Label3D.new()
	sign.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	sign.text = symbol
	sign.position.y = 1.25
	sign.font_size = 48
	sign.pixel_size = 0.007
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.modulate = Color("fff1c8")
	node.add_child(sign)
	# The image symbol sits in front of the monument; the Label3D remains as
	# a stable semantic/state child for saved clue trails and older tests.
	var kind := "care" if symbol == "+" else ("lore" if symbol == "?" or symbol == "*" else "quest")
	var icon_path := "res://art/storybook/marker_%s.png" % kind
	if ResourceLoader.exists(icon_path, "Texture2D"):
		var glyph := Sprite3D.new()
		glyph.name = "InkedMarker"
		glyph.texture = load(icon_path)
		glyph.pixel_size = 0.025
		glyph.position.y = 1.16
		glyph.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		glyph.shaded = false
		glyph.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		# Opt 2026-12-19: named glyph is exempt from cull_unmerged, so it
		# drew (and cast a quad shadow) map-wide — 7 far surfaces/spot.
		# Same 58+6 range as the pedestal/lamp/label beside it.
		glyph.visibility_range_end = 58.0
		glyph.visibility_range_end_margin = 6.0
		glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(glyph)
		sign.visible = false
	return node

## A modest visible keepsake for each village gathering, up to three ribbons.
## These never obstruct a road and are rebuilt from the saved event counts.
func _install_gathering_scenery(root: Node3D) -> void:
	for stage in 3:
		var flag := MeshInstance3D.new()
		flag.name = "Celebration_%d" % (stage + 1)
		var cloth := BoxMesh.new()
		cloth.size = Vector3(0.44, 0.16, 0.055)
		flag.mesh = cloth
		flag.position = Vector3(-0.8 + stage * 0.8, 1.65 + stage % 2 * 0.25, -0.2)
		flag.material_override = combat.glow([Color("a7e5d3"), Color("f4c9e0"), Color("d0c0f9")][stage], 0.35)
		root.add_child(flag)

## Clue trails are discovered in order. One-time personal history and materials;
## festivals are repeatable only by spending normal inventory materials.
func interact_world_moment() -> bool:
	if WorldMoments.near_marsh_care(player.global_position, flags):
		var activity: Dictionary = WorldMoments.MARSH_CARE
		if WorldMoments.marsh_care_count(flags) >= int(activity.stages):
			hud.show_dialog(activity.name, "The crossing markers are restored. Orra and Hesh continue checking them together. No further materials are needed.")
			return true
		if not WorldMoments.marsh_care_available(flags):
			hud.show_dialog(activity.name, "Bring 1 Bark and 1 Mist Drop for each repair. Participation is optional.")
			return true
		var completed: Dictionary = WorldMoments.contribute_marsh_care(flags)
		if completed.is_empty():
			return false
		player.gain_xp(int(completed.xp))
		add_resonance(completed.zone, int(completed.resonance))
		update_world()
		sfx.play("quest")
		hud.show_dialog(completed.name, completed.record + "\n\n+%d XP, +%d regional resonance. Repairs: %d/%d" % [int(completed.xp), int(completed.resonance), WorldMoments.marsh_care_count(flags), int(completed.stages)])
		save_game()
		return true
	if WorldMoments.near_crossing(player.global_position, flags):
		var inspection: Dictionary = WorldMoments.check_crossing(flags)
		if inspection.is_empty():
			return false
		player.gain_xp(int(inspection.xp))
		sfx.play("quest")
		hud.show_dialog(inspection.name, inspection.record + "\n\n+%d XP. Recorded in Field Notes." % int(inspection.xp))
		update_world()
		save_game()
		return true
	if WorldMoments.near_marsh_reply(player.global_position, flags):
		var letter: Dictionary = WorldMoments.claim_marsh_reply(flags)
		if letter.is_empty():
			return false
		Items.add(flags, letter.item, 1)
		player.gain_xp(int(letter.xp))
		sfx.play("quest")
		hud.show_dialog(letter.name, letter.record + "\n\nRecovered: %s  |  +%d XP\nRecorded in Field Notes." % [Items.ITEMS[letter.item].name, int(letter.xp)])
		update_world()
		save_game()
		return true
	if WorldMoments.near_marsh_record(player.global_position, flags):
		var record: Dictionary = WorldMoments.claim_marsh_record(flags)
		if record.is_empty():
			return false
		Items.add(flags, record.item, 1)
		player.gain_xp(int(record.xp))
		sfx.play("quest")
		hud.show_dialog(record.name, record.record + "\n\nRecovered: %s  |  +%d XP\nRecorded in Field Notes." % [Items.ITEMS[record.item].name, int(record.xp)])
		update_world()
		save_game()
		return true
	var fragment: Array = WorldMoments.near_clue(player.global_position, flags)
	if not fragment.is_empty():
		var region: String = fragment[0]
		var index: int = int(fragment[1])
		var found: Dictionary = WorldMoments.take_clue(flags, region, index)
		if found.is_empty():
			return false
		Items.add(flags, found.item, 1)
		player.gain_xp(25)
		sfx.play("quest")
		hud.show_dialog(found.name, found.record + "\n\nRecovered: %s  |  +25 XP\nRecorded in Field Notes." % Items.ITEMS[found.item].name)
		update_world()
		save_game()
		return true
	var remembered: String = WorldMoments.near_recollection(player.global_position, flags)
	if remembered != "":
		var reflection: Dictionary = WorldMoments.recollection(remembered, flags)
		if reflection.is_empty():
			return false
		hud.show_dialog(reflection.title, reflection.record + "\n\nA recovered testimony. No new reward.")
		return true
	var field: String = WorldMoments.near_fieldwork(player.global_position, flags)
	if field != "":
		var care: Dictionary = WorldMoments.FIELDWORK[field]
		if not WorldMoments.fieldwork_available(flags, field):
			hud.show_dialog(care.name, "Bring %d %s to care for this recovered trail." % [int(care.cost), Items.ITEMS[care.item].name])
			return true
		var result: Dictionary = WorldMoments.contribute_fieldwork(flags, field)
		if result.is_empty():
			return false
		player.gain_xp(int(result.xp))
		add_resonance(result.zone, int(result.resonance))
		update_world()
		sfx.play("quest")
		hud.show_dialog(result.name, result.record + "\n\n+%d XP, +%d regional resonance. Contributions: %d" % [int(result.xp), int(result.resonance), WorldMoments.fieldwork_count(flags, field)])
		save_game()
		return true
	var id: String = WorldMoments.near_event(player.global_position)
	if id == "":
		return false
	var event: Dictionary = WorldMoments.EVENTS[id]
	if not WorldMoments.event_available(flags, id):
		hud.show_dialog(event.name, "The gathering needs %d %s. Bring materials and join when ready." % [int(event.cost), Items.ITEMS[event.item].name])
		return true
	var result: Dictionary = WorldMoments.hold_event(flags, id)
	if result.is_empty():
		return false
	player.gain_xp(int(result.xp))
	add_resonance(result.zone, int(result.resonance))
	update_world()
	sfx.play("quest")
	hud.show_dialog(result.name, result.record + "\n\n+%d XP, +%d regional resonance. Gatherings hosted: %d" % [
		int(result.xp), int(result.resonance), WorldMoments.event_count(flags, id)])
	save_game()
	return true
