## Build rules: six abilities per class (equip four), ranks, one modifier each, and three talent paths.
## A build is {"loadout": [4 ability ids], "ranks": {id: 0-3}, "mods": {id: mod}, "talents": {name: rank}}.
## Ability ids are strings "0".."5" for the starting kit, or "kit:n" for one learned from another kit.
## A build may also hold "learned" ids and "attrs" points. Weapon and armour are items (items.gd).

const Data := preload("res://scripts/data.gd")
const Paths := preload("res://scripts/paths.gd")
const LEVEL_CAP := 50
const MAX_RANK := 3
const MOD_LEVEL := 4
const EXTRA_LEVELS := [3, 6]

const EXTRAS := {
	"bellstaff": [
		{"name": "Daybreak Ring", "kind": "nova", "dmg": 28, "cost": 22, "cd": 6.0, "radius": 3.6, "tip": "Light bursts around you."},
		{"name": "Guarding Note", "kind": "party_shield", "amount": 35, "cost": 30, "cd": 14.0, "tip": "Shields the whole party."}],
	"bow": [
		{"name": "Sleet Arrow", "kind": "bolt", "style": "arrow", "dmg": 28, "cost": 12, "cd": 3.0, "range": 14.0, "status": "slow", "dur": 4.0, "tip": "Heavy slowing shot."},
		{"name": "Burr Scatter", "kind": "nova", "dmg": 12, "cost": 14, "cd": 8.0, "radius": 3.2, "status": "slow", "dur": 4.0, "tip": "Slows everything close."}],
	"blades": [
		{"name": "Spark Fang", "kind": "chain", "dmg": 24, "cost": 18, "cd": 6.0, "range": 8.0, "jumps": 3, "tip": "Lightning leaps between foes."},
		{"name": "Static Guard", "kind": "shield", "amount": 40, "cost": 18, "cd": 11.0, "tip": "A crackling barrier."}],
	"hammer": [
		{"name": "Groundbell", "kind": "blast", "dmg": 52, "cost": 28, "cd": 10.0, "range": 8.0, "radius": 2.6, "delay": 0.6, "tip": "Call a great weight down."},
		{"name": "Second Breath", "kind": "heal", "amount": 60, "cost": 26, "cd": 14.0, "tip": "Catch your breath."}],
	"windhook": [
		{"name": "Squall", "kind": "blast", "dmg": 14, "cost": 28, "cd": 11.0, "range": 10.0, "radius": 3.2, "delay": 0.3, "ticks": 4, "status": "slow", "dur": 1.5, "tip": "Waves of sleet."},
		{"name": "Frost Cyclone", "kind": "nova", "dmg": 16, "cost": 20, "cd": 9.0, "radius": 3.6, "status": "freeze", "dur": 2.2, "tip": "Freezes everything close."}],
}

const MODS := {
	"splinter": {"name": "Splinter", "tip": "Also hits two nearby foes for half."},
	"heavy": {"name": "Heavy", "tip": "+60% damage, +60% cooldown."},
	"cleave": {"name": "Cleave", "tip": "Hits every foe beside the target."},
	"leech": {"name": "Leech", "tip": "Heals you for 35% of damage."},
	"wide": {"name": "Wide", "tip": "+40% radius."},
	"focused": {"name": "Focused", "tip": "+45% damage, -30% radius."},
	"forked": {"name": "Forked", "tip": "+3 targets."},
	"overload": {"name": "Overload", "tip": "+50% damage, -1 target."},
	"swift": {"name": "Swift", "tip": "-35% cooldown."},
	"greater": {"name": "Greater", "tip": "+50% strength, +30% cost."},
	"long": {"name": "Long", "tip": "+60% distance."},
	"guarded": {"name": "Guarded", "tip": "Grants a 35 point shield."},
}

const KIND_MODS := {
	"bolt": ["splinter", "heavy"], "strike": ["cleave", "leech"], "charge": ["cleave", "leech"],
	"nova": ["wide", "focused"], "blast": ["wide", "focused"], "chain": ["forked", "overload"],
	"heal": ["swift", "greater"], "party_heal": ["swift", "greater"], "shield": ["swift", "greater"],
	"party_shield": ["swift", "greater"], "dash": ["long", "guarded"],
	"resonance": ["wide", "focused"], "pull": ["wide", "focused"], "leap": ["long", "guarded"],
}

