extends RefCounted
## Solo release save contract. Keep older optional flags optional, but reject
## broken known fields *before* game.load_game mutates player/world state.
## All storage is local user:// (IndexedDB on Web), never an account server.

const CLASSES := ["bellstaff", "bow", "blades", "hammer", "windhook",
	"priest", "fire", "archer", "lightning", "knight", "earth", "ice"]
const FLAG_OBJECTS := ["bag", "bank", "gear", "look", "quests", "mastery", "dungeons",
	"regional_resonance", "community_tiers", "community_gatherings",
	"chorus_encounters", "renaissance", "chorling_bond", "chorling_names"]
const FLAG_ARRAYS := ["taken", "sluices", "chorlings", "bells_restored", "murmurs",
	"roster", "chests", "discovered_regions", "testimonies", "inspected_sites",
	"restored_sites"]
const FLAG_COUNTERS := ["coins", "bounty", "belfry", "sky_rep", "kills", "wood",
	"silver", "dew", "bank_chimes"]
const FLAG_BOOLEANS := ["talked", "rain_bell", "branch", "chorus", "cache",
	"warden", "done"]
const FLAG_STRINGS := ["companion", "sky"]

static func _whole(value: Variant, minimum: int = 0) -> bool:
	if not value is int and not value is float:
		return false
	var number := float(value)
	return is_finite(number) and number >= float(minimum) and floor(number) == number

