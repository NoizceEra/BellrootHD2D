extends PanelContainer
## The bag, townsfolk, shop, crafting and journal windows. The world keeps running behind them.

const Data := preload("res://scripts/data.gd")
const Renaissance := preload("res://scripts/renaissance_journeys.gd")
const Narrative := preload("res://scripts/narrative_copy.gd")
const LivingWorld := preload("res://scripts/living_world.gd")
const Lebellia := preload("res://scripts/lebellia.gd")
const LootGuide := preload("res://scripts/loot_guide.gd")
const Items := preload("res://scripts/items.gd")
const LodgeLife := preload("res://scripts/lodge_life.gd")
const Interiors := preload("res://scripts/interiors.gd")
const BankPanel := preload("res://scripts/bank_panel.gd")
const ChorlingProfiles := preload("res://scripts/chorling_profiles.gd")
const ChorlingArt:=preload("res://scripts/enemy.gd")
const Look := preload("res://scripts/look.gd")
const FieldWardrobe := preload("res://scripts/field_wardrobe.gd")
const Hero := preload("res://scripts/hero.gd")
const Graphs := preload("res://scripts/graphs.gd")
const Paths := preload("res://scripts/paths.gd")
const Lore := preload("res://scripts/lore.gd")
const Heritage := preload("res://scripts/heritage.gd")
const Community := preload("res://scripts/community.gd")
const SkySecrets := preload("res://scripts/sky_secrets.gd")
const WorldMoments := preload("res://scripts/world_moments.gd")
const StoryConvergence := preload("res://scripts/story_convergence.gd")
const M24 := preload("res://scripts/m24_finale.gd")
const VillagerMorning := preload("res://scripts/villager_morning.gd")
const Professions := preload("res://scripts/professions.gd")
const FieldJournalUI := preload("res://scripts/fieldjournal_ui.gd")
const JournalWaymarks := preload("res://scripts/journal_waymarks.gd")
const PixelUI := preload("res://scripts/pixel_ui.gd")

var hud: CanvasLayer
var game: Node
var mode := ""
var npc := ""
var tab := 0
var category := ""
var page := 0
var selected := ""
var loot_by_item := false
var filter := "All"
var sort := "Type"
var bag_query := ""
var bag_section := "satchel"
var bag_page := 0
var bag_search_focus := false
var nick_draft := ""
var nick_for := ""
var nick_focus := false
var nick_hint := ""
var settings_section := "Display"
var journal_filter := "all"
var journal_region := ""
var nav_strip:=VBoxContainer.new()
var scroll_box := ScrollContainer.new()
var body := VBoxContainer.new()
var info: Label
var preview: TextureRect
var stamp := ""
var field_slot := "top"
var wardrobe_direction:=1
var field_layout := -1
var companion_status:Label
var companion_command:Button
var companion_bond:ProgressBar
var ui_poll:=0.0
var preview_key:=""
var earned_only:=true

func _ready() -> void:
	var shell:=VBoxContainer.new()
	shell.set_meta("character_shell",true)
	shell.add_theme_constant_override("separation",6)
	add_child(shell)
	shell.add_child(nav_strip)
	nav_strip.hide()
	shell.add_child(scroll_box)
	scroll_box.add_child(body)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	get_viewport().size_changed.connect(func():
		if visible:
			if mode=="campaign_epilogue" or (mode == "wardrobe" and field_layout != _field_layout_mode()):
				redraw.call_deferred()
			else:
				_refresh_classic_nav.call_deferred()
				_recentre.call_deferred())
	body.add_theme_constant_override("separation", 10)
	visibility_changed.connect(func():
		if not visible and is_instance_valid(game) and is_instance_valid(game.sfx):
			game.sfx.set_finale_music(false))
	visible = false

func _refresh_classic_nav()->void:
	if not visible:return
	for child in nav_strip.get_children():
		nav_strip.remove_child(child)
		child.queue_free()
	nav_strip.visible=npc=="" and mode!="campaign_epilogue"
	if nav_strip.visible:hud.nav_bar(nav_strip,mode)

func open(new_mode: String, who := "", start := 0) -> void:
	if mode=="campaign_epilogue" and new_mode!="campaign_epilogue":game.sfx.set_finale_music(false)
	mode = new_mode
	npc = who
	tab = start
	page = 0
	category = ""
	selected = ""
	if new_mode=="wardrobe":wardrobe_direction=1
	if new_mode=="bag":
		bag_section="satchel"
		bag_page=0
	if new_mode in ["companions","tamer"] and game.flags.chorlings.is_empty():
		tab=1
	visible = true
	hud.close_overlays()
	game.sfx.play("ui_page")
	redraw()
	if mode=="campaign_epilogue":
		scroll_box.scroll_vertical=0
		game.sfx.set_finale_music(game.underroot_charter_preview() and not preload("res://scripts/underroot/campaign_epilogue.gd").pages(game.flags).is_empty())

func close() -> void:
	var was := mode
	visible = false
	mode = ""
	if was == "campaign_epilogue":
		preload("res://scripts/underroot/campaign_epilogue.gd").glimpse.call_deferred(game)

func toggle(new_mode: String) -> void:
	if visible and mode == new_mode:
		close()
	else:
		open(new_mode)

func talk(who: String) -> void:
	VillagerMorning.visit(game, who)
	open("talk", who)

func _process(_delta: float) -> void:
	if not visible:
		return
	if mode in ["wardrobe", "bag"] and is_instance_valid(preview):
		_animate_preview()
	ui_poll=maxf(0.0,ui_poll-_delta)
	if ui_poll>0.0:
		return
	ui_poll=.12
	if mode in ["companions","tamer"] and is_instance_valid(companion_status):
		_refresh_companion_status()
	if mode=="campaign_epilogue" and (not game.underroot_charter_preview() or not preload("res://scripts/underroot/campaign_completion.gd").complete(game.flags)):
		close()
		return
	if mode=="unaa_preserve" and not game.vault_choice_allowed():
		close()
		return
	if mode=="unaa_archive" and not game.unaa_archive_allowed():
		close()
		return
	if mode=="plains_roadwork" and (game.plains_road_site().is_empty() or game.plains_road_site().site!=0):
		close()
		return
	if mode=="exterior_provisions" and game.exterior_shop_id()=="":
		close()
		return
	if mode=="underroot_provisions" and not game.underroot_provisions_allowed():
		close()
		return
	if mode=="underroot_workbench" and not game.underroot_workbench_allowed():
		close()
		return
	if mode=="willow_shop" and not Interiors.willow_counter(game):
		close()
		return
	if mode=="sedge_shop" and not Interiors.sedge_counter(game):
		close()
		return
	if mode == "home" and not _at_home():
		close()
		return
	if mode == "lodge" and Interiors.active_lodge_counter(game) == "":
		close()
		return
	# walking away ends the conversation
	if npc != "" and game.player.global_position.distance_to(game.town.npc_position(npc)) > 4.0:
		close()
		return
	# loot or coins changed while open
	var now:=_window_stamp()
	if now != stamp:
		var scroll_position := Vector2i(scroll_box.scroll_horizontal,scroll_box.scroll_vertical)
		var previous_mode := mode
		var previous_tab := tab
		redraw()
		_restore_scroll.call_deferred(scroll_position,previous_mode,previous_tab)

func _restore_scroll(pos:Vector2i, previous_mode:String, previous_tab:int) -> void:
	if not visible or mode != previous_mode or tab != previous_tab:
		return
	scroll_box.scroll_horizontal = pos.x
	scroll_box.scroll_vertical = pos.y

func _window_stamp()->String:
	var base:="%s|%s|%d|%s|%s|%s" % [game.flags.bag,game.flags.gear,game.flags.coins,game.flags.get("bank",{}),game.flags.get("bank_chimes",0),game.flags.companion]
	if mode in ["companions","tamer"]:
		base+="|%s|%s|%s|%s|%s" % [game.flags.chorlings,game.flags.dew,game.flags.get("chorling_bond",{}),ChorlingProfiles.stance(game.flags),game.flags.get("chorling_names",{})]
	base+="|%s" % [game.flags.get("living_world",{})]
	if mode=="talk":base+="|%d" % LivingWorld.week(Time.get_unix_time_from_system())
	if mode in ["underroot_workbench","underroot_provisions"]:base+="|%s|%s" % [str(game.deep_progress.bag),str(game.deep_progress.equipped)]
	if mode in ["underroot_provisions","underroot_workbench"] and game.shared_presence.qa_expedition:base+="|%s|%s|%s" % [game.shared_presence.qa_supplies,game.shared_presence.qa_pending,game.shared_presence.qa_economy]
	if mode=="journal" and game.underroot_route_allowed():base+="|"+str(game.deep_progress.journal.size())+"|"+str(game.vault_stage())
	if mode=="plains_roadwork" or mode=="journal":base+="|"+str(game.flags.get("plains_roadwork",{}))+"|"+str(game.flags.get("plains_watch",{}))
	if mode=="journal":base+="|%d|%d" % [game.flags.get("chests",[]).size(),game.flags.get("testimonies",[]).size()]
	if mode=="unaa_archive":base+="|%s|%s|%s" % [str(game.flags.get("underroot_unaa",{})),str(game.flags.get("underroot_roads",{})),game.navigator.mode]
	return base

func redraw() -> void:
	stamp=_window_stamp()
	preview_key=""
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var titles := {"bag": "Inventory", "journal": "Journal", "wardrobe": "Wardrobe", "options": "Options", "lodge": "Lodge Counter", "salvage": "Dismantle Gear", "home": "Bellkeeper Cottage", "companions":"Chorling companions","willow_shop":"Reedmarket provisions","sedge_shop":"Sedgewater seed kiosk","lebellia":"Lebellia • City of a Thousand Chimes","underroot_workbench":"Accord Workbench","underroot_provisions":"Tiller Moss | Survey supplies","exterior_provisions":"Regional provisions","plains_roadwork":"Road Service Bench","unaa_archive":"UNAA-XII | Memory Archive","unaa_preserve":"The Promise of Tomorrow"}
	var title: String = titles.get(mode, "")
	if npc != "":
		title = "%s  -  %s" % [Items.NPCS[npc].name, Items.NPCS[npc].title]
	_refresh_classic_nav()
	if mode not in ["wardrobe","campaign_epilogue"]:
		var head := _row(body, 10)
		var name_label: Label = hud._heading(head, title, 24, Color("ffe08a"))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_coins(head, game.flags.coins, 18)
		if npc != "":
			_button(head, "X", close, 40.0)
		hud.divider(body)
	if mode in ["bag", "journal"] and not (mode in ["bag","journal"] and hud.touch.active):
		_storybook_band()
	match mode:
		"bag": _bag()
		"talk": _talk()
		"travel": _ferry()
		"shop": _shop()
		"craft": _craft()
		"salvage": _salvage()
		"lodge": LodgeLife.draw_panel(self, Interiors.active_lodge_counter.bind(game))
		"bank": BankPanel.build(self)
		"tamer", "companions": _tamer()
		"journal": _journal()
		"home": _home()
		"willow_shop": _willow_shop()
		"sedge_shop": _sedge_shop()
		"lebellia": _lebellia()
		"underroot_workbench": _underroot_workbench()
		"underroot_provisions": _underroot_provisions()
		"exterior_provisions": _exterior_provisions()
		"plains_roadwork": _plains_roadwork()
		"unaa_archive": _unaa_archive()
		"unaa_preserve": _unaa_preserve()
		"campaign_epilogue": _campaign_epilogue()
		"wardrobe": _wardrobe()
		"options": _options()
	_recentre.call_deferred()

func _campaign_epilogue()->void:
	var pages:=preload("res://scripts/underroot/campaign_epilogue.gd").pages(game.flags)
	if not game.underroot_charter_preview() or pages.is_empty():
		_text(body,"Complete the original campaign to read its ending.",15,Color("f4ead4"),240.0)
		_button(body,"Close",close,160.0)
		return
	var width:=clampf(get_viewport_rect().size.x-120.0,180.0,440.0)
	var plate: Control = load("res://scripts/underroot/campaign_finale_art.gd").new()  # only after earned finale
	plate.name="FinalePlate"
	plate.custom_minimum_size=Vector2(width,width*156.0/440.0)
	body.add_child(plate)
	var head:=_text(body,pages.heading,23,Color("ffe08a"),width)
	head.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var sub:=_text(body,pages.subtitle,18,Color("bfe8c0"),width)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var skip:=_button(body,"Return to exploration",close,minf(width,290.0))
	skip.custom_minimum_size.y=52
	hud.divider(body)
	_text(body,"The Eastern Waystation • Great Plains",17,Color("ffe08a"),width)
	_text(body,pages.welcome,16,Color("f4ead4"),width)
	for section in pages.journey:
		_text(body,section.title,17,Color("ffe08a"),width)
		_text(body,section.line,16,Color("f4ead4"),width)
	_text(body,pages.choice,16,Color("f4ead4"),width)
	hud.divider(body)
	_text(body,"The road ahead",19,Color("bfe8c0"),width)
	_text(body,pages.closing,16,Color("f4ead4"),width)
	_text(body,"Your character and recorded choices remain yours. Continue exploring locally; this ending does not automatically join a shared world.",14,Color("d7c6ab"),width)
	_text(body,"Closing theme • Beyond the Last Bell",14,Color("d7c6ab"),width)
	hud.divider(body)
	_text(body,"Campaign complete",19,Color("bfe8c0"),width)
	_text(body,"Credits",17,Color("ffe08a"),width)
	_text(body,pages.credits,15,Color("d7c6ab"),width)
	var next:=_button(body,"Continue exploring",close,minf(width,290.0))
	next.custom_minimum_size.y=52
	# No autoplay, forced pause, animation or new progression state.

func _unaa_preserve()->void:
	if not game.vault_choice_allowed():return
	_text(body,"A route is not a place. A route is a promise.",20,Color("ffe08a"),340.0)
	_text(body,"Keep a copy with UNAA-XII or prepare a second copy for the Accord witnesses. Neither choice grants power or changes future eligibility.",15,Color("d7c6ab"),340.0)
	_button(body,"Preserve with UNAA-XII",func():game.vault_advance("preserve"),290.0)
	_button(body,"Share a second copy",func():game.vault_advance("share"),290.0)
	_button(body,"Decide later",close,160.0)
func _unaa_archive()->void:
	if not game.unaa_archive_allowed():
		_text(body,"Archive unavailable.",14,Color("d7c6ab"),340.0)
		return
	var catalog=preload("res://scripts/underroot/unaa.gd")
	_text(body,catalog.FULL,16,Color("ffe08a"),340.0)
	_text(body,"Records preserved: %d / %d" % [game.flags.underroot_unaa.records.size(),catalog.ORDER.size()],16,Color("d7c6ab"),340.0)
	for id in catalog.ORDER:
		if not id in game.flags.underroot_unaa.records:continue
		var row:Dictionary=catalog.RECORDS[id]
		_text(body,row.title,17,Color("ffe08a"),340.0)
		_text(body,"Source: "+row.source+"\nObserved: "+row.observed+"\nUncertain: "+row.uncertainty,14,Color("d7c6ab"),340.0)
	if game.navigator_controls_allowed():
		_text(body,"The Roads That Remember | "+game.navigator.mode.capitalize(),18,Color("ffe08a"),340.0)
		match game.navigator.mode:
			"archive":_button(body,"Invite UNAA-XII",func():game.navigator_command("follow"),280.0)
			"follow":_button(body,"Wait here",func():game.navigator_command("wait"),280.0)
			"wait":_button(body,"Recall UNAA-XII",func():game.navigator_command("recall"),280.0)
		if game.navigator.mode!="archive":_button(body,"Return to archive",func():game.navigator_command("archive"),280.0)
		var roads=preload("res://scripts/underroot/roads.gd")
		var known:Array=game.flags.get("underroot_roads",{}).get("records",[])
		_text(body,"New discoveries: %d / 3" % known.size(),15,Color("d7c6ab"),340.0)
		for id in roads.ORDER:
			var row:Dictionary=roads.RECORDS[id]
			_text(body,row.title+" | "+("Preserved" if id in known else "Unvisited"),16,Color("ffe08a"),340.0)
			if id in known:_text(body,row.source+"\n"+row.observed+"\n"+row.uncertainty,14,Color("d7c6ab"),340.0)
		var route:Array=game.navigator_goal()
		if not route.is_empty():_text(body,str(route[1]),14,Color("d7c6ab"),340.0)
	var goal:Array=game.unaa_goal()
	if not goal.is_empty():_text(body,"Next: "+str(goal[2]),15,Color("ffe08a"),340.0)
	_button(body,"Close",close,160.0)

