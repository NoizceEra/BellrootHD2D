extends RefCounted
## Local lodge counters: repeatable supplies and workbench recipes, one commission per lodge.

const Items := preload("res://scripts/items.gd")
const Hero := preload("res://scripts/hero.gd")
const Unit := preload("res://scripts/unit.gd")

const DONE_KEY := "lodge_commissions"
const COUNTER_REACH := 1.7
const COUNTER_OFFSET := Vector3(0, 0, -1.05)

const LODGES := {
	"lodge_marsh": {
		"keeper": "Sedgewick", "job": "Reedkeeper", "sheet": "gatherer", "accent": Color("a7dd77"),
		"line": "The planks start to float after the second rain. The stew does not, if you eat it quickly enough.",
		"stock": {"potion_red": 25, "stew": 55},
		"commission": {"name": "Keep the Planks Dry", "line": "Bring bark for the footbridge braces.", "needs": {"bark": 3}, "gives": {"stew": 2}},
	},
	"lodge_amber": {
		"keeper": "Aster", "job": "Vane Tender", "sheet": "farmer", "accent": Color("f4bf71"),
		"line": "The wind can turn you around out there. I keep spare Homeward Chimes for folk who have had enough walking.",
		"stock": {"potion_red": 25, "home_chime": 40},
		"commission": {"name": "The Stalled Vane", "line": "Bring feathers to balance the lodge's weather vane.", "needs": {"feather": 4}, "gives": {"home_chime": 2}},
	},
	"lodge_glass": {
		"keeper": "Nacre", "job": "Glass Brewer", "sheet": "brewer", "accent": Color("9ee7ff"),
		"line": "Mist freezes on the rim here. Crack it loose before your first sip or it will sing against your teeth.",
		"stock": {"potion_blue": 25, "stew": 55},
		"commission": {"name": "Vials for the Shore", "line": "Bring mist to stop the brewing jars from icing over.", "needs": {"mist": 4}, "gives": {"potion_blue": 3}},
		"recipe": {"name": "Glass-brew Breath Draughts", "needs": {"mist": 2}, "price": 12, "gives": {"potion_blue": 2}},
	},
	"lodge_ember": {
		"keeper": "Cinderwick", "job": "Kiln Keeper", "sheet": "smith", "accent": Color("ff905f"),
		"line": "The kiln is the only heat in Emberdeep that knows when to stop. Here you can put it to use.",
		"stock": {"tonic": 60, "stew": 55},
		"commission": {"name": "Bank the Coals", "line": "Bring pith and bark for the south-side kiln.", "needs": {"pith": 3, "bark": 2}, "gives": {"tonic": 2}},
		"recipe": {"name": "Kiln-fired Thunder Cordial", "needs": {"pith": 1, "bark": 2}, "price": 16, "gives": {"tonic": 1}},
	},
	"lodge_star": {
		"keeper": "Vesper", "job": "Star Cartographer", "sheet": "sage", "accent": Color("c8b4ff"),
		"line": "A map is only useful if it tells you where you are, not just where the cartographer was.",
		"stock": {"home_chime": 40, "tonic": 60},
		"commission": {"name": "Chart the Night Wind", "line": "Bring feathers and mist for a chart that stays legible in high wind.", "needs": {"feather": 3, "mist": 2}, "gives": {"home_chime": 1, "tonic": 1}},
		"recipe": {"name": "Tune a Homeward Chime", "needs": {"feather": 2, "mist": 1}, "price": 18, "gives": {"home_chime": 1}},
	},
	"lodge_root": {
		"keeper": "Morrow", "job": "Last Lamplighter", "sheet": "lamplighter", "accent": Color("ded5f4"),
		"line": "If the lantern goes quiet, don't assume it went out. Some flames burn without telling you.",
		"stock": {"home_chime": 40, "stew": 55, "tonic": 60},
		"commission": {"name": "Fuel the Last Lantern", "line": "Bring Discord Shards to keep the lamp burning at the edge of the Root.", "needs": {"shard": 2}, "gives": {"stew": 2, "home_chime": 1}},
	},
}

static func _has(flags: Dictionary, needed: Dictionary) -> bool:
	for id in needed:
		if Items.count(flags, id) < int(needed[id]):
			return false
	return true

