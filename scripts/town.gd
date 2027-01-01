extends Node
## Townsfolk, quests, loot, shops, crafting and consumables.

const Chain := preload("res://scripts/story_chain.gd")
const Data := preload("res://scripts/data.gd")
const LabelCull := preload("res://scripts/label_cull.gd")
const LootGuide := preload("res://scripts/loot_guide.gd")
const Items := preload("res://scripts/items.gd")
const Hero := preload("res://scripts/hero.gd")
const Unit := preload("res://scripts/unit.gd")
const WorldMoments := preload("res://scripts/world_moments.gd")
const M24 := preload("res://scripts/m24_finale.gd")
const LivingWorld := preload("res://scripts/living_world.gd")
const QuestProgress := preload("res://scripts/quest_progress_line.gd")
const Rooms := preload("res://scripts/interiors.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")

const REACH := 2.1
## Local walks use short hand-checked paths inside the gates. Fixed service NPCs
## stay where players expect to find them; roamers have different paces and rests.
const WALKS := {
	# Short local walks for scholars on the open Larkglass deck.
	"sky-royal-ceris":{"speed":.56,"start":2.4,"rests":[3.0,2.6,3.1],"points":[Vector3(278,0,-145.1),Vector3(277,0,-145.1)]},
	"sky-silkwind-mira":{"speed":.48,"start":1.7,"rests":[3.1,2.6,3.2],"points":[Vector3(291,0,-145.8),Vector3(291.2,0,-147.0)]},
	"sky-festival-luma":{"speed":.46,"start":1.6,"rests":[3.4,2.6,3.2],"points":[Vector3(265.6,0,-136.0),Vector3(266,0,-135.4)]},
	"sky-harbor-soren":{"speed":.66,"start":1.6,"rests":[2.5,3.0,2.2],"points":[Vector3(240,0,-145.5),Vector3(240,0,-147.0)]},
	"sky-harbor-elara":{"speed":.52,"start":2.8,"rests":[3.1,2.8,2.6],"points":[Vector3(252,0,-145.5),Vector3(252,0,-147.0)]},
	"sky-aerie-maris":{"speed":.55,"start":1.1,"rests":[3.0,2.5,3.0],"points":[Vector3(217,0,-145.2),Vector3(217,0,-146.6)]},
	"sky-exchange-nella":{"speed":.50,"start":2.2,"rests":[3.4,2.8,2.6],"points":[Vector3(223,0,-128.9),Vector3(223,0,-130.2)]},
	"sky-othriel":{"speed":.62,"start":1.4,"rests":[3.2,2.4,2.8],"points":[Vector3(152,0,-175),Vector3(152,0,-176.4)]},
	"sky-lyssara":{"speed":.49,"start":3.1,"rests":[4.0,2.5,3.6],"points":[Vector3(164,0,-175),Vector3(164,0,-176.2)]},
	"sky-rune":{"speed":.58,"start":2.2,"rests":[2.6,3.0,2.0],"points":[Vector3(158,0,-170.6),Vector3(159.2,0,-171.5)]},
	"sky-caelum":{"speed":.78,"start":1.0,"rests":[1.7,2.4,2.2],"points":[Vector3(157.4,0,-164.5),Vector3(159,0,-164.5)]},
	"silverwind-gardener":{"speed":.65,"start":1.1,"rests":[2.0,2.8,1.5],"points":[Vector3(126,0,-172),Vector3(126,0,-174)]},
	"silverwind-pilot":{"speed":.8,"start":2.0,"rests":[1.7,2.5,1.8],"points":[Vector3(131,0,-168),Vector3(131,0,-166)]},
	"sunleaf-apprentice": {"speed":.72,"start":1.2,"rests":[2.1,2.4,1.8],"points":[Vector3(-13.5,0,-5.8),Vector3(-15,0,-5.8)]},
	"quay-scribe": {"speed":.62,"start":2.0,"rests":[2.8,2.1,1.9],"points":[Vector3(38.5,0,-168.8),Vector3(40,0,-168.8)]},
	"reedwatch-runner": {"speed":.83,"start":1.7,"rests":[1.8,2.7,2.2],"points":[Vector3(136.6,0,-41.8),Vector3(135,0,-41.8)]},
	"seedbank-apprentice": {"speed":.68,"start":2.2,"rests":[2.5,2.0,2.8],"points":[Vector3(139.5,0,34.5),Vector3(137.5,0,34.5)]},
	"market-runner": {
		"speed": 1.15, "start": 0.35, "rests": [0.8, 1.8, 0.7, 1.4],
		"points": [Vector3(-5.35, 0, 2.0), Vector3(-5.35, 0, 3.10), Vector3(-3.10, 0, 3.10)]
	},
	"lantern-keeper": {
		"speed": 0.92, "start": 2.1, "rests": [1.6, 2.7, 1.4, 2.3],
		"points": [Vector3(4.65, 0, 1.4), Vector3(4.45, 0, 2.55), Vector3(2.55, 0, 2.25)]
	},
	"street-gardener": {
		"speed": 0.81, "start": 1.45, "rests": [2.6, 3.4, 1.7, 1.9],
		"points": [Vector3(-9.5, 0, 1.9), Vector3(-9.8, 0, 3.4), Vector3(-7.5, 0, 3.7)]
	},
	# Cloudgrove's newest residents keep short, predictable walks on their
	# own connected island. They stop in place for player interactions.
	"luma": {"speed": 0.72, "start": 1.1, "rests": [2.5, 2.1, 2.9],
		"points": [Vector3(-24.0, 0, -169.0), Vector3(-22.0, 0, -168.0)]},
	"bellin": {"speed": 0.69, "start": 2.2, "rests": [2.0, 3.0, 1.8],
		"points": [Vector3(81.0, 0, -169.0), Vector3(85.0, 0, -171.0)]},
	"finch": {"speed": 0.84, "start": 1.7, "rests": [1.7, 2.1, 2.9],
		"points": [Vector3(35.0, 0, -138.0), Vector3(32.0, 0, -139.0)]},
	"aster": {"speed": 0.61, "start": 3.4, "rests": [3.0, 2.6, 2.2],
		"points": [Vector3(25.0, 0, -215.0), Vector3(32.0, 0, -215.0)]},
	"mira": {"speed": 0.66, "start": 1.6, "rests": [2.8, 1.9, 2.5],
		"points": [Vector3(103.0, 0, -169.0), Vector3(105.0, 0, -172.0)]},
}

