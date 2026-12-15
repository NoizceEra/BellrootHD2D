## Build rules: six starting-kit abilities, skills from two advancements (equip six), ranks, modifiers, and talents.
## A build is {"loadout": [6 ability ids], "ranks": {id: 0-3}, "mods": {id: mod}, "talents": {name: rank}}.
## Ability ids are strings "0".."5" for the starting kit, or "kit:n" for one learned from another kit.
## A build may also hold "learned" ids and "attrs" points. Weapon and armour are items (items.gd).

const Data := preload("res://scripts/data.gd")
const Paths := preload("res://scripts/paths.gd")
const CallingTraits := preload("res://scripts/calling_traits.gd")
const BranchMastery := preload("res://scripts/branch_mastery.gd")
const AdvancedArts := preload("res://scripts/advanced_arts.gd")
const OuterArts := preload("res://scripts/outer_mastery_arts.gd")
const FrontierArts := preload("res://scripts/frontier_techniques.gd")
const AcademyArts := preload("res://scripts/academy_arts.gd")
const LEVEL_CAP := 100
# Preserve original 1–50 progression. Beyond 50, stats grow more slowly
# and the extra points emphasize build variety rather than unchecked power.
static func growth_level(level:int)->float:
	return float(clampi(level,1,50))+float(maxi(0,clampi(level,1,LEVEL_CAP)-50))*.5

static func xp_needed(level:int)->int:
	return 60+level*60+maxi(0,level-50)*60

# Pure preview for checkpointed rewards; no partial level-up saves or VFX.
static func advance_xp(level:int,xp:int,earned:int)->Vector2i:
	var l:=clampi(level,1,LEVEL_CAP)
	var x:=maxi(0,xp)+maxi(0,earned)
	while l<LEVEL_CAP and x>=xp_needed(l):
		x-=xp_needed(l)
		l+=1
	return Vector2i(l,0 if l>=LEVEL_CAP else x)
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
		{"name": "Squall", "kind": "blast", "vfx": "squall", "dmg": 14, "cost": 28, "cd": 11.0, "range": 10.0, "radius": 3.2, "delay": 0.3, "ticks": 4, "status": "slow", "dur": 1.5, "tip": "Waves of sleet."},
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
	"disciplined_force": {"path": "Fury", "name": "Disciplined Force", "max": 3, "need": 4, "level": 16, "tip": "+5% damage per rank for single-target strikes, charges and bolts."},
	"wide_pressure": {"path": "Fury", "name": "Wide Pressure", "max": 2, "need": 7, "level": 40, "tip": "+8% damage per rank for area and chain abilities."},
	"deep_wells": {"path": "Guard", "name": "Deep Wells", "max": 3, "need": 4, "level": 16, "tip": "+8% healing and shield strength per rank. Also strengthens healing bells."},
	"field_aid": {"path": "Guard", "name": "Field Aid", "max": 2, "need": 7, "level": 40, "tip": "-7% cost per rank for heals, shields and healing bells."},
	"far_signal": {"path": "Flow", "name": "Far Signal", "max": 3, "need": 4, "level": 16, "tip": "+6% cast range per rank for bolts, blasts and chain skills."},
	"quick_footwork": {"path": "Flow", "name": "Quick Footwork", "max": 2, "need": 7, "level": 40, "tip": "-8% cooldown per rank for dashes, charges, pulls and leaps."},
	"fracture_sense": {"path":"Fury","name":"Fracture Sense","max":2,"need":9,"level":60,"tip":"+5% damage per rank to skills that apply a status."},
	"echo_reach": {"path":"Fury","name":"Echo Reach","max":2,"need":11,"level":80,"tip":"+1 chain target per rank."},
	"steadfast_song": {"path":"Guard","name":"Steadfast Song","max":2,"need":9,"level":60,"tip":"+6% shielding strength per rank."},
	"traveller_mercy": {"path":"Guard","name":"Traveller's Mercy","max":2,"need":11,"level":80,"tip":"+6% healing and resonance strength per rank."},
	"measured_breath": {"path":"Flow","name":"Measured Breath","max":2,"need":9,"level":60,"tip":"-4% cost per rank for all skills."},
	"wayfarer_step": {"path":"Flow","name":"Wayfarer's Step","max":2,"need":11,"level":80,"tip":"+5% dash and leap distance per rank."},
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

const SLOT_COUNT := 6

static func normalize_slots(build: Dictionary) -> void:
	var raw: Variant = build.get("loadout", ["0", "1", "2", "3"])
	var slots: Array = raw if raw is Array else ["0", "1", "2", "3"]
	while slots.size() < SLOT_COUNT:
		slots.append("")
	if slots.size() > SLOT_COUNT:
		slots.resize(SLOT_COUNT)
	build.loadout = slots

