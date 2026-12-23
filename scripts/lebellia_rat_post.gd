extends RefCounted
## Chapter III rat post tunnels (backlog #30): below the Wayfarer
## Posthouse, rat post-runners sort Lebellia's letters by smell and
## bell-tone — and a whole tray of them has no sender at all. One is
## sealed with the ring of small ears, the wax still warm. Recognition
## only: who sends sender-less letters, and anything more about the
## mark's owners than Cloudgrove already named, stay unanswered. The
## rats are proud workers, never villains; the beat ends on a light.
## Gated on having spoken at the council hearing (#28, itself gated on
## the petition #27 — neither can soft-lock). No reward. State only in
## flags.chests. Lebellia post kit props (#64) are placed by
## lebellia_post_props.gd around this guided post-tunnel hatch.
const DONE := "lebellia_rat_post_seal_found"
const HEARING_ONE := "lebellia_hearing_spoke_one"
const HEARING_MANY := "lebellia_hearing_spoke_many"
const CLOUDGROVE_SEAL := "cloudgrove_ring_of_ears_seal"
const FOGWOOD_LETTER := "fogwood_senderless_letter"
## Southwest of the Wayfarer Posthouse (407,0,44), clear of the arrival
## road and of the council spots far north.
const AT := Vector3(403, 0, 40)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: being shown the tunnels is a moment, not save state.
static var _shown := false

const INTRO := "The post-tunnel hatch stands open beside the Wayfarer Posthouse, and a rat in a green post-runner's sash is sorting letters at a speed that suggests the letters are helping. \"Mind the tray, mind the tray — Bellkeeper! Good, you can carry the top shelf.\" She does not slow down. \"Post-runner Wicket, third tunnel, fastest nose on the south run. We sort by smell first — rain, woodsmoke, somebody's soup — then by bell-tone, for the ones written near a ringing. Address is third. Anybody can read an address.\" She taps a tray with one paw, proud and a little puzzled. \"Except these. Look. A whole tray, every morning this month, and not a sender among them. No smell of anywhere. No bell in the paper at all. They sort themselves, near enough — they all want the same shelf, and it isn't any street I run.\""
const SEAL_SEEN := "Under the tray, where it must have slipped from the morning's bundle, lies one more letter — and its seal is still warm, as if pressed a minute ago in a room with no one in it. A ring of small ears, every ear tilted the same way. You have seen that ring before%s. Wicket watches your face instead of the letter. \"You know that mark,\" she says. It is not a question, and she does not ask the next one, which is a kindness. \"Then I'll tell you the whole of what the tunnels know: the tray is never empty, the wax is never cold, and nobody — not the night run, not the deep run, not me — has ever seen a paw put them there.\" She sets the letter on its shelf, the one that is no street she runs, and trims her tunnel lamp up bright. \"Whatever shelf that is,\" she says, \"it'll be lit when they come for it. Post is post.\""
const SEAL_RECOGNITION_CLOUDGROVE := ": in Fogwood on a letter nobody admitted to filling, and again in Cloudgrove, where the desk owl gave the mark a name and no more"
const SEAL_RECOGNITION_FOGWOOD := ": in Fogwood, on a letter in a post nobody admitted to filling"
const SEAL_RECOGNITION_NEW := ", though you could not say from where — some marks you know the way you know a tune through a wall"
const AGAIN := "Wicket waves a paw without looking up from the sorting. \"Tray's full again. Wax warm again. Shelf lit again.\" She grins around a letter. \"Post is post, Bellkeeper. Mind the top shelf on your way past.\" The tunnel lamp burns steady over the tray with no senders."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	var chests: Array = flags.get("chests", [])
	return HEARING_ONE in chests or HEARING_MANY in chests

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Post Tunnels", "See how the rat post-runners sort Lebellia's letters below the Wayfarer Posthouse.", AT]
	return []

static func seal_line(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	var recognition := SEAL_RECOGNITION_NEW
	if CLOUDGROVE_SEAL in chests:
		recognition = SEAL_RECOGNITION_CLOUDGROVE
	elif FOGWOOD_LETTER in chests:
		recognition = SEAL_RECOGNITION_FOGWOOD
	return SEAL_SEEN % recognition

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  The tray with no senders" if _shown else "[E]  The rat post tunnels"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Post-runner Wicket"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		var chain: GDScript = load("res://scripts/story_chain.gd")
		if not chain.city_ready(game.flags, "tunnels"):
			game.hud.show_dialog("Post-runner Wicket", chain.city_wait(game.flags))
			return true
		if not _shown:
			_shown = true
			game.hud.show_dialog("Post-runner Wicket", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Post-runner Wicket", seal_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The seal find could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Post-runner Wicket", AGAIN)
		return true
	return false