const NAME_REACH := 9.0       ## metres; name tags fade out over the last 3
const MARK_REACH := 16.0
var game: Node
var sprites := {}
var names := {}
var marks := {}
var walks := {}
var use_cd := 0.0
## Wave 68: last sold batch {id, n, total} for vendor buyback.
## Session-only (never saved): a misclicked Sell/All can be undone at
## the exact sell proceeds until another sale replaces the batch.
var last_sold := {}
## Last announced bring-quest progress per quest id (Wave 48 watcher).
var bring_seen := {}
var distant_elapsed:=0.0
var finale_light: OmniLight3D
var finale_sign: Label3D
var finale_beacon: Node3D
# The catalogue is authored const data. Keep only its insertion-ordered giver
# index; quest eligibility and marker progress are still evaluated on live flags.
static var _quests_by_giver: Dictionary = {}

static func _index_quest_givers() -> void:
	if not _quests_by_giver.is_empty():
		return
	for q in Items.QUESTS:
		var giver: String = Items.QUESTS[q].giver
		if not _quests_by_giver.has(giver):
			_quests_by_giver[giver] = []
		_quests_by_giver[giver].append(q)

## Sky sheet atlases stream with the far lands. Interior coordinates are
## 30 m apart while the visual radius is 40 m: a legitimate Sunleaf Tailor
## visit (x630) is near Eris and Tavian in two DIFFERENT sky interiors.
## Never resolve their art or expose them from the wrong room or before
## the verified far pack is mounted. Do not change authored positions.
func _sky_actor_here(sheet:String, at:Vector3, actor_at:Vector3, room:String)->bool:
	if not sheet.begins_with("sky:"):return true
	var pack:Node=game.world.get("later_pack")
	if pack!=null and not pack.mounted:return false
	var actor_room:=Rooms.at(actor_at)
	if actor_room!=room:return false
	return room!="" or Cloud.holds(at)