## "need" is how many points the same path must already hold.
const PATHS := ["Fury", "Guard", "Flow"]
const TALENTS := {
	"power": {"path": "Fury", "name": "Power", "max": 3, "need": 0, "tip": "+8% damage per rank."},
	"precision": {"path": "Fury", "name": "Precision", "max": 3, "need": 2, "tip": "+8% critical hit chance per rank (x1.75)."},
	"execute": {"path": "Fury", "name": "Executioner", "max": 1, "need": 4, "tip": "+40% damage to foes below 30% health."},
	"vigor": {"path": "Guard", "name": "Hardiness", "max": 3, "need": 0, "tip": "+10% health per rank."},
	"ward": {"path": "Guard", "name": "Ward", "max": 3, "need": 2, "tip": "-6% damage taken per rank."},
	"second_wind": {"path": "Guard", "name": "Second Wind", "max": 1, "need": 4, "tip": "Survive a killing blow, once a minute."},
	"focus": {"path": "Flow", "name": "Focus", "max": 3, "need": 0, "tip": "+20% resource regeneration per rank."},
	"haste": {"path": "Flow", "name": "Haste", "max": 3, "need": 2, "tip": "-7% cooldowns per rank."},
	"fleet": {"path": "Flow", "name": "Fleet Foot", "max": 1, "need": 4, "tip": "+20% move speed, dodge twice as often."},
}

## ---- starting kits, weapons, armour and attributes ----
const BASE_HP := 120.0
const LEARN_LEVEL := 2

const ATTRS := {
	"might": {"name": "Might", "tip": "+4% close-range damage."},
	"agility": {"name": "Agility", "tip": "+4% arrow damage, +1% crit, -1% cooldowns."},
	"spirit": {"name": "Spirit", "tip": "+4% spell damage, healing and shields, +3 resource."},
	"vigor": {"name": "Vigor", "tip": "+4% health."},
}

## "suits" is the kind of skill the weapon strengthens by MATCH_BONUS.
const WEAPONS := {
	"staff": {"name": "Bell Staff", "suits": "spirit", "tip": "+15% to spells, healing and shields."},
	"sword": {"name": "Chime Blade", "suits": "might", "crit": 0.06, "tip": "+15% close-range, +6% critical chance."},
	"hammer": {"name": "Chime Hammer", "suits": "might", "ward": 0.06, "tip": "+15% close-range, 6% damage resisted."},
	"hook": {"name": "Windhook", "suits": "might", "haste": 0.06, "tip": "+15% close-range, 6% faster recharge."},
	"bow": {"name": "Resonance Bow", "suits": "agility", "tip": "+15% to arrows and rolls."},
}
const MATCH_BONUS := 0.15

const ARMOUR := {
	"light": {"name": "Light", "outfit": "robe", "tip": "+10% move speed, -10% cooldowns.", "speed": 0.1, "haste": 0.1},
	"medium": {"name": "Medium", "outfit": "leather", "tip": "+10% health, +8% damage.", "hp": 0.1, "power": 0.08},
	"heavy": {"name": "Heavy", "outfit": "plate", "tip": "+22% health, 12% resist, -8% move speed.", "hp": 0.22, "ward": 0.12, "speed": -0.08},
}

## What each calling begins with. Everything here can be changed afterwards.
const KITS := {
	"bellstaff": {"weapon": "staff", "armour": "light", "hat": "hood", "attrs": {"spirit": 4, "vigor": 1}},
	"bow": {"weapon": "bow", "armour": "medium", "hat": "none", "attrs": {"agility": 4, "vigor": 1}},
	"blades": {"weapon": "sword", "armour": "medium", "hat": "none", "attrs": {"might": 3, "agility": 2}},
	"hammer": {"weapon": "hammer", "armour": "heavy", "hat": "helm", "attrs": {"might": 2, "vigor": 3}},
	"windhook": {"weapon": "hook", "armour": "medium", "hat": "none", "attrs": {"might": 3, "spirit": 2}},
}

static func blank() -> Dictionary:
	return {"loadout": ["0", "1", "2", "3"], "ranks": {}, "mods": {}, "talents": {}, "learned": [], "attrs": {}}

static func attr(build: Dictionary, id: String) -> int:
	return int(build.get("attrs", {}).get(id, 0))

## Five to start, two more each level.
static func attr_points(build: Dictionary, level: int) -> int:
	var n := 5 + 2 * (level - 1)
	for id in ATTRS:
		n -= attr(build, id)
	return n

static func add_attr(build: Dictionary, level: int, id: String, n: int) -> bool:
	if (n > 0 and attr_points(build, level) < n) or attr(build, id) + n < 0:
		return false
	if not build.has("attrs"):
		build.attrs = {}
	build.attrs[id] = attr(build, id) + n
	return true

## Which attribute a skill scales from.
static func school(a: Dictionary) -> String:
	if a.get("style", "") == "arrow" or a.kind == "dash":
		return "agility"
	return "might" if a.kind in ["strike", "charge", "nova", "pull", "leap"] else "spirit"

static func origin(cls: String, id: String) -> String:
	return id.get_slice(":", 0) if ":" in id else cls

static func index(id: String) -> int:
	return int(id.get_slice(":", 1) if ":" in id else id)

