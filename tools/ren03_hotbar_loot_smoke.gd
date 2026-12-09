extends SceneTree
const Skills := preload("res://scripts/skills.gd")
const Loot := preload("res://scripts/loot_guide.gd")
const Data := preload("res://scripts/data.gd")
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
	var b := Skills.blank()
	b.loadout = ["0", "1", "2", "3"]
	Skills.normalize_slots(b)
	var ok: bool = b.loadout == ["0", "1", "2", "3", "", ""]
	ok = ok and not Skills.equip(b, 1, "4", 4)
	ok = ok and Skills.equip(b, 60, "4", 4) and Skills.equip(b, 60, "5", 5)
	ok = ok and not Skills.equip(b, 60, "4", 6)
	ok = ok and Skills.equip(b, 60, "0", 5) and b.loadout[0] == "5"
	var loaded: Variant = JSON.parse_string(JSON.stringify(b))
	Skills.normalize_slots(loaded)
	ok = ok and loaded.loadout == b.loadout
	for kind in Items.DROPS:
		var drop := Loot.material(kind)
		ok = ok and drop.id == Items.DROPS[kind] and Items.ITEMS.has(drop.id)
		ok = ok and Loot.material(kind, true).count == 2 and Loot.material(kind, true).chance == 1.0
		ok = ok and not Loot.sources(drop.id).is_empty()
	for kind in Data.ENEMIES:
		var foe: Dictionary = Data.ENEMIES[kind]
		if foe.has("guardian"):
			ok = ok and Loot.material(kind).count == 5 and Loot.gear_chance(kind) == 1.0
		elif foe.has("discord"):
			ok = ok and Loot.gear_chance(kind) == 0.06
		ok = ok and not Loot.summary(kind).is_empty()
	ok = ok and Loot.material("imp").chance == 0.75 and Loot.material("pealbud").chance == 1.0
	ok = ok and Loot.gear_tier(17) == 1 and Loot.gear_tier(18) == 2 and Loot.gear_tier(30) == 3 and Loot.gear_tier(42) == 4
	print("REN03_HOTBAR_LOOT_PASS" if ok else "REN03_HOTBAR_LOOT_FAIL")
	quit(0 if ok else 1)
