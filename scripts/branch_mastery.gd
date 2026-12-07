extends RefCounted
## Branch-exclusive masteries. Point-cost, no new ability IDs or save format.
const Paths := preload("res://scripts/paths.gd")

const DATA := {
	"branch_choirsage": {"id": "branch_choirsage", "name": "Comforting Cadence", "path": "Flow", "key": "cd", "power": 0.07, "level": 16, "branch": "choirsage", "max": 2, "tip": "Comforting Cadence improves 7% recharge speed per rank."},
	"branch_dawnwarden": {"id": "branch_dawnwarden", "name": "Shelter Chime", "path": "Guard", "key": "amount", "power": 0.1, "level": 16, "branch": "dawnwarden", "max": 2, "tip": "Shelter Chime improves 10% healing and wards per rank."},
	"branch_starchime": {"id": "branch_starchime", "name": "Astral Measure", "path": "Fury", "key": "dmg", "power": 0.1, "level": 16, "branch": "starchime", "max": 2, "tip": "Astral Measure improves 10% attack power per rank."},
	"branch_gloamstalker": {"id": "branch_gloamstalker", "name": "Quarry Sense", "path": "Fury", "key": "dmg", "power": 0.1, "level": 16, "branch": "gloamstalker", "max": 2, "tip": "Quarry Sense improves 10% attack power per rank."},
	"branch_skysplitter": {"id": "branch_skysplitter", "name": "Siege Rhythm", "path": "Fury", "key": "range", "power": 0.08, "level": 16, "branch": "skysplitter", "max": 2, "tip": "Siege Rhythm improves 8% reach per rank."},
	"branch_echowarden": {"id": "branch_echowarden", "name": "Living Refrain", "path": "Guard", "key": "amount", "power": 0.1, "level": 16, "branch": "echowarden", "max": 2, "tip": "Living Refrain improves 10% healing and wards per rank."},
	"branch_mistleaper": {"id": "branch_mistleaper", "name": "Smoke Trail", "path": "Flow", "key": "cd", "power": 0.08, "level": 16, "branch": "mistleaper", "max": 2, "tip": "Smoke Trail improves 8% recharge speed per rank."},
	"branch_hushfang": {"id": "branch_hushfang", "name": "Silent Edge", "path": "Fury", "key": "dmg", "power": 0.1, "level": 16, "branch": "hushfang", "max": 2, "tip": "Silent Edge improves 10% attack power per rank."},
	"branch_stormdancer": {"id": "branch_stormdancer", "name": "Thunder Meter", "path": "Flow", "key": "jumps", "power": 1.0, "level": 16, "branch": "stormdancer", "max": 2, "tip": "Thunder Meter improves one extra chain targets per rank."},
	"branch_great_toller": {"id": "branch_great_toller", "name": "Belfry Anchor", "path": "Guard", "key": "amount", "power": 0.12, "level": 16, "branch": "great_toller", "max": 2, "tip": "Belfry Anchor improves 12% healing and wards per rank."},
	"branch_knellbreaker": {"id": "branch_knellbreaker", "name": "Deep Crack", "path": "Fury", "key": "dmg", "power": 0.11, "level": 16, "branch": "knellbreaker", "max": 2, "tip": "Deep Crack improves 11% attack power per rank."},
	"branch_hearthringer": {"id": "branch_hearthringer", "name": "Hearthsong", "path": "Guard", "key": "amount", "power": 0.1, "level": 16, "branch": "hearthringer", "max": 2, "tip": "Hearthsong improves 10% healing and wards per rank."},
	"branch_galebinder": {"id": "branch_galebinder", "name": "Gale Snare", "path": "Flow", "key": "radius", "power": 0.09, "level": 16, "branch": "galebinder", "max": 2, "tip": "Gale Snare improves 9% area coverage per rank."},
	"branch_skyreaver": {"id": "branch_skyreaver", "name": "Sky Hunt", "path": "Fury", "key": "dmg", "power": 0.1, "level": 16, "branch": "skyreaver", "max": 2, "tip": "Sky Hunt improves 10% attack power per rank."},
	"branch_zephyr": {"id": "branch_zephyr", "name": "Featherstep", "path": "Flow", "key": "cd", "power": 0.08, "level": 16, "branch": "zephyr", "max": 2, "tip": "Featherstep improves 8% recharge speed per rank."},
	"branch_seraph_cantor": {"id": "branch_seraph_cantor", "name": "Mercy Above", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "seraph_cantor", "max": 2, "tip": "Mercy Above improves 12% healing and wards per rank."},
	"branch_tidal_oracle": {"id": "branch_tidal_oracle", "name": "Springflow", "path": "Flow", "key": "radius", "power": 0.1, "level": 40, "branch": "tidal_oracle", "max": 2, "tip": "Springflow improves 10% area coverage per rank."},
	"branch_sunbulwark": {"id": "branch_sunbulwark", "name": "Unbroken Day", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "sunbulwark", "max": 2, "tip": "Unbroken Day improves 12% healing and wards per rank."},
	"branch_lightsworn": {"id": "branch_lightsworn", "name": "Sunstrike", "path": "Fury", "key": "dmg", "power": 0.12, "level": 40, "branch": "lightsworn", "max": 2, "tip": "Sunstrike improves 12% attack power per rank."},
	"branch_comet_herald": {"id": "branch_comet_herald", "name": "Falling Omen", "path": "Fury", "key": "dmg", "power": 0.13, "level": 40, "branch": "comet_herald", "max": 2, "tip": "Falling Omen improves 13% attack power per rank."},
	"branch_nova_weaver": {"id": "branch_nova_weaver", "name": "Star Lattice", "path": "Flow", "key": "jumps", "power": 1.0, "level": 40, "branch": "nova_weaver", "max": 2, "tip": "Star Lattice improves one extra chain targets per rank."},
	"branch_nightfeather": {"id": "branch_nightfeather", "name": "Last Feather", "path": "Fury", "key": "dmg", "power": 0.13, "level": 40, "branch": "nightfeather", "max": 2, "tip": "Last Feather improves 13% attack power per rank."},
	"branch_thornwarden": {"id": "branch_thornwarden", "name": "Briar Sanctuary", "path": "Guard", "key": "radius", "power": 0.1, "level": 40, "branch": "thornwarden", "max": 2, "tip": "Briar Sanctuary improves 10% area coverage per rank."},
	"branch_heavenpiercer": {"id": "branch_heavenpiercer", "name": "Skyreach", "path": "Flow", "key": "range", "power": 0.1, "level": 40, "branch": "heavenpiercer", "max": 2, "tip": "Skyreach improves 10% reach per rank."},
	"branch_stormfletcher": {"id": "branch_stormfletcher", "name": "Storm Quivermaster", "path": "Fury", "key": "dmg", "power": 0.12, "level": 40, "branch": "stormfletcher", "max": 2, "tip": "Storm Quivermaster improves 12% attack power per rank."},
	"branch_harmonist": {"id": "branch_harmonist", "name": "Rooted Melody", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "harmonist", "max": 2, "tip": "Rooted Melody improves 12% healing and wards per rank."},
	"branch_windchanter": {"id": "branch_windchanter", "name": "Tailwind Current", "path": "Flow", "key": "cd", "power": 0.09, "level": 40, "branch": "windchanter", "max": 2, "tip": "Tailwind Current improves 9% recharge speed per rank."},
	"branch_veilwalker": {"id": "branch_veilwalker", "name": "Mirrored Motion", "path": "Flow", "key": "cd", "power": 0.09, "level": 40, "branch": "veilwalker", "max": 2, "tip": "Mirrored Motion improves 9% recharge speed per rank."},
	"branch_phantom_tide": {"id": "branch_phantom_tide", "name": "Deepening Mist", "path": "Flow", "key": "radius", "power": 0.1, "level": 40, "branch": "phantom_tide", "max": 2, "tip": "Deepening Mist improves 10% area coverage per rank."},
	"branch_deathbell": {"id": "branch_deathbell", "name": "Final Whisper", "path": "Fury", "key": "dmg", "power": 0.14, "level": 40, "branch": "deathbell", "max": 2, "tip": "Final Whisper improves 14% attack power per rank."},
	"branch_shadowclapper": {"id": "branch_shadowclapper", "name": "Echo Chase", "path": "Fury", "key": "dmg", "power": 0.12, "level": 40, "branch": "shadowclapper", "max": 2, "tip": "Echo Chase improves 12% attack power per rank."},
	"branch_thunder_regent": {"id": "branch_thunder_regent", "name": "Storm Crown", "path": "Fury", "key": "dmg", "power": 0.13, "level": 40, "branch": "thunder_regent", "max": 2, "tip": "Storm Crown improves 13% attack power per rank."},
	"branch_sparkblade": {"id": "branch_sparkblade", "name": "Conductive Hide", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "sparkblade", "max": 2, "tip": "Conductive Hide improves 12% healing and wards per rank."},
	"branch_belfry_colossus": {"id": "branch_belfry_colossus", "name": "Tower Oath", "path": "Guard", "key": "amount", "power": 0.14, "level": 40, "branch": "belfry_colossus", "max": 2, "tip": "Tower Oath improves 14% healing and wards per rank."},
	"branch_oathkeeper": {"id": "branch_oathkeeper", "name": "Shared Resolve", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "oathkeeper", "max": 2, "tip": "Shared Resolve improves 12% healing and wards per rank."},
	"branch_worldringer": {"id": "branch_worldringer", "name": "Faultline", "path": "Fury", "key": "radius", "power": 0.1, "level": 40, "branch": "worldringer", "max": 2, "tip": "Faultline improves 10% area coverage per rank."},
	"branch_ironclapper": {"id": "branch_ironclapper", "name": "Iron Wrath", "path": "Fury", "key": "dmg", "power": 0.13, "level": 40, "branch": "ironclapper", "max": 2, "tip": "Iron Wrath improves 13% attack power per rank."},
	"branch_emberchoir": {"id": "branch_emberchoir", "name": "Warm Chorus", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "emberchoir", "max": 2, "tip": "Warm Chorus improves 12% healing and wards per rank."},
	"branch_warbanner": {"id": "branch_warbanner", "name": "Rallying Pulse", "path": "Flow", "key": "radius", "power": 0.1, "level": 40, "branch": "warbanner", "max": 2, "tip": "Rallying Pulse improves 10% area coverage per rank."},
	"branch_maelstrom": {"id": "branch_maelstrom", "name": "Storm Eye", "path": "Flow", "key": "radius", "power": 0.12, "level": 40, "branch": "maelstrom", "max": 2, "tip": "Storm Eye improves 12% area coverage per rank."},
	"branch_frostweaver": {"id": "branch_frostweaver", "name": "Deepwinter", "path": "Flow", "key": "dur", "power": 0.12, "level": 40, "branch": "frostweaver", "max": 2, "tip": "Deepwinter improves 12% status duration per rank."},
	"branch_heavenfall": {"id": "branch_heavenfall", "name": "Falling Sky", "path": "Fury", "key": "dmg", "power": 0.14, "level": 40, "branch": "heavenfall", "max": 2, "tip": "Falling Sky improves 14% attack power per rank."},
	"branch_chainmaster": {"id": "branch_chainmaster", "name": "Hook Line", "path": "Flow", "key": "radius", "power": 0.1, "level": 40, "branch": "chainmaster", "max": 2, "tip": "Hook Line improves 10% area coverage per rank."},
	"branch_tempest_dancer": {"id": "branch_tempest_dancer", "name": "Gale Waltz", "path": "Flow", "key": "cd", "power": 0.1, "level": 40, "branch": "tempest_dancer", "max": 2, "tip": "Gale Waltz improves 10% recharge speed per rank."},
	"branch_cloudmonk": {"id": "branch_cloudmonk", "name": "Stillness", "path": "Guard", "key": "amount", "power": 0.12, "level": 40, "branch": "cloudmonk", "max": 2, "tip": "Stillness improves 12% healing and wards per rank."},
	"branch_choirsage_fury": {"id": "branch_choirsage_fury", "name": "Comforting Cadence - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "choirsage", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_choirsage_flow": {"id": "branch_choirsage_flow", "name": "Comforting Cadence - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "choirsage", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_choirsage_guard": {"id": "branch_choirsage_guard", "name": "Comforting Cadence - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "choirsage", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_dawnwarden_fury": {"id": "branch_dawnwarden_fury", "name": "Shelter Chime - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "dawnwarden", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_dawnwarden_flow": {"id": "branch_dawnwarden_flow", "name": "Shelter Chime - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "dawnwarden", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_dawnwarden_guard": {"id": "branch_dawnwarden_guard", "name": "Shelter Chime - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "dawnwarden", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_starchime_fury": {"id": "branch_starchime_fury", "name": "Astral Measure - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "starchime", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_starchime_flow": {"id": "branch_starchime_flow", "name": "Astral Measure - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "starchime", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_starchime_guard": {"id": "branch_starchime_guard", "name": "Astral Measure - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "starchime", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_gloamstalker_fury": {"id": "branch_gloamstalker_fury", "name": "Quarry Sense - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "gloamstalker", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_gloamstalker_flow": {"id": "branch_gloamstalker_flow", "name": "Quarry Sense - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "gloamstalker", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_gloamstalker_guard": {"id": "branch_gloamstalker_guard", "name": "Quarry Sense - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "gloamstalker", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_skysplitter_fury": {"id": "branch_skysplitter_fury", "name": "Siege Rhythm - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "skysplitter", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_skysplitter_flow": {"id": "branch_skysplitter_flow", "name": "Siege Rhythm - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "skysplitter", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_skysplitter_guard": {"id": "branch_skysplitter_guard", "name": "Siege Rhythm - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "skysplitter", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_echowarden_fury": {"id": "branch_echowarden_fury", "name": "Living Refrain - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "echowarden", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_echowarden_flow": {"id": "branch_echowarden_flow", "name": "Living Refrain - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "echowarden", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_echowarden_guard": {"id": "branch_echowarden_guard", "name": "Living Refrain - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "echowarden", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_mistleaper_fury": {"id": "branch_mistleaper_fury", "name": "Smoke Trail - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "mistleaper", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_mistleaper_flow": {"id": "branch_mistleaper_flow", "name": "Smoke Trail - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "mistleaper", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_mistleaper_guard": {"id": "branch_mistleaper_guard", "name": "Smoke Trail - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "mistleaper", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_hushfang_fury": {"id": "branch_hushfang_fury", "name": "Silent Edge - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "hushfang", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_hushfang_flow": {"id": "branch_hushfang_flow", "name": "Silent Edge - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "hushfang", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_hushfang_guard": {"id": "branch_hushfang_guard", "name": "Silent Edge - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "hushfang", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_stormdancer_fury": {"id": "branch_stormdancer_fury", "name": "Thunder Meter - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "stormdancer", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_stormdancer_flow": {"id": "branch_stormdancer_flow", "name": "Thunder Meter - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "stormdancer", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_stormdancer_guard": {"id": "branch_stormdancer_guard", "name": "Thunder Meter - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "stormdancer", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_great_toller_fury": {"id": "branch_great_toller_fury", "name": "Belfry Anchor - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "great_toller", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_great_toller_flow": {"id": "branch_great_toller_flow", "name": "Belfry Anchor - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "great_toller", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_great_toller_guard": {"id": "branch_great_toller_guard", "name": "Belfry Anchor - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "great_toller", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_knellbreaker_fury": {"id": "branch_knellbreaker_fury", "name": "Deep Crack - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "knellbreaker", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_knellbreaker_flow": {"id": "branch_knellbreaker_flow", "name": "Deep Crack - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "knellbreaker", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_knellbreaker_guard": {"id": "branch_knellbreaker_guard", "name": "Deep Crack - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "knellbreaker", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_hearthringer_fury": {"id": "branch_hearthringer_fury", "name": "Hearthsong - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "hearthringer", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_hearthringer_flow": {"id": "branch_hearthringer_flow", "name": "Hearthsong - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "hearthringer", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_hearthringer_guard": {"id": "branch_hearthringer_guard", "name": "Hearthsong - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "hearthringer", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_galebinder_fury": {"id": "branch_galebinder_fury", "name": "Gale Snare - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "galebinder", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_galebinder_flow": {"id": "branch_galebinder_flow", "name": "Gale Snare - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "galebinder", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_galebinder_guard": {"id": "branch_galebinder_guard", "name": "Gale Snare - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "galebinder", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_skyreaver_fury": {"id": "branch_skyreaver_fury", "name": "Sky Hunt - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "skyreaver", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_skyreaver_flow": {"id": "branch_skyreaver_flow", "name": "Sky Hunt - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "skyreaver", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_skyreaver_guard": {"id": "branch_skyreaver_guard", "name": "Sky Hunt - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "skyreaver", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_zephyr_fury": {"id": "branch_zephyr_fury", "name": "Featherstep - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 16, "branch": "zephyr", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_zephyr_flow": {"id": "branch_zephyr_flow", "name": "Featherstep - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 16, "branch": "zephyr", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_zephyr_guard": {"id": "branch_zephyr_guard", "name": "Featherstep - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 16, "branch": "zephyr", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_seraph_cantor_fury": {"id": "branch_seraph_cantor_fury", "name": "Mercy Above - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "seraph_cantor", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_seraph_cantor_flow": {"id": "branch_seraph_cantor_flow", "name": "Mercy Above - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "seraph_cantor", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_seraph_cantor_guard": {"id": "branch_seraph_cantor_guard", "name": "Mercy Above - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "seraph_cantor", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_tidal_oracle_fury": {"id": "branch_tidal_oracle_fury", "name": "Springflow - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "tidal_oracle", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_tidal_oracle_flow": {"id": "branch_tidal_oracle_flow", "name": "Springflow - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "tidal_oracle", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_tidal_oracle_guard": {"id": "branch_tidal_oracle_guard", "name": "Springflow - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "tidal_oracle", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_sunbulwark_fury": {"id": "branch_sunbulwark_fury", "name": "Unbroken Day - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "sunbulwark", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_sunbulwark_flow": {"id": "branch_sunbulwark_flow", "name": "Unbroken Day - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "sunbulwark", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_sunbulwark_guard": {"id": "branch_sunbulwark_guard", "name": "Unbroken Day - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "sunbulwark", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_lightsworn_fury": {"id": "branch_lightsworn_fury", "name": "Sunstrike - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "lightsworn", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_lightsworn_flow": {"id": "branch_lightsworn_flow", "name": "Sunstrike - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "lightsworn", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_lightsworn_guard": {"id": "branch_lightsworn_guard", "name": "Sunstrike - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "lightsworn", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_comet_herald_fury": {"id": "branch_comet_herald_fury", "name": "Falling Omen - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "comet_herald", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_comet_herald_flow": {"id": "branch_comet_herald_flow", "name": "Falling Omen - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "comet_herald", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_comet_herald_guard": {"id": "branch_comet_herald_guard", "name": "Falling Omen - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "comet_herald", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_nova_weaver_fury": {"id": "branch_nova_weaver_fury", "name": "Star Lattice - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "nova_weaver", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_nova_weaver_flow": {"id": "branch_nova_weaver_flow", "name": "Star Lattice - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "nova_weaver", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_nova_weaver_guard": {"id": "branch_nova_weaver_guard", "name": "Star Lattice - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "nova_weaver", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_nightfeather_fury": {"id": "branch_nightfeather_fury", "name": "Last Feather - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "nightfeather", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_nightfeather_flow": {"id": "branch_nightfeather_flow", "name": "Last Feather - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "nightfeather", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_nightfeather_guard": {"id": "branch_nightfeather_guard", "name": "Last Feather - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "nightfeather", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_thornwarden_fury": {"id": "branch_thornwarden_fury", "name": "Briar Sanctuary - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "thornwarden", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_thornwarden_flow": {"id": "branch_thornwarden_flow", "name": "Briar Sanctuary - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "thornwarden", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_thornwarden_guard": {"id": "branch_thornwarden_guard", "name": "Briar Sanctuary - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "thornwarden", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_heavenpiercer_fury": {"id": "branch_heavenpiercer_fury", "name": "Skyreach - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "heavenpiercer", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_heavenpiercer_flow": {"id": "branch_heavenpiercer_flow", "name": "Skyreach - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "heavenpiercer", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_heavenpiercer_guard": {"id": "branch_heavenpiercer_guard", "name": "Skyreach - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "heavenpiercer", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_stormfletcher_fury": {"id": "branch_stormfletcher_fury", "name": "Storm Quivermaster - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "stormfletcher", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_stormfletcher_flow": {"id": "branch_stormfletcher_flow", "name": "Storm Quivermaster - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "stormfletcher", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_stormfletcher_guard": {"id": "branch_stormfletcher_guard", "name": "Storm Quivermaster - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "stormfletcher", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_harmonist_fury": {"id": "branch_harmonist_fury", "name": "Rooted Melody - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "harmonist", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_harmonist_flow": {"id": "branch_harmonist_flow", "name": "Rooted Melody - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "harmonist", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_harmonist_guard": {"id": "branch_harmonist_guard", "name": "Rooted Melody - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "harmonist", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_windchanter_fury": {"id": "branch_windchanter_fury", "name": "Tailwind Current - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "windchanter", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_windchanter_flow": {"id": "branch_windchanter_flow", "name": "Tailwind Current - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "windchanter", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_windchanter_guard": {"id": "branch_windchanter_guard", "name": "Tailwind Current - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "windchanter", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_veilwalker_fury": {"id": "branch_veilwalker_fury", "name": "Mirrored Motion - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "veilwalker", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_veilwalker_flow": {"id": "branch_veilwalker_flow", "name": "Mirrored Motion - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "veilwalker", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_veilwalker_guard": {"id": "branch_veilwalker_guard", "name": "Mirrored Motion - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "veilwalker", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_phantom_tide_fury": {"id": "branch_phantom_tide_fury", "name": "Deepening Mist - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "phantom_tide", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_phantom_tide_flow": {"id": "branch_phantom_tide_flow", "name": "Deepening Mist - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "phantom_tide", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_phantom_tide_guard": {"id": "branch_phantom_tide_guard", "name": "Deepening Mist - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "phantom_tide", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_deathbell_fury": {"id": "branch_deathbell_fury", "name": "Final Whisper - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "deathbell", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_deathbell_flow": {"id": "branch_deathbell_flow", "name": "Final Whisper - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "deathbell", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_deathbell_guard": {"id": "branch_deathbell_guard", "name": "Final Whisper - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "deathbell", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_shadowclapper_fury": {"id": "branch_shadowclapper_fury", "name": "Echo Chase - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "shadowclapper", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_shadowclapper_flow": {"id": "branch_shadowclapper_flow", "name": "Echo Chase - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "shadowclapper", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_shadowclapper_guard": {"id": "branch_shadowclapper_guard", "name": "Echo Chase - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "shadowclapper", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_thunder_regent_fury": {"id": "branch_thunder_regent_fury", "name": "Storm Crown - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "thunder_regent", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_thunder_regent_flow": {"id": "branch_thunder_regent_flow", "name": "Storm Crown - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "thunder_regent", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_thunder_regent_guard": {"id": "branch_thunder_regent_guard", "name": "Storm Crown - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "thunder_regent", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_sparkblade_fury": {"id": "branch_sparkblade_fury", "name": "Conductive Hide - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "sparkblade", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_sparkblade_flow": {"id": "branch_sparkblade_flow", "name": "Conductive Hide - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "sparkblade", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_sparkblade_guard": {"id": "branch_sparkblade_guard", "name": "Conductive Hide - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "sparkblade", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_belfry_colossus_fury": {"id": "branch_belfry_colossus_fury", "name": "Tower Oath - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "belfry_colossus", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_belfry_colossus_flow": {"id": "branch_belfry_colossus_flow", "name": "Tower Oath - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "belfry_colossus", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_belfry_colossus_guard": {"id": "branch_belfry_colossus_guard", "name": "Tower Oath - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "belfry_colossus", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_oathkeeper_fury": {"id": "branch_oathkeeper_fury", "name": "Shared Resolve - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "oathkeeper", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_oathkeeper_flow": {"id": "branch_oathkeeper_flow", "name": "Shared Resolve - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "oathkeeper", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_oathkeeper_guard": {"id": "branch_oathkeeper_guard", "name": "Shared Resolve - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "oathkeeper", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_worldringer_fury": {"id": "branch_worldringer_fury", "name": "Faultline - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "worldringer", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_worldringer_flow": {"id": "branch_worldringer_flow", "name": "Faultline - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "worldringer", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_worldringer_guard": {"id": "branch_worldringer_guard", "name": "Faultline - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "worldringer", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_ironclapper_fury": {"id": "branch_ironclapper_fury", "name": "Iron Wrath - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "ironclapper", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_ironclapper_flow": {"id": "branch_ironclapper_flow", "name": "Iron Wrath - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "ironclapper", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_ironclapper_guard": {"id": "branch_ironclapper_guard", "name": "Iron Wrath - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "ironclapper", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_emberchoir_fury": {"id": "branch_emberchoir_fury", "name": "Warm Chorus - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "emberchoir", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_emberchoir_flow": {"id": "branch_emberchoir_flow", "name": "Warm Chorus - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "emberchoir", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_emberchoir_guard": {"id": "branch_emberchoir_guard", "name": "Warm Chorus - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "emberchoir", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_warbanner_fury": {"id": "branch_warbanner_fury", "name": "Rallying Pulse - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "warbanner", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_warbanner_flow": {"id": "branch_warbanner_flow", "name": "Rallying Pulse - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "warbanner", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_warbanner_guard": {"id": "branch_warbanner_guard", "name": "Rallying Pulse - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "warbanner", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_maelstrom_fury": {"id": "branch_maelstrom_fury", "name": "Storm Eye - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "maelstrom", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_maelstrom_flow": {"id": "branch_maelstrom_flow", "name": "Storm Eye - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "maelstrom", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_maelstrom_guard": {"id": "branch_maelstrom_guard", "name": "Storm Eye - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "maelstrom", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_frostweaver_fury": {"id": "branch_frostweaver_fury", "name": "Deepwinter - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "frostweaver", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_frostweaver_flow": {"id": "branch_frostweaver_flow", "name": "Deepwinter - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "frostweaver", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_frostweaver_guard": {"id": "branch_frostweaver_guard", "name": "Deepwinter - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "frostweaver", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_heavenfall_fury": {"id": "branch_heavenfall_fury", "name": "Falling Sky - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "heavenfall", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_heavenfall_flow": {"id": "branch_heavenfall_flow", "name": "Falling Sky - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "heavenfall", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_heavenfall_guard": {"id": "branch_heavenfall_guard", "name": "Falling Sky - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "heavenfall", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_chainmaster_fury": {"id": "branch_chainmaster_fury", "name": "Hook Line - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "chainmaster", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_chainmaster_flow": {"id": "branch_chainmaster_flow", "name": "Hook Line - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "chainmaster", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_chainmaster_guard": {"id": "branch_chainmaster_guard", "name": "Hook Line - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "chainmaster", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_tempest_dancer_fury": {"id": "branch_tempest_dancer_fury", "name": "Gale Waltz - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "tempest_dancer", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_tempest_dancer_flow": {"id": "branch_tempest_dancer_flow", "name": "Gale Waltz - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "tempest_dancer", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_tempest_dancer_guard": {"id": "branch_tempest_dancer_guard", "name": "Gale Waltz - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "tempest_dancer", "max": 2, "tip": "All skills cost 6% less resource per rank."},
	"branch_cloudmonk_fury": {"id": "branch_cloudmonk_fury", "name": "Stillness - Fierce Motif", "path": "Fury", "key": "dmg", "power": 0.06, "level": 40, "branch": "cloudmonk", "max": 2, "tip": "All damaging skills gain 6% damage per rank."},
	"branch_cloudmonk_flow": {"id": "branch_cloudmonk_flow", "name": "Stillness - Quick Motif", "path": "Flow", "key": "cd", "power": 0.05, "level": 40, "branch": "cloudmonk", "max": 2, "tip": "All combat skills recharge 5% faster per rank."},
	"branch_cloudmonk_guard": {"id": "branch_cloudmonk_guard", "name": "Stillness - Patient Motif", "path": "Guard", "key": "cost", "power": 0.06, "level": 40, "branch": "cloudmonk", "max": 2, "tip": "All skills cost 6% less resource per rank."},
}

static func get_trait(id: String) -> Dictionary:
	return DATA.get(id, {})

static func all_for(cls: String, build: Dictionary) -> Array:
	var result: Array = []
	for slot in ["path", "path2"]:
		var chosen: String = str(build.get(slot, ""))
		if chosen.is_empty() or Paths.find(cls, chosen).is_empty():
			continue
		for suffix in ["", "_fury", "_flow", "_guard"]:
			var entry: Dictionary = DATA.get("branch_" + chosen + suffix, {})
			if not entry.is_empty():
				result.append(entry)
	return result

static func is_unlocked(cls: String, build: Dictionary, level: int, id: String) -> bool:
	var trait_data: Dictionary = get_trait(id)
	if trait_data.is_empty() or level < int(trait_data.level):
		return false
	var branch: String = str(trait_data.branch)
	return (branch == str(build.get("path", "")) or branch == str(build.get("path2", ""))) and not Paths.find(cls, branch).is_empty()

static func apply(build: Dictionary, a: Dictionary) -> Dictionary:
	var talents: Dictionary = build.get("talents", {})
	for slot in ["path", "path2"]:
		var chosen: String = str(build.get(slot, ""))
		if chosen.is_empty():
			continue
		for suffix in ["", "_fury", "_flow", "_guard"]:
			var id: String = "branch_" + chosen + suffix
			if not DATA.has(id):
				continue
			var ranks: int = clampi(int(talents.get(id, 0)), 0, 2)
			if ranks == 0:
				continue
			var entry: Dictionary = DATA[id]
			var key: String = str(entry.key)
			var kind: String = str(a.get("kind", ""))
			if not a.has(key):
				continue
			if key == "amount" and kind not in ["heal", "party_heal", "shield", "party_shield", "resonance"]:
				continue
			if key == "dmg" and kind in ["heal", "party_heal", "shield", "party_shield"]:
				continue
			if key == "jumps":
				a[key] = int(a[key]) + ranks
			elif key in ["cd", "cost"]:
				var floor_value: float = 0.5 if key == "cd" else 1.0
				a[key] = maxf(floor_value, float(a[key]) * (1.0 - float(entry.power) * ranks))
			else:
				a[key] = float(a[key]) * (1.0 + float(entry.power) * ranks)
	return a
