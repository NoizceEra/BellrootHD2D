extends RefCounted
## Optional, region-locked one-step field professions. No generated free resources,
## time gate, online state, race restrictions, or new required save fields.
const Items := preload("res://scripts/items.gd")
const ACTIONS := {
    "willow_cook": {"name":"Willowmere: Brew Lilyglass Broth","zone":"Willowmere","cost":{"lantern_amber":1,"wickthread":2},"output":"lantern_broth","count":1,"note":"A tidewatch recipe brewed from Fen materials."},
    "angling": {"name": "Angling: Prepare a Shore Meal", "zone": "Reedmarsh", "cost": {"feather": 2}, "output": "stew", "count": 1, "note": "A careful reedbank cast and a prepared meal; feathers are used as tackle."},
    "herbalism": {"name": "Herbalism: Steep Root Tonic", "zone": "Weeping Roots", "cost": {"bark": 2, "mist": 1}, "output": "tonic", "count": 1, "note": "Root and mist make a modest field remedy."},
    "archiving": {"name": "Archiving: Preserve Field Copies", "zone": "Amber Fields", "cost": {"feather": 1, "bark": 1}, "output": "coins", "count": 20, "note": "Local caretakers pay a small fee for legible copies of their records, not historical certainty."},
    "artisan": {"name": "Artisan: Prepare Ember Resin", "zone": "Emberdeep", "cost": {"pith": 2, "feather": 1}, "output": "ember_resin", "count": 1, "note": "Work a small salvaged core into usable resin."}
}

# Separate IDs preserve the four historical actions and their saved counters.
const SPECIALTIES := {
    "willow_salts": {"name":"Willowmere: Refine Lilyglass Salts","zone":"Willowmere","cost":{"lantern_amber":2,"wickthread":1},"output":"mire_salts","count":1,"note":"A journeyman preparation using gathered Fen materials.","parent":"willow_cook"},
    "angling_broth": {"name": "Angling: Lantern Broth", "zone": "Reedmarsh", "cost": {"lantern_amber": 2, "feather": 1}, "output": "lantern_broth", "count": 1, "note": "A local recipe for cold marsh evenings.", "parent": "angling"},
    "herbalism_salts": {"name": "Herbalism: Refine Mire Salts", "zone": "Weeping Roots", "cost": {"mist": 2, "bark": 1}, "output": "mire_salts", "count": 1, "note": "Refine gathered supplies into a crafting ingredient.", "parent": "herbalism"},
    "artisan_draught": {"name": "Artisan: Brew Kilnwake", "zone": "Emberdeep", "cost": {"kiln_pepper": 2, "pith": 1}, "output": "kilnwake", "count": 1, "note": "A restorative brew made from kiln harvests.", "parent": "artisan"}
}
const SPECIALTY_THRESHOLD := 5

static func action_for(id: String) -> Dictionary:
    return ACTIONS.get(id, SPECIALTIES.get(id, {}))

static func for_region(zone: String) -> Array:
    var ids: Array = ACTIONS.keys() + SPECIALTIES.keys()
    return ids.filter(func(k): return action_for(k).zone == zone)

static func count(flags: Dictionary, id: String) -> int:
    var records: Variant = flags.get("professions", {})
    if not records is Dictionary:
        return 0
    var value: Variant = records.get(id, 0)
    if not (value is int or value is float):
        return 0
    return maxi(0, int(value))

static func rank(flags: Dictionary, id: String) -> String:
    var completed := count(flags, id)
    if completed >= 15:
        return "Master"
    if completed >= SPECIALTY_THRESHOLD:
        return "Journeyman"
    if completed >= 1:
        return "Apprentice"
    return "Novice"

static func unlocked(flags: Dictionary, id: String) -> bool:
    if ACTIONS.has(id):
        return true
    return SPECIALTIES.has(id) and count(flags, SPECIALTIES[id].parent) >= SPECIALTY_THRESHOLD

static func can_do(flags: Dictionary, zone: String, id: String) -> bool:
    var action := action_for(id)
    if action.is_empty() or not unlocked(flags, id) or action.zone != zone:
        return false
    if not flags.has("bag") or not flags.bag is Dictionary:
        return false
    for item in action.cost:
        if Items.count(flags, item) < int(action.cost[item]):
            return false
    return true

static func perform(flags: Dictionary, zone: String, id: String) -> bool:
    if not can_do(flags, zone, id):
        return false
    var action := action_for(id)
    for item in action.cost:
        Items.add(flags, item, -int(action.cost[item]))
    if action.output == "coins":
        flags["coins"] = int(flags.get("coins", 0)) + int(action.count)
    else:
        Items.add(flags, action.output, int(action.count))
    if not flags.has("professions") or not flags.professions is Dictionary:
        flags["professions"] = {}
    flags.professions[id] = count(flags, id) + 1
    return true
