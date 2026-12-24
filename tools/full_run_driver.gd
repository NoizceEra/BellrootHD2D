extends SceneTree
## Full run driver: new save to credits through real game code.
## The bot walks with the real movement controller (A* over real colliders),
## fights with real skills and takes real damage, uses real interact()/buttons
## and never writes a story flag, level, item or position itself.
## What is still simulated is printed in the SIMULATED summary; see
## docs/audits/FULL_RUN_2026_12_22.md.
##
##   BELLROOT_QA_SAVE_ROOT=<empty dir> godot --headless --fixed-fps 60 \
##     --script tools/full_run_driver.gd -- --qa-underroot-charter \
##     --qa-underroot-routes --qa-great-plains --qa-underroot-persistence --qa-underroot-deep-combat [--class=bow] [--share] \
##     [--assist] [--until=N] [--free] [--resume=N]
## --assist: after repeated knockouts on one foe, finish it with direct
## damage and report it. Without it the run stops there.

const Main := preload("res://main.tscn")
const L := preload("res://scripts/lebellia.gd")
const Items := preload("res://scripts/items.gd")
const Skills := preload("res://scripts/skills.gd")
const Data := preload("res://scripts/data.gd")
const Guide := preload("res://scripts/underroot/campaign_guidance.gd")
const R := preload("res://scripts/underroot/routes.gd")
const Deep := preload("res://scripts/underroot/deep_catalog.gd")
const H := preload("res://scripts/underroot/hushbell.gd")
const Act := preload("res://scripts/underroot/next_act.gd")
const P := preload("res://scripts/underroot/great_plains_story.gd")
const W := preload("res://scripts/underroot/windgrass_story.gd")
const Comp := preload("res://scripts/underroot/campaign_completion.gd")
const Legwork = preload("res://scripts/chapter_legwork.gd")
const Chain := preload("res://scripts/story_chain.gd")
const Pebble := preload("res://scripts/pebble_return.gd")
const Arrival := preload("res://scripts/willowmere_arrival.gd")
const Chorus := preload("res://scripts/willowmere_chorus.gd")
const Activities := preload("res://scripts/willowmere_main.gd")
const Willow := preload("res://scripts/willowmere.gd")
const Fen := preload("res://scripts/willowmere_fen.gd")
const Post := preload("res://scripts/cloudgrove_post_road.gd")
const Skyway := preload("res://scripts/cloudgrove_skyway.gd")
const Seal := preload("res://scripts/cloudgrove_seal_wayfinder.gd")
const Cloud := preload("res://scripts/cloudgrove.gd")
const Zones := preload("res://scripts/zones.gd")
const Interiors := preload("res://scripts/interiors.gd")
const Petition := preload("res://scripts/lebellia_petition.gd")
const Hearing := preload("res://scripts/lebellia_hearing.gd")
const Ledger := preload("res://scripts/lebellia_ledger.gd")
const RatPost := preload("res://scripts/lebellia_rat_post.gd")
const Rook := preload("res://scripts/lebellia_rook.gd")
const Northwatch := preload("res://scripts/lebellia_northwatch.gd")
const Lift := preload("res://scripts/lebellia_underroot_lift.gd")

const CELL := 0.5
const DEATH_LIMIT := 4

var g: Node
var klass := "bow"
var assist := false
var until := 99
var frames := 0
var deaths := 0
var tonics_used := 0
var assists: Array[String] = []
var reloads := 0
var skipped_films := 0
var chapter := ""
var fail_reason := ""
var shape := CapsuleShape3D.new()
var query := PhysicsShapeQueryParameters3D.new()
var solid := {}
var goal_note := ""
var sky_choice := "tie"
var words_read := 0
## Raw figures for estimating a human play time: ground covered and time fighting.
var walked := 0.0
var fight_frames := 0
var fights := 0
var walk_from := Vector3.INF
var resume := 0 # continue this driver's own save from stage N

func _initialize() -> void:
	call_deferred("_run")

# ---------------------------------------------------------------- logging
func note(text: String) -> void:
	var p := Vector3.ZERO
	var lvl := 0
	if g != null and is_instance_valid(g.player):
		p = g.player.global_position
		lvl = g.player.level
	print("RUN [%s] t=%ds lv=%d pos=(%.0f,%.0f) %s" % [chapter, frames / 60, lvl, p.x, p.z, text])

func block(text: String) -> bool:
	if fail_reason == "":
		fail_reason = "%s: %s" % [chapter, text]
		note("BLOCKED " + text)
	return false

# ---------------------------------------------------------------- basics
func tick(n := 1) -> void:
	for i in n:
		await physics_frame
		frames += 1
		if g != null and is_instance_valid(g.player):
			var step := flat(g.player.global_position, walk_from) if walk_from.is_finite() else 0.0
			if step < 2.0: # longer jumps are travel, not walking
				walked += step
			walk_from = g.player.global_position
		if frames % 1800 == 0 and g != null:
			var t: Node = threat()
			note("heartbeat hp=%.0f/%.0f goal=%s threat=%s blocking=%s locked=%s" % [g.player.hp, g.player.max_hp, goal_note, "none" if t == null else "%s hp=%.0f d=%.1f" % [t.title, t.hp, t.global_position.distance_to(g.player.global_position)], g.hud.blocking(), g.input_locked()])
		if frames > 60 * 60 * 60:
			note("frame budget exhausted")
			block("frame budget exhausted")
			quit(3)
			return
		if is_instance_valid(g) and is_instance_valid(g.world.arrival) and g.world.arrival.locked():
			g.world.arrival.finish()  # the player's "skip" on an arrival film
			skipped_films += 1

func stop_moving() -> void:
	g.player.touch_input = Vector2.ZERO

func steer(to: Vector3) -> void:
	var d: Vector3 = to - g.player.global_position
	g.player.touch_input = Vector2(d.x, d.z).normalized()  # full stick = run

func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Dismiss whatever dialog or window is open, the way a player would.
func settle() -> void:
	for i in 12:
		if g.hud.dialog_panel.visible:
			words_read += g.hud.dialog_label.text.split(" ", false).size()
			g.interact()
		elif g.hud.windows.visible or g.hud.skill_panel.visible or g.hud.pause_menu.visible:
			g.hud.close_menus()
		else:
			break
		await tick(2)
	await tick(2)

func press(label: String) -> bool:
	for b in g.hud.windows.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == label and not b.disabled:
			b.pressed.emit()
			return true
	return false

func buttons() -> Array:
	var out := []
	for b in g.hud.windows.find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			out.append(b.text + ("(off)" if b.disabled else ""))
	return out

