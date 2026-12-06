extends RefCounted
## Optional, region-locked one-step field professions. No generated free resources,
## time gate, online state, race restrictions, or new required save fields.
const Items := preload("res://scripts/items.gd")
const ACTIONS := {
    "angling": {"name": "Angling: Prepare a Shore Meal", "zone": "Reedmarsh", "cost": {"feather": 2}, "output": "stew", "count": 1, "note": "A careful reedbank cast and a prepared meal; feathers are used as tackle."},
    "herbalism": {"name": "Herbalism: Steep Root Tonic", "zone": "Weeping Roots", "cost": {"bark": 2, "mist": 1}, "output": "tonic", "count": 1, "note": "Root and mist make a modest field remedy."},
    "archiving": {"name": "Archiving: Preserve Field Copies", "zone": "Amber Fields", "cost": {"feather": 1, "bark": 1}, "output": "coins", "count": 20, "note": "Local caretakers pay a small fee for legible copies of their records, not historical certainty."},
    "artisan": {"name": "Artisan: Prepare Ember Resin", "zone": "Emberdeep", "cost": {"pith": 2, "feather": 1}, "output": "ember_resin", "count": 1, "note": "Work a small salvaged core into usable resin."}
}

static func for_region(zone: String) -> Array:
    return ACTIONS.keys().filter(func(k): return ACTIONS[k].zone == zone)

static func count(flags: Dictionary, id: String) -> int:
    return int(flags.get("professions", {}).get(id, 0))

static func can_do(flags: Dictionary, zone: String, id: String) -> bool:
    if not ACTIONS.has(id) or ACTIONS[id].zone != zone:
        return false
    if not flags.has("bag") or not flags.bag is Dictionary:
        return false
    for item in ACTIONS[id].cost:
        if Items.count(flags, item) < int(ACTIONS[id].cost[item]):
            return false
    return true

static func perform(flags: Dictionary, zone: String, id: String) -> bool:
    if not can_do(flags, zone, id):
        return false
    var action: Dictionary = ACTIONS[id]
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
