extends RefCounted
## Calling-bound talent specializations across the full 1 / 16 / 40 progression.
## The existing Fury/Guard/Flow trees and all saved ability IDs are unchanged.
## A trait_data costs one regular talent point. Advancement traits also require
## a selected level-16 or level-40 path, never grant a path automatically.

const TRAITS := {
	"bellstaff": [
		{"id": "lumi_echo", "name": "Gentle Resonance", "level": 1, "path": "Guard", "tip": "Mending Peals and protective hymns restore or shield 12% more per rank.", "max": 2},
		{"id": "lumi_circle", "name": "Circle of Bells", "level": 16, "path": "Flow", "tip": "Resonance bells and area peals cover 16% more ground per rank.", "max": 2},
		{"id": "lumi_finale", "name": "Everlasting Chorus", "level": 40, "path": "Guard", "tip": "Party heals and shields recover 12% faster per rank.", "max": 2},
		{"id": "lumi_radiance", "name": "Golden Motes", "level": 1, "path": "Fury", "tip": "Luminous area attacks gain 8% power per rank.", "max": 2},
		{"id": "lumi_reserve", "name": "Quiet Benediction", "level": 8, "path": "Flow", "tip": "Support skills spend 6% less spirit per rank.", "max": 2},
		{"id": "lumi_lilt", "name": "Second Bellbeat", "level": 24, "path": "Flow", "tip": "Magical attack circles recharge 6% faster per rank.", "max": 2},
		{"id": "lumi_wayhouse", "name": "Wayhouse Keeper", "level": 70, "path": "Guard", "tip": "Healing arts restore 7% more per rank.", "max": 2},
		{"id": "lumi_shelter", "name": "Sheltering Refrain", "level": 90, "path": "Flow", "tip": "Shield arts cost 6% less per rank.", "max": 2},
	],
	"bow": [
		{"id": "fern_flight", "name": "Second Feather", "level": 1, "path": "Fury", "tip": "Ricochet and chaining arrows find one additional foe per rank.", "max": 2},
		{"id": "fern_focus", "name": "Far Sight", "level": 16, "path": "Flow", "tip": "Bow shots and ranged volleys reach 9% farther per rank.", "max": 2},
		{"id": "fern_storm", "name": "Storm Quiver", "level": 40, "path": "Fury", "tip": "Volley and blast-arrow damage rises 12% per rank.", "max": 2},
		{"id": "fern_pierce", "name": "Heartwood Piercer", "level": 1, "path": "Fury", "tip": "Precision and chain arrows hit 7% harder per rank.", "max": 2},
		{"id": "fern_brambles", "name": "Briar Patience", "level": 8, "path": "Guard", "tip": "Snaring attacks sustain their status 9% longer per rank.", "max": 2},
		{"id": "fern_escape", "name": "Quick Feather", "level": 24, "path": "Flow", "tip": "Evasive steps recover 8% faster per rank.", "max": 2},
		{"id": "fern_pin", "name": "Briar Snare", "level": 70, "path": "Guard", "tip": "Status effects on ranged arts last 7% longer per rank.", "max": 2},
		{"id": "fern_relay", "name": "Courier's Volley", "level": 90, "path": "Fury", "tip": "Chain attacks deal 6% more damage per rank.", "max": 2},
	],
	"blades": [
		{"id": "zappa_tempo", "name": "Quick Clapper", "level": 1, "path": "Flow", "tip": "Close strikes recover 8% faster per rank.", "max": 2},
		{"id": "zappa_voltage", "name": "Rolling Thunder", "level": 16, "path": "Fury", "tip": "Chains and charges strike 10% harder per rank.", "max": 2},
		{"id": "zappa_ghost", "name": "Lightning Shadow", "level": 40, "path": "Flow", "tip": "Dashes and leaps recover 12% faster per rank.", "max": 2},
		{"id": "zappa_edge", "name": "Silver Clapper", "level": 1, "path": "Fury", "tip": "Sword and rush attacks hit 8% harder per rank.", "max": 2},
		{"id": "zappa_arcs", "name": "Spiral Current", "level": 8, "path": "Flow", "tip": "Lightning chains reach one more target per rank.", "max": 2},
		{"id": "zappa_hide", "name": "Dusk Aegis", "level": 24, "path": "Guard", "tip": "Protective fields strengthen 9% per rank.", "max": 2},
		{"id": "zappa_slip", "name": "Crosswind Footwork", "level": 70, "path": "Flow", "tip": "Dashes and leaps travel 7% farther per rank.", "max": 2},
		{"id": "zappa_riposte", "name": "Twilight Edge", "level": 90, "path": "Fury", "tip": "Close strikes deal 6% more damage per rank.", "max": 2},
	],
	"hammer": [
		{"id": "bram_iron", "name": "Iron Toll", "level": 1, "path": "Guard", "tip": "Personal and party shields are 13% stronger per rank.", "max": 2},
		{"id": "bram_breaker", "name": "Cracking Peal", "level": 16, "path": "Fury", "tip": "Heavy close strikes and shockwaves gain 11% damage per rank.", "max": 2},
		{"id": "bram_fortress", "name": "Living Belfry", "level": 40, "path": "Guard", "tip": "Shield and party-shield cooldowns shorten by 10% per rank.", "max": 2},
		{"id": "bram_ground", "name": "Stonebreaker", "level": 1, "path": "Fury", "tip": "Stone shocks and shockwaves deal 8% more damage per rank.", "max": 2},
		{"id": "bram_circle", "name": "Rootward Reach", "level": 8, "path": "Flow", "tip": "Ground control covers 8% more area per rank.", "max": 2},
		{"id": "bram_mend", "name": "Steady Palm", "level": 24, "path": "Guard", "tip": "Wards and recovery gain 8% strength per rank.", "max": 2},
		{"id": "bram_watch", "name": "Watchkeeper", "level": 70, "path": "Guard", "tip": "Shields gain 7% strength per rank.", "max": 2},
		{"id": "bram_circlewatch", "name": "Stoneward Circle", "level": 90, "path": "Flow", "tip": "Shockwaves cover 6% more radius per rank.", "max": 2},
	],
	"windhook": [
		{"id": "pip_grasp", "name": "Gale Grasp", "level": 1, "path": "Flow", "tip": "Pulls and frost fields grow 12% wider per rank.", "max": 2},
		{"id": "pip_rime", "name": "Lingering Rime", "level": 16, "path": "Guard", "tip": "Slow and freeze effects last 12% longer per rank.", "max": 2},
		{"id": "pip_sky", "name": "Windborne", "level": 40, "path": "Flow", "tip": "Leaps and pulls recharge 11% faster per rank.", "max": 2},
		{"id": "pip_sleet", "name": "Rime Petals", "level": 1, "path": "Fury", "tip": "Frost storms gain 8% damage per rank.", "max": 2},
		{"id": "pip_chain", "name": "Gale Current", "level": 8, "path": "Flow", "tip": "Wind pulls and frost fields grow 8% wider per rank.", "max": 2},
		{"id": "pip_gust", "name": "Breezy Feet", "level": 24, "path": "Flow", "tip": "Wind movement and pulls cost 6% less per rank.", "max": 2},
		{"id": "pip_meadow", "name": "Meadow Current", "level": 70, "path": "Flow", "tip": "Pull arts cover 6% more radius per rank.", "max": 2},
		{"id": "pip_frostwake", "name": "Ridge Frost", "level": 90, "path": "Guard", "tip": "Blast and nova status effects last 7% longer per rank.", "max": 2},
	],
}