func setup(g: Node) -> void:
	game = g
	var player_at:Vector3=game.player.position
	var player_room:=Rooms.at(player_at)
	for id in Items.NPCS:
		var n: Dictionary = Items.NPCS[id]
		if n.has("prop"):
			# Draw-call ratchet (opt 2026-12-19 02:45): raw GLB
			# instances were 95 unculled surfaces (stall 30 x2);
			# world._prop joins per material and culls 58+6.
			game.world._prop(load("res://art/models/%s.glb" % n.prop) as PackedScene, n.prop_at)
			var size := Vector3(2.1, 1, 0.9) if n.prop in ["stall", "forge"] else Vector3(1.1, 1, 0.9)
			game.world._collider(n.prop_at + Vector3(0, 0.5, 0), size)
			game.world._light(n.prop_at + Vector3(0, 1.4, 0.9), Color("ffc070"), 0.9, 3.5, false)
		if n.sheet != "":
			var s := Sprite3D.new()
			Unit.setup_sprite(s, Hero.sheet_frame(n.sheet, 0, 0) if n.at.distance_squared_to(player_at)<1600.0 and _sky_actor_here(n.sheet,player_at,n.at,player_room) else null)
			s.pixel_size = Hero.PIXEL
			s.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
			s.position = n.at
			s.modulate = n.get("tint", Color.WHITE)
			game.world.add_child(s)
			sprites[id] = s
		var high := 2.35 if n.sheet != "" else 2.6
		names[id] = _label(n.at + Vector3(0, high - 0.25, 0), "%s\n<%s>" % [n.name, n.title], Color("c8ffd0"), 32)
		marks[id] = _label(n.at + Vector3(0, high + 0.35, 0), "", Color("ffd84a"), 90)
		var available: bool = WorldMoments.marsh_npc_available(game.flags, id) and _sky_actor_here(n.sheet,player_at,n.at,player_room)
		if sprites.has(id):
			sprites[id].visible = available
		names[id].add_to_group("nameplate") # wave 79: Alt+V sweep (marks stay)
		names[id].visible = available and LabelCull.plates_shown
		marks[id].visible = available
		if WALKS.has(id) and sprites.has(id):
			var route: Dictionary = WALKS[id]
			var points: Array = [n.at]
			points.append_array(route.points)
			walks[id] = {"points": points, "next": 1, "rest": route.start, "dir": 0}
	# Persistent local consequence, not a repaired Great Bell or new lore entity.
	finale_light = OmniLight3D.new()
	finale_light.light_color = Color("ffe6a2")
	finale_light.light_energy = 1.2
	finale_light.omni_range = 6.0
	# Lite hides the holder by distance; the story still shows or hides the light.
	var finale_holder := Node3D.new()
	finale_holder.position = Vector3(4.7, 2.2, 2.7)
	finale_holder.add_child(finale_light)
	game.world.tune_light(finale_light, finale_holder)
	game.world.add_child(finale_holder)
	finale_beacon = _finale_beacon()
	game.world.add_child(finale_beacon)
	finale_sign = _label(Vector3(4.7, 2.48, 2.7), "SAFE LANTERN CROSSING", Color("fbe7b5"), 30)
	finale_light.visible = M24.complete(game.flags)
	finale_sign.visible = M24.complete(game.flags)
	finale_beacon.visible = M24.complete(game.flags)

## A small permanent passage brace, built from collision-free wooden geometry.
func _finale_beacon() -> Node3D:
	var frame := Node3D.new()
	frame.position = Vector3(4.7, 0.0, 2.7)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("78533b")
	wood.roughness = 0.86
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color("c89e5f")
	trim.roughness = 0.79
	for part in [
		[Vector3(-0.62, 0.75, 0), Vector3(0.14, 1.5, 0.16), wood],
		[Vector3(0.62, 0.75, 0), Vector3(0.14, 1.5, 0.16), wood],
		[Vector3(0, 1.57, 0), Vector3(1.38, 0.16, 0.22), wood],
		[Vector3(0, 1.54, -0.13), Vector3(1.17, 0.075, 0.06), trim],
	]:
		var post := MeshInstance3D.new()
		var block := BoxMesh.new()
		block.size = part[1]
		post.mesh = block
		post.material_override = part[2]
		post.position = part[0]
		frame.add_child(post)
	return frame