# ---------------------------------------------------------------- pathing
func is_solid(c: Vector2i) -> bool:
	if not solid.has(c):
		query.transform = Transform3D(Basis(), Vector3(c.x * CELL, 0.6, c.y * CELL))
		var hits: Array = g.player.get_world_3d().direct_space_state.intersect_shape(query, 4)
		solid[c] = hits.any(func(h): return h.collider is StaticBody3D or h.collider is AnimatableBody3D)
	return solid[c]

## Stepping out of a wall must never step through it.
func through_wall(from: Vector3, c: Vector2i) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(from.x, 0.6, from.z), Vector3(c.x * CELL, 0.6, c.y * CELL), 1)
	var hit: Dictionary = g.player.get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and (hit.collider is StaticBody3D or hit.collider is AnimatableBody3D)

func heap_push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var up := (i - 1) / 2
		if heap[up][0] <= heap[i][0]:
			break
		var t = heap[up]
		heap[up] = heap[i]
		heap[i] = t
		i = up

func heap_pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var last: Array = heap.pop_back()
	if not heap.is_empty():
		heap[0] = last
		var i := 0
		while true:
			var best := i
			for k in [i * 2 + 1, i * 2 + 2]:
				if k < heap.size() and heap[k][0] < heap[best][0]:
					best = k
			if best == i:
				break
			var t = heap[best]
			heap[best] = heap[i]
			heap[i] = t
			i = best
	return top

func path_to(goal: Vector3, within: float) -> Array:
	solid.clear()
	var from: Vector3 = g.player.global_position
	var start := Vector2i(roundi(from.x / CELL), roundi(from.z / CELL))
	var lo := Vector2(minf(from.x, goal.x) - 45.0, minf(from.z, goal.z) - 45.0) / CELL
	var hi := Vector2(maxf(from.x, goal.x) + 45.0, maxf(from.z, goal.z) + 45.0) / CELL
	var target := Vector2(goal.x, goal.z) / CELL
	var heap: Array = [[0.0, start]]
	var cost := {start: 0.0}
	var back := {}
	var steps := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
	var expanded := 0
	var limit := 250000 if flat(from, goal) > 45.0 else 60000 # bounded: a failed search is costly
	while not heap.is_empty() and expanded < limit:
		var here: Vector2i = heap_pop(heap)[1]
		expanded += 1
		if Vector2(here).distance_to(target) * CELL <= within:
			var out := []
			while here != start:
				out.push_front(Vector3(here.x * CELL, 0, here.y * CELL))
				here = back[here]
			return out
		for s in steps:
			var n: Vector2i = here + s
			# pressed against a wall the start cells read solid; let the bot step out
			var escaping := Vector2(n - start).length() <= 2.5 and is_solid(here)
			if n.x < lo.x or n.y < lo.y or n.x > hi.x or n.y > hi.y or (is_solid(n) and not escaping):
				continue
			if escaping and through_wall(from, n):
				continue
			if not escaping and s.x != 0 and s.y != 0 and (is_solid(here + Vector2i(s.x, 0)) or is_solid(here + Vector2i(0, s.y))):
				continue
			var c: float = cost[here] + Vector2(s).length()
			if not cost.has(n) or c < cost[n]:
				cost[n] = c
				back[n] = here
				heap_push(heap, [c + Vector2(n).distance_to(target) * 1.05, n])
	return []

# ---------------------------------------------------------------- combat
func threat() -> Node:
	var best: Node = null
	var d := 9.0
	for e in g.enemies:
		if e.alive and e.target != null and e.global_position.distance_to(g.player.global_position) < d:
			best = e
			d = e.global_position.distance_to(g.player.global_position)
	return best

func care() -> void:
	var p = g.player
	if p.hp < p.max_hp * 0.55 and g.town.use_cd <= 0.0:
		for id in ["potion_red", "stew"]:
			if Items.count(g.flags, id) > 0 and g.town.use(id):
				tonics_used += 1
				break
	if p.mana < p.max_mana * 0.25 and g.town.use_cd <= 0.0 and Items.count(g.flags, "potion_blue") > 0:
		g.town.use("potion_blue")

func cast_best(e: Node) -> void:
	g.target = e
	var order := []
	for i in Skills.SLOT_COUNT:
		var a: Dictionary = g.player.ability(i)
		if not a.is_empty() and str(a.get("kind", "")) != "dash":
			order.append([float(a.get("dmg", a.get("amount", 0.0))), i])
	order.sort_custom(func(x, y): return x[0] > y[0])
	for row in order:
		var a: Dictionary = g.player.ability(row[1])
		if g.player.cooldowns[row[1]] > 0.0 or g.player.mana < a.cost:
			continue
		if a.has("range") and g.player.global_position.distance_to(e.global_position) > a.range:
			continue
		if a.has("amount") and not a.has("dmg") and g.player.hp > g.player.max_hp * 0.7:
			continue
		if g.cast_slot(row[1]):
			return

func melee() -> bool:
	return klass in ["blades", "hammer", "windhook"]

## One knockout: wait for the real respawn.
func knocked_out() -> void:
	deaths += 1
	stop_moving()
	note("knocked out")
	for i in 600:
		await tick()
		if g.player.alive:
			break
	await settle()

## Fight one foe to defeat. false = player knocked out or timed out.
func fight(e: Node, limit := 60 * 150) -> bool:
	var route: Array = []
	var last: Vector3 = g.player.global_position
	var best_hp: float = e.hp
	var stale := 0 # frames without hurting it: shots are probably hitting scenery
	fights += 1
	for i in limit:
		fight_frames += 1
		if not is_instance_valid(e) or not e.alive:
			stop_moving()
			await tick(10)
			await settle_story()
			return true
		if not g.player.alive:
			await knocked_out()
			return false
		care()
		var d: float = g.player.global_position.distance_to(e.global_position)
		if e.hp < best_hp:
			best_hp = e.hp
			stale = 0
		else:
			stale += 1
		var want := 1.5 if melee() else 8.0
		var away: Vector3 = g.player.global_position - e.global_position
		away.y = 0
		if e.winding > 0.0 and d < 5.0:
			# telegraphed strike: step out, dodge
			steer(g.player.global_position + away.normalized().rotated(Vector3.UP, 0.9) * 4.0)
			g.player.dodge()
		elif d > want + (0.3 if melee() else 3.0):
			# closing in: straight line until something is in the way, then path round it
			if i % 30 == 29:
				if flat(g.player.global_position, last) < 0.5:
					route = path_to(e.global_position, maxf(1.0, want))
				last = g.player.global_position
			while not route.is_empty() and flat(g.player.global_position, route[0]) < 0.35:
				route.pop_front()
			steer(e.global_position if route.is_empty() else route[0])
		elif not melee() and d < 3.5 and e.global_position.distance_to(e.home) < 10.0:
			var side := away.normalized().rotated(Vector3.UP, 0.7)
			if g.player.get_slide_collision_count() > 0:
				side = away.normalized().rotated(Vector3.UP, 1.8)
			steer(g.player.global_position + side * 3.0)
		elif stale > 60 * 6 and not melee():
			# nothing lands from here: walk round to another side, as a player would
			if stale < 60 * 6 + 2:
				route = path_to(e.global_position + away.normalized().rotated(Vector3.UP, 2.0) * 4.0, 1.0)
			while not route.is_empty() and flat(g.player.global_position, route[0]) < 0.35:
				route.pop_front()
			if route.is_empty():
				stale = 0
				stop_moving()
			else:
				steer(route[0])
			if stale > 60 * 10:
				stale = 0
		else:
			stop_moving()
		cast_best(e)
		await tick()
	stop_moving()
	return false

