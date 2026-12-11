#!/usr/bin/env python3
"""M25: read-only validation of actual Bellroot save.json snapshots.

Keeps the same required/optional contract as scripts/save_store.gd. Unknown
optional keys survive future versions; malformed known fields never pass.
"""
import argparse
import json
import math
from pathlib import Path

KNOWN_CLASSES = {
    "bellstaff", "bow", "blades", "hammer", "windhook",
    "priest", "fire", "archer", "lightning", "knight", "earth", "ice",
}
REQUIRED = {"class", "flags", "level", "xp", "pos"}
FLAG_OBJECTS = {
    "bag", "bank", "gear", "look", "quests", "mastery", "dungeons",
    "regional_resonance", "community_tiers", "community_gatherings",
    "chorus_encounters",
}
FLAG_ARRAYS = {
    "taken", "sluices", "chorlings", "bells_restored", "murmurs",
    "roster", "chests", "discovered_regions", "testimonies",
    "inspected_sites", "restored_sites",
}
FLAG_COUNTERS = {
    "coins", "bounty", "belfry", "sky_rep", "kills",
    "wood", "silver", "dew", "bank_chimes",
}
FLAG_BOOLEANS = {"talked", "rain_bell", "branch", "chorus", "cache", "warden", "done"}
FLAG_STRINGS = {"companion", "sky"}
COUNT_MAPS = {
    "bag", "bank", "mastery", "dungeons",
    "regional_resonance", "community_tiers", "community_gatherings", "chorus_encounters",
}
STRING_LISTS = FLAG_ARRAYS - {"murmurs", "roster"}


def whole(value, minimum=0):
    return (
        not isinstance(value, bool)
        and isinstance(value, (int, float))
        and math.isfinite(value)
        and value >= minimum
        and float(value).is_integer()
    )


