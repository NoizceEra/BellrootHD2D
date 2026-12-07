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
	],
	"bow": [
		{"id": "fern_flight", "name": "Second Feather", "level": 1, "path": "Fury", "tip": "Ricochet and chaining arrows find one additional foe per rank.", "max": 2},
		{"id": "fern_focus", "name": "Far Sight", "level": 16, "path": "Flow", "tip": "Bow shots and ranged volleys reach 9% farther per rank.", "max": 2},
		{"id": "fern_storm", "name": "Storm Quiver", "level": 40, "path": "Fury", "tip": "Volley and blast-arrow damage rises 12% per rank.", "max": 2},
	],
	"blades": [
		{"id": "zappa_tempo", "name": "Quick Clapper", "level": 1, "path": "Flow", "tip": "Close strikes recover 8% faster per rank.", "max": 2},
		{"id": "zappa_voltage", "name": "Rolling Thunder", "level": 16, "path": "Fury", "tip": "Chains and charges strike 10% harder per rank.", "max": 2},
		{"id": "zappa_ghost", "name": "Lightning Shadow", "level": 40, "path": "Flow", "tip": "Dashes and leaps recover 12% faster per rank.", "max": 2},
	],
	"hammer": [
		{"id": "bram_iron", "name": "Iron Toll", "level": 1, "path": "Guard", "tip": "Personal and party shields are 13% stronger per rank.", "max": 2},
		{"id": "bram_breaker", "name": "Cracking Peal", "level": 16, "path": "Fury", "tip": "Heavy close strikes and shockwaves gain 11% damage per rank.", "max": 2},
		{"id": "bram_fortress", "name": "Living Belfry", "level": 40, "path": "Guard", "tip": "Shield and party-shield cooldowns shorten by 10% per rank.", "max": 2},
	],
	"windhook": [
		{"id": "pip_grasp", "name": "Gale Grasp", "level": 1, "path": "Flow", "tip": "Pulls and frost fields grow 12% wider per rank.", "max": 2},
		{"id": "pip_rime", "name": "Lingering Rime", "level": 16, "path": "Guard", "tip": "Slow and freeze effects last 12% longer per rank.", "max": 2},
		{"id": "pip_sky", "name": "Windborne", "level": 40, "path": "Flow", "tip": "Leaps and pulls recharge 11% faster per rank.", "max": 2},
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
	return a
