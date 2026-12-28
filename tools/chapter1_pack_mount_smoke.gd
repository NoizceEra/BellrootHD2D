extends SceneTree
## External smoke from an empty directory, boot pack only; exercise story text and
## choices before mounting the independently fetched cosmetic media.
var n := 0
var failed := 0
func check(value: bool, detail: String) -> void:
	n += 1
	if not value:
		failed += 1
		push_error(detail)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(2)
		return
	var media: Array[String] = []
	for item in ["bell", "drawer", "gap", "light", "rain", "wheel"]:
		for suffix in ["", "_sheet"]:
			media.append("res://art/chapter1/%s%s.jpg" % [item, suffix])
	for item in ["bell", "drawer1", "drawer2", "gap", "light", "rain", "wheel"]:
		media.append("res://art/narration/%s.ogg" % item)
	for path in media:
		check(not ResourceLoader.exists(path), "Media leaked into core: " + path)
	var story: GDScript = load("res://scripts/story_pages.gd")
	var book: Control = story.make("ch1_drawer")
	root.add_child(book)
	await process_frame
	check(book.body_label.text.contains("Sedge"), "missing first textual story page")
	check(book.art_rect.texture == null, "art must be absent before mount")
	book._complete_typing()
	book._go(1)
	await process_frame
	check(book.page == 1 and book.body_label.text.contains("What will you say?"), "missing second textual page")
	check(book.choice_row.get_child_count() == 3 and not book.next_button.visible, "three original choices missing")
	var chosen: Array = []
	book.chosen.connect(func(i): chosen.append(i))
	book._choose(2)
	await process_frame
	check(chosen == [2], "text-only choice did not emit once")
	check(not is_instance_valid(book), "finished book not freed")
	var unrelated: Control = load("res://scripts/prologue_book.gd").new()
	root.add_child(unrelated)
	await process_frame
	check(not unrelated._wants_media_button(true), "unrelated Chapter 0 has no Chapter I download control")
	unrelated.queue_free()
	var unchanged: Control = story.make("ch1_wheel")
	root.add_child(unchanged)
	await process_frame
	var requested_serial: int = unchanged._show_serial
	check(unchanged._wants_media_button(true) and not unchanged._wants_media_button(false), "media button is Web-only with absent art")
	var advanced: Control = story.make("ch1_drawer")
	root.add_child(advanced)
	await process_frame
	var advanced_request: int = advanced._show_serial
	advanced._complete_typing()
	advanced._go(1)
	await process_frame
	var advanced_serial: int = advanced._show_serial
	var advanced_text: String = advanced.body_label.text
	var advanced_typing: bool = advanced.typing
	var choice_nodes: Array = advanced.choice_row.get_children()
	var advanced_choices: Array = []
	advanced.chosen.connect(func(i): advanced_choices.append(i))
	check(ProjectSettings.load_resource_pack(args[0], false), "Unable to mount Chapter I pack")
	unchanged._present_chapter1_media(requested_serial)
	check(unchanged.page == 0 and unchanged._show_serial == requested_serial + 1 and unchanged.art_rect.texture != null, "same page replays illustrations only")
	check(not unchanged._wants_media_button(true), "completed illustrated scene hides download control")
	advanced._present_chapter1_media(advanced_request)
	check(advanced.page == 1 and advanced._show_serial == advanced_serial, "advanced page not reset or replayed")
	check(advanced.body_label.text == advanced_text and advanced.typing == advanced_typing, "advanced page text and typing retained")
	check(advanced.choice_row.get_children() == choice_nodes and advanced_choices.is_empty(), "advanced page choices retained and never selected")
	check(advanced.art_rect.texture != null and advanced.media_preview_only and advanced._wants_media_button(true), "current still renders with optional Play scene")
	advanced._show()
	check(advanced.page == 1 and advanced.art_rect.texture != null and not advanced.media_preview_only and advanced_choices.is_empty(), "explicit scene replay preserves page and choice")
	advanced._choose(0)
	check(advanced_choices == [0], "only explicit choice emitted")
	var dismissed_serial: int = advanced._show_serial
	advanced._present_chapter1_media(dismissed_serial)
	check(advanced.done and advanced._show_serial == dismissed_serial and advanced_choices == [0], "dismissed story cannot reopen or repeat choice")
	unchanged._finish(true)
	await process_frame
	check(not is_instance_valid(advanced) and not is_instance_valid(unchanged), "mounted books close normally")
	for path in media:
		check(ResourceLoader.load(path) != null, "Missing mounted media: " + path)
	var illustrated: Control = story.make("ch1_drawer")
	root.add_child(illustrated)
	await process_frame
	check(illustrated.art_rect.texture != null and illustrated.flip_atlas.atlas != null, "original still and popup missing")
	check(illustrated.body_label.text.contains("Sedge"), "mounted text changed")
	illustrated._finish(true)
	await process_frame
	check(not is_instance_valid(illustrated), "skip failed after mount")
	print("CHAPTER1_MOUNT ", n, " checks; ", failed, " failures")
	quit(1 if failed else 0)
