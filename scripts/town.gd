extends Node
## Townsfolk, quests, loot, shops, crafting and consumables.

const Data := preload("res://scripts/data.gd")
const Items := preload("res://scripts/items.gd")
const Hero := preload("res://scripts/hero.gd")
const Unit := preload("res://scripts/unit.gd")

const REACH := 2.1

var game: Node
var sprites := {}
var marks := {}
var use_cd := 0.0

func setup(g: Node) -> void:
	game = g
	for id in Items.NPCS:
		var n: Dictionary = Items.NPCS[id]
		if n.has("prop"):
			var prop: Node3D = (load("res://art/models/%s.glb" % n.prop) as PackedScene).instantiate()
			prop.position = n.prop_at
			game.world.add_child(prop)
			var size := Vector3(2.1, 1, 0.9) if n.prop in ["stall", "forge"] else Vector3(1.1, 1, 0.9)
			game.world._collider(n.prop_at + Vector3(0, 0.5, 0), size)
			game.world._light(n.prop_at + Vector3(0, 1.4, 0.9), Color("ffc070"), 0.9, 3.5, false)
		if n.sheet != "":
			var s := Sprite3D.new()
			Unit.setup_sprite(s, Hero.sheet_frame(n.sheet, 0, 0))
			s.pixel_size = Hero.PIXEL
			s.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
			s.position = n.at
			s.modulate = n.get("tint", Color.WHITE)
			game.world.add_child(s)
			sprites[id] = s
		var high := 2.35 if n.sheet != "" else 2.6
		_label(n.at + Vector3(0, high - 0.25, 0), "%s\n<%s>" % [n.name, n.title], Color("c8ffd0"), 42)
		marks[id] = _label(n.at + Vector3(0, high + 0.35, 0), "", Color("ffd84a"), 90)

func _label(at: Vector3, text: String, color: Color, size: int) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.modulate = color
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = size
	l.outline_size = 12
	l.pixel_size = 0.0055
	l.position = at
	game.world.add_child(l)
	return l

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	use_cd = maxf(0.0, use_cd - delta)
	var frame := int(Time.get_ticks_msec() / 330)
	for id in sprites:
		var to: Vector3 = game.player.global_position - sprites[id].position
		var look := Pixel.dir_from(Vector2(to.x, to.z)) if to.length() < 3.5 else 0
		sprites[id].texture = Hero.sheet_frame(Items.NPCS[id].sheet, look, (frame + id.length()) % 4)
	for id in marks:
		marks[id].text = marker(id)

## "?" when something can be handed in, "!" when there is a new quest.
func marker(npc: String) -> String:
	var q := quest_of(npc)
	if q == "":
		return ""
	if not game.flags.quests.has(q):
		return "!"
	return "?" if can_finish(q) else ""

func nearby() -> String:
	for id in Items.NPCS:
		if game.player.global_position.distance_to(Items.NPCS[id].at) < REACH:
			return id
	return ""

func prompt() -> String:
	var id := nearby()
	if id == "":
		return ""
	return "[E]  Read the notice board" if id == "board" else "[E]  Talk to %s" % Items.NPCS[id].name

func interact() -> bool:
	var id := nearby()
	if id == "":
		return false
	game.sfx.play("ui")
	game.hud.windows.talk(id)
	return true

# ---------- quests ----------

## The quest this NPC is currently offering or waiting on, or "".
func quest_of(npc: String) -> String:
	if npc == "board":
		return "bounty"
	for q in Items.QUESTS:
		if Items.QUESTS[q].giver == npc and not game.flags.quests.get(q, {}).get("done", false) \
				and Items.QUESTS[q].get("after", []).all(func(p): return game.flags.quests.get(p, {}).get("done", false)):
			return q
	return ""