func _label(at: Vector3, text: String, color: Color, size: int) -> Label3D:
	var l := Label3D.new()
	l.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	l.text = text
	l.modulate = color
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = size
	l.outline_size = 12
	l.pixel_size = 0.0055
	l.position = at
	# Draw ratchet 2026-12-19: NPC name/mark labels drew map-wide.
	# 58 m + 6 m fade like signs (enemy plates cull at 40 m; quest
	# marks stay readable a little farther).
	l.visibility_range_end = 58.0
	l.visibility_range_end_margin = 6.0
	game.world.add_child(l)
	return l

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	use_cd = maxf(0.0, use_cd - delta)
	if is_instance_valid(finale_light):
		finale_light.visible = M24.complete(game.flags)
	if is_instance_valid(finale_sign):
		finale_sign.visible = M24.complete(game.flags)
	if is_instance_valid(finale_beacon):
		finale_beacon.visible = M24.complete(game.flags)
	var frame := int(Time.get_ticks_msec() / 330)
	var walk_frame := 4 + int(Time.get_ticks_msec() / 110) % 6
	var player_at: Vector3 = game.player.global_position
	var player_room:=Rooms.at(player_at)
	var windows: Node = game.hud.windows
	distant_elapsed+=delta
	var refresh_distant:=distant_elapsed>=0.25
	var distant_dt:=distant_elapsed
	if refresh_distant:
		distant_elapsed=0.0
	for id in sprites:
		var available: bool = WorldMoments.marsh_npc_available(game.flags, id)
		var actor: Sprite3D = sprites[id]
		var actor_dist_sq: float=actor.global_position.distance_squared_to(player_at)
		Unit.apply_shadow_profile(actor, actor_dist_sq)
		var close: bool=actor_dist_sq<1600.0 and _sky_actor_here(Items.NPCS[id].sheet,player_at,actor.global_position,player_room)
		var show_actor: bool=available and close
		actor.visible=show_actor
		# Name tags only appear when you are close, and fade in, so the village stays readable.
		var reach := sqrt(actor.global_position.distance_squared_to(player_at))
		names[id].visible = LabelCull.plates_shown and show_actor and reach < NAME_REACH
		names[id].modulate.a = clampf((NAME_REACH - reach) / 3.0, 0.0, 1.0)
		marks[id].visible = show_actor and reach < MARK_REACH
		if not available:
			continue
		if not close:
			if actor.texture!=null:
				actor.texture=null
			if refresh_distant and game.started and walks.has(id):
				_walk_step(id,actor,minf(distant_dt,0.5),false)
				names[id].global_position=actor.global_position+Vector3(0,2.1,0)
				marks[id].global_position=actor.global_position+Vector3(0,2.7,0)
			continue
		var step := Vector3.ZERO
		if game.started and walks.has(id):
			var speaking: bool = windows.visible and windows.npc == id
			step = _walk_step(id, actor, delta, speaking)
		var to := player_at - actor.global_position
		var face := 0
		if step.length_squared() > 0.000001:
			face = Pixel.dir_from(Vector2(step.x, step.z))
			walks[id].dir = face
		elif to.length_squared() < 12.25:
			face = Pixel.dir_from(Vector2(to.x, to.z))
		elif walks.has(id):
			face = walks[id].dir
		var col: int = walk_frame if step.length_squared() > 0.000001 else (frame + id.length()) % 4
		actor.texture = Hero.sheet_frame(Items.NPCS[id].sheet, face, col)
		if walks.has(id):
			names[id].global_position = actor.global_position + Vector3(0, 2.1, 0)
			marks[id].global_position = actor.global_position + Vector3(0, 2.7, 0)
	for id in marks:
		if marks[id].visible:
			var quest := quest_of(id)
			marks[id].text = _marker_for_quest(quest)
			# Gold calls for the main story; side asks use the map's silver-green.
			marks[id].modulate = Color("ffd84a") if quest in Chain.MAIN_QUESTS else Color("c4ecc0")
			# Wave 42: most NPCs have no mark; an empty Label3D
			# still submits a draw. Next frame re-shows via show_actor.
			marks[id].visible = not marks[id].text.is_empty()

## The route stops in place while the player is reading, trading or crafting with its actor.
func _walk_step(id: String, actor: Sprite3D, delta: float, speaking: bool) -> Vector3:
	if speaking:
		return Vector3.ZERO
	var state: Dictionary = walks[id]
	if state.rest > 0.0:
		state.rest = maxf(0.0, state.rest - delta)
		return Vector3.ZERO
	var dest: Vector3 = state.points[state.next]
	var before := actor.global_position
	actor.global_position = before.move_toward(dest, float(WALKS[id].speed) * delta)
	if actor.global_position.distance_squared_to(dest) < 0.0001:
		state.rest = WALKS[id].rests[state.next]
		state.next = (state.next + 1) % state.points.size()
	return actor.global_position - before

## Search/interaction and the panel's walk-away check share the actor's actual position.
func npc_position(id: String) -> Vector3:
	if sprites.has(id):
		return sprites[id].global_position
	return Items.NPCS[id].at if Items.NPCS.has(id) else Vector3.ZERO

## "?" when something can be handed in, "!" when there is a new quest.
func marker(npc: String) -> String:
	return _marker_for_quest(quest_of(npc))

func _marker_for_quest(q: String) -> String:
	if q == "":
		return ""
	if not game.flags.quests.has(q):
		return "!"
	return "?" if can_finish(q) else ""

func nearby() -> String:
	var at: Vector3 = game.player.global_position
	var player_room:=Rooms.at(at)
	var best := ""
	var nearest := REACH * REACH
	for id in Items.NPCS:
		# Read the actual actor transform every time (walks and same-frame
		# edits stay live). Absent sprites use the authored position, as
		# npc_position does. Only invalid entries need the old gated order.
		var actor: Variant = sprites.get(id)
		var position: Vector3
		if is_instance_valid(actor):
			position = actor.global_position
		elif not sprites.has(id):
			position = Items.NPCS[id].at
		else:
			if not WorldMoments.marsh_npc_available(game.flags, id):
				continue
			position = npc_position(id)
		var dist := at.distance_squared_to(position)
		# Availability only reads flags. A farther candidate cannot win,
		# so avoid that catalogue/quest lookup unless it could be nearest.
		# Strict reach and dictionary order leave ties with the first ID.
		if dist < nearest and WorldMoments.marsh_npc_available(game.flags, id) and _sky_actor_here(Items.NPCS[id].sheet,at,position,player_room):
			nearest = dist
			best = id
	return best

func prompt() -> String:
	var id := nearby()
	if id == "":
		return ""
	return "[E]  Read the notice board" if id == "board" else "[E]  Talk to %s" % Items.NPCS[id].name

func interact() -> bool:
	var id := nearby()
	if id == "":
		return false
	game.sfx.play("ui_interact")
	game.hud.windows.talk(id)
	return true

