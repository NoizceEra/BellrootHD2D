"""Writes scripts/paths.gd from the tables below."""
import json

def S(name, kind, tip, **kw):
    d = {"name": name, "kind": kind}
    d.update(kw)
    d["tip"] = tip
    return d

def J(id, name, attr, role, bonus, regalia, skill, then=None):
    d = {"id": id, "name": name, "attr": attr, "role": role, "bonus": bonus, "regalia": regalia, "skill": skill}
    if then:
        d["then"] = then
    return d

DATA = {
"bellstaff": [
  J("choirsage", "Choirsage", "spirit", "Great healer", {"cost": .12, "haste": .06}, "mantle~9fe8c8",
    S("Hymn of Renewal", "party_heal", "A vast mending song for the whole party.", amount=60, cost=40, cd=18.0), [
    J("seraph_cantor", "Seraph Cantor", "spirit", "Miracle healer", {"cost": .08, "haste": .06}, "wings~fff0b0",
      S("Ascending Chorus", "party_heal", "The song that raises the whole pond.", amount=105, cost=60, cd=26.0)),
    J("tidal_oracle", "Tidal Oracle", "vigor", "Standing wellspring", {"hp": .1, "cost": .06}, "halo~7ad8ff",
      S("Wellspring Bell", "resonance", "A great bell that mends and punishes for a long while.", dmg=22, amount=24, cost=55, cd=24.0, radius=4.6, ticks=8))]),
  J("dawnwarden", "Dawnwarden", "vigor", "Protector", {"hp": .15, "ward": .08}, "cape~ffd05a",
    S("Aegis Peal", "party_shield", "A dome of sound shields every frog.", amount=70, cost=36, cd=18.0), [
    J("sunbulwark", "Sunbulwark", "vigor", "Unbreakable", {"hp": .1, "ward": .08}, "crown~ffc43a",
      S("Sunwall", "party_shield", "A wall of dawn around every frog.", amount=125, cost=55, cd=26.0)),
    J("lightsworn", "Lightsworn", "might", "Holy warrior", {"power": .12, "ward": .05}, "halo~ffe27a",
      S("Judgement Ring", "nova", "Dawn breaks outward and stuns.", dmg=95, cost=48, cd=16.0, radius=4.4, status="stun", dur=1.5))]),
  J("starchime", "Starchime", "agility", "Battle caster", {"power": .12, "crit": .08}, "cape~7a8aff",
    S("Falling Stars", "chain", "Light leaps from foe to foe.", dmg=34, cost=28, cd=9.0, range=11.0, jumps=5), [
    J("comet_herald", "Comet Herald", "agility", "Burst caster", {"crit": .1, "power": .08}, "crown~9ab4ff",
      S("Comet Call", "blast", "A star comes down.", dmg=130, cost=52, cd=18.0, range=12.0, radius=3.6, delay=0.8, status="stun", dur=1.2)),
    J("nova_weaver", "Nova Weaver", "spirit", "Storm of light", {"power": .12, "cost": .06}, "halo~c49cff",
      S("Constellation", "chain", "Every foe becomes a point of light.", dmg=62, cost=48, cd=14.0, range=12.0, jumps=9))])],
"bow": [
  J("gloamstalker", "Gloamstalker", "agility", "Hunter", {"crit": .12, "speed": .06}, "cape~4a6a52",
    S("Dusk Mark", "bolt", "A hunting shot that lays the quarry open.", style="arrow", dmg=70, cost=24, cd=10.0, range=15.0, status="break", dur=6.0), [
    J("nightfeather", "Nightfeather", "agility", "Deadeye", {"crit": .12, "power": .06}, "veil~5a4a8a",
      S("Last Light", "bolt", "The one shot that ends the hunt.", style="arrow", dmg=170, cost=50, cd=18.0, range=17.0, status="break", dur=6.0)),
    J("thornwarden", "Thornwarden", "vigor", "Trapper", {"hp": .1, "ward": .06}, "antlers~8ac858",
      S("Bramble Field", "blast", "Thorns rain and hold everything fast.", style="arrow", dmg=30, cost=45, cd=18.0, range=13.0, radius=4.2, delay=0.3, ticks=5, status="slow", dur=3.0))]),
  J("skysplitter", "Skysplitter", "might", "Siege archer", {"power": .15, "hp": .06}, "banner~e8a040",
    S("Thunderfall Shot", "blast", "One great arrow, and the ground jumps.", style="arrow", dmg=66, cost=32, cd=13.0, range=13.0, radius=3.0, delay=0.7, status="stun", dur=1.2), [
    J("heavenpiercer", "Heavenpiercer", "might", "Colossus slayer", {"power": .12, "crit": .06}, "crown~ffb050",
      S("Sky Lance", "chain", "A shot that goes through everything.", style="arrow", dmg=105, cost=52, cd=15.0, range=16.0, jumps=6)),
    J("stormfletcher", "Stormfletcher", "agility", "Arrow storm", {"haste": .08, "crit": .06}, "wings~ffe34a",
      S("Monsoon Volley", "blast", "The sky empties its quiver.", style="arrow", dmg=40, cost=55, cd=18.0, range=14.0, radius=4.6, delay=0.4, ticks=6))]),
  J("echowarden", "Echowarden", "spirit", "Support archer", {"cost": .12, "haste": .08}, "mantle~6ad0c0",
    S("Singing Quiver", "resonance", "Arrows ring on, harming foes and mending friends.", dmg=13, amount=12, cost=32, cd=15.0, radius=3.6, ticks=6), [
    J("harmonist", "Grove Harmonist", "spirit", "Field healer", {"cost": .08, "hp": .06}, "antlers~ffe0a0",
      S("Green Refrain", "party_heal", "A woodland answer that mends all.", amount=90, cost=52, cd=22.0)),
    J("windchanter", "Windchanter", "agility", "Gale archer", {"speed": .08, "haste": .08}, "wings~a0f0ff",
      S("Tailwind Barrage", "chain", "Arrows ride the wind between foes.", style="arrow", dmg=55, cost=40, cd=11.0, range=15.0, jumps=7))])],
"blades": [
  J("mistleaper", "Mistleaper", "agility", "Trickster", {"speed": .12, "haste": .08}, "cape~a8d8e8",
    S("Mist Hop", "leap", "Vanish into mist and burst out ahead.", dmg=44, distance=7.0, cost=20, cd=7.0, radius=2.6, status="slow", dur=3.0), [
    J("veilwalker", "Veilwalker", "agility", "Untouchable", {"speed": .08, "crit": .08}, "veil~d0e8f0",
      S("Thousand Reflections", "nova", "A crowd of mist-frogs cuts at once.", dmg=105, cost=44, cd=14.0, radius=4.4, status="slow", dur=3.0)),
    J("phantom_tide", "Phantom Tide", "spirit", "Mist mage", {"cost": .08, "ward": .08}, "halo~8af0e0",
      S("Drowning Fog", "pull", "Fog drags them in and freezes them.", dmg=80, cost=46, cd=16.0, radius=8.0, status="freeze", dur=2.0))]),
  J("hushfang", "Hushfang", "might", "Assassin", {"crit": .12, "power": .08}, "cape~7a2a3a",
    S("Silent Knell", "charge", "One strike nobody hears coming.", dmg=78, cost=30, cd=12.0, range=9.0, status="break", dur=5.0), [
    J("deathbell", "Deathbell", "might", "Executioner", {"power": .12, "crit": .06}, "veil~c0304a",
      S("Final Toll", "charge", "The bell rings once for them.", dmg=185, cost=55, cd=18.0, range=10.0, status="break", dur=6.0)),
    J("shadowclapper", "Shadow Clapper", "agility", "Relentless", {"haste": .1, "speed": .06}, "crown~6a50a0",
      S("Cut the Echo", "strike", "A flurry too fast to count.", dmg=95, cost=30, cd=7.0, range=3.0, status="stun", dur=1.0))]),
  J("stormdancer", "Stormdancer", "spirit", "Storm adept", {"cost": .1, "power": .1}, "mantle~ffe34a",
    S("Tempest Waltz", "chain", "Lightning dances through the whole pack.", dmg=36, cost=28, cd=9.0, range=9.0, jumps=6), [
    J("thunder_regent", "Thunder Regent", "spirit", "Storm lord", {"power": .12, "cost": .06}, "crown~fff060",
      S("Crown of Lightning", "blast", "The storm obeys.", dmg=48, cost=55, cd=18.0, range=11.0, radius=4.2, delay=0.4, ticks=5, status="stun", dur=0.6)),
    J("sparkblade", "Sparkblade", "might", "Charged fighter", {"power": .08, "ward": .08}, "wings~ffd030",
      S("Ball Lightning", "nova", "Burst like a struck bell.", dmg=110, cost=44, cd=13.0, radius=4.2, status="stun", dur=1.2))])],
"hammer": [
  J("great_toller", "Great Toller", "vigor", "Bastion", {"hp": .15, "ward": .08}, "mantle~b0b8d0",
    S("The Great Toll", "shield", "A towering guard that draws every eye.", amount=130, cost=34, cd=18.0, taunt=9.0), [
    J("belfry_colossus", "Belfry Colossus", "vigor", "Living tower", {"hp": .12, "ward": .08}, "crown~d0d8f0",
      S("Tower Stance", "shield", "Nothing gets past.", amount=260, cost=50, cd=26.0, taunt=12.0)),
    J("oathkeeper", "Oathkeeper", "spirit", "Guardian of friends", {"ward": .06, "cost": .08}, "halo~f0e0b0",
      S("Shared Oath", "party_shield", "Your guard becomes everyone's.", amount=115, cost=52, cd=24.0))]),
  J("knellbreaker", "Knellbreaker", "might", "Breaker", {"power": .15, "crit": .06}, "banner~d04040",
    S("Doomstroke", "strike", "Everything behind one swing.", dmg=90, cost=34, cd=12.0, range=2.8, status="stun", dur=1.5), [
    J("worldringer", "Worldringer", "might", "Earthshaker", {"power": .14, "hp": .05}, "antlers~ff7040",
      S("World's End Toll", "nova", "The ground itself rings.", dmg=135, cost=60, cd=20.0, radius=5.2, status="stun", dur=2.0)),
    J("ironclapper", "Iron Clapper", "vigor", "Armoured brawler", {"hp": .08, "power": .08}, "crown~a05050",
      S("Anvil Drop", "leap", "Heavy things fall hard.", dmg=120, distance=6.0, cost=45, cd=14.0, radius=3.4, status="break", dur=6.0))]),
  J("hearthringer", "Hearthringer", "spirit", "War chanter", {"cost": .1, "hp": .08}, "banner~ff9a5a",
    S("Hearthsong", "party_heal", "A warm toll that puts the party back on its feet.", amount=48, cost=36, cd=17.0), [
    J("emberchoir", "Ember Choir", "spirit", "Battle healer", {"cost": .08, "haste": .06}, "halo~ff8a3a",
      S("Bonfire Hymn", "party_heal", "Warmth enough for everyone.", amount=92, cost=55, cd=22.0)),
    J("warbanner", "War Banner", "might", "Frontline captain", {"power": .1, "ward": .06}, "crown~ffa860",
      S("Rallying Peal", "resonance", "Plant the standard and hold.", dmg=34, amount=16, cost=50, cd=20.0, radius=4.4, ticks=7))])],
"windhook": [
  J("galebinder", "Galebinder", "spirit", "Force wielder", {"haste": .1, "cost": .08}, "mantle~8ac8ff",
    S("Eye of the Gale", "pull", "The wind drags everything in and holds it.", dmg=46, cost=32, cd=12.0, radius=8.5, status="stun", dur=1.5), [
    J("maelstrom", "Maelstrom Sovereign", "spirit", "Master of force", {"cost": .08, "power": .1}, "crown~60a0ff",
      S("Maelstrom", "pull", "Everything comes to you.", dmg=105, cost=55, cd=18.0, radius=10.0, status="stun", dur=2.2)),
    J("frostweaver", "Frostweaver", "vigor", "Winter warden", {"hp": .08, "ward": .08}, "antlers~c8f0ff",
      S("Stillwinter", "blast", "The air stops moving.", dmg=32, cost=52, cd=20.0, range=11.0, radius=4.6, delay=0.4, ticks=5, status="freeze", dur=1.2))]),
  J("skyreaver", "Skyreaver", "might", "Diver", {"power": .12, "ward": .06}, "cape~e06a50",
    S("Meteor Hook", "leap", "Come down like a falling bell.", dmg=74, distance=7.0, cost=32, cd=12.0, radius=3.4, status="stun", dur=1.2), [
    J("heavenfall", "Heavenfall", "might", "Sky destroyer", {"power": .12, "hp": .06}, "wings~ff7a5a",
      S("Starfall Plunge", "leap", "The highest jump, the worst landing.", dmg=160, distance=9.0, cost=55, cd=18.0, radius=4.4, status="stun", dur=1.8)),
    J("chainmaster", "Chainmaster", "agility", "Duelist", {"crit": .1, "haste": .06}, "veil~c08060",
      S("Reaping Arc", "strike", "A long hook that opens them up.", dmg=100, cost=34, cd=8.0, range=4.4, status="break", dur=6.0))]),
  J("zephyr", "Zephyr Strider", "agility", "Skirmisher", {"speed": .12, "crit": .1}, "cape~a0f0c0",
    S("Razor Wind", "nova", "A ring of cutting air.", dmg=48, cost=24, cd=8.0, radius=4.0, status="slow", dur=3.0), [
    J("tempest_dancer", "Tempest Dancer", "agility", "Whirlwind", {"speed": .08, "haste": .08}, "wings~c0ffd8",
      S("Cyclone Waltz", "nova", "A dance that scatters armies.", dmg=112, cost=44, cd=13.0, radius=5.0, status="slow", dur=3.0)),
    J("cloudmonk", "Cloud Monk", "spirit", "Calm wind", {"cost": .08, "hp": .08}, "halo~e8fff4",
      S("Breath of Sky", "heal", "One breath restores you or a friend.", amount=170, cost=48, cd=20.0))])],
}

