extends CanvasLayer
signal requested(packet: Dictionary)
var panel: PanelContainer
var body: VBoxContainer
var status: Label
var entry: LineEdit
var state: Dictionary = {}
var pending_meet := ""
var meet_label := ""
var viewed_home:Dictionary={}
var housing_enabled:=false
var guild_hall_enabled:=false
var guild_motd_enabled:=false # guild_motd_v1: message of the day in the guild tab
var own_handle:=""
var section:="friends"
var scroll:ScrollContainer
var section_buttons:Dictionary={}
var pending_action:Dictionary={}
var confirm_until:=0
var add_friend_button:Button
var create_guild_button:Button
var block_button:Button
var ignore_button:Button
var ignore_enabled:=false
var friend_notes_enabled:=false # friend_notes_v1: private note under each friend row
var lfg_enabled:=false # lfg_v1: Group tab over the /lfg board
var lfg_state:Dictionary={} # last lfg list packet; empty until first load
# Guild roster search/filter/sort (client-only, session-only): narrows
# and orders the already-received member rows by handle/role,
# optionally online-only. Nothing is sent, stored, or disclosed;
# presence the server withheld (show_presence opt-out / older server)
# stays withheld. This panel has no UI-prefs persistence pattern, so
# the sort choice is session-only like the filter beside it.
const ROSTER_SORTS:=["online","name","role"]
var roster_filter_row:HBoxContainer
var roster_search:LineEdit
var roster_online_only:CheckBox
var roster_sort_button:Button
var roster_query:=""
var roster_online:=false
var roster_sort:="online"
# Guild roster copy/export (client-only, guild_roster_copy_v1): a
# user-pressed button copies the currently shown (filtered + sorted)
# member rows as plain text to the local clipboard. Nothing is sent
# or stored; only rows the server already sent can be copied, and
# unknown presence is omitted rather than exported as offline.
# Friends search/filter (client-only, session-only, friends_filter_v1):
# narrows the already-received friend/request rows by handle, region or
# status, optionally online-only. Nothing is sent, stored, or disclosed;
# rows with no presence data are excluded by online-only, never shown
# as offline. Ignored/blocked lists below stay unfiltered so a search
# can never hide a safety control.
var friend_filter_row:HBoxContainer
var friend_search:LineEdit
var friend_online_only:CheckBox
var friend_query:=""
var friend_online:=false
# LFG board search (client-only, session-only, lfg_filter_v1): narrows
# the already-received seeker rows by name, calling, region or note.
# Nothing is sent, stored, or disclosed; seekers the server withheld
# (presence opt-out) are simply absent and stay absent — a search can
# never surface or label them. Your own listing always stays visible
# so a search never makes you think it lapsed.
var lfg_filter_row:HBoxContainer
var lfg_search:LineEdit
var lfg_query:=""
var mail_enabled:=false # mail_v1: Mail tab over the /mail mailbox
var mail_state:Dictionary={} # last mail_list packet; empty until first load
# Mailbox search/filter (client-only, session-only, mail_filter_v1):
# narrows the already-received letters by sender, subject (when the
# server sends one) or preview, optionally unread-only. Filtering
# sends nothing, stores nothing, and discloses nothing; letters the
# server withheld (ignored/blocked senders, presence opt-out) are
# absent from the packet and a search cannot surface them. Rows keep
# their mailbox number so /mail read N still names the same letter
# while a filter is active.
var mail_filter_row:HBoxContainer
var mail_search:LineEdit
var mail_unread_only:CheckBox
var mail_query:=""
var mail_unread:=false
# In-panel Read/Delete (mail_read_delete_v1): Read/Delete buttons emit
# the EXISTING server ops (mail_read marks read server-side and returns
# mail_letter; mail_delete returns mail_deleted) — no new protocol,
# schema, or save state. The opened letter and the pending delete
# confirmation are session-only panel state; delete is destructive and
# server-backed, so it needs an explicit in-panel confirm press first.
var mail_open_letter:Dictionary={} # last mail_letter packet, guarded
var mail_confirm_delete_id:=""
# In-panel compose/reply (mail_compose_v1): sending was slash-only
# (/mail send Name message), undiscoverable on touch. The compose row
# is persistent outside the rebuilt body (like the filter row) so
# typing survives panel refreshes, and it emits the EXISTING mail_send
# packet the slash command sends — no new protocol/schema/save state.
# The draft is kept until the server's mail_sent ack clears it, so an
# unknown-recipient or full-inbox error never eats the letter.
var mail_compose_row:HBoxContainer
var mail_to:LineEdit
var mail_text:LineEdit
var mail_send_button:Button
# Guild events board in-panel (guild_events_panel_v1): the board was
# slash-only (/events, /event post|rsvp|remind|cancel with typed
# numbers), undiscoverable on touch. The Guild tab now renders the
# EXISTING guild_events list packet (world_presence forwards it) and
# emits the same post/rsvp/remind/cancel packets the slash commands
# send — no new protocol/schema/save state. The post row is persistent
# outside the rebuilt body (like mail compose) so typing survives
# refreshes; the draft is kept until the board packet that follows a
# post shows it landed. Cancel is destructive and server-backed, so
# it needs an explicit in-panel confirm press first.
var guild_events_enabled:=false
var guild_event_remind_enabled:=false
var guild_events_state:Dictionary={} # last guild_events packet; empty until first load
var guild_event_confirm_cancel_id:=0
var event_post_row:HBoxContainer
var event_title:LineEdit
var event_when:LineEdit
var event_note:LineEdit
var event_post_button:Button
# Hostile/malformed packet hardening (client-only): the social, LFG and
# mail packets are server-shaped, but a corrupt or version-skewed payload
# must never abort the panel render halfway — the unblock/unignore safety
# controls live below the friend rows. Typed Array/Dictionary assignment
# and int()/bool() coercion throw SCRIPT ERRORs on wrong-typed values, so
# packet fields are normalized once at the apply_* boundary and scalar
# reads go through _flag/_num. Well-formed packets render identically;
# nothing is sent, stored, or disclosed differently.
static func _rows(value:Variant)->Array:
	return value if value is Array else []
static func _dict_rows(value:Variant)->Array:
	return _rows(value).filter(func(row): return row is Dictionary)
static func _dict(value:Variant)->Dictionary:
	return value if value is Dictionary else {}
static func _flag(value:Variant,fallback:bool=false)->bool:
	if value is bool:return value
	if value is int or value is float:return value!=0
	return fallback
static func _num(value:Variant,fallback:int=0)->int:
	if value is int:return value
	if value is float:return int(value) if is_finite(value) else fallback
	if value is bool:return 1 if value else 0
	if value is String and value.is_valid_int():return value.to_int()
	return fallback
func show_home(data:Dictionary)->void:
	viewed_home=data.duplicate(true)
	viewed_home["layout"]=_dict(viewed_home.get("layout"))
	show_section("homes",false)