# ---------- quests ----------

## The quest this NPC is currently offering or waiting on, or "".
func quest_of(npc: String) -> String:
	if npc == "board":
		return "bounty"
	if npc == "ilex" and WorldMoments.clue_count(game.flags, "amber") < 3:
		return ""
	if npc == "neri" and WorldMoments.clue_count(game.flags, "glasswater") < 3:
		return ""
	if npc == "cinder" and WorldMoments.clue_count(game.flags, "emberdeep") < 3:
		return ""
	if npc == "lyra" and WorldMoments.clue_count(game.flags, "starfall") < 3:
		return ""
	if npc == "nima" and WorldMoments.clue_count(game.flags, "silent_root") < 3:
		return ""
	_index_quest_givers()
	if not _quests_by_giver.has(npc):
		return ""
	for q in _quests_by_giver[npc]:
		if str(q).begins_with("m24_") and not M24.unlocked(game.flags):
			continue
		if not game.flags.quests.get(q, {}).get("done", false) \
				and Items.QUESTS[q].get("after", []).all(func(p): return game.flags.quests.get(p, {}).get("done", false)):
			return q
	return ""

func quest_data(q: String) -> Dictionary:
	if q == "bounty":
		return Items.BOUNTIES[int(game.flags.bounty) % Items.BOUNTIES.size()]
	return preload("res://scripts/narrative_copy.gd").quest(q,Items.QUESTS[q])

func progress(q: String) -> int:
	var d := quest_data(q)
	if d.kind == "bring":
		return mini(Items.count(game.flags, d.target), d.count)
	return mini(int(game.flags.quests.get(q, {}).get("n", 0)), d.count)

func objective(q: String) -> String:
	var d := quest_data(q)
	var what: String = "Discords" if d.target == "discord" else (Items.ITEMS[d.target].name if d.kind == "bring" else Data.ENEMIES[d.target].name)
	return "%s %s  %d/%d" % ["Gather" if d.kind == "bring" else "Defeat", what, progress(q), d.count]

func active_quests() -> Array:
	return game.flags.quests.keys().filter(func(q): return not game.flags.quests[q].get("done", false))

func accept(q: String) -> bool:
	if game.flags.quests.has(q):
		return false
	game.flags.quests[q] = {"n": 0, "done": false}
	if q in [M24.FIRST,M24.LAST] and not game.save_game():
		game.flags.quests.erase(q)
		return game._deny("Quest could not be saved. Please try again.")
	game.sfx.play("quest")
	game.say("Quest accepted: %s" % quest_data(q).name)
	# Bring progress counts materials already in the bag, so a player who
	# looted first and talked second may accept at 3/5 — or already ready.
	# Say so now and baseline the watcher so it does not repeat it.
	var d := quest_data(q)
	if d.kind == "bring":
		bring_seen[q] = progress(q)
		var tick: String = QuestProgress.tick(d.name, 0, progress(q), int(d.count), Items.NPCS[d.giver].name if d.has("giver") and Items.NPCS.has(d.giver) else "")
		if tick != "":
			game.say(tick)
			if progress(q) >= int(d.count):
				game.hud.toast(tick)
	if q not in [M24.FIRST,M24.LAST]:game.save_game()
	return true

func can_finish(q: String) -> bool:
	return game.flags.quests.has(q) and not game.flags.quests[q].done and progress(q) >= quest_data(q).count

## Bring-quest progress ticks (Wave 48). Kill quests tick in on_kill, but
## bring progress is just the bag count and materials arrive from loot,
## gathers, shops, crafting, dismantling, rewards and the bank — no single
## gain site to hook. The HUD text poll calls this instead: first sight of
## a quest baselines silently (Continue/load never false-announces), only
## a real increase speaks, and only the ready transition toasts/chimes.
## Display only: no save, economy, balance, or protocol change.
func poll_bring_ticks() -> void:
	var active := active_quests()
	for q in bring_seen.keys():
		if q not in active:
			bring_seen.erase(q)
	for q in active:
		var d := quest_data(q)
		if d.kind != "bring":
			continue
		var n := progress(q)
		if not bring_seen.has(q):
			bring_seen[q] = n
			continue
		var before: int = int(bring_seen[q])
		bring_seen[q] = n
		var tick: String = QuestProgress.tick(d.name, before, n, int(d.count), Items.NPCS[d.giver].name if d.has("giver") and Items.NPCS.has(d.giver) else "")
		if tick != "":
			game.say(tick)
			if n >= int(d.count):
				game.hud.toast(tick)
				game.sfx.play("quest")

## New journey / Continue / class switch: forget baselines so the next
## poll re-baselines against the incoming save instead of announcing it.
func reset_bring_seen() -> void:
	bring_seen.clear()

