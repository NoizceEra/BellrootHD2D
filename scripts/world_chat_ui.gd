extends CanvasLayer
## Classic MMORPG chat dock, bottom-left of the HUD (owner 2026-12-20):
## always-visible log, channel tabs, input row; toggle collapses it.
## No local persistence, no rich text.
## chat_filter_v1: session-only channel tabs (All/World/Nearby/Party/Guild/
## Whisper) over already-received lines. Filtering sends nothing, stores
## nothing, and system notices always stay visible so help/errors never
## vanish behind a tab. Mute/block/presence are enforced server-side before
## a line ever reaches this overlay; the filter only narrows what is shown.
signal submitted(channel: String, message: String)
signal mail_requested
## Click/tap a player or nameplate -> context menu (owner 2026-12-20).
## Actions: invite / whisper / inspect / trade / commission /
## report:<reason> (Report... opens a reason picker in this panel) /
## mute / unmute / block / unblock (Mute / Block... opens a safety
## picker; Block asks for an in-place confirm first, like the
## friends panel's double-press, since it deletes friendship).
## The world layer resolves the name to a peer id and sends existing
## party/whisper/inspect/trade/chat_report packets; this UI sends
## nothing itself.
signal player_action(action: String, player_name: String)
signal invite_responded(accepted: bool)
## Need/greed loot buttons (wave 75): shown only while the party loot
## rule is need/greed; each tap is exactly one /roll need|greed|pass,
## so touch players are not locked out of rolling. No new packet.
signal loot_roll_chosen(choice: String)
## Emote buttons (wave 78): the eight proximity emotes were slash-only,
## so touch players could not wave/bow/thank anyone. Each tap is exactly
## one /wave-style command through the world layer. No new packet.
signal emote_chosen(emote: String)
## Set phrases (all-ages safe chat): id only, the server writes the words.
signal phrase_chosen(phrase: String)
# A deliberate quick-action palette takes input ownership like the peer picker.
signal quick_actions_opened
var quick_backdrop: ColorRect
var quick_sections: Dictionary = {}
var quick_dock_was_visible := false
var quick_active: PanelContainer
var phrase_button: Button
var phrase_bar: PanelContainer
var phrase_grid: GridContainer
## Party ping buttons (wave 82): the six preset party signals were
## slash-only (/ping help), so touch players could not call for help
## mid-fight. Each tap is exactly one /ping command through the world
## layer; the toggle only shows in a party on a ping-capable server.
## No new packet.
signal ping_chosen(kind: String)
## Away toggle button (wave 90): /away + /back were slash-only, so a
## touch player could not step away without typing, and nothing on
## screen said they were away. Each tap is exactly one /away or /back
## through the world layer; the toggle only shows on an
## away_status_v1 server and its label flips Away <-> Back from the
## server ack. No new packet.
signal away_chosen
## Who button (wave 91): /who was slash-only, so a touch player could
## not see who is online without typing. The toggle row beside Chat is
## full, so Who lives in the chat filter row — the online list renders
## as log lines, so the panel must be open to read it anyway. Each tap
## is exactly one /who through the world layer; the button only shows
## on a who_v1 server. No new packet.
signal who_chosen
## Title picker (wave 93): /title list was scrolling chat text and
## wearing/clearing was slash-only typing. The Title button in the
## filter row asks the world layer for the list (exactly one /title);
## the server reply fills the picker panel, earned rows are tappable
## (tap = /title <id>), unearned rows show what they ask, and Clear
## Title = /title clear. Only shows on a titles_v1 server. No new packet.
signal title_list_requested
signal title_chosen(title_id: String)
## Ready-check answer buttons (wave 83): answering was slash-only
## (/ready, /notready), so a touch player asked "ready?" could not
## answer without typing. Event-driven bar, shown only while a check
## is pending; each tap is exactly one /ready-style command through
## the world layer, and the bar stays up so flip-answering works.
## No new packet.
signal ready_chosen(ready: bool)
## Duel answer buttons (wave 84): a challenge arrived as chat text
## only and answering was slash-only (/duel accept|decline) inside a
## 30s expiry, so a touch player could not answer without typing.
## Event-driven bar, shown only while a challenge is pending; each
## tap is exactly one /duel command through the world layer, which
## consumes the challenge and hides the bar. No new packet.
signal duel_chosen(accepted: bool)
## Duel running buttons (wave 87): once a tap-spar started, tapping and
## leaving were still slash-only (/duel tap, /duel leave) — a touch
## player had to type every tap. Same bar, relabelled Tap! / Leave
## while a duel runs; each tap is one /duel command. No new packet.
signal duel_running_chosen(tap: bool)