func settle_story() -> void:
	if g.hud.dialog_panel.visible or g.hud.windows.visible:
		await settle()
	grow()

## Spend earned points through the real skill rules (what the K panel calls).
func grow() -> void:
	var b: Dictionary = g.player.build()
	var lvl: int = g.player.level
	var main_attr: String = {"bow": "agility", "bellstaff": "spirit", "blades": "might", "hammer": "might", "windhook": "might"}[klass]
	var turn := 0
	while turn < 40 and (Skills.add_attr(b, lvl, "vigor" if turn % 3 == 2 else main_attr, 1)):
		turn += 1
	var talents := 0
	for id in ["power", "vigor", "ward", "power", "vigor", "ward", "second_wind", "focus", "power", "vigor"]:
		if Skills.add_talent(b, lvl, id, g.player.class_id):
			talents += 1
	if turn > 0 or talents > 0:
		g.player.refresh_stats()
	# wear anything better the bag now holds
	for id in g.flags.bag.keys():
		var it: Dictionary = Items.ITEMS.get(id, {})
		var slot := str(it.get("kind", ""))
		if slot not in ["weapon", "armour"] or (slot == "weapon" and it.type != g.player.weapon()):
			continue
		var worn: String = g.player.weapon_item() if slot == "weapon" else g.player.armour_item()
		if int(it.get("value", 0)) > int(Items.ITEMS[worn].get("value", 0)):
			g.town.use(id)
			note("equip " + id)

# ---------------------------------------------------------------- walking
## Walk (never teleport) to within `near` of a point, fighting what engages.
func walk(at: Vector3, near := 1.2) -> bool:
	var tries := 0
	goal_note = "(%.0f,%.0f)" % [at.x, at.z]
	while tries < 14:
		await settle_if_blocking()
		if not g.player.alive:
			await knocked_out()
		if flat(g.player.global_position, at) <= near:
			stop_moving()
			await tick(3)
			return true
		var foe := threat()
		if foe != null:
			if not await fight(foe):
				tries += 1
			continue
		var path := path_to(at, maxf(0.4, near - 0.35))
		if path.is_empty():
			path = path_to(at, near + 0.6)  # the spot itself is crowded by scenery
		if path.is_empty():
			tries += 4
			await tick(30)
			continue
		var interrupted := false
		for k in path.size():
			var guard := 0
			while flat(g.player.global_position, path[k]) > 0.3 and guard < 90:
				if not g.player.alive or threat() != null or g.hud.blocking():
					interrupted = true
					break
				steer(path[k])
				await tick()
				guard += 1
			if guard >= 90:
				interrupted = true
				tries += 1
			if interrupted or flat(g.player.global_position, at) <= near:
				break
		if not interrupted and flat(g.player.global_position, at) > near:
			# final metre, straight at the target
			for f in 60:
				if flat(g.player.global_position, at) <= near:
					break
				steer(at)
				await tick()
			tries += 1
	stop_moving()
	return false

func settle_if_blocking() -> void:
	if g.hud.blocking() or g.hud.windows.visible:
		await settle()

func must_walk(at: Vector3, what: String, near := 1.2) -> bool:
	if await walk(at, near):
		return true
	return block("cannot walk to %s at (%.1f,%.1f); stopped at (%.1f,%.1f), %d knockouts" % [what, at.x, at.z, g.player.global_position.x, g.player.global_position.z, deaths])

func talk_at(at: Vector3, what: String, near := 1.4) -> bool:
	if not await must_walk(at, what, near):
		return false
	await settle()
	g.interact()
	await tick(5)
	return true

## Defeat a foe the story needs. Knockouts trigger a level/gear top-up first.
func defeat(e: Node, what: String) -> bool:
	var lost := 0
	while lost < DEATH_LIMIT:
		if not e.alive:
			return true
		if not await walk(e.global_position, 10.0):
			# a knockout on the way counts against this target too
			lost += 1
			continue
		if not e.alive:
			return true
		if await fight(e):
			note("defeated " + what)
			return true
		lost += 1
		if lost < DEATH_LIMIT:
			await train(g.player.level + 1, what)
	if assist:
		assists.append("%s (lv %d, after %d failed attempts)" % [what, g.player.level, lost])
		note("ASSIST kill " + what)
		await walk(e.global_position, 10.0)
		e.take_damage(999999, "none")
		await tick(10)
		await settle_story()
		return true
	return block("cannot defeat %s at level %d after %d attempts (foe hp %.0f/%.0f lv %d)" % [what, g.player.level, lost, e.hp, e.max_hp, e.level])

## Ordinary grinding: nearest weakest wild foes, as a stuck player would.
func train(to_level: int, why: String) -> void:
	note("training to lv %d before retrying %s" % [to_level, why])
	for i in 40:
		if g.player.level >= to_level or deaths > 40:
			return
		var best: Node = null
		var score := 1.0e9
		for e in g.enemies:
			if e.alive and not e.is_guardian() and e != g.boss and e.level <= g.player.level + 1 and not e.has_meta("belfry"):
				var s: float = e.global_position.distance_to(g.player.global_position) + e.level * 12.0 + (60.0 if e.title.begins_with("Elder ") else 0.0)
				if s < score:
					score = s
					best = e
		if best == null:
			await tick(60 * 10)
			continue
		if await walk(best.global_position, 10.0) and best.alive:
			await fight(best)

## Calm foes matching `pick` until `done` is true.
func hunt(pick: Callable, done: Callable, what: String) -> bool:
	var fails := 0
	for i in 80:
		if done.call():
			return true
		var best: Node = null
		var score := 1.0e9
		for e in g.enemies:
			if e.alive and pick.call(e):
				var s: float = e.global_position.distance_to(g.player.global_position) + absf(e.level - g.player.level) * 6.0
				if s < score:
					score = s
					best = e
		if best == null:
			await tick(60 * 5)
			continue
		if not await walk(best.global_position, 10.0):
			fails += 1
		elif best.alive and not await fight(best):
			fails += 1
			await train(g.player.level + 1, what)
		if fails >= 6:
			break
	if done.call():
		return true
	return block("hunt not completed: " + what)

