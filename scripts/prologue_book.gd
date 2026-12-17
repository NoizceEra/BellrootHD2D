extends Control
## Chapter 0: "The Garden Wall". A short storybook of illustrated-style pages shown before the calling screen.
## Non-interactive and always skippable. Text matches docs/story/SCRIPT_PROLOGUE_CH1.md (PROPOSED copy).
signal finished(skipped: bool)
const BRIARHAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const SEEN_PATH := "user://prologue_seen.flag"
const ART_DIR := "res://art/prologue/page_%d.jpg"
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
	tint_rect.color = Color(0, 0, 0, 0)
	art_rect = TextureRect.new()
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(art_rect)
	art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 80)
	margin.add_theme_constant_override("margin_right", 80)
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bottom := VBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	margin.add_child(bottom)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.985, 0.945, 0.84, 0.94)
	sb.set_corner_radius_all(22)
	sb.set_border_width_all(4)
	sb.border_color = Color("9a7a50")
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	sb.shadow_color = Color(0.15, 0.08, 0.02, 0.35)
	sb.shadow_size = 12
	panel.add_theme_stylebox_override("panel", sb)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bottom.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var header := Label.new()
	header.text = "CHAPTER 0  ·  THE GARDEN WALL"
	header.add_theme_font_override("font", BRIARHAND)
	header.add_theme_font_size_override("font_size", 16)
	header.add_theme_color_override("font_color", Color("8a7048"))
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(header)
	title_label = Label.new()
	title_label.add_theme_font_override("font", BRIARHAND)
	title_label.add_theme_font_size_override("font_size", 40)
	title_label.add_theme_color_override("font_color", Color("5a3a22"))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title_label)
	body_label = Label.new()
	body_label.add_theme_font_override("font", BRIARHAND)
	body_label.add_theme_font_size_override("font_size", 22)
	body_label.add_theme_color_override("font_color", Color("2b2118"))
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_label.custom_minimum_size = Vector2(980, 0)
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
	var path := ART_DIR % (page + 1)
	art_rect.texture = load(path) if ResourceLoader.exists(path) else null
	tint_rect.color = Color(p.tint.r, p.tint.g, p.tint.b, 0.0 if art_rect.texture != null else 0.94)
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
