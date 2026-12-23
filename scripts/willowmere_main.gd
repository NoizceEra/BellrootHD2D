extends RefCounted
## Chapter II-A main-quest activities (owner round 21, docs/story/PACING.md):
## seven letters along the quay, a tide crossing read from lantern signals,
## and the turtle count. Cozy: nothing fails, a wrong lantern just asks again.
## The old accounts of the Silence are never settled. State is flags.chests
## string keys only. Saves where the turtles already sent the hero on are
## never asked. All names and lines here are PROPOSED for owner review.
const Row := preload("res://scripts/willowmere_row.gd")
const Garden := preload("res://scripts/willowmere_garden.gd")
const C := Vector3(-100, 0, -75)
const RADIUS := 1.6

const LETTERS := "willowmere_seven_letters"
const CROSSING := "willowmere_tide_crossing"
const COUNT := "willowmere_turtle_count"
const FIRST_PREFIX := "willowmere_count_first_"

const NETS := [
	{"at": C + Vector3(-14, 0, 16), "count": 2, "line": "Two bottles are snagged in the west net, seals unbroken. The tide brought them back. Nothing came down to take them up."},
	{"at": C + Vector3(14, 0, 16), "count": 2, "line": "Two more knock against the east quay. One is addressed to \"the owl who likes my handwriting.\" It has waited a while."},
	{"at": C + Vector3(-18, 0, -10.5), "count": 2, "line": "Two lie in the north reeds, where the post skiff turns round. Its rope is coiled dry. The collector stopped coming here first."},
	{"at": C + Vector3(17, 0, -14), "count": 1, "line": "The last one sits in the hollow of a root, set there carefully, as if someone below was asked to hand it up and could not. Seven. The post stops at the water's far side."},
]

const MAST := C + Vector3(5.5, 0, 14.1)
const POSTS := {
	"reed": {"at": C + Vector3(-9, 0, 16), "name": "Reed lantern"},
	"lily": {"at": C + Vector3(10, 0, 16), "name": "Lily lantern"},
	"shell": {"at": C + Vector3(17, 0, 2), "name": "Shell lantern"},
}
const RULES := "Pebble's aunt ties her shell on tight. \"The clan is out on the flats and the water is coming up. They signal, you answer. One long flash: light the reed lantern, on the west quay. Two short: the lily lantern, east of the landing. Three quick: the shell lantern, on the far east bank. Slow is fine. Wrong is only slow.\""
const SIGNALS := [["lily", "Across the water: two short flashes."], ["shell", "Across the water: three quick flashes."], ["reed", "Across the water: one long flash."]]
const CROSSED := "The last skiff noses in and a dozen small turtles climb out, counting each other loudly and getting different numbers. \"All of us,\" says Pebble's aunt at last. \"We'll leave the lanterns up. Next time somebody else will be out there.\""

const WAITS := [
	{"at": Row.BASE + Vector3(6, 0, 7), "name": "The first count", "line": "\"My grandmother told it so: the water went still, and the bells after it. Or the bells first. She would not say which, and I did not ask twice.\""},
	{"at": Garden.BASE + Vector3(6, 0, 7), "name": "The second count", "line": "\"The gardeners have it that nothing stopped at all. Everyone stopped listening at once, and called that the Silence because it was kinder.\""},
	{"at": C + Vector3(6, 0, -8), "name": "The third count", "line": "\"The boatmen say the birds flew low for three days before. The old ones call that weather. The older ones call it nothing and change the subject.\""},
]
const CHOICES := [C + Vector3(2, 0, -5), C + Vector3(5.5, 0, -5), C + Vector3(12, 0, -2.5)]
const CHOICE_LINE := "You write that one first and leave room under it. Three counts, one page, no line through any of them."
const ECHO := [
	" \"And you wrote the still water first. Tell the owls that.\"",
	" \"And you wrote the not-listening first. Tell the owls that.\"",
	" \"And you wrote the low birds first. Tell the owls that.\"",
]

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func net_key(i: int) -> String:
	return "willowmere_letters_%d" % (i + 1)

static func wait_key(i: int) -> String:
	return "willowmere_wait_%d" % (i + 1)

static func letters_found(flags: Dictionary) -> int:
	var total := 0
	for i in NETS.size():
		if net_key(i) in _chests(flags):
			total += NETS[i].count
	return total

static func waits_done(flags: Dictionary) -> int:
	var total := 0
	for i in WAITS.size():
		if wait_key(i) in _chests(flags):
			total += 1
	return total

static func echo(flags: Dictionary) -> String:
	for i in CHOICES.size():
		if FIRST_PREFIX + str(i + 1) in _chests(flags):
			return ECHO[i]
	return ""

## In-memory only: crossing round and half-finished sits are moments.
static var _round := -1
static var _sitting := -1

static func reset() -> void:
	_round = -1
	_sitting = -1

static func next_line(flags: Dictionary, step: String) -> String:
	match step:
		"letters":
			return "Trace the unanswered letters around the Willowmere quays (%d of 7)." % letters_found(flags)
		"crossing":
			return "Help Pebble's clan across the flood. Start at the signal mast by the landing."
		"waits":
			return "Sit the turtle count: hear three older accounts (%d of 3)." % waits_done(flags) if waits_done(flags) < 3 else "Choose which account to write first, at the count stones."
	return ""