var root: Control
var panel: PanelContainer
var log: RichTextLabel
var entry: LineEdit
var channels: OptionButton
var toggle_button: Button
var mail_badge: Button
var mail_unread := 0
var unread := 0 # lines arrived while collapsed; shown on the toggle
var start_collapsed := false # set before add_child on touch (dock would cover touch controls)
var connection_status: Label
var nearby_players := 0
var party_size := 0
var lines: Array[String] = []
var entries: Array[Dictionary] = []
var filter_tabs: OptionButton
var filter_count: Label
var who_button: Button
var title_button: Button
var title_panel: PanelContainer
var title_box: VBoxContainer
var title_heading: Label
var title_scroll: ScrollContainer
var title_previous: Button
var title_more: Button
var title_close: Button
var title_clear: Button
var title_buttons: Array[Button] = []
var chat_filter := "all"
var player_menu: PanelContainer
var player_menu_name := ""
var player_menu_box: VBoxContainer
var player_menu_title: Label
var player_menu_scroll: ScrollContainer
var player_menu_close: Button
var player_menu_pages: HBoxContainer
var player_menu_previous: Button
var player_menu_more: Button
var player_menu_at := Vector2.ZERO
var player_menu_mode := "main" # main | report | safety | block_confirm | mark (pickers)
var player_menu_state := {} # {muted, blocked, social} from the world layer, labels only
var invite_popup: PanelContainer
var invite_label: Label
var loot_roll_bar: PanelContainer
var loot_roll_label: Label
var loot_roll_requested := false
var loot_layout_queued := false
var emote_button: Button
var emote_bar: PanelContainer
var emote_buttons: Array[Button] = []
var ping_button: Button
var ping_bar: PanelContainer
var ping_buttons: Array[Button] = []
var away_button: Button
var ready_bar: PanelContainer
var ready_label: Label
var ready_buttons: Array[Button] = []
var duel_bar: PanelContainer
var duel_label: Label
var duel_buttons: Array[Button] = []
var duel_running := false # bar shows Tap! / Leave instead of Accept / Decline
# Keep in sync with world_presence EMOTE_COMMANDS + server allowlist;
# emote_chat_smoke pins the two client lists together.
const EMOTE_WORDS := ["wave", "bow", "cheer", "clap", "laugh", "dance", "sit", "thank"]
# Keep in sync with world_presence PARTY_PING_KINDS + server allowlist;
# party_ping_smoke pins the two client lists together.
const PING_WORDS := ["here", "help", "look", "ready", "wait", "go"]
const FILTER_CHANNELS := ["all", "world", "nearby", "party", "guild", "whisper"]
# Bottom-left dock geometry (anchors 0,1): panel sits above the screen
# edge, clear of the centred hotbar dock and bottom-right menu corner.
const DOCK_LEFT := 10.0
const DOCK_WIDTH := 370.0
const DOCK_HEIGHT := 240.0 # Actual panel minimum is 232px; leave room for the input row.
const DOCK_BOTTOM := -10.0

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
	toggle_button.anchor_left = 0.0
	toggle_button.anchor_right = 0.0
	toggle_button.anchor_top = 1.0
	toggle_button.anchor_bottom = 1.0
	toggle_button.offset_left = DOCK_LEFT
	toggle_button.offset_top = DOCK_BOTTOM - DOCK_HEIGHT - 28.0
	toggle_button.offset_right = DOCK_LEFT + 80.0
	toggle_button.offset_bottom = DOCK_BOTTOM - DOCK_HEIGHT - 4.0
	toggle_button.pressed.connect(_toggle)
	root.add_child(toggle_button)

	# Unread-mail badge: persistent next to Chat, hidden at zero. Clicking
	# opens the panel and asks the world layer for the mailbox list.
	mail_badge = Button.new()
	mail_badge.text = "✉ 0"
	mail_badge.tooltip_text = "Unread letters — open your mailbox"
	mail_badge.add_theme_font_size_override("font_size", 11)
	mail_badge.anchor_left = 0.0
	mail_badge.anchor_right = 0.0
	mail_badge.anchor_top = 1.0
	mail_badge.anchor_bottom = 1.0
	mail_badge.offset_left = DOCK_LEFT + 84.0
	mail_badge.offset_top = DOCK_BOTTOM - DOCK_HEIGHT - 28.0
	mail_badge.offset_right = DOCK_LEFT + 144.0
	mail_badge.offset_bottom = DOCK_BOTTOM - DOCK_HEIGHT - 4.0
	mail_badge.visible = false
	mail_badge.pressed.connect(func():
		show_panel()
		mail_requested.emit())
	root.add_child(mail_badge)

	# Emote toggle beside Chat (wave 78): reachable while the dock is
	# collapsed on touch, like the loot bar. Opens the emote bar above.
	emote_button = Button.new()
	emote_button.text = "Emote"
	emote_button.tooltip_text = "Wave, bow, cheer and more — nearby players see it"
	emote_button.add_theme_font_size_override("font_size", 11)
	emote_button.anchor_left = 0.0
	emote_button.anchor_right = 0.0
	emote_button.anchor_top = 1.0
	emote_button.anchor_bottom = 1.0
	emote_button.offset_left = DOCK_LEFT + 148.0
	emote_button.offset_top = DOCK_BOTTOM - DOCK_HEIGHT - 28.0
	emote_button.offset_right = DOCK_LEFT + 212.0
	emote_button.offset_bottom = DOCK_BOTTOM - DOCK_HEIGHT - 4.0
	emote_button.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
	emote_button.pressed.connect(func(): _toggle_quick(emote_bar))
	root.add_child(emote_button)

	# Ping toggle beside Emote (wave 82): hidden until the world layer
	# says we are in a party on a ping-capable server (set_ping_visible).
	ping_button = Button.new()
	ping_button.text = "Ping"
	ping_button.tooltip_text = "Signal your party — here, help, look, ready, wait, go"
	ping_button.add_theme_font_size_override("font_size", 11)
	ping_button.anchor_left = 0.0
	ping_button.anchor_right = 0.0
	ping_button.anchor_top = 1.0
	ping_button.anchor_bottom = 1.0
	ping_button.offset_left = DOCK_LEFT + 216.0
	ping_button.offset_top = DOCK_BOTTOM - DOCK_HEIGHT - 28.0
	ping_button.offset_right = DOCK_LEFT + 280.0
	ping_button.offset_bottom = DOCK_BOTTOM - DOCK_HEIGHT - 4.0
	ping_button.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
	ping_button.visible = false
	ping_button.pressed.connect(func(): _toggle_quick(ping_bar))
	root.add_child(ping_button)

	# Away toggle beside Ping (wave 90): hidden until the world layer
	# says the server speaks away_status_v1 (set_away_visible); label
	# flips to Back while away so the state is visible at a glance.
	away_button = Button.new()
	away_button.text = "Away"
	away_button.tooltip_text = "Mark yourself away — tap again when you're back (same as /away, /back)"
	away_button.add_theme_font_size_override("font_size", 11)
	away_button.anchor_left = 0.0
	away_button.anchor_right = 0.0
	away_button.anchor_top = 1.0
	away_button.anchor_bottom = 1.0
	away_button.offset_left = DOCK_LEFT + 284.0
	away_button.offset_top = DOCK_BOTTOM - DOCK_HEIGHT - 28.0
	away_button.offset_right = DOCK_LEFT + 348.0
	away_button.offset_bottom = DOCK_BOTTOM - DOCK_HEIGHT - 4.0
	away_button.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
	away_button.visible = false
	away_button.pressed.connect(func(): away_chosen.emit())
	root.add_child(away_button)
	# Say toggle: set phrases, shown only on a safe-chat server.
	phrase_button = ping_button.duplicate(0) as Button
	phrase_button.text = "Say"
	phrase_button.tooltip_text = "Say a ready-made phrase"
	phrase_button.offset_left = DOCK_LEFT + 352.0
	phrase_button.offset_right = DOCK_LEFT + 416.0
	phrase_button.visible = false
	phrase_button.pressed.connect(func(): _toggle_quick(phrase_bar))
	root.add_child(phrase_button)

	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = DOCK_LEFT
	panel.offset_top = DOCK_BOTTOM - DOCK_HEIGHT
	panel.offset_right = DOCK_LEFT + DOCK_WIDTH
	panel.offset_bottom = DOCK_BOTTOM
	# If font metrics grow, keep the anchored bottom margin rather than clipping the input.
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var dock_style := StyleBoxFlat.new()
	dock_style.bg_color = Color(0.05, 0.07, 0.05, 0.72)
	dock_style.border_color = Color(0.85, 0.72, 0.42, 0.55)
	dock_style.set_border_width_all(1)
	dock_style.set_corner_radius_all(8)
	dock_style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", dock_style)
	# Classic dock: log visible by default, toggle collapses it. On touch
	# it starts collapsed so it does not cover the touch controls.
	panel.visible = not start_collapsed
	toggle_button.text = "Chat (0)" if start_collapsed else "Chat ▾"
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
	log.custom_minimum_size = Vector2(280, 84) # Compact scrollable history; never push the send row below the viewport.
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
	filter_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(filter_count)
	# Who button (wave 91): hidden until the world layer says the
	# server speaks who_v1 (set_who_visible).
	who_button = Button.new()
	who_button.text = "Who"
	who_button.tooltip_text = "See who's online (same as /who)"
	who_button.add_theme_font_size_override("font_size", 11)
	who_button.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
	who_button.visible = false
	who_button.pressed.connect(func(): who_chosen.emit())
	filter_row.add_child(who_button)
	# Title button (wave 93): hidden until the world layer says the
	# server speaks titles_v1 (set_title_visible).
	title_button = Button.new()
	title_button.text = "Title"
	title_button.tooltip_text = "Pick the title under your name (same as /title)"
	title_button.add_theme_font_size_override("font_size", 11)
	title_button.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
	title_button.visible = false
	title_button.pressed.connect(func():
		if title_panel.visible:
			title_panel.visible = false
		else:
			title_list_requested.emit())
	filter_row.add_child(title_button)

	var tools := HBoxContainer.new()
	v.add_child(tools)
	channels = OptionButton.new()
	channels.add_item("World", 0)
	channels.add_item("Nearby", 1)
	channels.add_item("Party", 2)
	channels.add_item("Guild", 3)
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

	_build_player_menu()
	_build_invite_popup()
	_build_loot_roll_bar()
	quick_backdrop = ColorRect.new()
	quick_backdrop.color = Color(0.0, 0.0, 0.0, 0.24)
	quick_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quick_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	quick_backdrop.hide()
	root.add_child(quick_backdrop)
	_build_emote_bar()
	_build_phrase_bar()
	_build_ping_bar()
	_build_ready_bar()
	_build_duel_bar()
	_build_title_panel()
	root.get_viewport().size_changed.connect(_resize_quick)
	# Coalesce layout after viewport changes and other social surfaces
	# finish their container reflow. No per-frame geometry work.
	root.get_viewport().size_changed.connect(_queue_loot_layout)
	for surface in [panel, invite_popup, ready_bar, duel_bar, quick_backdrop, player_menu, title_panel, toggle_button, mail_badge, emote_button, ping_button, away_button, phrase_button]:
		surface.visibility_changed.connect(_queue_loot_layout)
		surface.item_rect_changed.connect(_queue_loot_layout)

