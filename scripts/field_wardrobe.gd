## The Field Wardrobe changes art only. Gear and classic appearance remain separate.
const KEY := "field_wardrobe"
const SLOTS := ["top", "pants", "feet", "head", "face", "mouth", "staff"]
const SLOT_LABELS := {"top": "Top", "pants": "Pants", "feet": "Footwear", "head": "Headwear",
	"face": "Face", "mouth": "Mouth", "staff": "Weapon skin"}
const OPTIONS := {
	"top": {"lebellia-watch-cuirass":"Lebellia Watch Cuirass", "barkplate": "Barkplate", "reedmantle": "Reedmantle", "mistward-mantle": "Mistward Mantle", "amberplate": "Amberplate", "moonweave-coat": "Moonweave Coat", "rosewood-cloak": "Rosewood Cloak", "willow-silk-coat": "Willow Silk Coat", "wayfarer-coat":"Wayfarer Coat","hearth-apron":"Hearth Apron","archive-robe":"Archive Robe","blossom-festival":"Blossom Festival","marsh-scout":"Marsh Scout","rootwarden-mail":"Rootwarden Mail","shell-knight":"Shell Knight","royal-guardian":"Royal Guardian","reedmerchant-vest":"Reedmerchant Vest","fishermans-oilcoat":"Fisherman's Oilcoat","snowbough-parka":"Snowbough Parka","lantern-guard":"Lantern Guard","ember-sentinel":"Ember Sentinel","cloudpilgrim-mantle":"Cloudpilgrim Mantle"},
	"pants": {"lebellia-watch-greaves":"Lebellia Watch Greaves", "orchard-breeches": "Orchard Breeches", "reed-trousers": "Reed Trousers", "dusk-trousers": "Dusk Trousers", "amber-breeches": "Amber Breeches", "moon-trousers": "Moon Trousers", "lotusweave-trousers": "Lotusweave Trousers", "guard-greaves":"Guard Greaves","fisher-waders":"Fisher Waders"},
	"feet": {"lebellia-watch-boots":"Lebellia Watch Boots", "acorn-boots": "Acorn Boots", "mudstep-boots": "Mudstep Boots", "lantern-treads": "Lantern Treads", "brassstep-boots": "Brassstep Boots", "frost-treads": "Frost Treads", "reedlace-boots": "Reedlace Boots", "shellguard-boots":"Shellguard Boots","snowbough-boots":"Snowbough Boots"},
	"head": {"lebellia-watch-crest":"Lebellia Watch Crest", "acorn-circlet": "Acorn Circlet", "mistcap": "Mistcap", "hollow-harvest": "Hollow Harvest",
		"bellward-greathelm": "Bellward Greathelm", "hushwood-hood": "Hushwood Hood", "sunleaf-circlet": "Sunleaf Circlet", "twilight-cap": "Twilight Cap", "amber-greathelm": "Amber Greathelm", "willowleaf-cap": "Willowleaf Cap", "shellkeeper-circlet": "Shellkeeper Circlet", "wayfarer-hat":"Wayfarer Hat","blossom-crown":"Blossom Crown","rootwarden-crest":"Rootwarden Crest","royal-laurel":"Royal Laurel","reedbrim-hat":"Reedbrim Hat","snowbough-bonnet":"Snowbough Bonnet","sunbell-diadem":"Sunbell Diadem"},
	"face": {"moss-carver-mask": "Moss-Carver Mask", "brass-spectacles": "Brass Spectacles", "porcelain-mask": "Porcelain Mask", "moonstone-mask": "Moonstone Mask", "silver-spectacles": "Silver Spectacles", "reedglass-mask": "Reedglass Mask", "pearlveil-mask": "Pearlveil Mask"},
	"mouth": {"reed-whistle": "Reed Whistle", "grass-blade": "Grass Blade", "amber-whistle": "Amber Whistle", "riversong-whistle": "Riversong Whistle"},
	"staff": {"rootbound-staff": "Rootbound Staff", "tidebell-staff": "Tidebell Staff", "foxfire-staff": "Foxfire Staff", "moonfire-staff": "Moonfire Staff", "sunleaf-blade": "Sunleaf Blade", "moonweave-bow": "Moonweave Bow", "amber-maul": "Amber Maul", "silver-reedhook": "Silver Reedhook", "lotus-oracle-staff":"Lotus Oracle Staff","briar-rapier":"Briar Rapier","galevine-hook":"Galevine Hook","shellforge-hammer":"Shellforge Hammer","thornsong-bow":"Thornsong Bow","starbloom-scepter":"Starbloom Scepter","amberglass-sword":"Amberglass Sword","reedharvest-hook":"Reedharvest Hook","bellfoundry-maul":"Bellfoundry Maul","silverwing-bow":"Silverwing Bow"}
}
const CLOSED_HEADS := ["hollow-harvest", "bellward-greathelm", "hushwood-hood", "amber-greathelm"]
const WEAPON_FAMILIES := {"lebellia-heartroot-scepter":"staff","lebellia-crownblade":"sword","lebellia-bannerbow":"bow","lebellia-council-maul":"hammer","lebellia-charterhook":"hook","rootbound-staff":"staff","tidebell-staff":"staff","foxfire-staff":"staff","moonfire-staff":"staff","sunleaf-blade":"sword","moonweave-bow":"bow","amber-maul":"hammer","silver-reedhook":"hook", "lotus-oracle-staff":"staff","briar-rapier":"sword","galevine-hook":"hook","shellforge-hammer":"hammer","thornsong-bow":"bow","starbloom-scepter":"staff","amberglass-sword":"sword","reedharvest-hook":"hook","bellfoundry-maul":"hammer","silverwing-bow":"bow"}
const RENAISSANCE := ["wayfarer-coat","hearth-apron","archive-robe","blossom-festival","marsh-scout","rootwarden-mail","shell-knight","royal-guardian","wayfarer-hat","blossom-crown","rootwarden-crest","royal-laurel","guard-greaves","shellguard-boots","lotus-oracle-staff","briar-rapier","galevine-hook","shellforge-hammer","thornsong-bow"]
const HERITAGE := ["reedmerchant-vest","fishermans-oilcoat","snowbough-parka","lantern-guard","ember-sentinel","cloudpilgrim-mantle","reedbrim-hat","snowbough-bonnet","sunbell-diadem","fisher-waders","snowbough-boots","starbloom-scepter","amberglass-sword","reedharvest-hook","bellfoundry-maul","silverwing-bow"]
const CAPITAL := ["lebellia-watch-cuirass","lebellia-watch-crest","lebellia-watch-greaves","lebellia-watch-boots"]
const PRESETS := {
	"Lebellia Royal Watch":{"top":"lebellia-watch-cuirass","head":"lebellia-watch-crest","pants":"lebellia-watch-greaves","feet":"lebellia-watch-boots","face":"","mouth":"","staff":""},
	"Reedmerchant": {"top":"reedmerchant-vest","head":"reedbrim-hat","pants":"reed-trousers","feet":"reedlace-boots","face":"","mouth":"","staff":""},
	"Fisherfolk": {"top":"fishermans-oilcoat","head":"","pants":"fisher-waders","feet":"mudstep-boots","staff":"reedharvest-hook","face":"","mouth":""},
	"Snowbough": {"top":"snowbough-parka","head":"snowbough-bonnet","pants":"moon-trousers","feet":"snowbough-boots","face":"","mouth":"","staff":""},
	"Lantern Guard": {"top":"lantern-guard","head":"sunbell-diadem","pants":"amber-breeches","feet":"brassstep-boots","face":"","mouth":"","staff":""},
	"Ember Sentinel": {"top":"ember-sentinel","head":"amber-greathelm","pants":"amber-breeches","feet":"brassstep-boots","staff":"bellfoundry-maul","face":"","mouth":""},
	"Cloud Pilgrim": {"top":"cloudpilgrim-mantle","head":"twilight-cap","pants":"moon-trousers","feet":"frost-treads","staff":"silverwing-bow","face":"","mouth":""},

	"Wayfarer": {"top":"wayfarer-coat","pants":"orchard-breeches","feet":"acorn-boots","head":"wayfarer-hat","face":"","mouth":"","staff":"galevine-hook"},
	"Hearthkeeper": {"top":"hearth-apron","pants":"orchard-breeches","feet":"reedlace-boots","head":"blossom-crown","face":"","mouth":"","staff":""},
	"Archive Scholar": {"top":"archive-robe","pants":"moon-trousers","feet":"frost-treads","head":"","face":"brass-spectacles","mouth":"","staff":"lotus-oracle-staff"},
	"Blossom Festival": {"top":"blossom-festival","pants":"lotusweave-trousers","feet":"reedlace-boots","head":"blossom-crown","face":"","mouth":"","staff":""},
	"Marsh Scout": {"top":"marsh-scout","pants":"reed-trousers","feet":"mudstep-boots","head":"rootwarden-crest","face":"","mouth":"","staff":"thornsong-bow"},
	"Rootwarden": {"top":"rootwarden-mail","pants":"guard-greaves","feet":"shellguard-boots","head":"rootwarden-crest","face":"","mouth":"","staff":"galevine-hook"},
	"Shell Knight": {"top":"shell-knight","pants":"guard-greaves","feet":"shellguard-boots","head":"bellward-greathelm","face":"","mouth":"","staff":"shellforge-hammer"},
	"Royal Guardian": {"top":"royal-guardian","pants":"guard-greaves","feet":"shellguard-boots","head":"royal-laurel","face":"","mouth":"","staff":"briar-rapier"},

	"Willowmere Court": {"top":"willow-silk-coat","pants":"lotusweave-trousers","feet":"reedlace-boots","head":"shellkeeper-circlet","face":"pearlveil-mask","mouth":"","staff":"tidebell-staff"},
	"Shellwright Envoy": {"top":"reedmantle","pants":"lotusweave-trousers","feet":"reedlace-boots","head":"shellkeeper-circlet","face":"","mouth":"riversong-whistle","staff":"silver-reedhook"},
	"Lanternkeeper": {"top":"willow-silk-coat","pants":"reed-trousers","feet":"lantern-treads","head":"willowleaf-cap","face":"pearlveil-mask","mouth":"riversong-whistle","staff":"foxfire-staff"},
	"Willowmere Naturalist": {"top":"reedmantle","pants":"orchard-breeches","feet":"mudstep-boots","head":"willowleaf-cap","face":"reedglass-mask","mouth":"reed-whistle","staff":"tidebell-staff"},
	"Silverwind Courier": {"top":"moonweave-coat","pants":"moon-trousers","feet":"frost-treads","head":"twilight-cap","face":"silver-spectacles","mouth":"","staff":"silver-reedhook"},
	"Emberbell Knight": {"top":"amberplate","pants":"amber-breeches","feet":"brassstep-boots","head":"amber-greathelm","face":"","mouth":"","staff":"amber-maul"},
	"Amber Artisan": {"top":"amberplate","pants":"amber-breeches","feet":"brassstep-boots","head":"sunleaf-circlet","face":"silver-spectacles","mouth":"amber-whistle","staff":"amber-maul"},
	"Moonweave Traveler": {"top":"moonweave-coat","pants":"moon-trousers","feet":"frost-treads","head":"twilight-cap","face":"moonstone-mask","mouth":"","staff":"moonfire-staff"},
	"Rosewood Sentinel": {"top":"rosewood-cloak","pants":"amber-breeches","feet":"brassstep-boots","head":"amber-greathelm","face":"","mouth":"","staff":"sunleaf-blade"},
	"Orchard Boughs": {"top": "barkplate", "pants": "orchard-breeches", "feet": "acorn-boots",
		"head": "acorn-circlet", "face": "", "mouth": "", "staff": "rootbound-staff"},
	"Weeping Roots": {"top": "reedmantle", "pants": "reed-trousers", "feet": "mudstep-boots",
		"head": "", "face": "", "mouth": "", "staff": "tidebell-staff"},
	"Fogwood": {"top": "mistward-mantle", "pants": "dusk-trousers", "feet": "lantern-treads",
		"head": "mistcap", "face": "", "mouth": "", "staff": "foxfire-staff"},
	# Regional craft-trail ensembles; visual only, assembled from existing layers.
	"Pealwood Keeper": {"top": "barkplate", "pants": "orchard-breeches", "feet": "lantern-treads",
		"head": "acorn-circlet", "face": "brass-spectacles", "mouth": "grass-blade", "staff": "rootbound-staff"},
	"Starweave Pilgrim": {"top": "mistward-mantle", "pants": "dusk-trousers", "feet": "acorn-boots",
		"head": "mistcap", "face": "", "mouth": "reed-whistle", "staff": "foxfire-staff"},
	"Fogwarden": {"top": "reedmantle", "pants": "reed-trousers", "feet": "mudstep-boots",
		"head": "bellward-greathelm", "face": "", "mouth": "", "staff": "tidebell-staff"},
	# Far Reaches field outfits remix existing original layers; no new gear stats.
	"Reedmarsh": {"top": "reedmantle", "pants": "reed-trousers", "feet": "mudstep-boots",
		"head": "hushwood-hood", "face": "", "mouth": "reed-whistle", "staff": "tidebell-staff"},
	"Amber Fields": {"top": "barkplate", "pants": "orchard-breeches", "feet": "acorn-boots",
		"head": "acorn-circlet", "face": "brass-spectacles", "mouth": "", "staff": "rootbound-staff"},
	"Glasswater Shore": {"top": "mistward-mantle", "pants": "dusk-trousers", "feet": "lantern-treads",
		"head": "mistcap", "face": "porcelain-mask", "mouth": "", "staff": "tidebell-staff"},
	"Emberdeep": {"top": "barkplate", "pants": "dusk-trousers", "feet": "lantern-treads",
		"head": "bellward-greathelm", "face": "", "mouth": "", "staff": "foxfire-staff"},
	"Starfall Heights": {"top": "mistward-mantle", "pants": "orchard-breeches", "feet": "acorn-boots",
		"head": "acorn-circlet", "face": "brass-spectacles", "mouth": "", "staff": "foxfire-staff"},
	"The Silent Root": {"top": "reedmantle", "pants": "dusk-trousers", "feet": "mudstep-boots",
		"head": "hushwood-hood", "face": "", "mouth": "", "staff": "rootbound-staff"}
}