func _plains_roadwork()->void:
	var site:Dictionary=game.plains_road_site()
	if site.is_empty() or site.site!=0:return
	var road=preload("res://scripts/underroot/plains_roadwork.gd")
	var region:String=site.region
	var s:int=road.stage(game.flags,region)
	_text(body,"Lantern-road inspection • %d/4" % s,18,Color("ffe08a"),280.0)
	_text(body,road.task(game.flags,region)+". One-time supplies: two teas and one broth. Optional, no story gate.",14,Color("f4ead4"),280.0)
	_button(body,"Accept inspection" if s==0 else "File inspection",func():game.plains_road_inspect(),270.0,s in [0,3])
	hud.divider(body)
	_text(body,"Watch material crafting",18,Color("ffe08a"),280.0)
	for id in road.RECIPES:
		var key:String=id
		var r:Dictionary=road.RECIPES[key]
		if r.region!=region:continue
		_text(body,Items.ITEMS[r.item].name,16,Color("ffe08a"),280.0)
		_text(body,Items.describe(r.item),14,Color("f4ead4"),280.0)
		_text(body,"1 "+Items.ITEMS[r.material].name+" + %d Chimes" % r.price,14,Color("d7c6ab"),280.0)
		_button(body,"Crafted" if key in road.state(game.flags).made else "Craft "+r.name,func():game.plains_road_craft(key),270.0,road.can_craft(game.flags,key,region))
	_button(body,"Close",close,160.0)

func _exterior_provisions()->void:
	var id:String=game.exterior_shop_id()
	if id=="":return
	var services=preload("res://scripts/underroot/exterior_services.gd")
	_text(body,str(services.spec(id).shop.name),18,Color("ffe08a"),290.0)
	_text(body,"Local supplies. Complete one regional commission to unlock the second offer.",14,Color("d7c6ab"),290.0)
	for item in services.offers(game.flags,id):
		var key:String=item
		var it:Dictionary=Items.ITEMS[key]
		_text(body,it.name+" | Owned "+str(Items.count(game.flags,key)),16,Color("ffe08a"),290.0)
		_text(body,Items.describe(key),14,Color("d7c6ab"),290.0)
		_button(body,"Buy — "+str(int(it.value))+" Chimes",func():game.exterior_buy(id,key),275.0,services.can_buy(game.flags,id,key))
	_button(body,"Close",close,160.0)

func _underroot_provisions()->void:
	if not game.underroot_provisions_allowed():return
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	if game.shared_presence.qa_expedition:
		var p:Node=game.shared_presence
		_text(body,"Shared expedition supplies. One exchange per offer; ordinary inventory and Chimes are unchanged.",14,Color("d7c6ab"),340.0)
		for id in game.deep_progress.BARTER:
			var offer:Dictionary=game.deep_progress.BARTER[id]
			var key:String=id
			_text(body,"%s for %d %s ? have %d" % [catalog.ITEMS[offer.item].name,offer.count,catalog.ITEMS[offer.cost].name,int(p.qa_supplies.get(offer.cost,0))],15,Color("ffe08a"),340.0)
			_button(body,"Exchange "+catalog.ITEMS[offer.item].name,func():game.underroot_exchange(key),280.0,p.qa_can_exchange(id))
		_button(body,"Close",close,160.0)
		return
	_text(body,"Expedition barter only. One exchange per offer per survey; no permanent items or Chimes.",14,Color("d7c6ab"),340.0)
	for id in game.deep_progress.BARTER:
		var offer:Dictionary=game.deep_progress.BARTER[id]
		var key:String=id
		_text(body,"%s for %d %s" % [catalog.ITEMS[offer.item].name,offer.count,catalog.ITEMS[offer.cost].name],15,Color("ffe08a"),340.0)
		_button(body,"Exchange "+catalog.ITEMS[offer.item].name,func():game.underroot_exchange(key),280.0,game.deep_progress.can_exchange(id))
	_button(body,"Close",close,160.0)

func _underroot_workbench()->void:
	if not game.underroot_workbench_allowed():
		_text(body,"Return to the Accord workbench.",14,Color("d7c6ab"),340.0)
		return
	var catalog=preload("res://scripts/underroot/deep_catalog.gd")
	if game.shared_presence.qa_expedition:
		var p:Node=game.shared_presence
		var arsenal=preload("res://scripts/underroot/arsenal.gd")
		var count:int=p.qa_economy.get("crafted",[]).size()
		_text(body,"Shared expedition satchel - %d recipes crafted. Gear is recorded for the expedition; shared combat is not enabled." % count,14,Color("d7c6ab"),340.0)
		for id in catalog.RECIPES:
			var recipe_id:String=id
			var costs:Array[String]=[]
			for mat in catalog.RECIPES[id]:
				costs.append("%s %d/%d" % [catalog.ITEMS[mat].name,int(p.qa_supplies.get(mat,0)),catalog.RECIPES[id][mat]])
			_text(body,catalog.ITEMS[id].name+" - "+", ".join(costs),14,Color("d7c6ab"),340.0)
			_button(body,"Craft "+catalog.ITEMS[id].name,func():game.underroot_craft(recipe_id),280.0,p.qa_can_craft(id))
			if arsenal.GEAR.has(id) and int(p.qa_supplies.get(id,0))==1:
				var slot:String=arsenal.GEAR[id].slot
				if p.qa_economy.get("equipped",{}).get(slot,"")==id:
					_button(body,"Unequip "+catalog.ITEMS[id].name,func():game.underroot_unequip(slot),280.0,p.qa_pending.is_empty())
				else:
					_button(body,"Equip "+catalog.ITEMS[id].name,func():game.underroot_equip(recipe_id),280.0,p.qa_pending.is_empty() and arsenal.compatible(id,game.player.class_id))
		_button(body,"Close",close,160.0)
		return
	_text(body,"Expedition satchel. Regional gear stays separate from normal inventory.",14,Color("d7c6ab"),340.0)
	_text(body,"%s | %d unique recipes crafted" % [game.deep_progress.profession_title(),game.deep_progress.profession_count()],15,Color("ffe08a"),340.0)
	if game.underroot_persistence_enabled():
		_button(body,"Preserve expedition checkpoint",func():game.underroot_checkpoint(),280.0)
	for id in catalog.RECIPES:
		var ingredients:Array[String]=[]
		for mat in catalog.RECIPES[id]:
			ingredients.append("%s %d/%d" % [catalog.ITEMS[mat].name,game.deep_progress.bag.get(mat,0),catalog.RECIPES[id][mat]])
		var heading:=_row(body,8)
		var icon:=TextureRect.new()
		icon.texture=preload("res://scripts/underroot/arsenal.gd").icon(id)
		icon.custom_minimum_size=Vector2(36,36)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		heading.add_child(icon)
		_text(heading,catalog.ITEMS[id].name+" — "+", ".join(ingredients),14,Color("d7c6ab"),280.0)
		var recipe_id:String=id
		_button(body,"Craft "+catalog.ITEMS[id].name,func():game.underroot_craft(recipe_id),280.0,game.deep_progress.can_craft(id))
		var arsenal=preload("res://scripts/underroot/arsenal.gd")
		if arsenal.GEAR.has(id) and game.deep_progress.bag.get(id,0)==1:
			var spec:Dictionary=arsenal.GEAR[id]
			var stats:Array[String]=[]
			for stat in ["power","ward","haste","cost"]:
				if spec.has(stat):stats.append("%s %+d%%" % [stat,roundi(spec[stat]*100)])
			_text(body," / ".join(stats)+" (expedition only)",13,Color("d7c6ab"),340.0)
			var slot:String=spec.slot
			if game.deep_progress.equipped.get(slot,"")==id:
				_button(body,"Unequip "+catalog.ITEMS[id].name,func():game.underroot_unequip(slot),280.0)
			else:_button(body,"Equip "+catalog.ITEMS[id].name,func():game.underroot_equip(recipe_id),280.0,arsenal.compatible(id,game.player.class_id))
	_button(body,"Close",close,160.0)

## A compact illustrated chapter band, using existing original navigation art.
func _storybook_band() -> void:
	var band: PanelContainer = hud._panel(10, "parchment")
	var line := _row(band, 10)
	var art_key: String = {"bag": "bag", "journal": "journal", "wardrobe": "wardrobe"}.get(mode, "journal")
	var emblem: TextureRect = hud.picture(art_key, 32)
	emblem.texture = hud._art(art_key, "nav")
	line.add_child(emblem)
	var copy := _col(line, 0.0, 2)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var heading: String = {"bag": "ADVENTURER'S SATCHEL", "journal": "TRAVELLER'S MANUSCRIPT", "wardrobe": "FIELD WARDROBE"}.get(mode, "")
	FieldJournalUI.plaque(copy, heading, hud.title_font, FieldJournalUI.MOSS)
	var note: String = {"bag": "Supplies & keepsakes  /  Pack light, wander far", "journal": "Witness accounts  /  Unfinished histories", "wardrobe": "Equipment & appearance  /  The journey leaves its mark"}.get(mode, "")
	var note_label: Label = hud._ink(hud._label(copy, note, 12), Color("62704d"))
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(band)

## Shrinks to the content and grows evenly from the middle of the screen.
func _recentre() -> void:
	hud.fit(scroll_box, body)
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = 0

func _row(parent: Node, gap := 8) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", gap)
	parent.add_child(r)
	return r

func _col(parent: Node, width := 0.0, gap := 6) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", gap)
	c.custom_minimum_size.x = width
	parent.add_child(c)
	return c

func _text(parent: Node, text: String, size := 15, color := Color("f4ead4"), width := 0.0) -> Label:
	var minimum_readable: int = 14 if mode in ["journal", "talk", "options"] else 12
	var l: Label = hud._label(parent, text, maxi(size, minimum_readable), color)
	if width > 0.0:
		l.custom_minimum_size.x = width
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _button(parent: Node, text: String, action: Callable, width: float, enabled := true) -> Button:
	var b: Button = hud._button(parent, text, func():
		action.call()
		if visible:
			redraw.call_deferred(), width)
	b.custom_minimum_size.y = 64 if mode=="wardrobe" and hud.touch.active else 44
	b.add_theme_font_size_override("font_size", 17 if mode=="wardrobe" and hud.touch.active else 15)
	b.disabled = not enabled
	if mode=="wardrobe":
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
	return b

func _coins(parent: Node, amount: int, size := 15) -> void:
	var r := _row(parent, 3)
	r.add_child(hud.picture("coin", size + 8))
	_text(r, str(amount), size, Color("ffd84a"))

## A square item slot with its icon, count and a rarity edge.
func _slot(parent: Node, id: String, amount: int, action: Callable, right_action := Callable()) -> Button:
	var b := Button.new()
	var px:float=72.0 if mode=="bag" and hud.touch.active else 58.0
	b.custom_minimum_size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_ALL
	var color: Color = Items.RARITY[Items.ITEMS[id].rarity] if id != "" else Color("5a4a78")
	b.add_theme_stylebox_override("normal", PixelUI.slot("ready"))
	b.add_theme_stylebox_override("hover", PixelUI.slot("hover"))
	b.add_theme_stylebox_override("pressed", PixelUI.slot("pressed"))
	b.add_theme_stylebox_override("disabled", PixelUI.slot("disabled"))
	b.add_theme_stylebox_override("focus", PixelUI.focus())
	parent.add_child(b)
	if id == "":
		b.focus_mode = Control.FOCUS_NONE  # empty cells are not keyboard/pad stops
		return b
	b.tooltip_text = "%s x%d\n%s" % [Items.ITEMS[id].name, maxi(amount,1), Items.describe(id)]
	if right_action.is_valid():
		b.tooltip_text += "\nRight-click: use / equip at once"
		b.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
				right_action.call()
				redraw.call_deferred()
				b.accept_event())
	var pic: TextureRect = hud.picture(Items.ITEMS[id].icon, px-10.0)
	pic.position = Vector2(5, 4)
	b.add_child(pic)
	var edge := ColorRect.new()
	edge.color = color
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.position = Vector2(14, px-7.0)
	edge.size = Vector2(px-28.0, 3)
	b.add_child(edge)
	if amount > 1:
		hud._label(b, str(amount), 15).position = Vector2(px-28.0,px-26.0)
	b.mouse_entered.connect(func():
		if is_instance_valid(info):
			info.text = "%s\n%s" % [Items.ITEMS[id].name, Items.describe(id)]
			info.add_theme_color_override("font_color", color))
	b.pressed.connect(func():
		action.call()
		redraw.call_deferred())
	return b

## Category tabs and page buttons; returns the ids to show.
func _paged(ids: Array) -> Array:
	var cats: Array = []
	for id in ids:
		var c := Items.category(id[1] if id is Array else id)
		if not c in cats:
			cats.append(c)
	if not category in cats:
		category = cats[0] if not cats.is_empty() else ""
		page = 0
	if cats.size() > 1:
		var r := _row(body, 6)
		for c in cats:
			_button(r, c, func():
				category = c
				page = 0, 120.0, c != category)
	var shown: Array = ids.filter(func(id): return Items.category(id[1] if id is Array else id) == category)
	var pages := maxi(1, ceili(shown.size() / 5.0))
	page = clampi(page, 0, pages - 1)
	if pages > 1:
		var r := _row(body, 6)
		_button(r, "<", func(): page -= 1, 44.0, page > 0)
		_text(r, "Page %d / %d" % [page + 1, pages], 14)
		_button(r, ">", func(): page += 1, 44.0, page < pages - 1)
	return shown.slice(page * 5, page * 5 + 5)

const FILTERS := ["All", "Weapons", "Armour", "Trinkets", "Supplies"]
const SORTS := ["Type", "Rarity", "Value", "Name", "Quantity"]

func pick(id: String) -> void:
	selected = id
	redraw()

## Bag contents after the filter and sort.
func bag_items() -> Array:
	var ids: Array = Items.ITEMS.keys().filter(func(id): return Items.count(game.flags, id) > 0 and (filter == "All" or Items.category(id) == filter))
	var query := bag_query.strip_edges().to_lower()
	if not query.is_empty():
		ids = ids.filter(func(id): return query in ("%s %s %s %s" % [Items.ITEMS[id].name, Items.category(id), Items.ITEMS[id].kind, Items.ITEMS[id].get("slot","")]).to_lower())
	if sort == "Name":
		ids.sort_custom(func(a,b): return str(Items.ITEMS[a].name).naturalnocasecmp_to(str(Items.ITEMS[b].name)) < 0)
	elif sort == "Quantity":
		ids.sort_custom(func(a,b): return Items.count(game.flags,a)>Items.count(game.flags,b))
	elif sort != "Type":
		var key := "rarity" if sort == "Rarity" else "value"
		ids.sort_custom(func(a, b): return Items.ITEMS[a][key] > Items.ITEMS[b][key])
	return ids

func _cell(parent: Node, id: String, amount: int, ghost := "") -> void:
	# Storybook and touch always inspect; mutations require the explicit action button.
	var again: bool = id != "" and selected == id and hud.ui_skin != "storybook" and not hud.touch.active
	# Right-click acts at once (classic MMORPG gesture), mirroring the
	# detail button: worn weapon/armour still swaps by wearing another.
	var can_act: bool = id != "" and hud.ui_skin != "storybook" and not hud.touch.active \
		and ((worn(id) and not Items.ITEMS[id].slot in ["weapon", "armour"]) \
		or (not worn(id) and Items.ITEMS[id].kind in ["gear", "use"]))
	var right := Callable()
	if can_act:
		right = func():
			selected = id
			act(id)
	var b := _slot(parent, id, amount, func():
		if again:
			act(id)
		else:
			selected = id
			if mode == "bag" and hud.touch.active and not id.is_empty():
				bag_section = "detail"
				scroll_box.scroll_vertical = 0, right)
	if id != "" and selected == id:
		b.add_theme_stylebox_override("normal", PixelUI.slot("selected"))
	if id == "" and ghost != "":
		var l: Label = hud._label(b, ghost, 13, Color("d4cbec"))
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func worn(id: String) -> bool:
	return Items.ITEMS[id].kind == "gear" and game.flags.gear.get(Items.ITEMS[id].slot, "") == id and Items.count(game.flags, id) == 0

## The main button for an item: wear, drink or take off.
func act(id: String) -> void:
	if worn(id):
		game.town.take_off(Items.ITEMS[id].slot)
	elif Items.ITEMS[id].kind in ["gear", "use"]:
		game.town.use(id)

