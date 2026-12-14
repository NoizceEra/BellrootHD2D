extends Node
## Dungeons. The Hollow Belfry climbs for ever; the others run a few floors to a guardian and can be repeated.
## The table is in zones.gd.

const Items := preload("res://scripts/items.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Renaissance := preload("res://scripts/renaissance_journeys.gd")
const Zones := preload("res://scripts/zones.gd")
const CENTRE := Vector3(0, 0, 110)                       # the Belfry's arena
const DOOR := Vector3(5.2, 0, 4.2)                       # and its entrance in Chimecross
const STAIR := CENTRE + Vector3(0, 0, -6.5)
const EXIT := CENTRE + Vector3(-7.5, 0, 5.5)
const Encounters := preload("res://scripts/dungeon_encounters.gd")
enum { HAZARD_REST, HAZARD_WARNING, HAZARD_FLASH }
const BOSSES := ["boss", "fogwarden", "rimewarden", "stormwarden"]
## Finite dungeon guardians award their ordinary tier gear on each clear.
## One additional material cache is awarded only on the first completed run.
const CROWN_DUNGEONS=["frostbell","silvercistern","amberreliquary","severedroot"]
const FIRST_CLEAR_BONUSES := {
	"frostbell":{"mist":3},"silvercistern":{"lantern_amber":3},"amberreliquary":{"pith":3},"severedroot":{"shard":2},
	"sunken": {"bark": 3}, "vault": {"pith": 3},
	"caverns": {"mist": 3}, "forge": {"spark": 3},
	"undercroft": {"feather": 3}, "deep": {"shard": 2}, "siltvault":{"lantern_amber":3}
}

static func first_clear_bonus(which: String, previous_clears: int) -> Dictionary:
	return FIRST_CLEAR_BONUSES.get(which, {}).duplicate() if previous_clears == 0 else {}

var game: Node
var id := "belfry"
var expedition_modifier := ""
var oath_trial_active:=false
var oath_trial_clears:=0
var floor_no := 0        # 0 while outside
var foes: Array = []
var cleared := false
var encounter: Dictionary = {}
var hazard_phase := HAZARD_REST
var hazard_time := 0.0
var hazard_origin := Vector3.ZERO
var hazard_marker: Node3D

func inside() -> bool:
	return floor_no > 0

func info() -> Dictionary:
	return Zones.DUNGEONS[id]

func centre() -> Vector3:
	return Zones.arena(id)

func stair() -> Vector3:
	return centre() + Vector3(0, 0, -6.5)

func exit_spot() -> Vector3:
	return centre() + Vector3(-7.5, 0, 5.5)

## The last floor of a dungeon that has one.
func final_floor() -> bool:
	return info().floors > 0 and floor_no >= info().floors

## Belfry climbs resume after the last guardian beaten.
func start_floor() -> int:
	return int(game.flags.belfry) / 5 * 5 + 1 if id == "belfry" else 1

func enter(which := "belfry",trial:=false) -> bool:
	if inside() or not game.player.alive or not Zones.DUNGEONS.has(which):
		return false
	if which in CROWN_DUNGEONS:
		if door_here()!=which or game.player.level<int(Zones.DUNGEONS[which].level):
			return game._deny("Reach the doorway and the required level first")
		if is_instance_valid(game.shared_presence) and (game.shared_presence.connected or game.shared_presence.connecting or game.shared_presence.qa_expedition):
			return game._deny("These crownland dungeons are solo expeditions")
		if not game.save_game():return game._deny("Could not save expedition checkpoint")
	if which=="siltvault" and Fen.shared_active(game):
		return game._deny("Return to the solo Fen before entering Siltbound Vault")
	if which=="siltvault" and (Fen.phase(game.flags)!=3 or game.player.level<14):
		return game._deny("Restore the Listening Waters and reach level 14 first")
	if game.in_combat():
		return game._deny("Cannot enter while in combat")
	if trial and (which!="deep" or door_here()!="deep" or not Renaissance.can_trial(game.flags,game.player.level) or (is_instance_valid(game.shared_presence) and (game.shared_presence.connected or game.shared_presence.connecting))):
		return game._deny("The oath trial requires a completed legacy, level 44, solo play and the Unrung Deep doorway")
	if trial and not game.save_game():return game._deny("Could not save the trial checkpoint")
	if not trial:game.save_game()
	oath_trial_active=trial
	oath_trial_clears=0
	id = which
	expedition_modifier = Renaissance.modifier(game.flags,id)
	_move(centre() + Vector3(0, 0, 2.5))
	build_floor(start_floor())
	return true

func _move(to: Vector3) -> void:
	game.world.region_stream.update(to)
	game.world.room_stream.update(to)
	game.target = null
	game.player.global_position = to
	for a in game.allies:
		if a.recruited:
			a.global_position = to + Vector3(-1.4, 0, 0.6 * a.slot)
	game.world._follow(1.0)

## Foes follow the player's level: freely in the Belfry, within a band elsewhere.
func floor_level(n: int) -> int:
	if id == "belfry":
		return maxi(1, game.player.level - 2 + (n - 1) / 2)
	return clampi(game.player.level - 1, info().level, info().level + 8) + (n - 1) / 2

func build_floor(n: int) -> void:
	_clear_foes()
	_reset_hazard()
	floor_no = n
	cleared = false
	var boss_floor: bool = n % 5 == 0 if id == "belfry" else n >= info().floors
	var lineup: Array
	if boss_floor:
		encounter = {}
		if oath_trial_active:
			var profile:=Renaissance.trial_profile(game.flags,n)
			encounter=Encounters.make_plan(id,n,info().foes,0,profile)
			hazard_time=Encounters.FIRST_DELAY
		var guardian: String = BOSSES[(n / 5 - 1) % BOSSES.size()] if id == "belfry" else info().boss
		lineup = [{"kind": guardian, "spot": Vector2(0, -2.0)}]
	else:
		var count := mini(7, 3 + n / 3 if id == "belfry" else 3 + n)
		encounter = Encounters.make_plan(id, n, info().foes, count, Renaissance.trial_profile(game.flags,n) if oath_trial_active else expedition_modifier)
		lineup = encounter.foes
		hazard_time = Encounters.FIRST_DELAY
	for i in lineup.size():
		var entry: Dictionary = lineup[i]
		var spot: Vector2 = entry.spot
		var foe: Node3D = game._spawn(entry.kind, centre() + Vector3(spot.x, 0, spot.y), floor_level(n))
		foe.set_meta("belfry", true)      # an echo: it never respawns and restores no bell
		var elite_floor: bool = n % 5 == 4 if id == "belfry" else n == info().floors - 1
		if not boss_floor and elite_floor and i == lineup.size() - 1:
			foe.make_elite()
		foes.append(foe)
	var introduction: String = "A guardian echo wakes" if boss_floor and not oath_trial_active else "%s: %s" % [encounter.name, encounter.tip]
	game.hud.banner("%s  -  floor %d" % [info().name, n], introduction)

func remaining() -> int:
	return foes.filter(func(f): return f.alive).size()

func _process(delta: float) -> void:
	if not inside() or cleared or get_tree().paused:
		return
	if remaining() == 0:
		_reward()
	elif game.player.alive and encounter.get("hazard", "") != "":
		_tick_hazard(delta)

func _tick_hazard(delta: float) -> void:
	hazard_time -= delta
	if hazard_time > 0.0:
		return
	var kind: String = encounter.hazard
	match hazard_phase:
		HAZARD_REST:
			hazard_origin = Encounters.mark(kind, centre(), game.player.global_position)
			hazard_marker = Encounters.visual(kind)
			hazard_marker.position = hazard_origin
			game.world.add_child(hazard_marker)
			game.sfx.play("bell")
			hazard_phase = HAZARD_WARNING
			hazard_time = Encounters.WARNING_SECONDS
		HAZARD_WARNING:
			Encounters.flash(hazard_marker)
			# These glyphs threaten the player, not companions who can't read them.
			if Encounters.contains(kind, hazard_origin, game.player.global_position):
				var pressure := minf(5.0 + floor_level(floor_no) * 0.8, game.player.max_hp * 0.16)
				game.player.take_damage(pressure, "none")
			hazard_phase = HAZARD_FLASH
			hazard_time = Encounters.FLASH_SECONDS
		HAZARD_FLASH:
			_reset_hazard()
			hazard_time = Encounters.REPEAT_DELAY

func _reset_hazard() -> void:
	if is_instance_valid(hazard_marker):
		hazard_marker.hide()
		hazard_marker.queue_free()
	hazard_marker = null
	hazard_time = 0.0
	hazard_phase = HAZARD_REST

func _reward() -> void:
	cleared = true
	_reset_hazard()
	if oath_trial_active and game.player.alive and floor_no==oath_trial_clears+1:oath_trial_clears+=1
	var coins: int = 12 * floor_no if id == "belfry" else (6 + info().level) * floor_no
	game.flags.coins += coins
	var got := "+%d Chimes" % coins
	if (id == "belfry" and floor_no % 5 == 0) or final_floor():
		var item := prize_of(reward_tier())
		Items.add(game.flags, item, 1)
		got += "   %s" % Items.ITEMS[item].name
		game.say("Found %s!" % Items.ITEMS[item].name)
	if id == "belfry":
		game.flags.belfry = maxi(int(game.flags.belfry), floor_no)
	elif final_floor():
		var previous_clears: int = int(game.flags.dungeons.get(id, 0))
		for material in first_clear_bonus(id, previous_clears):
			var amount: int = int(FIRST_CLEAR_BONUSES[id][material])
			Items.add(game.flags, material, amount)
			got += "   First-clear: +%d %s" % [amount, Items.ITEMS[material].name]
		game.flags.dungeons[id] = previous_clears + 1
		if Renaissance.complete(game.flags,id,expedition_modifier):
			got += "   Expedition ready to claim"
		if id == "undercroft":
			game.town.gain_rep(60)
	var trial_reward:=false
	var prior_coins:int=game.flags.coins
	if oath_trial_active and final_floor() and oath_trial_clears==info().floors:
		trial_reward=Renaissance.complete_trial(game.flags,game.player.level,oath_trial_clears)
	if not game.save_game() and trial_reward:
		game.flags.coins=prior_coins
		Renaissance.state(game.flags).erase("oath_trial")
		trial_reward=false
		game._deny("Oath trial reward could not be saved; retry the trial after restoring save access")
	if trial_reward:
		got+="   Oath fulfilled: +%d Chimes" % Renaissance.OATH_TRIAL_COINS
	game.sfx.play("level")
	game.hud.banner("%s conquered" % info().name if final_floor() else "Floor %d cleared" % floor_no, got)

## Deeper places give better gear.
func reward_tier() -> int:
	if id == "belfry":
		return clampi(1 + floor_no / 10, 1, 4)
	return {"sunken": 1, "vault": 2, "caverns": 2, "forge": 3, "deep": 4, "undercroft": 1, "siltvault":1,"frostbell":2,"silvercistern":2,"amberreliquary":3,"severedroot":3}[id]

## Something of this tier, not yet owned if possible.
func prize_of(tier: int) -> String:
	var picks: Array = Items.ITEMS.keys().filter(func(item): return Items.ITEMS[item].kind == "gear" and Items.ITEMS[item].get("tier", -1) == tier)
	var fresh: Array = picks.filter(func(item): return not item in Items.owned(game.flags, Items.ITEMS[item].slot))
	return (fresh if not fresh.is_empty() else picks).pick_random()

func _clear_foes() -> void:
	for f in foes:
		game.enemies.erase(f)
		if game.target == f:
			game.target = null
		f.alive = false
		f.visible = false
		f.process_mode = Node.PROCESS_MODE_DISABLED
		# spells already in flight may still look at it for a moment
		get_tree().create_timer(3.0).timeout.connect(f.queue_free)
	foes.clear()

## Ends the run. `home` puts the party back at the door.
func leave(home := true) -> void:
	if not inside():
		return
	_clear_foes()
	_reset_hazard()
	encounter = {}
	floor_no = 0
	expedition_modifier = ""
	oath_trial_active=false
	oath_trial_clears=0
	if home:
		_move(info().door + Vector3(0, 0, 1.4))
		game.save_game()

## The dungeon whose door the player stands at, or "".
func door_here() -> String:
	for which in Zones.DUNGEONS:
		if game.player.global_position.distance_to(Zones.DUNGEONS[which].door) < 2.0:
			return which
	return ""

func prompt() -> String:
	var at: Vector3 = game.player.global_position
	if not inside():
		var which := door_here()
		if which == "":
			return ""
		var d: Dictionary = Zones.DUNGEONS[which]
		if which=="siltvault" and Fen.shared_active(game):
			return "[E]  Open shared Siltbound Vault (party of 2-4)"
		if which=="siltvault" and Fen.phase(game.flags)!=3:
			return "Siltbound Vault - restore the Listening Waters first"
		if which == "belfry":
			return "[E]  Climb the Hollow Belfry  (floor %d)" % (int(game.flags.belfry) / 5 * 5 + 1)
		return "[E]  Enter the %s  (level %d, %d floors)" % [d.name, d.level, d.floors]
	if cleared and not final_floor() and at.distance_to(stair()) < 2.2:
		return "[E]  Climb to floor %d" % (floor_no + 1)
	if at.distance_to(exit_spot()) < 2.0:
		return "[E]  Leave the %s" % info().name
	return ""

func interact() -> bool:
	var at: Vector3 = game.player.global_position
	if not inside():
		var which := door_here()
		if which=="siltvault" and Fen.shared_active(game):
			game.shared_presence._send({"type":"dungeon_open"})
			return true
		return which != "" and enter(which)
	if cleared and not final_floor() and at.distance_to(stair()) < 2.2:
		build_floor(floor_no + 1)
		return true
	if at.distance_to(exit_spot()) < 2.0:
		leave()
		return true
	return false

func objective() -> Array:
	var title := "%s  -  floor %d" % [Renaissance.oath_trial(game.flags).get("name",info().name) if oath_trial_active else info().name, floor_no]
	var note: String = "Best floor %d" % int(game.flags.belfry) if id == "belfry" else "Floor %d of %d" % [floor_no, info().floors]
	if cleared:
		if final_floor():
			return [title, "Conquered. Leave by the\nsouth-west door.", exit_spot()]
		return [title, "Cleared. Take the north stair,\nor leave by the south-west door.\n" + note, stair()]
	var target: Vector3 = centre()
	for f in foes:
		if f.alive:
			target = f.global_position
			break
	var advice := ""
	if not encounter.is_empty():
		if hazard_phase == HAZARD_WARNING:
			advice = "\nLane marked: step sideways!" if encounter.hazard == "lanes" else "\nRune locked: leave the circle!"
		else:
			advice = "\n%s: %s" % [encounter.name, encounter.tip]
	return [title, "Foes remaining: %d\n%s%s" % [remaining(), note, advice], target]