## Web export leaves art/field_wardrobe out; this names the optional pack family holding a piece.
## Renaissance and heritage pieces have their own packs and return "".
static var _groups := {}   # memo: the web build asks for every frame drawn
static func art_group(key: String) -> String:
	if not _groups.has(key):
		_groups[key] = _find_group(key)
	return _groups[key]

static func _find_group(key: String) -> String:
	if key == "covered-body-base":
		return "fieldtrim"
	if key == "" or key in RENAISSANCE or key in HERITAGE:
		return ""
	for slot in ORIGINAL_GEAR_ART:
		if key in ORIGINAL_GEAR_ART[slot].values():
			return "gear" if slot in ["top", "cloak"] else "geartrim"
	for slot in OPTIONS:
		if OPTIONS[slot].has(key):
			return "field" if slot in ["top", "pants"] else "fieldtrim"
	return ""

## Every piece stored in art/field_wardrobe that belongs to one family.
static func group_keys(group: String) -> Array[String]:
	var keys: Array[String] = ["covered-body-base"]
	for slot in OPTIONS:
		for key: String in OPTIONS[slot]:
			keys.append(key)
	for slot in ORIGINAL_GEAR_ART:
		for key: String in ORIGINAL_GEAR_ART[slot].values():
			keys.append(key)
	var result: Array[String] = []
	for key in keys:
		if art_group(key) == group and not key in result:
			result.append(key)
	return result

