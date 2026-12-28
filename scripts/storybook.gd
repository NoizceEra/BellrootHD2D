extends Control
## The Bellroot storybook: a pop-up paper picture book that carries the player between scenes and chapters.
## Each page is a papercraft diorama. If it has a flipbook sheet (30 frames, 5 x 6, 10 fps) the page first "pops up"
## (flat cards rising, stop-motion), then the full-size still holds; the narration appears on a parchment panel that
## springs up and types itself out. (Theora video was tried and dropped: ffmpeg's encoder wrote broken streams.)
## Subclasses (or story_pages.gd) fill `pages`, `art_dir`, `sheet_dir` and `chapter_label`.
## A page is {"title", "text", "tint", optional "art", "sheet", "choices": [String]}.
## Always skippable. Emits finished(skipped) and, when a last page has choices, chosen(index) first.
signal finished(skipped: bool)
signal chosen(index: int)
const BRIARHAND := preload("res://art/fonts/BellrootBriarhand.ttf")
const HEADING := preload("res://art/fonts/Briarhand-Bold.ttf")  # has the "·" the old book font lacks
const TYPE_SPEED := 0.018     ## seconds per character
const POP_DELAY := 2.6        ## the panel waits for the paper to rise
const SHEET_COLS := 5
const SHEET_FRAMES := 30
const SHEET_FPS := 10.0
var pages: Array = []
var art_dir := ""             ## "res://art/prologue/page_%d.jpg" style pattern, 1-based
var voice_dir := ""           ## "res://art/narration/p%d.ogg" pattern, optional spoken narration
var voice: AudioStreamPlayer
var bed: AudioStreamPlayer
var _bed_name := ""
var sheet_dir := ""           ## "res://art/prologue/sheet_%d.jpg" pattern, optional
var chapter_label := ""
var game = null               ## optional: Game, for page-turn sound
var page := 0
var title_label: Label
var body_label: Label
var tint_rect: ColorRect
var art_rect: TextureRect
var flip: TextureRect
var flip_atlas: AtlasTexture
var panel: PanelContainer
var next_button: Button
var back_button: Button
var counter: Label
var choice_row: HFlowContainer
var page_margin: MarginContainer
var page_style: StyleBoxFlat
var done := false
var typing := false
var _tween: Tween
var _show_serial := 0
## Web Chapter I pictures and voices are optional media; text, choices and
## progression are available immediately even when the download fails.
var optional_chapter1_media := false
var media_button: Button
var media_waiting := false
var media_failed := false
var media_preview_only := false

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
	art_rect.pivot_offset = Vector2(0, 0)
	add_child(art_rect)
	art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bed = AudioStreamPlayer.new()
	bed.volume_db = -17.0
	add_child(bed)
	voice = AudioStreamPlayer.new()
	voice.volume_db = -3.0
	add_child(voice)
	flip = TextureRect.new()
	flip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	flip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flip.visible = false
	flip_atlas = AtlasTexture.new()
	flip.texture = flip_atlas
	add_child(flip)
	flip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	page_margin = margin
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 22)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bottom := VBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(bottom)
	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.985, 0.945, 0.84, 0.94)
	sb.set_corner_radius_all(22)
	sb.set_border_width_all(4)
	sb.border_color = Color("9a7a50")
	page_style = sb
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
	header.text = chapter_label
	header.add_theme_font_override("font", HEADING)
	header.add_theme_font_size_override("font_size", 16)
	header.add_theme_color_override("font_color", Color("8a7048"))
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(header)
	title_label = Label.new()
	title_label.add_theme_font_override("font", BRIARHAND)
	title_label.add_theme_font_size_override("font_size", 40)
	title_label.add_theme_color_override("font_color", Color("5a3a22"))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title_label)
	body_label = Label.new()
	body_label.add_theme_font_override("font", BRIARHAND)
	body_label.add_theme_font_size_override("font_size", 22)
	body_label.add_theme_color_override("font_color", Color("2b2118"))
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(body_label)
	choice_row = HFlowContainer.new()   ## choices wrap on a narrow screen
	choice_row.alignment = FlowContainer.ALIGNMENT_CENTER
	choice_row.add_theme_constant_override("h_separation", 14)
	choice_row.add_theme_constant_override("v_separation", 8)
	column.add_child(choice_row)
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
	media_button = Button.new()
	media_button.custom_minimum_size.y = 44
	media_button.text = "Illustrations"
	media_button.tooltip_text = "Show original artwork and narration (optional download)"
	media_button.pressed.connect(_request_chapter1_media)
	media_button.hide()
	add_child(media_button)
	media_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	media_button.position = Vector2(20, 24)
	var skip := Button.new()
	skip.text = "Skip"
	skip.pressed.connect(func(): _finish(true))
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.position = Vector2(-120, 24)
	add_child(skip)
	resized.connect(_fit_width)
	_fit_width()
	_show()
	next_button.grab_focus()