func _bag() -> void:
	var mobile: bool = hud.touch.active
	var compact: bool = get_viewport_rect().size.x < 1030.0 or mobile
	if mobile:
		var sections := _row(body, 5)
		for entry in [["satchel","Satchel"],["gear","Equipped"],["detail","Item notes"]]:
			var dest: String = entry[0]
			hud._nav_button(sections,entry[1],func():
				bag_section=dest
				scroll_box.scroll_vertical=0
				redraw.call_deferred(),bag_section==dest,96.0)
	var cols: BoxContainer = _col(body, 0.0, 14) if compact else _row(body, 16)
	# ---- what the frog is wearing, either side of its portrait ----
	var doll := _col(cols, 0.0, 6)
	doll.visible = not mobile or bag_section=="gear"
	FieldJournalUI.plaque(doll, "EQUIPPED  /  FIELD GEAR", hud.title_font, FieldJournalUI.AMBER)
	var around := _row(doll, 6)
	var slot_ids: Array = Items.SLOTS.keys()
	var left := _col(around, 0.0, 4)
	preview = hud._face(136, 172)
	preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	around.add_child(preview)
	var right_side := _col(around, 0.0, 4)
	for i in slot_ids.size():
		var slot: String = slot_ids[i]
		_cell(left if i < 5 else right_side, game.flags.gear.get(slot, ""), 1, Items.SLOTS[slot])
	_animate_preview()
	var p: Node = game.player
	var big := _row(doll, 12)
	hud._heading(big, "%d HP" % p.max_hp, 18, Color("ff7a86"))
	hud._heading(big, "x%.2f dmg" % p.power(), 18, Color("ffb07a"))

	# ---- the satchel ----
	var mid := _col(cols, 0.0, 6)
	mid.visible = not mobile or bag_section=="satchel"
	FieldJournalUI.plaque(mid, "SATCHEL  /  SUPPLIES", hud.title_font, FieldJournalUI.TEAL)
	var search_row := _row(mid, 5)
	var search := LineEdit.new()
	search.placeholder_text = "Find item by name"
	search.text = bag_query
	search.custom_minimum_size=Vector2(190,48)
	search.add_theme_font_size_override("font_size",16)
	if hud.ui_skin=="storybook":
		search.add_theme_stylebox_override("normal",hud._nav_style(Color("f3e7ca"),Color("b9a47e")))
		search.add_theme_color_override("font_color",Color("302b25"))
		search.add_theme_color_override("font_placeholder_color",Color("74543a"))
		search.add_theme_color_override("caret_color",Color("302b25"))
	search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	search_row.add_child(search)
	var apply_search:=func():
		bag_query=search.text.strip_edges()
		bag_page=0
		redraw.call_deferred()
	search.text_submitted.connect(func(_value):apply_search.call())
	search.focus_entered.connect(func(): bag_search_focus = true)
	search.focus_exited.connect(func(): bag_search_focus = false)
	search.text_changed.connect(func(value):
		if value.strip_edges() == bag_query: return
		bag_query = value.strip_edges()
		bag_page = 0
		redraw.call_deferred())
	if bag_search_focus:
		search.grab_focus.call_deferred()
		search.set_caret_column.call_deferred(search.text.length())
	hud._nav_button(search_row,"Find",apply_search,false,62.0)
	hud._nav_button(search_row,"Clear",func():
		bag_query=""
		bag_page=0
		redraw.call_deferred(),false,62.0)
	var tabs := _row(mid, 3)
	for f in FILTERS:
		var shown_filter: String = f
		var count: int = Items.ITEMS.keys().filter(func(id): return Items.count(game.flags, id) > 0 and (shown_filter == "All" or Items.category(id) == shown_filter)).size()
		var tab := _button(tabs, "%s %d" % [f, count], func():
			filter = shown_filter
			bag_page=0
			selected = "", 72.0, f != filter)
		tab.add_theme_font_size_override("font_size", 12)
		tab.tooltip_text = "Show %s" % f.to_lower()
	var scroll := ScrollContainer.new()
	var mobile_cols:int=6 if get_viewport_rect().size.x>=600.0 else 4
	scroll.custom_minimum_size = Vector2(mobile_cols*76 if mobile else (265 if compact else 350),76*2 if mobile else (4*62 if compact else 5*62))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = mobile_cols if mobile else (4 if compact else 5)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	var ids := bag_items()
	var page_size:=mobile_cols*2 if mobile else (16 if compact else 25)
	var pages:=maxi(1,ceili(float(ids.size())/page_size))
	bag_page=clampi(bag_page,0,pages-1)
	var visible_ids:=ids.slice(bag_page*page_size,(bag_page+1)*page_size)
	for i in page_size:
		var id: String = visible_ids[i] if i < visible_ids.size() else ""
		_cell(grid,id,Items.count(game.flags,id) if id!="" else 0)
	if ids.is_empty():
		_text(mid, "Nothing in the satchel matches." if not bag_query.is_empty() or filter != "All" else "Your satchel is empty. Gather supplies on the road.", 14, Color("c8c0e0"), 320.0)
		if not bag_query.is_empty() or filter != "All":
			_button(mid, "Clear search & filters", func():
				bag_query=""
				filter="All"
				bag_page=0
				selected="", 220.0)
	var paging:=_row(mid,5)
	_button(paging,"<",func():bag_page-=1,44.0,bag_page>0).tooltip_text="Previous page"
	_text(paging,"%d items · %d/%d"%[ids.size(),bag_page+1,pages],14)
	_button(paging,">",func():bag_page+=1,44.0,bag_page<pages-1).tooltip_text="Next page"
	_button(mid, "Sort: %s" % sort, func():
		sort = SORTS[(SORTS.find(sort) + 1) % SORTS.size()]
		bag_page=0, 160.0).tooltip_text="Tap to change sort order"

	var detail_col := _col(cols, 260.0, 4)
	detail_col.visible = not mobile or bag_section=="detail"
	FieldJournalUI.plaque(detail_col, "ITEM NOTES", hud.title_font, FieldJournalUI.CORAL)
	_detail(detail_col)

## One compared number: name, before/after bar, and the change.
func _change(side: Node, label: String, value: float, next: float, tone: Color, text: String) -> void:
	var r := _row(side, 6)
	_text(r, label, 12, tone).custom_minimum_size.x = 56
	Graphs.meter(r, value, tone, 130.0, 10.0, next)
	_text(r, text, 12, Graphs.UP if next > value + 0.001 else (Graphs.DOWN if next < value - 0.001 else Color("c8c4dc")))

func _icon_in(parent: Node, name: String, px: float) -> TextureRect:
	var pic: TextureRect = hud.picture(name, px)
	if pic.get_parent() == null:
		parent.add_child(pic)
	return pic

func _detail(side: VBoxContainer) -> void:
	if selected != "" and Items.count(game.flags, selected) < 1 and not worn(selected):
		selected = ""
	var now := Graphs.snapshot(game)
	if selected == "":
		_text(side, "Select an item to inspect.\nUse Equip or Use to confirm." if hud.ui_skin=="storybook" or hud.touch.active else "Click an item to inspect it.\nRight-click (or click again) to wear or drink it.", 13, Color("c8c0e0"))
		Graphs.radar(side, hud.title_font, now, {}, 260.0, 190.0)
		return
	var it: Dictionary = Items.ITEMS[selected]
	var id := selected
	var wearing := worn(id)
	var other: String = game.flags.gear.get(it.get("slot", ""), "")
	# the new piece, and what it would replace
	var head := _row(side, 6)
	_icon_in(head, it.icon, 44)
	if it.kind == "gear" and not wearing and other != "":
		_text(head, "vs", 12, Color("a8a0c4"))
		_icon_in(head, Items.ITEMS[other].icon, 32).modulate.a = 0.75
	var owned: int = Items.count(game.flags, id)
	var title := _text(head, it.name if owned <= 1 else "%s  x%d" % [it.name, owned], 15, Items.RARITY[it.rarity])
	title.custom_minimum_size.x = 150
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var about := _text(side, Items.describe(id), 14, Color("e0d8f4"))
	about.custom_minimum_size.x = 260
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sources := LootGuide.sources(id)
	if not sources.is_empty():
		_text(side, "Monster drops (solo):\n" + "\n".join(sources), 13, Color("bfe8c0"), 260.0)
	var gear_source := LootGuide.gear_source(id, game.player.weapon(), game.player.armour())
	if gear_source != "":
		_text(side, gear_source, 13, Color("bfe8c0"), 260.0)
	var after := {}
	if it.kind == "gear":
		if wearing:
			_text(side, "Worn now", 13, Color("8ae89a"))
		else:
			after = Graphs.preview(game, id)
			var changed := 0
			var top := maxf(now.health, after.health) * 1.1
			if absf(after.health - now.health) >= 1.0:
				changed += 1
				_change(side, "HP", now.health / top, after.health / top, Color("ff7a86"), "%+d" % roundi(after.health - now.health))
			for axis in Graphs.AXES:
				var d: float = after[axis[0]] - now[axis[0]]
				if absf(d) > 0.0005 and axis[0] != "hp":      # shown as HP above
					changed += 1
					_change(side, axis[1], Graphs.share(axis[0], now[axis[0]]), Graphs.share(axis[0], after[axis[0]]), axis[2], "%+d%%" % roundi(d * 100.0))
			# skill cost has no axis of its own
			var cost: float = Items.compare(game.flags, id).get("cost", 0.0)
			if cost != 0.0:
				changed += 1
				_text(side, "%+d%% cheaper skills" % roundi(cost * 100.0), 12, Graphs.UP if cost > 0.0 else Graphs.DOWN)
			if changed == 0:
				_text(side, "No change to your numbers.", 12, Color("c8c4dc"))
	if wearing:
		if it.slot in ["weapon", "armour"]:
			_text(side, "Wear another to swap it.", 12, Color("a8a0c4"))
		else:
			_button(side, "Take off", func(): act(id), 240.0)
	elif it.kind == "gear":
		_button(side, "Equip", func(): act(id), 240.0)
	elif it.kind == "use":
		_button(side, "Use (x%d left)" % owned, func(): act(id), 240.0)
	else:
		_text(side, "Used in crafting and quests.", 12, Color("a8a0c4"))
	if it.kind in ["gear", "use"] and hud.ui_skin != "storybook" and not hud.touch.active:
		_text(side, "Right-click a slot to use or equip at once.", 12, Color("a8a0c4"))
	if it.kind == "gear":
		Graphs.radar(side, hud.title_font, now, after, 260.0, 150.0)

## Sound, comfort and control settings.
func _options() -> void:
	var o: Dictionary = game.options
	var settings_nav:=_row(body,5)
	for section in ["Audio","Display","Touch","Comfort"]:
		var dest:String=section
		hud._nav_button(settings_nav,dest,func():settings_section=dest;redraw.call_deferred(),settings_section==dest,88.0)
	var grid := GridContainer.new()
	grid.columns = 1 if hud.touch.active and hud.root.get_viewport_rect().size.x<720.0 else 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 10)
	body.add_child(grid)
	if settings_section=="Audio":
		for entry in [["volume", "Volume"], ["music_volume", "Music volume"], ["ambience_volume", "Ambience volume"], ["sfx_volume", "Effects volume"]]:
			var key: String = entry[0]
			_text(grid, entry[1], 15)
			var vol := HSlider.new()
			vol.max_value = 1.0
			vol.step = 0.05
			vol.value = o.get(key, 1.0)
			vol.custom_minimum_size = Vector2(330, 28)
			vol.value_changed.connect(func(x): game.set_audio_option(key, x))
			grid.add_child(vol)
		for entry in [["music", "Music"]]:
			_text(grid, entry[1], 15)
			_button(grid, "On" if o[entry[0]] else "Off", func():
				game.set_audio_option(entry[0], not o[entry[0]]), 110.0)
		_text(grid,"Interface sounds",15)
		_button(grid,"On" if o.get("ui_sounds",true) else "Off",func():
			game.set_audio_option("ui_sounds",not o.get("ui_sounds",true))
			game.save_game(),110.0)
	elif settings_section=="Display":
		_text(grid, "Interface size", 15)
		var sizes := _row(grid, 4)
		for entry in [["Small", 0.9], ["Normal", 1.0], ["Large", 1.15]]:
			_button(sizes, entry[0], func():
				o.ui = entry[1]
				game.apply_options(), 106.0, not is_equal_approx(float(o.ui), entry[1]))
		_text(grid, "Compact HUD", 15)
		_button(grid, "On" if bool(o.get("compact_hud", false)) else "Off", func():
			o.compact_hud = not bool(o.get("compact_hud", false))
			game.apply_options()
			game.save_game(), 110.0)
		_text(grid, "HUD detail", 15)
		var profiles := _row(grid, 4)
		for profile in ["adaptive", "full", "immersive"]:
			var value: String = profile
			_button(profiles, value.capitalize(), func():
				o.hud_profile = value
				game.apply_options()
				game.save_game(), 100.0, o.get("hud_profile","adaptive") != value)
		_text(grid, "Interface style", 15)
		var skins := _row(grid, 4)
		for style in ["classic", "storybook"]:
			_button(skins, style.capitalize(), func():
				o.ui_skin = style
				game.apply_options()
				game.save_game(), 120.0, str(o.ui_skin) != style)
	elif settings_section=="Touch":
		_text(grid, "Touch controls", 15)
		var touch := _row(grid, 4)
		for mode_name in ["auto", "on", "off"]:
			_button(touch, mode_name.capitalize(), func():
				o.touch = mode_name
				game.apply_options(), 106.0, o.touch != mode_name)
		for rule in [["touch_hand","Control side",["right","left"]],["touch_size","Touch target size",["small","normal","large"]],["touch_opacity","Touch visibility",["soft","full"]]]:
			var key:String=rule[0]
			_text(grid,rule[1],15)
			var choices:=_row(grid,4)
			for entry in rule[2]:
				var value:String=entry
				_button(choices,value.capitalize(),func():
					o[key]=value
					hud.touch.release()
					game.apply_options()
					game.save_game(),100.0,o.get(key,"")==value)
	else:
		_text(grid,"Reduced motion",15)
		_button(grid,"On" if o.get("reduced_motion",false) else "Off",func():
			o.reduced_motion=not o.get("reduced_motion",false)
			game.apply_options()
			game.save_game(),110.0)
		_text(grid,"Readable body text",15)
		_button(grid,"On" if o.get("readable_text",false) else "Off",func():
			o.readable_text=not o.get("readable_text",false)
			game.apply_options()
			game.save_game(),110.0)
		for entry in [["shake","Screen shake"],["numbers","Damage numbers"]]:
			_text(grid,entry[1],15)
			_button(grid,"On" if o[entry[0]] else "Off",func():
				o[entry[0]]=not o[entry[0]]
				game.apply_options()
				game.save_game(),110.0)
	var row := _row(body, 8)
	_button(row, "Save game", func():
		var committed: bool = game.save_game()
		hud.toast("Game saved" if committed else "Save failed. Previous checkpoint retained."), 160.0)
	_button(row, "Controls", func():
		close()
		hud.toggle_help(), 160.0)
	if not OS.has_feature("web"):
		_button(row, "Save and quit", func():
			if game.save_game():
				get_tree().quit()
			else:
				hud.toast("Save failed. Your journey is still open."), 160.0)

func _talk() -> void:
	var n: Dictionary = Items.NPCS[npc]
	var row := _row(body, 14)
	var parchment_card: PanelContainer = hud._panel(9, "parchment")
	body.add_child(parchment_card)
	var role_label: Label = hud._ink(hud._heading(parchment_card, n.name + "  /  " + n.title, 15), Color("395b3d"))
	role_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if n.sheet != "":
		var face: TextureRect = hud._face(100, 110)
		face.texture = preload("res://scripts/hero.gd").portrait(n.sheet)
		row.add_child(face)
	var col := _col(row, 440.0, 10)
	_text(col, n.get("after_line", {}).get(game.flags.sky, Narrative.greeting(npc,n.line)), 16, Color("f4ead4"), 440.0)
	var morning_line: String = VillagerMorning.pending(npc)
	if morning_line != "":
		_text(col, morning_line, 14, Color("ffe9b8"), 440.0)
	var oath_line:=Renaissance.oath_response(game.flags,npc)
	if oath_line!="":_text(col,oath_line,14,Color("ffe08a"),440.0)
	var response: String = Community.reaction(game.flags, npc)
	if response != "":
		_text(col, response, 14, Color("a8eac9"), 440.0)
	var sky_response: String = SkySecrets.keeper_response(game.flags, npc)
	if sky_response != "":
		_text(col, sky_response, 14, Color("bde8ff"), 440.0)
	var marsh_response: String = WorldMoments.marsh_npc_response(game.flags, npc)
	if marsh_response != "":
		_text(col, marsh_response, 14, Color("d6ecd5"), 440.0)
	var witness_response: String = WorldMoments.witness_response(game.flags, npc)
	if witness_response != "":
		_text(col, witness_response, 14, Color("d5b8ef"), 440.0)
	if Lore.VOICES.has(npc):
		var testimony: Array = Lore.voice(npc)
		if npc in game.flags.testimonies:
			_text(col, testimony[1], 14, Color("c8c0e0"), 440.0)
		else:
			_button(col, "Ask about the ages", func(): game.record_testimony(npc), 200.0)
	for id in Community.WORKS:
		if Community.WORKS[id].npc == npc and Community.tier(game.flags, id) == Community.MAX_TIER:
			hud.divider(col)
			hud._heading(col, "Community Chorus", 17, Color("a8eac9"))
			_text(col, Community.description(game.flags, id), 13, Color("f4ead4"), 440.0)
			_button(col, "Host community gathering", func(): game.community_gathering(id), 250.0, Community.can_contribute(game.flags, id))
			var now:=Time.get_unix_time_from_system()
			var job:=LivingWorld.commission(game.flags,id,now)
			if not job.is_empty():
				_text(col,"%s | %s (%d/%d)" % [job.name,LivingWorld.rank(game.flags,id),LivingWorld.renown(game.flags,id),LivingWorld.MAX_RENOWN],14,Color("ffe08a"),440.0)
				_text(col,"Deliver %d %s for %d Chimes. One delivery per UTC week; solo only." % [job.count,Items.ITEMS[job.item].name,job.coins],13,Color("c8c0e0"),440.0)
				_button(col,"Deliver settlement supplies",func():game.settlement_delivery(id),255.0,LivingWorld.can_deliver(game.flags,id,now) and game.living_service_allowed(npc))
	if npc == "aurel" and game.flags.sky == "" and game.flags.quests.get("cg_anchor", {}).get("done", false):
		_text(col, "The anchor is free. Do we tie Cloudgrove to the tree again, or fly on our own? This cannot be undone.", 15, Color("ffd84a"), 440.0)
		for pick in [["tie", "Re-tie the branch"], ["free", "Stay free"]]:
			_button(col, pick[1], func():
				if game.town.choose_sky(pick[0]):
					close(), 220.0)
	if npc == "lantern-keeper" and M24.unlocked(game.flags):
		_text(col, "The lantern crossing needs a night watch and new braces. We can safeguard a road without naming what broke the first Bell.", 14, Color("bfe8c0"), 440.0)
		if M24.complete(game.flags):
			_text(col, M24.ending(game.flags), 14, Color("f4ead4"), 440.0)
	var q: String = game.town.quest_of(npc)
	if q != "":
		var d: Dictionary = game.town.quest_data(q)
		hud.divider(col)
		hud._heading(col, d.name, 19, Color("ffd84a"))
		if d.has("ask"):
			_text(col, d.ask, 15, Color("d8d0ee"), 440.0)
		_text(col, game.town.objective(q), 15, Color("bfe8c0"))
		var pay := _row(col, 6)
		_text(pay, "Reward:", 14)
		_coins(pay, d.coins, 14)
		_text(pay, "%d XP" % d.xp, 14, Color("c8b8ff"))
		for id in d.reward:
			pay.add_child(hud.picture(Items.ITEMS[id].icon, 28))
			_text(pay, "%s x%d" % [Items.ITEMS[id].name, d.reward[id]], 14, Items.RARITY[Items.ITEMS[id].rarity])
		if not game.flags.quests.has(q):
			_button(col, "Accept quest", func(): game.town.accept(q), 200.0)
		else:
			_button(col, "Complete quest", func(): game.town.finish(q), 200.0, game.town.can_finish(q))
	var actions := _row(body, 8)
	if n.has("shop"):
		_button(actions, "Trade", func(): open("shop", npc), 150.0)
	if n.has("travel"):
		_button(actions, "Travel", func(): open("travel", npc), 150.0)
	if n.has("station"):
		_button(actions, "Forge" if n.station == "forge" else "Brew", func(): open("craft", npc), 150.0)
	if n.get("bank", false):
		_button(actions, "Open item bank", func(): open("bank", npc), 170.0)
	if n.get("tamer", false):
		_button(actions, "Chorling companions", func(): open("tamer", npc), 190.0)
	_button(actions, "Farewell", close, 150.0)

