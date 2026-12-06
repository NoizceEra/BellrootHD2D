extends Node
## Dungeons. The Hollow Belfry climbs for ever; the others run a few floors to a guardian and can be repeated.
## The table is in zones.gd.

const Items := preload("res://scripts/items.gd")
const Zones := preload("res://scripts/zones.gd")
const CENTRE := Vector3(0, 0, 110)                       # the Belfry's arena
const DOOR := Vector3(5.2, 0, 4.2)                       # and its entrance in Chimecross
const STAIR := CENTRE + Vector3(0, 0, -6.5)
const EXIT := CENTRE + Vector3(-7.5, 0, 5.5)
const DISCORDS := ["snarl", "shrill", "knell"]
const BOSSES := ["boss", "fogwarden", "rimewarden", "stormwarden"]

var game: Node
var id := "belfry"
var floor_no := 0        # 0 while outside
var foes: Array = []
var cleared := false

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

func enter(which := "belfry") -> bool:
	if inside() or not game.player.alive:
		return false
	if game.in_combat():
		return game._deny("Cannot enter while in combat")
	game.save_game()
	id = which
	_move(centre() + Vector3(0, 0, 2.5))
	build_floor(start_floor())
	return true

func _move(to: Vector3) -> void:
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
	floor_no = n
	cleared = false
	var boss_floor: bool = n % 5 == 0 if id == "belfry" else n >= info().floors
	var kinds: Array = []
	if boss_floor:
		kinds.append(BOSSES[(n / 5 - 1) % BOSSES.size()] if id == "belfry" else info().boss)
	else:
		for i in mini(7, 3 + n / 3 if id == "belfry" else 3 + n):
			kinds.append(DISCORDS.pick_random() if n > 2 and i == 0 else info().foes.pick_random())
	for i in kinds.size():
		var x := (i - (kinds.size() - 1) / 2.0) * 2.4
		var foe: Node3D = game._spawn(kinds[i], centre() + Vector3(x, 0, -2.0 - (i % 2) * 1.5), floor_level(n))
		foe.set_meta("belfry", true)      # an echo: it never respawns and restores no bell
		var elite_floor: bool = n % 5 == 4 if id == "belfry" else n == info().floors - 1
		if not boss_floor and elite_floor and i == kinds.size() - 1:
			foe.make_elite()
		foes.append(foe)
	game.hud.banner("%s  -  floor %d" % [info().name, n], "A guardian echo wakes" if boss_floor else "%d foes" % foes.size())

func remaining() -> int:
	return foes.filter(func(f): return f.alive).size()

func _process(_delta: float) -> void:
	if inside() and not cleared and not get_tree().paused and remaining() == 0:
		_reward()

func _reward() -> void:
	cleared = true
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
		game.flags.dungeons[id] = int(game.flags.dungeons.get(id, 0)) + 1
		if id == "undercroft":
			game.town.gain_rep(60)
	game.sfx.play("level")
	game.hud.banner("%s conquered" % info().name if final_floor() else "Floor %d cleared" % floor_no, got)
	game.save_game()

## Deeper places give better gear.
func reward_tier() -> int:
	if id == "belfry":
		return clampi(1 + floor_no / 10, 1, 4)
	return {"sunken": 1, "vault": 2, "caverns": 2, "forge": 3, "deep": 4, "undercroft": 1}[id]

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
	floor_no = 0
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
		return which != "" and enter(which)
	if cleared and not final_floor() and at.distance_to(stair()) < 2.2:
		build_floor(floor_no + 1)
		return true
	if at.distance_to(exit_spot()) < 2.0:
		leave()
		return true
	return false

func objective() -> Array:
	var title := "%s  -  floor %d" % [info().name, floor_no]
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
	return [title, "Foes remaining: %d\n%s" % [remaining(), note], target]
