extends RefCounted
## Chapter I guardian shrines (I-07): the Frozen Peal (Rimeshelf, PR #49)
## and Thunder Toll (Storm Crown, PR #48) shrines, plus Hoarwen's and Cog's
## trail markers, become small, warm oddities to examine. Bible guardrails:
## the old keepers were sad and tired, never monsters; Rimeshelf keeps
## sounds in ice and Storm Crown shows sights that can't be real, and
## neither is explained; no open mystery (Bell maker/crack, Listener,
## Chorling origins) is answered. State lives only in flags.chests string
## keys, so existing saves load unchanged. No rewards, no gates: examining
## is its own quiet beat, and every spot ends on a lit light. Marker lines
## are left notes, so Hoarwen's and Cog's own talk/shop are untouched.
const FROZEN_SHRINE_SEEN := "rimeshelf_frozen_peal_shrine"
const FROZEN_SHRINE_RESTORED := "frozen_peal_shrine_heard_restored"
const HOARWEN_MARKER_SEEN := "rimeshelf_hoarwen_marker"
const THUNDER_SHRINE_SEEN := "stormcrown_thunder_toll_shrine"
const THUNDER_SHRINE_RESTORED := "thunder_toll_shrine_heard_restored"
const COG_MARKER_SEEN := "stormcrown_cog_marker"
## Prop positions from scenery.gd _rimeshelf_story() / _stormcrown_story().
const FROZEN_SHRINE_AT := Vector3(-12.0, 0, -45.0)
const HOARWEN_MARKER_AT := Vector3(-19.0, 0, -41.0)
const THUNDER_SHRINE_AT := Vector3(96.0, 0, -45.0)
const COG_MARKER_AT := Vector3(86.0, 0, -8.0)
const RADIUS := 2.4

const FROZEN_LINE := "The Frozen Peal's shrine: a silver bell kept in a shell of clear ice, and offerings of mittens, a woollen scarf, and one flask of something warm, still warm. If you press an ear close, the ice holds a note the way a held breath holds a word. The old keeper was not a monster, whatever the road songs say. Only cold, and tired, and guarding a sound they were afraid would melt. You leave the ice as you found it. The ice lantern beside the shrine is lit, and its light turns the snow the colour of early morning."
const FROZEN_AFTER_LINE := "The Frozen Peal's shrine, with the ice shell thinned to lace now and the bell breathing frost in and out like a sleeper. Fresh offerings: mittens, a scarf, and a note in careful letters: \"WE HEARD IT. THANK YOU.\" The ice lantern burns warm. Whoever kept this bell is, somewhere, a little less cold."
const FROZEN_AGAIN := "Mittens, a scarf, one warm flask, and a lit ice lantern. The Rimeshelf keeps its small kindnesses where the trail can find them."
const FROZEN_AGAIN_AFTER := "The ice shell is lace now, the bell breathing frost like a sleeper, and the ice lantern burns warm. Mittens, a scarf, and a note that says thank you."
const HOARWEN_LINE := "Hoarwen's road marker: a bell glyph cut in stone, a traveller's scarf tied round it against the wind, and a note weighted with a pebble. \"Hush. If you listen, the snow still remembers the old peal. It sounds different to everyone, and I have stopped arguing about which hearing is the true one. Sit a while. Weary listeners are welcome. — H.\" The little niche light in the stone is lit, the way it always is, for whoever comes up the trail after dark."
const HOARWEN_AGAIN := "The scarf has been retied, the note tucked dry under its pebble, and the niche light is lit again. Hoarwen tends this corner of the road the way you tend a garden."
const THUNDER_LINE := "The Thunder Toll's shrine: a brass bell under a roof of lightning rods, and offerings of copper wire, a jar of rainwater, and one very brave umbrella. Between thunderclaps, the charged stone hums a note you feel in your teeth. The old keeper was not a monster, whatever the road songs say. Only sleepless, and startled, and guarding a sound that would not sit still. You leave the rods as you found them. The safety light beside the shrine is lit, steady as a held hand."
const THUNDER_AFTER_LINE := "The Thunder Toll's shrine, with the brass bell swaying gentle now and the rods ticking soft as cooling kettles. Fresh offerings: copper wire, a jar of rainwater, and a note in wobbly letters: \"WE HEARD IT. SORRY ABOUT THE UMBRELLA.\" The safety light burns warm. Whoever kept this bell is, somewhere, a little less startled."
const THUNDER_AGAIN := "Copper wire, a jar of rainwater, one brave umbrella, and a lit safety light. The Storm Crown keeps its small kindnesses where the road can find them."
const THUNDER_AGAIN_AFTER := "The brass bell sways gentle, the rods tick soft as cooling kettles, and the safety light burns warm. Copper wire, rainwater, and one very brave umbrella."
const COG_LINE := "Cog's trail marker: a brass cog taller than you, a gold bolt at its heart, and a logbook in a waxed pouch, chained against the wind. The last entry, in Cog's quick hand: \"Flash at dusk. Saw rooftops on the far bough again. Or a weather front wearing rooftops. Either way: noted, dated, and NOT argued about until witnesses compare notes. Experiments continue. Whiskers: unburned.\" Underneath, smaller: \"Safety light stays lit. That part is not an experiment. — Cog\" It is lit."
const COG_AGAIN := "The logbook has a new entry, mostly exclamation marks, and the safety light is lit again. Cog tends this corner of the road the way you tend a garden, only with more copper."