## The finite campaign crossing is a single durable transaction.
func _finish_crossing(q:String)->bool:
	var d:=quest_data(q)
	var previous:Dictionary=game.flags.duplicate(true)
	var level:int=game.player.level
	var xp:int=game.player.xp
	var next:=preload("res://scripts/skills.gd").advance_xp(level,xp,int(d.xp))
	if d.kind=="bring":Items.add(game.flags,d.target,-d.count)
	game.flags.coins+=d.coins
	for id in d.reward:Items.add(game.flags,id,d.reward[id])
	game.flags.quests[q].done=true
	game.player.level=next.x
	game.player.xp=next.y
	if not game.save_game():
		game.flags=previous
		game.player.level=level
		game.player.xp=xp
		return game._deny("Quest could not be saved. Rewards and materials retained.")
	if next.x>level:
		game.player.refresh_stats()
		game.player.hp=game.player.max_hp
		game.player.mana=game.player.max_mana
		game.on_level_up(false)
	for id in d.reward:game.say("Received %s x%d" % [Items.ITEMS[id].name,d.reward[id]])
	game.sfx.play("level")
	game.hud.banner("Quest complete","%s   +%d Chimes   +%d XP" % [d.name,d.coins,d.xp])
	if q==M24.LAST:
		game.hud.banner("Chimecross Holds","The lantern crossing is safe. The larger Bell remains a mystery.")
		game.say(M24.sky_acknowledgement(game.flags))
	return true

func finish(q: String) -> bool:
	if not can_finish(q):
		return false
	if q in [M24.FIRST,M24.LAST]:return _finish_crossing(q)
	var d := quest_data(q)
	if d.kind == "bring":
		Items.add(game.flags, d.target, -d.count)
	game.flags.coins += d.coins
	for id in d.reward:
		Items.add(game.flags, id, d.reward[id])
		game.say("Received %s x%d" % [Items.ITEMS[id].name, d.reward[id]])
	if q == "bounty":
		game.flags.quests.erase(q)
		game.flags.bounty += 1
	else:
		game.flags.quests[q].done = true
	game.sfx.play("level")
	game.hud.banner("Quest complete", "%s   +%d Chimes   +%d XP" % [d.name, d.coins, d.xp])
	game.player.gain_xp(d.xp)
	if d.has("rep"):
		gain_rep(d.rep)
	if d.has("region"):
		game.add_resonance(d.region, 12)
	if q == M24.LAST:
		game.hud.banner("Chimecross Holds", "The lantern crossing is safe. The larger Bell remains a mystery.")
		game.say(M24.sky_acknowledgement(game.flags))
	game.save_game()
	return true

# ---------- loot ----------

## Standing with Cloudgrove.
func gain_rep(n: int) -> void:
	var Sky = preload("res://scripts/cloudgrove.gd")
	var before: String = Sky.rank(int(game.flags.sky_rep))
	game.flags.sky_rep = int(game.flags.sky_rep) + n
	game.say("Cloudgrove reputation +%d" % n)
	var now: String = Sky.rank(int(game.flags.sky_rep))
	if now != before:
		game.hud.banner(now, "A new standing in Cloudgrove. See the Wardrobe (V).")

## The Regent's question, asked once. It cannot be undone.
func choose_sky(choice: String) -> bool:
	if not choice in ["tie", "free"] or game.flags.sky != "" or not game.flags.quests.get("cg_anchor", {}).get("done", false):
		return false
	game.flags.sky = choice
	gain_rep(100)
	game.update_world()
	game.hud.banner("Cloudgrove re-tied" if choice == "tie" else "Cloudgrove flies free", "Look to the landing" if choice == "tie" else "Look for the new sails")
	game.save_game()
	return true

## A defeat of yours, for party members nearby (world_presence relays it).
signal deed_done(kind: String, discord: bool, aloft: bool)

func on_kill(e: Node) -> void:
	var aloft: bool = preload("res://scripts/cloudgrove.gd").holds(e.global_position) or (game.dungeon.inside() and game.dungeon.id == "undercroft")
	if preload("res://scripts/cloudgrove.gd").holds(e.global_position):
		gain_rep(2)
	deed_done.emit(str(e.kind), bool(e.is_discord()), aloft)
	credit_kill(str(e.kind), bool(e.is_discord()), aloft)
	var coins: int = maxi(1, int(e.xp * 0.25))
	game.flags.coins += coins
	game.float_text(e.global_position + Vector3(0, 1.4, 0), "+%d Chimes" % coins, Color("ffd84a"), 0.8)
	var drop := LootGuide.material(e.kind, e.title.begins_with("Elder "))
	if not drop.is_empty() and (drop.chance >= 1.0 or randf() < drop.chance):
		Items.add(game.flags, drop.id, drop.count)
		game.say("Looted %s x%d" % [Items.ITEMS[drop.id].name, drop.count])
		game.sfx.play("loot")
	var chance := LootGuide.gear_chance(e.kind)
	if chance >= 1.0 or (chance > 0.0 and randf() < chance):
		drop_gear(gear_tier(e.level))