static func base(cls: String, id: String) -> Dictionary:
	var from := origin(cls, id)
	var i := index(id)
	if i >= Paths.FIRST:
		return Paths.skill(from, i)
	return Data.CLASSES[from].abilities[i] if i < 4 else EXTRAS[from][i - 4]

static func unlock_level(id: String) -> int:
	var i := index(id)
	if i >= Paths.FIRST:
		return Paths.LEVEL if i < Paths.SECOND else Paths.LEVEL2
	if ":" in id:
		return LEARN_LEVEL if i < 4 else EXTRA_LEVELS[1]
	return 1 if i < 4 else EXTRA_LEVELS[i - 4]

static func knows(build: Dictionary, id: String) -> bool:
	return not ":" in id or id in build.get("learned", []) or id in build.get("granted", [])

## Learning another kit's skill costs one skill point.
static func can_learn(build: Dictionary, level: int, id: String) -> bool:
	# signature skills come only from taking a path
	return index(id) < Paths.FIRST and not knows(build, id) and level >= unlock_level(id) and points(build, level) > 0

static func learn(build: Dictionary, level: int, id: String) -> bool:
	if not can_learn(build, level, id):
		return false
	if not build.has("learned"):
		build.learned = []
	build.learned.append(id)
	return true

static func spent(build: Dictionary) -> int:
	var n: int = build.mods.size() + build.get("learned", []).size()
	for v in build.ranks.values():
		n += int(v)
	for v in build.talents.values():
		n += int(v)
	return n

## One point per level, including the first.
static func points(build: Dictionary, level: int) -> int:
	return level - spent(build)

static func talent(build: Dictionary, id: String) -> int:
	return int(build.talents.get(id, 0))

static func path_points(build: Dictionary, path: String) -> int:
	var n := 0
	for id in build.talents:
		if TALENTS[id].path == path:
			n += int(build.talents[id])
	return n

static func can_rank(build: Dictionary, level: int, id: String) -> bool:
	return knows(build, id) and level >= unlock_level(id) and int(build.ranks.get(id, 0)) < MAX_RANK and points(build, level) > 0

static func rank_up(build: Dictionary, level: int, id: String) -> bool:
	if not can_rank(build, level, id):
		return false
	build.ranks[id] = int(build.ranks.get(id, 0)) + 1
	return true

## The first modifier on an ability costs a point; swapping afterwards is free.
static func set_mod(build: Dictionary, level: int, cls: String, id: String, mod: String) -> bool:
	if level < MOD_LEVEL or not knows(build, id) or level < unlock_level(id) or not mod in KIND_MODS[base(cls, id).kind]:
		return false
	if not build.mods.has(id) and points(build, level) <= 0:
		return false
	build.mods[id] = mod
	return true

static func can_talent(build: Dictionary, level: int, id: String) -> bool:
	var t: Dictionary = TALENTS[id]
	return points(build, level) > 0 and talent(build, id) < t.max and path_points(build, t.path) >= t.need

static func add_talent(build: Dictionary, level: int, id: String) -> bool:
	if not can_talent(build, level, id):
		return false
	build.talents[id] = talent(build, id) + 1
	return true

## Puts ability `id` into `slot`; if it is already equipped elsewhere the two swap.
static func equip(build: Dictionary, level: int, id: String, slot: int) -> bool:
	if not knows(build, id) or level < unlock_level(id) or slot < 0 or slot > 3:
		return false
	var other: int = build.loadout.find(id)
	if other >= 0:
		build.loadout[other] = build.loadout[slot]
	build.loadout[slot] = id
	return true

## The ability as it actually casts, with ranks, modifier and talents applied.
static func effective(cls: String, build: Dictionary, id: String) -> Dictionary:
	var a: Dictionary = base(cls, id).duplicate()
	a.element = Data.CLASSES[origin(cls, id)].element
	var rank := int(build.ranks.get(id, 0))
	a.cost = float(a.cost)
	for key in ["dmg", "amount"]:
		if a.has(key):
			a[key] = a[key] * (1.0 + 0.18 * rank)
	a.cd = a.cd * (1.0 - 0.06 * rank) * (1.0 - 0.07 * talent(build, "haste"))
	var mod: String = build.mods.get(id, "")
	a.mod = mod
	a.rank = rank
	match mod:
		"heavy":
			a.dmg *= 1.6
			a.cd *= 1.6
		"wide":
			a.radius *= 1.4
		"focused":
			a.dmg *= 1.45
			a.radius *= 0.7
		"forked":
			a.jumps += 3
		"overload":
			a.dmg *= 1.5
			a.jumps -= 1
		"swift":
			a.cd *= 0.65
		"greater":
			a.amount *= 1.5
			a.cost *= 1.3
		"long":
			a.distance *= 1.6
	a.cost = roundi(a.cost)
	return a
