## The Field Wardrobe changes art only. Gear and classic appearance remain separate.
const KEY := "field_wardrobe"
const SLOTS := ["top", "pants", "feet", "head", "face", "mouth", "staff"]
const SLOT_LABELS := {"top": "Top", "pants": "Pants", "feet": "Footwear", "head": "Headwear",
	"face": "Face", "mouth": "Mouth", "staff": "Staff skin"}
const OPTIONS := {
	"top": {"barkplate": "Barkplate", "reedmantle": "Reedmantle", "mistward-mantle": "Mistward Mantle"},
	"pants": {"orchard-breeches": "Orchard Breeches", "reed-trousers": "Reed Trousers", "dusk-trousers": "Dusk Trousers"},
	"feet": {"acorn-boots": "Acorn Boots", "mudstep-boots": "Mudstep Boots", "lantern-treads": "Lantern Treads"},
	"head": {"acorn-circlet": "Acorn Circlet", "mistcap": "Mistcap", "hollow-harvest": "Hollow Harvest",
		"bellward-greathelm": "Bellward Greathelm", "hushwood-hood": "Hushwood Hood"},
	"face": {"moss-carver-mask": "Moss-Carver Mask", "brass-spectacles": "Brass Spectacles", "porcelain-mask": "Porcelain Mask"},
	"mouth": {"reed-whistle": "Reed Whistle", "grass-blade": "Grass Blade"},
	"staff": {"rootbound-staff": "Rootbound Staff", "tidebell-staff": "Tidebell Staff", "foxfire-staff": "Foxfire Staff"}
}
const CLOSED_HEADS := ["hollow-harvest", "bellward-greathelm", "hushwood-hood"]
const PRESETS := {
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
static func encode(look: Dictionary, use_staff: bool) -> String:
	if not look.has(KEY):
		return ""
	var choice := read(look)
	if not use_staff:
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