func gather(id: String) -> bool:
	var at: Vector3 = g._item_pos(id)
	for attempt in DEATH_LIMIT:
		if not g.item_available(g.ITEMS.filter(func(x): return x.id == id)[0]):
			return true
		if not await walk(at, 1.5):
			await train(g.player.level + 1, id)
			continue
		var foe := threat()
		if foe != null:
			await fight(foe)
			continue
		await settle()
		g.interact()
		await tick(5)
	if not g.item_available(g.ITEMS.filter(func(x): return x.id == id)[0]):
		return true
	return block("cannot gather %s (prompt: %s)" % [id, g.nearby_prompt()])

## Order- and int/float-independent form of saved data.
func canon(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)

func checkpoint(label: String) -> bool:
	await settle()
	var before: Dictionary = g.flags.duplicate(true)
	var beats := str(g.deep_progress.done)
	if not g.save_game() or not g.load_game():
		return block("save/load failed at " + label)
	reloads += 1
	await tick(20)
	await settle()
	for key in ["sky", "chests", "talked", "done", "chorus", "warden", "testimonies", "underroot_charter", "underroot_act", "underroot_unaa"]:
		if before.has(key) and canon(before[key]) != canon(g.flags.get(key)):
			return block("reload at %s changed %s: %s -> %s" % [label, key, before[key], g.flags.get(key)])
	if beats != str(g.deep_progress.done):
		return block("reload at %s lost expedition progress: %s -> %s" % [label, beats, g.deep_progress.done])
	note("checkpoint save+reload ok: " + label)
	return true

# ---------------------------------------------------------------- chapters
func wren(key: String) -> bool:
	for attempt in 3:
		if not await talk_at(g.villager.global_position, "Elder Wren", 1.1):
			return false
		await settle()
		if g.flags[key]:
			note("Wren: " + key)
			return true
	return block("Wren step '%s' did not commit (prompt: %s)" % [key, g.nearby_prompt()])

func recruit_party() -> void:
	for a in g.allies:
		if not a.recruited and g.companion_available(a):
			if await walk(a.global_position, 1.5):
				g.interact()
				await tick(5)
				await settle()
				if a.recruited:
					note("companion joined: " + a.class_id)
					break
	# first Chorling: real Dewberry, real befriend
	if await walk(g._item_pos("dew"), 1.5):
		g.interact()
		await tick(5)
		await settle()
		if await walk(g.chorlings.drizzlet.global_position, 1.4):
			g.interact()
			await tick(5)
			await settle()
	note("chorlings: %s dew=%d" % [g.flags.chorlings, g.flags.dew])

func chapter_one() -> bool:
	chapter = "I Chimecross"
	await settle()
	if not await wren("talked"):
		return false
	await recruit_party()
	if not await hunt(func(e): return e.kind in ["imp", "bat"] and e.level <= 2, func(): return g.flags.kills >= 4, "calm four"):
		return false
	for id in ["wood1", "wood2", "wood3"]:
		if not await gather(id):
			return false
	if g.player.level < 4:
		await train(4, "Fogwood silver")
	for id in ["silver1", "silver2"]:
		if not await gather(id):
			return false
	if not await talk_at(g.WORKBENCH, "workbench", 1.8):
		return false
	await settle()
	if not g.flags.rain_bell:
		return block("Rain Bell not crafted: wood=%d silver=%d" % [g.flags.wood, g.flags.silver])
	note("Rain Bell crafted")
	for id in ["south", "north"]:
		if not await gather(id):
			return false
	if not g.tower_open():
		return block("tower still shut after both sluices")
	if not await defeat(g.boss, "Parched Warden"):
		return false
	if not g.flags.warden:
		return block("Warden defeated but flag not set")
	if not await wren("done"):
		return false
	for id in g.guardians:
		if not await defeat(g.guardians[id], id):
			return false
	if g.flags.bells_restored.size() < 3:
		return block("guardian bells %s" % [g.flags.bells_restored])
	for id in Legwork.CHAPTER_ONE:
		if not await legwork(id):
			return false
	if not await wren("chorus"):
		return false
	return await checkpoint("Chorus")

func quest(q: String, verb: String) -> bool:
	for attempt in 6:
		# residents walk their rounds; go to where the keeper is now
		var at: Vector3 = g.town.npc_position("lantern-keeper")
		if not await talk_at(at, "lantern keeper", 1.6):
			return false
		if press(verb):
			await tick(5)
			await settle()
			note(verb + " " + q)
			return true
		note("no '%s' button; saw %s prompt=%s mode=%s npc=%s dialog=%s" % [verb, buttons(), g.nearby_prompt(), g.hud.windows.mode if g.hud.windows.visible else "-", g.town.nearby(), g.hud.dialog_panel.visible])
		await settle()
	return block("cannot '%s' %s at the lantern keeper" % [verb, q])

func crossing() -> bool:
	chapter = "I->II crossing"
	if not await quest("m24_watch", "Accept quest"):
		return false
	if not await hunt(func(e): return e.is_discord(), func(): return g.town.can_finish("m24_watch"), "three Discords"):
		return false
	if not await quest("m24_watch", "Complete quest"):
		return false
	if not await quest("m24_lantern", "Accept quest"):
		return false
	if not await hunt(func(e): return e.kind == "golem", func(): return g.town.can_finish("m24_lantern"), "four Rootbark"):
		return false
	if not await quest("m24_lantern", "Complete quest"):
		return false
	note("guidance now: %s" % [g.quest_info()[1]])
	return await checkpoint("crossing")

# ---------------------------------------------------------------- Chapter II
func use_at(at: Vector3, what: String, near := 1.3, times := 1) -> bool:
	if not await talk_at(at, what, near):
		return false
	for i in times - 1:
		await settle()
		g.interact()
		await tick(5)
	await settle()
	return true

func enter_willowmere() -> bool:
	var p: Vector3 = g.player.global_position
	if Willow.holds(p):
		return true
	if not await use_at(Willow.FERRY, "Willowmere ferry", 1.3):
		return false
	await tick(60)
	if not Willow.holds(g.player.global_position):
		return block("Willowmere ferry did not travel (prompt %s, level %d)" % [g.nearby_prompt(), g.player.level])
	note("arrived in Willowmere")
	return true

func enter_fen() -> bool:
	if Fen.holds(g.player.global_position):
		return true
	if not await use_at(Fen.GATE, "Fen skiff", 1.4):
		return false
	await tick(30)
	if not Fen.holds(g.player.global_position):
		return block("Fen skiff did not travel (prompt %s)" % g.nearby_prompt())
	note("in Lilyglass Fen")
	return true

func leave_fen() -> bool:
	if not Fen.holds(g.player.global_position):
		return true
	if not await use_at(Fen.landing(), "Fen return skiff", 1.4):
		return false
	await tick(30)
	return true

