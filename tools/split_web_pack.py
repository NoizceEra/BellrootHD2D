"""Split the exported Web PCK into a boot pack and a "far lands" pack.

index.pck keeps everything the title and Chimecross use. Assets that belong
only to later regions move to packs/later-<sha256>.pck, which the game fetches
in the background (scripts/later_pack.gd). Files are copied byte for byte.

  python tools/split_web_pack.py build/web [--keep-original]
"""
import hashlib
import json
import os
import re
import struct
import sys
from pathlib import Path

from export_filter_audit import side_tale_figure_sources

PROJECT = Path(__file__).resolve().parents[1]
HEADER = 112          # magic, version, flags, file_base, dir_offset, reserved
REL_FILEBASE = 2
ALIGN = 32

# Source paths that may arrive after boot. Anything a script preload()s stays in
# the boot pack regardless. The build checks that the boot pack starts cleanly.
LATER = re.compile(r"^art/(?:"
    r"arrivals/(?!chimecross)|underroot/|capital_pixel/(?!roam_)|capital_environment/|cloudgrove_|royal_|"
    r"willowmere_(?:deep|dew|marsh|quay|row|sedge|swamp|props)/|outer_environment/|sky_isles/|"
    r"celestial_kingdom/|grandmaster/|heartroot_canopy/|eternal_scholars/|crownlands/|"
    r"layers/[^/]*(?:sky|order_)|"
    r"ambience/(?:cloudgrove|lebellia|underroot|willowmere|root_|plains|crownlands)|"
    r"models/(?:cloudgrove|lebellia|underroot|willowmere_interiors|great_plains|plains_|royal|capital|"
    r"eastern_|northwatch|lumenwater|open_sky|rootside|hollow_hand))")


# These seven requested aliases are exclusive to the Cloudgrove interior
# encounters: Forgotten Citadel, Grandmaster Sanctum and Eternal Scholars.
# The ordinary echoburl/cloudray/starspool sheets MUST stay in boot. Sky
# Ferry demands the far pack before departure; every late save is fenced.
# Do not broaden this to all enemy art: mainland encounters are open-world.
CLOUD_TRIAL_ATLASES = {
    "art/enemies/forgotten_guardian_survey.png",
    "art/enemies/forgotten_guardian_warden.png",
    "art/enemies/grand_guardian_wind.png",
    "art/enemies/grand_guardian_crown.png",
    "art/enemies/grand_guardian_star.png",
    "art/enemies/eternal_guardian_echo.png",
    "art/enemies/eternal_guardian_root.png",
}

# Interior prop kits audited to have only Cloudgrove room consumers. Each is
# built on demand by Interiors._room through its exclusive PLAN builder;
# no prop or its collision is built on the mainland. Pin both room IDs
# and 12 GLB sources per kit rather than matching all interior directories.
CLOUD_ROOM_KITS = {
    "aerie_windwright_interiors_b22": ("aerie_windwright_b22_interior_props", ("cloudgrove_aerie_commons", "cloudgrove_windwright_exchange")),
    "celestial_gardens_interiors_b23": ("celestial_gardens_b23_interior_props", ("cloudgrove_celestial_harbor", "cloudgrove_hanging_gardens")),
    "convocation_proving_interiors_b24": ("convocation_proving_b24_interior_props", ("cloudgrove_convocation", "cloudgrove_proving")),
    "grandmaster_aerie_interiors_b26": ("grandmaster_aerie_b26_interior_props", ("cloudgrove_grandmaster", "cloudgrove_royal_aerie")),
    "lapis_sage_interiors_b21": ("lapis_sage_b21_interior_props", ("cloudgrove_lapis_hearth", "cloudgrove_sage_house")),
    "library_palace_interiors_b25": ("library_palace_b25_interior_props", ("cloudgrove_forbidden_library", "cloudgrove_eternal_palace")),
    "perch_zephyr_interiors_b20": ("perch_zephyr_b20_interior_props", ("perch", "zephyr")),
    "silverwind_kitefen_interiors_b15": ("silverwind_kitefen_b15_interior_props", ("silverwind_herbarium", "kitefen")),
    "driftglass_moonweave_interiors_b12": ("driftglass_moonweave_b12_interior_props", ("driftglass", "moonweave_reading")),
}


def cloud_room_glbs():
    """Resolve only the audited PLAN rows; refuse new consumers or room IDs."""
    scripts = {p.relative_to(PROJECT / "scripts").as_posix(): p.read_text(encoding="utf-8")
               for p in (PROJECT / "scripts").rglob("*.gd")}
    interiors = scripts["interiors.gd"]
    paths = set()
    for kit, (builder, rooms) in CLOUD_ROOM_KITS.items():
        name = builder + ".gd"
        text = scripts[name]
        plan = text.split("const PLAN := {", 1)[1].split("\n}", 1)[0]
        room_ids = re.findall(r'(?m)^\s*"([^"]+)": \[\s*$', plan)
        ids = re.findall(r'(?m)^\s*\["([^"]+)",', plan)
        consumers = {script for script, body in scripts.items() if kit in body}
        if (tuple(room_ids) != rooms or len(ids) != 12 or len(set(ids)) != 12
                or consumers != {name}
                or f'load("res://scripts/{name}").build(world,id,c)' not in interiors):
            raise RuntimeError(f"Cloud room kit consumer/PLAN changed: {kit}")
        directory = PROJECT / "art" / "models" / kit
        if set(ids) != {p.stem for p in directory.glob("*.glb")}:
            raise RuntimeError(f"Cloud room kit GLB set changed: {kit}")
        paths.update(f"art/models/{kit}/{id}.glb" for id in ids)
    return paths


# Bespoke mixed-region room kits: select only audited detached destination
# rows. The sibling mainland rooms share each kit and MUST stay in boot.
# No changes to source art, room placement, collision or gameplay.
DETACHED_ROOM_KITS = {
    "amber_dewdrift_interiors_b11": ("amber_dewdrift_b11_interior_props.gd", {
        "amber_seedbank": (
            "amber_possible_season_log_stand",
            "amber_seed_drawer_label_press",
            "amber_chorling_seed_tray",
            "amber_latecomer_lamp_shelf",
            "amber_seed_packet_sealing_bench",
            "amber_sprout_counting_frame",
        ),
        "dewdrift": (
            "dewdrift_spring_count_bead_frame",
            "dewdrift_sky_dew_jar_shelf",
            "dewdrift_seedling_shade_frame",
            "dewdrift_bell_chime_garden_rail",
            "dewdrift_root_basket_hanger",
            "dewdrift_watering_can_stand",
        ),
    }, ('dewdrift',)),
    "netmender_reedwatch_interiors_b13": ("netmender_reedwatch_b13_interior_props.gd", {
        "netmender": (
            "netmender_cloudcatch_sorting_trays",
            "netmender_chorling_nap_hammock",
            "netmender_throwback_chute",
            "netmender_float_sinker_cabinet",
            "netmender_knot_practice_board",
            "netmender_strawhat_peg_rail",
        ),
        "reedwatch_house": (
            "reedwatch_fourth_bell_cradle",
            "reedwatch_runner_path_board",
            "reedwatch_runner_gear_stand",
            "reedwatch_shallows_splash_basin",
            "reedwatch_reed_rattle_listener",
            "reedwatch_traveller_home_board",
        ),
    }, ('netmender',)),
    "smithy_throne_interiors_b14": ("smithy_throne_b14_interior_props.gd", {
        "smithy": (
            "smithy_tuning_fork_bench",
            "smithy_quench_trough_lilies",
            "smithy_hammer_tong_rack",
            "smithy_bell_pattern_board",
            "smithy_apron_glove_rail",
            "smithy_order_tag_board",
        ),
        "throne": (
            "skyhall_petition_scroll_table",
            "skyhall_decree_seal_press",
            "skyhall_regional_gift_table",
            "skyhall_year_bead_counter",
            "skyhall_regent_cloak_rail",
            "skyhall_audience_request_board",
        ),
    }, ('throne',)),
    "hearth_marsh_interiors_b16": ("hearth_marsh_b16_interior_props.gd", {
        "lebellia_hearth": (
            "hearth_lantern_ladder_stand",
            "hearth_soup_tureen_warmer",
            "hearth_boot_warming_rail",
            "hearth_cider_barrel_cradle",
            "hearth_mending_basket_stand",
            "hearth_key_board_cabinet",
        ),
        "lodge_marsh": (
            "marsh_plank_float_gauge",
            "marsh_stew_spice_bench",
            "marsh_footbridge_brace_rack",
            "marsh_rain_barrel_dipper",
            "marsh_cattail_candle_stand",
            "marsh_tide_chart_easel",
        ),
    }, ('lebellia_hearth',)),
    "oldroot_moonreed_interiors_b18": ("oldroot_moonreed_b18_interior_props.gd", {
        "oldroot_shrine": (
            "oldroot_twin_root_bell_arch",
            "oldroot_departure_reunion_tokens",
            "oldroot_mist_offering_bowls",
            "oldroot_pilgrim_staff_rack",
            "oldroot_pebblebeak_nest_shelf",
            "oldroot_wayside_ledger_stand",
        ),
        "moonreed_hut": (
            "moonreed_tide_door_sample_frame",
            "moonreed_two_dates_weaving_bench",
            "moonreed_wickthread_dye_crocks",
            "moonreed_tie_bundle_stand",
            "moonreed_siltwhisk_reed_perch",
            "moonreed_crescent_reed_screen",
        ),
    }, ('moonreed_hut',)),
    "shellsong_tideglass_interiors_b19": ("shellsong_tideglass_b19_interior_props.gd", {
        "shellsong_vault": (
            "shellsong_journey_tablet_sorter",
            "shellsong_same_crossing_pair",
            "shellsong_amber_listening_stand",
            "shellsong_undated_tablet_cradle",
            "shellsong_thimblecrab_ink_desk",
            "shellsong_flood_line_reed_gauge",
        ),
        "tideglass_lodge": (
            "tideglass_both_sides_ledger_desk",
            "tideglass_passage_drawing_bench",
            "tideglass_mist_tea_trolley",
            "tideglass_stilt_tide_staff_rack",
            "tideglass_guest_slipper_bench",
            "tideglass_mooring_lantern_stand",
        ),
    }, ('shellsong_vault', 'tideglass_lodge')),
}

# These are the detached doors whose actual region/pack gates were tested.
DETACHED_ROOM_DOORS = {
    "dewdrift": "-20,0,-176.5",
    "netmender": "6,0,-176.5",
    "throne": "30,0,-198.6",
    "lebellia_hearth": "448,0,31.9",
    "moonreed_hut": "-65,0,-153",
    "shellsong_vault": "-45,0,-153",
    "tideglass_lodge": "-43,0,-124",
}