static func _exchange(flags: Dictionary, needs: Dictionary, gives: Dictionary) -> void:
	for id in needs:
		Items.add(flags, id, -int(needs[id]))
	for id in gives:
		Items.add(flags, id, int(gives[id]))

static func commission_done(flags: Dictionary, lodge: String) -> bool:
	var done: Variant = flags.get(DONE_KEY, {})
	return done is Dictionary and done.get(lodge, false) == true

static func buy(game: Node, lodge: String, id: String) -> bool:
	if not LODGES.has(lodge):
		return false
	var stock: Dictionary = LODGES[lodge].stock
	if not stock.has(id):
		return false
	var price := int(stock[id])
	if int(game.flags.coins) < price:
		return false
	game.flags.coins -= price
	Items.add(game.flags, id, 1)
	_confirm(game, "Bought %s." % Items.ITEMS[id].name)
	return true

static func fulfill(game: Node, lodge: String) -> bool:
	if not LODGES.has(lodge) or commission_done(game.flags, lodge):
		return false
	var task: Dictionary = LODGES[lodge].commission
	if not _has(game.flags, task.needs):
		return false
	var done: Dictionary = game.flags.get(DONE_KEY, {}) if game.flags.get(DONE_KEY, {}) is Dictionary else {}
	done[lodge] = true
	game.flags[DONE_KEY] = done
	_exchange(game.flags, task.needs, task.gives)
	_confirm(game, "Commission completed: %s." % task.name)
	return true

static func craft(game: Node, lodge: String) -> bool:
	if not LODGES.has(lodge) or not LODGES[lodge].has("recipe"):
		return false
	var recipe: Dictionary = LODGES[lodge].recipe
	var price := int(recipe.price)
	if int(game.flags.coins) < price or not _has(game.flags, recipe.needs):
		return false
	game.flags.coins -= price
	_exchange(game.flags, recipe.needs, recipe.gives)
	_confirm(game, "Made %s." % _list_text(recipe.gives))
	return true

static func _confirm(game: Node, message: String) -> void:
	game.say(message)
	game.sfx.play("quest")
	game.save_game()

static func _list_text(items: Dictionary) -> String:
	var out := PackedStringArray()
	for id in items:
		out.append("%s x%d" % [Items.ITEMS[id].name, items[id]])
	return ", ".join(out)

## The callback returns the active counter ID, checking the player's current reach.
## Recheck it at click time as a queued menu event can run after leaving the room.
static func draw_panel(w: Node, active_counter: Callable) -> void:
	var lodge: String = active_counter.call()
	if not LODGES.has(lodge):
		return
	var game: Node = w.game
	var k: Dictionary = LODGES[lodge]
	var body: Node = w.body
	var width := clampf(w.get_viewport_rect().size.x - 72.0, 210.0, 362.0)
	w.hud._heading(body, "%s  -  %s" % [k.keeper, k.job], 19, k.accent)
	w._text(body, k.line, 15, Color("f4ead4"), width)
	w.hud.divider(body)
	w.hud._heading(body, "Travel supplies", 16)
	for id in k.stock:
		var key: String = id
		var price: int = k.stock[key]
		w._button(body, "%s  |  %d Chimes" % [Items.ITEMS[key].name, price], func():
			if active_counter.call() == lodge:
				buy(game, lodge, key), width, int(game.flags.coins) >= price)
	w.hud.divider(body)
	w.hud._heading(body, "Local commission", 16)
	var task: Dictionary = k.commission
	var done := commission_done(game.flags, lodge)
	w._text(body, "%s%s" % [task.name, " (completed)" if done else ""], 15, k.accent, width)
	if not done:
		w._text(body, task.line, 14, Color("f4ead4"), width)
		w._text(body, "Bring: %s\nReward: %s" % [_list_text(task.needs), _list_text(task.gives)], 14, Color("c8c0e0"), width)
		w._button(body, "Complete commission", func():
			if active_counter.call() == lodge:
				fulfill(game, lodge), width, _has(game.flags, task.needs))
	if k.has("recipe"):
		w.hud.divider(body)
		w.hud._heading(body, "Worktable", 16)
		var recipe: Dictionary = k.recipe
		w._text(body, "%s and %d Chimes  ->  %s" % [_list_text(recipe.needs), recipe.price, _list_text(recipe.gives)], 14, Color("c8c0e0"), width)
		w._button(body, recipe.name, func():
			if active_counter.call() == lodge:
				craft(game, lodge), width, _has(game.flags, recipe.needs) and int(game.flags.coins) >= int(recipe.price))
	w._button(body, "Leave counter", w.close, width)

