extends RefCounted
## Chapter I inn mailbox: Wren's letters wait in inn mailboxes (bible,
## COMPANIONS/BEATS owner decision). The foundry inn_mailbox prop (PR #46,
## scenery.gd _chimecross_story) becomes readable: before the four-bell
## chorus it holds only village post; after the chorus, Wren's first letter
## is waiting. State lives only in flags.chests string keys, so existing
## saves load unchanged. No reward, no gate, no mystery answered: the letter
## is about keeping roads open and coming home, and it ends on a light.
const LETTER_READ := "inn_mailbox_wren_letter_1"
## Wren's second letter and gift, once the owls have been answered. What she
## sends depends on the Cloudgrove choice (owner, round 18). Lines approved by the owner 2026-12-23.
const OWL_LETTER_READ := "inn_mailbox_wren_letter_cloudgrove"
const OWL_LETTERS := {
	"tie": ["stew", "A parcel, tied with garden twine. \"I hear the owls kept their knot. So I kept mine. Stew, two jars: eat one with somebody. The kettle is on. - Wren\""],
	"free": ["tonic", "A parcel, loose in its paper. \"I hear the owls let go of the branch. Brave of them. Two tonics for windy places: come down and tell me how it looks. The kettle is on. - Wren\""],
}
## Prop position from scenery.gd _chimecross_story().
const MAILBOX_AT := Vector3(-7.5, 0, -6.5)
const RADIUS := 2.4
const Items := preload("res://scripts/items.gd")

const BEFORE_LINE := "The inn mailbox, freshly painted, with a slot for every traveller who might ever need one. Inside: a seed catalogue, a bill for lamp oil, and a postcard of somewhere with too much sky. Nothing for you. Yet. The little lantern over the box is lit, the way it is every night, in case somebody comes home late."
const LETTER_LINE := "One letter, in handwriting you know better than your own. \"Bellkeeper. If you are reading this, the bells are singing and you are still walking, so I will keep this short. Roads do not stay open by themselves. They stay open because somebody keeps choosing them. Choose them kindly. Rest at inns. Let people feed you. And when the road bends back toward Chimecross, follow it without arguing: the kettle will be on, and I will want the whole story, including the parts you cannot explain yet. Especially those. — Wren\" Under her name, in smaller letters: \"P.S. The mailbox lantern is yours to light, wherever you find one. That is the whole job. That was always the whole job.\""
const LETTER_AGAIN := "Wren's letter, folded soft as cloth now from rereading. \"The mailbox lantern is yours to light, wherever you find one.\" You light it. Somewhere down the road, another inn, another mailbox, another small light answering."

static func stage(flags: Dictionary) -> String:
	if LETTER_READ in flags.get("chests", []):
		return "read"
	if bool(flags.get("chorus", false)):
		return "waiting"
	return "before"

static func owl_letter_waiting(flags: Dictionary) -> bool:
	var chests: Array = flags.get("chests", [])
	return LETTER_READ in chests and not OWL_LETTER_READ in chests and "cg2b_post_delivered" in chests and OWL_LETTERS.has(str(flags.get("sky", "")))

static func _near(game: Node) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(MAILBOX_AT) <= RADIUS

static func prompt(game: Node) -> String:
	if not _near(game):
		return ""
	return "[E]  A letter from Wren" if stage(game.flags) == "waiting" or owl_letter_waiting(game.flags) else "[E]  The inn mailbox"

static func _commit(game: Node) -> bool:
	if LETTER_READ in game.flags.chests:
		return true
	game.flags.chests.append(LETTER_READ)
	if game.save_game():
		return true
	game.flags.chests.erase(LETTER_READ)
	game._deny("Wren's letter could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	if not _near(game):
		return false
	if owl_letter_waiting(game.flags):
		var letter: Array = OWL_LETTERS[str(game.flags.sky)]
		game.flags.chests.append(OWL_LETTER_READ)
		Items.add(game.flags, letter[0], 2)
		if not game.save_game():
			game.flags.chests.erase(OWL_LETTER_READ)
			Items.add(game.flags, letter[0], -2)
			game._deny("Wren's parcel could not be saved. Please try again.")
			return true
		game.sfx.play("quest")
		game.hud.show_dialog("Wren's Parcel", letter[1])
		return true
	match stage(game.flags):
		"before":
			game.hud.show_dialog("The Inn Mailbox", BEFORE_LINE)
		"waiting":
			if _commit(game):
				game.sfx.play("quest")
				game.hud.show_dialog("Wren's First Letter", LETTER_LINE)
		"read":
			game.hud.show_dialog("Wren's First Letter", LETTER_AGAIN)
	return true
