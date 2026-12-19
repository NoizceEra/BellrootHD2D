extends CanvasLayer
## Small optional shared-world chat overlay. No local persistence, no rich text.
## chat_filter_v1: session-only channel tabs (All/World/Nearby/Party/Guild/
## Whisper) over already-received lines. Filtering sends nothing, stores
## nothing, and system notices always stay visible so help/errors never
## vanish behind a tab. Mute/block/presence are enforced server-side before
## a line ever reaches this overlay; the filter only narrows what is shown.
signal submitted(channel: String, message: String)
signal mail_requested

var root: Control
var panel: PanelContainer
var log: RichTextLabel
var entry: LineEdit
var channels: OptionButton
var toggle_button: Button
var mail_badge: Button
var mail_unread := 0
var connection_status: Label
var nearby_players := 0
var party_size := 0
var lines: Array[String] = []
var entries: Array[Dictionary] = []
var filter_tabs: OptionButton
var filter_count: Label
var chat_filter := "all"
const FILTER_CHANNELS := ["all", "world", "nearby", "party", "guild", "whisper"]

static func channel_visible(channel: String, filter: String) -> bool:
	if filter == "all" or channel == "system":
		return true
	return channel == filter

func _ready() -> void:
	layer = 20
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	toggle_button = Button.new()
	toggle_button.text = "Chat (0)"
	toggle_button.add_theme_font_size_override("font_size", 11)
	toggle_button.anchor_left = 0.5
	toggle_button.anchor_right = 0.5
	toggle_button.anchor_top = 0.0
	toggle_button.anchor_bottom = 0.0
	toggle_button.offset_left = 116.0
	toggle_button.offset_top = 4.0
	toggle_button.offset_right = 196.0
	toggle_button.offset_bottom = 28.0
	toggle_button.pressed.connect(_toggle)
	root.add_child(toggle_button)

	# Unread-mail badge: persistent next to Chat, hidden at zero. Clicking
	# opens the panel and asks the world layer for the mailbox list.
	mail_badge = Button.new()
	mail_badge.text = "✉ 0"
	mail_badge.tooltip_text = "Unread letters — open your mailbox"
	mail_badge.add_theme_font_size_override("font_size", 11)
	mail_badge.anchor_left = 0.5
	mail_badge.anchor_right = 0.5
	mail_badge.anchor_top = 0.0
	mail_badge.anchor_bottom = 0.0
	mail_badge.offset_left = 52.0
	mail_badge.offset_top = 4.0
	mail_badge.offset_right = 112.0
	mail_badge.offset_bottom = 28.0
	mail_badge.visible = false
	mail_badge.pressed.connect(func():
		show_panel()
		mail_requested.emit())
	root.add_child(mail_badge)

	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -60.0
	panel.offset_top = 32.0
	panel.offset_right = 220.0
	panel.offset_bottom = 250.0
	panel.visible = false
	root.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)

	var heading := Label.new()
	heading.text = "BELLROOT  /  SHARED GROVE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(heading)
	connection_status = Label.new()
	connection_status.text = "Connected to the shared grove"
	connection_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(connection_status)

	log = RichTextLabel.new()
	log.bbcode_enabled = false
	log.scroll_following = true
	log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log.custom_minimum_size = Vector2(280, 120)
	v.add_child(log)

	var filter_row := HBoxContainer.new()
	v.add_child(filter_row)
	filter_tabs = OptionButton.new()
	filter_tabs.tooltip_text = "Show only one chat channel (this session only)"
	for label in ["All", "World", "Nearby", "Party", "Guild", "Whisper"]:
		filter_tabs.add_item(label)
	filter_tabs.item_selected.connect(_on_filter_selected)
	filter_row.add_child(filter_tabs)
	filter_count = Label.new()
	filter_count.add_theme_font_size_override("font_size", 11)
	filter_row.add_child(filter_count)

	var tools := HBoxContainer.new()
	v.add_child(tools)
	channels = OptionButton.new()
	channels.add_item("World", 0)
	channels.add_item("Nearby", 1)
	channels.add_item("Party", 2)
	# Proximity chat is the default voice (owner mandate 2026-12-18):
	# talk to who is around you in Chimecross/Cloudgrove first.
	channels.select(1)
	tools.add_child(channels)

	entry = LineEdit.new()
	entry.placeholder_text = "Speak to the grove..."
	entry.max_length = 180
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.text_submitted.connect(_send)
	tools.add_child(entry)

	var send_button := Button.new()
	send_button.text = "Send"
	send_button.pressed.connect(func(): _send(entry.text))
	tools.add_child(send_button)

func set_mail_unread(count: int) -> void:
	mail_unread = maxi(0, count)
	if mail_badge != null:
		mail_badge.text = "✉ %d" % mail_unread
		mail_badge.visible = mail_unread > 0

func show_panel()->void:
	if not panel.visible:_toggle()

func _toggle() -> void:
	panel.visible = not panel.visible
	toggle_button.text = "Close" if panel.visible else "Chat (%d)" % nearby_players
	if panel.visible:
		entry.grab_focus()
	else:
		entry.release_focus()

func set_status(nearby_count: int, members: int) -> void:
	nearby_players = maxi(0, nearby_count)
	party_size = maxi(0, members)
	if connection_status != null:
		connection_status.text = "%d nearby · Party: %d" % [nearby_players, party_size]
	if not panel.visible and toggle_button != null:
		toggle_button.text = "Chat (%d)" % nearby_players

func _send(value: String) -> void:
	var message := value.strip_edges()
	if message.is_empty():
		return
	if message.length() > 180:
		message = message.substr(0, 180)
	var channel := "party" if channels.selected == 2 else ("nearby" if channels.selected == 1 else "world")
	submitted.emit(channel, message)
	entry.text = ""
	entry.grab_focus()

func _on_filter_selected(index: int) -> void:
	set_chat_filter(FILTER_CHANNELS[clampi(index, 0, FILTER_CHANNELS.size() - 1)])

func set_chat_filter(filter: String) -> void:
	chat_filter = filter if filter in FILTER_CHANNELS else "all"
	if filter_tabs != null:
		filter_tabs.select(FILTER_CHANNELS.find(chat_filter))
	_render_lines()

func _render_lines() -> void:
	lines.clear()
	for entry in entries:
		if channel_visible(str(entry.get("channel", "")), chat_filter):
			lines.append(str(entry.get("line", "")))
	if log != null:
		log.text = "\n".join(lines) if not lines.is_empty() else ("Nothing here yet — try the All tab." if chat_filter != "all" else "")
	if filter_count != null:
		filter_count.text = "Showing %d of %d" % [lines.size(), entries.size()] if chat_filter != "all" else ""

func add_message(name: String, message: String, channel: String) -> void:
	var line := "[%s] %s: %s" % [channel, name, message]
	entries.append({"channel": channel, "line": line})
	if entries.size() > 60:
		entries.pop_front()
	_render_lines()

# Open the panel with a command ready to finish, e.g. "/w Fern " armed
# from the friends list. Caret lands after the text.
func prefill(value: String) -> void:
	show_panel()
	entry.text = value
	entry.caret_column = value.length()
	entry.grab_focus()

func show_notice(message: String) -> void:
	add_message("Grove", message, "system")