## Original equipped pieces are display-only and are never stored as cosmetic unlocks.
## The legacy seven-field wire format remains unchanged unless an original cloak is worn.
const ORIGINAL_GEAR_ART := {
	"staff":{"w_lebellia_staff": "lebellia-heartroot-scepter", "w_lebellia_sword": "lebellia-crownblade", "w_lebellia_bow": "lebellia-bannerbow", "w_lebellia_hammer": "lebellia-council-maul", "w_lebellia_hook": "lebellia-charterhook"},
	"top":{"chimecross_seedkeeper_vest":"chimecross-seedkeeper-vest","chimecross_reedrunner_harness":"chimecross-reedrunner-harness","chimecross_oakbell_cuirass":"chimecross-oakbell-cuirass","innerroads_kiteweaver_tunic":"innerroads-kiteweaver-tunic","innerroads_rimeglass_jack":"innerroads-rimeglass-jack","innerroads_thunderkeel_plate":"innerroads-thunderkeel-plate","lebellia_inkscribe_coat":"lebellia-inkscribe-coat","lebellia_chorusmarshal_doublet":"lebellia-chorusmarshal-doublet","lebellia_council_aegis":"lebellia-council-aegis","underroot_mothlight_smock":"underroot-mothlight-smock","underroot_archive_spine_harness":"underroot-archive-spine-harness","underroot_veinlight_bastion":"underroot-veinlight-bastion"},
	"head":{"chimecross_bellflower_cap":"chimecross-bellflower-cap","innerroads_kitecrest":"innerroads-kitecrest","lebellia_quill_circlet":"lebellia-quill-circlet","underroot_lenswarden_hood":"underroot-lenswarden-hood","chimecross_reedrunner_browband":"chimecross-reedrunner-browband","chimecross_oakbell_helm":"chimecross-oakbell-helm","innerroads_rimeglass_visor":"innerroads-rimeglass-visor","innerroads_thunderkeel_crest":"innerroads-thunderkeel-crest","lebellia_marshal_beret":"lebellia-marshal-beret","lebellia_council_diadem":"lebellia-council-diadem","underroot_mothlight_cap":"underroot-mothlight-cap","underroot_bastion_cage":"underroot-bastion-cage"},
	"feet":{"chimecross_rootstep_shoes":"chimecross-rootstep-shoes","innerroads_rimeclasp_sandals":"innerroads-rimeclasp-sandals","lebellia_procession_sabots":"lebellia-procession-sabots","underroot_boregrip_boots":"underroot-boregrip-boots","chimecross_reedrunner_striders":"chimecross-reedrunner-striders","chimecross_oakbell_sabatons":"chimecross-oakbell-sabatons","innerroads_rimeglass_treads":"innerroads-rimeglass-treads","innerroads_thunderkeel_boots":"innerroads-thunderkeel-boots","lebellia_marshal_marchers":"lebellia-marshal-marchers","lebellia_council_greaves":"lebellia-council-greaves","underroot_mothlight_slippers":"underroot-mothlight-slippers","underroot_bastion_crushers":"underroot-bastion-crushers"},
	"cloak":{"chimecross_petalshawl":"chimecross-petalshawl","innerroads_sailwing":"innerroads-sailwing","lebellia_banner_drape":"lebellia-banner-drape","underroot_lanternfold":"underroot-lanternfold","chimecross_reedrunner_rollcape":"chimecross-reedrunner-rollcape","chimecross_oakbell_backshield":"chimecross-oakbell-backshield","innerroads_rimeglass_frostveil":"innerroads-rimeglass-frostveil","innerroads_thunderkeel_stormtail":"innerroads-thunderkeel-stormtail","lebellia_marshal_pennant":"lebellia-marshal-pennant","lebellia_council_velvettrain":"lebellia-council-velvettrain","underroot_mothlight_dustveil":"underroot-mothlight-dustveil","underroot_bastion_shuttercape":"underroot-bastion-shuttercape"}
}
const ORIGINAL_GEAR_SLOTS := {"staff":"weapon","top":"armour","head":"head","feet":"boots","cloak":"cloak"}