const PLAYER_MENU_MAIN := [["Invite to Party", "invite"], ["Follow", "follow"], ["Add Friend", "friend"], ["Guild Invite", "guild_invite"], ["Whisper / Message", "whisper"], ["Inspect", "inspect"], ["Trade", "trade"], ["Commission Craft", "commission"], ["Mute / Block...", "safety"], ["Report...", "report"], ["Close", "close"]]
# Same reason vocabulary as /report and the server's chat_report gate.
const PLAYER_MENU_REPORT := [["Report: Spam", "report:spam"], ["Report: Harassment", "report:harassment"], ["Report: Abuse", "report:abuse"], ["Report: Other", "report:other"], ["Back", "back"]]

func _build_player_menu() -> void:
	player_menu = PanelContainer.new()
	player_menu.visible = false
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0.12, 0.16, 0.15, 0.97)
	frame.border_color = Color(0.72, 0.58, 0.34, 0.90)
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(8)
	frame.set_content_margin_all(6)
	player_menu.add_theme_stylebox_override("panel", frame)
	root.add_child(player_menu)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	player_menu.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	player_menu_title = Label.new()
	player_menu_title.name = "Title"
	player_menu_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_menu_title.clip_text = true
	player_menu_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header.add_child(player_menu_title)
	player_menu_close = Button.new()
	player_menu_close.text = "Close"
	player_menu_close.custom_minimum_size = Vector2(66, 44)
	player_menu_close.focus_mode = Control.FOCUS_ALL
	player_menu_close.pressed.connect(func(): _on_player_action("close"))
	header.add_child(player_menu_close)
	player_menu_scroll = ScrollContainer.new()
	player_menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	player_menu_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	player_menu_scroll.follow_focus = true
	player_menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(player_menu_scroll)
	player_menu_box = VBoxContainer.new()
	player_menu_box.add_theme_constant_override("separation", 4)
	player_menu_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_menu_scroll.add_child(player_menu_box)
	# Some touch browsers deliver button taps but not ScrollContainer's
	# touch drag. Keep explicit paged access to every row in either case.
	player_menu_pages = HBoxContainer.new()
	column.add_child(player_menu_pages)
	player_menu_previous = Button.new()
	player_menu_previous.text = "Previous"
	player_menu_previous.custom_minimum_size.y = 40.0
	player_menu_previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_menu_previous.pressed.connect(func(): _page_player_menu(-1))
	player_menu_pages.add_child(player_menu_previous)
	player_menu_more = Button.new()
	player_menu_more.text = "More"
	player_menu_more.custom_minimum_size.y = 40.0
	player_menu_more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_menu_more.pressed.connect(func(): _page_player_menu(1))
	player_menu_pages.add_child(player_menu_more)
	var scroll_bar := player_menu_scroll.get_v_scroll_bar()
	scroll_bar.changed.connect(_refresh_player_menu_pages)
	scroll_bar.value_changed.connect(func(_value): _refresh_player_menu_pages())
	root.get_viewport().size_changed.connect(_resize_player_menu)
	_fill_player_menu("main")

# A full-height player menu can be taller than a landscape phone's entire
# viewport. Preserve all action rows, but contain the scrolling list and
# keep the title and an unconditional Close above it at every size.
func _resize_player_menu() -> void:
	if not is_instance_valid(player_menu) or not player_menu.visible:
		return
	var view := root.get_viewport_rect().size
	var width := minf(284.0, maxf(100.0, view.x - 16.0))
	var desired := 58.0 + player_menu_box.get_child_count() * 48.0
	var max_height := minf(view.y - 16.0, maxf(140.0, view.y * 0.55))
	# Short confirmation pickers fit without paging; longer menus keep their
	# fixed navigation visible even if the native scrollbar is tiny.
	player_menu_pages.visible = desired > max_height
	var height := minf(desired + (44.0 if player_menu_pages.visible else 0.0), max_height)
	player_menu.size = Vector2(width, height)
	player_menu.position = Vector2(clampf(player_menu_at.x, 8.0, maxf(8.0, view.x - width - 8.0)), clampf(player_menu_at.y, 8.0, maxf(8.0, view.y - height - 8.0)))

