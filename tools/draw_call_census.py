#!/usr/bin/env python3
"""Draw-call census: static cull/shadow coverage audit (ratchet guard).

Draw calls are the weakest tracked dimension (Fogwood 1042 vs the 400
desktop budget in docs/quality-ledger.json). Runtime draw calls need a
--shot capture to re-measure, but the *coverage* that keeps them down —
range culls and shadow-pass skips on every placement family — is visible
in source and must never silently regress. This census counts that
coverage across scripts/**/*.gd and fails (--check, the default) if any
floor drops or a named guard disappears.

It is a coverage census, not a runtime profiler: counts are assignment
sites in source, so one placer helper covering thousands of props counts
once. Floors raised 2026-12-18 20:45 opt wave (VineLeaves cells +
outer-recipe halves gained range culls: visibility 63 -> 65; settlement
attach families 65 -> 80, placement wave 2026-12-18 21:22); raise them when a wave
extends coverage, never lower them without a ledger regression note.
Floors raised 2026-12-18 22:00 foundry wave (StaticBatch singleton
buckets culled in place: visibility 81 -> 82); opt 22:45 MultiMesh
patch streaming (cloudgrove props bands + lebellia flower/ground-cover
patches: visibility 82 -> 85); QA orchard/roots wave (joined prop GLBs
culled in _prop: visibility 86 -> 90). QA Fogwood-profile wave
(region_vistas scenic models joined + culled + shadow-off, the last
raw multi-node GLB placer: visibility 90 -> 92, shadow-off
106 -> 112; shadow floor had lagged actuals since the settlement
fauna / vfx waves, now locked at measured). Draw ratchet 2026-12-19
(world_stream patches cull 58+spread on desktop: visibility 92 -> 93).
Opt 2026-12-19 01:45: omni-light distance fade guard + shadow floor
112 -> 116 (= measured actual). Ember-cover 2026-12-19: frontier cover patches (last queued unculled
MultiMesh family; regional_civic_dressing split stays rejected per
#289): visibility 93 -> 94. Placement 2026-12-19: hinterland
domiciles (91 meshes/9 sites) range-cull 62/40: visibility 94 -> 95.
Foundry 2026-12-19 02:00: Label3D sign/plate family (82 far-unculled
surfaces at orchard, largest remaining far family) range-culls 58+6 via
game._label3d, town._label, cloudgrove._landmark_label and
StaticBatch.cull_unmerged label pass: visibility floor 95 -> 103
(measured 103 after incl. 2 guard comparisons; floor lagged actual 96).
Enemy/NPC sprite shadow profile 2026-12-19 (unit.gd
apply_shadow_profile: actor billboards cast only within 24 m,
large/boss scale to the 36 m sun range; enemy + town NPC call
sites): shadow-off floor locked at measured (see FLOORS).
Opt wave 33: join_kit_landmarks also bakes late-phase PrimitiveMesh
pieces on merge()'s 8 m grid (resident surfaces 2270 -> 2130 at
orchard, runtime draws flat); named guard added, floors unchanged
(coverage counts assignment sites, not joined pieces).
Opt wave 37: ground-hugging shadow sweep + particle cast_shadow off
(shadow-off floor 117 -> 129 = measured). Opt wave 34: range-preserving join opt-in for the world scenic
pockets (11 holders x ~10 surfaces at range 48/28, largest named
in-frustum family at orchard/roots, 10 surfaces each -> 2); named
guards added, floors unchanged.

Wave 42 slice B: actor SpriteCull sweep + chorling shadow profile +
empty plate/mark hiding; visibility floor 103 -> 131 and shadow-off 129 -> 132 (locked
at measured actual post-#43, floors had lagged).

Usage:
  python3 tools/draw_call_census.py           # report + check (exit 1 on regression)
  python3 tools/draw_call_census.py --json    # machine-readable report
  python3 tools/draw_call_census.py --selftest  # prove regression detection works
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# metric -> floor (minimum assignment sites across scripts/**/*.gd)
FLOORS = {
    "visibility_range_end_assignments": 132,
    "shadow_off_assignments": 132,
    "static_batch_merge_calls": 12,
}

# Named guards: file -> substrings that must all be present. Each is a
# placement family that range-culls (or streams) instead of drawing
# across the whole map; losing one is a draw-call regression even if the
# raw counts above are propped up elsewhere.
GUARDS = {
    "scripts/static_batch.gd": [
        "merged.visibility_range_end = 58.0",
        "merged.visibility_range_end_margin = 6.0",
        # Singleton buckets culled in place (foundry 22:00): a lone
        # static piece must not draw at any distance.
        "piece.visibility_range_end = 58.0",
        "piece.visibility_range_end_margin = 6.0",
        # Merged prop GLBs (QA orchard/roots): multi-node GLBs join to
        # one surface per material instead of a draw per node.
        "static func merged_prop_mesh",
        # Label3D sign pass in cull_unmerged (foundry 2026-12-19).
        "sign.visibility_range_end = 58.0",
        # Nested holder walk in cull_unmerged (opt 2026-12-19 02:45):
        # unnamed small primitives under plain holders were the top
        # far-unculled family at orchard/roots.
        "stack.append_array(child.get_children())",
        # Split-remainder join (placement 2026-12-19 10:15): a singleton
        # sibling surface must not block/cascade the multi-piece join.
        "var remainder := ArrayMesh.new()",
        # Primitive join (opt wave 33): interiors/scenery-phase
        # PrimitiveMesh pieces arrive after main's one merge and only
        # got ranged, never joined (727 resident at orchard).
        "var prim_mesh := piece.mesh as PrimitiveMesh",
        # Range-preserving opt-in (opt wave 34): a caller-ranged
        # family (scenic pockets, 48/28+0) joins without its range
        # being widened to the default 58+6.
        "cell_node.visibility_range_end = range_end",
        # Roughness atlas (opt wave 35): flower petal/eye and shroom
        # cap/spot emissive pairs differing only in roughness share
        # one surface, roughness riding the constant-UV atlas.
        "baked.roughness_texture = ImageTexture.create_from_image(roughness_img)",
        # Ground-hugging shadow sweep (opt wave 37): AABB top
        # <= 0.35 m pieces skip both PSSM splits.
        "static func shadow_off_ground_hugging",
        "const GROUND_SHADOW_TOP := 0.35",
        # Unified body+glow surface (opt wave 40): two-surface
        # body/emissive meshes become one surface (body texel +
        # per-vertex body albedo); emission Multiply so the body
        # texel stays dark.
        "static func unify_body_glow",
        "material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY",
        # Absorb-into-cell (opt wave 41): shadow-off singleton vc
        # pieces bake into same-fingerprint joined cells under tight
        # union-AABB caps (orchard draws 627 -> 624, prims +0.10%).
        "const ABSORB_MAX_UNION_DIAG := 22.0",
        "const ABSORB_MAX_GROWTH := 6.0",
    ],
    # Scenic pockets join per material in place (opt wave 34).
    "scripts/world_scenic_pockets.gd": [
        "StaticBatch.join_kit_landmarks(n,0,true,28.0 if lite else 48.0,0.0)",
    ],
    # _prop placements of joined GLBs range-cull like kit landmarks.
    # Sun shadow splits (draw ratchet 2026-12-19): explicit 2-split PSSM,
    # not the engine-default 4 — casters redraw per split.
    "scripts/main.gd": ["mi.visibility_range_end = 58.0",
                        "SHADOW_PARALLEL_2_SPLITS",
                        # Shadow range 36 m (opt 2026-12-19): fixed camera
                        # shows no ground past ~30 m.
                        "directional_shadow_max_distance = 36.0",
                        # Omni distance fade (opt 2026-12-19): far lamps
                        # fade out by the 58 m cull range on desktop/web,
                        # not only Lite-hidden.
                        "distance_fade_enabled = true",
                        "distance_fade_begin = 42.0",
                        # Ground-hugging sweep runs after the join
                        # and game-phase cull (opt wave 37).
                        "StaticBatch.shadow_off_ground_hugging(self, static_from)",
                        "SpriteCull.sweep(self)"],
    # Enemy actors (opt 2026-12-19): desktop sprite/plate range-cull
    # like chorlings; was Lite-only, ~278 far-unculled surfaces.
    "scripts/enemy.gd": [
        "sprite.visibility_range_end = 40.0 if Lite.on() else 58.0",
        "plate.visibility_range_end = 30.0 if Lite.on() else 40.0",
        # Shadow profile (below): merged here — a second dict key
        # silently shadowed these needles (QA 2026-12-21).
        "apply_shadow_profile(sprite, player_dist_sq, sprite_scale >= 2.0)",
    ],
    # Region vista scenic models (QA Fogwood profile): joined GLBs
    # cull + skip shadows instead of 36 raw multi-node instances.
    "scripts/region_vistas.gd": [
        "static func _scenic_model",
        "mi.visibility_range_end = 58.0",
    ],
    "scripts/scenery.gd": ["mi.visibility_range_end = 58.0",
                           # Wave 40 unify in mesh_of (grove/flora
                           # MultiMesh patches + landmarks).
                           "StaticBatch.unify_body_glow(meshes[id])"],
    "scripts/lebellia_environment.gd": ["visibility_range_end=58.0"],
    "scripts/underroot/story_kit_props.gd": ["visibility_range_end"],
    "scripts/cloudgrove_story_props.gd": ["visibility_range_end"],
    # World-stream flora/grove patches (draw ratchet 2026-12-19; #678):
    # desktop patches stamp exact custom_aabb and cull at 58 m from the
    # AABB near edge instead of drawing until the 82 m unload radius.
    # All three needles: plain 58.0 is only correct while the
    # custom_aabb stamp stays.
    "scripts/world_stream.gd": ["UNLOAD_RADIUS := 82.0", "LOAD_RADIUS := 58.0",
                                "node.custom_aabb=local_aabb",
                                "node.visibility_range_end=58.0",
                                "node.visibility_range_end_margin=6.0"],
    "scripts/region_stream.gd": ["minf(n.visibility_range_end,cap)", "SpriteCull.sweep(group)"],
    "scripts/lebellia_landmarks.gd": ["batch.visibility_range_end=75.0"],
    # Small-life clusters (opt 2026-12-18 21:45): local 12 m AABB batches.
    "scripts/lebellia_small_life.gd": ["node.visibility_range_end=58.0"],
    # Settlement fauna (placement 2026-12-18): critter parts cull
    # 48 m standard / 32 m Lite; root never StaticBatch-merges.
    "scripts/settlement_fauna.gd": ["m.visibility_range_end=32.0 if lite else 48.0"],
    # MultiMesh patch streaming (opt 2026-12-18 22:45): region-wide batches
    # split into recentred patches, culled at 58 m + patch spread.
    "scripts/cloudgrove_props_wave2.gd": ["node.visibility_range_end = 58.0 + spread"],
    # CloudgroveBatch cells (placement 2026-12-21): 40 m chunks recentred
    # on cell AABB centre, culled at 58 m + cell spread (were at origin).
    "scripts/cloudgrove_batch.gd": ["node.visibility_range_end = 58.0 + ceilf(spread)"],
    "scripts/lebellia_dressing.gd": [
        "node.visibility_range_end=58.0+spread",
        "inst.visibility_range_end=58.0+spread",
    ],
    "scripts/lebellia_outer_recipes.gd": ["batch.visibility_range_end=73.0"],
    # Ember-cover 2026-12-19: frontier verge-cover patches stream
    # at 58 m + patch spread (civic dressing split rejected, #289).
    "scripts/underroot/frontier_polish.gd": ["batch.visibility_range_end=58.0+spread"],
    # Enemy/NPC sprite shadow profile (draw ratchet 2026-12-19):
    # billboard actors are the sole grounding (no blob), so near cast
    # stays double-sided; beyond 24 m they skip both sun shadow splits.
    "scripts/unit.gd": ["const SHADOW_RANGE := 20.0",
                        "static func apply_shadow_profile"],
    "scripts/town.gd": ["Unit.apply_shadow_profile(actor, actor_dist_sq)",
                        # Label cull (below) merged: duplicate key
                        # shadowed this needle (QA 2026-12-21).
                        "l.visibility_range_end = 58.0"],
    # Settlement attach families (placement 2026-12-18): wrapper-built
    # meshes cull 62 m standard / 40 m Lite; roots never StaticBatch-merge.
    "scripts/town_daily_life.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/hamlet_gardens.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/regional_festivals.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/settlement_quiet_corner.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/town_commons.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/town_domestic_courts.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    "scripts/lebellia_ward_life.gd": ["n.visibility_range_end=40.0 if lite_mode else 62.0"],
    # Hinterland domiciles (placement 2026-12-19): 9 resident buildings,
    # 91 meshes, cull 62 m standard / 40 m Lite like settlement attach.
    "scripts/hinterland_architecture.gd": ["m.visibility_range_end=40.0 if lite else 62.0"],
    # Label3D signs/plates (foundry 2026-12-19 02:00): helpers that
    # spawn map-wide sign/name labels must range-cull them.
    "scripts/game.gd": ["l.visibility_range_end = 58.0"],
    "scripts/cloudgrove.gd": ["sign.visibility_range_end = 58.0"],
    # Particle emitters never cast (opt wave 37): motes/weather/fx
    # kept the default cast_shadow and redrew per PSSM split.
    "scripts/settlement_ecosystem.gd": [
        "particles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF"],
    # Actor billboards (wave 42 slice B): un-authored Sprite3D ranged
    # 58+6 (40+4 Lite) by sweep from main + region_stream, chorlings
    # on the 24 m shadow profile, empty plates/marks hidden.
    "scripts/sprite_cull.gd": ["const RANGE := 48.0",
                               "sprite.visibility_range_end = range_end"],
    "scripts/chorling.gd": ["Enemy.apply_shadow_profile(sprite, global_position.distance_squared_to(game.player.global_position))"],
}

PATTERNS = {
    "visibility_range_end_assignments": r"\.visibility_range_end\s*=",
    "shadow_off_assignments": r"cast_shadow\s*=.*SHADOW_CASTING_SETTING_OFF",
    "mesh_instance_sites": r"MeshInstance3D\.new\(\)",
    "multimesh_instance_sites": r"MultiMeshInstance3D\.new\(\)",
    "static_batch_merge_calls": r"StaticBatch\.merge\(|static_batch\.gd\"\)\.merge\(|batch\.merge\(",
}


def measure(root=ROOT):
    files = sorted((root / "scripts").rglob("*.gd"))
    texts = {f: f.read_text(errors="ignore") for f in files}
    counts = {
        name: sum(len(re.findall(pat, text)) for text in texts.values())
        for name, pat in PATTERNS.items()
    }
    counts["script_files"] = len(files)
    missing = []
    for rel, needles in GUARDS.items():
        text = (root / rel).read_text(errors="ignore") if (root / rel).exists() else ""
        for needle in needles:
            if needle not in text:
                missing.append(f"{rel}: guard missing: {needle}")
    return counts, missing


def check(counts, missing, floors=FLOORS):
    regressions = list(missing)
    for metric, floor in floors.items():
        if counts.get(metric, 0) < floor:
            regressions.append(
                f"{metric} {counts.get(metric, 0)} < floor {floor}")
    return regressions


def main(argv):
    if "--selftest" in argv:
        counts, missing = measure()
        assert not check(counts, missing), check(counts, missing)
        broken = dict(counts, visibility_range_end_assignments=0)
        assert check(broken, []), "floor regression not detected"
        assert check(counts, ["x: guard missing: y"]), "guard loss not detected"
        print("draw_call_census selftest: ok")
        return 0
    counts, missing = measure()
    regressions = check(counts, missing)
    if "--json" in argv:
        print(json.dumps({"counts": counts, "floors": FLOORS,
                          "regressions": regressions}, indent=1, sort_keys=True))
    else:
        print("draw-call census (source coverage, scripts/**/*.gd):")
        for name in sorted(counts):
            floor = FLOORS.get(name)
            suffix = f" (floor {floor})" if floor is not None else ""
            print(f"  {name}: {counts[name]}{suffix}")
        if regressions:
            print("REGRESSIONS:")
            for r in regressions:
                print(f"  {r}")
        else:
            print("census holds: cull/shadow coverage at or above floors")
    return 1 if regressions else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