static func equipped_art(look: Dictionary, gear: Dictionary) -> Dictionary:
	var choices := read(look)
	for slot in ORIGINAL_GEAR_SLOTS:
		if choices.get(slot, "") != "":
			continue
		if (slot == "top" and look.has("outfit")) or (slot == "head" and look.has("hat")):
			continue
		var id: Variant = gear.get(ORIGINAL_GEAR_SLOTS[slot], "")
		if id is String:
			var key: String = ORIGINAL_GEAR_ART[slot].get(id, "")
			if key != "":
				choices[slot] = key
	return choices

static func encode_equipped(look: Dictionary, gear: Dictionary, weapon_family: Variant) -> String:
	var choices := equipped_art(look, gear)
	var family: String = ("staff" if weapon_family else "") if weapon_family is bool else str(weapon_family)
	if WEAPON_FAMILIES.get(choices.staff,"") != family:
		choices.staff = ""
	var values := PackedStringArray()
	var active := false
	for slot in SLOTS:
		var value: String = choices[slot]
		values.append(value)
		active = active or value != ""
	var cloak: String = choices.get("cloak", "")
	if cloak != "":
		values.append(cloak)
		active = true
	return ",".join(values) if active else ""

static func is_closed_head(key: String) -> bool:
	return key in CLOSED_HEADS