const EXTRA_EFFECTS := {
	"bellstaff": [
		{"id": "lumi_radiance", "key": "dmg", "power": 0.08, "kinds": ["nova", "blast", "resonance"]},
		{"id": "lumi_reserve", "key": "cost", "power": 0.06, "kinds": ["heal", "party_heal", "shield", "party_shield", "resonance"]},
		{"id": "lumi_lilt", "key": "cd", "power": 0.06, "kinds": ["chain", "blast", "nova", "resonance"]},
		{"id": "lumi_wayhouse", "key": "amount", "power": 0.07, "kinds": ["heal", "party_heal"]},
		{"id": "lumi_shelter", "key": "cost", "power": 0.06, "kinds": ["shield", "party_shield"]},
	],
	"bow": [
		{"id": "fern_pierce", "key": "dmg", "power": 0.07, "kinds": ["bolt", "chain"]},
		{"id": "fern_brambles", "key": "dur", "power": 0.09, "kinds": ["bolt", "blast", "nova"]},
		{"id": "fern_escape", "key": "cd", "power": 0.08, "kinds": ["dash"]},
		{"id": "fern_pin", "key": "dur", "power": 0.07, "kinds": ["bolt", "blast", "chain"]},
		{"id": "fern_relay", "key": "dmg", "power": 0.06, "kinds": ["chain"]},
	],
	"blades": [
		{"id": "zappa_edge", "key": "dmg", "power": 0.08, "kinds": ["strike", "charge"]},
		{"id": "zappa_arcs", "key": "jumps", "power": 1.0, "kinds": ["chain"]},
		{"id": "zappa_hide", "key": "amount", "power": 0.09, "kinds": ["shield", "party_shield"]},
		{"id": "zappa_slip", "key": "distance", "power": 0.07, "kinds": ["dash", "leap"]},
		{"id": "zappa_riposte", "key": "dmg", "power": 0.06, "kinds": ["strike"]},
	],
	"hammer": [
		{"id": "bram_ground", "key": "dmg", "power": 0.08, "kinds": ["nova", "blast"]},
		{"id": "bram_circle", "key": "radius", "power": 0.08, "kinds": ["nova", "pull", "blast"]},
		{"id": "bram_mend", "key": "amount", "power": 0.08, "kinds": ["heal", "shield", "party_shield"]},
		{"id": "bram_watch", "key": "amount", "power": 0.07, "kinds": ["shield", "party_shield"]},
		{"id": "bram_circlewatch", "key": "radius", "power": 0.06, "kinds": ["nova", "blast"]},
	],
	"windhook": [
		{"id": "pip_sleet", "key": "dmg", "power": 0.08, "kinds": ["blast", "nova"]},
		{"id": "pip_chain", "key": "radius", "power": 0.08, "kinds": ["pull", "blast", "nova"]},
		{"id": "pip_gust", "key": "cost", "power": 0.06, "kinds": ["leap", "dash", "pull"]},
		{"id": "pip_meadow", "key": "radius", "power": 0.06, "kinds": ["pull"]},
		{"id": "pip_frostwake", "key": "dur", "power": 0.07, "kinds": ["blast", "nova"]},
	],
}