func _ready() -> void:
	layer = 25
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -220
	panel.offset_right = 220
	panel.offset_top = -210
	panel.offset_bottom = 210
	panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
	panel.grow_vertical=Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color("ead9b2")
	style.border_color = Color("bd9c65")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	var theme:=Theme.new()
	theme.default_font=preload("res://art/fonts/Briarhand-Regular.ttf")
	theme.default_font_size=16
	theme.set_color("font_color","Label",Color("302b25"))
	for state in ["normal","hover","pressed","disabled"]:
		var skin:=StyleBoxFlat.new()
		skin.bg_color=Color("536c4c") if state=="pressed" or state=="disabled" else (Color("f3e7ca") if state=="hover" else Color("e3d3ae"))
		skin.border_color=Color("b9a47e")
		skin.set_border_width_all(1)
		skin.set_corner_radius_all(5)
		skin.set_content_margin_all(8)
		theme.set_stylebox(state,"Button",skin)
	for state in ["font_color","font_hover_color","font_focus_color"]:
		theme.set_color(state,"Button",Color("302b25"))
	theme.set_color("font_pressed_color","Button",Color("fff4dc"))
	theme.set_color("font_disabled_color","Button",Color("fff4dc"))
	panel.theme=theme
	add_child(panel)
	var layout := VBoxContainer.new()
	panel.add_child(layout)
	var heading := Label.new()
	heading.text = "THE SHARED GROVE"
	heading.add_theme_font_size_override("font_size",20)
	heading.add_theme_color_override("font_color", Color("536c4c"))
	layout.add_child(heading)
	status = Label.new()
	status.text = "Friends and guilds / verified account"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status)
	entry = LineEdit.new()
	entry.placeholder_text = "Character handle or guild name"
	entry.max_length = 24
	entry.custom_minimum_size.y=44
	var input_style:=StyleBoxFlat.new()
	input_style.bg_color=Color("f3e7ca")
	input_style.border_color=Color("b9a47e")
	input_style.set_border_width_all(1)
	input_style.set_corner_radius_all(4)
	input_style.set_content_margin_all(8)
	entry.add_theme_stylebox_override("normal",input_style)
	entry.add_theme_color_override("font_color",Color("302b25"))
	entry.add_theme_color_override("font_placeholder_color",Color("74543a"))
	entry.add_theme_color_override("caret_color",Color("302b25"))
	layout.add_child(entry)
	var tabs:=HBoxContainer.new()
	layout.add_child(tabs)
	for id in ["friends","guild","group","mail","homes"]:
		var key:String=id
		var b:=_button(tabs,"Party" if key=="group" else key.capitalize(),func():show_section(key,false))
		section_buttons[key]=b
	var tools := HBoxContainer.new()
	layout.add_child(tools)
	add_friend_button = _button(tools, "Add friend", func(): _act("friend_request", {"handle":entry.text.strip_edges()}))
	create_guild_button = _button(tools, "Create guild", func(): _act("guild_create", {"name":entry.text.strip_edges()}))
	block_button = _button(tools, "Block", func(): _act("block", {"handle":entry.text.strip_edges()}))
	ignore_button = _button(tools, "Ignore", func(): _act("mute", {"handle":entry.text.strip_edges()}))
	roster_filter_row = HBoxContainer.new()
	layout.add_child(roster_filter_row)
	roster_search = LineEdit.new()
	roster_search.placeholder_text = "Search guild members…"
	roster_search.max_length = 24
	roster_search.custom_minimum_size.y=44
	roster_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_search.add_theme_stylebox_override("normal",input_style)
	roster_search.add_theme_color_override("font_color",Color("302b25"))
	roster_search.add_theme_color_override("font_placeholder_color",Color("74543a"))
	roster_search.add_theme_color_override("caret_color",Color("302b25"))
	roster_search.text_changed.connect(func(value:String):
		roster_query=value.strip_edges().to_lower()
		apply_state(state))
	roster_filter_row.add_child(roster_search)
	roster_online_only = CheckBox.new()
	roster_online_only.text = "Online"
	roster_online_only.custom_minimum_size.y=44
	roster_online_only.tooltip_text = "Show only members the server reports online"
	roster_online_only.toggled.connect(func(on:bool):
		roster_online=on
		apply_state(state))
	roster_filter_row.add_child(roster_online_only)
	roster_sort_button = Button.new()
	roster_sort_button.custom_minimum_size.y=44
	roster_sort_button.add_theme_font_size_override("font_size",15)
	roster_sort_button.tooltip_text = "Cycle roster order: online first, name A–Z, or role then name"
	roster_sort_button.pressed.connect(func():
		roster_sort=roster_next_sort(roster_sort)
		_update_roster_sort_button()
		apply_state(state))
	_update_roster_sort_button()
	roster_filter_row.add_child(roster_sort_button)
	var roster_clear := Button.new()
	roster_clear.text = "Clear"
	roster_clear.custom_minimum_size.y=44
	roster_clear.pressed.connect(func():
		roster_query=""
		roster_online=false
		roster_sort="online"
		roster_search.text=""
		roster_online_only.set_pressed_no_signal(false)
		_update_roster_sort_button()
		apply_state(state))
	roster_filter_row.add_child(roster_clear)
	roster_filter_row.hide()
	friend_filter_row = HBoxContainer.new()
	layout.add_child(friend_filter_row)
	friend_search = LineEdit.new()
	friend_search.placeholder_text = "Search friends…"
	friend_search.max_length = 24
	friend_search.custom_minimum_size.y=44
	friend_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	friend_search.add_theme_stylebox_override("normal",input_style)
	friend_search.add_theme_color_override("font_color",Color("302b25"))
	friend_search.add_theme_color_override("font_placeholder_color",Color("74543a"))
	friend_search.add_theme_color_override("caret_color",Color("302b25"))
	friend_search.text_changed.connect(func(value:String):
		friend_query=value.strip_edges().to_lower()
		apply_state(state))
	friend_filter_row.add_child(friend_search)
	friend_online_only = CheckBox.new()
	friend_online_only.text = "Online"
	friend_online_only.custom_minimum_size.y=44
	friend_online_only.tooltip_text = "Show only friends the server reports online"
	friend_online_only.toggled.connect(func(on:bool):
		friend_online=on
		apply_state(state))
	friend_filter_row.add_child(friend_online_only)
	var friend_clear := Button.new()
	friend_clear.text = "Clear"
	friend_clear.custom_minimum_size.y=44
	friend_clear.pressed.connect(func():
		friend_query=""
		friend_online=false
		friend_search.text=""
		friend_online_only.set_pressed_no_signal(false)
		apply_state(state))
	friend_filter_row.add_child(friend_clear)
	friend_filter_row.hide()
	lfg_filter_row = HBoxContainer.new()
	layout.add_child(lfg_filter_row)
	lfg_search = LineEdit.new()
	lfg_search.placeholder_text = "Search seekers…"
	lfg_search.max_length = 40
	lfg_search.custom_minimum_size.y=44
	lfg_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lfg_search.add_theme_stylebox_override("normal",input_style)
	lfg_search.add_theme_color_override("font_color",Color("302b25"))
	lfg_search.add_theme_color_override("font_placeholder_color",Color("74543a"))
	lfg_search.add_theme_color_override("caret_color",Color("302b25"))
	lfg_search.text_changed.connect(func(value:String):
		lfg_query=value.strip_edges().to_lower()
		apply_state(state))
	lfg_filter_row.add_child(lfg_search)
	var lfg_clear := Button.new()
	lfg_clear.text = "Clear"
	lfg_clear.custom_minimum_size.y=44
	lfg_clear.pressed.connect(func():
		lfg_query=""
		lfg_search.text=""
		apply_state(state))
	lfg_filter_row.add_child(lfg_clear)
	lfg_filter_row.hide()
	mail_filter_row = HBoxContainer.new()
	layout.add_child(mail_filter_row)
	mail_search = LineEdit.new()
	mail_search.placeholder_text = "Search letters…"
	mail_search.max_length = 40
	mail_search.custom_minimum_size.y=44
	mail_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_search.add_theme_stylebox_override("normal",input_style)
	mail_search.add_theme_color_override("font_color",Color("302b25"))
	mail_search.add_theme_color_override("font_placeholder_color",Color("74543a"))
	mail_search.add_theme_color_override("caret_color",Color("302b25"))
	mail_search.text_changed.connect(func(value:String):
		mail_query=value.strip_edges().to_lower()
		apply_state(state))
	mail_filter_row.add_child(mail_search)
	mail_unread_only = CheckBox.new()
	mail_unread_only.text = "Unread"
	mail_unread_only.custom_minimum_size.y=44
	mail_unread_only.tooltip_text = "Show only letters you have not read yet"
	mail_unread_only.toggled.connect(func(on:bool):
		mail_unread=on
		apply_state(state))
	mail_filter_row.add_child(mail_unread_only)
	var mail_clear := Button.new()
	mail_clear.text = "Clear"
	mail_clear.custom_minimum_size.y=44
	mail_clear.pressed.connect(func():
		mail_query=""
		mail_unread=false
		mail_search.text=""
		mail_unread_only.set_pressed_no_signal(false)
		apply_state(state))
	mail_filter_row.add_child(mail_clear)
	mail_filter_row.hide()
	mail_compose_row = HBoxContainer.new()
	layout.add_child(mail_compose_row)
	mail_to = LineEdit.new()
	mail_to.placeholder_text = "To: name"
	mail_to.max_length = 20
	mail_to.custom_minimum_size = Vector2(110,44)
	mail_to.add_theme_stylebox_override("normal",input_style)
	mail_to.add_theme_color_override("font_color",Color("302b25"))
	mail_to.add_theme_color_override("font_placeholder_color",Color("74543a"))
	mail_to.add_theme_color_override("caret_color",Color("302b25"))
	mail_compose_row.add_child(mail_to)
	mail_text = LineEdit.new()
	mail_text.placeholder_text = "Write a letter…"
	mail_text.max_length = 280
	mail_text.custom_minimum_size.y=44
	mail_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_text.add_theme_stylebox_override("normal",input_style)
	mail_text.add_theme_color_override("font_color",Color("302b25"))
	mail_text.add_theme_color_override("font_placeholder_color",Color("74543a"))
	mail_text.add_theme_color_override("caret_color",Color("302b25"))
	mail_text.text_submitted.connect(func(_value:String): _send_letter())
	mail_compose_row.add_child(mail_text)
	mail_send_button = Button.new()
	mail_send_button.text = "Send letter"
	mail_send_button.custom_minimum_size.y=44
	mail_send_button.tooltip_text = "Send this letter (under 280 characters, no links)"
	mail_send_button.pressed.connect(func(): _send_letter())
	mail_compose_row.add_child(mail_send_button)
	mail_compose_row.hide()
	event_post_row = HBoxContainer.new()
	layout.add_child(event_post_row)
	event_title = LineEdit.new()
	event_title.placeholder_text = "Event title"
	event_title.max_length = 60
	event_title.custom_minimum_size.y=44
	event_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_title.add_theme_stylebox_override("normal",input_style)
	event_title.add_theme_color_override("font_color",Color("302b25"))
	event_title.add_theme_color_override("font_placeholder_color",Color("74543a"))
	event_title.add_theme_color_override("caret_color",Color("302b25"))
	event_post_row.add_child(event_title)
	event_when = LineEdit.new()
	event_when.placeholder_text = "When"
	event_when.max_length = 40
	event_when.custom_minimum_size = Vector2(90,44)
	event_when.add_theme_stylebox_override("normal",input_style)
	event_when.add_theme_color_override("font_color",Color("302b25"))
	event_when.add_theme_color_override("font_placeholder_color",Color("74543a"))
	event_when.add_theme_color_override("caret_color",Color("302b25"))
	event_post_row.add_child(event_when)
	event_note = LineEdit.new()
	event_note.placeholder_text = "Note (optional)"
	event_note.max_length = 120
	event_note.custom_minimum_size.y=44
	event_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_note.add_theme_stylebox_override("normal",input_style)
	event_note.add_theme_color_override("font_color",Color("302b25"))
	event_note.add_theme_color_override("font_placeholder_color",Color("74543a"))
	event_note.add_theme_color_override("caret_color",Color("302b25"))
	event_note.text_submitted.connect(func(_value:String): _post_event())
	event_post_row.add_child(event_note)
	event_post_button = Button.new()
	event_post_button.text = "Post event"
	event_post_button.custom_minimum_size.y=44
	event_post_button.tooltip_text = "Post this event to your guild board (title and when needed, no links)"
	event_post_button.pressed.connect(func(): _post_event())
	event_post_row.add_child(event_post_button)
	event_post_row.hide()
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(300, 145)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	var footer := HBoxContainer.new()
	layout.add_child(footer)
	_button(footer, "Refresh", func(): _refresh())
	_button(footer, "Close", func(): panel.hide())
	panel.hide()
	panel.visibility_changed.connect(func():
		if not panel.visible:pending_action.clear())