func willowmere() -> bool:
	chapter = "II-A Willowmere"
	var last := ""
	var same := 0
	for i in 30:
		var step := Chain.willow_step(g.flags)
		if step == "":
			note("turtles sent the hero to the owls")
			return await checkpoint("Willowmere")
		var mark := "%s/%s/%d" % [step, Pebble.stage(g.flags), g.flags.chests.size()]
		same = same + 1 if mark == last else 0
		last = mark
		if same >= 2:
			return block("story step '%s' does not advance (prompt: %s; journal: %s)" % [step, g.nearby_prompt(), g.quest_info()[1]])
		note("step %s; journal: %s" % [step, g.quest_info()[1]])
		if step != "pebble" and not await enter_willowmere():
			return false
		if Legwork.ACTIVITIES.has(step):
			if not await leave_fen() or not await legwork(step):
				return false
			continue
		var ok := true
		# The dusk choir sits in the Fen annex, reached only by the Fen skiff.
		if step == "choir":
			if not await enter_fen():
				return false
		elif step != "pebble" and not await leave_fen():
			return false
		match step:
			"pebble":
				ok = await use_at(Pebble.HATCHLING_AT if Pebble.stage(g.flags) == "find" else Pebble.GATE_AT, "Pebble")
			"kettle":
				ok = await use_at(Arrival.KETTLE_AT, "landing kettle", 1.3, 2)
			"tide", "send":
				ok = await use_at(Arrival.BOTTLE_AT, "Bracken", 1.3)
			"choir":
				ok = await use_at(Chorus.CHOIR_AT, "dusk choir", 1.5)
			"letters":
				for n in Activities.NETS.size():
					if not Activities.net_key(n) in g.flags.chests:
						ok = await use_at(Activities.NETS[n].at, "letter net %d" % (n + 1))
						break
			"crossing":
				ok = await use_at(Activities.MAST, "signal mast")
				for signal_row in Activities.SIGNALS:
					ok = ok and await use_at(Activities.POSTS[signal_row[0]].at, "%s lantern" % signal_row[0])
			"waits":
				var sat := false
				for n in Activities.WAITS.size():
					if not Activities.wait_key(n) in g.flags.chests:
						ok = await use_at(Activities.WAITS[n].at, "count %d" % (n + 1), 1.3, 2)
						sat = true
						break
				if not sat:
					ok = await use_at(Activities.CHOICES[1], "count stones", 1.0)
		if not ok:
			return false
	return block("Willowmere did not finish")

func to_chimecross() -> bool:
	var p: Vector3 = g.player.global_position
	if Willow.holds(p):
		if not await use_at(Willow.landing(), "ferry home", 1.4):
			return false
		await tick(60)
	elif Cloud.holds(p):
		if not await talk_npc("gale"):
			return false
		await open_travel()
		if not press("Down to Chimecross  -  free"):
			return block("no way down; buttons %s" % [buttons()])
		await tick(60)
		await settle()
	p = g.player.global_position
	if Willow.holds(p) or Cloud.holds(p):
		return block("could not return to Chimecross (prompt %s)" % g.nearby_prompt())
	return true

## The pilot's window shows its routes behind a "Travel" button.
func open_travel() -> void:
	if press("Travel"):
		await tick(5)

func ride_up() -> bool:
	if Cloud.holds(g.player.global_position):
		return true
	if not await to_chimecross():
		return false
	if not await talk_npc("hopper"):
		return false
	var coins: int = g.flags.coins
	await open_travel()
	if not press("Seed-pod to Cloudgrove  -  %d" % Cloud.FEE):
		return block("no seed-pod button (level %d, %d Chimes); saw %s" % [g.player.level, coins, buttons()])
	await tick(90)
	await settle()
	if not Cloud.holds(g.player.global_position):
		return block("seed-pod did not arrive (prompt %s)" % g.nearby_prompt())
	note("in Cloudgrove, %d Chimes before the fare" % coins)
	return true

## Walk up to a townsperson (through their door if they are indoors) and talk,
## making sure it is them who answers and not a passer-by.
func talk_npc(npc: String) -> bool:
	for attempt in 8:
		var at: Vector3 = g.town.npc_position(npc)
		var room := Interiors.at(at)
		if Interiors.at(g.player.global_position) != room:
			if not await leave_room():
				return false
			if room != "":
				if not await use_at(Interiors.LIST[room].door, "door of " + room, 1.2):
					return false
				await tick(30)
				if Interiors.at(g.player.global_position) != room:
					return block("cannot enter %s (prompt %s)" % [room, g.nearby_prompt()])
			at = g.town.npc_position(npc)
		if not await must_walk(at, npc, 1.0):
			return false
		await settle()
		if g.town.nearby() == npc:
			g.interact()
			await tick(5)
			return true
		await tick(60)
	return block("someone else always answers instead of %s (prompt %s)" % [npc, g.nearby_prompt()])

func leave_room() -> bool:
	var room := Interiors.at(g.player.global_position)
	if room == "":
		return true
	if not await use_at(Interiors.entry_spot(room), "exit of " + room, 1.2):
		return false
	await tick(30)
	if Interiors.at(g.player.global_position) != "":
		return block("cannot leave %s (prompt %s)" % [room, g.nearby_prompt()])
	return true

func npc_quest(npc: String, q: String, verb: String) -> bool:
	for attempt in 6:
		if not await talk_npc(npc):
			return false
		if press(verb):
			await tick(5)
			await settle()
			note(verb + " " + q)
			return await leave_room()
		note("no '%s' button at %s; saw %s" % [verb, npc, buttons()])
		await settle()
	return block("cannot '%s' %s at %s" % [verb, q, npc])

func undercroft() -> bool:
	var door: Vector3 = Zones.DUNGEONS.undercroft.door
	for attempt in DEATH_LIMIT:
		if g.town.can_finish("cg_anchor"):
			return true
		if not g.dungeon.inside():
			if not await ride_up() or not await use_at(door, "Skyroot Undercroft", 1.5):
				return false
			await tick(30)
			if not g.dungeon.inside():
				return block("could not enter the Undercroft (prompt %s)" % g.nearby_prompt())
		while g.dungeon.inside() and g.player.alive:
			var alive: Array = g.dungeon.foes.filter(func(f): return is_instance_valid(f) and f.alive)
			if not alive.is_empty():
				if not await walk(alive[0].global_position, 8.0) or not await fight(alive[0]):
					break
			elif not g.dungeon.final_floor():
				if not await use_at(g.dungeon.stair(), "north stair", 1.6):
					break
				await tick(30)
			else:
				if not await use_at(g.dungeon.exit_spot(), "Undercroft exit", 1.5):
					break
				await tick(30)
		if not g.town.can_finish("cg_anchor"):
			note("Undercroft attempt failed; training")
			await train(g.player.level + 1, "cg_anchor")
	return true if g.town.can_finish("cg_anchor") else block("cannot still the anchor at level %d" % g.player.level)