static func blank() -> Dictionary:
	return {"loadout": ["0", "1", "2", "3", "", ""], "ranks": {}, "mods": {}, "talents": {}, "learned": [], "attrs": {}}

static func attr(build: Dictionary, id: String) -> int:
	return int(build.get("attrs", {}).get(id, 0))

## Five to start, two more each level.
static func attr_points(build: Dictionary, level: int) -> int:
	var n := 5 + 2 * (mini(level,50) - 1) + maxi(0,mini(level,LEVEL_CAP)-50)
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
	if ATTRS.has(a.get("scales", "")):
		return a.scales
	if a.get("style", "") == "arrow" or a.kind == "dash":
		return "agility"
	return "might" if a.kind in ["strike", "charge", "nova", "pull", "leap"] else "spirit"

static func origin(cls: String, id: String) -> String:
	return id.get_slice(":", 0) if ":" in id else cls

static func index(id: String) -> int:
	var key := id.get_slice(":", 1) if ":" in id else id
	return int(key) if key.is_valid_int() else -1

static func base(cls: String, id: String) -> Dictionary:
	var from := origin(cls, id)
	var i := index(id)
	if i < 0 or not KITS.has(from):
		return {}
	if AcademyArts.includes(i):return AcademyArts.skill(i,from) if id==str(i) else {}
	if FrontierArts.includes(i):return FrontierArts.skill(from,i)
	if i>=OuterArts.FIRST:return OuterArts.skill(from,i)
	if i >= Paths.EXTRA_BASE_FIRST and i < Paths.EXTRA_ADVANCEMENT_FIRST:
		return AdvancedArts.extra_base(from, i - Paths.EXTRA_BASE_FIRST)
	if i >= Paths.FIRST:
		return Paths.skill(from, i)
	return Data.CLASSES[from].abilities[i] if i < 4 else EXTRAS[from][i - 4]

static func unlock_level(id: String) -> int:
	var i := index(id)
	if AcademyArts.includes(i):return AcademyArts.LEVELS[i-AcademyArts.FIRST] if id==str(i) else LEVEL_CAP+1
	if FrontierArts.includes(i):return FrontierArts.LEVELS[i-FrontierArts.FIRST]
	if i>=OuterArts.FIRST and i<OuterArts.END_INDEX:return OuterArts.LEVELS[i-OuterArts.FIRST]
	if i < 0 or i >= Paths.END_INDEX:
		return LEVEL_CAP + 1
	if i >= Paths.EXTRA_BASE_FIRST and i < Paths.EXTRA_ADVANCEMENT_FIRST:
		return 9 if i == Paths.EXTRA_BASE_FIRST else 12
	if i >= Paths.FIRST:
		return Paths.unlock_level(i)
	if ":" in id:
		return LEARN_LEVEL if i < 4 else EXTRA_LEVELS[1]
	return 1 if i < 4 else EXTRA_LEVELS[i - 4]

static func knows(build: Dictionary, id: String) -> bool:
	var i := index(id)
	if AcademyArts.includes(i):return id==str(i) and id in build.get("learned",[])
	if FrontierArts.includes(i):
		if ":" not in id:return id==str(i)
		return KITS.has(origin("",id)) and id==origin("",id)+":"+str(i) and id in build.get("learned",[])
	if i>=OuterArts.FIRST and i<OuterArts.END_INDEX:return ":" not in id and id==str(i)
	if i < 0 or i >= Paths.END_INDEX:
		return false
	if ":" not in id:
		return i < Paths.FIRST or (i >= Paths.EXTRA_BASE_FIRST and i < Paths.EXTRA_ADVANCEMENT_FIRST)
	var cls := origin("", id)
	if not KITS.has(cls):
		return false
	if i >= Paths.FIRST:
		# Ancient saves recorded only the old signature. Derive both skills
		# from permanent selected paths, with the old grant as a fallback.
		return id in build.get("granted", []) or id in Paths.earned_skills(cls, build)
	return id in build.get("learned", [])

## Cross-training is capped separately; old learned base abilities stay unrestricted.
static func frontier_borrowed_count(build:Dictionary)->int:
	var count:=0
	for id in build.get("learned",[]):
		if id is String and FrontierArts.includes(index(id)):count+=1
	return count