func _refresh_companion_status()->void:
	if is_instance_valid(game.shared_presence) and game.shared_presence.chorling_authority and game.shared_presence.uses_authoritative_movement():
		var active_shared:String=game.shared_presence.shared_companion()
		var seconds:float=maxf(0.0,(game.shared_presence.chorling_ready_at-Time.get_ticks_msec())/1000.0)
		companion_status.text="Choose a shared companion" if active_shared=="" else ("Recharging: %.1fs" % seconds if seconds>0.0 else "Ready after engaging a shared foe")
		if is_instance_valid(companion_command):
			companion_command.disabled=active_shared=="" or seconds>0.0
		return
	var active:String=game.flags.companion
	var has_friend:bool=active in game.flags.chorlings and game.chorlings.has(active)
	var cooldown:float=game.chorlings[active].act_cd if has_friend else 0.0
	companion_status.text=("Ready to assist" if cooldown<=0.0 else "Recharging: %.1fs" % cooldown) if has_friend else "No active companion"
	var shared:bool=is_instance_valid(game.shared_presence) and game.shared_presence.uses_authoritative_movement()
	if shared and has_friend:
		companion_status.text="Shared area: active skills unavailable"
	if is_instance_valid(companion_command):
		companion_command.disabled=not has_friend or cooldown>0.0 or shared

func _shared_tamer()->void:
	var presence:Node=game.shared_presence
	var state:Dictionary=presence.shared_chorlings
	var active:String=presence.shared_companion()
	var width:=minf(350.0,get_viewport_rect().size.x-90.0)
	_text(body,"Shared companions - earned through server quests. Solo friends are separate.",14,Color("bfe8c0"),width)
	_text(body,"Choose an earned friend, then press T or tap Assist after engaging an enemy. Verified characters retain their selection; guest friends are session-only.",13,Color("c8c0e0"),width)
	_text(body,"Following: "+str(Data.CHORLINGS.get(active,{}).get("name","None")),15,Color("ffe08a"),width)
	companion_status=_text(body,"",13,Color("bfe8c0"),width)
	companion_command=_button(body,"Assist now",func():presence.command_shared_chorling(),160.0,active!="")
	_refresh_companion_status()
	_button(body,"Rest",func():presence.equip_shared_chorling(""),160.0,active!="")
	for entry in state.get("roster",[]):
		var id:String=str(entry.id)
		var name:String=str(Data.CHORLINGS.get(id,{}).get("name",id))
		var label:String="%s - %s" % [name,entry.name]
		if entry.owned:
			_button(body,label+(" *" if id==active else ""),func():presence.equip_shared_chorling(id),width,id!=active)
			_text(body,"Mastery %d / 2 | %s | %d energy | %.0fs" % [int(entry.mastery),str(entry.effect),int(entry.cost),float(entry.cooldown_ms)/1000.0],13,Color("bfe8c0"),width)
			var form:Variant=entry.get("awakening_preview",null)
			if form is Dictionary:
				var available:bool=presence.chorling_forms_enabled and form.get("available",false)==true
				var chosen:bool=form.get("selected",false)==true
				_text(body,"%s | %s" % [str(form.get("name","")),("Cosmetic form selected" if chosen else "Free cosmetic sidegrade") if available else ("Mastery ready; server does not support selection" if form.get("status")=="eligible_preview" else "Requires verified mastery 2")],13,Color("ffe08a"),width)
				if available:
					_button(body,"Return to classic" if chosen else "Select awakened form",func():presence.select_shared_chorling_form(id,not chosen),width)
		else:
			_text(body,label+" - locked: "+str(entry.quest).replace("_"," ").capitalize()+" %d / %d" % [int(entry.progress),int(entry.required)],13,Color("c8c0e0"),width)
	if state.is_empty():
		_button(body,"Refresh shared roster",func():presence._send({"type":"chorling_get"}),width)

## Rename a befriended Chorling. Draft/focus live in members (bag-search
## pattern): redraw() frees body children whenever the window stamp moves,
## so typing must never trigger a redraw and a rebuild restores the draft.
func _nick_row(id:String,width:float)->void:
	if nick_for!=id:
		nick_for=id
		nick_draft=ChorlingProfiles.nickname(game.flags,id)
		nick_focus=false
	var row:=_row(body,5)
	var entry:=LineEdit.new()
	entry.placeholder_text="Name your "+str(Data.CHORLINGS[id].name)
	entry.text=nick_draft
	entry.max_length=16
	entry.custom_minimum_size=Vector2(170,44)
	entry.tooltip_text="A name of their own. Empty restores the species name."
	row.add_child(entry)
	entry.text_changed.connect(func(value):nick_draft=value)
	entry.focus_entered.connect(func():nick_focus=true)
	entry.focus_exited.connect(func():nick_focus=false)
	entry.text_submitted.connect(func(_value):_confirm_nick(id))
	_button(row,"Keep name",func():_confirm_nick(id),110.0)
	if ChorlingProfiles.nickname(game.flags,id)!="":
		_button(row,"Species name",func():nick_draft="";_confirm_nick(id),130.0)
	if nick_hint!="":
		_text(body,nick_hint,13,Color("ffb0a0"),width)
	if nick_focus:
		entry.grab_focus.call_deferred()
		entry.set_caret_column.call_deferred(entry.text.length())

func _confirm_nick(id:String)->void:
	var problem:String=game.set_chorling_name(id,nick_draft)
	if problem!="":
		nick_hint=problem
		nick_focus=true
	else:
		nick_hint=""
		nick_focus=false
		nick_for=""
		game.hud.toast("%s it is." % game.chorling_name(id))
	redraw.call_deferred()

func _tamer() -> void:
	if is_instance_valid(game.shared_presence) and game.shared_presence.chorling_authority and game.shared_presence.uses_authoritative_movement():
		companion_status=null
		companion_command=null
		_shared_tamer()
		return
	var active:String=game.flags.companion
	var owned:Array=game.flags.chorlings
	var width:=minf(360.0,get_viewport_rect().size.x-90.0)
	FieldJournalUI.tag(body,"CHORLING FIELD GUIDE",FieldJournalUI.MOSS,hud.title_font)
	_text(body,"%d / %d befriended  |  %d Dewberries" % [owned.size(),Data.CHORLINGS.size(),game.flags.dew],15,Color("bfe8c0"),width)
	var collection_meter:=ProgressBar.new()
	collection_meter.max_value=Data.CHORLINGS.size()
	collection_meter.value=owned.size()
	collection_meter.show_percentage=false
	collection_meter.custom_minimum_size=Vector2(width,12)
	body.add_child(collection_meter)
	var card:PanelContainer=hud._panel(8,"parchment")
	body.add_child(card)
	var line:=_row(card,8)
	if Data.CHORLINGS.has(active):
		var pic:TextureRect=hud._face(72,72)
		pic.texture=ChorlingArt.frame_of(active,0,0)
		pic.modulate=Data.CHORLINGS[active].get("tint",Color.WHITE)
		line.add_child(pic)
	var info:=_col(line,0.0,3)
	hud._heading(info,ChorlingProfiles.display_name(game.flags,active) if Data.CHORLINGS.has(active) else "Choose your companion",18)
	companion_status=_text(info,"",13,Color("bfe8c0"),maxf(150.0,width-115.0))
	if active in owned:
		_text(info,ChorlingProfiles.rank(game.flags,active),13,Color("bfe8c0"),maxf(150.0,width-115.0))
		companion_bond=ProgressBar.new()
		companion_bond.max_value=ChorlingProfiles.BOND_CAP
		companion_bond.value=ChorlingProfiles.bond(game.flags,active)
		companion_bond.custom_minimum_size=Vector2(130,18)
		info.add_child(companion_bond)
	var actions:=_row(body,5)
	companion_command=_button(actions,"Assist now",func():game.command_chorling(true),112.0,active!="")
	_button(actions,"Rest",func():game.select_chorling(""),86.0,active!="")
	_refresh_companion_status()
	var stance:=_row(body,5)
	_button(stance,"Auto assist",func():game.set_chorling_stance("auto"),130.0,ChorlingProfiles.stance(game.flags)!="auto")
	_button(stance,"Manual assist",func():game.set_chorling_stance("manual"),130.0,ChorlingProfiles.stance(game.flags)!="manual")
	_text(body,"Manual: press T or tap the companion icon while exploring. Passive stays active.",13,Color("c8c0e0"),width)
	var filters:=_row(body,5)
	hud._nav_button(filters,"Friends (%d)"%owned.size(),func():tab=0;selected="";redraw.call_deferred(),tab==0,130.0)
	hud._nav_button(filters,"Discover (%d)"%(Data.CHORLINGS.size()-owned.size()),func():tab=1;selected="";redraw.call_deferred(),tab==1,145.0)
	var ids:Array=Data.CHORLINGS.keys().filter(func(id):return (id in owned) if tab==0 else (id not in owned))
	if ids.is_empty():
		_text(body,"Find a wild Chorling and offer one Dewberry." if tab==0 else "All Chorlings discovered!",14,Color("c8c0e0"),width)
		if npc!="":
			_button(body,"Back to Reed",func():open("talk",npc),160.0)
		return
	if selected not in ids:
		selected=active if active in ids else str(ids[0])
	var grid:=_field_grid(body,2)
	for key in ids:
		var id:String=key
		var tile:Button=hud._nav_button(grid,ChorlingProfiles.display_name(game.flags,id)+(" • Following" if id==active else ""),func():selected=id;nick_for="";nick_hint="";redraw.call_deferred(),selected==id,maxf(145.0,width/2-8))
		tile.icon=ChorlingArt.frame_of(id,0,0)
		tile.expand_icon=true
		tile.custom_minimum_size.y=64
		tile.add_theme_constant_override("icon_max_width",48)
		if Data.CHORLINGS[id].has("tint"):
			tile.add_theme_color_override("icon_normal_color",Data.CHORLINGS[id].tint)
	var profile:Dictionary=ChorlingProfiles.info(selected)
	hud.divider(body)
	var detail:=_row(body,8)
	var portrait:TextureRect=hud._face(94,94)
	portrait.texture=ChorlingArt.frame_of(selected,1,0)
	portrait.modulate=Data.CHORLINGS[selected].get("tint",Color.WHITE)
	detail.add_child(portrait)
	var desc:=_col(detail,0.0,3)
	hud._heading(desc,ChorlingProfiles.display_name(game.flags,selected),19,Color("ffd84a"))
	_text(desc,(profile.name+" \u00b7 " if ChorlingProfiles.nickname(game.flags,selected)!="" else "")+profile.role,14,Color("bfe8c0"),maxf(150.0,width-102))
	if selected in owned:
		_text(desc,"%s bond  %d / 30" % [ChorlingProfiles.rank(game.flags,selected),ChorlingProfiles.bond(game.flags,selected)],13,Color("bfe8c0"),maxf(150.0,width-102))
	var ability:float=ChorlingProfiles.COOLDOWNS[selected]
	_text(body,"%s  |  %.1fs cooldown" % [profile.skill,ability],16,Color("ffe08a"),width)
	_text(body,profile.active,14,Color("f4ead4"),width)
	_text(body,profile.passive,14,Color("bfe8c0"),width)
	if selected in owned:
		_button(body,"Following" if selected==active else "Follow me",func():game.select_chorling(selected),200.0,selected!=active)
		_nick_row(selected,width)
		if LivingWorld.evolved(game.flags,selected):
			_text(body,LivingWorld.awakening_name(selected)+": enhanced passive (+20% of its original bonus).",14,Color("ffe08a"),width)
			portrait.modulate=portrait.modulate.lerp(LivingWorld.awakening_color(selected),.38)
		else:
			_text(body,LivingWorld.awakening_name(selected)+" (local): Kindred bond, 100 Chimes and 3 Mist Drops. Preview: a distinct tint, 12% larger companion and +20% of the original passive bonus. Speak to Reed in solo play.",13,Color("c8c0e0"),width)
			if LivingWorld.FORM_STYLES.has(selected):
				var form_preview:TextureRect=hud._face(94,94)
				form_preview.texture=portrait.texture
				form_preview.modulate=portrait.modulate.lerp(LivingWorld.awakening_color(selected),.38)
				body.add_child(form_preview)
			if npc=="reed-tamer":
				_button(body,"Awaken companion",func():game.evolve_chorling(selected),200.0,LivingWorld.can_evolve(game.flags,selected) and game.living_service_allowed(npc))
	else:
		_text(body,profile.clue,14,Color("d8d0ee"),width)
		_text(body,"Befriend in the wild with one Dewberry.",13,Color("bfe8c0"),width)
	if npc!="":
		_button(body,"Back to Reed",func():open("talk",npc),160.0)

func _ferry() -> void:
	_button(_row(body, 8), "Back", func(): open("talk", npc), 100.0)
	var Sky = preload("res://scripts/cloudgrove.gd")
	var chain:GDScript=load("res://scripts/story_chain.gd")
	_button(body,"Lebellia charter passage • Free" if chain.lebellia_open(game.flags) else "Lebellia - no word from the owls yet",func():
		if Lebellia.ferry_to_city(game):close(),300.0)
	if npc == "gale":
		_button(body, "Down to Chimecross  -  free", func():
			if game.sky_ferry(false):
				close(), 300.0)
		return
	var old_enough: bool = game.player.level >= Sky.LEVEL
	var sky_label:String="Seed-pod to Cloudgrove  -  %d" % Sky.FEE if old_enough else "Cloudgrove  -  needs level %d" % Sky.LEVEL
	if not chain.cloudgrove_open(game.flags):sky_label="Cloudgrove - the turtles have not sent you yet"
	_button(body, sky_label, func():
		if game.sky_ferry(true):
			close(), 300.0, old_enough and game.flags.coins >= Sky.FEE)
	var stops: Array = game.ferry_stops()
	if stops.is_empty():
		_text(body, "Walk out and stand beside a waystone first. Then I can hop you back to it.", 15, Color("d8d0ee"), 440.0)
		return
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	for stone in stops:
		var fee: int = game.ferry_fee(stone)
		_button(grid, "%s  -  %d" % [stone, fee], func():
			if game.ferry(stone):
				close(), 260.0, game.flags.coins >= fee)
	_text(body, "Fees are in Chimes. One way.", 13, Color("c8c0e0"))

