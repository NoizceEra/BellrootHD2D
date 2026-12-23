extends "res://scripts/storybook.gd"
## Chapter 0: "The Garden Wall". The opening picture book, shown once before the calling screen. Always skippable.
## Text matches docs/story/SCRIPT_PROLOGUE_CH1.md (copy approved by the owner 2026-12-23). Art: art/prologue/ (papercraft renders).
const SEEN_PATH := "user://prologue_seen.flag"
const PAGES: Array = [
	{"title": "Once upon a time", "tint": Color("f3e3b0"),
		"text": "Once upon a time, in a little village called Chimecross, there lived a great many frogs inside a hedge that went all the way round.\n\nEvery lantern was lit, every apple was ripe, and every single morning was a perfect one."},
	{"title": "The turtle ferry", "tint": Color("bfe3d6"),
		"text": "One morning the ferry bell rang, two soft notes across the stream. \"Morning, little keepers,\" said Bracken the turtle ferryman. \"I brought reed-flour, lily-tea and a letter for Elder Wren, written very slowly.\"\n\n\"You're early,\" said Mina. \"Am I? I never hurry. It must be everyone else who's late.\""},
	{"title": "A parcel nobody packed", "tint": Color("d9c8e8"),
		"text": "\"Hm,\" said Bracken. \"I didn't pack this.\" A small parcel, tied with grey ribbon, sealed with a ring of tiny ears pressed in wax. Inside lay a brass bell, and a note: Ring this when the wheel stops. Not before. From a friend who would like you to hear."},
	{"title": "Wren goes quiet", "tint": Color("e6c9a8"),
		"text": "Elder Wren saw the seal, and for a long moment she said nothing at all. \"Put it in your pocket, Bellkeeper,\" she said at last. \"Not yet.\"\n\nFor Wren had seen that seal once before, and she had been waiting a very long time to see it again."},
	{"title": "A small hum", "tint": Color("cfe8b5"),
		"text": "Just then, from behind a barrel, came a nervous little hum. A Chorling, no bigger than a teacup, was peeking out at you. You held out a Dewberry, and it settled on your shoulder as if it had always belonged there.\n\nIts name, it seemed, was Drizzlet."},
	{"title": "The wheel stops", "tint": Color("b9c7e8"),
		"text": "That evening, you rang the little grey bell, softly, and somewhere far away, something rang back. Then the great tower bell cracked. The wheel stopped, and one lantern went out.\n\n\"Bellkeeper!\" called Wren. \"To me!\"\n\nAnd so our story begins. How will you answer?"}]

static func seen() -> bool:
	return FileAccess.file_exists(SEEN_PATH)

static func mark_seen() -> void:
	var f := FileAccess.open(SEEN_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("1")

func _init() -> void:
	pages = PAGES.duplicate(true)
	art_dir = "res://art/prologue/page_%d.jpg"
	sheet_dir = "res://art/prologue/sheet_%d.jpg"
	voice_dir = "res://art/narration/p%d.ogg"
	for i in pages.size():
		pages[i]["bed"] = "dusk" if i == pages.size() - 1 else "garden"
	chapter_label = "CHAPTER 0  ·  THE GARDEN WALL"

func on_finish(_skipped: bool) -> void:
	mark_seen()