func _button(parent: Node, label: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size.y=44
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _act(action: String, extra: Dictionary = {}) -> void:
	if action in ["friend_request","guild_create","block","mute","guild_invite","home_view"] and str(extra.get("handle",extra.get("name",""))).strip_edges().is_empty():
		notice("Enter a character handle or guild name first.")
		return
	if action in ["block","mute","friend_remove","guild_leave","guild_kick","guild_transfer"] and (pending_action != {"action":action,"extra":extra} or Time.get_ticks_msec()>confirm_until):
		pending_action={"action":action,"extra":extra.duplicate(true)}
		confirm_until=Time.get_ticks_msec()+8000
		notice("Press the same action again to confirm: "+action.replace("_"," "))
		return
	pending_action.clear()
	var packet := {"type":"social_action","action":action}
	packet.merge(extra)
	requested.emit(packet)

func _label(value: String) -> void:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(l)

# Presence dot row: ● green online / ○ grey offline, with friendly
# last-seen where the server sent one. Members without presence data
# (older server) render plain, never as falsely offline.
func _presence_row(text: String, online: bool, known: bool = true) -> void:
	if not known:
		_label(text)
		return
	var r := _row()
	var dot := Label.new()
	dot.text = "●" if online else "○"
	dot.add_theme_font_size_override("font_size", 15)
	dot.add_theme_color_override("font_color", Color("4c7a3f") if online else Color("9a8a70"))
	r.add_child(dot)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)

static func last_seen_text(last_seen_ms: int, now_ms: int) -> String:
	var ago := maxi(0, now_ms - last_seen_ms)
	if ago < 60000:
		return "last seen just now"
	if ago < 3600000:
		return "last seen %dm ago" % _num(ago / 60000)
	if ago < 86400000:
		return "last seen %dh ago" % _num(ago / 3600000)
	if ago < 2592000000:
		return "last seen %dd ago" % _num(ago / 86400000)
	return "last seen " + Time.get_date_string_from_unix_time(_num(last_seen_ms / 1000))