static func _nonnegative_map(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key in data:
		if not key is String or not _whole(data[key]):
			return false
	return true

static func _text_list(data: Variant) -> bool:
	if not data is Array:
		return false
	for entry in data:
		if not entry is String:
			return false
	return true

## Optional integrity checksum: write() stamps "_checksum" (SHA-256 of the
## canonical form below) into the serialized copy only. Saves without it
## (legacy) load exactly as before; a present-but-mismatched checksum makes
## the payload invalid, so read() falls back to the backup and backup
## rotation never promotes a tampered primary over a known-good backup.
## Canonical form: sorted dictionary keys, whole numbers normalized to
## integer form (13 and 13.0 agree), other floats at 6 decimals, so the
## checksum survives JSON int/float round-trips.
static func _canonical(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if value else "false"
		TYPE_INT:
			return str(value)
		TYPE_FLOAT:
			var number := float(value)
			if not is_finite(number):
				return "null"
			if floor(number) == number and absf(number) <= 9007199254740991.0:
				return str(int(number))
			return "%.6f" % number
		TYPE_STRING:
			return JSON.stringify(value)
		TYPE_ARRAY:
			var parts: Array[String] = []
			for entry in value:
				parts.append(_canonical(entry))
			return "[" + ",".join(parts) + "]"
		TYPE_DICTIONARY:
			var keys: Array[String] = []
			for key in value:
				keys.append(str(key))
			keys.sort()
			var parts: Array[String] = []
			for key in keys:
				parts.append(JSON.stringify(key) + ":" + _canonical(value.get(key)))
			return "{" + ",".join(parts) + "}"
		_:
			return JSON.stringify(str(value))

static func _checksum(data: Dictionary) -> String:
	var payload := data.duplicate()
	payload.erase("_checksum")
	return _canonical(payload).sha256_text()

static func valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if data.has("_checksum"):
		if not data["_checksum"] is String or str(data["_checksum"]) != _checksum(data):
			return false
	for key in ["class", "flags", "level", "xp", "pos"]:
		if not data.has(key):
			return false
	if not data["class"] is String or not str(data["class"]) in CLASSES:
		return false
	if not _whole(data["level"], 1) or int(data["level"])>100 or not _whole(data["xp"]):
		return false
	if not data["pos"] is Array or (data["pos"] as Array).size() != 2:
		return false
	for coord in data["pos"]:
		if not (coord is int or coord is float) or not is_finite(float(coord)):
			return false
	for field in ["party", "waystones"]:
		if data.has(field) and not _text_list(data[field]):
			return false
	if data.has("builds"):
		if not data["builds"] is Dictionary:
			return false
		for id in data["builds"]:
			if not id is String or not data["builds"][id] is Dictionary:
				return false
	if data.has("options"):
		if not data["options"] is Dictionary:
			return false
		var opts: Dictionary = data["options"]
		for id in ["music", "shake", "numbers", "compact_hud", "reduced_motion", "readable_text", "ui_sounds"]:
			if opts.has(id) and not opts[id] is bool:
				return false
		for id in ["volume", "ui", "music_volume", "ambience_volume", "sfx_volume", "cam_zoom", "minimap_span"]:
			if opts.has(id) and (not (opts[id] is int or opts[id] is float)
					or not is_finite(float(opts[id])) or float(opts[id]) < 0.0):
				return false
		if opts.has("hud_profile") and (not opts.hud_profile is String or opts.hud_profile not in ["adaptive","full","immersive"]):
			return false
		for rule in [["touch_hand",["right","left"]],["touch_size",["small","normal","large"]],["touch_opacity",["soft","full"]]]:
			var key:String=rule[0]
			if opts.has(key) and (not opts[key] is String or opts[key] not in rule[1]):return false
		for id in ["touch", "ui_skin"]:
			if opts.has(id) and not opts[id] is String:
				return false
	var flags: Variant = data["flags"]
	if not flags is Dictionary:
		return false
	if flags.has("underroot_expedition"):
		if not flags.has("underroot_charter") or preload("res://scripts/underroot/deep_progress.gd").replay(flags.underroot_expedition)==null:return false
	if flags.has("underroot_charter"):
		if preload("res://scripts/underroot/charter.gd").state(flags)!="accepted" or not preload("res://scripts/lebellia_story.gd").underroot_briefing_status(flags).briefing_available:
			return false
	if flags.has("underroot_unaa") and (not flags.has("underroot_charter") or not preload("res://scripts/underroot/unaa.gd").valid(flags.underroot_unaa)):
		return false
	if flags.has("plains_roadwork") and not load("res://scripts/underroot/plains_roadwork.gd").valid(flags.plains_roadwork,flags):return false
	if flags.has("plains_watch") and not load("res://scripts/underroot/plains_watch.gd").valid(flags.plains_watch,flags):return false
	if flags.has("exterior_camp") and not load("res://scripts/underroot/exterior_services.gd").camp_valid(flags.exterior_camp,flags):return false
	if flags.has("exterior_services") and not load("res://scripts/underroot/exterior_services.gd").valid(flags.exterior_services,flags):return false
	if flags.has("exterior_expansion") and not load("res://scripts/underroot/exterior_story.gd").valid(flags.exterior_expansion,flags):return false
	if flags.has("underroot_windgrass") and not load("res://scripts/underroot/windgrass_story.gd").valid(flags.underroot_windgrass,flags):return false
	if flags.has("underroot_plains") and not load("res://scripts/underroot/great_plains_story.gd").valid(flags.underroot_plains,flags):return false
	if flags.has("underroot_roads") and not preload("res://scripts/underroot/roads.gd").valid(flags.underroot_roads,flags.get("underroot_act"),flags.get("underroot_unaa")):return false
	if flags.has("underroot_act") and (not flags.has("underroot_unaa") or not preload("res://scripts/underroot/next_act.gd").valid(flags.underroot_act,flags.underroot_unaa)):
		return false
	if flags.has("willow_festival"):
		if not flags.willow_festival is bool:
			return false
		if flags.willow_festival and (not flags.get("willowmere_journey",{}) is Dictionary or not _whole(flags.get("willowmere_journey",{}).get("phase",-1)) or int(flags.get("willowmere_journey",{}).get("phase",0))!=3):
			return false
	if flags.has("willowmere_journey"):
		var w:Variant=flags.willowmere_journey
		if not w is Dictionary or not _whole(w.get("phase",-1)) or int(w.phase)>3:
			return false
		if not _text_list(w.get("defeated",[])) or not _text_list(w.get("sluices",[])):
			return false
		var foes:Array=w.get("defeated",[])
		var sluices:Array=w.get("sluices",[])
		if foes.size()>5 or sluices.size()>2 or not foes.all(func(id):return id in ["wick_west","wick_east","wick_north","burl","shell"]) or not sluices.all(func(id):return id in ["west","east"]):
			return false
		if foes.size()!=Array(foes).reduce(func(acc,id):return acc if id in acc else acc+[id],[]).size() or sluices.size()!=Array(sluices).reduce(func(acc,id):return acc if id in acc else acc+[id],[]).size():
			return false
		if not w.get("choice","") in ["","preserve","share"] or not w.get("patrol",false) is bool or not _whole(w.get("patrols",0)) or int(w.get("patrols",0))>9999:
			return false
		if w.get("patrol",false) and int(w.phase)!=3:
			return false
		if int(w.phase)==3 and (w.get("choice","")=="" or sluices.size()!=2):
			return false
		if int(w.phase)<3 and (w.get("choice","")!="" or int(w.get("patrols",0))!=0):
			return false
		if int(w.phase)<2 and not sluices.is_empty():
			return false
		if int(w.phase)==2 and not ["wick_west","wick_east","wick_north","shell"].all(func(id):return id in foes):
			return false
		if int(w.phase)==3 and not w.get("patrol",false) and not foes.is_empty():
			return false
	if flags.has("willow_heritage"):
		if not flags.willow_heritage is bool:
			return false
		if flags.willow_heritage:
			var victories:Variant=flags.get("dungeons",{})
			if not flags.get("willow_festival",false) or not victories is Dictionary or not _whole(victories.get("siltvault",0),1):
				return false
	if flags.has("renaissance"):
		var r: Variant = flags.renaissance
		if not r is Dictionary:
			return false
		if r.has("home") and not r.home is bool:
			return false
		var furniture_ids:=["lantern","planter","relic","rug","archive","chime","kite","songboard","warmstone","ribbon"]
		var furniture:Variant=r.get("furniture",[])
		var stored:Variant=r.get("furniture_stored",[])
		var layout:Variant=r.get("furniture_layout",{})
		if not _text_list(furniture) or not _text_list(stored) or not layout is Dictionary:
			return false
		if furniture.size()>furniture_ids.size() or stored.size()>furniture.size():
			return false
		if not furniture.all(func(id):return id in furniture_ids and furniture.count(id)==1) or not stored.all(func(id):return id in furniture and stored.count(id)==1):
			return false
		if not furniture.is_empty() and r.get("home",false)!=true:
			return false
		for id in layout:
			if not id in furniture or not _whole(layout[id]) or int(layout[id])>1:
				return false
		if r.has("creatures") and not _nonnegative_map(r.creatures):
			return false
		if r.has("expeditions") and not _whole(r.expeditions):
			return false
		if r.has("contract_ready") and not r.contract_ready is bool:
			return false
		if r.has("contract") and not r.contract in ["", "sunken", "forge", "deep","siltvault"]:
			return false
		if r.has("pledge") and not r.pledge in ["", "keepers", "wayfarers"]:
			return false
		var seal_ids: Array = ["siltvault","sunken","forge","deep"]
		var seals: Variant = r.get("expedition_seals",[])
		if not _text_list(seals) or not seals.all(func(id): return id in seal_ids and seals.count(id)==1):
			return false
		if seals.size()>float(r.get("expeditions",0)):
			return false
		if r.has("legacy_oath"):
			var restored: Variant = flags.get("restored_sites",[])
			if not r.legacy_oath in ["keepers","wayfarers"] or r.legacy_oath!=r.get("pledge","") or seals.size()!=seal_ids.size() or not _text_list(restored):
				return false
			if not ["orchard_marker","root_tablet","fog_milestone","rime_reliquary","storm_lens"].all(func(id): return id in restored):
				return false
		if r.has("oath_trial") and (not r.has("legacy_oath") or r.oath_trial!=r.legacy_oath or not r.oath_trial in ["keepers","wayfarers"]):
			return false
	for id in FLAG_OBJECTS:
		if flags.has(id) and not flags[id] is Dictionary:
			return false
	for id in FLAG_ARRAYS:
		if flags.has(id) and not flags[id] is Array:
			return false
	for id in FLAG_COUNTERS:
		if flags.has(id) and not _whole(flags[id]):
			return false
	for id in FLAG_BOOLEANS:
		if flags.has(id) and not flags[id] is bool:
			return false
	for id in FLAG_STRINGS:
		if flags.has(id) and not flags[id] is String:
			return false
	if flags.has("capital_festivals") and not preload("res://scripts/capital_festival.gd").valid(flags.capital_festivals):return false
	if flags.has("gear_seen") and not preload("res://scripts/local_gear_album.gd").valid(flags.gear_seen):return false
	if flags.has("living_world"):
		var lw:Variant=flags.living_world
		if not lw is Dictionary or not lw.keys().all(func(k):return k in ["commissions","evolved","secrets"]):return false
		var commissions:Variant=lw.get("commissions",{})
		if not commissions is Dictionary:return false
		for site in commissions:
			var rec:Variant=commissions[site]
			if not site in ["orchard_marker","root_tablet","fog_milestone","rime_reliquary","storm_lens"] or not rec is Dictionary or rec.size()!=2 or not _whole(rec.get("week",-1)) or not _whole(rec.get("renown",-1),3) or int(rec.renown)>15 or int(rec.renown)%3!=0:return false
			if not flags.get("restored_sites",[]) is Array or not site in flags.get("restored_sites",[]) or not flags.get("community_tiers",{}) is Dictionary or flags.get("community_tiers",{}).get(site,0)!=3:return false
		var secrets:Variant=lw.get("secrets",[])
		if not _text_list(secrets):return false
		for id in secrets:
			if secrets.count(id)!=1 or id not in ["garden_bell","sky_archive","fen_shrine"]:return false
			if id=="garden_bell" and (not flags.get("inspected_sites",[]) is Array or not "orchard_marker" in flags.get("inspected_sites",[])):return false
			if id=="sky_archive" and flags.get("sky","") not in ["tie","free"]:return false
			if id=="fen_shrine":
				var chapter:Variant=flags.get("willowmere_journey",{})
				if not chapter is Dictionary or chapter.get("phase",0)!=3:return false
		var evolved:Variant=lw.get("evolved",[])
		if not _text_list(evolved):return false
		for id in evolved:
			if not id in ["drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime"] or evolved.count(id)!=1 or not flags.get("chorlings",[]) is Array or not id in flags.get("chorlings",[]) or not flags.get("chorling_bond",{}) is Dictionary or flags.get("chorling_bond",{}).get(id,0)!=30:return false
	if flags.has("chorling_stance") and flags.chorling_stance not in ["auto","manual"]:
		return false
	if flags.has("chorling_bond"):
		if not _nonnegative_map(flags.chorling_bond):
			return false
		for id in flags.chorling_bond:
			if float(flags.chorling_bond[id])>30:
				return false
	# Nicknames are cosmetic: shape-check only, normalize() prunes bad
	# entries so one odd name never invalidates the whole save.
	if flags.has("chorling_names"):
		for key in flags.chorling_names:
			if not key is String or not flags.chorling_names[key] is String:
				return false
	if flags.has("sky") and str(flags["sky"]) not in ["", "tie", "free"]:
		return false
	for id in ["bag", "bank", "mastery", "dungeons", "regional_resonance", "community_tiers",
			"community_gatherings", "chorus_encounters"]:
		if flags.has(id) and not _nonnegative_map(flags[id]):
			return false
	if flags.has("gear"):
		for key in flags["gear"]:
			if not key is String or not flags["gear"][key] is String:
				return false
	if flags.has("look"):
		for key in flags["look"]:
			if not key is String:
				return false
			var choice: Variant = flags["look"][key]
			if key == "field_wardrobe":
				if not choice is Dictionary:
					return false
				for slot in choice:
					if not slot is String or not choice[slot] is String:
						return false
			elif not choice is String:
				return false
	for id in ["taken", "sluices", "chorlings", "bells_restored", "chests",
			"discovered_regions", "testimonies", "inspected_sites", "restored_sites"]:
		if flags.has(id) and not _text_list(flags[id]):
			return false
	if flags.has("murmurs"):
		for item in flags["murmurs"]:
			if not _whole(item):
				return false
	if flags.has("roster"):
		for member in flags["roster"]:
			if not member is Dictionary:
				return false
			if not member.has("class") or str(member["class"]) not in CLASSES:
				return false
			if not member.has("level") or not _whole(member["level"], 1):
				return false
			if not member.has("xp") or not _whole(member["xp"]):
				return false
			if not member.has("build") or not member["build"] is Dictionary:
				return false
			if not member.has("mastery") or not _nonnegative_map(member["mastery"]):
				return false
			for id in ["weapon", "armour"]:
				if not member.has(id) or not member[id] is String:
					return false
	if flags.has("quests"):
		for id in flags["quests"]:
			var quest: Variant = flags["quests"][id]
			if not id is String or not quest is Dictionary:
				return false
			if not quest.has("n") or not _whole(quest["n"]):
				return false
			if not quest.has("done") or not quest["done"] is bool:
				return false
	return true

static func _parse(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return parser.get_data()

static func available(path: String) -> bool:
	return not read(path).is_empty()

static func read(path: String) -> Dictionary:
	# A backup staging file contains only the last validated primary. Recover it
	# if a crash occurred during backup rotation; never load uncommitted .tmp.
	for candidate in [path, path + ".bak", path + ".bak.tmp"]:
		if not FileAccess.file_exists(candidate):
			continue
		var parsed: Variant = _parse(candidate)
		if valid(parsed):
			parsed.erase("_checksum")
			return parsed
	return {}

# Web's asynchronous filesystem needs writes to stable filenames so that
# closing the final file signals persistence rather than only renaming it.
static func _write_verified(path:String, contents:String)->bool:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null:return false
	file.store_string(contents)
	file.flush()
	file.close()
	return FileAccess.get_file_as_string(path)==contents and valid(_parse(path))

static func _write_web_checkpoint(path:String, contents:String)->bool:
	# Preserve the last valid primary before replacing it. An invalid
	# primary must never poison a known-good backup.
	var prior:Variant=_parse(path)
	if valid(prior):
		if not _write_verified(path+".bak",FileAccess.get_file_as_string(path)):
			return false
	if not _write_verified(path,contents):
		return false
	if OS.has_feature("web") and OS.is_userfs_persistent():
		JavaScriptBridge.force_fs_sync()
	return true

static func write(path: String, data: Dictionary) -> bool:
	# Never mutate the caller's dictionary, and never trust a checksum it
	# happens to carry: stamp a fresh one into the serialized copy only.
	# The checksum is computed over the re-parsed serialized payload so it
	# matches exactly what read() will parse back, whatever float formatting
	# JSON.stringify chose.
	var payload := data.duplicate()
	payload.erase("_checksum")
	if not valid(payload):
		return false
	var reparsed: Variant = JSON.parse_string(JSON.stringify(payload))
	if not reparsed is Dictionary:
		return false
	var stamped := payload.duplicate()
	stamped["_checksum"] = _checksum(reparsed)
	var json: String = JSON.stringify(stamped)
	if OS.has_feature("web"):
		return _write_web_checkpoint(path,json)
	var tmp: String = path + ".tmp"
	var backup: String = path + ".bak"
	var next: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if next == null:
		return false
	next.store_string(json)
	next.flush()
	next.close()
	var parsed: Variant = _parse(tmp)
	if not valid(parsed):
		DirAccess.remove_absolute(tmp)
		return false

	# Back up only a known-good primary, never an invalid or interrupted save.
	if FileAccess.file_exists(path):
		var current: Variant = _parse(path)
		if valid(current):
			var previous: FileAccess = FileAccess.open(backup + ".tmp", FileAccess.WRITE)
			if previous == null:
				DirAccess.remove_absolute(tmp)
				return false
			previous.store_string(FileAccess.get_file_as_string(path))
			previous.flush()
			previous.close()
			if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup) != OK:
				DirAccess.remove_absolute(tmp)
				return false
			if DirAccess.rename_absolute(backup + ".tmp", backup) != OK:
				DirAccess.remove_absolute(tmp)
				return false
		if DirAccess.remove_absolute(path) != OK:
			DirAccess.remove_absolute(tmp)
			return false
	if DirAccess.rename_absolute(tmp, path) != OK:
		# A preserved valid backup is still recoverable.
		return false
	return true