HEAD = '''extends RefCounted
## Advanced classes. First advancement at level 16 (three per calling), second at 40 (two per first).
## The choice is permanent; only a paid reclass starts another. Generated by tools/gen_paths.py - edit there.
## A build holds "path", "path2" and "granted" (signature ability ids).

const LEVEL := 16
const LEVEL2 := 40
const NEED := 20       # attribute points asked by a first advancement
const NEED2 := 45      # and by a second
## Signature skills follow a calling's six ordinary ones: 6..8 first tier, 9..14 second.
const FIRST := 6
const SECOND := 9

'''

TAIL = '''
static func find(cls: String, id: String) -> Dictionary:
	for first in LIST[cls]:
		if first.id == id:
			return first
		for second in first.then:
			if second.id == id:
				return second
	return {}

static func tier(cls: String, id: String) -> int:
	for first in LIST[cls]:
		if first.id == id:
			return 1
	return 0 if find(cls, id).is_empty() else 2

## What this build may still choose from.
static func options(cls: String, build: Dictionary) -> Array:
	if build.get("path", "") == "":
		return LIST[cls]
	if build.get("path2", "") == "":
		return find(cls, build.path).then
	return []

static func level_for(cls: String, id: String) -> int:
	return LEVEL if tier(cls, id) == 1 else LEVEL2

static func need_for(cls: String, id: String) -> int:
	return NEED if tier(cls, id) == 1 else NEED2

static func meets(cls: String, build: Dictionary, level: int, id: String) -> bool:
	if not options(cls, build).any(func(p): return p.id == id):
		return false
	return level >= level_for(cls, id) and int(build.get("attrs", {}).get(find(cls, id).attr, 0)) >= need_for(cls, id)

static func skill_index(cls: String, id: String) -> int:
	for i in LIST[cls].size():
		if LIST[cls][i].id == id:
			return FIRST + i
		for j in 2:
			if LIST[cls][i].then[j].id == id:
				return SECOND + i * 2 + j
	return -1

static func skill_id(cls: String, id: String) -> String:
	return "%s:%d" % [cls, skill_index(cls, id)]

static func skill(cls: String, i: int) -> Dictionary:
	if i < SECOND:
		return LIST[cls][i - FIRST].skill
	return LIST[cls][(i - SECOND) / 2].then[(i - SECOND) % 2].skill

## The highest advancement taken, or {}.
static func current(cls: String, build: Dictionary) -> Dictionary:
	var id: String = build.get("path2", "")
	if id == "":
		id = build.get("path", "")
	return find(cls, id) if id != "" else {}

## Permanent: there is no way back except a reclass.
static func take(cls: String, build: Dictionary, level: int, id: String) -> bool:
	if not meets(cls, build, level, id):
		return false
	build["path" if tier(cls, id) == 1 else "path2"] = id
	if not build.has("granted"):
		build.granted = []
	build.granted.append(skill_id(cls, id))
	return true

static func bonus(cls: String, build: Dictionary, key: String) -> float:
	var total := 0.0
	for slot in ["path", "path2"]:
		var id: String = build.get(slot, "")
		if id != "":
			total += find(cls, id).get("bonus", {}).get(key, 0.0)
	return total

## The accessories a class wears: its own, and its first advancement's under a second.
static func regalia(cls: String, id: String) -> Array:
	var out: Array = []
	for first in LIST[cls]:
		if first.id == id:
			out = [first.regalia]
		for second in first.then:
			if second.id == id:
				out = [first.regalia, second.regalia]
	return out

static func describe_bonus(p: Dictionary) -> String:
	const WORDS := {"power": "damage", "hp": "health", "ward": "damage resisted", "haste": "faster cooldowns", "cost": "cheaper skills", "speed": "move speed", "crit": "critical chance"}
	var parts: Array = []
	for key in p.bonus:
		parts.append("+%d%% %s" % [roundi(p.bonus[key] * 100.0), WORDS[key]])
	return ", ".join(parts)
'''

def gd(v, depth=0):
    if isinstance(v, dict):
        if "then" in v:
            pad = "\t" * (depth + 1)
            inner = ",\n".join(pad + json.dumps(k) + ": " + gd(x, depth + 1) for k, x in v.items())
            return "{\n" + inner + "}"
        return "{" + ", ".join(json.dumps(k) + ": " + gd(x, depth) for k, x in v.items()) + "}"
    if isinstance(v, list):
        pad = "\t" * (depth + 1)
        return "[\n" + "".join(pad + gd(x, depth + 1) + ",\n" for x in v) + "\t" * depth + "]"
    if isinstance(v, float):
        return repr(v)
    return json.dumps(v)

body = "const LIST := {\n" + "".join('\t"%s": %s,\n' % (k, gd(v, 1)) for k, v in DATA.items()) + "}\n"
open("scripts/paths.gd", "w", encoding="utf-8", newline="\n").write(HEAD + body + TAIL)
print(sum(len(v) for v in DATA.values()), sum(len(j["then"]) for v in DATA.values() for j in v))