func cloudgrove() -> bool:
	chapter = "II-B Cloudgrove"
	if not await ride_up():
		return false
	for row in [[Post.NETTER_AT, "net crew"], [Post.RIGGER_AT, "winch crew"], [Post.PYLON_AT, "cable"], [Post.PYLON_AT, "both crews"]]:
		if not await use_at(row[0], row[1], 1.1):
			return false
	if not Post.complete(g.flags):
		return block("post road not delivered (journal %s)" % g.quest_info()[1])
	note("post delivered")
	for row in [["hale", "cg_watch", "bat"], ["pip", "cg_chimes", "wisp"]]:
		if not await npc_quest(row[0], row[1], "Accept quest"):
			return false
		if not await hunt(func(e): return e.kind == row[2] and Cloud.holds(e.global_position), func(): return g.town.can_finish(row[1]), row[1]):
			return false
		if not await npc_quest(row[0], row[1], "Complete quest"):
			return false
	if not await npc_quest("aurel", "cg_anchor", "Accept quest"):
		return false
	if not await undercroft():
		return false
	if not await ride_up() or not await npc_quest("aurel", "cg_anchor", "Complete quest"):
		return false
	if g.flags.sky == "":
		if not await talk_npc("aurel"):
			return false
		var label := "Re-tie the branch" if sky_choice == "tie" else "Stay free"
		if not press(label):
			return block("no '%s' button; saw %s" % [label, buttons()])
		await tick(5)
		await settle()
		if not await leave_room():
			return false
	if g.flags.sky != sky_choice:
		return block("choice did not commit: '%s'" % g.flags.sky)
	note("Cloudgrove choice: " + g.flags.sky)
	if not await legwork("perches"):
		return false
	if not await use_at(Skyway.OWL_AT, "old owl", 1.3, 2):
		return false
	if not await legwork("feathers") or not await legwork("roost"):
		return false
	if not await use_at(Seal.SEAL_AT, "seal desk", 1.3, 1):
		return false
	if not await legwork("skylamps"):
		return false
	if not await use_at(Seal.WAYFINDER_AT, "Quillan", 1.3, 2):
		return false
	if Chain.cloud_step(g.flags) != "":
		return block("Cloudgrove stopped at step '%s' (journal %s)" % [Chain.cloud_step(g.flags), g.quest_info()[1]])
	if not Chain.lebellia_open(g.flags):
		return block("Lebellia still closed after Cloudgrove")
	if not await checkpoint("Cloudgrove"):
		return false
	return await to_chimecross()

## Walk to the Chimecross wayfarer gate and travel, as a player must after a reload.
func enter_lebellia() -> bool:
	if L.holds(g.player.global_position):
		return true
	if not await talk_at(L.GATE, "Lebellia wayfarer gate", 1.0):
		return false
	for i in 1200:
		await tick()
		if L.holds(g.player.global_position) and not g.world.region_stream.capital_transition:
			break
	await settle()
	if not L.holds(g.player.global_position) and g.nearby_prompt().contains("wayfarer gate"):
		g.interact() # the first press was the rain gathering, which reaches the gate
		for i in 1200:
			await tick()
			if L.holds(g.player.global_position) and not g.world.region_stream.capital_transition:
				break
		await settle()
	if not L.holds(g.player.global_position):
		press("Travel to Lebellia")
		await tick(120)
	if not L.holds(g.player.global_position):
		return block("gate did not take the player to Lebellia; buttons %s prompt %s" % [buttons(), g.nearby_prompt()])
	note("arrived in Lebellia")
	return true

func enter_underroot() -> bool:
	if R.at(g.player.global_position) != "":
		return true
	if not await enter_lebellia():
		return false
	if not await talk_at(Guide.npc_at("watch"), "Scout Mica", 1.6):
		return false
	if not press("Enter the Underroot"):
		return block("no 'Enter the Underroot' button; saw " + str(buttons()))
	await tick(40)
	await settle()
	if R.at(g.player.global_position) != R.IDS[0]:
		return block("did not arrive at the survey landing")
	note("in Underroot")
	return true

func lebellia() -> bool:
	chapter = "III Lebellia"
	if not await enter_lebellia():
		return false
	for id in ["guide", "crown", "archive"]:
		if not await talk_at(Guide.npc_at(id), "testimony " + id, 1.6):
			return false
		await settle()
	if L.Story.count(g.flags) != 3:
		return block("testimonies %s" % [g.flags.get("testimonies", [])])
	var spots := {"petition": [Petition.AT, 2], "hearing": [Hearing.ONE_AT, 2], "ledger": [Ledger.AT, 2], "letter": [Ledger.AT, 1],
		"tunnels": [RatPost.AT, 2], "rook": [Rook.AT, 2], "northwatch": [Northwatch.AT, 2], "lift": [Lift.AT, 2]}
	var last := ""
	var same := 0
	for i in 20:
		var step := Chain.city_step(g.flags)
		if step == "":
			break
		if Legwork.ACTIVITIES.has(step):
			if not await legwork(step):
				return false
			continue
		same = same + 1 if step == last else 0
		last = step
		if same >= 2 or not spots.has(step):
			return block("Chapter III step '%s' does not advance (prompt: %s; journal: %s)" % [step, g.nearby_prompt(), g.quest_info()[1]])
		note("step %s; journal: %s" % [step, g.quest_info()[1]])
		if not await use_at(spots[step][0], "Lebellia " + step, 1.2, spots[step][1]):
			return false
	if not Chain.underroot_open(g.flags):
		return block("Underroot still closed after Chapter III (step '%s')" % Chain.city_step(g.flags))
	if not await talk_at(Guide.npc_at("watch"), "Scout Mica", 1.6):
		return false
	if not press("Accept survey charter"):
		return block("no charter button; saw %s prompt %s" % [buttons(), g.nearby_prompt()])
	await tick(5)
	await settle()
	if not g.underroot_route_allowed():
		return block("charter accepted but Underroot not allowed")
	note("survey charter accepted")
	return await checkpoint("charter")

## Walk through one reciprocal gate, using interact() like a player.
func gate_to(target: String) -> bool:
	var here := R.at(g.player.global_position)
	for side in R.LINKS[here]:
		if R.LINKS[here][side] == target:
			if not await must_walk(R.port(here, side), "gate %s -> %s" % [here, target], 1.5):
				return false
			var foe := threat()
			if foe != null:
				await fight(foe)
				return await gate_to(target)
			await settle()
			g.interact()
			await tick(20)
			await settle()
			if R.at(g.player.global_position) == target:
				return true
			return block("gate %s -> %s did not travel (prompt: %s, in_combat=%s)" % [here, target, g.nearby_prompt(), g.in_combat()])
	return block("no gate from %s to %s" % [here, target])