func _shop() -> void:
	var tabs := _row(body, 8)
	_button(tabs, "Buy", func():
		tab = 0
		page = 0, 120.0, tab != 0)
	_button(tabs, "Sell", func():
		tab = 1
		page = 0, 120.0, tab != 1)
	_button(tabs, "Back", func(): open("talk", npc), 100.0)
	var merchant:=npc if game.living_service_allowed(npc) else ""
	var discount:=LivingWorld.merchant_discount(game.flags,merchant)
	if discount>0:_text(body,"Settlement goodwill: %d%% off purchases" % discount,14,Color("bfe8c0"),420.0)
	# Wave 68: buy back a misclicked sale at its exact proceeds (top of
	# the Sell tab; shown even when the satchel is otherwise empty).
	if tab == 1 and not game.town.last_sold.is_empty():
		var sold: Dictionary = game.town.last_sold
		var br := _row(body, 10)
		_slot(br, sold.id, sold.n, func(): pass)
		var bc := _col(br, 250.0, 1)
		_text(bc, "Sold by mistake?", 16, Color("ffd84a"))
		_text(bc, "%s x%d" % [Items.ITEMS[sold.id].name, sold.n], 13, Color("c8c0e0"), 250.0)
		_coins(br, sold.total)
		_button(br, "Buy back", func(): game.town.buyback(), 84.0, game.flags.coins >= sold.total)
	var ids: Array = Items.SHOPS[Items.NPCS[npc].shop] if tab == 0 else Items.ITEMS.keys().filter(func(id): return Items.count(game.flags, id) > 0 and Items.sell_price(id) > 0)
	if ids.is_empty():
		_text(body, "Your satchel holds nothing to sell.")
	for id in _paged(ids):
		var it: Dictionary = Items.ITEMS[id]
		var r := _row(body, 10)
		_slot(r, id, Items.count(game.flags, id), func(): pass)
		var col_w := 250.0
		var c := _col(r, col_w, 1)
		_text(c, it.name, 16, Items.RARITY[it.rarity])
		_text(c, Items.describe(id), 13, Color("c8c0e0"), col_w)
		var price:=LivingWorld.price(game.flags,merchant,id)
		_coins(r, price if tab == 0 else Items.sell_price(id))
		if tab == 0:
			_button(r, "Buy", func(): game.town.buy(id,npc), 64.0, game.flags.coins >= price)
			# Wave 67: bulk-buy consumables/materials (never gear — five
			# identical swords is a misclick, not a plan). Label shows the
			# real count: up to 5, fewer when Chimes run short.
			var bulk := mini(5, game.flags.coins / maxi(1, price))
			if bulk > 1 and it.get("kind", "") != "gear":
				_button(r, "x%d" % bulk, func(): game.town.buy(id, npc, bulk), 84.0)
		else:
			var held := Items.count(game.flags, id)
			_button(r, "Sell", func(): game.town.sell(id), 64.0)
			if held > 1:
				_button(r, "All x%d" % held, func(): game.town.sell(id, held), 84.0)
	info = _text(body, "", 13, Color("c8c0e0"), 560.0)

func _craft() -> void:
	var station: String = Items.NPCS[npc].station
	var recipes: Array = Items.RECIPES.filter(func(r): return r[0] == station and Items.recipe_known(game.flags, r))
	var tabs := _row(body, 8)
	_button(tabs, "Back", func(): open("talk", npc), 100.0)
	if station == "forge":
		_button(tabs, "Dismantle equipment", func(): open("salvage", npc), 164.0)
	for recipe in _paged(recipes):
		var it: Dictionary = Items.ITEMS[recipe[1]]
		var r := _row(body, 10)
		_slot(r, recipe[1], recipe[2], func(): pass)
		var c := _col(r, 190.0, 1)
		_text(c, it.name, 16, Items.RARITY[it.rarity])
		_text(c, Items.describe(recipe[1]), 12, Color("c8c0e0"), 190.0)
		var needs := _row(r, 4)
		needs.custom_minimum_size.x = 220
		for id in recipe[3]:
			needs.add_child(hud.picture(Items.ITEMS[id].icon, 30))
			var have := Items.count(game.flags, id)
			_text(needs, "%d/%d" % [have, recipe[3][id]], 14, Color("8ae89a") if have >= recipe[3][id] else Color("ff8a7a")).tooltip_text = Items.ITEMS[id].name
		_coins(r, recipe[4], 14)
		_button(r, "Craft", func(): game.town.craft(recipe), 90.0, Items.can_craft(game.flags, recipe))
	info = _text(body, "", 13, Color("c8c0e0"), 560.0)

func _salvage() -> void:
	var nav := _row(body, 8)
	_button(nav, "Back to forge", func(): open("craft", npc), 140.0)
	_text(body, "Take apart a spare weapon, armor piece, or accessory for materials. The item is consumed; worn gear and quest items stay safe.", 14, Color("f4ead4"), 510.0)
	var eligible: Array = Items.dismantle_ids(game.flags)
	if eligible.is_empty():
		_text(body, "No spare equipment to dismantle.", 15, Color("c8c0e0"), 510.0)
		return
	if selected not in eligible:
		selected = ""
	for key in _paged(eligible):
		var id: String = key
		var row := _row(body, 8)
		_slot(row, id, Items.count(game.flags, id), func(): selected = id)
		_text(row, Items.ITEMS[id].name, 15, Items.RARITY[Items.ITEMS[id].rarity], 210.0)
		_button(row, "Preview", func(): selected = id, 100.0, selected != id)
	if selected == "":
		return
	var pick := selected
	var materials: Dictionary = Items.salvage_yield(pick)
	var finds := PackedStringArray()
	for key in materials:
		finds.append("%s ×%d" % [Items.ITEMS[key].name, materials[key]])
	hud.divider(body)
	_text(body, "Dismantling 1 %s returns %s." % [Items.ITEMS[pick].name, ", ".join(finds)], 15, Color("bfe8c0"), 510.0)
	_button(body, "Dismantle one", func(): game.town.dismantle(pick), 160.0, Items.can_dismantle(game.flags, pick))

func _journal() -> void:
	if game.navigator_controls_allowed():_button(body,"UNAA-XII | Navigation archive",func():open("unaa_archive"),290.0)
	var tabs := GridContainer.new()
	tabs.columns = 3
	tabs.add_theme_constant_override("h_separation",5)
	tabs.add_theme_constant_override("v_separation",5)
	body.add_child(tabs)
	for i in 6:
		var destination:int=i
		var label:String=["Story & Quests","Field Notes","Bestiary","Expeditions","Chronicles","Collections"][i]
		hud._nav_button(tabs,label,func():
			tab=destination
			page=0
			loot_by_item=false
			scroll_box.scroll_vertical=0
			redraw.call_deferred(),tab==destination,120.0 if hud.touch.active else 148.0)
	if tab==5:
		_collections()
		return
	if tab == 3:
		_expeditions()
		return
	if tab == 4:
		_chronicles()
		return
	if tab == 2:
		_loot_bestiary()
		return
	if tab == 1:
		if game.underroot_route_allowed():
			var field=preload("res://scripts/underroot/field_notes.gd")
			var observations:Dictionary=game.deep_progress.observations
			var discoveries:int=field.PUBLIC.filter(func(key):return observations.has(key)).size()
			var secrets:int=field.SECRETS.filter(func(key):return observations.has(key)).size()
			hud._heading(body,"Lumenwater survey %d/6 | Hidden notes %d/4" % [discoveries,secrets],17,Color("ffe08a"))
			_text(body,"Local expedition observations only. No items, XP or account entitlements.",13,Color("d7c6ab"),340.0)
			for key in field.RECORDS:
				if observations.has(key):
					_text(body,field.RECORDS[key].name+": "+field.RECORDS[key].note,14,Color("f4ead4"),340.0)
			hud.divider(body)
		var region: String = game.zone_at(game.player.global_position)
		var known:Array=game.flags.get("discovered_regions",[]).duplicate()
		if region not in known:known.append(region)
		var region_picker:=OptionButton.new()
		region_picker.custom_minimum_size=Vector2(240,48)
		region_picker.add_theme_font_size_override("font_size",16)
		region_picker.add_item("Here: "+region)
		for place in known:
			if place!=region:region_picker.add_item(str(place))
		var index:=0
		for i in region_picker.item_count:
			if region_picker.get_item_text(i)==journal_region:index=i
		region_picker.select(index)
		region_picker.item_selected.connect(func(i):
			journal_region="" if i==0 else region_picker.get_item_text(i)
			redraw.call_deferred())
		body.add_child(region_picker)
		if index>0:
			var record:Array=Lore.note(journal_region)
			hud._heading(body,journal_region,21,Color("ffd84a"))
			_text(body,record[0],17,Color("bfe8c0"),minf(520.0,hud.root.get_viewport_rect().size.x-90.0))
			_text(body,record[1],16,Color("f4ead4"),minf(520.0,hud.root.get_viewport_rect().size.x-90.0))
			_text(body,"Archived field notes • visit the region for local services and current events.",14,Color("c8c0e0"),minf(520.0,hud.root.get_viewport_rect().size.x-90.0))
			return
		var book_band: PanelContainer = hud._panel(13, "parchment")
		var title_row := _row(book_band, 8)
		var tab_icon: TextureRect = hud.picture("journal", 34)
		tab_icon.texture = hud._art("journal", "nav")
		title_row.add_child(tab_icon)
		hud._ink(hud._heading(title_row, "FIELD JOURNAL  /  " + region.to_upper(), 18), Color("36513a"))
		body.add_child(book_band)
		var entry: Array = Lore.note(region)
		hud._heading(body, region, 19, Color("ffd84a"))
		_text(body, entry[0], 16, Color("bfe8c0"), 520.0)
		_text(body, entry[1], 15, Color("f4ead4"), 520.0)
		_text(body, "Evidence is recorded as discovered; contradictory accounts are not settled history.", 12, Color("bdadce"), 520.0)
		var song: int = Lore.resonance(game.flags, region)
		_text(body, "Local resonance: %d/100 · %s" % [song, Lore.resonance_state(song)], 14, Color("bfe8c0"))
		for id in Heritage.for_region(region):
			var state: String = Heritage.site_state(game.flags, id)
			_text(body, "%s — %s" % [Heritage.SITES[id].name, state], 14, Color("bfe8c0"), 520.0)
			if state == "Restored":
				_text(body, Community.description(game.flags, id), 13, Color("f4ead4"), 520.0)
		if region == "Cloudgrove":
			var echoes: Array = SkySecrets.discovered(game.flags)
			hud.divider(body)
			hud._heading(body, "Sky Echoes  %d/%d" % [echoes.size(), SkySecrets.SITES.size()], 18, Color("ffd84a"))
			_text(body, "Search the five sky districts for small glowing records. Accounts may contradict each other.", 13, Color("c8c0e0"), 520.0)
			for id in echoes:
				_text(body, "Recovered testimony: " + SkySecrets.SITES[id].name, 15, Color("bfe8c0"), 520.0)
				_text(body, SkySecrets.SITES[id].record, 13, Color("f4ead4"), 520.0)
		if region == "Reedmarsh" and WorldMoments.marsh_record_claimed(game.flags):
			hud.divider(body)
			hud._heading(body, WorldMoments.MARSH_RECORD.name, 18, Color("a8eac9"))
			_text(body, WorldMoments.MARSH_RECORD.record, 13, Color("f4ead4"), 520.0)
			if WorldMoments.marsh_reply_claimed(game.flags):
				hud._heading(body, WorldMoments.MARSH_REPLY.name, 17, Color("e6bb91"))
				_text(body, WorldMoments.MARSH_REPLY.record, 13, Color("f4ead4"), 520.0)
				if WorldMoments.crossing_checked(game.flags):
					_text(body, WorldMoments.MARSH_CROSSING.name + ": " + WorldMoments.MARSH_CROSSING.record, 13, Color("b9d8f2"), 520.0)
					_text(body, "Safe Passage Care: %d/3 repairs (1 Bark + 1 Mist each). Optional, never expires." % WorldMoments.marsh_care_count(game.flags), 14, Color("a8eac9"), 520.0)
		for region_id in WorldMoments.TRAILS:
			var trail: Dictionary = WorldMoments.TRAILS[region_id]
			if region != trail.zone:
				continue
			var found_count: int = WorldMoments.clue_count(game.flags, region_id)
			hud.divider(body)
			hud._heading(body, "%s  %d/%d" % [trail.title, found_count, trail.steps.size()], 18, Color("ffd84a"))
			_text(body, "Follow the marked clues in order. Each record is an account, not settled history.", 13, Color("c8c0e0"), 520.0)
			for i in found_count:
				_text(body, str(trail.steps[i].name) + ": " + str(trail.steps[i].record), 13, Color("f4ead4"), 520.0)
			if WorldMoments.fieldwork_unlocked(game.flags, region_id):
				var care: Dictionary = WorldMoments.FIELDWORK[region_id]
				_text(body, "%s: %d contributions (return to the first clue site)" % [care.name, WorldMoments.fieldwork_count(game.flags, region_id)], 14, Color("a8eac9"), 520.0)
		for event_id in WorldMoments.EVENTS:
			if WorldMoments.EVENTS[event_id].zone != region:
				continue
			hud.divider(body)
			_text(body, "%s: %d gathering(s) hosted" % [WorldMoments.EVENTS[event_id].name, WorldMoments.event_count(game.flags, event_id)], 14, Color("bfe8c0"))
		var field_jobs: Array = Professions.for_region(region)
		if not field_jobs.is_empty():
			hud.divider(body)
			hud._heading(body, "Local Field Professions", 18, Color("ffd84a"))
			_text(body, "Optional craft and gathering pilots use actual inventory supplies. No daily timer or repeatable free reward.", 13, Color("c8c0e0"), 520.0)
			for job_id in field_jobs:
				var work: Dictionary = Professions.action_for(job_id)
				var materials := PackedStringArray()
				for material in work.cost:
					materials.append("%s %s" % [work.cost[material], Items.ITEMS[material].name])
				var rank_id: String = work.get("parent", job_id)
				var progress: String = Professions.rank(game.flags, rank_id)
				if not Professions.unlocked(game.flags, job_id):
					progress = "Unlock at %d %s practices" % [Professions.SPECIALTY_THRESHOLD, rank_id]
				_text(body, "%s  |  %s  |  Completed %d\n%s  |  Cost: %s" % [work.name, progress, Professions.count(game.flags, job_id), work.note, ", ".join(materials)], 13, Color("bfe8c0"), 520.0)
				_button(body, "Practice " + str(job_id).capitalize(), practice_profession.bind(job_id), 260.0, Professions.can_do(game.flags, region, job_id))
		hud.divider(body)
		hud._heading(body, "Oral Histories", 18, Color("ffd84a"))
		for id in game.flags.testimonies:
			var account: Array = Lore.voice(id)
			if not account.is_empty():
				_text(body, account[0] + ": " + account[1], 13, Color("f4ead4"), 520.0)
		hud.divider(body)
		var recovered_accounts: Array[Dictionary] = StoryConvergence.notes(game.flags)
		if not recovered_accounts.is_empty():
			hud.divider(body)
			hud._heading(body, "Converging Accounts", 18, Color("ffd84a"))
			_text(body, StoryConvergence.introduction(), 14, Color("e8d7bf"), 520.0)
			for account in recovered_accounts:
				_text(body, "%s  (%d/%d recovered)" % [account.title, account.found, account.total], 15, Color("bfe8c0"), 520.0)
				for record in account.observations:
					_text(body, str(record.name) + ": " + str(record.record), 13, Color("f4ead4"), 520.0)
		if M24.unlocked(game.flags):
			hud.divider(body)
			hud._heading(body, "Chimecross Finale: A Crossing That Holds", 18, Color("ffd84a"))
			if M24.complete(game.flags):
				_text(body, M24.ending(game.flags), 14, Color("f4ead4"), 520.0)
			else:
				_text(body, "Mina's lantern crossing is in danger. Complete the final two local commissions; evidence from other regions is optional.", 14, Color("f4ead4"), 520.0)
		hud._heading(body, "The Bellkeeper's Primer", 18, Color("ffd84a"))
		_text(body, "We were taught that the Great Tree holds our world, and the Bell gives its passing ages a rhythm. Yet even our elders disagree about what came before. A repaired bell can help a village without answering every question about the Great Bell.", 15, Color("f4ead4"), 520.0)
		_text(body, "Different places keep different stories. Ask, listen, and leave room for what you do not yet know.", 14, Color("c8c0e0"), 520.0)
		return
	var story: Array = game.quest_info()
	var chapter:PanelContainer=hud._panel(12,"parchment")
	body.add_child(chapter)
	var chapter_copy:=_col(chapter,0.0,6)
	FieldJournalUI.plaque(chapter_copy,"MAIN QUEST",hud.title_font,FieldJournalUI.MOSS)
	hud._heading(chapter_copy,story[0],21,Color("ffd84a"))
	_text(chapter_copy,story[1],16,Color("f4ead4"),minf(480.0,hud.root.get_viewport_rect().size.x-120.0))
	_button(chapter_copy,"View on atlas",func():hud.open_menu("map"),180.0)
	hud.divider(body)
	hud._heading(body, "Tasks", 18, Color("ffd84a"))
	var active: Array = game.town.active_quests()
	if active.is_empty():
		_text(body, "No quests yet. Look for a ! over townsfolk: gold for the main story, silver-green for side asks.", 14, Color("c8c0e0"))
	var filters:=_row(body,5)
	for entry in [["all","All"],["active","In progress"],["ready","Ready to turn in"]]:
		var dest:String=entry[0]
		hud._nav_button(filters,entry[1],func():journal_filter=dest;redraw.call_deferred(),journal_filter==dest,108.0)
	var matching:=0
	for q in active:
		var ready:bool=game.town.can_finish(q)
		if journal_filter=="ready" and not ready or journal_filter=="active" and ready:continue
		matching+=1
		var who: String = "the Notice Board" if q == "bounty" else Items.NPCS[Items.QUESTS[q].giver].name
		var card:PanelContainer=hud._panel(8,"parchment")
		body.add_child(card)
		var copy:=_col(card,0.0,4)
		hud._heading(copy,game.town.quest_data(q).name,17)
		var kind: String = "Main quest" if q in load("res://scripts/story_chain.gd").MAIN_QUESTS else "Side quest"
		_text(copy,kind+" • "+("Ready to turn in • "+who if ready else "In progress"),14,Color("8ae89a") if ready else Color("ffd84a"))
		_text(copy,game.town.objective(q),15,Color("f4ead4"),minf(480.0,hud.root.get_viewport_rect().size.x-120.0))
	if matching==0 and not active.is_empty():
		_text(body,"No quests match this filter.",15)
	# Kindness errands: the resident ask chains, gathered read-only
	# from flags.chests by journal_waymarks.gd (wave 18). Accepted
	# errands finally have an objective line in the journal.
	hud.divider(body)
	hud._heading(body, "Side Quests", 18, Color("ffd84a"))
	var nine: String = load("res://scripts/side_nine_days.gd").journal_line(game.flags)
	if nine != "":
		_text(body, "The Nine Days (Lebellia) - " + nine, 15, Color("f4ead4"), minf(480.0, hud.root.get_viewport_rect().size.x - 120.0))
	var tree_line: String = load("res://scripts/treehouse.gd").journal_line(game.flags)
	if tree_line != "":
		_text(body, tree_line, 15, Color("f4ead4"), minf(480.0, hud.root.get_viewport_rect().size.x - 120.0))
	for tale in load("res://scripts/side_tales.gd").journal_lines(game.flags):
		_text(body, tale, 15, Color("f4ead4"), minf(480.0, hud.root.get_viewport_rect().size.x - 120.0))
	hud._heading(body, "Kindness Errands on the Road", 16, Color("ffd84a"))
	var waymarks: Dictionary = JournalWaymarks.summary(game.flags)
	_text(body, "%s\nCarried home %d/%d · in hand %d · ready to report %d" % [waymarks.headline, waymarks.complete, waymarks.total, waymarks.seeking, waymarks.ready], 14, Color("bfe8c0"), 520.0)
	var errands: Array = JournalWaymarks.active(game.flags)
	for i in mini(errands.size(), 12):
		var errand: Dictionary = errands[i]
		var card2:PanelContainer=hud._panel(8,"parchment")
		body.add_child(card2)
		var copy2:=_col(card2,0.0,4)
		hud._heading(copy2,errand.name,17)
		_text(copy2,("Ready to report back • "+errand.giver+" · "+errand.label) if errand.state=="ready" else ("Carrying a kindness • "+errand.giver+" → "+errand.target+" · "+errand.label),14,Color("8ae89a") if errand.state=="ready" else Color("ffd84a"))
		_text(copy2,errand.next_step,15,Color("f4ead4"),minf(480.0,hud.root.get_viewport_rect().size.x-120.0))
	if errands.size()>12:
		_text(body,"…and %d more kindness(es) in your pocket." % (errands.size()-12),14,Color("c8c0e0"))
	var waiting: Array = JournalWaymarks.offers(game.flags)
	if not waiting.is_empty():
		var doors := PackedStringArray()
		for i in mini(waiting.size(), 6):
			doors.append("%s (%s)" % [waiting[i].giver, waiting[i].label])
		_text(body,"Waiting to ask: %s%s" % [", ".join(doors), " …and %d more door(s)." % (waiting.size()-6) if waiting.size()>6 else ""],13,Color("c8c0e0"),520.0)
	hud.divider(body)
	var done: int = game.flags.quests.values().filter(func(v): return v.get("done", false)).size()
	_text(body, "Quests finished %d/%d      Bounties %d\nChorlings %d/%d      Murmurs %d/%d      Bells %d/%d" % [done, Items.QUESTS.size(), game.flags.bounty,
		game.flags.chorlings.size(), Data.CHORLINGS.size(), game.flags.murmurs.size(), Data.MURMURS.size(), game.flags.bells_restored.size(), Data.GUARDIANS.size()], 14, Color("bfe8c0"))