def check_save(data):
    issues = []
    if not isinstance(data, dict):
        return ["save root must be a JSON object"]
    for name in sorted(REQUIRED - data.keys()):
        issues.append(f"missing required field: {name}")
    if data.get("class") not in KNOWN_CLASSES:
        issues.append("class must be a supported Bellroot or legacy class")
    if not whole(data.get("level"), 1):
        issues.append("level must be a finite positive integer")
    if not whole(data.get("xp")):
        issues.append("xp must be a finite nonnegative integer")
    pos = data.get("pos")
    if not isinstance(pos, list) or len(pos) != 2 or any(
        isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v)
        for v in pos
    ):
        issues.append("pos must contain two finite coordinates")

    for field in ("party", "waystones"):
        if field in data and (not isinstance(data[field], list)
                              or any(not isinstance(v, str) for v in data[field])):
            issues.append(f"{field} must be a string list")
    if "builds" in data and (
        not isinstance(data["builds"], dict)
        or any(not isinstance(k, str) or not isinstance(v, dict)
               for k, v in data["builds"].items())
    ):
        issues.append("builds must map string class IDs to objects")
    options = data.get("options", {})
    if not isinstance(options, dict):
        issues.append("options must be an object")
    else:
        for field in ("music", "shake", "numbers", "compact_hud"):
            if field in options and not isinstance(options[field], bool):
                issues.append(f"options.{field} must be boolean")
        for field in ("volume", "ui"):
            if field in options and (
                isinstance(options[field], bool)
                or not isinstance(options[field], (int, float))
                or not math.isfinite(options[field])
                or options[field] < 0
            ):
                issues.append(f"options.{field} must be finite and nonnegative")
        for field in ("touch", "ui_skin"):
            if field in options and not isinstance(options[field], str):
                issues.append(f"options.{field} must be text")

    flags = data.get("flags")
    if not isinstance(flags, dict):
        issues.append("flags must be an object")
        return issues
    # W23 keeps legacy total counts but validates newly earned unique seals.
    ren = flags.get("renaissance", {})
    if not isinstance(ren, dict):
        issues.append("flags.renaissance must be an object")
    else:
        allowed = ("siltvault", "sunken", "forge", "deep")
        seals = ren.get("expedition_seals", [])
        count = ren.get("expeditions", 0)
        valid_seals = (isinstance(seals, list) and all(isinstance(x, str) and x in allowed for x in seals)
                       and len(set(seals)) == len(seals) and whole(count) and count >= len(seals))
        if not valid_seals:
            issues.append("flags.renaissance expedition seals invalid")
        if "legacy_oath" in ren:
            sites = flags.get("restored_sites", [])
            if (ren["legacy_oath"] not in ("keepers", "wayfarers") or ren["legacy_oath"] != ren.get("pledge")
                    or not valid_seals or len(seals) != len(allowed) or not isinstance(sites, list)
                    or not all(x in sites for x in ("orchard_marker", "root_tablet", "fog_milestone", "rime_reliquary", "storm_lens"))):
                issues.append("flags.renaissance legacy oath requirements not met")
        if "oath_trial" in ren and (ren["oath_trial"] not in ("keepers", "wayfarers") or ren["oath_trial"] != ren.get("legacy_oath")):
            issues.append("flags.renaissance oath trial requirements not met")
    if "living_world" in flags:
        lw = flags["living_world"]
        sites = ("orchard_marker","root_tablet","fog_milestone","rime_reliquary","storm_lens")
        pets = ("drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime")
        if not isinstance(lw, dict) or set(lw)-{"commissions","evolved"}:
            issues.append("living_world shape invalid")
        else:
            commissions, evolved = lw.get("commissions",{}), lw.get("evolved",[])
            restored, tiers = flags.get("restored_sites",[]), flags.get("community_tiers",{})
            owned, bonds = flags.get("chorlings",[]), flags.get("chorling_bond",{})
            if not isinstance(commissions,dict) or any(
                site not in sites or not isinstance(rec,dict) or set(rec)!={"week","renown"}
                or not whole(rec["week"]) or not whole(rec["renown"],3) or rec["renown"]>15 or rec["renown"]%3
                or not isinstance(restored,list) or site not in restored or not isinstance(tiers,dict) or tiers.get(site)!=3
                for site,rec in commissions.items()):
                issues.append("living_world commissions invalid")
            if not isinstance(evolved,list) or any(
                not isinstance(pet,str) or pet not in pets or evolved.count(pet)!=1
                or not isinstance(owned,list) or pet not in owned or not isinstance(bonds,dict) or bonds.get(pet)!=30
                for pet in evolved):
                issues.append("living_world evolved companions invalid")
    for field in sorted(FLAG_OBJECTS):
        if field in flags and not isinstance(flags[field], dict):
            issues.append(f"flags.{field} must be an object")
    for field in sorted(FLAG_ARRAYS):
        if field in flags and not isinstance(flags[field], list):
            issues.append(f"flags.{field} must be an array")
    for field in sorted(FLAG_COUNTERS):
        if field in flags and not whole(flags[field]):
            issues.append(f"flags.{field} must be a nonnegative integer")
    for field in sorted(FLAG_BOOLEANS):
        if field in flags and not isinstance(flags[field], bool):
            issues.append(f"flags.{field} must be boolean")
    for field in sorted(FLAG_STRINGS):
        if field in flags and not isinstance(flags[field], str):
            issues.append(f"flags.{field} must be text")
    if isinstance(flags.get("sky", ""), str) and flags.get("sky", "") not in ("", "tie", "free"):
        issues.append("flags.sky must be unset, tie, or free")
    for field in sorted(COUNT_MAPS):
        mapping = flags.get(field, {})
        if isinstance(mapping, dict) and any(
            not isinstance(k, str) or not whole(v) for k, v in mapping.items()
        ):
            issues.append(f"flags.{field} must map text keys to nonnegative integers")
    gear = flags.get("gear", {})
    if isinstance(gear, dict) and any(
        not isinstance(k, str) or not isinstance(v, str) for k, v in gear.items()
    ):
        issues.append("flags.gear must map text keys to text values")
    look = flags.get("look", {})
    if isinstance(look, dict):
        for key, value in look.items():
            if not isinstance(key, str):
                issues.append("flags.look keys must be text")
            elif key == "field_wardrobe":
                if not isinstance(value, dict) or any(
                    not isinstance(slot, str) or not isinstance(item, str)
                    for slot, item in value.items()
                ):
                    issues.append("flags.look.field_wardrobe must map slots to text")
            elif not isinstance(value, str):
                issues.append(f"flags.look.{key} must be text")
    for field in sorted(STRING_LISTS):
        values = flags.get(field, [])
        if isinstance(values, list) and any(not isinstance(v, str) for v in values):
            issues.append(f"flags.{field} entries must be strings")
    murmurs = flags.get("murmurs", [])
    if isinstance(murmurs, list) and any(not whole(v) for v in murmurs):
        issues.append("flags.murmurs entries must be nonnegative integers")
    roster = flags.get("roster", [])
    if isinstance(roster, list):
        for index, member in enumerate(roster):
            if not isinstance(member, dict):
                issues.append(f"flags.roster[{index}] must be an object")
                continue
            if member.get("class") not in KNOWN_CLASSES:
                issues.append(f"flags.roster[{index}].class must be supported")
            for field in ("level", "xp"):
                if field not in member or not whole(member[field], 1 if field == "level" else 0):
                    issues.append(f"flags.roster[{index}].{field} must be a valid integer")
            if not isinstance(member.get("build"), dict):
                issues.append(f"flags.roster[{index}].build must be an object")
            mastery = member.get("mastery")
            if not isinstance(mastery, dict) or any(
                not isinstance(k, str) or not whole(v) for k, v in mastery.items()
            ):
                issues.append(f"flags.roster[{index}].mastery must be a count map")
            for field in ("weapon", "armour"):
                if not isinstance(member.get(field), str):
                    issues.append(f"flags.roster[{index}].{field} must be text")
    quests = flags.get("quests", {})
    if isinstance(quests, dict):
        for name, quest in quests.items():
            if not isinstance(name, str) or not isinstance(quest, dict):
                issues.append(f"flags.quests[{name!r}] must be an object")
                continue
            if "n" not in quest or not whole(quest["n"]):
                issues.append(f"flags.quests[{name!r}].n must be a nonnegative integer")
            if "done" not in quest or not isinstance(quest["done"], bool):
                issues.append(f"flags.quests[{name!r}].done must be boolean")
    return issues


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="+", type=Path,
                        help="JSON fixtures to validate (never modified)")
    args = parser.parse_args()
    failed = False
    for path in args.files:
        try:
            issues = check_save(json.loads(path.read_text(encoding="utf-8")))
        except (OSError, UnicodeError, ValueError, json.JSONDecodeError) as exc:
            issues = [f"unreadable or invalid JSON: {exc}"]
        if issues:
            failed = True
            print(f"FAIL {path}: " + "; ".join(issues))
        else:
            print(f"PASS {path}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