static func target(flags: Dictionary, step: String) -> Vector3:
	var chests := _chests(flags)
	match step:
		"letters":
			for i in NETS.size():
				if not net_key(i) in chests:
					return NETS[i].at
		"crossing":
			return POSTS[SIGNALS[_round][0]].at if _round >= 0 else MAST
		"waits":
			for i in WAITS.size():
				if not wait_key(i) in chests:
					return WAITS[i].at
			return CHOICES[1]
	return MAST

static func _step(game: Node) -> String:
	return load("res://scripts/story_chain.gd").willow_step(game.flags)

static func _near(game: Node, at: Vector3, radius := RADIUS) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

## [prompt, kind, index] for the activity in reach, or [] when there is none.
static func _spot(game: Node) -> Array:
	var chests := _chests(game.flags)
	match _step(game):
		"letters":
			for i in NETS.size():
				if not net_key(i) in chests and _near(game, NETS[i].at):
					return ["[E]  Check the net", "net", i]
		"crossing":
			if _near(game, MAST):
				return ["[E]  Signal mast", "mast", 0]
			if _round >= 0:
				for id in POSTS:
					if _near(game, POSTS[id].at):
						return ["[E]  Light the " + str(POSTS[id].name).to_lower(), "post", id]
		"waits":
			for i in WAITS.size():
				if not wait_key(i) in chests and _near(game, WAITS[i].at):
					return ["[E]  Stay until the count is done" if _sitting == i else "[E]  Sit for the count", "wait", i]
			if waits_done(game.flags) == WAITS.size():
				for i in CHOICES.size():
					if _near(game, CHOICES[i], 1.3):
						return ["[E]  Write %s first" % str(WAITS[i].name).to_lower(), "first", i]
	return []

static func prompt(game: Node) -> String:
	_refresh(game)
	var spot := _spot(game)
	return "" if spot.is_empty() else spot[0]

static func _commit(game: Node, keys: Array) -> bool:
	var added: Array = keys.filter(func(k): return not k in game.flags.chests)
	game.flags.chests.append_array(added)
	if game.save_game():
		return true
	for key in added:
		game.flags.chests.erase(key)
	game._deny("That could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	var spot := _spot(game)
	if spot.is_empty():
		return false
	var i: Variant = spot[2]
	match spot[1]:
		"net":
			var keys := [net_key(i)]
			var last := letters_found(game.flags) + int(NETS[i].count) >= 7
			if last:
				keys.append(LETTERS)
			if _commit(game, keys):
				game.sfx.play("quest")
				game.hud.show_dialog("Seven letters" if last else "A returned letter", NETS[i].line)
		"mast":
			if _round < 0:
				_round = 0
				game.hud.show_dialog("The Signal Mast", RULES + "\n\n" + SIGNALS[0][1])
			else:
				game.hud.show_dialog("The Signal Mast", RULES + "\n\n" + SIGNALS[_round][1])
		"post":
			if i != SIGNALS[_round][0]:
				game.hud.toast("The flashes go on. Read them again at the mast.")
			elif _round < SIGNALS.size() - 1:
				_round += 1
				game.sfx.play("quest")
				game.hud.show_dialog(POSTS[i].name, "A skiff turns toward your light and lands. " + SIGNALS[_round][1])
			elif _commit(game, [CROSSING]):
				_round = -1
				game.sfx.play("quest")
				_refresh(game)
				game.hud.show_dialog("The Tide Crossing", CROSSED)
		"wait":
			if _sitting != i:
				_sitting = i
				game.hud.show_dialog(WAITS[i].name, "You sit where the old ones sit. Nothing happens for a good long while, and that is the first part of it.")
			elif _commit(game, [wait_key(i)]):
				_sitting = -1
				game.sfx.play("quest")
				game.hud.show_dialog(WAITS[i].name, WAITS[i].line)
		"first":
			if _commit(game, [FIRST_PREFIX + str(i + 1), COUNT]):
				game.sfx.play("quest")
				game.hud.show_dialog("The Turtle Count", CHOICE_LINE)
	return true

## Town change: the clan's lanterns stay lit after the crossing.
static func _refresh(game: Node) -> void:
	if not game.world.region_stream.live.has("willowmere"):
		return
	var marker: Node = game.world.region_stream.live.willowmere.root.get_node_or_null("ClanLanterns")
	if is_instance_valid(marker):
		marker.visible = CROSSING in _chests(game.flags)

## Small markers only, no collision.
static func build(world: Node, mats: Dictionary) -> void:
	var spots: Array = NETS.map(func(n): return n.at) + WAITS.map(func(w): return w.at) + CHOICES + [MAST]
	for id in POSTS:
		spots.append(POSTS[id].at)
	for at in spots:
		var back: Vector3 = at + Vector3(0, 0, -0.8)
		world._box(back + Vector3(0, .35, 0), Vector3(.14, .7, .14), mats.wood)
		world._box(back + Vector3(0, .8, 0), Vector3(.26, .22, .26), mats.seed_glow)
	var clan := Node3D.new()
	clan.name = "ClanLanterns"
	clan.visible = false
	world.add_child(clan)
	for x in [-6.0, -3.0, 3.0, 6.0]:
		var lamp := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(.3, .3, .3)
		box.material = mats.gold
		lamp.mesh = box
		lamp.position = C + Vector3(x, 1.5, 17.4)
		clan.add_child(lamp)
