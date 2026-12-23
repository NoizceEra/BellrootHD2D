extends RefCounted
## Chapter II-B at Cloudgrove: the stuck skyway stops the post, so the
## marsh's news never reaches the owls (owner, round 18). Hear both crews,
## listen at the cable with Quillan the wayfinder, then bring both crews
## together. Puffernote leads the Chorling moment; every other befriended
## Chorling has its own version, and with none a wild one turns up
## (CHORLINGS.md: no Chorling is ever required). A short optional
## Puffernote bond scene follows. Lines are PROPOSED pending owner review.
## Nothing is gated, no reward, no mystery answered. State only in
## flags.chests string keys, so old saves load untouched. A save that saw
## the older one-line skyway beat keeps that key and can still play this.
const Hero := preload("res://scripts/hero.gd")

const NETTERS := "cg2b_netters_heard"
const RIGGERS := "cg2b_riggers_heard"
const LISTENED := "cg2b_cable_listened"
const DELIVERED := "cg2b_post_delivered"
const BOND := "cg2b_puffernote_bond"
## Older beat key; still written on delivery (chapter guide, council hearing).
const SKYWAY := "cloudgrove_stuck_skyway"

const PYLON_AT := Vector3(85, 0, -176.4)
const NETTER_AT := Vector3(81.6, 0, -175.2)
const RIGGER_AT := Vector3(88.4, 0, -175.2)
const QUILLAN_STAND := Vector3(83.5, 0, -176.6)
const PYLON_RADIUS := 2.0
const CREW_RADIUS := 1.6
const AGAIN_RADIUS := 1.1
const TITLE := "The Stuck Skyway"

const OVERVIEW := "The post car hangs halfway out over the cloud sea.\nA week of letters is inside. Nothing from Willowmere has reached the owls.\nTwo crews stand either side of the pylon, not looking at each other."
const NETTER_LINE := "\"Their winch,\" says the netter, before you can ask.\n\"It's been groaning for days. We told them. Did they grease it? They did not.\"\n\"I've a letter for my sister in that car.\""
const RIGGER_LINE := "\"Their knot,\" says the rigger, without looking round.\n\"Tied in the damp, swelled tight. We told them. Did they retie it? They did not.\"\n\"My lad's birthday parcel is in there.\""
const NETTER_AGAIN := "\"Still their winch.\" The netter pauses. \"Mostly.\""
const RIGGER_AGAIN := "\"Still their knot.\" The rigger pauses. \"Probably.\""
const QUILLAN_INTRO := "A young owl hops down with a chart tube nearly her own height.\n\"I'm Quillan. Wayfinder. Well, learning.\"\n\"Knots and winches can both lie. The cable can't. Let's ask it.\""

## The Chorling moment: one version per Chorling, plus the wild one ("").
## %s is the Chorling's name.
const LISTEN := {
	"puffernote": "%s stops spinning. That never happens.\nIt cups one ear to the cable, puffs up twice its size, and whistles long and far.\nThe whistle runs out over the cloud sea. A long way off, something whistles back: the Willowmere end of the road.\n%s swings its whole body round and points at the winch, then at the knot. Both.",
	"drizzlet": "%s giggles nervously and licks a drop off the cable.\nThe damp has swelled the knot. A second drip lands on the winch brake. Both.",
	"mossbell": "%s pats the knot, then the winch, as if checking two foreheads.\nOne is swollen, one is stiff. Both.",
	"hushcap": "%s goes very still and says sorry to the cable.\nThen it points, shyly, at the knot. Then at the winch.",
	"cindersong": "%s sings a loud, wrong note. The cable buzzes back in two places: knot and winch.",
	"knockroot": "%s knocks twice on the knot. Then twice on the winch. Yes, and yes.",
	"thundersnoot": "%s sneezes. The cable jumps, and two things rattle: the knot and the winch.",
	"glimmermoth": "%s settles on the knot and glows, then flutters to the winch and glows again.",
	"lilychime": "%s hums at a puddle under the pylon. In the ripples: a tight knot, a stiff winch.",
	"": "A small wild Chorling, round as a dumpling, walks the cable out and back.\nIt taps the knot, then the winch, looks at you to be sure you saw, and floats away.",
}

const RESOLVE := "You bring both crews to the pylon and say what the cable said.\n\"So it was the knot,\" says the netter. \"And the winch,\" you say.\nA long pause. \"...And the winch,\" says the netter. \"And the knot,\" says the rigger.\nSlack the winch first, then ease the knot. Four hands each. The car bumps home."
const POST_NEWS := "\nLetters spill out like leaves. Quillan reads the top one from Willowmere.\n\"The ferry runs. The kettle is on. Are the owls still listening?\"\nShe reads it twice. \"A whole week of them talking,\" she says, \"and we thought they'd gone quiet.\""
const POST_BOTTLE := "\nUnder it is a slip from a little bottle, with your name on it.\n\"I'll answer that one myself,\" says Quillan."
const POST_END := "\nShe tucks the marsh letters into her chart tube and runs them up to the owls."

