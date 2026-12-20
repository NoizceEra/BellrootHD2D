extends RefCounted
## Chapter V finale, the bridge defence (backlog #41): east of
## the Outer Watch the road reaches a long ancient-tech bridge
## over the windgrass gorge, other trees and floating realms on
## the horizon. Discords come in waves to hush the crossing, and
## the three cabals arrive as allies, not rivals: a Quiet Chorus
## singer with a moss-wrapped quiet bell, a Hollow Hand engineer
## with chalk on her gloves, and Rowan carrying the Court of
## Listeners' sealed road-letter. Nobody is villainised, no
## Chorling is caged or owned, nobody answers who built the
## bridge or what powers it. Narrated waves in the prompt-only
## pattern (precedent #27-#43): m24's finale is quest-based and
## no wave-combat system exists to hook without a parallel
## engine; the open-sky bridge kit (#129) placement is another
## lane. Gated on the Court proof. Own state only in
## flags.chests; done key plains_bridge_held for the epilogue.
const DONE := "plains_bridge_held"
const GATE := "plains_court_proof_seen"
## Great Plains CENTER (1300,0,400), east edge, local (38,0,-16):
## 14 m from the fox_keeper site (1328,0,394), 16 m north of the
## east road (z=400), far from Court proof (1290,0,410) and the
## waystation lantern (1471,0,411), so no prompt is swallowed.
const AT := Vector3(1338, 0, 384)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: holding the bridge is a night, not save state.
## Stage advances per interact; only the dawn commit writes DONE.
static var _stage := 0

const INTRO := "East of the Outer Watch, where the windgrass gives up and the ground falls away into a gorge full of slow cloud, the road does something roads here are not supposed to do: it keeps going, on a bridge. Long and pale and patient, ancient tech humming under its deck like a kettle thinking about singing, it crosses toward a horizon that has other trees on it — whole trees, far away, wearing their own weather — and above them, very high and very calm, floating realms drifting like islands that decided the sky was a reasonable place to live. Rowan stops at the bridgehead and takes his cap off, which for Rowan is a speech. \"There it is,\" he says. \"The crossing Sedge surveyed toward. And Bellkeeper — look at the far end.\" The far beacon is dark. And along the deck, drifting in against the wind in a way nothing honest drifts, come the first Discords, grey as unanswered letters, hushing the bridge's hum note by note. Your Chorling climbs to your shoulder and rings itself, once, defiantly, like a spoon on a cup."
const WAVE_ONE := "You are halfway down the deck, ringing Discords back into startled grey moths that scatter unharmed into the gorge cloud, when the bridgehead behind you fills with lamplight and company. The Quiet Chorus arrives first — a singer with moss in her cuffs and a quiet bell wrapped in green felt, who does not so much sing as persuade the air to be a chord. Where her note lands, Discords forget which way is down and drift off to think it over. \"We heard the crossing go quiet,\" she says, between phrases, entirely unbothered. \"Quiet is our whole subject. We thought we should come and hear it properly, together.\" The first wave breaks against her harmony and your bell like weather against a good roof, and for a moment the bridge hums whole again, and every floating realm on the horizon seems to tilt, just slightly, to listen."
const WAVE_TWO := "The second wave comes up out of the gorge instead of along the deck, and it is cleverer: it goes for the bridge's old switches, the brass-and-stone controls nobody living admits to understanding. It finds them already chalked. A Hollow Hand engineer is sitting cross-legged beside the main switch with chalk on her gloves and a sandwich in her other hand, a white handprint pressed beside every control like a signature and a promise. \"Marked them this morning,\" she says. \"A switch you have chalked is a switch you have promised to mind.\" She minds them beautifully. Each time the hush reaches for a control, she turns it — gently, the way you turn a page for someone — and the bridge answers with a deep, pleased note, and the Discords slide off the deck rails like rain off a waxed coat. \"We are not rivals tonight,\" she says, offering you half the sandwich. \"Tonight we are the people who keep the crossing. There is a difference, and it is mostly chalk.\""
const DAWN := "The last wave is the biggest and the quietest, and it comes at the hour when the sky is deciding. That is when Rowan walks out onto the deck — past you, past the singer, past the engineer — carrying a sealed letter with a ring of small ears in pale wax, and stands at the dark far beacon, and rings the bridge bell twice. Two notes. His own call, the one Sedge taught him. The silence leans in. And from somewhere past the windgrass, past the gorge, past the other trees and the drifting realms, clear as a spoon on a cup, a bell rings back. Twice. Same two notes, same pause between. The Discords stop. All of them, all at once, like a choir that has heard its cue — and then they go, unhurried and unharmed, grey moths into grey morning, as if the hush had only ever been a question and the answer was company. Rowan lights the far beacon with hands that only shake a little. The singer gives it a harmony to keep. The engineer chalks a small white hand beside its switch, so somebody has promised to mind it. And the dawn comes up over the other trees all at once, and the beacon answers it, and the bridge — ancient, unexplained, and entirely unbothered about both — hums under your feet like a road that held. \"Crossing's open,\" Rowan says, grinning, cap back on. \"Road's yours, Bellkeeper. Wander where you like — east, home, sideways. It will all still be here, and so will we.\" Your Chorling rings itself once, softly, for nobody in particular, and the light goes ahead of you down the long bright deck."
const AGAIN := "The bridge hums under the open sky, far beacon lit, a small white chalk hand beside its switch. Other trees wear their own weather on the horizon; floating realms drift above them, calm as held breath. The road is yours to wander — east, home, sideways — and the crossing holds."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Long Bridge", "East of the Outer Watch, the ancient bridge's far beacon has gone dark.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return ["[E]  The long bridge", "[E]  Hold the deck", "[E]  Mind the switches", "[E]  Ring twice"][_stage]
	elif _near(game, AGAIN_RADIUS):
		return "[E]  The crossing holds"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if _stage < 3:
			var titles := ["The Long Bridge", "The Quiet Chorus", "The Hollow Hand"]
			var texts := [INTRO, WAVE_ONE, WAVE_TWO]
			game.hud.show_dialog(titles[_stage], texts[_stage])
			_stage += 1
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_stage = 0
			game.sfx.play("quest")
			game.hud.show_dialog("The Court of Listeners", DAWN)
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Long Bridge", AGAIN)
		return true
	return false