## A wide screen keeps the authored 980 px column; a phone held upright gets one that fits it.
static func column_width(screen_width: float) -> float:
	return clampf(screen_width - 2.0 * (side_margin(screen_width) + text_padding(screen_width)), 200.0, 980.0)

static func side_margin(screen_width: float) -> float:
	return 80.0 if screen_width >= 1140.0 else 12.0

static func text_padding(screen_width: float) -> float:
	return 40.0 if screen_width >= 700.0 else 18.0

func _fit_width() -> void:
	var side := int(side_margin(size.x))
	page_margin.add_theme_constant_override("margin_left", side)
	page_margin.add_theme_constant_override("margin_right", side)
	page_style.content_margin_left = text_padding(size.x)
	page_style.content_margin_right = text_padding(size.x)
	body_label.custom_minimum_size = Vector2(column_width(size.x), 0)

func _page_path(pattern: String, n: int) -> String:
	return pattern % n if pattern != "" and "%d" in pattern else ""

func _is_last() -> bool:
	return page == pages.size() - 1

func _has_choices() -> bool:
	return _is_last() and not (pages[page].get("choices", []) as Array).is_empty()

func _show() -> void:
	_show_serial += 1
	media_preview_only = false
	var serial := _show_serial
	var p: Dictionary = pages[page]
	title_label.text = p.title
	body_label.text = p.text
	var path := String(p.get("art", _page_path(art_dir, page + 1)))
	art_rect.texture = load(path) if path != "" and ResourceLoader.exists(path) else null
	tint_rect.color = Color(p.tint.r, p.tint.g, p.tint.b, 0.0 if art_rect.texture != null else 0.94)
	_update_media_button()
	back_button.disabled = page == 0
	counter.text = "%d of %d" % [page + 1, pages.size()]
	next_button.text = String(p.get("last_label", "Continue")) if _is_last() else "Next"
	next_button.visible = not _has_choices()
	for c in choice_row.get_children():
		c.queue_free()
	if _has_choices():
		var i := 0
		for label in p.choices:
			var b := Button.new()
			b.text = label
			var idx := i
			b.pressed.connect(func(): _choose(idx))
			choice_row.add_child(b)
			i += 1
		choice_row.visible = true
	else:
		choice_row.visible = false
	if _tween != null:
		_tween.kill()
	_set_bed(String(p.get("bed", "")))
	voice.stop()
	voice.stream = null
	var vpath := String(p.get("voice", _page_path(voice_dir, page + 1)))
	if vpath != "" and ResourceLoader.exists(vpath) and not _quiet():
		voice.stream = load(vpath)
	# The paper rises first (a clip when we have one), then the parchment springs up and the words type themselves.
	var sheet := String(p.get("sheet", _page_path(sheet_dir, page + 1)))
	var rising := false
	flip.visible = false
	if sheet != "" and ResourceLoader.exists(sheet):
		var tex: Texture2D = load(sheet)
		flip_atlas.atlas = tex
		_set_frame(0)
		flip.visible = true
		rising = true
	if game != null and is_instance_valid(game) and game.get("sfx") != null:
		game.sfx.play("ui_page")
	panel.scale = Vector2(1, 0.001)
	panel.pivot_offset = Vector2(panel.size.x * 0.5, panel.size.y)
	body_label.visible_ratio = 0.0
	typing = true
	_tween = create_tween()
	if rising:
		# The paper rises in stop-motion, then the still takes over (same frame, so no jump).
		_tween.tween_method(_set_frame, 0.0, float(SHEET_FRAMES - 1), (SHEET_FRAMES - 1) / SHEET_FPS)
		_tween.tween_callback(func(): flip.visible = false)
	else:
		_tween.tween_interval(0.15)
	_tween.tween_callback(func():
		if serial == _show_serial:
			panel.pivot_offset = Vector2(panel.size.x * 0.5, panel.size.y)
			if voice.stream != null:
				voice.play())
	_tween.tween_property(panel, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var secs := clampf(String(p.text).length() * TYPE_SPEED, 0.6, 7.0)
	if voice.stream != null:
		secs = maxf(secs, voice.stream.get_length() * 0.9)   ## the words follow the voice
	_tween.tween_property(body_label, "visible_ratio", 1.0, secs)
	_tween.tween_callback(func(): typing = false)

func _wants_media_button(is_web: bool) -> bool:
	return optional_chapter1_media and is_web and not done and (art_rect.texture == null or media_preview_only)

func _update_media_button() -> void:
	if media_button == null:
		return
	media_button.visible = _wants_media_button(OS.has_feature("web"))
	media_button.disabled = media_waiting
	media_button.text = "Loading art…" if media_waiting else ("Retry art" if media_failed else ("Play scene" if media_preview_only else "Illustrations"))

func _request_chapter1_media() -> void:
	if done or media_waiting or not optional_chapter1_media or not OS.has_feature("web"):
		return
	var old_serial := _show_serial
	var path := String(pages[page].get("art", ""))
	if ResourceLoader.exists(path):
		_show() # The pack may have mounted while another page was open.
		return
	media_waiting = true
	media_failed = false
	_update_media_button()
	JavaScriptBridge.eval("window.bellrootRequestChapter1?.()")
	var state := str(JavaScriptBridge.eval("window.bellrootChapter1State || 'failed'"))
	while state == "loading" and not done and is_inside_tree():
		await get_tree().process_frame
		state = str(JavaScriptBridge.eval("window.bellrootChapter1State || 'failed'"))
	if done or not is_inside_tree():
		return # Never reopen a dismissed story or replay a saved decision.
	media_waiting = false
	if state == "ready":
		var mounted := ResourceLoader.exists("res://art/chapter1/wheel.jpg") or ProjectSettings.load_resource_pack("/tmp/bellroot-chapter1.pck", false)
		if not mounted:
			JavaScriptBridge.eval("window.bellrootChapter1State = 'failed'")
		media_failed = not mounted or not ResourceLoader.exists(path)
		if not media_failed:
			_present_chapter1_media(old_serial)
			return
	else:
		media_failed = true
	_update_media_button()

func _present_chapter1_media(requested_serial: int) -> void:
	if done or not is_inside_tree() or not optional_chapter1_media:
		return
	if requested_serial == _show_serial:
		_show() # Same requested page only; no advancement, flag or reward.
		return
	# The reader advanced during download. Keep their current paragraph,
	# animation clock, and choice controls exactly where they left them;
	# reveal the still without replaying text or narration. They may choose
	# Play scene if they want the full animation and spoken page.
	var p: Dictionary = pages[page]
	var current_path := String(p.get("art", ""))
	if ResourceLoader.exists(current_path):
		art_rect.texture = load(current_path)
		tint_rect.color.a = 0.0 if art_rect.texture != null else 0.94
		media_preview_only = art_rect.texture != null
	_update_media_button()

func _set_frame(f: float) -> void:
	if flip_atlas == null or flip_atlas.atlas == null:
		return
	var tex: Texture2D = flip_atlas.atlas
	var cols := SHEET_COLS
	var rows := ceili(float(SHEET_FRAMES) / cols)
	var fw := float(tex.get_width()) / cols
	var fh := float(tex.get_height()) / rows
	var i := clampi(int(f), 0, SHEET_FRAMES - 1)
	flip_atlas.region = Rect2((i % cols) * fw, (i / cols) * fh, fw, fh)

## A quiet looping ambience under the page (garden, forge, rain, hush, dusk). Kept running across pages that share it.
func _set_bed(name: String) -> void:
	if name == _bed_name:
		return
	_bed_name = name
	var path := "res://art/narration/bed_%s.ogg" % name
	if name == "" or not ResourceLoader.exists(path) or _quiet():
		bed.stop()
		return
	var s: AudioStreamOggVorbis = (load(path) as AudioStreamOggVorbis).duplicate()
	s.loop = true
	bed.stream = s
	bed.volume_db = -40.0
	bed.play()
	create_tween().tween_property(bed, "volume_db", -17.0, 1.6)

## QA, headless and test runs stay silent.
func _quiet() -> bool:
	return DisplayServer.get_name() == "headless" or OS.get_environment("BELLROOT_QA_SAVE_ROOT") != ""

func _complete_typing() -> void:
	if _tween != null:
		_tween.kill()
	flip.visible = false
	panel.scale = Vector2.ONE
	body_label.visible_ratio = 1.0
	typing = false

func _go(step: int) -> void:
	if done:
		return
	if step > 0 and typing:
		_complete_typing()
		return
	if step > 0 and _is_last():
		if _has_choices():
			return
		_finish(false)
		return
	page = clampi(page + step, 0, pages.size() - 1)
	_show()

func _choose(index: int) -> void:
	if done:
		return
	chosen.emit(index)
	_finish(false)

func _finish(skipped: bool) -> void:
	if done:
		return
	done = true
	voice.stop()
	bed.stop()
	on_finish(skipped)
	finished.emit(skipped)
	queue_free()

## Subclasses record "seen" here.
func on_finish(_skipped: bool) -> void:
	pass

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