## Exposed choices have defined defaults for both old saves and missing or unknown keys.
static func read(look: Dictionary) -> Dictionary:
	var stored: Variant = look.get(KEY)
	var choices := {}
	for slot in SLOTS:
		var value: Variant = stored.get(slot, "") if stored is Dictionary else ""
		choices[slot] = value if value is String and OPTIONS[slot].has(value) else ""
	return choices

static func _write(look: Dictionary, choices: Dictionary) -> void:
	var nonempty := {}
	for slot in SLOTS:
		var value: String = choices.get(slot, "")
		if value != "":
			nonempty[slot] = value
	if nonempty.is_empty():
		look.erase(KEY)
	else:
		look[KEY] = nonempty

## Return false for invalid slots/items; a valid selection can be reapplied.
static func set_slot(look: Dictionary, slot: String, key: String) -> bool:
	if not OPTIONS.has(slot) or (key != "" and not OPTIONS[slot].has(key)):
		return false
	var choices := read(look)
	choices[slot] = key
	_write(look, choices)
	return true

static func set_preset(look: Dictionary, preset: String) -> bool:
	if preset == "":
		look.erase(KEY)
		return true
	if not PRESETS.has(preset):
		return false
	_write(look, PRESETS[preset])
	return true

## Internal cache ID; old look IDs remain byte-for-byte unchanged when no field pieces apply.
static func encode(look: Dictionary, weapon_family: Variant) -> String:
	if not look.has(KEY):
		return ""
	var choice := read(look)
	var family: String = ("staff" if weapon_family else "") if weapon_family is bool else str(weapon_family)
	if WEAPON_FAMILIES.get(choice.staff,"") != family:
		choice.staff = ""
	var values := PackedStringArray()
	var active := false
	for slot in SLOTS:
		var value: String = choice[slot]
		values.append(value)
		active = active or value != ""
	return ",".join(values) if active else ""

static func decode(encoded: String) -> Dictionary:
	var values := encoded.split(",")
	var decoded := {}
	for index in mini(values.size(), SLOTS.size()):
		var slot: String = SLOTS[index]
		if OPTIONS[slot].has(values[index]) or values[index] in ORIGINAL_GEAR_ART.get(slot, {}).values():
			decoded[slot] = values[index]
	if values.size() == SLOTS.size() + 1 and values[SLOTS.size()] in ORIGINAL_GEAR_ART.cloak.values():
		decoded["cloak"] = values[SLOTS.size()]
	return decoded