static func _near(game: Node, at: Vector3) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= RADIUS

static func prompt(game: Node) -> String:
	if _near(game, FROZEN_SHRINE_AT):
		return "[E]  The Frozen Peal shrine"
	if _near(game, HOARWEN_MARKER_AT):
		return "[E]  Hoarwen's road marker"
	if _near(game, THUNDER_SHRINE_AT):
		return "[E]  The Thunder Toll shrine"
	if _near(game, COG_MARKER_AT):
		return "[E]  Cog's trail marker"
	return ""

static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("That small moment could not be saved. Please try again.")
	return false

static func _examine(game: Node, key: String, title: String, first: String, again: String) -> bool:
	if key in game.flags.chests:
		game.hud.show_dialog(title, again)
	elif _commit(game, key):
		game.hud.show_dialog(title, first)
	return true

## A shrine visit: the quiet first hearing before that guardian's bell is
## restored, a warmer first hearing once it rings again (even for a
## visitor who came early), then a short reread that matches the bell.
static func _visit_shrine(game: Node, title: String, guardian: String, seen: String, heard_restored: String, line: String, after_line: String, again: String, again_after: String) -> bool:
	var restored: bool = guardian in game.flags.get("bells_restored", [])
	if restored and not heard_restored in game.flags.chests:
		var added: Array = []
		for key in [seen, heard_restored]:
			if not key in game.flags.chests:
				game.flags.chests.append(key)
				added.append(key)
		if game.save_game():
			game.hud.show_dialog(title, after_line)
		else:
			for key in added:
				game.flags.chests.erase(key)
			game._deny("That small moment could not be saved. Please try again.")
		return true
	if seen in game.flags.chests:
		game.hud.show_dialog(title, again_after if restored else again)
		return true
	return _examine(game, seen, title, line, again)

static func interact(game: Node) -> bool:
	if _near(game, FROZEN_SHRINE_AT):
		return _visit_shrine(game, "The Frozen Peal Shrine", "rimewarden",
			FROZEN_SHRINE_SEEN, FROZEN_SHRINE_RESTORED,
			FROZEN_LINE, FROZEN_AFTER_LINE, FROZEN_AGAIN, FROZEN_AGAIN_AFTER)
	if _near(game, HOARWEN_MARKER_AT):
		return _examine(game, HOARWEN_MARKER_SEEN, "Hoarwen's Road Marker", HOARWEN_LINE, HOARWEN_AGAIN)
	if _near(game, THUNDER_SHRINE_AT):
		return _visit_shrine(game, "The Thunder Toll Shrine", "stormwarden",
			THUNDER_SHRINE_SEEN, THUNDER_SHRINE_RESTORED,
			THUNDER_LINE, THUNDER_AFTER_LINE, THUNDER_AGAIN, THUNDER_AGAIN_AFTER)
	if _near(game, COG_MARKER_AT):
		return _examine(game, COG_MARKER_SEEN, "Cog's Trail Marker", COG_LINE, COG_AGAIN)
	return false
