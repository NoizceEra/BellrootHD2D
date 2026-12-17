extends Control
## Chapter 0: "The Garden Wall". A short storybook of illustrated-style pages shown before the calling screen.
## Non-interactive and always skippable. Text matches docs/story/SCRIPT_PROLOGUE_CH1.md (PROPOSED copy).
signal finished(skipped: bool)
const BRIARHAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const SEEN_PATH := "user://prologue_seen.flag"
const ART := "res://art/arrivals/chimecross_painted.png"
const PAGES: Array = [
	{"title": "A perfect morning", "tint": Color("f3e3b0"), "art": true,
		"text": "The lanterns were still lit though the sun was up. Chimecross was as beautiful as it had ever been, and as it had always been.\n\nBarley sold the best apples in the Tree. \"The only apples,\" Wren liked to say, \"but that makes them the best.\"\n\nThe hedge went all the way round. A child asked why. \"So we're all together, little one.\""},
	{"title": "The turtle ferry", "tint": Color("bfe3d6"),
		"text": "Late in the morning the ferry bell rang, two soft notes.\n\n\"Morning, little keepers,\" said Bracken the ferryman. \"Tide's with us. I brought reed-flour, lily-tea and a letter for Elder Wren, written very slowly.\"\n\n\"You're early,\" said Mina.\n\n\"Am I? I never hurry. It must be everyone else who's late.\""},
	{"title": "A parcel nobody packed", "tint": Color("d9c8e8"),
		"text": "\"Hm,\" said Bracken. \"I didn't pack this.\"\n\nA small parcel, tied with grey ribbon, sealed with a ring of tiny ears pressed in wax.\n\n\"Whoever keeps the bell, the tag says. That would be you, little one.\"\n\nInside lay a brass bell, its clapper wrapped in grey wool, and a note: Ring this when the wheel stops. Not before. With care, from a friend who would like you to hear."},
	{"title": "Wren goes quiet", "tint": Color("e6c9a8"),
		"text": "Elder Wren saw the seal, and for a long moment she said nothing at all.\n\n\"Put it in your pocket, Bellkeeper,\" she said at last. \"Not yet.\"\n\n\"I didn't see a thing, Wren,\" said Bracken softly.\n\n\"Thank you, old friend.\"\n\nShe had seen that seal before. She had been waiting a long time to see it again."},
	{"title": "A small hum", "tint": Color("cfe8b5"),
		"text": "Something peeked out from behind a barrel and hummed a nervous little note. A Chorling.\n\nYou offered it a Dewberry. It took the berry, hummed again, and settled on your shoulder as if it had always belonged there.\n\nIts name, it seemed, was Drizzlet."},
	{"title": "The wheel stops", "tint": Color("b9c7e8"),
		"text": "That evening the village gathered for the lantern lighting. You rang the little grey bell, softly, and somewhere a long way off, something rang back.\n\nThen the tower bell cracked. The wheel stopped. The lanterns flickered once, all together, and for the first time anyone could remember, one of them went out.\n\n\"Bellkeeper!\" called Wren. \"To me!\"\n\nHow will you answer?"}]
var page := 0
var title_label: Label
var body_label: Label
var tint_rect: ColorRect
var art_rect: TextureRect
var next_button: Button
var back_button: Button
var counter: Label
var done := false

static func seen() -> bool:
	return FileAccess.file_exists(SEEN_PATH)

static func mark_seen() -> void:
	var f := FileAccess.open(SEEN_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("1")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var base := ColorRect.new()
	base.color = Color("1c1530")
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint_rect = ColorRect.new()
	add_child(tint_rect)
	tint_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_rect = TextureRect.new()
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art_rect.modulate = Color(1, 1, 1, 0.28)
	if ResourceLoader.exists(ART):
		art_rect.texture = load(ART)
	add_child(art_rect)
	art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 90)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 60)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 22)
	margin.add_child(column)
	var header := Label.new()
	header.text = "CHAPTER 0  ·  THE GARDEN WALL"
	header.add_theme_font_override("font", BRIARHAND)
	header.add_theme_font_size_override("font_size", 20)
	header.add_theme_color_override("font_color", Color("5b4a30"))
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(header)
	title_label = Label.new()
	title_label.add_theme_font_override("font", BRIARHAND)
	title_label.add_theme_font_size_override("font_size", 46)
	title_label.add_theme_color_override("font_color", Color("2b2118"))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title_label)
	body_label = Label.new()
	body_label.add_theme_font_override("font", BRIARHAND)
	body_label.add_theme_font_size_override("font_size", 26)
	body_label.add_theme_color_override("font_color", Color("2b2118"))
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.custom_minimum_size = Vector2(700, 0)
	column.add_child(body_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	column.add_child(row)
	back_button = Button.new()
	back_button.text = "Back"
	back_button.pressed.connect(func(): _go(-1))
	row.add_child(back_button)
	counter = Label.new()
	counter.add_theme_font_override("font", BRIARHAND)
	counter.add_theme_color_override("font_color", Color("5b4a30"))
	row.add_child(counter)
	next_button = Button.new()
	next_button.pressed.connect(func(): _go(1))
	row.add_child(next_button)
	var skip := Button.new()
	skip.text = "Skip"
	skip.pressed.connect(func(): _finish(true))
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.position = Vector2(-120, 24)
	add_child(skip)
	_show()
	next_button.grab_focus()

func _show() -> void:
	var p: Dictionary = PAGES[page]
	title_label.text = p.title
	body_label.text = p.text
	tint_rect.color = Color(p.tint.r, p.tint.g, p.tint.b, 0.94)
	art_rect.visible = p.get("art", false)
	back_button.disabled = page == 0
	counter.text = "%d of %d" % [page + 1, PAGES.size()]
	next_button.text = "Choose your calling" if page == PAGES.size() - 1 else "Next"

func _go(step: int) -> void:
	if done:
		return
	if step > 0 and page == PAGES.size() - 1:
		_finish(false)
		return
	page = clampi(page + step, 0, PAGES.size() - 1)
	_show()

func _finish(skipped: bool) -> void:
	if done:
		return
	done = true
	mark_seen()
	finished.emit(skipped)
	queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if done or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		_go(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_go(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_finish(true)
		get_viewport().set_input_as_handled()