def detached_room_glbs():
    """Pin room ownership, all consumers, and disconnected route fences.

    Keep complete mixed-kit PLAN membership explicit so a new mainland
    reference, moved door or changed route cannot silently drop an asset.
    """
    scripts = {p.relative_to(PROJECT).as_posix(): p.read_text(encoding="utf-8")
               for p in (PROJECT / "scripts").rglob("*.gd")}
    files = dict(scripts)
    for root, glob in (("content", "*.json"), ("data", "*.json"), (".", "*.tscn"), (".", "*.tres")):
        for p in (PROJECT / root).glob(glob) if root == "." else (PROJECT / root).rglob(glob):
            files[p.relative_to(PROJECT).as_posix()] = p.read_text(encoding="utf-8")
    interiors = scripts["scripts/interiors.gd"]
    game = scripts["scripts/game.gd"]
    city = scripts["scripts/lebellia.gd"]
    # Current ferry/Continue routes all refuse travel until the far pack
    # is mounted; do not assume the same after a route refactor.
    for fragment in (
        'if not require_later_pack():',
        'if not Willowmere.holds(player.global_position) and player.global_position.distance_to(Willowmere.FERRY)<1.55 and Willowmere.open(flags,player.level) and not dungeon.inside() and player.alive and not in_combat():\n\t\tif not require_later_pack():return',
        'if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):\n\t\tif not require_later_pack():',
    ):
        if fragment not in game:
            raise RuntimeError("Detached room travel/Continue fence changed")
    sky = game.split("func sky_ferry(up: bool) -> bool:", 1)[-1].split("\nfunc ", 1)[0]
    if 'if not require_later_pack():' not in sky or 'if region in ["lebellia","cloudgrove","willowmere"] and not game.require_later_pack():' not in city:
        raise RuntimeError("Detached room route fence changed")
    for room, door in DETACHED_ROOM_DOORS.items():
        match = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{.*?"door"\s*:\s*Vector3\(([^)]+)\)', interiors)
        if not match or re.sub(r"\s+", "", match[1]) != door:
            raise RuntimeError(f"Detached room door changed: {room}")
    paths = set()
    for kit, (builder, expected, late) in DETACHED_ROOM_KITS.items():
        name = "scripts/" + builder
        body = scripts[name]
        consumers = {file for file, text in files.items() if kit in text}
        callers = {file for file, text in files.items() if ("res://" + name) in text}
        plan = body.split("const PLAN := {", 1)[-1].split("\n}", 1)[0]
        rows = {m[1]: tuple(re.findall(r'(?m)^\s*\["([^"]+)",', m[2]))
                for m in re.finditer(r'(?ms)^\s*"([^"]+)": \[\s*\n(.*?)^\s*\],$', plan)}
        all_ids = [kind for props in rows.values() for kind in props]
        call = f'load("res://{name}").build(world,id,c)'
        path_template = f'"res://art/models/{kit}/%s.glb" % row[0]'
        caller = interiors.split("static func _room(world: Node, id: String) -> void:", 1)[-1]
        if (rows != expected or len(all_ids) != 12 or len(set(all_ids)) != 12
                or consumers != {name} or callers != {"scripts/interiors.gd"}
                or interiors.count(call) != 1 or call not in caller
                or 'if not PLAN.has(id):' not in body or 'for row in PLAN[id]:' not in body
                or body.count(path_template) != 1 or body.count('load(path)') != 1):
            raise RuntimeError(f"Detached room mixed-kit ownership changed: {kit}")
        if set(all_ids) != {p.stem for p in (PROJECT / "art/models" / kit).glob("*.glb")}:
            raise RuntimeError(f"Detached room kit GLB set changed: {kit}")
        paths.update(f"art/models/{kit}/{id}.glb" for room in late for id in rows[room])
    if len(paths) != 42:
        raise RuntimeError("Detached room membership changed")
    return paths



# Four wholly detached late-sky prop kits. Every room and all 48 original
# scene IDs are pinned, including the two bark-only rooms. The existing
# detached_cavern_ambience and detached_room_glbs gates below still verify
# both disconnected travel/Continue fences and the complete cave graph.
# These assets are neither mainland scatter nor collision-only substitutes.
LATE_SKY_ROOM_KITS = {
    "festival_skyroot_interiors_b27": ("festival_skyroot_b27_interior_props.gd", {
        "cloudgrove_wind_festival": (
            "festival_ribbon_spool_rack",
            "festival_kite_tail_bench",
            "festival_feast_tray_stand",
            "festival_blank_songsheet_stand",
            "festival_perch_garland_frame",
            "festival_token_basket_table",
        ),
        "cloudgrove_skyroot_archive": (
            "skyroot_root_ring_stand",
            "skyroot_blank_survey_cord_table",
            "skyroot_resonator_tuning_bench",
            "skyroot_blank_bark_rubbing_frame",
            "skyroot_seed_vial_cabinet",
            "skyroot_memory_thread_loom",
        ),
    }),
    "citadel_aether_interiors_b28": ("citadel_aether_b28_interior_props.gd", {
        "cloudgrove_forgotten_citadel": (
            "citadel_anchor_chain_winch",
            "citadel_blank_warden_roster_stand",
            "citadel_driftglass_sorting_tray",
            "citadel_rope_bridge_splice_bench",
            "citadel_sky_anchor_counterweight_rack",
            "citadel_blank_survey_seal_cabinet",
        ),
        "aether_windhouse": (
            "aether_fern_frond_press",
            "aether_blank_gust_log_desk",
            "aether_sail_patch_stitching_frame",
            "aether_copper_vane_blade_rack",
            "aether_seed_pod_sorting_bench",
            "aether_chime_tube_tuning_stand",
        ),
    }),
    "starweft_nimbus_interiors_b29": ("starweft_nimbus_b29_interior_props.gd", {
        "starweft_lens": (
            "starweft_meridian_sighting_frame",
            "starweft_blank_star_atlas_cabinet",
            "starweft_lens_hood_storage_rack",
            "starweft_brass_eyepiece_case_bench",
            "starweft_star_thread_weaving_loom",
            "starweft_celestial_globe_cradle_stand",
        ),
        "nimbus_camp": (
            "nimbus_blank_itinerary_board_stand",
            "nimbus_tent_canvas_patch_frame",
            "nimbus_wayfarer_cloak_airing_rack",
            "nimbus_route_cord_measuring_bench",
            "nimbus_blank_waypoint_letter_box",
            "nimbus_sun_shadow_sighting_staff_rack",
        ),
    }),
    "crypt_orrery_interiors_b30": ("crypt_orrery_b30_interior_props.gd", {
        "starweft_crypt": (
            "crypt_echo_ring_stand",
            "crypt_broken_lens_shard_rack",
            "crypt_driftglass_echo_tile_board",
            "crypt_route_thread_spool_bench",
            "crypt_blank_route_slate_easel",
            "crypt_starspool_nest_cradle",
        ),
        "starweft_orrery": (
            "orrery_missing_star_ring_frame",
            "orrery_repair_hand_tool_bench",
            "orrery_kite_silk_sail_rack",
            "orrery_orbit_bead_counting_frame",
            "orrery_sunken_gear_cradle",
            "orrery_blank_repair_note_board",
        ),
    }),
}
LATE_SKY_ROOM_DOORS = {
    "cloudgrove_wind_festival": "274,0,-131.8",
    "cloudgrove_skyroot_archive": "5,0,-220.3",
    "cloudgrove_forgotten_citadel": "5,0,-239.2",
    "aether_windhouse": "151,0,-214",
    "starweft_lens": "190,0,-213",
    "nimbus_camp": "183,0,-164",
    "starweft_crypt": "190,0,-213",
    "starweft_orrery": "190,0,-213",
}