func go_region(target: String) -> bool:
	for i in 12:
		var here := R.at(g.player.global_position)
		if here == target:
			return true
		var next := R.hop(here, target, g.unaa_awake(), g.vault_ready())
		if next == "":
			return block("no route %s -> %s" % [here, target])
		if not await gate_to(next):
			return false
	return block("route loop toward " + target)

func site(region: String, id: String) -> bool:
	if not await go_region(region):
		return false
	if not await talk_at(R.CENTERS[region] + Deep.SITES[region][id].at, "%s/%s" % [region, id], 1.6):
		return false
	await settle()
	return true

func underroot() -> bool:
	chapter = "IV Underroot"
	if not await enter_underroot():
		return false
	# Follow the game's own expedition order; deep foes are fought when a beat asks.
	for row in [["underroot_accord", "marl"], ["underroot_accord", "rook"], ["underroot_lumenwater", "spring"],
			["underroot_archive", "salvage"], ["underroot_accord", "forge"], ["underroot_archive", "machine"],
			["underroot_accord", "marl"]]:
		if not await site(row[0], row[1]):
			return false
		note("visited %s/%s done=%s" % [row[0], row[1], g.deep_progress.done])
	if g.deep_progress.done.size() < 6:
		return block("expedition stalled at %s; journal: %s" % [g.deep_progress.done, g.quest_info()[1]])
	if not await site("underroot_accord", "rook"):
		return false
	if g.deep_progress.bag.get("repair_key", 0) != 1:
		return block("no repair key")
	if not await site("underroot_archive", "machine"):
		return false
	if not g.unaa_awake():
		return block("UNAA did not boot")
	if not await site("underroot_annex", "index"):
		return false
	if not await site("underroot_accord", "rook"):
		return false
	if not await go_region("underroot_hushbell"):
		return false
	if not await talk_at(R.CENTERS.underroot_hushbell + H.KEEPERS.keeper.at, "Hushbell keeper", 1.6):
		return false
	await settle()
	if g.flags.underroot_unaa.records.size() != 4:
		return block("records %s" % [g.flags.underroot_unaa.records])
	note("four records")
	if not await checkpoint("records"):
		return false
	# A reload wakes the player in Lebellia by design; walk back down.
	if not await enter_underroot():
		return false
	if not await go_region(Act.REGION):
		return false
	if not await legwork("lamps"):
		return false
	if not await go_region(Act.REGION):
		return false
	for step in ["listen", "relay", "custodian"]:
		if step == "custodian" and not await legwork("hushers"):
			return false
		if step == "relay":
			for night in ["night_ask", "night_gather", "night_round", "night_stones", "night_draught", "night_watch", "night_hatch"]:
				if not await legwork(night):
					return false
		if step == "relay" and not (await legwork("valves") and await legwork("names") and await go_region(Act.REGION)):
			return false
		if step == "custodian" and not await legwork("grates"):
			return false
		if step == "custodian" and not await legwork("voices"):
			return false
		if step == "custodian" and not await go_region(Act.REGION):
			return false
		# web players must win the chamber encounter before the station answers
		var enc := Act.encounter(g.vault_stage())
		if enc != "" and preload("res://scripts/underroot/campaign_policy.gd").deep_combat_enabled() and not g.deep_progress.defeated.has(enc):
			var foes: Array = g.enemies.filter(func(e): return e.has_meta("deep_foe") and e.get_meta("deep_foe") == enc)
			if foes.is_empty():
				return block("chamber encounter %s never spawned" % enc)
			if not await defeat(foes[0], enc):
				return false
		if not await talk_at(R.CENTERS[Act.REGION] + Act.SITES[step], "vault " + step, 1.6):
			return false
		if step != "custodian":
			await settle()
	var label := "Share a second copy" if "--share" in OS.get_cmdline_user_args() else "Preserve with UNAA-XII"
	if not press(label):
		return block("no choice button; stage %d buttons %s" % [g.vault_stage(), buttons()])
	await tick(5)
	await settle()
	if g.vault_stage() != 4:
		return block("vault choice did not commit")
	note("vault choice: " + str(g.flags.underroot_act.choice))
	return true

## The required final challenge: back to the Outer Watch, fight, ring, return.
func field_hold(id: String) -> bool:
	var row: Dictionary = Legwork.ACTIVITIES[id].spots[0]
	for attempt in 20:
		if Legwork.done(g.flags, id):
			note("legwork done: " + id)
			return true
		var foe: Node = null
		for e in g.enemies:
			if e.alive and e.has_meta("field_wave"):
				foe = e
				break
		if foe != null:
			if not await defeat(foe, id + " " + foe.title):
				return false
			continue
		if row.has("region") and not await go_region(row.region):
			return false
		if not await talk_at(row.at, id + " " + str(row.speaker), 1.6):
			return false
		await tick(10)
		await settle()
	return block("%s never cleared (prompt %s)" % [id, g.nearby_prompt()])

func legwork(id: String) -> bool:
	if Legwork.kind(id) == "hold":
		return await field_hold(id)
	if Legwork.kind(id) == "weave":
		var note_row: Dictionary = Legwork.ACTIVITIES[id].clue
		if note_row.has("region") and not await go_region(note_row.region):
			return false
		if not await talk_at(note_row.at, id + " note", 1.6):
			return false
		await settle()
		for i in Legwork.ACTIVITIES[id].solve:
			var turn: Dictionary = Legwork.ACTIVITIES[id].spots[i]
			if turn.has("region") and not await go_region(turn.region):
				return false
			if not await talk_at(turn.at, id + " " + str(turn.speaker), 1.6):
				return false
			await settle()
		if not Legwork.done(g.flags, id):
			return block("%s weave did not finish (journal %s)" % [id, g.quest_info()[1]])
		note("legwork done: " + id)
		return true
	if Legwork.kind(id) == "puzzle":
		var clue: Dictionary = Legwork.ACTIVITIES[id].clue
		if clue.has("region") and not await go_region(clue.region):
			return false
		if not await talk_at(clue.at, id + " rhyme", 1.6):
			return false
		await settle()
		for i in Legwork.ACTIVITIES[id].order:
			var station: Dictionary = Legwork.ACTIVITIES[id].spots[i]
			if station.has("region") and not await go_region(station.region):
				return false
			if not await talk_at(station.at, id + " " + str(station.speaker), 1.6):
				return false
			await settle()
		if not Legwork.done(g.flags, id):
			return block("%s puzzle did not solve (journal %s)" % [id, g.quest_info()[1]])
		note("legwork done: " + id)
		return true
	for i in Legwork.ACTIVITIES[id].spots.size():
		var row: Dictionary = Legwork.ACTIVITIES[id].spots[i]
		if Legwork.key(id, i) in g.flags.chests:
			continue
		if row.has("region") and not await go_region(row.region):
			return false
		if not await talk_at(row.at, id + " " + str(row.speaker), 1.6):
			return false
		await settle()
		if not Legwork.key(id, i) in g.flags.chests:
			return block("%s spot %d did not count (prompt %s; journal %s)" % [id, i, g.nearby_prompt(), g.quest_info()[1]])
	if Legwork.ACTIVITIES[id].has("choices"):
		var pick: Dictionary = Legwork.ACTIVITIES[id].choices[0]
		if not Legwork.done(g.flags, id):
			if pick.has("region") and not await go_region(pick.region):
				return false
			if not await talk_at(pick.at, id + " " + str(pick.speaker), 1.6):
				return false
			await settle()
			if not Legwork.done(g.flags, id):
				return block("%s choice did not count (prompt %s; journal %s)" % [id, g.nearby_prompt(), g.quest_info()[1]])
	note("legwork done: " + id)
	return true