func _refresh_player_menu_pages() -> void:
	var scrollbar := player_menu_scroll.get_v_scroll_bar()
	player_menu_previous.disabled = scrollbar.value <= scrollbar.min_value + 1.0
	player_menu_more.disabled = scrollbar.value >= scrollbar.max_value - scrollbar.page - 1.0

func _page_player_menu(direction: int) -> void:
	var scrollbar := player_menu_scroll.get_v_scroll_bar()
	player_menu_scroll.scroll_vertical += direction * roundi(maxf(48.0, scrollbar.page - 32.0))
	_refresh_player_menu_pages()

## Swap the menu buttons between the main actions and the report
## reason picker, in place, so touch targets stay big and the panel
## never moves under the player's finger.
func _fill_player_menu(mode: String) -> void:
	player_menu_mode = mode
	for child in player_menu_box.get_children():
		player_menu_box.remove_child(child)
		child.queue_free()
	player_menu_title.text = ("Report %s" % player_menu_name) if mode == "report" else (("Mark %s" % player_menu_name) if mode == "mark" else (("Mute / Block %s" % player_menu_name) if mode in ["safety", "block_confirm"] else player_menu_name))
	player_menu_title.tooltip_text = player_menu_title.text
	for entry in _player_menu_entries(mode):
		var b := Button.new()
		if entry[1] == "close":
			b.free()
			continue
		b.text = entry[0]
		b.custom_minimum_size = Vector2(0, 44)
		b.clip_text = true
		var action: String = entry[1]
		b.pressed.connect(func(): _on_player_action(action))
		player_menu_box.add_child(b)
	player_menu_scroll.scroll_vertical = 0
	_resize_player_menu()

## Picker rows. Safety labels come from player_menu_state (world layer
## cache: chat_mute_ack + social_state mutes/blocks); the UI itself
## tracks nothing. Block rows only exist for account (social) play —
## guests get the session mute, which is all the server offers them.
func _player_menu_entries(mode: String) -> Array:
	if mode == "report":
		return PLAYER_MENU_REPORT
	# Wave 89: marker picker rows; same marker vocabulary as /mark
	# and the server. The current tag is labelled so re-picking it
	# (which moves nothing) is an informed tap, not a guess.
	if mode == "mark":
		var mark_rows: Array = []
		for marker_id in ["bell", "leaf", "star", "moon", "acorn", "feather"]:
			mark_rows.append(["Mark %s%s" % [marker_id, " (current)" if str(player_menu_state.get("marker", "")) == marker_id else ""], "mark:" + marker_id])
		mark_rows.append(["Clear Mark", "mark:clear"])
		mark_rows.append(["Back", "back"])
		return mark_rows
	if mode == "block_confirm":
		return [["Confirm Block", "block"], ["Back", "safety"]]
	if mode == "safety":
		var rows := [["Unmute" if player_menu_state.get("muted", false) else "Mute", "unmute" if player_menu_state.get("muted", false) else "mute"]]
		if player_menu_state.get("social", false):
			rows.append(["Unblock" if player_menu_state.get("blocked", false) else "Block...", "unblock" if player_menu_state.get("blocked", false) else "block_confirm"])
		rows.append(["Back", "back"])
		return rows
	# Add Friend is account play only, like Block; guests never see it.
	# Follow reads Stop Following while this member is being followed.
	var main_rows: Array = PLAYER_MENU_MAIN.map(func(row: Array) -> Array:
		return ["Stop Following", "follow"] if row[1] == "follow" and player_menu_state.get("following", false) else row)
	if not player_menu_state.get("social", false):
		main_rows = main_rows.filter(func(row: Array) -> bool: return row[1] not in ["friend", "guild_invite"])
	# Existing advertised capability gates remain authoritative. The absent
	# economy/commission feature must not create dead buttons in this menu.
	if not player_menu_state.get("trade", true):
		main_rows = main_rows.filter(func(row: Array) -> bool: return row[1] != "trade")
	if not player_menu_state.get("commission", true):
		main_rows = main_rows.filter(func(row: Array) -> bool: return row[1] != "commission")
	# Wave 85: leader party controls were slash-only with typed names
	# (/kick Name, /promote Name). Rows exist only when the world
	# layer says I lead and this player is in my party.
	if player_menu_state.get("party_leader", false):
		var at := main_rows.find_custom(func(row: Array) -> bool: return row[1] == "safety")
		main_rows.insert(at, ["Make Leader", "promote"])
		main_rows.insert(at, ["Kick from Party", "kick"])
	# Wave 87: challenging was slash-only (/duel Name) even though
	# answering got buttons in Wave 84. Row only when the world layer
	# says duel_v1 is on and this player is actually nearby.
	if player_menu_state.get("duel", false):
		var duel_at := main_rows.find_custom(func(row: Array) -> bool: return row[1] == "safety")
		main_rows.insert(duel_at, ["Duel (tap-spar)", "duel"])
	# Wave 89: tagging a member was leader slash-only (/mark Name
	# bell) even though loot/ready/duel got buttons. One row opens
	# the marker picker in place; world layer gates it to the
	# leader looking at an online party member.
	if player_menu_state.get("party_mark", false):
		var mark_at := main_rows.find_custom(func(row: Array) -> bool: return row[1] == "safety")
		main_rows.insert(mark_at, ["Mark...", "mark"])
	return main_rows