const AGAIN_TIE := " The tether hums against the pylon, steady as a heartbeat."
const AGAIN_FREE := " A small new sail above the car cracks happily in the wind."
const AGAIN_LINE := "The post car comes and goes on its line. The netter greases the winch. The rigger checks the knot. Neither mentions it."
const BOND_LINE := "%s has kept one envelope and will not give it up.\nIt says: \"To whoever is waiting.\"\nSo you wait. %s looks at you for a long while, drops it in your hands, and leans on your foot.\nInside: a blank page that smells of marsh reeds. %s hums. Delivered."

static func _has(flags: Dictionary, key: String) -> bool:
	return key in flags.get("chests", [])

static func complete(flags: Dictionary) -> bool:
	return _has(flags, DELIVERED)

static func crews_heard(flags: Dictionary) -> int:
	return int(_has(flags, NETTERS)) + int(_has(flags, RIGGERS))

static func step(flags: Dictionary) -> String:
	if complete(flags):
		return "done"
	if _has(flags, LISTENED):
		return "gather"
	return "listen" if crews_heard(flags) == 2 else "crews"

static func objective(flags: Dictionary) -> Array:
	match step(flags):
		"crews":
			var at := PYLON_AT
			if crews_heard(flags) == 1:
				at = RIGGER_AT if _has(flags, NETTERS) else NETTER_AT
			return [TITLE, "The post is stuck. Hear both crews at the Cloudbell Overlook pylon  %d/2" % crews_heard(flags), at]
		"listen":
			return [TITLE, "Listen at the cable with Quillan.", PYLON_AT]
		"gather":
			return [TITLE, "Tell both crews what the cable said.", PYLON_AT]
	return []

## Puffernote leads if befriended, then the Chorling at your side, then any friend.
static func listener(flags: Dictionary) -> String:
	var friends: Array = flags.get("chorlings", [])
	if "puffernote" in friends:
		return "puffernote"
	var beside := str(flags.get("companion", ""))
	if beside in friends and LISTEN.has(beside):
		return beside
	for i in range(friends.size() - 1, -1, -1):
		if LISTEN.has(str(friends[i])):
			return str(friends[i])
	return ""

static func listen_line(flags: Dictionary, shown_name: String) -> String:
	var id := listener(flags)
	var line: String = LISTEN[id]
	return line if id == "" else line.replace("%s", shown_name)

static func post_line(flags: Dictionary) -> String:
	return RESOLVE + POST_NEWS + (POST_BOTTLE if _has(flags, "willow_bottle_sent") else "") + POST_END

static func bond_ready(flags: Dictionary) -> bool:
	return complete(flags) and "puffernote" in flags.get("chorlings", []) and not _has(flags, BOND)

## Which spot the player is standing at: "netter", "rigger", "pylon" or "".
static func _spot(game: Node) -> String:
	if not is_instance_valid(game.player):
		return ""
	var p: Vector3 = game.player.global_position
	var done := complete(game.flags)
	if p.distance_to(NETTER_AT) <= (AGAIN_RADIUS if done else CREW_RADIUS):
		return "netter"
	if p.distance_to(RIGGER_AT) <= (AGAIN_RADIUS if done else CREW_RADIUS):
		return "rigger"
	var reach := PYLON_RADIUS if not done or bond_ready(game.flags) else AGAIN_RADIUS
	return "pylon" if p.distance_to(PYLON_AT) <= reach else ""

static func prompt(game: Node) -> String:
	var spot := _spot(game)
	if spot == "netter":
		return "[E]  The net crew"
	if spot == "rigger":
		return "[E]  The winch crew"
	if spot != "pylon":
		return ""
	match step(game.flags):
		"crews":
			return "[E]  The stuck skyway"
		"listen":
			return "[E]  Listen at the cable"
		"gather":
			return "[E]  Call both crews"
	if bond_ready(game.flags):
		return "[E]  Puffernote and the last envelope"
	return "[E]  The post car"

static func again_line(flags: Dictionary) -> String:
	var sky := str(flags.get("sky", ""))
	return AGAIN_LINE + (AGAIN_TIE if sky == "tie" else (AGAIN_FREE if sky == "free" else ""))

## Transactional: keys are rolled back if the save cannot be written.
static func _commit(game: Node, keys: Array) -> bool:
	var chests: Array = game.flags.chests
	var added: Array = []
	for key in keys:
		if not key in chests:
			chests.append(key)
			added.append(key)
	if added.is_empty() or game.save_game():
		return true
	for key in added:
		chests.erase(key)
	game._deny("That could not be saved. Please try again.")
	return false

static func _say(game: Node, who: String, text: String, keys: Array) -> void:
	if not _commit(game, keys):
		return
	apply(game)
	game.sfx.play("quest")
	game.hud.show_dialog(who, text)