func _at_home() -> bool:
	var pos: Vector3 = game.player.global_position
	return Interiors.at(pos) == "bellkeeper_cottage" or pos.distance_to(Interiors.LIST.bellkeeper_cottage.door) < 2.5
func _journey_action(action: Callable) -> void:
	if not game.player.alive or game.in_combat() or game.dungeon.inside():
		game._deny("Finish combat before changing your journey")
		return
	var before: Dictionary = {"coins":game.flags.coins,"bag":game.flags.bag.duplicate(true),"renaissance":game.flags.get("renaissance",{}).duplicate(true)}
	if action.call():
		if game.save_game():
			game.sfx.play("quest")
		else:
			game.flags.coins = before.coins
			game.flags.bag = before.bag
			game.flags.renaissance = before.renaissance
			game.world.room_stream.refresh_home()
			game._deny("Save failed; changes rolled back")
	else:
		game._deny("Requirements not met")
func _home() -> void:
	_text(body, "Private solo cottage in Chimecross. Furnishings persist with your journey.", 14, Color("c8c0e0"), 340.0)
	if not Renaissance.home_owned(game.flags):
		_button(body, "Purchase deed ? 300 Chimes", func(): _journey_action(func(): return _at_home() and Renaissance.buy_home(game.flags)), 300.0, game.flags.coins >= Renaissance.HOME_PRICE)
		return
	_text(body, "Deed owned. Enter through the cottage door; use the furnishing bench.", 14, Color("bfe8c0"), 340.0)
	var shown: Array = Renaissance.FURNISHINGS.keys()
	shown.append_array(Renaissance.GIFTS.keys().filter(func(g): return Renaissance.gift_earned(game.flags, g)))
	for id in shown:
		var gift: bool = Renaissance.GIFTS.has(id)
		var d: Dictionary = Renaissance.GIFTS[id] if gift else Renaissance.FURNISHINGS[id]
		var installed: bool = id in Renaissance.furnishings(game.flags)
		var placed:bool=id in Renaissance.placed(game.flags)
		_text(body, "%s ? a gift from %s" % [d.name,d.quest] if gift else "%s ? %d Chimes + %d %s" % [d.name,d.cost,d.qty,Items.ITEMS[d.item].name], 14, Color("ffe08a"),340.0)
		if installed:
			var actions:=_row(body,5)
			var inside:bool=Interiors.at(game.player.global_position)=="bellkeeper_cottage"
			_button(actions,"Store" if placed else "Place",func():_journey_action(func():
				if Interiors.at(game.player.global_position)!="bellkeeper_cottage" or not Renaissance.set_placed(game.flags,id,not placed):return false
				game.world.room_stream.refresh_home()
				return true),125.0,inside)
			_button(actions,"Move",func():_journey_action(func():
				if Interiors.at(game.player.global_position)!="bellkeeper_cottage" or not Renaissance.move_furniture(game.flags,id):return false
				game.world.room_stream.refresh_home()
				return true),125.0,inside and placed)
			continue
		_button(body, "Install", func(): _journey_action(func():
			if Interiors.at(game.player.global_position) != "bellkeeper_cottage" or not Renaissance.furnish(game.flags,id):
				return false
			game.world.room_stream.refresh_home()
			return true), 150.0, Interiors.at(game.player.global_position) == "bellkeeper_cottage" and not installed and (gift or (game.flags.coins >= d.cost and Items.count(game.flags,d.item) >= d.qty)))
func _expeditions() -> void:
	if game.exterior_services_allowed():
		var services=preload("res://scripts/underroot/exterior_services.gd")
		if game.plains_watch_enabled():
			var watch=preload("res://scripts/underroot/plains_watch.gd")
			var cleared:Array=watch.cleared(game.flags)
			hud._heading(body,"GREAT PLAINS WATCH DUTIES",18,Color("ffe08a"))
			_text(body,"%d/3 cleared • Optional off-road encounters; never required for the main story." % cleared.size(),14,Color("f4ead4"),340.0)
			for id in watch.IDS:
				var row:Dictionary=watch.profile(id)
				_text(body,("Done: " if id in cleared else "Watch: ")+row.name+" • Lv"+str(row.level),16,Color("bfe8c0") if id in cleared else Color("ffe08a"),340.0)
				_text(body,row.zone+" | "+str(row.rule)+" First clear: "+row.material_name+", %d Chimes, %d XP." % [watch.COINS[id],watch.XP[id]],14,Color("f4ead4"),340.0)
			var road=preload("res://scripts/underroot/plains_roadwork.gd")
			for id in road.SITES:
				var s:int=road.stage(game.flags,id)
				_text(body,("Outer Watch" if id==road.F.ID else "Windgrass")+" inspection: %d/4 — " % s+road.task(game.flags,id),14,Color("f4ead4"),280.0)
			_text(body,"Visit the road service bench for once-only watch-material gear recipes.",14,Color("d7c6ab"),280.0)
			hud.divider(body)
		hud._heading(body,"REGIONAL COMMISSIONS",18,Color("bfe8c0"))
		_text(body,"Optional regional commissions award local XP at circuit completion; they never gate the original campaign.",14,Color("d7c6ab"),290.0)
		for id in services.ids():
			var title:String=services.spec(id).title
			hud._heading(body,title,16,Color("ffe08a"))
			if services.eligible(game.flags,id):
				var duty:Dictionary=services.row(game.flags,id)
				_text(body,"%s | %d completed" % [services.rank(int(duty.completed)),int(duty.completed)],14,Color("bfe8c0"),290.0)
				_text(body,("Next: "+str(services.next_site(game.flags,id).name)) if duty.stage>0 else "Visit the commission desk. "+("Both provision offers available." if duty.completed>0 else "Finish one commission for expanded provisions."),14,Color("d7c6ab"),290.0)
			else:_text(body,"Unlock by completing the regional story.",14,Color("d7c6ab"),290.0)
		hud.divider(body)
	if game.underroot_charter_preview():
		var plains=preload("res://scripts/underroot/great_plains_story.gd")
		if preload("res://scripts/underroot/campaign_completion.gd").complete(game.flags):
			hud._heading(body,"WORLD TREE SAGA — COMPLETE",19,Color("bfe8c0"))
			_text(body,"The Great Plains route is surveyed, the watch posts are connected, and the World Tree Saga is complete. Continue exploring or venture into the Outer Realms.",14,Color("f4ead4"),340.0)
			_button(body,"Read ending & credits",func():open("campaign_epilogue"),260.0)
			hud.divider(body)
		elif plains.eligible(game.flags):
			hud._heading(body,"WORLD TREE SAGA — FINAL CHAPTER",17,Color("ffe08a"))
			var chapter=preload("res://scripts/underroot/plains_chapter.gd")
			var recorded:Array=chapter.records(game.flags)
			_text(body,"The Great Plains — %d/7 story reports" % recorded.size(),16,Color("ffe08a"),340.0)
			for id in chapter.F.ORDER+chapter.W.ORDER:
				_text(body,("Done: " if id in recorded else "Next: " if id==chapter.next_id(game.flags) else "Later: ")+chapter.task(id),14,Color("bfe8c0") if id in recorded else Color("f4ead4"),340.0)
			_text(body,"Regional commissions are optional. Finish the lantern-road survey to conclude the main story.",14,Color("d7c6ab"),340.0)
			hud.divider(body)
		elif Lebellia.Story.M24.complete(game.flags):
			hud._heading(body,"WORLD TREE SAGA — NEXT CHAPTER",17,Color("ffe08a"))
			var chain:GDScript=load("res://scripts/story_chain.gd")
			_text(body,(("Accept the survey charter at Northwatch. Your story continues below the Tree." if chain.underroot_open(game.flags) else chain.city_line(game.flags)) if chain.lebellia_open(game.flags) else chain.next_line(game.flags)),14,Color("f4ead4"),340.0)
			hud.divider(body)
		hud._heading(body,"UNDERROOT - SURVEY CHARTER",17,Color("ffe08a"))
		var charter_state:=preload("res://scripts/underroot/charter.gd").state(game.flags)
		_text(body,("Charter accepted. Enter via Northwatch; return through the Landing west gate." if game.underroot_route_allowed() else "Charter accepted. Await the survey route opening.") if charter_state=="accepted" else "Speak to Scout Mica after the crossing and three testimonies.",14,Color("bfe8c0"),340.0)
		if game.underroot_route_allowed():
			var catalog=preload("res://scripts/underroot/deep_catalog.gd")
			var life=preload("res://scripts/underroot/refuge_life.gd")
			hud._heading(body,"Accord expedition %d/8" % game.deep_progress.main_beats(game.unaa_awake(),game.vault_stage()==4),17,Color("ffe08a"))
			for q in catalog.QUESTS:
				_text(body,("Done: " if game.deep_progress.done.has(q.id) else "Open: ")+q.name,13,Color("bfe8c0"),340.0)
			_text(body,("Done: " if game.unaa_awake() else "Open: ")+"Awaken UNAA-XII",13,Color("bfe8c0"),340.0)
			_text(body,("Done: " if game.vault_stage()==4 else "Open: ")+"Preserve the Vault transcription",13,Color("bfe8c0"),340.0)
			hud._heading(body,"Optional stewardship %d/6" % game.deep_progress.stewardship.size(),17,Color("ffe08a"))
			_text(body,"Never required for the main survey. Local expedition supplies only.",13,Color("d7c6ab"),340.0)
			for key in game.deep_progress.CARE:
				var id:String=key
				var care:Dictionary=game.deep_progress.CARE[id]
				_text(body,care.name+" | "+life.PEOPLE[care.resident].name,15,Color("ffe08a"),340.0)
				_text(body,care.text,13,Color("d7c6ab"),340.0)
				if game.deep_progress.stewardship.has(id):_text(body,"Recorded",13,Color("bfe8c0"),340.0)
				else:_button(body,"Complete "+care.name,func():game.underroot_steward(id),280.0,game.underroot_steward_allowed(id))
		hud.divider(body)
	_text(body, "Repeatable solo expeditions. Accept a contract before entering its dungeon. Complete the modified run, then return here to claim.", 14, Color("c8c0e0"), 340.0)
	var active := Renaissance.active(game.flags)
	_text(body, "Completed contracts: %d | Unique seals: %d/%d" % [int(game.flags.get("renaissance",{}).get("expeditions",0)),Renaissance.seals(game.flags).size(),Renaissance.CONTRACTS.size()], 14)
	for id in Renaissance.CONTRACTS:
		var d: Dictionary = Renaissance.CONTRACTS[id]
		hud.divider(body)
		hud._heading(body,d.name+(" | Seal earned" if id in Renaissance.seals(game.flags) else ""),16,Color("ffe08a"))
		_text(body,"%s | Level %d | %s formation | %d Chimes" % [preload("res://scripts/zones.gd").DUNGEONS[id].name,d.level,d.modifier.capitalize(),d.reward],13,Color("c8c0e0"),340.0)
		if active == id:
			if Renaissance.ready(game.flags):
				_button(body,"Claim reward",func(): _journey_action(func(): return Renaissance.claim(game.flags)),150.0)
			else:
				_text(body,"Active ? complete the modified dungeon.",13)
				_button(body,"Abandon",func(): _journey_action(func(): return Renaissance.abandon(game.flags)),150.0)
		else:
			_button(body,"Accept",func(): _journey_action(func(): return Renaissance.accept(game.flags,id,game.player.level)),150.0,active=="" and game.player.level>=d.level and (id!="siltvault" or int(game.flags.get("willowmere_journey",{}).get("phase",0))==3))
func _willow_shop()->void:
	var Fen:=preload("res://scripts/willowmere_fen.gd")
	_text(body,"Tidewatch provisions. All prices and purchases use your local save.",14,Color("c8c0e0"),320.0)
	for id in Fen.SHOP:
		var row:=_row(body,6)
		_icon_in(row,Items.ITEMS[id].icon,32)
		_text(row,Items.ITEMS[id].name,14,Color("f4ead4"),135.0)
		_button(row,"%d Chimes" % Fen.SHOP[id],func():
			if Interiors.willow_counter(game):
				Fen.transaction(game,func():return Fen.buy(game.flags,id)),115.0,game.flags.coins>=Fen.SHOP[id])
	_button(body,"Close",close,120.0)