func _build_invite_popup() -> void:
	invite_popup = PanelContainer.new()
	invite_popup.anchor_left = 0.5
	invite_popup.anchor_right = 0.5
	invite_popup.anchor_top = 0.0
	invite_popup.anchor_bottom = 0.0
	invite_popup.offset_left = -170.0
	invite_popup.offset_top = 90.0
	invite_popup.offset_right = 170.0
	invite_popup.offset_bottom = 190.0
	invite_popup.visible = false
	root.add_child(invite_popup)
	var v := VBoxContainer.new()
	invite_popup.add_child(v)
	invite_label = Label.new()
	invite_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	invite_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(invite_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for entry in [["Accept", true], ["Decline", false]]:
		var b := Button.new()
		b.text = entry[0]
		b.custom_minimum_size = Vector2(120, 44)
		var accepted: bool = entry[1]
		b.pressed.connect(func():
			invite_popup.visible = false
			invite_responded.emit(accepted))
		row.add_child(b)

## Mouse click or touch tap on a player/nameplate opens this menu at
## the pointer, clamped on screen. Big buttons for touch.
func show_player_menu(player_name: String, at: Vector2, state: Dictionary = {}) -> void:
	close_quick_actions()
	if is_instance_valid(title_panel):
		title_panel.hide()
	player_menu_name = player_name
	player_menu_state = state
	player_menu_at = at
	get_viewport().gui_release_focus()
	player_menu.visible = true
	_fill_player_menu("main")
	_resize_player_menu()
	# Container minimums settle on the next layout pass.
	_resize_player_menu.call_deferred()

func _on_player_action(action: String) -> void:
	if player_menu_name.is_empty():
		player_menu.visible = false
		return
	# Report... / Mute-Block... / Back only swap the picker in place;
	# nothing is sent until a final button is picked. Block... first
	# swaps to its confirm rows (action "block" only emits from there).
	if action == "report":
		_fill_player_menu("report")
		return
	if action == "safety":
		_fill_player_menu("safety")
		return
	if action == "block_confirm":
		_fill_player_menu("block_confirm")
		return
	if action == "mark":
		_fill_player_menu("mark")
		return
	if action == "back":
		_fill_player_menu("main")
		return
	player_menu.visible = false
	if action == "close":
		return
	if action == "whisper":
		prefill("/w %s " % player_menu_name)
	player_action.emit(action, player_menu_name)

## Standing Need / Greed / Pass card. Its visibility is driven by the
## server's party sharing agreement, not by local rewards or item ownership.
## On short viewports never place it over transient ready / duel / invite
## responses, vital portraits or the chat input; compact and reflow instead.
func _build_loot_roll_bar() -> void:
	loot_roll_bar = PanelContainer.new()
	loot_roll_bar.visible = false
	root.add_child(loot_roll_bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	loot_roll_bar.add_child(row)
	loot_roll_label = Label.new()
	loot_roll_label.text = "Loot roll:"
	row.add_child(loot_roll_label)
	for entry in [["Need", "need"], ["Greed", "greed"], ["Pass", "pass"]]:
		var b := Button.new()
		b.text = entry[0]
		b.tooltip_text = "Roll %s for party loot (same as /roll %s)" % [entry[0], entry[1]]
		b.custom_minimum_size = Vector2(84, 44)
		b.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
		var choice: String = entry[1]
		b.pressed.connect(func(): loot_roll_chosen.emit(choice))
		row.add_child(b)

func _queue_loot_layout() -> void:
	if not loot_roll_requested or loot_layout_queued:
		return
	loot_layout_queued = true
	_resize_loot_roll_bar.call_deferred()

func _resize_loot_roll_bar() -> void:
	loot_layout_queued = false
	if not is_instance_valid(loot_roll_bar):
		return
	if not loot_roll_requested or quick_actions_open() or player_menu.visible or title_panel.visible:
		loot_roll_bar.hide()
		return
	var view := root.get_viewport_rect().size
	var width := minf(DOCK_WIDTH, view.x - DOCK_LEFT * 2.0)
	loot_roll_label.visible = width >= 340.0
	var min_size := loot_roll_bar.get_combined_minimum_size()
	if width < min_size.x:
		loot_roll_bar.hide()
		return
	var height := maxf(48.0, min_size.y)
	var bottom := view.y - height - DOCK_LEFT
	if bottom < DOCK_LEFT:
		loot_roll_bar.hide()
		return
	var upper := minf(132.0, bottom)
	# Preserve the old comfortable desktop slot when it fits, or shift
	# below the portrait band. Consider only *visible* other chat controls.
	var desired := clampf(view.y + DOCK_BOTTOM - DOCK_HEIGHT - 80.0, upper, bottom)
	var occupied: Array[Rect2] = []
	for control in [panel, invite_popup, ready_bar, duel_bar, toggle_button, mail_badge, emote_button, ping_button, away_button, phrase_button]:
		if is_instance_valid(control) and control.is_visible_in_tree():
			occupied.append(control.get_global_rect().grow(6.0))
	# Search slot boundaries, not every pixel. If the left column is busy,
	# a right-edge column is only used on sufficiently wide viewports.
	var xs: Array[float] = [DOCK_LEFT]
	if view.x >= width * 2.0 + DOCK_LEFT * 3.0:
		xs.append(view.x - width - DOCK_LEFT)
	for x in xs:
		var candidates: Array[float] = [desired, upper, bottom]
		for rect in occupied:
			candidates.append(rect.position.y - height)
			candidates.append(rect.end.y)
		candidates.sort_custom(func(a: float, b: float): return absf(a - desired) < absf(b - desired))
		for y in candidates:
			if y < upper or y > bottom:
				continue
			var slot := Rect2(Vector2(x, y), Vector2(width, height))
			if occupied.any(func(rect: Rect2): return slot.intersects(rect)):
				continue
			loot_roll_bar.position = slot.position
			loot_roll_bar.size = slot.size
			loot_roll_bar.show()
			return
	# The smallest window can have multiple time-limited prompts. Keep
	# them clickable; defer the persistent roll card until they close.
	# /roll remains available in chat and the server agreement is retained.
	loot_roll_bar.hide()

func set_loot_roll_visible(on: bool) -> void:
	loot_roll_requested = on
	_resize_loot_roll_bar()
	_queue_loot_layout()

## Buttons beside the chat dock are below the touch joystick boundary.
## Reserve only the visible button rectangles before the touch controller
## acquires a finger; ordinary world gestures elsewhere remain unchanged.
func quick_control_at(at: Vector2) -> bool:
	if not visible:
		return false
	# Nonmodal social cards own their visible GUI rectangles. Touch
	# elsewhere continues moving normally; these buttons never claim a stick.
	for card in [ready_bar, duel_bar, loot_roll_bar]:
		if is_instance_valid(card) and card.is_visible_in_tree() and card.get_global_rect().has_point(at):
			return true
	for button in [toggle_button, mail_badge, emote_button, ping_button, away_button, phrase_button]:
		if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(at):
			return true
	return false

func quick_actions_open() -> bool:
	return visible and is_instance_valid(quick_active) and quick_active.visible

func close_quick_actions() -> void:
	var was_open := is_instance_valid(quick_active) and quick_active.visible
	for surface in [phrase_bar, emote_bar, ping_bar]:
		if is_instance_valid(surface):
			surface.hide()
	quick_active = null
	if is_instance_valid(quick_backdrop):
		quick_backdrop.hide()
	if was_open and is_instance_valid(panel):
		panel.visible = quick_dock_was_visible
		get_viewport().gui_release_focus()

func _toggle_quick(surface: PanelContainer) -> void:
	if not is_instance_valid(surface):
		return
	if surface.visible:
		close_quick_actions()
		return
	close_quick_actions()
	if is_instance_valid(player_menu): player_menu.hide()
	if is_instance_valid(title_panel): title_panel.hide()
	quick_dock_was_visible = panel.visible
	panel.hide()
	get_viewport().gui_release_focus()
	quick_active = surface
	quick_backdrop.show()
	# Other shared cards/notifications remain intact, but neither a click
	# outside nor an underlying button may fire through this palette.
	root.move_child(quick_backdrop, -1)
	root.move_child(surface, -1)
	surface.show()
	var scroll: ScrollContainer = quick_sections[surface].scroll
	scroll.scroll_vertical = 0
	_resize_quick()
	_resize_quick.call_deferred()
	quick_actions_opened.emit()

func _new_quick_panel(heading: String) -> PanelContainer:
	var surface := PanelContainer.new()
	surface.hide()
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0.12, 0.16, 0.15, 0.97)
	frame.border_color = Color(0.72, 0.58, 0.34, 0.90)
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(8)
	frame.set_content_margin_all(8)
	surface.add_theme_stylebox_override("panel", frame)
	root.add_child(surface)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	surface.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var label := Label.new()
	label.text = heading
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(label)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(66, 44)
	close.pressed.connect(close_quick_actions)
	header.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	var footer := HBoxContainer.new()
	column.add_child(footer)
	var previous := Button.new()
	previous.text = "Previous"
	previous.custom_minimum_size.y = 40
	previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous.pressed.connect(func(): _page_quick(surface, -1))
	footer.add_child(previous)
	var more := Button.new()
	more.text = "More"
	more.custom_minimum_size.y = 40
	more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	more.pressed.connect(func(): _page_quick(surface, 1))
	footer.add_child(more)
	quick_sections[surface] = {"scroll":scroll, "grid":grid, "close":close, "footer":footer, "previous":previous, "more":more}
	var bar := scroll.get_v_scroll_bar()
	bar.changed.connect(func(): _refresh_quick_pages(surface))
	bar.value_changed.connect(func(_value): _refresh_quick_pages(surface))
	return surface

func _resize_quick() -> void:
	if not quick_actions_open():
		return
	var view := root.get_viewport_rect().size
	var section: Dictionary = quick_sections[quick_active]
	var grid: GridContainer = section.grid
	grid.columns = 1 if view.x < 380 else 2
	var rows := ceili(float(grid.get_child_count()) / float(grid.columns))
	var desired := 64.0 + rows * 48.0
	var height := minf(420.0, maxf(100.0, view.y - 16.0))
	section.footer.visible = desired > height
	quick_active.size = Vector2(minf(440.0, maxf(120.0, view.x - 16.0)), minf(desired + (44.0 if section.footer.visible else 0.0), height))
	quick_active.position = (view - quick_active.size) * 0.5

func _refresh_quick_pages(surface: PanelContainer) -> void:
	var section: Dictionary = quick_sections[surface]
	var scroll: ScrollContainer = section.scroll
	var bar := scroll.get_v_scroll_bar()
	section.previous.disabled = bar.value <= bar.min_value + 1.0
	section.more.disabled = bar.value >= bar.max_value - bar.page - 1.0

func _page_quick(surface: PanelContainer, direction: int) -> void:
	var scroll: ScrollContainer = quick_sections[surface].scroll
	var bar := scroll.get_v_scroll_bar()
	scroll.scroll_vertical += direction * roundi(maxf(48.0, bar.page - 24.0))
	_refresh_quick_pages(surface)

func _quick_row(text: String, detail: String) -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = detail
	button.custom_minimum_size = Vector2(0, 44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	button.focus_mode = Control.FOCUS_NONE
	return button

func _build_phrase_bar() -> void:
	phrase_bar = _new_quick_panel("Say a phrase")
	phrase_grid = quick_sections[phrase_bar].grid

## Empty dictionary hides the Say button (server without safe chat).
func set_phrases(phrases: Dictionary) -> void:
	phrase_button.visible = not phrases.is_empty()
	if phrases.is_empty():
		if quick_active == phrase_bar: close_quick_actions()
		else: phrase_bar.hide()
	for child in phrase_grid.get_children():
		phrase_grid.remove_child(child)
		child.queue_free()
	for id in phrases:
		var b := _quick_row(str(phrases[id]), str(phrases[id]))
		var phrase := str(id)
		b.pressed.connect(func():
			close_quick_actions()
			phrase_chosen.emit(phrase))
		phrase_grid.add_child(b)
	if quick_active == phrase_bar: _resize_quick.call_deferred()

func send_channel() -> String:
	return "party" if channels.selected == 2 else ("nearby" if channels.selected == 1 else "world")

## Emote bar above the loot bar (wave 78), hidden until the Emote
## toggle is tapped; picking one closes it so it never covers play.
func _build_emote_bar() -> void:
	emote_bar = _new_quick_panel("Emotes")
	var grid: GridContainer = quick_sections[emote_bar].grid
	for word in EMOTE_WORDS:
		var b := _quick_row(word.capitalize(), "%s nearby players (same as /%s)" % [word.capitalize(), word])
		var emote: String = word
		b.pressed.connect(func():
			close_quick_actions()
			emote_chosen.emit(emote))
		grid.add_child(b)
		emote_buttons.append(b)

## Ping bar in the emote bar's slot (wave 82); the two bars are
## mutually exclusive so they never stack over play. Picking a signal
## closes it, like emotes.
func _build_ping_bar() -> void:
	ping_bar = _new_quick_panel("Signal your party")
	var grid: GridContainer = quick_sections[ping_bar].grid
	for word in PING_WORDS:
		var b := _quick_row(word.capitalize(), "Ping your party: %s (same as /ping %s)" % [word, word])
		var kind: String = word
		b.pressed.connect(func():
			close_quick_actions()
			ping_chosen.emit(kind))
		grid.add_child(b)
		ping_buttons.append(b)

func set_ping_visible(on: bool) -> void:
	if ping_button != null:
		ping_button.visible = on
	if not on and ping_bar != null:
		if quick_active == ping_bar: close_quick_actions()
		else: ping_bar.hide()

func set_away_visible(on: bool, is_away: bool) -> void:
	if away_button != null:
		away_button.visible = on
		away_button.text = "Back" if is_away else "Away"

func set_who_visible(on: bool) -> void:
	if who_button != null:
		who_button.visible = on

func set_title_visible(on: bool) -> void:
	if title_button != null:
		title_button.visible = on
	if not on and title_panel != null:
		title_panel.visible = false

## Titles belong to an independent, bounded reading/selection surface.
## The server still owns eligibility and selection; reopening only rebuilds
## presentation. Paging buttons provide touch access even when drag does not scroll.
func _build_title_panel() -> void:
	title_panel = PanelContainer.new()
	title_panel.visible = false
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0.12, 0.16, 0.15, 0.97)
	frame.border_color = Color(0.72, 0.58, 0.34, 0.90)
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(8)
	frame.set_content_margin_all(8)
	title_panel.add_theme_stylebox_override("panel", frame)
	root.add_child(title_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	title_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	title_heading = Label.new()
	title_heading.text = "Your title"
	title_heading.clip_text = true
	title_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_heading)
	title_close = Button.new()
	title_close.text = "Close"
	title_close.custom_minimum_size = Vector2(66, 44)
	title_close.pressed.connect(func(): title_panel.hide())
	header.add_child(title_close)
	var hint := Label.new()
	hint.text = "Choose an earned title. Titles last for this session."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 12)
	column.add_child(hint)
	title_scroll = ScrollContainer.new()
	title_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	title_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	title_scroll.follow_focus = true
	title_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(title_scroll)
	title_box = VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 4)
	title_scroll.add_child(title_box)
	var footer := HBoxContainer.new()
	column.add_child(footer)
	title_previous = Button.new()
	title_previous.text = "Previous"
	title_previous.custom_minimum_size.y = 40
	title_previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_previous.pressed.connect(func(): _page_titles(-1))
	footer.add_child(title_previous)
	title_more = Button.new()
	title_more.text = "More"
	title_more.custom_minimum_size.y = 40
	title_more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_more.pressed.connect(func(): _page_titles(1))
	footer.add_child(title_more)
	title_clear = Button.new()
	title_clear.text = "Clear"
	title_clear.custom_minimum_size.y = 40
	title_clear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_clear.tooltip_text = "Wear no title"
	title_clear.pressed.connect(func(): title_chosen.emit("clear"))
	footer.add_child(title_clear)
	var bar := title_scroll.get_v_scroll_bar()
	bar.changed.connect(_refresh_title_pages)
	bar.value_changed.connect(func(_value): _refresh_title_pages())
	root.get_viewport().size_changed.connect(_resize_title_panel)

