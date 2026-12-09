# Bellroot Studio 2 — PRF-2/PRF-3 development wave

Local authoring workbench. Baseline 502e9a7. Production deployment/recovery gates remain HOLD.

## Authoring workflows
- World Builder: Chimecross, Cloudgrove and Reedmarsh collision geometry from world_movement.js. Select an enemy or gather site by name or marker, click safe ground or edit X/Z. Shows blockers, walkable sky islands and arrival. Does not edit native terrain, NPCs, interiors, offline map geometry or actual collider definitions. Existing authored landmarks may be snapped by runtime safe-site search. New map placement checks half-unit clearance.
- Shared abilities: edit actual authoritative encounter resource budget, attack damage, slot multipliers/costs, enabled slot names/cooldowns, support costs/cooldowns and revive. Engine-owned attack availability and support identities are protected by compatibility ledger. This does not edit offline ability execution, dungeon combat or vitals formulas. Resource and balance bounds checked by compiler; existing live values preserved.
- Solo ability library: run Godot --headless --path . --script tools/studio/export_solo.gd. Reads actual Skills.base and unlock_level for five callings, 44 ability IDs each; exports 220 abilities and original advancement, trait, talent, mastery and modifier definitions into ignored build/studio-solo-inspector.json. Read-only reference; regenerated when source changes. This export is not a new runtime catalog.
- Assets: search and browse existing heroes, enemies, icons and VFX PNGs. Read-only preview, no file upload/delete. Fixed local API paths, extension/containment checks, capped inventory and size-limited preview.
- Crafting: visual ingredient rows with quantity, add/remove. Quest objectives: structured name/goal editing; stable IDs protected; new triggers still require server implementation.
- Regions/events: active duration, reward XP/Bells/material and existing objective selection. Five-minute cycle and two distinct participants/sites remain engine-owned; receipt namespaces stay unchanged.
- Undo/redo: bounded 40 draft snapshots, field-level before/after diff, Ctrl/Cmd+S to save, explicit local apply. Export draft before resetting stale content. Existing saved drafts from Studio 1 are intentionally stale after this schema expansion; do not silently overwrite or rebase.
- Dashboard and database inspection from Studio 1 retained. No credentials embedded, no production player data writes. One local editor session at a time.

## Verification
- Shared catalog source revision 5800469246dd724f. All existing balance defaults preserved. Compatibility history check against 502e9a7 passed.
- Full backend 150/150 passed with runtime changes; additional targeted suite 7/7 including new combat/event contract and field-diff test. Studio isolated API apply/security test 1/1.
- Godot solo export succeeded (220 definitions). Actual Edge browser smoke passed map position edit, undo/redo, shared combat edit, field-level review, structured recipes/quests, solo library, asset preview, event fields and reset. Browser captures in build/qa/studio2. Test changes remained disposable; no actual balance edits applied.
- Native game regression/Web export from previous checkpoint; no native gameplay code changed in this wave. Production and actual gameplay browser/device checks remain separate.

## Next
1. Native Godot map integration for terrain/interiors and event editor with explicit supported action/condition contracts.
2. Reviewed solo data migration and skill-effect/talent authoring, while preserving stable save IDs and online/offline rules.
3. Deeper asset dependency browser, animation preview/import review, audited player support, telemetry and staging.
4. Verified production DB recovery, matched deployments and always-on hosting. Do not expose Studio publicly.
