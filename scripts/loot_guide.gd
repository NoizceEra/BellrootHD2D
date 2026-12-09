extends RefCounted
## Single source for the solo monster reward rules and player-facing guide.
const Data := preload("res://scripts/data.gd")
const Items := preload("res://scripts/items.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Zones := preload("res://scripts/zones.gd")
const Weather := preload("res://scripts/weather.gd")
static func material(kind: String, elder := false) -> Dictionary:
	var foe: Dictionary = Data.ENEMIES.get(kind, {})
	if foe.has("guardian"):
		return {"id": "shard", "count": 5, "chance": 1.0}
	if not Items.DROPS.has(kind):
		return {}
	return {"id": Items.DROPS[kind], "count": 2 if elder else 1, "chance": 1.0 if elder or foe.has("discord") or foe.get("wild", false) else 0.75}

static func gear_chance(kind: String) -> float:
	var foe: Dictionary = Data.ENEMIES.get(kind, {})
	return 1.0 if foe.has("guardian") else (0.06 if foe.has("discord") else 0.0)

static func gear_tier(level: int) -> int:
	return 1 if level < 18 else (2 if level < 30 else (3 if level < 42 else 4))

static func gear_candidates(weapon: String, armour: String, tier: int) -> Array:
	var picks: Array = ["w_%s%d" % [weapon, tier], "a_%s%d" % [armour, tier]]
	for slot in ["head", "gloves", "boots", "ring", "amulet"]:
		picks.append("%s_%d" % [slot, tier])
	return picks

static func gear_source(item: String, weapon: String, armour: String) -> String:
	var tier: int = int(Items.ITEMS.get(item, {}).get("tier", 0))
	if tier < 1 or tier > 4 or not item in gear_candidates(weapon, armour, tier):
		return ""
	return "Guardian gear roll 100%%; Discord gear roll 6%%. Tier %d; exact item depends on your gear and ownership." % tier

static func habitats(kind: String, enemies: Array) -> PackedStringArray:
	var places := PackedStringArray()
	for e in enemies:
		if is_instance_valid(e) and e.kind == kind and e.home.z < 80.0:
			var region := Weather.zone_at(e.home)
			if not region in places:
				places.append(region)
	if Fen.FOES.values().any(func(d):return d.kind==kind) and not "Willowmere" in places:
		places.append("Willowmere")
	for dungeon in Zones.DUNGEONS.values():
		if kind in dungeon.foes or kind == dungeon.boss:
			if not dungeon.name in places:
				places.append(dungeon.name)
	return places

static func material_ids() -> Array:
	var ids: Array = []
	for kind in Data.ENEMIES:
		var drop := material(kind)
		var id: String = drop.get("id", "")
		if id != "" and not id in ids:
			ids.append(id)
	ids.sort_custom(func(a, b): return Items.ITEMS[a].name < Items.ITEMS[b].name)
	return ids

static func sources(item: String) -> PackedStringArray:
	var names := PackedStringArray()
	for kind in Data.ENEMIES:
		var drop := material(kind)
		if drop.get("id", "") == item:
			names.append("%s (%d%%, x%d)" % [Data.ENEMIES[kind].name, roundi(drop.chance * 100), drop.count])
	return names

static func summary(kind: String) -> String:
	var drop := material(kind)
	var lines := PackedStringArray()
	if not drop.is_empty():
		lines.append("%s x%d: %d%%" % [Items.ITEMS[drop.id].name, drop.count, roundi(drop.chance * 100)])
		if not Data.ENEMIES[kind].has("guardian"):
			lines.append("Elder variant: x2 guaranteed")
	var chance := gear_chance(kind)
	if chance > 0:
		lines.append("Gear: %d%% (level tier, unowned pieces preferred)" % roundi(chance * 100))
	lines.append("Chimes: 25% of actual XP, minimum 1")
	return "\n".join(lines)