func _sedge_shop()->void:
	var Sedge:=preload("res://scripts/willowmere_sedge.gd")
	_text(body,"Sedgewater seed kiosk provisions. All prices and purchases use your local save.",14,Color("c8c0e0"),320.0)
	for id in Sedge.SHOP:
		var row:=_row(body,6)
		_icon_in(row,Items.ITEMS[id].icon,32)
		_text(row,Items.ITEMS[id].name,14,Color("f4ead4"),135.0)
		_button(row,"%d Chimes" % Sedge.SHOP[id],func():
			if Interiors.sedge_counter(game):
				Sedge.transaction(game,func():return Sedge.buy(game.flags,id)),115.0,game.flags.coins>=Sedge.SHOP[id])
	_button(body,"Close",close,120.0)

func _local_gear_album()->void:
	var album:=preload("res://scripts/local_gear_album.gd")
	var recorded:Array=album.history(game.flags)
	var owned:Array=album.owned(game.flags)
	hud.divider(body)
	hud._heading(body,"Equipment album — local",18,Color("ffd84a"))
	_text(body,"%d/%d known gear designs • %d currently held" %[recorded.size(),album.total(),owned.size()],14,Color("bfe8c0"),420.0)
	_text(body,"Includes equipment observed in local saves, plus current holdings. Gear acquired and lost before the first checkpoint cannot be reconstructed. No shared-account gear or rewards.",13,Color("c8c0e0"),420.0)
	var search:=LineEdit.new()
	search.placeholder_text="Filter local equipment album"
	search.max_length=64
	search.custom_minimum_size=Vector2(200,44)
	body.add_child(search)
	var entries:=VBoxContainer.new()
	body.add_child(entries)
	var populate:=func(query:String):
		for child in entries.get_children():
			entries.remove_child(child)
			child.queue_free()
		var matched:=0
		for id in recorded:
			var name:String=Items.ITEMS[id].name
			if not query.strip_edges().to_lower() in name.to_lower():continue
			matched+=1
			var row:=_row(entries,6)
			_icon_in(row,Items.ITEMS[id].icon,28)
			_text(row,name+(" | Held" if id in owned else " | Recorded"),14,Color("bfe8c0"),280.0)
		_text(entries,"%d matching local designs"%matched,13,Color("c8c0e0"),340.0)
	search.text_changed.connect(populate)
	populate.call("")

func _shared_collection_rows()->void:
	if not is_instance_valid(game.shared_presence) or not game.shared_presence.uses_authoritative_movement():return
	var snapshot:Dictionary=game.shared_presence.shared_collection
	hud.divider(body)
	hud._heading(body,"Shared collection — current ownership",18,Color("ffd84a"))
	if snapshot.is_empty():
		_text(body,"Select a verified character to view shared holdings.",14,Color("c8c0e0"),420.0)
		return
	var search:=LineEdit.new()
	search.placeholder_text="Filter owned gear or companions"
	search.max_length=64
	search.custom_minimum_size=Vector2(200,44)
	body.add_child(search)
	var entries:=VBoxContainer.new()
	body.add_child(entries)
	var populate:=func(query:String):
		for child in entries.get_children():
			entries.remove_child(child)
			child.queue_free()
		var matched:=0
		for kind in ["gear","companions"]:
			for item in snapshot.get(kind,[]):
				if not item is Dictionary:continue
				var name:=str(item.get("name",item.get("id","")))
				if not query.strip_edges().to_lower() in name.to_lower():continue
				matched+=1
				_text(entries,name+" | "+str(item.get("kind","")).capitalize(),14,Color("bfe8c0"),340.0)
		_text(entries,"%d matching owned entries" % matched,13,Color("c8c0e0"),340.0)
	search.text_changed.connect(populate)
	populate.call("")

func _lebellia()->void:
	var id:=Lebellia.nearby(game.player.global_position)
	var n:=Lebellia.npc(id)
	if n.is_empty():
		_text(body,"Approach a city steward to use services.",14,Color("c8c0e0"),340.0)
		_button(body,"Close",close,120.0)
		return
	hud._heading(body,str(n.name)+" • "+str(n.role),19,Color("ffe08a"))
	_text(body,Lebellia.Story.SPEECH.get(id,"Welcome to the capital."),14,Color("f4ead4"),340.0)
	if id in ["guide","crown","archive"]:
		hud._heading(body,"THE CHARTER OF OPEN ROADS",17,Color("ffe08a"))
		_text(body,Lebellia.Story.stage(game.flags)+" • "+str(Lebellia.Story.count(game.flags))+"/3 charter testimonies",13,Color("bfe8c0"),340.0)
		_text(body,Lebellia.Story.welcome(game.flags),14,Color("f4ead4"),340.0)
		if id=="crown":_text(body,Lebellia.Story.sky(game.flags),13,Color("c8c0e0"),340.0)
		if id=="archive":
			var records:=Lebellia.Story.recovered(game.flags)
			_text(body,"Recovered regional accounts: "+str(records.size())+". Only evidence you personally found is included.",13,Color("bfe8c0"),340.0)
			_button(body,"Open collections and field journal",func():open("journal","",5),270.0)
	if id=="guild":_text(body,"Visit Charter Hall in the Guild Quarter for local civic records.",13,Color("bfe8c0"),340.0)
	if id=="archive":_text(body,"Rootsong Reading Hall has additional local records; enter through its marked door.",13,Color("bfe8c0"),340.0)
	if id in ["garden","commons"]:
		hud._heading(body,"CIVIC FESTIVAL TRAIL",17,Color("ffe08a"))
		_text(body,Lebellia.Festival.description(game.flags,Time.get_unix_time_from_system()),14,Color("bfe8c0"),340.0)
		_text(body,"Visit the three marked lantern stations in order. This is an optional local journal activity; no items, XP, or shared rewards.",13,Color("c8c0e0"),340.0)
	if id=="watch":
		hud._heading(body,"UNDERROOT • EXPEDITION BRIEFING",17,Color("ffe08a"))
		var briefing:String=Lebellia.Story.underroot_brief(game.flags)
		if game.underroot_charter_preview() and Lebellia.Story.underroot_briefing_status(game.flags).briefing_available:
			briefing="The charter testimonies and Chimecross crossing are recorded. Survey the lower roads, recover the archive and find the passage beneath the Tree."
		var story:GDScript=load("res://scripts/story_chain.gd")
		if game.underroot_charter_preview() and not story.underroot_open(game.flags):
			briefing=story.underroot_lock(game.flags)
		_text(body,briefing,14,Color("f4ead4"),340.0)
		if game.underroot_charter_preview():
			if preload("res://scripts/underroot/charter.gd").state(game.flags)=="accepted":
				_text(body,("Charter accepted. Enter via Northwatch; return through the Landing west gate." if game.underroot_route_allowed() else "Charter accepted. Await the survey route opening."),14,Color("bfe8c0"),340.0)
				if game.underroot_route_allowed():
					_text(body,"Optional field advice: follow the lit lanterns and named gates; no torch or light consumable is required. Rest and resupply at Rootside Refuge. Return through the west gate at the Landing. This survey is solo; no party required. Enter now or close to read later.",18 if hud.access_readable else 14,Color("d7c6ab"),340.0)
					_button(body,"Enter the Underroot",func():game.underroot_route("underroot_landing"),280.0,true)
			else:
				_button(body,"Accept survey charter",func():game.accept_underroot_charter(),240.0,game.underroot_charter_available())
	if id=="guide":
		var atlas:=TextureRect.new()
		atlas.texture=load("res://art/living_world/lebellia_town.png")
		atlas.custom_minimum_size=Vector2(320,288)
		atlas.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		atlas.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		body.add_child(atlas)
	if id in ["guide","garden","gate"]:
		var cal:Dictionary=game.shared_presence.lebellia_calendar if is_instance_valid(game.shared_presence) else {}
		if not cal.is_empty():
			var festival:Dictionary=cal.get("festival",{})
			var caravan:Dictionary=cal.get("caravan",{})
			_text(body,"Shared calendar • "+str(festival.get("name",""))+" • Next: "+str(festival.get("next_name","")),14,Color("ffe08a"),340.0)
			_text(body,"Lantern Caravan: "+str(caravan.get("from","")).capitalize()+" to "+str(caravan.get("to","")).capitalize()+" • "+str(caravan.get("phase","")).capitalize()+". Existing regional routes remain open.",13,Color("bfe8c0"),340.0)
			_text(body,"Colossus notice: encounter preview, not yet playable.",13,Color("c8c0e0"),340.0)
		else:_text(body,"Local seasonal display; shared calendar unavailable.",13,Color("c8c0e0"),340.0)
	if id=="gate":
		_text(body,"Wayfarer routes respect discovery and level requirements. Return to Chimecross is free.",13,Color("c8c0e0"),340.0)
		for destination in Lebellia.route_names(game):
			var fee:int=0 if destination in ["Chimecross","Willowmere"] else (Lebellia.Cloud.FEE if destination=="Cloudgrove" else game.ferry_fee(destination))
			_button(body,str(destination)+" • "+("Free" if fee==0 else "%d Chimes" % fee),func():
				if Lebellia.travel(game,destination):close(),270.0,game.flags.coins>=fee)
	elif id=="market" or id=="artisan" or id=="guild":
		var presence:Node=game.shared_presence
		var verified:bool=is_instance_valid(presence) and presence.uses_authoritative_movement() and not presence.awaiting_character
		if id=="market" and verified and presence.economy_enabled:
			_button(body,"Shared Field Satchel",func():close();presence._attach_economy();presence.economy_ui.tabs.select(1);presence.economy_ui.show_panel(),250.0)
		if id=="market" and verified and presence.marketplace_enabled:
			_button(body,"Player marketplace",func():close();presence._attach_economy();presence.economy_ui.tabs.select(4);presence.economy_ui.show_panel();presence.economy_ui._render(),250.0)
		if id=="artisan" and verified and presence.economy_enabled:
			_button(body,"Shared crafting recipes",func():close();presence._attach_economy();presence.economy_ui.tabs.select(2);presence.economy_ui.show_panel(),250.0)
		if id=="guild" and verified and presence.social_enabled:
			_button(body,"Shared guild services",func():close();presence._attach_social();presence.social_ui.show_panel(),250.0)
		_text(body,"Local travel and journal are available. Shared services require a compatible verified server; merchant and crafting restrictions remain in force.",13,Color("c8c0e0"),340.0)
	elif id=="guide":
		for d in Lebellia.layout().get("districts",[]):
			_text(body,str(d.name)+" • "+str(d.desc),14,Color("bfe8c0"),340.0)
	_button(body,"Close",close,120.0)

func _collections()->void:
	hud._heading(body,"Living World Ledger",19,Color("ffe08a"))
	_text(body,"Season: "+LivingWorld.season(Time.get_unix_time_from_system())+" | Local collections and settlement reputation",14,Color("c8c0e0"),420.0)
	for site in Community.WORKS:
		_text(body,"%s | Works %d/3 | %s (%d/15)" % [Community.WORKS[site].name,Community.tier(game.flags,site),LivingWorld.rank(game.flags,site),LivingWorld.renown(game.flags,site)],14,Color("bfe8c0"),420.0)
	_text(body,"Bramble goodwill discount: %d%%" % LivingWorld.merchant_discount(game.flags,"bramble"),14,Color("ffe08a"),420.0)
	hud.divider(body)
	_text(body,"Heritage restored: %d/%d | Expedition seals: %d/%d" % [Renaissance.restored_count(game.flags),Heritage.SITES.size(),Renaissance.seals(game.flags).size(),Renaissance.CONTRACTS.size()],14,Color("bfe8c0"),420.0)
	hud._heading(body,"Field discoveries",18,Color("ffd84a"))
	var discovered_count:=0
	for site in Heritage.SITES:
		var status:=Heritage.site_state(game.flags,site)
		if status!="Unknown":
			discovered_count+=1
			_text(body,Heritage.SITES[site].name+" | "+status,14,Color("bfe8c0"),420.0)
	_text(body,"%d/%d heritage sites discovered. Explore the regional paths and inspect old landmarks; undiscovered names remain hidden." % [discovered_count,Heritage.SITES.size()],13,Color("c8c0e0"),420.0)
	hud._heading(body,"Optional mysteries (local)",18,Color("ffd84a"))
	for id in LivingWorld.SECRETS:
		if not LivingWorld.secret_visible(game.flags,id):continue
		var secret:Dictionary=LivingWorld.SECRETS[id]
		_text(body,secret.name+(" | Recorded" if LivingWorld.secret_solved(game.flags,id) else " | Unsolved"),14,Color("ffe08a"),420.0)
		if LivingWorld.secret_solved(game.flags,id):continue
		_text(body,secret.question,14,Color("f4ead4"),420.0)
		_text(body,"Hint: "+secret.hint,13,Color("c8c0e0"),420.0)
		if not game.secret_available(id):
			_text(body,"Return to "+str(secret.location)+" in solo play to answer.",13,Color("c8c0e0"),420.0)
		for answer in secret.answers:
			_button(body,secret.answers[answer],func():game.answer_secret(id,answer),220.0,game.secret_available(id))
	hud._heading(body,"Lebellia festival album (local)",18,Color("ffd84a"))
	_text(body,Lebellia.Festival.description(game.flags,Time.get_unix_time_from_system()),14,Color("bfe8c0"),420.0)
	_text(body,"%d/4 seasonal traditions recorded" % Lebellia.Festival.completed(game.flags),13,Color("c8c0e0"),420.0)
	for i in 4:
		if Lebellia.Festival.record(game.flags,i).get("completed",false):_text(body,Lebellia.Festival.NAMES[i]+" | Commemorated",14,Color("ffe08a"),420.0)
	hud._heading(body,"Chorling collection",18,Color("ffd84a"))
	for id in Data.CHORLINGS:
		if id not in game.flags.chorlings:
			continue
		var status:="Awakened" if LivingWorld.evolved(game.flags,id) else ChorlingProfiles.rank(game.flags,id)
		_text(body,ChorlingProfiles.display_name(game.flags,id)+" | "+status,14,Color("bfe8c0"),420.0)
	var known_count:=0
	for id in Data.CHORLINGS:
		if id in game.flags.chorlings:
			known_count+=1
	_text(body,"%d/%d companions befriended" % [known_count,Data.CHORLINGS.size()],13,Color("c8c0e0"),420.0)
	_text(body,"Oath trial: "+(Renaissance.oath_trial(game.flags).get("title","") if Renaissance.trial_completed(game.flags) else "Not completed"),14,Color("c8c0e0"),420.0)
	_local_gear_album()
	_shared_collection_rows()

func _chronicles() -> void:
	var Willow := preload("res://scripts/willowmere.gd")
	hud._heading(body,"Willowmere - Reedgate",19,Color("ffd84a"))
	_text(body,"Visit the Chimecross ferry once the lantern crossing holds. Read the three records to learn the shellwrights' history. Your journey always reloads at the return dock.",13,Color("c8c0e0"),340.0)
	for id in Willow.SITES:
		_text(body,Willow.SITES[id].name + (" - recorded" if id in game.flags.inspected_sites else " - undiscovered"),13,Color("bfe8c0"),340.0)
	hud._heading(body,"Lilyglass Fen - The Listening Waters",17,Color("ffe08a"))
	_text(body,preload("res://scripts/willowmere_fen.gd").objective(game.flags),14,Color("bfe8c0"),340.0)
	_text(body,"Take the northern skiff at Reedgate. Local patrol rewards never affect shared accounts.",13,Color("c8c0e0"),340.0)
	hud._heading(body,"Lantern Vigil",17,Color("ffe08a"))
	_text(body,"Lantern Keeper - earned" if game.flags.get("willow_festival",false) else "After Listening Waters, offer two Rainwick Thread and one Lantern Amber at Reedgate's southern plaza.",14,Color("bfe8c0"),340.0)
	hud._heading(body,"Heritage journeys",17,Color("ffe08a"))
	_text(body,"Heritage testimony earned" if game.flags.get("willow_heritage",false) else "Complete Lantern Vigil and Siltbound Vault, then revisit the shrine of your chosen testimony for a legacy reward.",13,Color("bfe8c0"),340.0)
	_text(body,"Frog: playable. Turtle and owl: future playable species; these records track story readiness, not character unlocks.",13,Color("c8c0e0"),340.0)
	_text(body,"Turtle heritage: " + ("story-ready" if Willow.complete(game.flags) else "record all three Willowmere testimonies"),13,Color("bfe8c0"),340.0)
	_text(body,"Owl heritage: " + ("story-ready" if game.flags.sky!="" and game.flags.sky_rep>=300 else "resolve Cloudgrove's oath and reach 300 reputation"),13,Color("bfe8c0"),340.0)
	hud.divider(body)
	hud._heading(body,"The Three Testimonies",19,Color("ffd84a"))
	_text(body,"Elder Wren asks you to witness three branches of the Tree. Reedmarsh remembers the flood; Emberdeep guards the embers; Cloudgrove listens to the wind. Find all three before choosing which oath to carry.",14,Color("c8c0e0"),340.0)
	for region in Renaissance.STORY_REGIONS:
		_text(body,("%s ? witnessed" if region in game.flags.discovered_regions else "%s ? undiscovered") % region,14,Color("bfe8c0"))
	var choice: String = game.flags.get("renaissance",{}).get("pledge","")
	if choice != "":
		_text(body,"Oath of the Keepers: preserve what survives." if choice=="keepers" else "Oath of the Wayfarers: carry the song beyond known shores.",15,Color("ffe08a"),340.0)
	else:
		for id in ["keepers","wayfarers"]:
			_button(body,"Pledge to the "+id.capitalize(),func(): _journey_action(func(): return Renaissance.pledge(game.flags,id)),260.0,Renaissance.story_count(game.flags)==3)
	hud.divider(body)
	hud._heading(body,"The Legacy of the Oath",19,Color("ffd84a"))
	_text(body,"Restore all five ancient landmarks and claim all four distinct modified expeditions. Your oath determines a legendary Rootborn reward.",14,Color("c8c0e0"),340.0)
	_text(body,"Landmarks restored: %d/%d | Expedition seals: %d/%d" % [Renaissance.restored_count(game.flags),Heritage.SITES.size(),Renaissance.seals(game.flags).size(),Renaissance.CONTRACTS.size()],14,Color("bfe8c0"),340.0)
	for site in Heritage.SITES:
		_text(body,Heritage.SITES[site].name+(" | Restored" if site in game.flags.restored_sites else " | Unrestored"),13,Color("c8c0e0"),340.0)
	var reward := Renaissance.legacy_reward(game.flags)
	if reward != "":
		_text(body,"Oath reward: "+Items.ITEMS[reward].name,15,Color("ffe08a"),340.0)
		if Renaissance.legacy_claimed(game.flags):
			_text(body,"Legacy fulfilled — reward claimed.",14,Color("bfe8c0"),340.0)
		else:
			_button(body,"Claim legendary relic",func(): _journey_action(func(): return Renaissance.claim_legacy(game.flags)),260.0,Renaissance.can_claim_legacy(game.flags))
	else:
		_text(body,"Keepers: Rootborn Bell. Wayfarers: Rootborn Heart.",14,Color("c8c0e0"),340.0)
	var trial:=Renaissance.oath_trial(game.flags)
	if not trial.is_empty():
		hud.divider(body)
		hud._heading(body,trial.name,19,Color("ffd84a"))
		_text(body,"Optional solo Unrung Deep trial: all six floors, different formations and guardian warnings. Level 44. Earn a one-time title and 600 Chimes.",14,Color("c8c0e0"),340.0)
		if Renaissance.trial_completed(game.flags):
			_text(body,"Title earned: "+trial.title,15,Color("bfe8c0"),340.0)
		else:
			_text(body,"Approach the Unrung Deep entrance, abandon or claim other contracts, then begin here. Leaving early does not count.",13,Color("c8c0e0"),340.0)
			_button(body,"Begin oath trial",func():
				if game.dungeon.enter("deep",true):close(),260.0,Renaissance.can_trial(game.flags,game.player.level) and game.dungeon.door_here()=="deep" and not game.dungeon.inside())