static func can_learn(build: Dictionary, level: int, id: String, cls:String="") -> bool:
	var i := index(id)
	var source:=origin("",id)
	if FrontierArts.includes(i):
		return KITS.has(cls) and KITS.has(source) and cls!=source and id==source+":"+str(i) and not knows(build,id) and level>=unlock_level(id) and points(build,level)>0 and frontier_borrowed_count(build)<FrontierArts.BORROW_LIMIT
	return ":" in id and KITS.has(source) and i >= 0 and i < Paths.FIRST and not knows(build, id) and level >= unlock_level(id) and points(build, level) > 0

static func learn(build: Dictionary, level: int, id: String, cls:String="") -> bool:
	if not can_learn(build, level, id, cls):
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
		if TALENTS.has(id) and TALENTS[id].path == path:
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

static func can_talent(build: Dictionary, level: int, id: String, cls: String = "") -> bool:
	if not TALENTS.has(id):
		var special: Dictionary = CallingTraits.get_trait(id)
		if special.is_empty():
			special = BranchMastery.get_trait(id)
			return not cls.is_empty() and BranchMastery.is_unlocked(cls, build, level, id) and points(build, level) > 0 and talent(build, id) < int(special.get("max", 0))
		return not cls.is_empty() and CallingTraits.is_unlocked(cls, build, level, id) and points(build, level) > 0 and talent(build, id) < int(special.get("max", 0))
	var t: Dictionary = TALENTS[id]
	return level >= int(t.get("level", 1)) and points(build, level) > 0 and talent(build, id) < t.max and path_points(build, t.path) >= t.need

static func path_capacity(path: String) -> int:
	var result := 0
	for entry in TALENTS.values():
		if entry.path == path:
			result += int(entry.max)
	return result

static func add_talent(build: Dictionary, level: int, id: String, cls: String = "") -> bool:
	if not can_talent(build, level, id, cls):
		return false
	build.talents[id] = talent(build, id) + 1
	return true

## Puts ability `id` into `slot`; if it is already equipped elsewhere the two swap.
static func equip(build: Dictionary, level: int, id: String, slot: int) -> bool:
	if not knows(build, id) or level < unlock_level(id) or slot < 0 or slot >= SLOT_COUNT:
		return false
	# Legacy saves have only old signature records. Preserve a newly
	# equipped derived skill through the existing respec/migration path.
	if index(id) >= Paths.FIRST and index(id)<Paths.END_INDEX:
		if not build.has("granted"):
			build.granted = []
		if not id in build.granted:
			build.granted.append(id)
	normalize_slots(build)
	var other: int = build.loadout.find(id)
	if other >= 0:
		build.loadout[other] = build.loadout[slot]
	build.loadout[slot] = id
	return true

## The ability as it actually casts, with ranks, modifier and talents applied.
static func effective(cls: String, build: Dictionary, id: String) -> Dictionary:
	var a: Dictionary = base(cls, id).duplicate()
	a.element = Data.CLASSES[origin(cls, id)].element
	a.visual_origin=origin(cls,id)
	a.visual_id=id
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
	var kind: String = a.kind
	if kind in ["strike", "charge", "bolt"]:
		a.dmg *= 1.0 + 0.05 * talent(build, "disciplined_force")
	elif kind in ["nova", "blast", "chain", "pull", "leap", "resonance"]:
		a.dmg *= 1.0 + 0.08 * talent(build, "wide_pressure")
	if kind in ["heal", "party_heal", "shield", "party_shield", "resonance"]:
		if a.has("amount"):
			a.amount *= 1.0 + 0.08 * talent(build, "deep_wells")
		a.cost *= 1.0 - 0.07 * talent(build, "field_aid")
	if kind in ["bolt", "blast", "chain"] and a.has("range"):
		a.range *= 1.0 + 0.06 * talent(build, "far_signal")
	if kind in ["dash", "charge", "pull", "leap"]:
		a.cd *= 1.0 - 0.08 * talent(build, "quick_footwork")
	if a.has("dmg") and a.has("status"):a.dmg*=1.0+.05*talent(build,"fracture_sense")
	if kind=="chain":a.jumps+=talent(build,"echo_reach")
	if kind in ["shield","party_shield"]:a.amount*=1.0+.06*talent(build,"steadfast_song")
	if kind in ["heal","party_heal","resonance"]:a.amount*=1.0+.06*talent(build,"traveller_mercy")
	a.cost*=1.0-.04*talent(build,"measured_breath")
	if kind in ["dash","leap"]:a.distance*=1.0+.05*talent(build,"wayfarer_step")
	a = CallingTraits.apply(cls, build, a)
	a = BranchMastery.apply(build, a)
	if FrontierArts.includes(index(id)) and ":" in id and origin(cls,id)!=cls:
		a.cost*=FrontierArts.BORROW_COST_MULT
		a.cd*=FrontierArts.BORROW_CD_MULT
	a.cost = roundi(a.cost)
	return a