func _resize_title_panel() -> void:
	if not is_instance_valid(title_panel) or not title_panel.visible:
		return
	var view := root.get_viewport_rect().size
	title_panel.size = Vector2(minf(430, maxf(180, view.x - 16)), minf(420, maxf(180, view.y - 16)))
	title_panel.position = (view - title_panel.size) * 0.5

func _refresh_title_pages() -> void:
	var bar := title_scroll.get_v_scroll_bar()
	title_previous.disabled = bar.value <= bar.min_value + 1
	title_more.disabled = bar.value >= bar.max_value - bar.page - 1

func _page_titles(direction: int) -> void:
	var bar := title_scroll.get_v_scroll_bar()
	title_scroll.scroll_vertical += direction * roundi(maxf(52, bar.page - 24))
	_refresh_title_pages()

func show_title_picker(titles: Array, selected: String, worn: String) -> void:
	if title_panel == null:
		return
	close_quick_actions()
	player_menu.hide()
	get_viewport().gui_release_focus()
	for b in title_buttons:
		title_box.remove_child(b)
		b.queue_free()
	title_buttons.clear()
	title_heading.text = "Your title: " + (worn if not worn.is_empty() else "none")
	var is_wearing := false
	for entry in titles:
		if not (entry is Dictionary):
			continue
		var tid := str(entry.get("id", ""))
		var earned := bool(entry.get("earned", false))
		is_wearing = is_wearing or (tid == selected and not selected.is_empty())
		var row := Button.new()
		row.text = ("%s%s%s\n%s" % ["Earned: " if earned else "Locked: ", str(entry.get("label", "")), " (wearing)" if tid == selected else "", str(entry.get("requirement", ""))])
		row.tooltip_text = "Wear this title" if earned else "Not earned yet"
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.custom_minimum_size = Vector2(0, 58)
		row.clip_text = true
		row.disabled = not earned or tid == selected
		if earned and tid != selected:
			row.pressed.connect(func(): title_chosen.emit(tid))
		title_box.add_child(row)
		title_buttons.append(row)
	title_clear.disabled = not is_wearing
	title_panel.show()
	title_scroll.scroll_vertical = 0
	_resize_title_panel()
	_resize_title_panel.call_deferred()
	_refresh_title_pages.call_deferred()

