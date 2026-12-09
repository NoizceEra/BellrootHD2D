## The Field Wardrobe changes art only. Gear and classic appearance remain separate.
const KEY := "field_wardrobe"
const SLOTS := ["top", "pants", "feet", "head", "face", "mouth", "staff"]
const SLOT_LABELS := {"top": "Top", "pants": "Pants", "feet": "Footwear", "head": "Headwear",
	"face": "Face", "mouth": "Mouth", "staff": "Weapon skin"}
const OPTIONS := {
	"top": {"barkplate": "Barkplate", "reedmantle": "Reedmantle", "mistward-mantle": "Mistward Mantle", "amberplate": "Amberplate", "moonweave-coat": "Moonweave Coat", "rosewood-cloak": "Rosewood Cloak", "willow-silk-coat": "Willow Silk Coat"},
	"pants": {"orchard-breeches": "Orchard Breeches", "reed-trousers": "Reed Trousers", "dusk-trousers": "Dusk Trousers", "amber-breeches": "Amber Breeches", "moon-trousers": "Moon Trousers", "lotusweave-trousers": "Lotusweave Trousers"},
	"feet": {"acorn-boots": "Acorn Boots", "mudstep-boots": "Mudstep Boots", "lantern-treads": "Lantern Treads", "brassstep-boots": "Brassstep Boots", "frost-treads": "Frost Treads", "reedlace-boots": "Reedlace Boots"},
	"head": {"acorn-circlet": "Acorn Circlet", "mistcap": "Mistcap", "hollow-harvest": "Hollow Harvest",
		"bellward-greathelm": "Bellward Greathelm", "hushwood-hood": "Hushwood Hood", "sunleaf-circlet": "Sunleaf Circlet", "twilight-cap": "Twilight Cap", "amber-greathelm": "Amber Greathelm", "willowleaf-cap": "Willowleaf Cap", "shellkeeper-circlet": "Shellkeeper Circlet"},
	"face": {"moss-carver-mask": "Moss-Carver Mask", "brass-spectacles": "Brass Spectacles", "porcelain-mask": "Porcelain Mask", "moonstone-mask": "Moonstone Mask", "silver-spectacles": "Silver Spectacles", "reedglass-mask": "Reedglass Mask", "pearlveil-mask": "Pearlveil Mask"},
	"mouth": {"reed-whistle": "Reed Whistle", "grass-blade": "Grass Blade", "amber-whistle": "Amber Whistle", "riversong-whistle": "Riversong Whistle"},
	"staff": {"rootbound-staff": "Rootbound Staff", "tidebell-staff": "Tidebell Staff", "foxfire-staff": "Foxfire Staff", "moonfire-staff": "Moonfire Staff", "sunleaf-blade": "Sunleaf Blade", "moonweave-bow": "Moonweave Bow", "amber-maul": "Amber Maul", "silver-reedhook": "Silver Reedhook"}
}
const CLOSED_HEADS := ["hollow-harvest", "bellward-greathelm", "hushwood-hood", "amber-greathelm"]
const WEAPON_FAMILIES := {"rootbound-staff":"staff","tidebell-staff":"staff","foxfire-staff":"staff","moonfire-staff":"staff","sunleaf-blade":"sword","moonweave-bow":"bow","amber-maul":"hammer","silver-reedhook":"hook"}
const PRESETS := {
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
		if OPTIONS[slot].has(values[index]):
			decoded[slot] = values[index]
	return decoded