static func interact(game: Node) -> bool:
	var spot := _spot(game)
	if spot == "":
		return false
	var flags: Dictionary = game.flags
	var done := complete(flags)
	if spot == "netter" or spot == "rigger":
		var key := NETTERS if spot == "netter" else RIGGERS
		var who := "The Net Crew" if spot == "netter" else "The Winch Crew"
		var line := NETTER_LINE if spot == "netter" else RIGGER_LINE
		if done:
			game.hud.show_dialog(who, again_line(flags))
		elif _has(flags, key):
			game.hud.show_dialog(who, NETTER_AGAIN if spot == "netter" else RIGGER_AGAIN)
		else:
			var other := RIGGERS if spot == "netter" else NETTERS
			_say(game, who, line + ("\n\n" + QUILLAN_INTRO if _has(flags, other) else ""), [key])
		return true
	match step(flags):
		"crews":
			game.hud.show_dialog(TITLE, OVERVIEW)
		"listen":
			var id := listener(flags)
			var shown: String = game.chorling_name(id) if id != "" else ""
			_say(game, "At the Cable", listen_line(flags, shown), [LISTENED])
		"gather":
			_say(game, TITLE, post_line(flags), [DELIVERED, SKYWAY])
		_:
			if bond_ready(flags):
				var friend: String = game.chorling_name("puffernote")
				_say(game, friend, BOND_LINE.replace("%s", friend), [BOND])
			else:
				game.hud.show_dialog("The Post Car", again_line(flags))
	return true

# ---- Scenery ----------------------------------------------------------------------------------------------------

const STUCK_AT := Vector3(89.2, 2.4, -180.6)
const HOME_AT := Vector3(87.4, 1.3, -177.8)

static func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	mi.visibility_range_end = 58.0
	parent.add_child(mi)

static func _person(parent: Node3D, node_name: String, sheet: String, at: Vector3) -> void:
	var s := Sprite3D.new()
	s.name = node_name
	if ResourceLoader.exists("res://art/heroes/%s.png" % sheet): s.texture = Hero.sheet_frame(sheet, 0, 0)  # web export omits some sheets
	s.pixel_size = Hero.PIXEL
	s.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.position = at
	s.visibility_range_end = 58.0
	parent.add_child(s)

## Two crews, Quillan and the hanging post car. Visual only, no colliders.
static func build(world: Node) -> void:
	var root := Node3D.new()
	root.name = "PostRoad"
	world.add_child(root)
	_person(root, "Netter", "owl_archivist", NETTER_AT + Vector3(-0.5, 0, -0.5))
	_person(root, "Rigger", "owl_wayfinder_rain", RIGGER_AT + Vector3(0.5, 0, -0.5))
	_person(root, "Quillan", "owl_wayfinder", QUILLAN_STAND)
	# The cable runs from the pylon out past the stuck car.
	var near := HOME_AT + Vector3(0, 1.2, 0)
	var far := near + (STUCK_AT - HOME_AT) * 1.8
	_box(root, Vector3(0.05, 0.05, near.distance_to(far)), Vector3.ZERO, Color("6a5030"))
	root.get_child(root.get_child_count() - 1).transform = Transform3D(Basis.looking_at(far - near), (near + far) / 2.0)
	var car := Node3D.new()
	car.name = "PostCar"
	car.position = STUCK_AT
	root.add_child(car)
	_box(car, Vector3(0.05, 0.9, 0.05), Vector3(0, 0.75, 0), Color("6a5030"))
	_box(car, Vector3(1.1, 0.55, 0.8), Vector3.ZERO, Color("a0703c"))
	_box(car, Vector3(0.45, 0.3, 0.4), Vector3(-0.2, 0.4, 0), Color("f0e2bc"))
	_box(car, Vector3(0.35, 0.25, 0.35), Vector3(0.3, 0.38, 0.1), Color("d98c8c"))
	root.get_node("Quillan").visible = false
	# The Cloudgrove choice, worn by the mended car: a tether rope, or a sail.
	_box(car, Vector3(0.07, 1.3, 0.07), Vector3(0.5, -0.9, 0), Color("8a6a3c"))
	car.get_child(car.get_child_count() - 1).name = "Tether"
	_box(car, Vector3(0.06, 0.8, 0.7), Vector3(0.1, 1.5, 0), Color("cfe4f2"))
	car.get_child(car.get_child_count() - 1).name = "Sail"
	car.get_node("Tether").visible = false
	car.get_node("Sail").visible = false

static func apply(game: Node) -> void:
	if not is_instance_valid(game.world):
		return
	var root: Node = game.world.get_node_or_null("PostRoad")
	if root == null:
		return
	var flags: Dictionary = game.flags
	var walking: bool = game.allies.any(func(a): return a.class_id == "vega" and a.recruited)
	# She runs the letters up to the owls once they land; never doubled with the companion.
	root.get_node("Quillan").visible = not walking and not complete(flags) and crews_heard(flags) == 2
	var car: Node3D = root.get_node("PostCar")
	car.get_node("Tether").visible = complete(flags) and str(flags.get("sky", "")) == "tie"
	car.get_node("Sail").visible = complete(flags) and str(flags.get("sky", "")) == "free"
	var goal := HOME_AT if complete(flags) else STUCK_AT
	if car.position.is_equal_approx(goal):
		return
	if complete(flags) and car.is_inside_tree() and not bool(game.options.get("reduced_motion", false)):
		car.create_tween().tween_property(car, "position", goal, 1.8).set_trans(Tween.TRANS_SINE)
	else:
		car.position = goal