## All furniture stays against the back or beside the counter, never in the
## central route, the marked exit, or the pre-existing rest and chest areas.
static func furnish(world: Node, lodge: String, c: Vector3) -> void:
	var k: Dictionary = LODGES.get(lodge, {})
	if k.is_empty():
		return
	var accent: Material = world._glow(k.accent, 0.55)
	var pale: Material = world._glow(k.accent.lightened(0.28), 1.1)
	var wood: Material = world.mats.wood
	var counter := c + Vector3(0, 0, -2.22)
	world._box(counter + Vector3(0, 0.40, 0), Vector3(2.32, 0.80, 0.5), wood, true)
	world._box(counter + Vector3(0, 0.83, 0), Vector3(2.49, 0.12, 0.69), wood)
	world._box(counter + Vector3(0, 0.48, 0.256), Vector3(2.01, 0.13, 0.025), accent)
	world._box(c + Vector3(0, 0.041, -1.04), Vector3(1.46, 0.04, 0.48), accent)
	for x in [-0.72, 0.72]:
		world._cyl(counter + Vector3(x, 1.04, 0), 0.12, 0.17, 0.31, accent, 8)
	world._box(c + Vector3(0.71, 2.12, -4.21), Vector3(0.62, 1.04, 0.06), accent)
	world._box(c + Vector3(0.71, 1.66, -4.16), Vector3(0.67, 0.12, 0.04), pale)
	var keeper_at := c + Vector3(0, 0, -3.20)
	var actor := Sprite3D.new()
	Unit.setup_sprite(actor, Hero.sheet_frame(k.sheet, 0, 0))
	actor.pixel_size = Hero.PIXEL
	actor.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
	actor.position = keeper_at
	world.add_child(actor)
	var nameplate := Label3D.new()
	nameplate.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.position = keeper_at + Vector3(0, 2.17, 0)
	nameplate.text = "%s\n<%s>" % [k.keeper, k.job]
	nameplate.modulate = k.accent.lightened(0.22)
	nameplate.font_size = 32
	nameplate.outline_size = 10
	nameplate.pixel_size = 0.0055
	world.add_child(nameplate)
	# Three distinct bench props, plus a small local detail in the other rooms.
	match lodge:
		"lodge_marsh":
			for n in 5:
				var q := c + Vector3(-2.60 + n * 0.12, 0.28 + n * 0.035, -3.48 + (n % 2) * 0.10)
				world._cyl(q, 0.04, 0.055, 0.56 + n * 0.07, accent if n % 2 == 0 else wood, 6)
		"lodge_amber":
			var b := c + Vector3(2.52, 1.17, -4.15)
			world._box(b, Vector3(1.50, 0.10, 0.08), accent).rotation.z = 0.28
			world._box(b, Vector3(0.12, 0.92, 0.08), pale).rotation.z = 0.28
		"lodge_glass":
			for n in 4:
				world._cyl(c + Vector3(1.98 + n * 0.21, 1.20 + n * 0.03, -4.08), 0.08, 0.105, 0.29 + n * 0.06, pale if n % 2 == 0 else accent, 8)
		"lodge_ember":
			var b := c + Vector3(-2.42, 0.05, -3.73)
			world._box(b + Vector3(0, 0.52, 0), Vector3(1.16, 1.04, 0.62), world.mats.stone)
			world._box(b + Vector3(0, 0.43, 0.32), Vector3(0.57, 0.35, 0.04), pale)
		"lodge_star":
			for n in 5:
				world._box(c + Vector3(1.62 + n * 0.19, 1.15 + (n % 3) * 0.20, -4.05), Vector3(0.09, 0.09, 0.04), pale)
		"lodge_root":
			for x in [-2.62, 2.62]:
				world._box(c + Vector3(x, 1.65, -4.10), Vector3(0.21, 0.38, 0.19), pale)
				world._box(c + Vector3(x, 1.88, -4.10), Vector3(0.28, 0.09, 0.22), wood)