func quest_data(q: String) -> Dictionary:
	if q == "bounty":
		return Items.BOUNTIES[int(game.flags.bounty) % Items.BOUNTIES.size()]
	return Items.QUESTS[q]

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
	game.sfx.play("quest")
	game.say("Quest accepted: %s" % quest_data(q).name)
	game.save_game()
	return true

func can_finish(q: String) -> bool:
	return game.flags.quests.has(q) and not game.flags.quests[q].done and progress(q) >= quest_data(q).count

func finish(q: String) -> bool:
	if not can_finish(q):
		return false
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

func on_kill(e: Node) -> void:
	var aloft: bool = preload("res://scripts/cloudgrove.gd").holds(e.global_position) or (game.dungeon.inside() and game.dungeon.id == "undercroft")
	if preload("res://scripts/cloudgrove.gd").holds(e.global_position):
		gain_rep(2)
	for q in active_quests():
		var d := quest_data(q)
		if d.get("sky", false) and not aloft:
			continue
		if d.kind == "kill" and (e.kind == d.target or (d.target == "discord" and e.is_discord())):
			game.flags.quests[q].n = int(game.flags.quests[q].n) + 1
	var coins: int = maxi(1, int(e.xp * 0.25))
	game.flags.coins += coins
	game.float_text(e.global_position + Vector3(0, 1.4, 0), "+%d Chimes" % coins, Color("ffd84a"), 0.8)
	var id := ""
	var n := 0
	if e.is_guardian():
		id = "shard"
		n = 5
	elif Items.DROPS.has(e.kind):
		id = Items.DROPS[e.kind]
		var elite: bool = e.title.begins_with("Elder ")
		n = 2 if elite else (1 if e.is_discord() or randf() < 0.75 else 0)
	if n > 0:
		Items.add(game.flags, id, n)
		game.say("Looted %s x%d" % [Items.ITEMS[id].name, n])
	if e.is_guardian() or (e.is_discord() and randf() < 0.06):
		drop_gear(gear_tier(e.level))

## Which tier a foe of this level can leave behind.
static func gear_tier(level: int) -> int:
	if level < 18:
		return 1
	if level < 30:
		return 2
	return 3 if level < 42 else 4

## A piece matching what the player uses, favouring one not yet owned.
func drop_gear(tier := 1) -> String:
	var picks: Array = ["w_%s%d" % [game.player.weapon(), tier], "a_%s%d" % [game.player.armour(), tier]]
	for slot in ["head", "gloves", "boots", "ring", "amulet"]:
		picks.append("%s_%d" % [slot, tier])
	var missing: Array = picks.filter(func(id): return not id in Items.owned(game.flags, Items.ITEMS[id].slot))
	var id: String = (missing if not missing.is_empty() else picks).pick_random()
	Items.add(game.flags, id, 1)
	game.say("Found %s!" % Items.ITEMS[id].name)
	game.hud.banner("Treasure", Items.ITEMS[id].name)
	return id

# ---------- shops, crafting, items ----------

func buy(id: String) -> bool:
	var price: int = Items.ITEMS[id].value
	if game.flags.coins < price:
		return game._deny("Not enough Chimes")
	game.flags.coins -= price
	Items.add(game.flags, id, 1)
	game.sfx.play("quest")
	game.save_game()
	return true

func sell(id: String) -> bool:
	if Items.sell_price(id) <= 0 or Items.count(game.flags, id) < 1:
		return false
	Items.add(game.flags, id, -1)
	game.flags.coins += Items.sell_price(id)
	game.sfx.play("ui")
	game.save_game()
	return true

func craft(recipe: Array) -> bool:
	if not Items.craft(game.flags, recipe):
		return game._deny("Missing ingredients")
	game.sfx.play("bell")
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
	game.sfx.play("bell")
	game.say("Dismantled %s: %s" % [Items.ITEMS[id].name, ", ".join(materials)])
	game.save_game()
	return true

## Click on a bag item: drink it or wear it.
func use(id: String) -> bool:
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
		game.sfx.play("shield")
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