## Quest counters only: no coins or loot. Also used for a party member's
## defeat, so it counts only for quests this player already has open.
func credit_kill(kind: String, discord: bool, aloft: bool) -> void:
	for q in active_quests():
		var d := quest_data(q)
		if d.get("sky", false) and not aloft:
			continue
		if d.kind == "kill" and (kind == d.target or (d.target == "discord" and discord)):
			var n: int = int(game.flags.quests[q].n) + 1
			game.flags.quests[q].n = n
			var giver: String = Items.NPCS[d.giver].name if d.has("giver") and Items.NPCS.has(d.giver) else ""
			var line: String = QuestProgress.line(d.name, n, int(d.count), giver)
			if line != "":
				game.say(line)
				if n == int(d.count):
					game.hud.toast(line)
					game.sfx.play("quest")

## Which tier a foe of this level can leave behind.
static func gear_tier(level: int) -> int:
	return LootGuide.gear_tier(level)

## A piece matching what the player uses, favouring one not yet owned.
func drop_gear(tier := 1) -> String:
	var picks := LootGuide.gear_candidates(game.player.weapon(), game.player.armour(), tier)
	var missing: Array = picks.filter(func(id): return not id in Items.owned(game.flags, Items.ITEMS[id].slot))
	var id: String = (missing if not missing.is_empty() else picks).pick_random()
	Items.add(game.flags, id, 1)
	game.say("Found %s!" % Items.ITEMS[id].name)
	game.hud.banner("Treasure", Items.ITEMS[id].name)
	game.sfx.play("treasure")
	return id

# ---------- shops, crafting, items ----------

func buy(id: String,merchant: String="",amount: int = 1) -> bool:
	if not Items.ITEMS.has(id):return false
	if merchant!="" and (not Items.NPCS.has(merchant) or not Items.NPCS[merchant].has("shop") or not id in Items.SHOPS[Items.NPCS[merchant].shop] or game.player.global_position.distance_to(npc_position(merchant))>4.0):return false
	var local_merchant:=merchant if merchant!="" and game.living_service_allowed(merchant) else ""
	var price: int = LivingWorld.price(game.flags,local_merchant,id)
	if game.flags.coins < price:
		return game._deny("Not enough Chimes")
	# Wave 67: buy a small stack in one tap/save (sell-all mirror, W63);
	# clamp to affordable so a stale window can never overspend. Same
	# unit price — a bulk discount would erode the sell+1 price floor.
	var n := clampi(amount, 1, maxi(1, game.flags.coins / maxi(1, price)))
	var total := price * n
	var before:Dictionary=game.flags.bag.duplicate(true)
	game.flags.coins -= total
	Items.add(game.flags, id, n)
	if not game.save_game():
		game.flags.bag=before
		game.flags.coins+=total
		return game._deny("Purchase save failed; Chimes returned")
	game.sfx.play("ui_confirm")
	game.say("Bought %s x%d for %d Chimes" % [Items.ITEMS[id].name, n, total] if n > 1 else "Bought %s for %d Chimes" % [Items.ITEMS[id].name, total])
	return true

func sell(id: String, amount: int = 1) -> bool:
	if not Items.ITEMS.has(id) or Items.sell_price(id) <= 0:
		return false
	# Wave 63: sell a whole stack in one tap/save; clamp so a stale
	# window (double-click, already sold) can never oversell.
	var held := Items.count(game.flags, id)
	if held < 1:
		return false
	var n := clampi(amount, 1, held)
	var before:Dictionary=game.flags.bag.duplicate(true)
	var value:=Items.sell_price(id) * n
	Items.add(game.flags, id, -n)
	game.flags.coins += value
	if not game.save_game():
		game.flags.bag=before
		game.flags.coins-=value
		return game._deny("Sale save failed; item returned")
	# Wave 68: remember the batch (merging repeat sales of the same item)
	# so buyback can undo a misclick at exactly what it paid out.
	if last_sold.get("id", "") == id:
		last_sold.n += n
		last_sold.total += value
	else:
		last_sold = {"id": id, "n": n, "total": value}
	game.sfx.play("ui_confirm")
	game.say("Sold %s x%d for %d Chimes" % [Items.ITEMS[id].name, n, value] if n > 1 else "Sold %s for %d Chimes" % [Items.ITEMS[id].name, value])
	return true

## Wave 68: undo the last sale at its exact proceeds. Economy-neutral
## by construction: sell -> buyback -> sell nets zero, the batch is
## bounded by what was actually sold, and it clears on use. Gear comes
## back to the bag (not re-equipped) — that is the misclick that hurts.
func buyback() -> bool:
	if last_sold.is_empty() or not Items.ITEMS.has(last_sold.id):
		return false
	var total: int = last_sold.total
	if game.flags.coins < total:
		return game._deny("Not enough Chimes to buy that back")
	var before:Dictionary=game.flags.bag.duplicate(true)
	game.flags.coins -= total
	Items.add(game.flags, last_sold.id, last_sold.n)
	if not game.save_game():
		game.flags.bag=before
		game.flags.coins+=total
		return game._deny("Buyback save failed; Chimes returned")
	var name: String = Items.ITEMS[last_sold.id].name
	var n: int = last_sold.n
	last_sold = {}
	game.sfx.play("ui_confirm")
	game.say("Bought back %s x%d for %d Chimes" % [name, n, total] if n > 1 else "Bought back %s for %d Chimes" % [name, total])
	return true