## Ready / Not Ready bar above the emote/ping slot (wave 83), so it
## never overlaps the loot bar or an open emote/ping bar and stays
## reachable while the dock is collapsed on touch. The world layer
## shows it while a ready check is pending and hides it on the
## result; picking an answer does not close it (flip-answering is
## supported server-side until the result lands).
func _build_ready_bar() -> void:
	ready_bar = PanelContainer.new()
	ready_bar.anchor_left = 0.0
	ready_bar.anchor_right = 0.0
	ready_bar.anchor_top = 0.0
	ready_bar.anchor_bottom = 0.0
	ready_bar.visible = false
	root.add_child(ready_bar)
	# The leader's name must not stretch the actionable party prompt
	# across world cards. Keep a compact wrapped heading and two targets.
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	ready_bar.add_child(box)
	ready_label = Label.new()
	ready_label.text = "Ready check?"
	ready_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ready_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ready_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(ready_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	for entry in [["Ready", true], ["Not Ready", false]]:
		var b := Button.new()
		b.text = entry[0]
		b.tooltip_text = "Answer the ready check (same as /%s)" % ("ready" if entry[1] else "notready")
		b.custom_minimum_size = Vector2(84, 44)
		b.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
		var answer: bool = entry[1]
		b.pressed.connect(func(): ready_chosen.emit(answer))
		row.add_child(b)
		ready_buttons.append(b)
	root.get_viewport().size_changed.connect(_resize_ready_bar)

func _resize_ready_bar() -> void:
	if not is_instance_valid(ready_bar) or not ready_bar.visible:
		return
	var view := root.get_viewport_rect().size
	var width := minf(DOCK_WIDTH, maxf(190.0, view.x - DOCK_LEFT * 2.0))
	ready_bar.size = Vector2(width, 86.0)
	var bottom_limit := maxf(DOCK_LEFT, view.y - ready_bar.size.y - DOCK_LEFT)
	var upper_clearance := minf(132.0, bottom_limit)
	# If both nonmodal social prompts are live on a short viewport,
	# reserve a second row for the duel instead of stacking buttons.
	if is_instance_valid(duel_bar) and duel_bar.visible:
		bottom_limit = maxf(DOCK_LEFT, bottom_limit - maxf(86.0, duel_bar.size.y) - 6.0)
		upper_clearance = minf(upper_clearance, bottom_limit)
	var y := clampf(view.y + DOCK_BOTTOM - DOCK_HEIGHT - 240.0, upper_clearance, bottom_limit)
	ready_bar.position = Vector2(DOCK_LEFT, y)
	_resize_duel_bar()

func set_ready_visible(on: bool, from_name: String = "") -> void:
	if ready_bar != null:
		ready_bar.visible = on
	if on and ready_label != null and not from_name.is_empty():
		ready_label.text = "Ready check from %s?" % from_name
	if on:
		_resize_ready_bar()
		_resize_ready_bar.call_deferred()
	else:
		_resize_duel_bar.call_deferred()

## Accept / Decline bar above the ready bar (wave 84), so a duel
## challenge and a ready check can pend at once without overlap and
## both stay reachable while the dock is collapsed on touch. The
## world layer shows it while a challenge is pending; answering
## consumes the challenge, so the bar hides on either tap.
func _build_duel_bar() -> void:
	duel_bar = PanelContainer.new()
	duel_bar.anchor_left = 0.0
	duel_bar.anchor_right = 0.0
	duel_bar.anchor_top = 0.0
	duel_bar.anchor_bottom = 0.0
	duel_bar.visible = false
	root.add_child(duel_bar)
	# A long account name used to grow the single horizontal bar into
	# other world cards. Keep the optional challenge in a narrow dock
	# column with a wrapped heading and two full-size response targets.
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	duel_bar.add_child(box)
	duel_label = Label.new()
	duel_label.text = "Duel challenge?"
	duel_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	duel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	duel_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(duel_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	for entry in [["Accept", true], ["Decline", false]]:
		var b := Button.new()
		b.text = entry[0]
		b.tooltip_text = "Answer the duel challenge (same as /duel %s)" % ("accept" if entry[1] else "decline")
		b.custom_minimum_size = Vector2(84, 44)
		b.focus_mode = Control.FOCUS_NONE # Enter must open chat, not re-fire
		var answer: bool = entry[1]
		b.pressed.connect(func():
			if duel_running:
				duel_running_chosen.emit(answer)
			else:
				duel_chosen.emit(answer))
		row.add_child(b)
		duel_buttons.append(b)
	root.get_viewport().size_changed.connect(_resize_duel_bar)

func _resize_duel_bar() -> void:
	if not is_instance_valid(duel_bar) or not duel_bar.visible:
		return
	var view := root.get_viewport_rect().size
	var width := minf(DOCK_WIDTH, maxf(190.0, view.x - DOCK_LEFT * 2.0))
	duel_bar.size = Vector2(width, 86.0)
	# The ready-check bar reserves its adapted slot; clamp the optional
	# challenge into the visible viewport at smaller window dimensions.
	var bottom_limit := maxf(DOCK_LEFT, view.y - duel_bar.size.y - DOCK_LEFT)
	# First touch enlarges the entire HUD; holding the old bottom-relative
	# slot then hides the character vitals. Reserve the upper portrait band
	# whenever the viewport can accommodate both, even after that reflow.
	var upper_clearance := minf(132.0, bottom_limit)
	var y := clampf(view.y + DOCK_BOTTOM - DOCK_HEIGHT - 240.0 - duel_bar.size.y, upper_clearance, bottom_limit)
	if is_instance_valid(ready_bar) and ready_bar.is_visible_in_tree():
		var ready := ready_bar.get_global_rect()
		if Rect2(Vector2(DOCK_LEFT, y), duel_bar.size).intersects(ready):
			y = clampf(ready.end.y + 6.0, upper_clearance, bottom_limit)
	duel_bar.position = Vector2(DOCK_LEFT, y)

func set_duel_visible(on: bool, from_name: String = "", running: bool = false) -> void:
	duel_running = running
	if duel_bar != null:
		duel_bar.visible = on
	if duel_buttons.size() == 2:
		duel_buttons[0].text = "Tap!" if running else "Accept"
		duel_buttons[1].text = "Leave" if running else "Decline"
		duel_buttons[0].tooltip_text = "Land a gentle tap (same as /duel tap)" if running else "Answer the duel challenge (same as /duel accept)"
		duel_buttons[1].tooltip_text = "Stop the tap-spar (same as /duel leave)" if running else "Answer the duel challenge (same as /duel decline)"
	if on and duel_label != null and not from_name.is_empty():
		duel_label.text = ("Tap-spar with %s — first to 3!" % from_name) if running else ("%s challenges you to a tap-spar?" % from_name)

	if on:
		_resize_ready_bar()
		_resize_duel_bar()
		_resize_duel_bar.call_deferred()
	else:
		_resize_ready_bar.call_deferred()

func show_party_invite(from_name: String) -> void:
	invite_label.text = "%s invited you to a party." % from_name
	invite_popup.visible = true

func hide_party_invite() -> void:
	if is_instance_valid(invite_popup):
		invite_popup.visible = false

func set_mail_unread(count: int) -> void:
	mail_unread = maxi(0, count)
	if mail_badge != null:
		mail_badge.text = "✉ %d" % mail_unread
		mail_badge.visible = mail_unread > 0

func show_panel()->void:
	if not panel.visible:_toggle()

# Esc while typing leaves chat (classic MMORPG habit) instead of
# opening the pause menu. _input runs before GUI focus handling, so
# the focused entry cannot swallow it; unfocused Esc is untouched.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if quick_actions_open():
			close_quick_actions()
			get_viewport().set_input_as_handled()
		elif is_instance_valid(player_menu) and player_menu.visible:
			player_menu.hide()
			get_viewport().set_input_as_handled()
		elif is_instance_valid(title_panel) and title_panel.visible:
			title_panel.hide()
			get_viewport().gui_release_focus()
			get_viewport().set_input_as_handled()
		elif entry != null and entry.has_focus():
			entry.release_focus()
			get_viewport().set_input_as_handled()

# Enter opens chat and focuses the entry (classic MMORPG habit). Runs
# after GUI input, so Enter on a focused button or text field (name
# entry, dialog Continue) is already consumed and never reaches here.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or get_tree().paused or quick_actions_open() or (is_instance_valid(title_panel) and title_panel.visible):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
		if entry != null and not entry.has_focus():
			show_panel()
			entry.grab_focus()
			get_viewport().set_input_as_handled()

func _toggle() -> void:
	panel.visible = not panel.visible
	if panel.visible:
		unread = 0
	toggle_button.text = "Chat ▾" if panel.visible else "Chat (%d)" % nearby_players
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
		# Enter on an empty entry hands the keyboard back to the game.
		entry.release_focus()
		return
	if message.length() > 180:
		message = message.substr(0, 180)
	var channel: String = ["world", "nearby", "party", "guild"][clampi(channels.selected, 0, 3)]
	submitted.emit(channel, message)
	entry.text = ""
	# Commands can synchronously open a higher-level modal, which hides
	# this layer. Do not reclaim keyboard focus from that new owner.
	if visible and panel.visible:
		entry.grab_focus()
	else:
		entry.release_focus()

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
	if panel != null and not panel.visible:
		unread += 1
		if toggle_button != null:
			toggle_button.text = "Chat (%d)" % unread
	_render_lines()

# HUD system/combat log line, merged into this dock (wave 28): plain
# text, system channel so it shows under every filter tab.
func add_system_line(text: String) -> void:
	entries.append({"channel": "system", "line": text})
	if entries.size() > 60:
		entries.pop_front()
	if panel != null and not panel.visible:
		unread += 1
		if toggle_button != null:
			toggle_button.text = "Chat (%d)" % unread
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