func _row() -> HBoxContainer:
	var r := HBoxContainer.new()
	body.add_child(r)
	return r

func show_panel() -> void:
	show_section(section)

func show_section(value:String,refresh:bool=true)->void:
	section=value if value in ["friends","guild","group","mail","homes"] else "friends"
	pending_action.clear()
	panel.show()
	scroll.scroll_vertical=0
	apply_state(state)
	if refresh:_refresh()
	elif section=="guild" and guild_events_enabled and guild_events_state.is_empty() and (state.is_empty() or state.get("guild") is Dictionary):
		requested.emit({"type":"guild_events","action":"list"})

func _refresh()->void:
	if section=="group":
		if lfg_enabled:requested.emit({"type":"lfg","action":"list"})
	elif section=="mail":
		if mail_enabled:requested.emit({"type":"mail_list"})
	else:
		requested.emit({"type":"social_get"})
		if section=="guild" and guild_events_enabled and (state.is_empty() or state.get("guild") is Dictionary):requested.emit({"type":"guild_events","action":"list"})

# Server lfg list/ack packets land here (world_presence forwards them);
# the panel never invents seekers, it only renders what the board sent.
func apply_lfg(data:Dictionary)->void:
	lfg_state=data.duplicate(true)
	lfg_state["players"]=_dict_rows(lfg_state.get("players"))
	if section=="group":apply_state(state)

func apply_lfg_ack(data:Dictionary)->void:
	if _flag(data.get("listed",false)):
		lfg_state["self_listed"]=true
		notice("You are listed as looking for a group for %d minutes." % _num(data.get("minutes_left",30)))
		if _flag(data.get("hidden",false)):
			notice("Listed, but your presence is hidden — others will not see it until you share presence again.")
	else:
		lfg_state["self_listed"]=false
		notice("Your looking-for-group listing is cleared." if _flag(data.get("was_listed",false)) else "You were not listed as looking for a group.")
	if section=="group":apply_state(state)

static func seeker_line(entry:Dictionary)->String:
	var line:="● "+str(entry.get("name","Adventurer"))
	var calling:=str(entry.get("class_id","")).replace("_"," ").capitalize()
	var region:=str(entry.get("region","")).replace("_"," ").capitalize()
	if not calling.is_empty():line+=" — "+calling
	if entry.get("level")!=null:line+=" Lv"+str(_num(entry.get("level")))
	if not region.is_empty():line+=" · "+region
	var note:=str(entry.get("note",""))
	line+=" — "+(note if not note.is_empty() else "looking for a party")
	line+=" (%d min left)" % _num(entry.get("minutes_left",0))
	if _flag(entry.get("self",false)):line+=" (you)"
	return line

# One roster row against the filter. Online-only matches only rows the
# server explicitly marked online; rows with no presence data (opt-out
# or older server) never match it and are never shown as offline.
static func roster_matches(member:Dictionary, query:String, online_only:bool)->bool:
	if online_only and not (member.has("online") and _flag(member.get("online",false))):
		return false
	var q:=query.strip_edges().to_lower()
	if q.is_empty():
		return true
	return str(member.get("handle","")).to_lower().contains(q) or str(member.get("role","")).to_lower().contains(q)

# One friend/request row against the filter. Status words match the
# words the panel renders ("wants to be friends", "request sent") as
# well as the raw status, so searching "request" finds both directions.
static func friend_matches(row:Dictionary, query:String, online_only:bool)->bool:
	if online_only and not (row.has("online") and _flag(row.get("online",false))):
		return false
	var q:=query.strip_edges().to_lower()
	if q.is_empty():
		return true
	var status:=str(row.get("status","")).to_lower()
	var words:=status
	if status=="incoming":words+=" wants to be friends request"
	elif status=="outgoing":words+=" request sent"
	return str(row.get("handle","")).to_lower().contains(q) or str(row.get("region","")).to_lower().contains(q) or words.contains(q)

# One seeker row against the board search. Matches the words the panel
# renders (spaced calling/region) as well as the raw ids, so searching
# "root warden" or "harmony bell" finds the row. Presence is never
# consulted: listed seekers are already server-visible, and withheld
# (opted-out) players are not in the packet to match at all.
static func seeker_matches(entry:Dictionary, query:String)->bool:
	var q:=query.strip_edges().to_lower()
	if q.is_empty():
		return true
	var calling:=str(entry.get("class_id","")).to_lower()
	var region:=str(entry.get("region","")).to_lower()
	return str(entry.get("name","")).to_lower().contains(q) or calling.contains(q) or calling.replace("_"," ").contains(q) or region.contains(q) or region.replace("_"," ").contains(q) or str(entry.get("note","")).to_lower().contains(q)

# Server mail_list packets land here (world_presence forwards them);
# the panel never invents letters, it only renders what the mailbox
# sent. A delete ack drops the cached row so the tab never shows a
# letter that is already gone.
func apply_mail(data:Dictionary)->void:
	mail_state=data.duplicate(true)
	mail_state["letters"]=_dict_rows(mail_state.get("letters"))
	# Drop session state naming a letter the mailbox no longer lists
	# (deleted elsewhere, expired) so no stale body/confirm survives.
	var ids:Array=mail_state["letters"].map(func(l): return str(l.get("id","")) if l is Dictionary else "")
	if not str(mail_open_letter.get("id","")).is_empty() and not str(mail_open_letter.get("id","")) in ids:
		mail_open_letter.clear()
	if not mail_confirm_delete_id.is_empty() and not mail_confirm_delete_id in ids:
		mail_confirm_delete_id=""
	if section=="mail":apply_state(state)

func apply_mail_deleted(id:String)->void:
	var letters:Array=_rows(mail_state.get("letters"))
	mail_state["letters"]=letters.filter(func(l): return not (l is Dictionary and str(l.get("id",""))==id))
	if str(mail_open_letter.get("id",""))==id:mail_open_letter.clear()
	if mail_confirm_delete_id==id:mail_confirm_delete_id=""
	if section=="mail":apply_state(state)

# Full letter body from the existing mail_read op (world_presence
# forwards mail_letter here as well as to chat). Fields are guarded:
# a malformed packet renders as an empty/unknown letter, never aborts.
# The cached row is marked read locally to match the server mark-read.
func apply_mail_letter(data:Dictionary)->void:
	mail_open_letter={"id":str(data.get("id","")),"from":str(data.get("from","Adventurer")),"text":str(data.get("text",""))}
	var letters:Array=_rows(mail_state.get("letters"))
	for letter in letters:
		if letter is Dictionary and str(letter.get("id",""))==mail_open_letter["id"] and not mail_open_letter["id"].is_empty():
			letter["read"]=true
	if section=="mail":apply_state(state)

# Packet builders for the existing ops; a row without a usable id
# (malformed/version-skewed) yields {} and gets no buttons at all.
static func mail_op_packet(op:String, letter:Dictionary)->Dictionary:
	var id:=str(letter.get("id",""))
	if id.is_empty() or not op in ["mail_read","mail_delete"]:return {}
	return {"type":op,"id":id}

# Compose packet: the same mail_send the /mail send slash command
# emits. Handles are single tokens server-side, so a blank or spaced
# recipient (or a blank letter) yields {} and nothing is sent; the
# server still owns the friendly unknown-name/full-inbox errors.
static func mail_send_packet(handle:String, text:String)->Dictionary:
	var to:=handle.strip_edges()
	var letter_text:=text.strip_edges()
	if to.is_empty() or letter_text.is_empty() or to.contains(" "):return {}
	return {"type":"mail_send","handle":to,"text":letter_text}

