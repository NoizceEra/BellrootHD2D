extends RefCounted
## Chapter IV ending image (backlog #42): a lift going *up*, toward
## a place nobody in the Tree has ever walked. After UNAA-XII wakes
## (#41), back at Tender Sallow's survey lift, the cage rises past
## the Lebellia level to a survey halt where the air moves sideways
## — out, not down, the way Sedge's note pointed (#38) — and a
## route marker waits with no road beyond it yet. The hero does not
## arrive anywhere: Chapter V is not opened here, what lies beyond
## stays unanswered, and no species is the villain. Gated on UNAA
## (chain #33-#41 — nothing soft-locks). No reward; ends on a lamp
## lit for whoever comes next. State only in flags.chests.
## Prompt-only, precedent #27-#41.
const DONE := "underroot_lift_up_seen"
const GATE := "underroot_unaa_wakes_heard"
const VAULT := "underroot_lantern_vault_seen"
## Southeast of the survey lift platform (395,0,-57), clear of its
## prompt radius, of the Hushbell shelf (387,0,-63) and of Marl's
## hearth: the counterweight side of the cage, where Sallow oils
## the chain and the up-shaft breathes.
const AT := Vector3(398, 0, -60)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: the ride up is a moment, not save state.
static var _shown := false

const INTRO := "Tender Sallow is oiling the counterweight chain when you come back up the deep road, and she looks at your Chorling the way keepers look at weather. \"It hums different,\" she says. \"Three notes now. Used to be two, down here.\" She wipes her hands on her apron, slow and deliberate, and nods at the cage. \"UNAA answered, then. Or something did, and we're all too polite to name it.\" She does not ask what it said. Instead she unlocks a second brake lever, one you have never seen her touch, painted the green of deep water. \"There's a halt above the Lebellia level,\" she says. \"Survey stop. No platform, no road, no name on any charter. My grandmother's grandmother cranked one passenger up there, once, and wrote down only that the air moved sideways. Out, not down.\" She holds the gate. \"Mind the rail, Bellkeeper. We listen first. Then we look.\""
const ASCENT := "The lift goes up the way a held breath is finally spent: past the refuge lamps, past the Lebellia level with its watch-post lanterns answering each other, and then past the last survey mark in any hand you know. The root-wall thins. The warm lamplit dark gives way to a grey, rootless quiet, and the cage settles at a halt that is only a brake, a bell, and a route marker of weathered brass pointing at nothing the Tree has a word for. The air moves sideways here, steady as a river deciding, carrying a smell that is not root, not stone, not rain on leaves. Your Chorling hums the two notes, and then — unprompted, delighted — offers the third, the one the voice behind the grille offered back. Nothing answers. Not yet. Sallow stands with one hand on the brake and the other open, feeling the air, and laughs once, quietly, like a keeper who has been handed a new lamp. \"Nobody in the Tree has ever walked out there,\" she says. \"Not the owls, not the rats, not us. Whatever it is, it isn't ours to explain from a cage.\" She lights the halt lamp — the first lamp, she tells you, that this stop has ever had — and trims it the way the Lantern Keeper trims hers: for those who never found their way home, and for whoever finds this way first. \"Preserve what you cannot yet understand,\" she says, cranking you gently back down toward the lamplit dark. \"Then, when the road opens, walk it properly.\" Above you, small and steady and entirely new, the halt lamp burns on."
const ASCENT_VAULT_NOTE := "On the ride down, Sallow glances back up the shaft. \"Marl says you stood between the two rows at the Vault door,\" she says. \"Preserve or share. Whichever you chose, Bellkeeper, that lamp up there is both: kept exact, and lit where travellers can see it. The door would approve. Doors usually do, once somebody's brave enough to hang a lamp beside them.\""
const AGAIN := "Sallow waves her oil can without looking up from the chain. \"Halt lamp's still lit. I check it on the morning crank, same as the others now.\" Your Chorling hums three notes up the shaft, and the sideways air carries them somewhere no charter names. The nearest lamp burns steady over the platform rail, and above it, far above it, another one answers."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Lift Going Up", "Back at Sallow's survey lift, a second brake lever — and a halt above every charter.", AT]
	return []

static func ascent_line(flags: Dictionary) -> String:
	if VAULT in flags.get("chests", []):
		return ASCENT + "\n\n" + ASCENT_VAULT_NOTE
	return ASCENT

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Ride the lift up" if _shown else "[E]  Sallow's second lever"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  The halt lamp"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Tender Sallow", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Lift Going Up", ascent_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Tender Sallow", AGAIN)
		return true
	return false