static func all_for(cls: String) -> Array:
	return TRAITS.get(cls, [])

static func get_trait(id: String) -> Dictionary:
	for kit in TRAITS:
		for t in TRAITS[kit]:
			if t.id == id:
				var trait_data: Dictionary = t.duplicate()
				trait_data["class"] = kit
				trait_data["need"] = 0
				return trait_data
	return {}

static func is_unlocked(cls: String, build: Dictionary, level: int, id: String) -> bool:
	var t: Dictionary = get_trait(id)
	if t.is_empty() or t["class"] != cls or level < int(t.level):
		return false
	if int(t.level) >= 40 and str(build.get("path2", "")).is_empty():
		return false
	if int(t.level) >= 16 and str(build.get("path", "")).is_empty():
		return false
	return true

static func level_of(build: Dictionary) -> int:
	return 40 if str(build.get("path2", "")) != "" else (16 if str(build.get("path", "")) != "" else 1)

static func apply(cls: String, build: Dictionary, a: Dictionary) -> Dictionary:
	var t: Dictionary = build.get("talents", {})
	var kind: String = str(a.get("kind", ""))
	var arrow: bool = a.get("style", "") == "arrow"
	match cls:
		"bellstaff":
			if a.has("amount") and kind in ["heal", "party_heal", "shield", "party_shield"]:
				a.amount *= 1.0 + 0.12 * int(t.get("lumi_echo", 0))
			if a.has("radius") and kind in ["resonance", "nova", "blast"]:
				a.radius *= 1.0 + 0.16 * int(t.get("lumi_circle", 0))
			if kind in ["party_heal", "party_shield"]:
				a.cd *= 1.0 - 0.12 * int(t.get("lumi_finale", 0))
		"bow":
			if kind == "chain" and arrow:
				a.jumps += int(t.get("fern_flight", 0))
			if a.has("range") and arrow:
				a.range *= 1.0 + 0.09 * int(t.get("fern_focus", 0))
			if a.has("dmg") and kind == "blast" and arrow:
				a.dmg *= 1.0 + 0.12 * int(t.get("fern_storm", 0))
		"blades":
			if kind == "strike":
				a.cd *= 1.0 - 0.08 * int(t.get("zappa_tempo", 0))
			if a.has("dmg") and kind in ["chain", "charge"]:
				a.dmg *= 1.0 + 0.10 * int(t.get("zappa_voltage", 0))
			if kind in ["dash", "leap"]:
				a.cd *= 1.0 - 0.12 * int(t.get("zappa_ghost", 0))
		"hammer":
			if a.has("amount") and kind in ["shield", "party_shield"]:
				a.amount *= 1.0 + 0.13 * int(t.get("bram_iron", 0))
			if a.has("dmg") and kind in ["strike", "nova"]:
				a.dmg *= 1.0 + 0.11 * int(t.get("bram_breaker", 0))
			if kind in ["shield", "party_shield"]:
				a.cd *= 1.0 - 0.10 * int(t.get("bram_fortress", 0))
		"windhook":
			if a.has("radius") and kind in ["pull", "blast", "nova"]:
				a.radius *= 1.0 + 0.12 * int(t.get("pip_grasp", 0))
			if kind in ["pull", "blast", "nova", "leap"] and a.has("dur"):
				a.dur *= 1.0 + 0.12 * int(t.get("pip_rime", 0))
			if kind in ["pull", "leap"]:
				a.cd *= 1.0 - 0.11 * int(t.get("pip_sky", 0))
	for bonus in EXTRA_EFFECTS.get(cls, []):
		var ranks: int = clampi(int(t.get(bonus.id, 0)), 0, 2)
		var key: String = str(bonus.key)
		if ranks == 0 or not kind in bonus.kinds or not a.has(key):
			continue
		if key == "jumps":
			a[key] = int(a[key]) + ranks
		elif key in ["cd", "cost"]:
			a[key] = maxf(0.5 if key == "cd" else 1.0, float(a[key]) * (1.0 - float(bonus.power) * ranks))
		else:
			a[key] = float(a[key]) * (1.0 + float(bonus.power) * ranks)
	return a