func hold_bridge() -> bool:
	for id in ["posts", "relay", "tracks", "beacons", "picket", "horns", "scout_ask", "scout_signs", "scout_whistle", "scout_hold", "scout_found", "scout_book", "scout_fire", "scout_lamp", "scout_fires", "scout_tally", "scout_edge"]:
		if id == "tracks" and not await talk_at(W.ARRIVAL, "back to the plains", 1.6):
			return false
		if id == "tracks":
			await tick(30)
		if not await legwork(id):
			return false
	var bridge: GDScript = load("res://scripts/plains_bridge_defence.gd")
	if not P.holds(g.player.global_position):
		return block("Windgrass exit did not travel")
	var started_at := deaths
	for attempt in 40:
		if bridge.done(g.flags):
			break
		var foe: Node = null
		for e in g.enemies:
			if e.alive and e.has_meta("bridge_wave"):
				foe = e
				break
		if foe != null:
			if not await defeat(foe, "bridge " + foe.title):
				return false
			continue
		if not await talk_at(bridge.AT, "bridge", 1.8):
			return false
		await settle()
	if not bridge.done(g.flags):
		return block("bridge not held (prompt %s)" % g.nearby_prompt())
	note("BRIDGE HELD, knockouts there: %d, level %d" % [deaths - started_at, g.player.level])
	if not await talk_at(W.FRONTIER_EXIT, "Windgrass gate", 1.6):
		return false
	await tick(30)
	await settle()
	return W.holds(g.player.global_position) or block("Windgrass gate did not travel back")

func plains() -> bool:
	chapter = "V Great Plains"
	if not await talk_at(P.VAULT_EXIT, "vault exit", 1.6):
		return false
	await tick(30)
	if not P.holds(g.player.global_position):
		return block("vault exit did not travel (prompt %s)" % g.nearby_prompt())
	await settle()
	for id in P.ORDER:
		if not await talk_at(P.CENTER + P.SITES[id], id, 1.6):
			return false
		await settle()
		if not id in g.flags.get(P.KEY, {}).get("records", []):
			return block("no record from %s (prompt %s)" % [id, g.nearby_prompt()])
		note("record " + id)
	if not await talk_at(W.FRONTIER_EXIT, "Windgrass gate", 1.6):
		return false
	await tick(30)
	if not W.holds(g.player.global_position):
		return block("Windgrass gate did not travel")
	await settle()
	for id in W.ORDER:
		if id == "waystation" and not await hold_bridge():
			return false
		if not await talk_at(W.CENTER + W.SITES[id], id, 1.6):
			return false
		if id != "waystation":
			await settle()
		note("record " + id)
	await tick(10)
	if not Comp.complete(g.flags):
		return block("final report did not complete the campaign")
	if g.hud.windows.mode != "campaign_epilogue":
		return block("epilogue did not open")
	var credits := false
	for l in g.hud.windows.find_children("*", "Label", true, false):
		if l.text.contains("Credits"):
			credits = true
	if not credits:
		return block("credits text not found on the epilogue")
	note("EPILOGUE AND CREDITS SHOWN")
	g.hud.windows.close()
	await tick(5)
	await settle()
	if not "story_glimpse_seen" in g.flags.chests:
		return block("the last scene did not play")
	note("THE FAR TREE SEEN")
	return true

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--class="):
			klass = a.get_slice("=", 1)
		if a.begins_with("--until="):
			until = int(a.get_slice("=", 1))
		if a.begins_with("--resume="):
			resume = int(a.get_slice("=", 1))
		if a == "--free":
			sky_choice = "free"
		if a == "--assist":
			assist = true
	shape.radius = 0.3
	shape.height = 1.1
	query.shape = shape
	query.collision_mask = 1
	seed(20261222)
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	g = main.game
	g.save_path = folder.path_join("underroot-wave03.json")
	if resume > 0:
		if not g.load_game():
			quit(4)
			return
		klass = g.player.class_id
	else:
		g.new_game(klass)
	g.started = true
	g.hud.close_menus()
	await tick(30)
	var ok := true
	var stages: Array[Callable] = [chapter_one, crossing, willowmere, cloudgrove, lebellia, underroot, plains]
	for i in range(maxi(0, resume - 1), mini(until, stages.size())):
		var t := frames
		var w := words_read
		var m := walked
		var ff := fight_frames
		var fc := fights
		ok = await stages[i].call()
		print("STAGE %d %s %s game_minutes=%.1f dialog_words=%d knockouts=%d level=%d chimes=%d walk_m=%.0f fight_s=%.0f fights=%d" % [i + 1, chapter, "OK" if ok else "FAILED", (frames - t) / 3600.0, words_read - w, deaths, g.player.level, g.flags.coins, walked - m, (fight_frames - ff) / 60.0, fights - fc])
		if not ok:
			break
	print("SIMULATED: bot input instead of a human; arrival films skipped (%d); story storybooks auto-close headless; native run uses --qa flags to mirror the web campaign gates; assisted kills: %s" % [skipped_films, "none" if assists.is_empty() else ", ".join(assists)])
	print("FULL_RUN class=%s %s level=%d knockouts=%d tonics=%d reloads=%d game_minutes=%.1f %s" % [klass, ("COMPLETE" if resume == 0 else "RESUMED_COMPLETE") if ok and until >= 7 else ("PARTIAL" if ok else "BLOCKED"), g.player.level, deaths, tonics_used, reloads, frames / 3600.0, fail_reason])
	main.process_mode = Node.PROCESS_MODE_DISABLED
	g.sfx.music_on = false
	g.sfx.set_process(false)
	for child in main.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	await create_timer(.25).timeout
	main.queue_free()
	await process_frame
	quit(0 if ok and assists.is_empty() else 1)