func craft(recipe: Array) -> bool:
	if not Items.craft(game.flags, recipe):
		return game._deny("Missing ingredients")
	game.sfx.play("ui_craft")
	var item: Dictionary = Items.ITEMS[recipe[1]]
	var action := "Forged" if recipe[0] == "forge" else ("Refined" if item.get("refined", false) else "Brewed")
	game.say("%s %s x%d" % [action, item.name, recipe[2]])
	game.save_game()
	return true

func dismantle(id: String) -> bool:
	if game.in_combat():
		return game._deny("Cannot dismantle gear in combat")
	var recovered := Items.dismantle(game.flags, id)
	if recovered.is_empty():
		return game._deny("Only spare gear in your bag can be dismantled")
	var materials := PackedStringArray()
	for material in recovered:
		materials.append("%s x%d" % [Items.ITEMS[material].name, recovered[material]])
	game.sfx.play("ui_salvage")
	game.say("Dismantled %s: %s" % [Items.ITEMS[id].name, ", ".join(materials)])
	game.save_game()
	return true

## Click on a bag item: drink it or wear it.
func use(id: String) -> bool:
	if not Items.ITEMS.has(id):
		return game._deny("None left")
	var it: Dictionary = Items.ITEMS[id]
	var p: Node = game.player
	if Items.count(game.flags, id) < 1:
		return game._deny("None left")
	if it.kind == "gear":
		if game.in_combat():
			return game._deny("Cannot change gear in combat")
		if p.level < int(it.get("req", 1)):
			return game._deny("Needs level %d to wear" % it.req)
		Items.equip(game.flags, id)
		p.refresh_stats()
		game.hud.rebuild_hotbar()
		game.sfx.play("ui_equip")
		game.save_game()
		return true
	if it.kind != "use" or not p.alive:
		return false
	if it.has("home"):
		return _go_home(id)
	if use_cd > 0.0:
		return game._deny("Wait a moment")
	if it.has("shield") and p.shield >= p.max_hp * it.shield:
		return game._deny("Your current shield is already stronger")
	# Never spend a consumable that would do literally nothing (full
	# health/resource, buff already longer, nothing to cleanse).
	var useful := it.has("shield")
	if it.has("heal") and p.hp < p.max_hp: useful = true
	if it.has("mana") and p.mana < p.max_mana: useful = true
	if it.has("buff") and p.buff_time < float(it.buff): useful = true
	for status in it.get("cleanse", []):
		if p.statuses.has(status): useful = true
	if not useful:
		return game._deny("Already full — saved for later")
	use_cd = 5.0
	Items.add(game.flags, id, -1)
	if it.has("heal"):
		p.heal(p.max_hp * it.heal)
	if it.has("mana"):
		p.mana = minf(p.max_mana, p.mana + p.max_mana * it.mana)
	if it.has("buff"):
		p.buff_time = maxf(p.buff_time, it.buff)
	if it.has("shield"):
		p.shield = maxf(p.shield, p.max_hp * it.shield)
	for status in it.get("cleanse", []):
		p.statuses.erase(status)
		if status == "burn":
			p.burn_tick = 0.0
	game.combat.ring(p.global_position, 1.2, Color("7dff8a"))
	game.sfx.play("heal")
	game.say("Used %s" % it.name)
	game.save_game()
	return true

## The Homeward Chime: back to the village square, party and all.
func _go_home(id: String) -> bool:
	if game.in_combat():
		return game._deny("Cannot ring it in combat")
	Items.add(game.flags, id, -1)
	game.dungeon.leave(false)
	game.dungeon._move(game.HOME)
	game.hud.windows.close()
	game.sfx.play("bell")
	game.say("The chime carries you home.")
	game.save_game()
	return true

func take_off(slot: String) -> void:
	if slot in ["weapon", "armour"]:
		game._deny("Swap it for another instead")
		return
	if game.in_combat():
		game._deny("Cannot change gear in combat")
		return
	Items.unequip(game.flags, slot)
	game.player.refresh_stats()
	game.hud.rebuild_hotbar()
	game.save_game()

## Quick keys: R heals, F restores resource, G drinks the cordial.
func quick(slot: int) -> bool:
	var choices: Array = [["potion_red", "stew"], ["potion_blue", "stew"], ["tonic"]][slot]
	for id in choices:
		if Items.count(game.flags, id) > 0:
			return use(id)
	return game._deny("None in your bag")