func _send_letter()->void:
	var packet:=mail_send_packet(mail_to.text, mail_text.text)
	if packet.is_empty():
		notice("Write who it is to and a short message first (under 280 characters).")
		return
	requested.emit(packet)
	notice("Sending letter to %s…" % str(packet.get("handle","")))

# Server mail_sent ack (world_presence forwards it): only now is the
# draft cleared, so a refused letter stays typed for a fix-and-resend.
func apply_mail_sent(handle:String="")->void:
	if mail_text!=null:mail_text.text=""
	if not handle.is_empty():notice("Letter sent to "+handle)

# Reply arms the compose row with the sender; nothing is sent until
# the player writes and presses Send letter.
func _reply_to(handle:String)->void:
	if mail_to!=null:mail_to.text=handle.strip_edges()
	if mail_text!=null:mail_text.grab_focus()
	notice("Replying to "+handle.strip_edges()+" — write below, then Send letter.")

# Server guild_events board packets land here (world_presence forwards
# them); the panel never invents events, it only renders the board the
# server sent. Every post/rsvp/remind/cancel answer is a fresh board,
# so the tab always shows server truth after a tap.
func apply_guild_events(data:Dictionary)->void:
	guild_events_state=data.duplicate(true)
	guild_events_state["events"]=_dict_rows(guild_events_state.get("events"))
	var ids:Array=guild_events_state["events"].map(func(ev): return _num(ev.get("id")) if ev is Dictionary else 0)
	if guild_event_confirm_cancel_id!=0 and not guild_event_confirm_cancel_id in ids:
		guild_event_confirm_cancel_id=0
	# A posted draft that now appears on the board has landed; clear it
	# so the row is ready for the next event. A refused post (error
	# packet, no board) keeps the typing for a fix-and-resend.
	if event_title!=null and not event_title.text.strip_edges().is_empty():
		for ev in guild_events_state["events"]:
			if ev is Dictionary and str(ev.get("title",""))==event_title.text.strip_edges() and _flag(ev.get("mine",false)):
				event_title.text=""
				event_when.text=""
				event_note.text=""
				break
	if section=="guild":apply_state(state)

# Packet builders for the existing board ops; a row without a usable
# id (malformed/version-skewed) yields {} and gets no buttons at all.
static func guild_event_packet(action:String, event:Dictionary)->Dictionary:
	var id:=_num(event.get("id"))
	if id<=0 or not action in ["rsvp","remind","cancel"]:return {}
	return {"type":"guild_events","action":action,"id":id}

# Post packet: the same guild_events post the /event post slash
# command emits. Title and when are required (server caps 60/40/120,
# no links); blank yields {} and nothing is sent.
static func guild_event_post_packet(title:String, when:String, note:String)->Dictionary:
	var clean_title:=title.strip_edges()
	var clean_when:=when.strip_edges()
	if clean_title.is_empty() or clean_when.is_empty():return {}
	return {"type":"guild_events","action":"post","title":clean_title,"when":clean_when,"note":note.strip_edges()}

func _post_event()->void:
	var packet:=guild_event_post_packet(event_title.text, event_when.text, event_note.text)
	if packet.is_empty():
		notice("Give the event a title and a when first — e.g. Lantern run, Saturday dusk.")
		return
	requested.emit(packet)
	notice("Posting event…")

static func guild_event_line(event:Dictionary, number:int)->String:
	var line:="%d. %s — %s (by %s)" % [number, str(event.get("title","")), str(event.get("when","")), str(event.get("by",""))]
	if not str(event.get("note","")).is_empty():line+=" · "+str(event.get("note",""))
	var going:Array=_rows(event.get("rsvps")).map(func(n): return str(n))
	line+=" · going: "+(", ".join(going) if not going.is_empty() else "nobody yet")
	if _flag(event.get("rsvped",false)):line+=" (you are signed up)"
	return line

static func letter_line(letter:Dictionary, number:int)->String:
	var line:="%d. %s%s" % [number, "• " if not _flag(letter.get("read",false)) else "", str(letter.get("from","Adventurer"))]
	var subject:=str(letter.get("subject",""))
	if not subject.is_empty():line+=" — "+subject
	var preview:=str(letter.get("preview",""))
	if not preview.is_empty():line+=": "+preview
	if not _flag(letter.get("read",false)):line+=" (unread)"
	return line

# One letter against the mailbox filter. Unread-only matches only rows
# the server did not mark read. Presence is never consulted: a letter
# says nothing about whether its sender is online, and withheld
# letters are not in the packet to match at all.
static func letter_matches(letter:Dictionary, query:String, unread_only:bool)->bool:
	if unread_only and _flag(letter.get("read",false)):
		return false
	var q:=query.strip_edges().to_lower()
	if q.is_empty():
		return true
	return str(letter.get("from","")).to_lower().contains(q) or str(letter.get("subject","")).to_lower().contains(q) or str(letter.get("preview","")).to_lower().contains(q)

static func roster_next_sort(mode:String)->String:
	var index:=ROSTER_SORTS.find(mode)
	return ROSTER_SORTS[(index+1)%ROSTER_SORTS.size()] if index>=0 else "online"

static func roster_sort_label(mode:String)->String:
	match mode:
		"name": return "Sort: Name"
		"role": return "Sort: Role"
		_: return "Sort: Online"

func _update_roster_sort_button()->void:
	if roster_sort_button!=null:
		roster_sort_button.text=roster_sort_label(roster_sort)

static func _roster_role_rank(role:String)->int:
	match role.to_lower():
		"owner": return 0
		"officer": return 1
		"member": return 2
		_: return 3

# Order already-received roster rows without mutating the caller's
# array. Ties keep server order (stable via the decorated index), so
# "online" only lifts explicitly-online rows above unknown-presence
# rows, then known-offline rows; unknown is never rendered offline.
static func roster_sorted(members:Array, mode:String)->Array:
	var decorated:Array=[]
	for index in members.size():
		decorated.append({"member":members[index],"index":index})
	decorated.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		var left:Dictionary=a.member if a.member is Dictionary else {}
		var right:Dictionary=b.member if b.member is Dictionary else {}
		if mode=="name":
			var left_name:=str(left.get("handle","")).to_lower()
			var right_name:=str(right.get("handle","")).to_lower()
			if left_name!=right_name:return left_name<right_name
		elif mode=="role":
			var left_rank:=_roster_role_rank(str(left.get("role","")))
			var right_rank:=_roster_role_rank(str(right.get("role","")))
			if left_rank!=right_rank:return left_rank<right_rank
			if left_rank==3:
				var left_role:=str(left.get("role","")).to_lower()
				var right_role:=str(right.get("role","")).to_lower()
				if left_role!=right_role:return left_role<right_role
			var left_name:=str(left.get("handle","")).to_lower()
			var right_name:=str(right.get("handle","")).to_lower()
			if left_name!=right_name:return left_name<right_name
		else:
			var left_presence:=0 if left.has("online") and _flag(left.get("online",false)) else (2 if left.has("online") else 1)
			var right_presence:=0 if right.has("online") and _flag(right.get("online",false)) else (2 if right.has("online") else 1)
			if left_presence!=right_presence:return left_presence<right_presence
		return _num(a.index)<_num(b.index))
	return decorated.map(func(entry:Dictionary):return entry.member)