def late_sky_room_glbs():
    """Fail closed if a new consumer, door, room, or early build appears."""
    files = {}
    for root, glob in (("scripts", "*.gd"), ("content", "*.json"),
                       ("data", "*.json"), (".", "*.tscn"), (".", "*.tres")):
        for p in (PROJECT / root).glob(glob) if root == "." else (PROJECT / root).rglob(glob):
            files[p.relative_to(PROJECT).as_posix()] = p.read_text(encoding="utf-8")
    interiors = files["scripts/interiors.gd"]
    sites = files["scripts/hinterland_sites.gd"]
    room_builder = interiors.split("static func _room(world: Node, id: String) -> void:", 1)[1]
    # The only eager room construction is an explicit native QA argument;
    # no normal boot calls a room builder before a validated transfer.
    ensure_hits = re.findall(r'(?m)^\s*world\.room_stream\.ensure\(id\)$', interiors)
    eager_hits = re.findall(r'(?m)^(\t{2,3})if "--qa-eager-rooms" in OS.get_cmdline_user_args\(\):\n\1\tworld\.room_stream\.ensure\(id\)$', interiors)
    if len(ensure_hits) != 2 or len(eager_hits) != 2:
        raise RuntimeError("Late sky room eager construction changed")
    if 'if Bark.ROOMS.has(id):' not in room_builder or 'if HiddenSites.PASSAGES.has(id) or Bark.ROOMS.has(id):continue' not in interiors:
        raise RuntimeError("Late sky cave branch changed")
    for room, door in LATE_SKY_ROOM_DOORS.items():
        match = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', interiors)
        if not match or re.sub(r"\s+", "", match[1]) != door:
            raise RuntimeError(f"Late sky room door changed: {room}")
        if room in {"aether_windhouse", "starweft_lens", "nimbus_camp"}:
            site = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{[^\n]*?"region"\s*:\s*"cloudgrove"[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', sites)
            if not site or re.sub(r"\s+", "", site[1]) != door:
                raise RuntimeError(f"Late sky site changed: {room}")
    paths = set()
    for kit, (builder, expected) in LATE_SKY_ROOM_KITS.items():
        name = "scripts/" + builder
        body = files[name]
        consumers = {file for file, text in files.items() if kit in text}
        callers = {file for file, text in files.items() if ("res://" + name) in text}
        plan = body.split("const PLAN := {", 1)[-1].split("\n}", 1)[0]
        rows = {m[1]: tuple(re.findall(r'(?m)^\s*\["([^"]+)",', m[2]))
                for m in re.finditer(r'(?ms)^\s*"([^"]+)": \[\s*\n(.*?)^\s*\],$', plan)}
        all_ids = [kind for props in rows.values() for kind in props]
        bark = kit == "crypt_orrery_interiors_b30"
        call = f'{"preload" if bark else "load"}("res://{name}").build(world,id,c)'
        bark_block = room_builder.split("if Bark.ROOMS.has(id):", 1)[1].split("\n\t\treturn", 1)[0]
        path_template = f'"res://art/models/{kit}/%s.glb" % row[0]'
        if (rows != expected or len(all_ids) != 12 or len(set(all_ids)) != 12
                or consumers != {name} or callers != {"scripts/interiors.gd"}
                or interiors.count(call) != 1 or call not in room_builder
                or (call in bark_block) != bark
                or 'if not PLAN.has(id):' not in body or 'for row in PLAN[id]:' not in body
                or body.count(path_template) != 1 or body.count('load(path)') != 1):
            raise RuntimeError(f"Late sky room kit ownership changed: {kit}")
        if set(all_ids) != {p.stem for p in (PROJECT / "art/models" / kit).glob("*.glb")}:
            raise RuntimeError(f"Late sky room GLB set changed: {kit}")
        paths.update(f"art/models/{kit}/{id}.glb" for id in all_ids)
    if len(paths) != 48:
        raise RuntimeError("Late sky room membership changed")
    return paths


# Earlier hinterland kits also feed the shared thin-room reuse table.
# Relocate only original GLBs whose BOTH consumers are detached behind
# the existing travel/Continue gates and cave graph. Keep shared art resident.
HINTERLAND_ROOM_KITS = {
    "hinterland_interiors": ("hinterland_interior_props.gd", {
        "bramble_cabin": ("bramble_seed_tally_board", "bramble_keeper_tool_wall"),
        "clover_pavilion": ("clover_seed_sorting_table", "clover_petal_planters"),
        "oldroot_shrine": ("oldroot_calendar_ring", "oldroot_offering_shelf"),
        "moonreed_hut": ("moonreed_loom_frame", "moonreed_tide_thread_rack"),
        "shellsong_vault": ("shellsong_tablet_shelf", "shellsong_listening_shells"),
        "tideglass_lodge": ("tideglass_host_tea_shelf", "tideglass_guestbook_stand"),
    }),
    "hinterland_interiors_b2": ("hinterland_b2_interior_props.gd", {
        "aether_windhouse": ('aether_sail_pattern_frame', 'aether_kite_silk_rack', 'aether_wind_vane_bench', 'aether_spoolfin_perch'),
        "starweft_lens": ("starweft_lens_cradle", "starweft_star_chart_desk", "starweft_skydew_still", "starweft_starpip_perch"),
        "nimbus_camp": ("nimbus_upside_down_map_board", "nimbus_driftglass_sorter", "nimbus_camp_log_stand", "nimbus_coppercoil_pack"),
    }),
    "hinterland_interiors_b3": ("hinterland_b3_interior_props.gd", {
        "bramble_cabin": ("bramble_trail_marker_rack", "bramble_wickbun_bark_perch"),
        "clover_pavilion": ("clover_missing_season_wreath", "clover_seedling_mist_bench"),
        "oldroot_shrine": ("oldroot_waystone_perch_shelf", "oldroot_root_candle_stand"),
        "moonreed_hut": ("moonreed_highwater_mark_post", "moonreed_woven_mat_rack"),
        "shellsong_vault": ("shellsong_undated_drawing_easel", "shellsong_thimblecrab_shell_perch"),
        "tideglass_lodge": ("tideglass_journey_ribbon_rack", "tideglass_guest_hammock_frame"),
    }),
}
HINTERLAND_ROOM_SITES = {
    "bramble_cabin": ("chimecross", "-80,0,6"),
    "clover_pavilion": ("chimecross", "-48,0,-17"),
    "oldroot_shrine": ("chimecross", "-49,0,18"),
    "aether_windhouse": ("cloudgrove", "151,0,-214"),
    "starweft_lens": ("cloudgrove", "190,0,-213"),
    "nimbus_camp": ("cloudgrove", "183,0,-164"),
    "moonreed_hut": ("willowmere", "-65,0,-153"),
    "shellsong_vault": ("willowmere", "-45,0,-153"),
    "tideglass_lodge": ("willowmere", "-43,0,-124"),
}


# Exact selected paths and all thin-room occurrences (including repeated
# rooms in PLAN, PLAN2, PLAN3). Assets reused at Sunleaf Tailor, Amber Lodge,
# Starfall Lodge or Last Lantern Lodge deliberately remain resident.
HINTERLAND_LATE_REUSE = {
    ("hinterland_interiors", "shellsong_tablet_shelf"): ("shellsong_grotto", "shellsong_cistern"),
    ("hinterland_interiors", "shellsong_listening_shells"): ("shellsong_grotto", "shellsong_cistern", "shellsong_vault"),
    ("hinterland_interiors", "tideglass_host_tea_shelf"): ("fen_rootway",),
    ("hinterland_interiors", "tideglass_guestbook_stand"): ("fen_rootway", "shellsong_grotto"),
    ("hinterland_interiors_b2", "nimbus_upside_down_map_board"): ("sky_rootway", "starweft_orrery", "driftglass", "starweft_crypt"),
    ("hinterland_interiors_b2", "nimbus_coppercoil_pack"): ("sky_rootway",),
    ("hinterland_interiors_b3", "moonreed_highwater_mark_post"): ("shellsong_cistern", "shellsong_grotto", "fen_rootway"),
    ("hinterland_interiors_b3", "moonreed_woven_mat_rack"): ("fen_rootway", "inknewt_nest", "shellsong_grotto", "moonreed_hut"),
    ("hinterland_interiors_b3", "shellsong_undated_drawing_easel"): ("shellsong_cistern", "shellsong_grotto", "shellsong_vault"),
    ("hinterland_interiors_b3", "shellsong_thimblecrab_shell_perch"): ("inknewt_nest",),
    ("hinterland_interiors_b3", "tideglass_guest_hammock_frame"): ("tideglass_lodge",),
}
HINTERLAND_THIN_DOORS = {
    "fen_rootway": "-65,0,-153", "shellsong_grotto": "-45,0,-153",
    "shellsong_cistern": "-45,0,-153", "inknewt_nest": "-45,0,-153",
    "sky_rootway": "151,0,-214", "starweft_orrery": "190,0,-213",
    "starweft_crypt": "190,0,-213", "driftglass": "102,0,-176.5",
}


def hinterland_room_glbs():
    """Keep exact mainland/mounted room dependency ownership fail-closed."""
    files = {}
    for root, glob in (("scripts", "*.gd"), ("content", "*.json"),
                       ("data", "*.json"), (".", "*.tscn"), (".", "*.tres")):
        for p in (PROJECT / root).glob(glob) if root == "." else (PROJECT / root).rglob(glob):
            files[p.relative_to(PROJECT).as_posix()] = p.read_text(encoding="utf-8")
    interiors = files["scripts/interiors.gd"]
    sites = files["scripts/hinterland_sites.gd"]
    room_builder = interiors.split("static func _room(world: Node, id: String) -> void:", 1)[1]
    for room, (region, door) in HINTERLAND_ROOM_SITES.items():
        match = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', interiors)
        site = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{[^\n]*?"region"\s*:\s*"' + region + r'"[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', sites)
        if not match or not site or any(re.sub(r"\s+", "", m[1]) != door for m in (match, site)):
            raise RuntimeError(f"Hinterland room site/door changed: {room}")
    for room, door in HINTERLAND_THIN_DOORS.items():
        match = re.search(r'(?m)^\s*"' + room + r'"\s*:\s*\{[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', interiors)
        if not match or re.sub(r"\s+", "", match[1]) != door:
            raise RuntimeError(f"Hinterland reused room door changed: {room}")
    thin_name = "scripts/thin_room_interior_props.gd"
    thin = files[thin_name]
    if ({file for file, text in files.items() if ("res://" + thin_name) in text}
            != {"scripts/interiors.gd"}
            or room_builder.count(f'preload("res://{thin_name}").build(world,id,c)') != 1
            or room_builder.count(f'load("res://{thin_name}").build(world,id,c)') != 2
            or any(f"rows.append_array({plan}[id])" not in thin for plan in ("PLAN", "PLAN2", "PLAN3"))
            or 'for row in rows:' not in thin
            or thin.count('"res://art/models/%s/%s.glb" % [row[0], row[1]]') != 1
            or thin.count('load(path)') != 1):
        # "load" is also a substring of "preload"; exact counts above require
        # both actual build branches (one ordinary and one cave).
        raise RuntimeError("Hinterland shared thin-room loader changed")
    reuse = {key: [] for key in HINTERLAND_LATE_REUSE}
    for m in re.finditer(r'(?ms)^\t"([^"]+)": \[\s*\n(.*?)^\t\],', thin):
        for key in re.findall(r'\["([^"]+)", "([^"]+)"', m[2]):
            if key in reuse:
                reuse[key].append(m[1])
    if any(tuple(reuse[key]) != expected or thin.count(f'"{key[1]}"') != len(expected)
           for key, expected in HINTERLAND_LATE_REUSE.items()):
        raise RuntimeError("Hinterland thin-room asset reuse changed")
    paths = set()
    for kit, (builder, expected) in HINTERLAND_ROOM_KITS.items():
        name = "scripts/" + builder
        body = files[name]
        # The first folder name is a prefix of the others; require an exact
        # path segment (or closing quote) rather than a substring match.
        token = re.compile(re.escape(kit) + r'(?=/|")')
        consumers = {file for file, text in files.items() if token.search(text)}
        callers = {file for file, text in files.items() if ("res://" + name) in text}
        plan = body.split("const PLAN := {", 1)[-1].split("\n}", 1)[0]
        rows = {m[1]: tuple(re.findall(r'(?m)^\s*\["([^"]+)",', m[2]))
                for m in re.finditer(r'(?ms)^\s*"([^"]+)": \[\s*\n(.*?)^\s*\],$', plan)}
        ids = [kind for props in rows.values() for kind in props]
        call = f'load("res://{name}").build(world,id,c)'
        path_template = f'"res://art/models/{kit}/%s.glb" % row[0]'
        if (rows != expected or len(ids) != 12 or len(set(ids)) != 12
                or consumers != {name, thin_name} or callers != {"scripts/interiors.gd"}
                or interiors.count(call) != 1 or call not in room_builder
                or 'if not PLAN.has(id):' not in body or 'for row in PLAN[id]:' not in body
                or body.count(path_template) != 1 or body.count('load(path)') != 1):
            raise RuntimeError(f"Hinterland room kit ownership changed: {kit}")
        if set(ids) != {p.stem for p in (PROJECT / "art/models" / kit).glob("*.glb")}:
            raise RuntimeError(f"Hinterland room kit GLB set changed: {kit}")
        paths.update(f"art/models/{kit}/{id}.glb" for room, props in rows.items()
                     if HINTERLAND_ROOM_SITES[room][0] != "chimecross" for id in props
                     if (kit, id) in HINTERLAND_LATE_REUSE)
    if len(paths) != len(HINTERLAND_LATE_REUSE) or len(paths) != 11:
        raise RuntimeError("Hinterland room membership changed")
    return paths


# Lark's original festival wayfinder is a live Nimbus Camp resident.
# The old Web exclusion silently lost the sprite on every visit; keeping
# this exact detached resident in the far pack restores it without adding
# any boot bytes. The shared ordinary wayfinder remains in boot.
LATE_SKY_RESIDENT_ATLAS = "art/heroes/owl_wayfinder_festival.png"


def late_sky_resident_atlases():
    token = "owl_wayfinder_festival"
    resident_path = PROJECT / "scripts/hinterland_residents.gd"
    text = resident_path.read_text(encoding="utf-8")
    residents = text.split("const RESIDENTS := {", 1)[1].split("\n}", 1)[0]
    rows = re.findall(r'(?ms)^\s*"([^"]+)"\s*:\s*\{(.*?)^\s*\},?$', residents)
    owners = [(room, re.findall(r'"art"\s*:\s*"([^"]+)"', row)) for room, row in rows if token in row]
    if owners != [("nimbus_camp", [token])]:
        raise RuntimeError("Late sky resident atlas owner changed")
    if ('load("res://art/heroes/"+r.art+".png") as Texture2D' not in text
            or 'if not RESIDENTS.has(id):return null' not in text
            or not (PROJECT / LATE_SKY_RESIDENT_ATLAS).is_file()):
        raise RuntimeError("Late sky resident loader or original art changed")
    files = [*(PROJECT / "scripts").rglob("*.gd"), *(PROJECT / "content").rglob("*.json"),
             *(PROJECT / "data").rglob("*.json"), *PROJECT.glob("*.tscn"), *PROJECT.glob("*.tres")]
    for path in files:
        body = path.read_text(encoding="utf-8")
        if token in body and (path != resident_path or body.count(token) != 1):
            raise RuntimeError(f"Late sky resident atlas acquired a new consumer: {path.name}")
    return {LATE_SKY_RESIDENT_ATLAS}


# Capital-only wardrobe/resident sheets. The ordinary shared civilian
# atlases (including Lite's four fallback roam_var IDs) stay resident.
# Keep explicit names, not all roam_* or all hero assets. Retain both
# legacy resident-init and post-conversion baked forms in the far pack.
CAPITAL_CIVIC_ATLASES = {
    f"art/capital_pixel/roam_armor_{species}_{suit}.png"
    for species in ("frog", "owl", "rat", "turtle")
    for suit in ("aegis", "marshal", "watch")
} | {
    f"art/capital_pixel/roam_lebellia_guard_{species}.png"
    for species in ("frog", "owl", "rat", "turtle")
} | {
    f"art/capital_pixel/roam_npc_lebellia_{resident}.png"
    for resident in ("nella", "clove", "skip")
} | {
    f"art/heroes/lebellia_guard_{species}.png"
    for species in ("frog", "owl", "turtle")
} | {
    f"art/heroes/npc_lebellia_{resident}.png"
    for resident in ("nella", "clove", "skip")
}


def capital_civic_atlases():
    """Fail if the audited capital-only consumers change."""
    pattern = re.compile(r"roam_armor_|lebellia_guard_|npc_lebellia_")
    consumers = {
        path.relative_to(PROJECT).as_posix()
        for root, glob in (("scripts", "*.gd"), ("content", "*.json"))
        for path in (PROJECT / root).rglob(glob)
        if pattern.search(path.read_text(encoding="utf-8"))
    }
    allowed = {
        "content/regions/lebellia_armory.json", "content/regions/lebellia_population.json",
        "scripts/capital_species_3d.gd", "scripts/lebellia_civic_life.gd",
        "scripts/settlement_activity_data.gd", "scripts/town_commons.gd",
        "scripts/town_domestic_courts.gd",
    }
    if consumers != allowed:
        raise RuntimeError(f"Capital civic atlas consumer set changed: {sorted(consumers ^ allowed)}")
    # These multi-region tables must refer to these named residents only
    # on the capital rows (not a new mainland/Cloudgrove consumer).
    for name in ("town_commons.gd", "town_domestic_courts.gd"):
        body = (PROJECT / "scripts" / name).read_text(encoding="utf-8")
        if any(not line.lstrip().startswith('"lebellia":')
               for line in body.splitlines() if pattern.search(line)):
            raise RuntimeError(f"Capital civic atlas used outside capital table: {name}")
    body = (PROJECT / "scripts" / "settlement_activity_data.gd").read_text(encoding="utf-8")
    capital_rows = body.split(' "lebellia":[')[1].split(' "willowmere":[')[0]
    if pattern.search(body.replace(capital_rows, "", 1)):
        raise RuntimeError("Capital civic atlas used outside capital activity rows")
    return CAPITAL_CIVIC_ATLASES


# Exact room/region-owned amenity art behind existing disconnected
# travel gates. Shared mainland/marsh lodging, generic lanterns and
# early district assets deliberately remain resident.
LATE_AMENITY_GLBS = {
    "cloudgrove": {
        "cloudfall_gardens": ("cloudfall_cascade", "cloudfall_garden", "cloudfall_rill"),
        "hinterland_environment": ("wagon_sky", "district_sail_wheel", "district_star_armillary", "district_cloud_mooring", "station_sail", "station_chart", "station_parcel"),
        "storybook_courts": ("court_sky",),
        "storybook_retreats": ("retreat_wind",),
        "hospitality": ("inn_sky", "meal_sky"),
        "hospitality_architecture": ("shelf_sky", "panel_sky", "garden_sky", "canopy_sky"),
        "hospitality_lodgings": ("bed_sky", "window_arched"),
    },
    "willowmere": {
        "hinterland_environment": ("wagon_fen", "station_reed", "station_shell", "station_tea"),
        "storybook_courts": ("court_marsh",),
        "storybook_retreats": ("retreat_pond",),
        "hospitality": ("meal_marsh", "market_marsh"),
        "hospitality_architecture": ("garden_marsh",),
    },
    "lebellia": {
        "storybook_courts": ("court_royal",),
        "storybook_retreats": ("retreat_reading",),
        "hospitality": ("inn_royal", "market_royal", "poetry_table"),
        "hospitality_architecture": ("shelf_royal", "panel_royal", "garden_royal", "canopy_royal", "hearth_royal"),
        "hospitality_lodgings": ("bed_royal",),
    },
}


def late_amenity_glbs():
    """Check named consumers and data mappings before relocating exact art."""
    scripts = {p.relative_to(PROJECT / "scripts").as_posix(): p.read_text(encoding="utf-8")
               for p in (PROJECT / "scripts").rglob("*.gd")}
    # Folder literals are centralized in these audited builders. Disallow
    # a new direct consumer (including a new mainland art caller).
    readers = {
        "cloudfall_gardens": {"cloudfall_gardens.gd", "cloudgrove.gd"},
        "hinterland_environment": {"hinterland_environment.gd", "hinterland_merchants.gd", "hinterland_scenery.gd", "hinterland_waystations.gd"},
        "storybook_courts": {"town_domestic_courts.gd"},
        "storybook_retreats": {"settlement_quiet_corner.gd"},
        "hospitality": {"hospitality_detail.gd", "town_commons.gd"},
        "hospitality_architecture": {"hospitality_detail.gd"},
        "hospitality_lodgings": {"hospitality_detail.gd", "lebellia_outer_recipes.gd"},
    }
    for folder, known in readers.items():
        seen = {name for name, body in scripts.items() if ('"' + folder + '"') in body or ('/' + folder + '/') in body}
        # Explicit script path references in cloudgrove and hinterland
        # builders are also accepted; do not mistake documentation for a new consumer.
        seen |= {name for name, body in scripts.items() if ("res://scripts/" + folder + ".gd") in body}
        if seen != known:
            raise RuntimeError(f"Late amenity consumer set changed: {folder}: {sorted(seen ^ known)}")
    def table(script, constant):
        body = scripts[script]
        match = re.search(r"(?m)^const " + constant + r"(?::=|=)(\{.*\})$", body)
        if not match:
            raise RuntimeError(f"Late amenity table missing: {script}:{constant}")
        return json.loads(match.group(1))
    detail = "hospitality_detail.gd"
    rooms = table(detail, "ROOMS")
    gardens = table(detail, "GARDEN_THEME")
    commons = table(detail, "COMMONS")
    wagons = table("hinterland_environment.gd", "WAGONS")
    districts = table("hinterland_environment.gd", "DISTRICTS")
    if (rooms != {"inn":"woodland","perch":"sky","willow_reedmarket":"marsh","lebellia_hearth":"royal",
                  "lodge_marsh":"marsh","lodge_amber":"amber","lodge_glass":"glass","lodge_ember":"ember","lodge_star":"star","lodge_root":"root"}
            or gardens != {"chimecross":"woodland","lebellia":"royal","cloudgrove":"sky","willowmere":"marsh","underroot":"root"}
            or commons != {"chimecross":{"produce":"market_woodland","porch":"meal_woodland"},
                           "lebellia":{"salon":"poetry_table","bazaar":"market_royal"},
                           "cloudgrove":{"netters":"meal_sky","ribbons":"meal_sky"},
                           "willowmere":{"tea":"meal_marsh","garden":"market_marsh"},
                           "underroot":{"supper":"meal_root","lights":"lantern_pair"}}
            or wagons != {"chimecross":"home","cloudgrove":"sky","willowmere":"fen"}
            or districts != {"chimecross":["root_bell","seed_press","root_bench"],
                             "cloudgrove":["sail_wheel","star_armillary","cloud_mooring"],
                             "willowmere":["reed_basin","shell_fountain","tide_tea"]}):
        raise RuntimeError("Late amenity region/room mapping changed")
    return {f"art/{folder}/{id}.glb" for region in LATE_AMENITY_GLBS.values()
            for folder, ids in region.items() for id in ids}


# Existing authored beds heard only in detached Underroot / Great Plains
# regions. Those routes begin inside already gated Lebellia; every late
# save/remote Continue needs the mounted pack. No audio generation or
# conversion. Keep shared cellar/lumenwater, early cave tracks, mainland,
# and globally openable finale music resident.
DETACHED_AMBIENCE = {
    "landing": "Lower Survey Landing",
    "hushbell": "Hushbell Hollow",
    "accord": "Silt Accord",
    "archive": "Brass Archive",
    "annex": "Mnemonic Annex",
    "vault": "Lantern Vault",
    "outerwatch": "Great Plains \u2014 Outer Watch",
    "windgrass": "Windgrass Reach",
    "briarwood": "Briarwood Commons",
    "highwind": "Highwind Ridge",
}


def detached_ambience():
    """Fail if the exact authored bed or its real zone/consumer changes."""
    sfx = PROJECT / "scripts/sfx.gd"
    body = sfx.read_text(encoding="utf-8")
    def rows(name):
        match = re.search(r"(?ms)^const " + name + r"\s*:?=\s*\{(.*?)^\}", body)
        if not match:
            raise RuntimeError(f"Detached ambience table missing: {name}")
        return match, re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', match.group(1))
    paths = {key: f"art/ambience/{key}_wildscape.ogg" for key in DETACHED_AMBIENCE}
    beds_match, beds_rows = rows("SETTLEMENT_BEDS")
    zones_match, zones_rows = rows("WORLD_BEDS")
    chosen = set(paths)
    authored_paths = {"res://" + p for p in paths.values()}
    if ({(k, v) for k, v in beds_rows if k in chosen or v in authored_paths}
            != {(k, "res://" + v) for k, v in paths.items()}
            or len([(k, v) for k, v in beds_rows if k in chosen or v in authored_paths]) != len(paths)):
        raise RuntimeError("Detached ambience exact path mapping changed")
    actual_zones = [(k, v) for k, v in zones_rows if v in chosen or k in DETACHED_AMBIENCE.values()]
    if len(actual_zones) != len(paths) or set(actual_zones) != {(v, k) for k, v in DETACHED_AMBIENCE.items()}:
        raise RuntimeError("Detached ambience zone ownership changed")
    # The only authored bed-key literals must be the two tables; a new
    # direct lookup outside them would require a new travel audit.
    remainder = body.replace(beds_match.group(), "", 1).replace(zones_match.group(), "", 1)
    if any(f'"{key}"' in remainder for key in chosen):
        raise RuntimeError("Detached ambience key used outside audited tables")
    # Scan runtime scripts/content and scene/resources, not test/docs.
    files = [* (PROJECT / "scripts").rglob("*.gd"),
             * (PROJECT / "content").rglob("*.json"),
             * (PROJECT / "data").rglob("*.json"),
             * PROJECT.glob("*.tscn"), * PROJECT.glob("*.tres")]
    for file in files:
        text = file.read_text(encoding="utf-8")
        for path in paths.values():
            if Path(path).name in text:
                if file != sfx or text.count(Path(path).name) != 1:
                    raise RuntimeError(f"Detached ambience acquired a new consumer: {file.name}: {path}")
    return set(paths.values())


# Two bark-cavern music beds belong to disconnected kingdoms only. Seedroot
# Burrow and its linked seedways rooms are reachable on the mainland; the
# finale can be opened globally from the journal. Keep those in boot, and
# keep the lumenwater bed shared by Siltbound Vault. Pin exact cave links
# and the owning exterior sites before moving any original stream bytes.
DETACHED_CAVERN_BEDS = {
    "celestial_works": ("cloudgrove", {
        "starweft_crypt": ("Starweft Echo Vault", ("starweft_lens", "sky_rootway", "starweft_orrery", "starpip_nest")),
        "starweft_orrery": ("Starweft Sunken Orrery", ("starweft_crypt", "starpip_nest")),
        "starpip_nest": ("Starpip Observatory Nest", ("starweft_crypt", "starweft_orrery")),
    }, "starweft_lens", "sky_rootway", ("aether_windhouse", "nimbus_camp")),
    "submerged_histories": ("willowmere", {
        "shellsong_grotto": ("Shellsong Flood Grotto", ("shellsong_vault", "fen_rootway", "shellsong_cistern", "inknewt_nest")),
        "shellsong_cistern": ("Shellsong Ancient Cistern", ("shellsong_grotto", "inknewt_nest")),
        "inknewt_nest": ("Inknewt Quiet Pool", ("shellsong_grotto", "shellsong_cistern")),
    }, "shellsong_vault", "fen_rootway", ("moonreed_hut", "tideglass_lodge")),
}


def detached_cavern_ambience():
    """Audit lazy bed ownership and the entire authored inbound cave graph."""
    def read(name):
        return (PROJECT / "scripts" / (name + ".gd")).read_text(encoding="utf-8")
    sfx = read("sfx")
    def table(body, constant):
        match = re.search(r"(?ms)^const " + constant + r"\s*:?=\s*\{(.*?)^\}", body)
        if not match:
            raise RuntimeError(f"Detached cavern table missing: {constant}")
        return match
    beds = table(sfx, "SETTLEMENT_BEDS")
    zones = table(sfx, "WORLD_BEDS")
    bed_rows = re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', beds[1])
    zone_rows = re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', zones[1])
    bark = table(read("bark_caverns"), "ROOMS")[1]
    cavities = {}
    for m in re.finditer(r'(?m)^\s*"([^"]+)"\s*:\s*\{\s*"name"\s*:\s*"([^"]+)"\s*,\s*"links"\s*:\s*(\[[^\]]*\])', bark):
        if m[1] in cavities:
            raise RuntimeError("Duplicate bark cavern room")
        cavities[m[1]] = (m[2], tuple(json.loads(m[3])))
    if len(cavities) != len(re.findall(r'(?m)^\s*"[^"]+"\s*:\s*\{', bark)):
        raise RuntimeError("Unclassified bark cavern room")
    sites = {m[1]: m[2] for m in re.finditer(r'(?m)^\s*"([^"]+)"\s*:\s*\{[^\n]*?"region"\s*:\s*"([^"]+)"', table(read("hinterland_sites"), "SITES")[1])}
    passages_match = re.search(r'(?m)^const PASSAGES\s*:?=\s*(\{[^\n]*\})', read("hinterland_sites"))
    if not passages_match:
        raise RuntimeError("Detached cavern root passages missing")
    passages = json.loads(passages_match[1])
    desired = {key: f"art/ambience/{key}_rootscape.ogg" for key in DETACHED_CAVERN_BEDS}
    for key, (region, rooms, hub_site, root, linked_sites) in DETACHED_CAVERN_BEDS.items():
        path = "res://" + desired[key]
        if [(k, v) for k, v in bed_rows if k == key or v == path] != [(key, path)]:
            raise RuntimeError(f"Detached cavern bed mapping changed: {key}")
        names = {name for name, _ in rooms.values()}
        actual = [(name, v) for name, v in zone_rows if v == key or name in names]
        if len(actual) != len(names) or set(actual) != {(name, key) for name in names}:
            raise RuntimeError(f"Detached cavern audio-zone ownership changed: {key}")
        if any(cavities.get(id) != row for id, row in rooms.items()):
            raise RuntimeError(f"Detached cavern route changed: {key}")
        if any(id not in rooms and set(links) & (set(rooms) | {hub_site, root} | set(linked_sites))
               for id, (_, links) in cavities.items()):
            raise RuntimeError(f"Detached cavern gained an inbound link: {key}")
        if tuple(passages.get(root, ())) != linked_sites or any(sites.get(id) != region for id in (hub_site, *linked_sites)):
            raise RuntimeError(f"Detached cavern entrance region changed: {key}")
        if any(id != root and set(links) & ({hub_site} | set(linked_sites)) for id, links in passages.items()):
            raise RuntimeError(f"Detached cavern passage gained an inbound link: {key}")
    # Doors must remain at their audited disconnected locations. The cave
    # graph has no cross-kingdom portal, and individual rooms are lazy.
    doors = {
        "starweft_lens": "190,0,-213", "sky_rootway": "151,0,-214", "aether_windhouse": "151,0,-214", "nimbus_camp": "183,0,-164",
        "starweft_crypt": "190,0,-213", "starweft_orrery": "190,0,-213", "starpip_nest": "190,0,-213",
        "shellsong_vault": "-45,0,-153", "fen_rootway": "-65,0,-153", "moonreed_hut": "-65,0,-153", "tideglass_lodge": "-43,0,-124",
        "shellsong_grotto": "-45,0,-153", "shellsong_cistern": "-45,0,-153", "inknewt_nest": "-45,0,-153",
    }
    interiors = read("interiors")
    names = {id: name for _, rooms, _, _, _ in DETACHED_CAVERN_BEDS.values() for id, (name, _) in rooms.items()}
    if "if HiddenSites.PASSAGES.has(id) or Bark.ROOMS.has(id):continue" not in interiors:
        raise RuntimeError("Detached cavern outside-door gate changed")
    for id, door in doors.items():
        match = re.search(r'(?m)^\s*"' + id + r'"\s*:\s*\{[^\n]*?"door"\s*:\s*Vector3\(([^)]+)\)', interiors)
        if (not match or re.sub(r"\s+", "", match[1]) != door
                or (id in names and not re.search(r'"name"\s*:\s*"' + re.escape(names[id]) + r'"', match.group()))):
            raise RuntimeError(f"Detached cavern exterior door/name changed: {id}")
    # All ordinary external routes and late restores already honor the same
    # far-pack fence used by detached room art. Web prefetch is prohibited.
    game = read("game")
    sky = game.split("func sky_ferry(up: bool) -> bool:", 1)[-1].split("\nfunc ", 1)[0]
    if ('if not require_later_pack():' not in sky
            or 'if not Willowmere.holds(player.global_position) and player.global_position.distance_to(Willowmere.FERRY)<1.55 and Willowmere.open(flags,player.level) and not dungeon.inside() and player.alive and not in_combat():\n\t\tif not require_later_pack():return' not in game
            or 'if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):\n\t\tif not require_later_pack():' not in game
            or 'if region in ["lebellia","cloudgrove","willowmere"] and not game.require_later_pack():' not in read("lebellia")
            or 'if eager or capital_transition or current!="" or OS.has_feature("web"):' not in read("region_stream")):
        raise RuntimeError("Detached cavern pack route fence changed")
    rest = sfx.replace(beds.group(), "", 1).replace(zones.group(), "", 1)
    if any(f'"{key}"' in rest for key in desired):
        raise RuntimeError("Detached cavern ambience key used outside audited tables")
    for file in [*(PROJECT / "scripts").rglob("*.gd"), *(PROJECT / "content").rglob("*.json"),
                 *(PROJECT / "data").rglob("*.json"), *PROJECT.glob("*.tscn"), *PROJECT.glob("*.tres")]:
        text = file.read_text(encoding="utf-8")
        for key, path in desired.items():
            if Path(path).name in text and (file != PROJECT / "scripts/sfx.gd" or text.count(Path(path).name) != 1):
                raise RuntimeError(f"Detached cavern ambience acquired a new consumer: {file.name}: {path}")
            if file != PROJECT / "scripts/sfx.gd" and f'"{key}"' in text:
                raise RuntimeError(f"Detached cavern ambience acquired new key consumer: {file.name}: {key}")
    return set(desired.values())


# These authored sheets serve native-only optional preview profiles and, for
# three named profiles, the existing detached Great Plains watch duty. No
# active starter/shared foe, Data.ENEMIES atlas, Deep Catalog or Fen alias
# is moved. Preserve the import/remap pair in the existing far lands pack.
EXCLUSIVE_PROFILES = {
    "region_exclusive_surface.gd": ("sailwhorl", "willowsnap_gharial"),
    "region_exclusive_outer.gd": ("spoutling_gargoyle", "rushclaw_grazer"),
    "region_exclusive_wave03_surface.gd": ("candlecap_mole", "hushdraft_fennec", "reedglass_strider"),
    "region_exclusive_wave03_outer.gd": ("marchbox", "fossilfern_titan", "thistlebeard_bison"),
    "region_exclusive_wave04_surface.gd": ("cobblepeck", "thundercomb_roc", "lilyglass_lurker"),
    "region_exclusive_wave04_outer.gd": ("hedge_herald", "veinlight_borewyrm", "prairie_dustcloak"),
}
WATCH_ATLASES = {"rushclaw_grazer", "thistlebeard_bison", "prairie_dustcloak"}


def exclusive_encounter_atlases():
    """Pin profile ownership, runtime callers and the existing travel gates."""
    owners = {id: "scripts/" + file for file, ids in EXCLUSIVE_PROFILES.items() for id in ids}
    if len(owners) != 16:
        raise RuntimeError("Exclusive encounter profile set changed")
    # Inspect only project runtime/source content, no tool fixtures or archives.
    # Skip ignored Node install/build files if present in an author checkout.
    paths = {}
    for folder in ("scripts", "content", "data", "web", "multiplayer/server"):
        for directory, dirs, files in os.walk(PROJECT / folder):
            dirs[:] = [d for d in dirs if d not in {"node_modules", ".git", "build"}]
            for name in files:
                path = Path(directory) / name
                if path.suffix in {".gd", ".json", ".js", ".mjs", ".ts", ".html"} and name != "package-lock.json":
                    paths[path.relative_to(PROJECT).as_posix()] = path.read_text(encoding="utf-8")
    for name, ids in EXCLUSIVE_PROFILES.items():
        body = paths["scripts/" + name]
        keys = tuple(re.findall(r'(?m)^\s*"([a-z_]+)": \{\s*$', body))
        if keys != ids:
            raise RuntimeError(f"Exclusive encounter profile table changed: {name}")
    rx = re.compile(r"\b(?:" + "|".join(owners) + r")\b")
    readers = {id: set() for id in owners}
    for path, body in paths.items():
        for id in set(rx.findall(body)):
            readers[id].add(path)
    for id, profile in owners.items():
        expected = {profile, "scripts/enemy.gd"}
        if id in WATCH_ATLASES:
            expected |= {"scripts/underroot/plains_roadwork.gd", "scripts/underroot/plains_watch.gd"}
        if readers[id] != expected:
            raise RuntimeError(f"Exclusive encounter acquired a new reader: {id}: {sorted(readers[id] ^ expected)}")
    game = paths["scripts/game.gd"]
    def game_body(header):
        if game.count(header) != 1:
            raise RuntimeError(f"Exclusive encounter gate missing: {header}")
        return game.split(header, 1)[1].split("\nfunc ", 1)[0]
    preview = game_body("func _flourpuff_preview_allowed() -> bool:")
    spawn = game_body("func spawn_regional_exclusive_preview(id: String) -> Node3D:")
    watch = game_body("func plains_watch_sync()->void:")
    routes = game_body("func underroot_route(target_id:String)->bool:")
    watch_data = paths["scripts/underroot/plains_watch.gd"]
    ids = re.search(r'(?m)^const IDS:=(\[.*\])$', watch_data)
    if ('if OS.has_feature("web") or not "--regional-exclusive-preview" in OS.get_cmdline_user_args():' not in preview
            or 'if not _flourpuff_preview_allowed() or OS.get_environment("BELLROOT_EXCLUSIVE_ENCOUNTER") != id:' not in spawn
            or 'var allowed:bool=current==PlainsWatch.region(id) and world.region_stream.live.has(current) and PlainsWatch.eligible(flags,id)' not in watch
            or 'return W.ID if id=="prairie_dustcloak" else F.ID if id in IDS else ""' not in watch_data
            or ids is None or set(json.loads(ids.group(1))) != WATCH_ATLASES
            or 'source=="":' not in routes
            or 'Lebellia.nearby(player.global_position)!="watch"' not in routes
            or 'if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):' not in game):
        raise RuntimeError("Exclusive encounter native/late region gate changed")
    init_readers = {path for path, body in paths.items() if ".init_regional(" in body}
    if init_readers != {"scripts/game.gd"} or game.count(".init_regional(") != 2:
        raise RuntimeError("Exclusive encounter visual initialization acquired another caller")
    return {f"art/enemies/{id}.png" for id in owners}



# Ordered, already-authored combat VFX fallback rows. A fallback only moves
# when every occurrence is in a literal list whose first sheet is retained
# together with its exact metadata/import. The native build retains all art;
# Web eventually mounts these same original bytes with its ordinary far pack.
# Never move a selected effect, even if it is high-level or rarely used.
COMBAT_FALLBACK_ROWS = {
    "scripts/combat.gd": (
        ('"fire": ["fire/fireball", "fire/flame-pillar", "fire/fire-ring"],', "fire/fireball", ("fire/flame-pillar", "fire/fire-ring")),
        ('"ice": ["ice/frost-nova", "ice/ice-spikes", "ice/snowflake-burst"],', "ice/frost-nova", ("ice/ice-spikes", "ice/snowflake-burst")),
        ('"steel": ["impacts/hit-spark", "melee/sword-slash", "nature/quake"],', "impacts/hit-spark", ("melee/sword-slash",)),
        ('"earth": ["nature/quake", "nature/earth-spike"],', "nature/quake", ("nature/earth-spike",)),
        ('"none": ["arcane/mana-burst", "arcane/arcane-orb"],', "arcane/mana-burst", ("arcane/arcane-orb",)),
    ),
    "scripts/calling_vfx.gd": (
        ('["nature/tornado", "ice/ice-spikes"],', "nature/tornado", ("ice/ice-spikes",)),
    ),
}


def combat_sheet_sources(ids):
    return {f"art/vfx/{id}/{id.rsplit('/', 1)[1]}.{ext}"
            for id in ids for ext in ("png", "json")}


def combat_fallback_sources(owners):
    """Fail closed when ordered fallback dominance or package closure changes."""
    files = {p.relative_to(PROJECT).as_posix(): p.read_text(encoding="utf-8")
             for folder, glob in (("scripts", "*.gd"), ("content", "*.json"), ("data", "*.json"), (".", "*.tscn"), (".", "*.tres"))
             for p in ((PROJECT / folder).glob(glob) if folder == "." else (PROJECT / folder).rglob(glob))}
    moved_ids = set()
    primary_ids = set()
    expected = {}
    for path, rows in COMBAT_FALLBACK_ROWS.items():
        body = files[path]
        for row, first, ids in rows:
            if sum(line.strip() == row for line in body.splitlines()) != 1:
                raise RuntimeError(f"Ordered combat fallback row changed: {path}: {row}")
            primary_ids.add(first)
            moved_ids.update(ids)
            for id in ids:
                expected.setdefault(id, []).append((path, row))
    # Match every runtime mention, including a full resource path, to one
    # of the exact guarded rows. New direct references must re-audit the split.
    for id in moved_ids:
        leaf = id.rsplit("/", 1)[1]
        actual = [(path, line.strip()) for path, body in files.items()
                  for line in body.splitlines() if leaf in line]
        if sorted(actual) != sorted(expected[id]):
            raise RuntimeError(f"Combat fallback acquired new consumer: {id}: {actual}")
    # Known dynamic API consumers must be explicitly re-audited if new
    # callers appear (e.g. constructing an effect ID from a data table).
    call_counts = {"scripts/calling_vfx.gd": 3, "scripts/combat.gd": 8,
                   "scripts/main.gd": 3, "scripts/pixelfx.gd": 1}
    actual_call_counts = {}
    call = re.compile(r"\bPixelFX\.(?:spawn|resolve|has_sheet|pick|texture_path|sheet_path|metadata)\s*\(")
    for path, text in files.items():
        count = sum(bool(call.search(line)) for line in text.splitlines()
                    if not line.strip().startswith("#"))
        if count:
            actual_call_counts[path] = count
    if actual_call_counts != call_counts:
        raise RuntimeError("Combat fallback dynamic selector consumers changed")
    script_readers = {path for path, text in files.items() if "res://scripts/pixelfx.gd" in text}
    if script_readers != {"scripts/calling_vfx.gd", "scripts/combat.gd", "scripts/main.gd"}:
        raise RuntimeError("Combat fallback PixelFX script consumer changed")
    if moved_ids & primary_ids:
        raise RuntimeError("Combat fallback also selected as retained primary")
    # Selection is an ordered pick, including the tier-specific CallingVFX row.
    # Do not silently retain this optimization if the selectors become random,
    # direct indexing, or a post-load alternative selection mechanism.
    pick = files["scripts/pixelfx.gd"]
    calling = files["scripts/calling_vfx.gd"]
    combat = files["scripts/combat.gd"]
    for body, fragment in (
        (pick, 'static func pick(candidates: Array) -> String:\n\tfor id in candidates:\n\t\tif has_sheet(id):\n\t\t\treturn resolve(id)\n\treturn ""'),
        (pick, 'static func resolve(fx_id: String) -> String:\n\tif fx_id.begins_with("optional/"):'),
        (pick, 'if ResourceLoader.exists(ROOT + fx_id + ".png"):\n\t\treturn fx_id\n\tvar doubled := fx_id + "/" + fx_id.get_file()\n\tif ResourceLoader.exists(ROOT + doubled + ".png"):\n\t\treturn doubled'),
        (calling, 'return data[index]'),
        (calling, 'return PixelFX.pick(candidates(cls, tier, kind))'),
        (combat, 'id = PixelFX.pick(SKILL_FX.get(element, []))'),
    ):
        if fragment not in body:
            raise RuntimeError("Combat fallback selector changed")
    # Both actual packed imported texture and its .import must be present,
    # plus the raw frame JSON. A source file on disk alone does not prove it
    # was exported. All six dominant alternatives stay in boot.
    moved = combat_sheet_sources(moved_ids)
    primary = combat_sheet_sources(primary_ids)
    for source in sorted(moved | primary):
        expected_count = 2 if source.endswith(".png") else 1
        if owners.count(source) != expected_count:
            raise RuntimeError(f"Combat fallback pack closure changed: {source}")
    return moved, primary



# Only 17 specific regional civilian variants. The four Lite defaults, the
# eagerly constructed Rook companion, and Willowmere's two variants remain.
# This is a relocation of original imported bytes, not an artwork reduction.
DETACHED_CIVILIAN_VARIANTS = {
    "frog_amber", "frog_azure", "frog_moss", "frog_plum", "frog_rose",
    "owl_ash", "owl_barn", "owl_dusk", "owl_russet", "owl_umber",
    "rat_blue", "rat_charcoal", "rat_cocoa", "rat_cream",
    "turtle_ivory", "turtle_ochre", "turtle_slate",
}
RESIDENT_CIVILIAN_VARIANTS = {
    "frog_jade", "owl_snow", "rat_silver", "turtle_jade",
    "rat_russet", "turtle_coral", "turtle_olive",
}


def civilian_variant_atlases(owners):
    """Audit exact static consumers, region rows, fallbacks and travel gates."""
    files = {}
    for folder in ("scripts", "content", "data", "web", "multiplayer/server"):
        for directory, dirs, names in os.walk(PROJECT / folder):
            dirs[:] = [d for d in dirs if d not in {"node_modules", "build", ".git"}]
            for name in names:
                p = Path(directory) / name
                if p.suffix in {".gd", ".json", ".ts", ".js", ".html", ".mjs", ".tres", ".tscn"} and name != "package-lock.json":
                    files[p.relative_to(PROJECT).as_posix()] = p.read_text(encoding="utf-8")
    for p in (*PROJECT.glob("*.tscn"), *PROJECT.glob("*.tres")):
        files[p.name] = p.read_text(encoding="utf-8")
    detached = {"roam_var_" + x for x in DETACHED_CIVILIAN_VARIANTS}
    retained = {"roam_var_" + x for x in RESIDENT_CIVILIAN_VARIANTS}
    all_ids = detached | retained
    data_paths = {"content/regions/lebellia_population.json", "content/regions/lebellia_citizen_variants.json"}
    for path in data_paths:
        rows = json.loads(files[path])
        if len(rows) != 24 or {r["id"] for r in rows} != all_ids:
            raise RuntimeError("Civilian variant authored catalogue changed: " + path)
    # Exact consumers of the generated ID prefix, including dynamic selection.
    expected = data_paths | {
        "scripts/capital_species_3d.gd", "scripts/cloudgrove_celestial.gd",
        "scripts/cloudgrove_life_wave2.gd", "scripts/data.gd",
        "scripts/town_commons.gd", "scripts/town_domestic_courts.gd",
    }
    if {p for p, body in files.items() if "roam_var_" in body} != expected:
        raise RuntimeError("Civilian variant acquired a new source reader")
    for path in ("scripts/data.gd", "scripts/capital_species_3d.gd"):
        if any(id in files[path] for id in detached):
            raise RuntimeError("Civilian variant reached an eager actor or fallback: " + path)
    for path in ("scripts/town_commons.gd", "scripts/town_domestic_courts.gd"):
        for line in files[path].splitlines():
            if any(id in line for id in detached) and not line.lstrip().startswith(('"lebellia":', '"cloudgrove":', '"underroot":')):
                raise RuntimeError("Civilian variant moved to an ungated settlement: " + path)
    # The only dynamic population data reader is the actual gated city builder.
    if {p for p, body in files.items() if any(x.rsplit("/", 1)[1] in body for x in data_paths)} != {"scripts/lebellia_population.gd"}:
        raise RuntimeError("Civilian population data acquired a new consumer")
    # A new caller of the common model resolver needs an explicit dependency
    # review instead of quietly inheriting this optimization.
    model_readers = {
        "civic_performance", "cloudgrove_celestial", "cloudgrove_life_wave2",
        "hero", "interiors", "lebellia", "lebellia_civic_interiors",
        "lebellia_civic_life", "lebellia_outskirts", "lebellia_population",
        "lebellia_ring", "lebellia_ring_community", "lebellia_small_life",
        "lebellia_ward_life", "lodging_patrons", "region_stream",
        "regional_festivals", "town_commons", "town_daily_life",
        "town_domestic_courts", "willow_resident", "willowmere",
    }
    if {p for p, body in files.items() if "res://scripts/capital_species_3d.gd" in body} != {"scripts/" + p + ".gd" for p in model_readers}:
        raise RuntimeError("Civilian model resolver consumer graph changed")
    for builder, callers in {
        "cloudgrove_celestial": {"cloudgrove", "cloudgrove_celestial"},
        "cloudgrove_life_wave2": {"settlement_ecosystem", "cloudgrove_life_wave2"},
        "town_commons": {"settlement_ecosystem", "underroot/refuge_life", "town_commons"},
        "town_domestic_courts": {"settlement_ecosystem", "underroot/refuge_life", "town_domestic_courts"},
    }.items():
        needle = "res://scripts/" + builder + ".gd"
        actual = {p for p, body in files.items() if needle in body}
        if actual != {"scripts/" + name + ".gd" for name in callers}:
            raise RuntimeError("Civilian variant region builder consumer changed: " + builder)

    # Guard the actual resolver, Rook's atlas, region dispatch and admission.
    for path, snippet in (
        ("scripts/capital_species_3d.gd", 'const LITE_CIVILIANS={"frog":"roam_var_frog_jade","owl":"roam_var_owl_snow","rat":"roam_var_rat_silver","turtle":"roam_var_turtle_jade"}'),
        ("scripts/capital_species_3d.gd", 'var backup:="roam_var_rat_silver" if rat.begins_with("roam_var_rat_") else "roam_lebellia_guard_rat"'),
        ("scripts/data.gd", '"sheet": "roam_var_rat_russet"'),
        ("scripts/lebellia.gd", 'if region in ["lebellia","cloudgrove","willowmere"] and not game.require_later_pack():'),
        ("scripts/lebellia.gd", 'load("res://scripts/lebellia_population.gd").build(world,data)'),
        ("scripts/game.gd", 'if not require_later_pack():\n\t\t\treturn false\n\tvar staged:bool=OS.has_feature("web")'),
        ("scripts/game.gd", 'if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):'),
        ("scripts/region_stream.gd", 'if eager or capital_transition or current!="" or OS.has_feature("web"):'),
        ("scripts/settlement_ecosystem.gd", 'if id=="cloudgrove":preload("res://scripts/cloudgrove_life_wave2.gd").attach'),
        ("scripts/underroot/refuge_life.gd", 'load("res://scripts/town_commons.gd").attach(parent,"underroot",lite)'),
        ("scripts/underroot/refuge_life.gd", 'load("res://scripts/town_domestic_courts.gd").attach(parent,"underroot",lite)'),
    ):
        if snippet not in files[path]:
            raise RuntimeError("Civilian variant travel or resolver guard changed: " + path)
    move = {"art/capital_pixel/" + id + ".png" for id in detached}
    keep = {"art/capital_pixel/" + id + ".png" for id in retained}
    if len(move) != 17 or len(keep) != 7 or move & keep:
        raise RuntimeError("Civilian variant split membership changed")
    for source in move | keep:
        if owners.count(source) != 2:
            raise RuntimeError("Civilian variant import/remap closure changed: " + source)
    return move, keep



# Original atlases exclusive to the mounted Willowmere/Fen, Lower Roads
# refuge, Great Plains and exterior region actors.  The ordinary base
# species, globally openable SideTales and shared companion sheets stay.
LATE_REGION_ACTORS = {
    "fox_rowan_woodland_flowers_sword", "fox_rowan_festival_circlet_crook",
    "fox_rowan_courier_cap_wand", "fox_rowan_base",
    "salamander_marl_shell_mushroom_flute", "salamander_marl_leaf_lily_lantern",
    "beetle_brindle", "mouse_tuck", "turtle_orra_rain",
    "woodland_squirrel", "woodland_falcon", "woodland_raven",
}
# Fingerprints of only the audited literal actor rows (not entire scripts).
# Changing a location, caller or owner must trigger a new dependency audit.
LATE_REGION_ACTOR_ROWS = {
    "scripts/willowmere.gd": "d2a5e9f21ab6e9baaeddf85814e37547f9f862a9dc6db76cc53c7eabb19c10f9",
    "scripts/willowmere_fen.gd": "bb4ef2f02a193b27a733ace7d87d582a110a306dae57ed7c7f280a4c354a01b3",
    "scripts/underroot/exterior_region.gd": "f1c130a124e3da7a1843db1c6f3f9dbb616c0a70bcc6d1900d06ffcb7f77f4c8",
    "scripts/underroot/great_plains_life.gd": "8104c91009fa963d2f75931cd68a4fd5c5f2c14c2ef22d40e3b367dbb96c2d58",
    "scripts/underroot/great_plains_region.gd": "54e2ff10e0dfa637876bceae26bef567f783348280237081b7d81fdc4d6683c9",
    "scripts/underroot/plains_settlement.gd": "97600724335ff08f5a0ca55a41b80fd615eb887203f8c0d73882b3b229e3fdf8",
    "scripts/underroot/refuge_life.gd": "5f4677ccf8206794d7c09f041a845ca1a74fbcdf1fd2f8a30e038665c876f356",
    "scripts/underroot/windgrass_region.gd": "4e40c2c50b2cc50eb8d11321efbca245947b6db5e1de2770043ad267cd1c6329",
}
LATE_REGION_JSON_ROWS = {
    "content/regions/exterior_expansion.json": {
        ("regions", 0, "sites", 0, "sheet"): "woodland_squirrel",
        ("regions", 0, "sites", 2, "sheet"): "fox_rowan_courier_cap_wand",
        ("regions", 0, "sites", 3, "sheet"): "woodland_squirrel",
        ("regions", 1, "sites", 0, "sheet"): "woodland_raven",
        ("regions", 1, "sites", 2, "sheet"): "woodland_falcon",
    },
    "content/regions/exterior_services.json": {
        ("regions", "great_plains_frontier", "shop", "sheet"): "fox_rowan_courier_cap_wand",
        ("regions", "briarwood_commons", "shop", "sheet"): "woodland_squirrel",
        ("regions", "highwind_ridge", "shop", "sheet"): "woodland_raven",
    },
}


def late_region_actor_atlases(owners):
    """Fail closed on new readers, actor ownership, and detached entry gates."""
    files = {}
    for folder in ("scripts", "content", "data", "web", "multiplayer/server"):
        for directory, dirs, names in os.walk(PROJECT / folder):
            dirs[:] = [d for d in dirs if d not in {"node_modules", "build", ".git"}]
            for name in names:
                p = Path(directory) / name
                if p.suffix in {".gd", ".json", ".ts", ".js", ".html", ".mjs", ".tres", ".tscn"} and name != "package-lock.json":
                    files[p.relative_to(PROJECT).as_posix()] = p.read_text(encoding="utf-8")
    for p in (*PROJECT.glob("*.tscn"), *PROJECT.glob("*.tres")):
        files[p.name] = p.read_text(encoding="utf-8")
    token = re.compile(r"(?<![A-Za-z0-9_])(?:" + "|".join(sorted(LATE_REGION_ACTORS)) + r")(?![A-Za-z0-9_])")
    actual = {path for path, text in files.items() if token.search(text)}
    if actual != set(LATE_REGION_ACTOR_ROWS) | set(LATE_REGION_JSON_ROWS):
        raise RuntimeError("Late regional actor acquired a new reader: " + str(sorted(actual)))
    for path, digest in LATE_REGION_ACTOR_ROWS.items():
        rows = [line.strip() for line in files[path].splitlines() if token.search(line)]
        if hashlib.sha256("\n".join(rows).encode()).hexdigest() != digest:
            raise RuntimeError("Late regional actor literal owner row changed: " + path)
    def occurrences(obj, path=()):
        if isinstance(obj, dict):
            for key, value in obj.items():
                yield from occurrences(value, path + (key,))
        elif isinstance(obj, list):
            for index, value in enumerate(obj):
                yield from occurrences(value, path + (index,))
        elif isinstance(obj, str) and token.search(obj):
            yield path, obj
    for path, expected in LATE_REGION_JSON_ROWS.items():
        doc = json.loads(files[path])
        if dict(occurrences(doc)) != expected:
            raise RuntimeError("Late regional actor JSON owner changed: " + path)
        if path.endswith("exterior_expansion.json") and [r.get("id") for r in doc["regions"]] != ["briarwood_commons", "highwind_ridge"]:
            raise RuntimeError("Late regional actor exterior route ownership changed")
    # Runtime consumers must still be the audited streamed region builders.
    for module, callers in {
        "great_plains_life": {"underroot/great_plains_region"},
        "great_plains_region": {"region_stream"},
        "plains_settlement": {"game", "underroot/great_plains_region", "underroot/windgrass_region"},
        "windgrass_region": {"region_stream", "underroot/exterior_region", "underroot/great_plains_life"},
        "exterior_region": {"region_stream"},
        "refuge_life": {"game", "region_stream", "windows", "underroot/journey", "underroot/routes"},
        "exterior_service_props": {"underroot/exterior_region", "underroot/great_plains_region", "underroot/windgrass_region"},
    }.items():
        needle = "res://scripts/underroot/" + module + ".gd"
        if {p for p, b in files.items() if needle in b} != {"scripts/" + name + ".gd" for name in callers}:
            raise RuntimeError("Late regional actor builder caller graph changed: " + module)
    for path, fragment in (
        ("scripts/region_stream.gd", 'elif id=="willowmere":\n\t\t\tWillow.build(world)'),
        ("scripts/region_stream.gd", 'elif id=="willowmere_fen":\n\t\t\tFen.build(world)'),
        ("scripts/region_stream.gd", 'if id in exterior.ids() and (not is_instance_valid(world.game) or not world.game.exterior_allowed(id)):'),
        ("scripts/region_stream.gd", 'if id=="great_plains_windgrass" and (not is_instance_valid(world.game) or not world.game.windgrass_allowed()):'),
        ("scripts/region_stream.gd", 'if id=="great_plains_frontier" and (not is_instance_valid(world.game) or not world.game.plains_allowed()):'),
        ("scripts/region_stream.gd", 'if not is_instance_valid(world.game) or not world.game.underroot_region_allowed(id):'),
        ("scripts/game.gd", 'if not Willowmere.holds(player.global_position) and player.global_position.distance_to(Willowmere.FERRY)<1.55 and Willowmere.open(flags,player.level) and not dungeon.inside() and player.alive and not in_combat():\n\t\tif not require_later_pack():return'),
        ("scripts/game.gd", 'if pack != null and not pack.mounted and not starter_resume_safe(d, _resume_offline()):\n\t\tif not require_later_pack():'),
        ("scripts/game.gd", 'return plains.enabled() and underroot_route_allowed() and plains.eligible(flags)'),
        ("scripts/game.gd", 'return plains_allowed() and load("res://scripts/underroot/windgrass_story.gd").eligible(flags)'),
        ("scripts/game.gd", 'return plains_allowed() and load("res://scripts/underroot/exterior_story.gd").eligible(id,flags)'),
        ("scripts/game.gd", 'Lebellia.nearby(player.global_position)!="watch"'),
        ("scripts/lebellia.gd", 'if region in ["lebellia","cloudgrove","willowmere"] and not game.require_later_pack():'),
        ("scripts/region_stream.gd", 'if eager or capital_transition or current!="" or OS.has_feature("web"):'),
        ("scripts/willowmere.gd", 'sprite.texture = Hero.sheet_frame(id,0,0)'),
        ("scripts/underroot/refuge_life.gd", 'load("res://art/heroes/"+sheet+".png") as Texture2D'),
        ("scripts/underroot/exterior_service_props.gd", 'vendor.texture=preload("res://scripts/hero.gd").sheet_frame(shop.sheet,0,0)'),
        ("scripts/hero.gd", 'else load("res://art/heroes/%s.png" % id)'),
    ):
        if fragment not in files[path]:
            raise RuntimeError("Late regional actor mount/loader gate changed: " + path)
    result = {"art/heroes/" + id + ".png" for id in LATE_REGION_ACTORS}
    if len(result) != 12 or any(owners.count(p) != 2 or not (PROJECT / p).is_file() for p in result):
        raise RuntimeError("Late regional actor import closure changed")
    return result


def read_pack(data):
    if data[:4] != b"GDPC":
        raise ValueError("Not a Godot pack")
    version, _, _, _, flags = struct.unpack_from("<5I", data, 4)
    base, directory = struct.unpack_from("<QQ", data, 24)
    if version < 3 or flags != REL_FILEBASE:
        raise ValueError(f"Unsupported pack (version {version}, flags {flags})")
    count = struct.unpack_from("<I", data, directory)[0]
    at = directory + 4
    entries = []
    for _ in range(count):
        length = struct.unpack_from("<I", data, at)[0]
        name = data[at + 4:at + 4 + length]
        at += 4 + length
        offset, size = struct.unpack_from("<QQ", data, at)
        tail = data[at + 16:at + 36]          # md5 + file flags
        at += 36
        entries.append((name, base + offset, size, tail))
    return entries


def write_pack(path, header, data, entries):
    out = bytearray(header[:HEADER])
    index = bytearray(struct.pack("<I", len(entries)))
    for name, offset, size, tail in entries:
        out += bytes(-len(out) % ALIGN)
        index += struct.pack("<I", len(name)) + name
        index += struct.pack("<QQ", len(out) - HEADER, size) + tail
        out += data[offset:offset + size]
    out += bytes(-len(out) % ALIGN)
    struct.pack_into("<QQ", out, 24, HEADER, len(out))
    out += index
    path.write_bytes(out)


def sources(data, entries):
    """Map each packed path to the project file it came from."""
    plain = lambda n: n.rstrip(b"\0").decode().removeprefix("res://")
    owner = {}
    for name, offset, size, _ in entries:
        path = plain(name)
        if path.endswith((".import", ".remap")):
            text = data[offset:offset + size].decode("utf-8", "ignore")
            for target in re.findall(r'res://(\.godot/(?:imported|exported)/[^"\]\s]+)', text):
                owner[target] = path.rsplit(".", 1)[0]
    result = []
    for entry in entries:
        path = plain(entry[0])
        source = owner.get(path) or re.sub(r"\.(import|remap)$", "", path)
        result.append(source)
    return result


def preloaded():
    found = set()
    for script in (PROJECT / "scripts").rglob("*.gd"):
        found.update(re.findall(r'preload\(\s*"res://([^"]+)"', script.read_text(encoding="utf-8")))
    return found


def split(output, keep_original=False):
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    # SideTales globally refreshes all unlocked figures even when their
    # remote region's pack is withheld. These actual authored sprites
    # are boot dependencies, although dynamically resolved by Hero.
    figure_sources = side_tale_figure_sources(PROJECT)
    keep = preloaded() | figure_sources
    owners = sources(data, entries)
    if not figure_sources <= set(owners):
        raise RuntimeError(f"Missing live SideTales figures: {sorted(figure_sources - set(owners))}")
    # Explicit membership and preload fences: fail rather than silently
    # shipping a missing trial atlas or narrowing a known split.
    cloud_late = CLOUD_TRIAL_ATLASES | cloud_room_glbs() | capital_civic_atlases() | late_amenity_glbs() | detached_ambience() | detached_cavern_ambience() | exclusive_encounter_atlases() | detached_room_glbs() | late_sky_room_glbs() | late_sky_resident_atlases() | hinterland_room_glbs()
    fallback_late, fallback_primary = combat_fallback_sources(owners)
    cloud_late |= fallback_late
    civilian_late, civilian_keep = civilian_variant_atlases(owners)
    cloud_late |= civilian_late
    cloud_late |= late_region_actor_atlases(owners)
    if civilian_keep & cloud_late or any(LATER.search(source) and source not in keep for source in civilian_keep):
        raise RuntimeError("Civilian variant fallback would leave boot")
    if fallback_primary & cloud_late or any(LATER.search(source) and source not in keep for source in fallback_primary):
        raise RuntimeError("Combat fallback dominant alternative would leave boot")
    if cloud_late & keep:
        raise RuntimeError("Audited late asset has a hard preload")
    if not cloud_late <= set(owners):
        raise RuntimeError(f"Missing audited late assets: {sorted(cloud_late - set(owners))}")
    core, later = [], []
    for entry, source in zip(entries, owners):
        (later if (LATER.search(source) or source in cloud_late) and source not in keep else core).append(entry)
    if not later:
        raise RuntimeError("Nothing matched the later-pack rules")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    for old in packs.glob("later-*.pck"):
        old.unlink()
    temp = packs / "later.tmp"
    write_pack(temp, data, data, later)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"later-{digest}.pck"
    temp.replace(target)
    if keep_original:
        (output / "index.full.pck").write_bytes(data)
    write_pack(pack, data, data, core)
    record = {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}
    print(f"Split pack: boot {pack.stat().st_size} bytes, later {record['bytes']} bytes "
          f"({len(later)} of {len(entries)} files)")
    return record


# Only resources exclusive to the optional six-page Chapter 0 storybook.
# Shared beds, chapter 1 interludes, UI, geometry and all scripts stay put.
PROLOGUE = re.compile(r"^art/(?:prologue/(?:page|sheet)_[1-6]\.jpg|narration/p[1-6]\.ogg)$")


def split_prologue(output):
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    keep = preloaded()
    core, optional = [], []
    for entry, source in zip(entries, sources(data, entries)):
        (optional if PROLOGUE.fullmatch(source) and source not in keep else core).append(entry)
    # Files may have both a remap and imported payload, so derive membership
    # from the full path map rather than a raw count of packed entries.
    optional_entries = set(optional)
    owners = {source for entry, source in zip(entries, sources(data, entries)) if entry in optional_entries}
    required = {f"art/prologue/{kind}_{n}.jpg" for kind in ("page", "sheet") for n in range(1, 7)} | {f"art/narration/p{n}.ogg" for n in range(1, 7)}
    if not required <= owners:
        raise RuntimeError(f"Missing prologue media: {sorted(required - owners)}")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    for old in packs.glob("prologue-*.pck"):
        old.unlink()
    temp = packs / "prologue.tmp"
    write_pack(temp, data, data, optional)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"prologue-{digest}.pck"
    temp.replace(target)
    write_pack(pack, data, data, core)
    print(f"Prologue pack: {target.stat().st_size} bytes, {len(optional)} entries")
    return {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}


# Chapter I page text and all decisions stay in scripts/story_pages.gd.
# The optional rendered media are exclusively referenced by the story pages,
# and share no resource paths with traversal, actor atlases or UI geometry.
CHAPTER1_MEDIA = re.compile(
    r"^art/(?:chapter1/(?:bell|drawer|gap|light|rain|wheel)(?:_sheet)?\.jpg|"
    r"narration/(?:bell|drawer1|drawer2|gap|light|rain|wheel)\.ogg)$"
)
CHAPTER1_SOURCES = {
    f"art/chapter1/{name}{suffix}.jpg"
    for name in ("bell", "drawer", "gap", "light", "rain", "wheel")
    for suffix in ("", "_sheet")
} | {
    f"art/narration/{name}.ogg"
    for name in ("bell", "drawer1", "drawer2", "gap", "light", "rain", "wheel")
}


def split_chapter1(output):
    """Move only exact, optional story media into a content-addressed pack."""
    pack = output / "index.pck"
    data = pack.read_bytes()
    entries = read_pack(data)
    owners = sources(data, entries)
    if CHAPTER1_SOURCES & preloaded():
        raise RuntimeError("Chapter I optional media has a hard script preload")
    core, media = [], []
    for entry, owner in zip(entries, owners):
        (media if CHAPTER1_MEDIA.fullmatch(owner) else core).append(entry)
    found = {owner for owner in owners if CHAPTER1_MEDIA.fullmatch(owner)}
    if found != CHAPTER1_SOURCES:
        raise RuntimeError(f"Chapter I media set changed: {sorted(CHAPTER1_SOURCES ^ found)}")
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    temp = packs / "chapter1.tmp"
    write_pack(temp, data, data, media)
    digest = hashlib.sha256(temp.read_bytes()).hexdigest()
    target = packs / f"chapter1-{digest}.pck"
    temp.replace(target)
    write_pack(pack, data, data, core)
    for old in packs.glob("chapter1-*.pck"):
        if old != target:
            old.unlink()
    print(f"Chapter I media pack: {target.stat().st_size} bytes, {len(media)} entries")
    return {"file": target.name, "bytes": target.stat().st_size, "sha256": digest}


if __name__ == "__main__":
    split(Path(sys.argv[1]), "--keep-original" in sys.argv[2:])
