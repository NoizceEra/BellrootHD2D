extends RefCounted
## Picture-book interludes that carry the player between scenes and chapters. Each page is a papercraft diorama with a
## pop-up rise flipbook (art/chapter1/*_sheet.jpg) and a still (art/chapter1/*.jpg). Shown once, then remembered in flags.chests.
## Copy approved by the owner 2026-12-23; see docs/story/SCRIPT_PROLOGUE_CH1.md.
const Book := preload("res://scripts/storybook.gd")
const CH1 := "CHAPTER I  ·  THE FIRST BELL"
const STORIES := {
	"ch1_wheel": {"chapter": CH1, "pages": [
		{"title": "The stopped wheel", "tint": Color("bfe3d6"), "art": "res://art/chapter1/wheel.jpg", "sheet": "res://art/chapter1/wheel_sheet.jpg", "voice": "res://art/narration/wheel.ogg", "bed": "garden",
			"text": "Not one drop of rain had fallen since the tower bell cracked, and the old mill wheel stood as still as a painted one.\n\n\"You are a Bellkeeper now,\" said Elder Wren. \"Calm what stirs across the stream, and take a friend if one will come.\""}]},
	"ch1_bell": {"chapter": CH1, "pages": [
		{"title": "A crooked bell", "tint": Color("e6c9a8"), "art": "res://art/chapter1/bell.jpg", "sheet": "res://art/chapter1/bell_sheet.jpg", "voice": "res://art/narration/bell.ogg", "bed": "forge",
			"text": "Tansy's grandmother had a pattern for bells, and every bell made from it rang exactly like the one before.\n\nBut the Rain Bell came out a little crooked. Tansy listened, and laughed until she cried. \"It sounds like us,\" she said. It was the first thing in Chimecross that was not a copy."}]},
	"ch1_rain": {"chapter": CH1, "pages": [
		{"title": "The rain returns", "tint": Color("b9c7e8"), "art": "res://art/chapter1/rain.jpg", "sheet": "res://art/chapter1/rain_sheet.jpg", "voice": "res://art/narration/rain.ogg", "bed": "rain",
			"text": "The wheel creaked, and then it turned. Everyone ran out into the rain. Children splashed, and Barley lifted his face and just stood there.\n\n\"It's been so long since I got wet,\" said Mina. \"My stock will get soggy,\" muttered Bramble, delighted. Tansy rang the Rain Bell, and it sounded crooked and wonderful."}]},
	"ch1_gap": {"chapter": CH1, "pages": [
		{"title": "A gap in the hedge", "tint": Color("cfe8b5"), "art": "res://art/chapter1/gap.jpg", "sheet": "res://art/chapter1/gap_sheet.jpg", "voice": "res://art/narration/gap.ogg", "bed": "garden",
			"text": "In the rain the hedge grew thin in one place, and for the first time anyone could remember, you could see through it.\n\nBeyond lay a very large, very quiet green, and something moving on it, too far away to name. Nobody in Chimecross had a word for it yet."}]},
	"ch1_drawer": {"chapter": CH1, "pages": [
		{"title": "Wren's drawer", "tint": Color("e6c9a8"), "art": "res://art/chapter1/drawer.jpg", "sheet": "res://art/chapter1/drawer_sheet.jpg", "voice": "res://art/narration/drawer1.ogg", "bed": "hush",
			"text": "Wren took you up to the treehouse and opened a drawer she never opened. Inside lay a map of the roads, drawn in two different hands. One road was circled in red: it went down, into the roots. In the margin was a single name: Sedge.\n\n\"We kept the roads open together, once,\" she said. \"He went to see where the lower one led. He said he'd send word.\""},
		{"title": "Wren's drawer", "tint": Color("e6c9a8"), "art": "res://art/chapter1/drawer.jpg", "voice": "res://art/narration/drawer2.ogg", "bed": "hush",
			"text": "\"I mended the crossing every year and waited for it,\" said Wren. \"I never walked that road. It always seemed like somebody should stay.\"\n\nWhat will you say?",
			"choices": ["I'll walk it, someday.", "I'm sorry.", "(Sit with her, and say nothing.)"]}]},
	"ch1_light": {"chapter": CH1, "pages": [
		{"title": "A light across the water", "tint": Color("b9c7e8"), "art": "res://art/chapter1/light.jpg", "sheet": "res://art/chapter1/light_sheet.jpg", "voice": "res://art/narration/light.ogg", "bed": "dusk", "last_label": "Close the book",
			"text": "That evening, at the gap in the hedge, you saw a small light on the water that had not been there before.\n\nA turtle ferry lantern, coming slowly back. Drizzlet hummed. In your pocket the little grey bell was very quiet. And beyond the hedge, the road went on."}]},
}

static func key(id: String) -> String:
	return "story_" + id

static func seen(flags: Dictionary, id: String) -> bool:
	return key(id) in flags.get("chests", [])

## Returns false (and leaves the flag unset) when the save could not be written.
static func mark(game, id: String) -> bool:
	var chests: Array = game.flags.chests
	if key(id) in chests:
		return true
	chests.append(key(id))
	if not game.save_game():
		chests.erase(key(id))
		return false
	return true

static func make(id: String, game = null) -> Control:
	if not STORIES.has(id):
		return null
	var s: Dictionary = STORIES[id]
	var b: Control = Book.new()
	b.pages = s.pages
	b.chapter_label = String(s.chapter)
	b.optional_chapter1_media = true
	b.game = game
	return b