# Plain-text roster for the clipboard. Fields are flattened to one
# line each so a malformed packet cannot inject extra roster rows;
# presence is exported only when the server explicitly sent it, and
# last-seen timestamps are never exported.
static func _export_clean(value:Variant)->String:
	return str(value).replace("\r"," ").replace("\n"," ").replace("\t"," ").strip_edges()

static func roster_export_text(guild_name:String, members:Variant, total:int)->String:
	var name:=_export_clean(guild_name)
	if name.is_empty():name="Guild"
	var shown:Array=_dict_rows(members)
	var count:=" (%d of %d members)" % [shown.size(), total] if shown.size()!=total else " (%d members)" % shown.size()
	var lines:Array=[name+" roster"+count]
	if shown.is_empty():
		lines.append("(no members match)" if total>0 else "(no members)")
	for member in shown:
		var handle:=_export_clean(member.get("handle",""))
		if handle.is_empty():handle="Adventurer"
		var line:="- "+handle
		var member_role:=_export_clean(member.get("role",""))
		if not member_role.is_empty():line+=" / "+member_role
		if member.has("online"):line+=" / "+("online" if _flag(member.get("online",false)) else "offline")
		lines.append(line)
	return "\n".join(lines)

# Copy the shown roster; returns the text either way so callers (and
# smokes) can verify it even where the platform has no clipboard.
func copy_roster(guild_name:String, members:Variant, total:int)->String:
	var text:=roster_export_text(guild_name,members,total)
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(text)
		notice("Roster copied — %d member(s) on your clipboard." % _dict_rows(members).size())
	else:
		notice("Clipboard is not available here, so the roster could not be copied.")
	return text

func notice(value: String) -> void:
	status.text = value

func meet_invite(data: Dictionary) -> void:
	pending_meet = str(data.get("invite_id",""))
	meet_label = str(data.get("handle","Friend"))
	panel.show()
	apply_state(state)