func _loot_bestiary() -> void:
	hud._heading(body, "Monster Drop Guide", 19, Color("ffd84a"))
	_text(body, "Solo world loot rules. Shared-world rewards are separate. Gear tiers: 1 below Lv18, 2 at Lv18, 3 at Lv30, 4 at Lv42.", 13, Color("c8c0e0"), 340.0)
	var views := _row(body, 6)
	_button(views, "By monster", func(): loot_by_item = false; page = 0, 140.0, loot_by_item)
	_button(views, "By item", func(): loot_by_item = true; page = 0, 140.0, not loot_by_item)
	if loot_by_item:
		_loot_item_index()
		return
	var kinds: Array = Data.ENEMIES.keys()
	var pages := ceili(kinds.size() / 6.0)
	page = clampi(page, 0, pages - 1)
	var nav := _row(body, 6)
	_button(nav, "Previous", func(): page -= 1, 100.0, page > 0)
	_text(nav, "%d / %d" % [page + 1, pages], 14)
	_button(nav, "Next", func(): page += 1, 100.0, page + 1 < pages)
	for i in range(page * 6, mini((page + 1) * 6, kinds.size())):
		var kind: String = kinds[i]
		hud.divider(body)
		hud._heading(body, Data.ENEMIES[kind].name, 16, Color("ffe08a"))
		_text(body, "Personal encounters defeated: %d" % Renaissance.kills(game.flags,kind), 13, Color("c8c0e0"), 340.0)
		var habitats := LootGuide.habitats(kind, game.enemies)
		if not habitats.is_empty():
			_text(body, "Habitats: " + ", ".join(habitats), 13, Color("c8c0e0"), 340.0)
		_text(body, "Weakness: " + str(Data.ELEMENT_NAMES.get(Data.ENEMIES[kind].weak, Data.ENEMIES[kind].weak)), 13, Color("c8c0e0"), 340.0)
		_text(body, LootGuide.summary(kind), 13, Color("bfe8c0"), 340.0)

func _loot_item_index() -> void:
	var ids: Array = LootGuide.material_ids()
	var pages := ceili(ids.size() / 6.0)
	page = clampi(page, 0, pages - 1)
	var nav := _row(body, 6)
	_button(nav, "Previous", func(): page -= 1, 100.0, page > 0)
	_text(nav, "%d / %d" % [page + 1, pages], 14)
	_button(nav, "Next", func(): page += 1, 100.0, page + 1 < pages)
	for i in range(page * 6, mini((page + 1) * 6, ids.size())):
		var id: String = ids[i]
		hud.divider(body)
		var line := _row(body, 6)
		_icon_in(line, Items.ITEMS[id].icon, 32.0)
		hud._heading(line, Items.ITEMS[id].name, 16, Color("ffe08a"))
		_text(body, "\n".join(LootGuide.sources(id)), 13, Color("bfe8c0"), 340.0)
	_text(body, "Gear: guardians always roll gear; Discords have a 6% gear roll. Eligible item depends on level, weapon, armour and ownership.", 13, Color("c8c0e0"), 340.0)

func practice_profession(id: String) -> void:
	var region: String = game.zone_at(game.player.global_position)
	var old:Dictionary=game.flags.duplicate(true)
	if Professions.perform(game.flags, region, id):
		if not game.save_game():
			game.flags=old
			game._deny("Could not save profession progress")
			return
		game.hud.banner("Field profession", "%s practiced (%d)" % [Professions.action_for(id).name, Professions.count(game.flags, id)])

func wear(part: String, id: String) -> void:
	var old:Dictionary=game.flags.look.duplicate(true)
	game.flags.look[part]=id
	_wore(old)

func plain_look() -> void:
	var old:Dictionary=game.flags.look.duplicate(true)
	game.flags.look={}
	_wore(old)

const WardrobeUnlocks:=preload("res://scripts/wardrobe_unlocks.gd")

func wear_field(slot: String, id: String) -> void:
	if not WardrobeUnlocks.earned(game.flags,id):
		game._deny(WardrobeUnlocks.hint(id))
		return
	var old:Dictionary=game.flags.look.duplicate(true)
	if FieldWardrobe.set_slot(game.flags.look,slot,id):
		_wore(old)

func field_preset(name: String) -> void:
	if not WardrobeUnlocks.preset_earned(game.flags,name):
		game._deny("Earn all pieces of this ensemble first")
		return
	var old:Dictionary=game.flags.look.duplicate(true)
	if FieldWardrobe.set_preset(game.flags.look,name):
		_wore(old)

func _wore(previous:Dictionary)->void:
	if not game.save_game():
		game.flags.look=previous
		game._deny("Appearance could not be saved")
	hud.portrait.texture=Hero.portrait(game.player.look_id())
	preview_key=""

## Walks, turns and swings so every angle can be judged.
func _animate_preview() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var step := fmod(t, 3.0)
	var col := int(t * 10.0) % 6 + 4
	var dir := int(t / 3.0) % 8
	if step > 2.4:
		col = 10 + mini(3, int((step - 2.4) / 0.15))
	# Let players choose a readable angle, rather than constantly rotating away.
	if mode=="wardrobe":
		dir=wardrobe_direction
		col=0 if hud.access_motion else int(t*4.0)%4
	var id:String=game.player.look_id()
	var key:="%s/%d/%d/%d" % [id,dir,col,Look.asset_generation]
	if key!=preview_key:
		preview_key=key
		preview.texture=Hero.sheet_frame(id,dir,col)

func _wardrobe() -> void:
	var tabs:=_row(body,5)
	_button(tabs,"Clothes",func():tab=0;scroll_box.scroll_vertical=0,90.0,tab!=0)
	_button(tabs,"Outfits",func():tab=2;scroll_box.scroll_vertical=0,90.0,tab!=2)
	_button(tabs,"Classic looks",func():tab=1;scroll_box.scroll_vertical=0,115.0,tab!=1)
	_text(body,"Appearance only. Changes save as you dress.",14,Color("d7c6ab"),minf(350.0,get_viewport_rect().size.x-115.0))
	if tab==1:_classic_wardrobe()
	else:_field_wardrobe()

func _style_filter(parent:Node)->void:
	var filters:=_row(parent,5)
	_button(filters,"Owned",func():earned_only=true,100.0,not earned_only)
	_button(filters,"Show locked",func():earned_only=false,120.0,earned_only)

func _field_layout_mode() -> int:
	var width := get_viewport_rect().size.x
	if width < 350.0:
		return 3
	if width < 515.0:
		return 2
	return 1 if width < 760.0 else 0

func _field_grid(parent: Node, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	parent.add_child(grid)
	return grid

func _wardrobe_preview(parent:Node,px:int)->void:
	var stand:=_col(parent,0.0,5)
	stand.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	preview=hud._face(px,px)
	preview.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	stand.add_child(preview)
	_animate_preview()
	_button(stand,"Turn",func():wardrobe_direction=(wardrobe_direction+2)%8,90.0)

func _field_wardrobe() -> void:
	field_layout = _field_layout_mode()
	var compact := field_layout > 0
	var right: VBoxContainer
	if compact:
		var compact_preview:=_row(body,8)
		_wardrobe_preview(compact_preview,120)
		right=body
	else:
		var cols := _row(body, 18)
		_wardrobe_preview(cols,224)
		right=_col(cols,0.0,7)
	var field: Dictionary = FieldWardrobe.read(game.flags.look)
	var item_cols := 3 if field_layout <= 1 else 2 if field_layout == 2 else 1
	var text_width := 437.0 if field_layout <= 1 else (290.0 if field_layout == 2 else 225.0)
	var item_width := 142.0 if field_layout == 2 else 150.0
	if tab==2:
		hud._heading(right,"Full outfits",17)
		_style_filter(right)
		_text(right,"Choose an outfit to replace your current clothing and skins.",13,Color("c8c0e0"),text_width)
		var presets:=_field_grid(right,item_cols)
		for key in FieldWardrobe.PRESETS:
			var name:String=key
			var unlocked:=WardrobeUnlocks.preset_earned(game.flags,name)
			if earned_only and not unlocked:continue
			_button(presets,name if unlocked else name+" [Locked]",func():field_preset(name),item_width,unlocked)
		var has_field:=not field.values().all(func(choice):return choice=="")
		_button(right,"Clear outfit",func():field_preset(""),170.0,has_field)
		return
	var picker:=OptionButton.new()
	picker.name="ClothingSlot"
	picker.custom_minimum_size=Vector2(160,64 if hud.touch.active else 38)
	picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	picker.set_meta("readable_body",true)
	picker.add_theme_font_override("font",hud.readable_font if hud.access_readable else hud.body_font)
	picker.add_theme_font_size_override("font_size",17 if hud.touch.active else 15)
	hud.style_character_picker(picker)
	right.add_child(picker)
	for i in FieldWardrobe.SLOTS.size():
		var slot:String=FieldWardrobe.SLOTS[i]
		picker.add_item(FieldWardrobe.SLOT_LABELS[slot])
		if slot==field_slot:picker.select(i)
	picker.item_selected.connect(func(i:int):
		field_slot=FieldWardrobe.SLOTS[i]
		redraw.call_deferred())
	var slot_name: String = FieldWardrobe.SLOT_LABELS[field_slot]
	var choices: Dictionary = FieldWardrobe.OPTIONS[field_slot]
	var current: String = field.get(field_slot, "")
	var blank := "Use classic" if field_slot in ["top", "head", "staff"] else "None"
	var current_name: String = choices.get(current, blank)
	if current == "" and field_slot in ["top","head","feet"]:
		var visible: Dictionary = FieldWardrobe.equipped_art(game.flags.look, game.flags.gear)
		var worn_id: String = game.flags.gear.get(FieldWardrobe.ORIGINAL_GEAR_SLOTS[field_slot], "")
		if visible.get(field_slot, "") in FieldWardrobe.ORIGINAL_GEAR_ART[field_slot].values() and Items.ITEMS.has(worn_id):
			current_name = Items.ITEMS[worn_id].name + " (Equipped)"
			blank = "Use equipped"
	_text(right, "%s: %s" % [slot_name, current_name], 16, Color("ffe08a"), text_width)
	if field_slot in ["face", "mouth"] and FieldWardrobe.is_closed_head(field.get("head", "")):
		_text(right, "Hidden by closed headgear. Your choice is kept.", 13, Color("c8c0e0"), text_width)
	elif field_slot == "staff":
		var staff_hint := "A cosmetic skin for your equipped weapon family."
		if FieldWardrobe.WEAPON_FAMILIES.get(current,"") != game.player.weapon() and current != "":
			staff_hint = "Saved now; shown only with a matching weapon family."
		_text(right, staff_hint, 13, Color("c8c0e0"), text_width)
	_style_filter(right)
	var keys:Array=choices.keys().filter(func(id):return not earned_only or WardrobeUnlocks.earned(game.flags,id))
	var styles := _field_grid(right, item_cols)
	_button(styles, blank, func(): wear_field(field_slot, ""), item_width, current != "")
	for key in keys:
		var id: String = key
		var unlocked:=WardrobeUnlocks.earned(game.flags,id)
		var item:=_col(styles,0.0,3)
		var button:=_button(item,choices[id]+(" (Worn)" if id==current else ""),func(): wear_field(field_slot,id),item_width,unlocked and id!=current)
		if not unlocked:
			button.tooltip_text=WardrobeUnlocks.hint(id)
			_text(item,"Locked: "+WardrobeUnlocks.hint(id),12,Color("c8c0e0"),item_width)

func _classic_wardrobe() -> void:
	field_layout=_field_layout_mode()
	var cols:Container=_col(body,0.0,8) if _field_layout_mode()>0 else _row(body,18)
	_wardrobe_preview(cols,136 if _field_layout_mode()>0 else 224)
	var right := _col(cols, 0.0, 8)
	var look: Dictionary = game.flags.look
	var outfits := {}
	for id in Items.owned(game.flags, "armour"):
		outfits[Items.ITEMS[id].art] = Items.ITEMS[id].name
	var worn: String = game.player.armour_item()
	outfits[Items.ITEMS[worn].art] = Items.ITEMS[worn].name
	var hats: Dictionary = Look.HATS.duplicate()
	for id in Items.owned(game.flags, "armour"):
		if Items.ITEMS[id].has("hat"):
			hats[Items.ITEMS[id].hat] = Look.SET_HATS[Items.ITEMS[id].hat]
	for entry in [["Outfit", "outfit", outfits], ["Hat", "hat", hats]]:
		hud._heading(right, entry[0], 17)
		var r := GridContainer.new()
		r.columns = 2 if _field_layout_mode()>0 else (3 if entry[1] == "outfit" else 4)
		right.add_child(r)
		for id in entry[2]:
			_button(r, entry[2][id], func(): wear(entry[1], id), 150.0, look.get(entry[1], "") != id)
	var earned: Dictionary = game.earned_classes()
	if not earned.is_empty():
		hud._heading(right, "Regalia", 17)
		var grid := GridContainer.new()
		grid.columns = 2 if _field_layout_mode()>0 else 4
		right.add_child(grid)
		var choices := {"": "Current class", "none": "None"}
		for id in earned:
			choices[id] = Paths.find(earned[id], id).name
		for id in choices:
			_button(grid, choices[id], func(): wear("regalia", id), 150.0, look.get("regalia", "") != id)
	var Sky = preload("res://scripts/cloudgrove.gd")
	hud._heading(right, "Cloudgrove dyes  -  %s (%d)" % [Sky.rank(int(game.flags.sky_rep)), int(game.flags.sky_rep)], 17)
	var dyes := GridContainer.new()
	dyes.columns = 2 if _field_layout_mode()>0 else 3
	right.add_child(dyes)
	_button(dyes, "Undyed", func(): wear("dye", ""), 150.0, look.get("dye", "") != "")
	for id in Sky.DYES:
		var d: Array = Sky.DYES[id]
		var unlocked: bool = Sky.dye_open(id, game.flags)
		var note: String = d[0] if unlocked else "%s (%d%s)" % [d[0], d[2], "" if d[3] == "" else ", " + d[3]]
		_button(dyes, note, func(): wear("dye", id), 150.0, unlocked and look.get("dye", "") != id)
	_button(body, "Clear wardrobe", plain_look, 220.0, not look.is_empty())
	_text(body,"Appearance only. Change weapon and armour stats on the Stats page.",13,Color("c8c0e0"),minf(380.0,get_viewport_rect().size.x-115.0))