func apply_state(data: Dictionary) -> void:
	state = data.duplicate(true)
	state["friends"]=_dict_rows(state.get("friends"))
	state["mutes"]=_rows(state.get("mutes"))
	state["blocks"]=_rows(state.get("blocks"))
	state["invites"]=_dict_rows(state.get("invites"))
	if state.get("guild") is Dictionary:
		var guild_state:Dictionary=state.guild
		guild_state["members"]=_dict_rows(guild_state.get("members"))
		guild_state["activity"]=_dict_rows(guild_state.get("activity"))
		guild_state["restoration"]=_dict_rows(guild_state.get("restoration"))
		guild_state["festival"]=_dict(guild_state.get("festival"))
	if state.get("housing") is Dictionary:
		var housing_state:Dictionary=state.housing
		housing_state["layout"]=_dict(housing_state.get("layout"))
		housing_state["items"]=_dict_rows(housing_state.get("items"))
	var previous_scroll:=scroll.scroll_vertical
	if section=="group":
		entry.max_length=80
		entry.placeholder_text="What do you want to run? (optional note)"
	else:
		if entry.text.length()>24:entry.text=""
		entry.max_length=24
		entry.placeholder_text="Character handle or guild name"
	add_friend_button.visible=section=="friends"
	block_button.visible=section=="friends"
	ignore_button.visible=section=="friends" and ignore_enabled
	create_guild_button.visible=section=="guild" and not state.get("guild") is Dictionary
	if roster_filter_row!=null:
		roster_filter_row.visible=section=="guild" and state.get("guild") is Dictionary
	if friend_filter_row!=null:
		friend_filter_row.visible=section=="friends" and not _rows(state.get("friends")).is_empty()
	if lfg_filter_row!=null:
		lfg_filter_row.visible=section=="group" and lfg_enabled and not _rows(lfg_state.get("players")).is_empty()
	if mail_filter_row!=null:
		mail_filter_row.visible=section=="mail" and mail_enabled and not _rows(mail_state.get("letters")).is_empty()
	if mail_compose_row!=null:
		mail_compose_row.visible=section=="mail" and mail_enabled
	if event_post_row!=null:
		event_post_row.visible=section=="guild" and guild_events_enabled and state.get("guild") is Dictionary
	for key in section_buttons:
		section_buttons[key].disabled=key==section
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	if not pending_meet.is_empty():
		_label(meet_label+" requests a rendezvous.")
		_button(body, "Accept rendezvous", func(): _act("meet_accept",{"invite_id":pending_meet}); pending_meet=""; apply_state(state))
		_button(body, "Dismiss", func(): _act("meet_decline",{"invite_id":pending_meet}); pending_meet=""; apply_state(state))
	if section=="friends":
		var friend_rows: Array = _rows(state.get("friends"))
		var online_count := friend_rows.filter(func(f): return f is Dictionary and str(f.get("status",""))=="friend" and _flag(f.get("online",false))).size()
		_label("FRIENDS (%d online)" % online_count)
		var visible_to_friends := _flag(state.get("show_presence",true))
		_button(body, "Presence: "+("Visible" if visible_to_friends else "Hidden"), func(): _act("privacy",{"enabled":not visible_to_friends}))
		if friend_rows.is_empty():
			_label("No friends yet — enter a character handle above and choose Add friend.")
		var shown_friends: Array = friend_rows.filter(func(f): return f is Dictionary and friend_matches(f, friend_query, friend_online))
		if not friend_query.is_empty() or friend_online:
			_label("Showing %d of %d people" % [shown_friends.size(), friend_rows.size()])
			if shown_friends.is_empty():
				_label("No friends match — clear the search to see everyone.")
		for f in shown_friends:
			var handle := str(f.get("handle",""))
			var kind := str(f.get("status",""))
			if kind == "friend" and f.has("online"):
				var is_online := _flag(f.get("online",false))
				var seen := ""
				if not is_online and f.get("last_seen") != null:
					seen = " / " + last_seen_text(_num(f.get("last_seen")), _num(Time.get_unix_time_from_system() * 1000.0))
				_presence_row(handle+" / "+(str(f.get("region")) if is_online else "offline"+seen), is_online)
			elif kind == "incoming":
				_label(handle+" / wants to be friends")
			elif kind == "outgoing":
				_label(handle+" / request sent")
			else:
				_label(handle+" / "+(str(f.get("region")) if f.get("online",false) else kind))
			if kind == "friend" and friend_notes_enabled and not str(f.get("note","")).is_empty():
				_label("    Note (only you see it): " + str(f.get("note","")))
			var r := _row()
			if kind == "incoming":
				_button(r,"Accept",func(): _act("friend_accept",{"handle":handle}))
			if kind == "friend" and f.get("online",false):
				_button(r,"Whisper",func(): requested.emit({"type":"_whisper_arm","handle":handle}))
				_button(r,"Meet",func(): _act("friend_meet",{"handle":handle}))
			_button(r,"Remove",func(): _act("friend_remove",{"handle":handle}))
		if friend_notes_enabled and not friend_rows.is_empty():
			_label("Private friend notes: /note Name your note — only you see it, they are never told. /note Name clear removes it.")
		if ignore_enabled:
			_label("IGNORED")
			var ignored: Array = _rows(state.get("mutes"))
			if ignored.is_empty():
				_label("Nobody ignored. Ignoring hides their chat, whispers, letters and presence from you; they are not told.")
			for handle_value in ignored:
				var handle := str(handle_value)
				_button(body,"Unignore "+handle,func(): _act("unmute",{"handle":handle}))
		_label("BLOCKED")
		var blocked_rows: Array = _rows(state.get("blocks"))
		if blocked_rows.is_empty():
			_label("Nobody blocked.")
		for handle_value in blocked_rows:
			var handle := str(handle_value)
			_button(body,"Unblock "+handle,func(): _act("unblock",{"handle":handle}))
	if section=="group":
		_label("LOOKING FOR GROUP")
		if not lfg_enabled:
			_label("Looking for group needs a newer shared-world server — try again after it updates.")
		else:
			var self_listed:=_flag(lfg_state.get("self_listed",false))
			_label("You are listed — joining a party or clearing below ends it." if self_listed else "List yourself for 30 minutes; joining a party clears it.")
			var actions:=_row()
			_button(actions,"Update listing" if self_listed else "List me",func(): requested.emit({"type":"lfg","action":"set","note":entry.text.strip_edges()}))
			if self_listed:
				_button(actions,"Clear listing",func(): requested.emit({"type":"lfg","action":"clear"}))
			_button(body,"Refresh board",func(): _refresh())
			if lfg_state.is_empty():
				_label("Loading the group board…")
			else:
				var seekers:Array=_rows(lfg_state.get("players"))
				if seekers.is_empty():
					_label("Nobody is looking for a group right now — list yourself above.")
				else:
					_label("Seekers (%d):" % _num(lfg_state.get("total",seekers.size())))
					var shown_seekers:Array=seekers.filter(func(s): return s is Dictionary and (_flag(s.get("self",false)) or seeker_matches(s,lfg_query)))
					if not lfg_query.is_empty():
						_label("Showing %d of %d seekers" % [shown_seekers.size(), seekers.size()])
						if shown_seekers.is_empty():
							_label("No seekers match — clear the search to see everyone.")
					for seeker in shown_seekers:
						if not seeker is Dictionary:continue
						_label(seeker_line(seeker))
						if not _flag(seeker.get("self",false)):
							var seeker_id:=str(seeker.get("id",""))
							var seeker_name:=str(seeker.get("name",""))
							var r:=_row()
							_button(r,"Invite",func(): requested.emit({"type":"party_invite","target_id":seeker_id}))
							_button(r,"Whisper",func(): requested.emit({"type":"_whisper_arm","handle":seeker_name}))
					if _flag(lfg_state.get("truncated",false)):
						_label("…and more — filter with /lfg list name-region-or-note in chat.")
					_label("Invite works when you are nearby; whisper works anywhere.")
	if section=="mail":
		_label("MAILBOX")
		if not mail_enabled:
			_label("Mail needs a verified account and enabled social storage.")
		elif mail_state.is_empty():
			_label("Loading your mailbox…")
		else:
			var letters:Array=_rows(mail_state.get("letters"))
			if letters.is_empty():
				_label("Your mailbox is empty. Write one above — To: name, your message, Send letter.")
			else:
				var unread_count:=letters.filter(func(l): return l is Dictionary and not _flag(l.get("read",false))).size()
				_label("Letters (%d, %d unread):" % [letters.size(), unread_count])
				if not mail_open_letter.is_empty():
					_label("From %s:" % str(mail_open_letter.get("from","Adventurer")))
					_label(str(mail_open_letter.get("text","")) if not str(mail_open_letter.get("text","")).is_empty() else "(empty letter)")
					var open_row:=_row()
					_button(open_row,"Reply",func(): _reply_to(str(mail_open_letter.get("from",""))))
					_button(open_row,"Close letter",func(): mail_open_letter.clear(); apply_state(state))
				var shown_count:=0
				for i in letters.size():
					if letters[i] is Dictionary and letter_matches(letters[i], mail_query, mail_unread):
						shown_count+=1
				if not mail_query.is_empty() or mail_unread:
					_label("Showing %d of %d letters" % [shown_count, letters.size()])
					if shown_count==0:
						_label("No letters match — clear the search to see your whole mailbox.")
				for i in letters.size():
					if letters[i] is Dictionary and letter_matches(letters[i], mail_query, mail_unread):
						_label(letter_line(letters[i], i+1))
						var letter:Dictionary=letters[i]
						var read_packet:=mail_op_packet("mail_read",letter)
						if read_packet.is_empty():continue
						var letter_id:=str(letter.get("id",""))
						if mail_confirm_delete_id==letter_id:
							_label("Delete this letter from %s? This cannot be undone." % str(letter.get("from","Adventurer")))
							var confirm_row:=_row()
							_button(confirm_row,"Confirm delete",func():
								mail_confirm_delete_id=""
								requested.emit(mail_op_packet("mail_delete",letter)))
							_button(confirm_row,"Keep letter",func(): mail_confirm_delete_id=""; apply_state(state))
						else:
							var actions:=_row()
							_button(actions,"Read",func(): requested.emit(mail_op_packet("mail_read",letter)))
							_button(actions,"Reply",func(): _reply_to(str(letter.get("from",""))))
							_button(actions,"Delete",func(): mail_confirm_delete_id=letter_id; apply_state(state))
	if section=="homes":
		var housing:Dictionary=_dict(state.get("housing"))
		if housing.get("available",false):
			_label("BELLKEEPER HOMES")
			if not housing.get("owned",false):
				_label("Earn a shared cottage by completing three Grove Vigil victories.")
				if housing.get("eligible",false):
					_button(body,"Claim cottage",func():_act("home_claim"))
			else:
				var rev:int=_num(housing.get("revision",0))
				var privacy:String=str(housing.get("privacy","private"))
				_label("Visitor access: "+privacy.capitalize())
				if housing_enabled:
					_button(body,"Enter your cottage at its doorway",func():requested.emit({"type":"home_enter","handle":own_handle}))
				var permissions:=_row()
				for key in ["private","friends","guild"]:
					_button(permissions,key.capitalize(),func():_act("home_privacy",{"revision":rev,"privacy":key}))
				var layout:Dictionary=_dict(housing.get("layout"))
				for item in housing.get("items",[]):
					var id:String=str(item.get("id",""))
					_label(id.capitalize()+" / "+("%d / %d"%[_num(item.get("progress")),_num(item.get("goal"))]))
					if item.get("earned",false):
						var actions:=_row()
						_button(actions,"Place A",func():_act("home_decor",{"revision":rev,"item":id,"slot":0}))
						_button(actions,"Place B",func():_act("home_decor",{"revision":rev,"item":id,"slot":1}))
						if layout.has(id):
							_button(actions,"Store",func():_act("home_decor",{"revision":rev,"item":id,"slot":-1}))
			_button(body,"View entered handle's cottage",func():_act("home_view",{"handle":entry.text.strip_edges()}))
			if housing_enabled:
				_label("Physical visits: approach Bellkeeper Cottage in Chimecross.")
				_button(body,"Visit entered handle's cottage",func():requested.emit({"type":"home_enter","handle":entry.text.strip_edges()}))
			if not viewed_home.is_empty():
				_label(str(viewed_home.get("handle","Friend"))+"'s cottage / read-only showcase")
				for id in _dict(viewed_home.get("layout")):
					_label(str(id).capitalize()+" / position "+("A" if _num(_dict(viewed_home.get("layout")).get(id))==0 else "B"))
				_button(body,"Close showcase",func():viewed_home={};apply_state(state))
		if not housing.get("available",false):_label("Shared housing is not available on this account or server.")
	if section=="guild":
		_label("GUILD")
		var guild: Variant = state.get("guild")
		if guild is Dictionary:
			var role := str(guild.get("role","member"))
			if guild_hall_enabled:
				_label("Guild Hall: visit the Windwrights Guild doorway in Cloudgrove.")
				_button(body,"Enter your guild hall",func():requested.emit({"type":"guild_hall_enter"}))
			_label("%s / %s / Renown %d" % [str(guild.get("name","")),role,_num(guild.get("renown",0))])
			if guild_motd_enabled:
				var motd_text := str(guild.get("motd",""))
				if motd_text.is_empty():
					_label("Message of the day: none set yet.")
				else:
					var motd_by := str(guild.get("motd_by",""))
					_label("Message of the day: " + motd_text + ((" — " + motd_by) if not motd_by.is_empty() else ""))
				if role != "member":
					var motd_entry := LineEdit.new()
					motd_entry.placeholder_text = "New message of the day (160 characters)"
					motd_entry.max_length = 160
					motd_entry.text = motd_text
					body.add_child(motd_entry)
					var motd_row := _row()
					_button(motd_row,"Set message of the day",func(): _act("guild_motd",{"text":motd_entry.text.strip_edges()}))
					if not motd_text.is_empty():
						_button(motd_row,"Clear",func(): _act("guild_motd",{"text":""}))
			_label("Guild milestone %d / %d of next %d renown" % [_num(guild.get("milestone",0)),_num(guild.get("renown",0)) % 100,_num(guild.get("goal",100))])
			for goal in guild.get("restoration",[]):
				_label(str(goal.get("name",""))+" / "+("Restored" if goal.get("complete",false) else "%d renown"%_num(goal.get("goal"))))
			var festival: Dictionary = _dict(guild.get("festival"))
			if not festival.is_empty():
				_label("WEEKLY GUILD FESTIVAL / "+str(festival.get("name","")))
				_label(str(festival.get("theme","")))
				var progress:=_num(festival.get("progress",0))
				var target:=maxi(1,_num(festival.get("goal",1)))
				var meter:=ProgressBar.new()
				meter.max_value=target
				meter.value=mini(progress,target)
				meter.show_percentage=false
				body.add_child(meter)
				_label("%d / %d guild contributions%s" % [progress,target," / Complete!" if festival.get("complete",false) else ""])
				var days:=maxi(0,ceili((float(_num(festival.get("end_ms",0)))/1000.0-Time.get_unix_time_from_system())/86400.0))
				_label("Resets Monday UTC / %d day(s) remaining" % days)
			if role != "member":
				_button(body,"Invite entered handle",func(): _act("guild_invite",{"handle":entry.text.strip_edges()}))
			var members: Array = _rows(guild.get("members"))
			if members.any(func(m): return m is Dictionary and m.has("online")):
				_label("● %d of %d online" % [members.filter(func(m): return m is Dictionary and _flag(m.get("online",false))).size(), members.size()])
			var shown: Array = roster_sorted(members.filter(func(m): return m is Dictionary and roster_matches(m, roster_query, roster_online)), roster_sort)
			if not roster_query.is_empty() or roster_online:
				_label("Showing %d of %d members" % [shown.size(), members.size()])
				if shown.is_empty():
					_label("No guild members match — clear the search to see everyone.")
			if not shown.is_empty():
				var guild_name:=str(guild.get("name",""))
				var shown_copy:Array=shown.duplicate()
				var member_total:=members.size()
				_button(body,"Copy shown roster (%d)" % shown.size() if shown.size()!=members.size() else "Copy roster",func(): copy_roster(guild_name,shown_copy,member_total))
			for member in shown:
				var handle := str(member.get("handle",""))
				var member_role := str(member.get("role",""))
				if member is Dictionary and member.has("online"):
					var is_online := _flag(member.get("online",false))
					var seen := ""
					if not is_online and member.get("last_seen") != null:
						seen = " / " + last_seen_text(_num(member.get("last_seen")), _num(Time.get_unix_time_from_system() * 1000.0))
					_presence_row(handle+" / "+member_role+(" / online" if is_online else seen), is_online)
				else:
					_label(handle+" / "+member_role)
				if role == "owner" and member_role != "owner":
					var r := _row()
					_button(r,"Transfer",func(): _act("guild_transfer",{"handle":handle}))
					_button(r,"Role",func(): _act("guild_demote" if member_role=="officer" else "guild_promote",{"handle":handle}))
					_button(r,"Kick",func(): _act("guild_kick",{"handle":handle}))
				elif role == "officer" and member_role == "member":
					_button(body,"Kick "+handle,func(): _act("guild_kick",{"handle":handle}))
			if guild_events_enabled:
				_label("GUILD EVENTS")
				_button(body,"Refresh events",func(): requested.emit({"type":"guild_events","action":"list"}))
				if guild_events_state.is_empty():
					_label("Loading the event board…")
				else:
					var board:Array=_rows(guild_events_state.get("events"))
					if board.is_empty():
						_label("No guild events posted — add one above: title, when, Post event.")
					for i in board.size():
						if not board[i] is Dictionary:continue
						var ev:Dictionary=board[i]
						_label(guild_event_line(ev,i+1))
						if guild_event_packet("rsvp",ev).is_empty():continue
						var ev_id:=_num(ev.get("id"))
						if guild_event_confirm_cancel_id==ev_id:
							_label("Cancel this event for the whole guild? This cannot be undone.")
							var confirm_row:=_row()
							_button(confirm_row,"Confirm cancel",func():
								guild_event_confirm_cancel_id=0
								requested.emit(guild_event_packet("cancel",ev)))
							_button(confirm_row,"Keep event",func(): guild_event_confirm_cancel_id=0; apply_state(state))
						else:
							var actions:=_row()
							_button(actions,"Leave event" if _flag(ev.get("rsvped",false)) else "Sign up",func(): requested.emit(guild_event_packet("rsvp",ev)))
							if _flag(ev.get("can_remind",false)) and guild_event_remind_enabled:
								_button(actions,"Remind",func(): requested.emit(guild_event_packet("remind",ev)))
							if _flag(ev.get("can_cancel",false)):
								_button(actions,"Cancel event",func(): guild_event_confirm_cancel_id=ev_id; apply_state(state))
			_button(body,"Leave guild",func(): _act("guild_leave"))
			_label("RECENT GUILD ACTIVITY")
			for event in guild.get("activity",[]):
				_label("%s: %s" % [str(event.get("actor_handle","")),str(event.get("detail",""))])
		else:
			_label("Create a guild or accept an invitation.")
		for invite in state.get("invites",[]):
			var id := str(invite.get("guild_id",""))
			_label(str(invite.get("name","Guild"))+" invites you.")
			var r := _row()
			_button(r,"Accept",func(): _act("guild_accept",{"guild_id":id}))
			_button(r,"Decline",func(): _act("guild_decline",{"guild_id":id}))
	_restore_scroll.call_deferred(previous_scroll,section)

func _restore_scroll(value:int,previous:String)->void:
	if section==previous and is_instance_valid(scroll):scroll.scroll_vertical=value
