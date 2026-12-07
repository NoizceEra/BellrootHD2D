# Bellroot — M1–M25 Certification Evidence Matrix

**Goal:** [BELLROOT-CERT-001](GOAL_M1_M25_CERTIFICATION.md) · [GitHub tracking issue #23](https://github.com/NoizceEra/BellrootHD2D/issues/23)
**Initial audit baseline:** `aa66afd` · **Status:** CERTIFICATION IN PROGRESS. Fresh Godot 4.7.2 **30/30 focused native tests PASS** on the audit checkout; full regression and independent Linux CI on the final merged SHA are still separate verification gates. See the recorded machine-readable result in the worktree's `build/audit/m1-m25/results.json` (not tracked as a release binary).

**Legend:** `UNDEFINED` = no proven original M-series scope; `HISTORICALLY SHIPPED` = previously published, but this deep acceptance not yet signed; `FIRST SLICE / PILOT` = implemented testable scope but larger specification or experience can remain; `RC VERIFIED` = local/CI/hosting checks met but final game/device/owner gates open. **None of these equals newly CERTIFIED.**

| ID | Scope provenance | Main-source target | Targeted evidence on current main | Unresolved certification gates |
| --- | --- | --- | --- | --- |
| M1 | **UNDEFINED:** [recovery](MILESTONE_1.md) | To be traced in Git history | No original M-series mapping proven | Recover original definition or owner-approved replacement |
| M2 | **UNDEFINED:** [recovery](MILESTONE_2.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M3 | **UNDEFINED:** [recovery](MILESTONE_3.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M4 | **UNDEFINED:** [recovery](MILESTONE_4.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M5 | **UNDEFINED:** [recovery](MILESTONE_5.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M6 | **UNDEFINED:** [recovery](MILESTONE_6.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M7 | **UNDEFINED:** [recovery](MILESTONE_7.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M8 | **UNDEFINED:** [recovery](MILESTONE_8.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M9 | **UNDEFINED:** [recovery](MILESTONE_9.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M10 | **UNDEFINED:** [recovery](MILESTONE_10.md) | To be traced | No original M-series mapping proven | Provenance, scope and tests |
| M11 | [Cloudgrove living world](MILESTONE_11.md), historically shipped | Routes, Echoes, regional events | `cloudgrove_patrol`, `cloudgrove_echo`, `cloudgrove_content`, `cloudgrove_expansion`, `world_moments` | Finish original-history mapping and interactive route/mobile acceptance |
| M12 | [Regional witnesses](MILESTONE_12.md), historically shipped | Wick/Morel, fieldwork, care | `fieldwork`, `world_visual`, `world_moments` | Real player routes/dialogue/mobile |
| M13 | [Reedmarsh first contact](MILESTONE_13.md), historically shipped | Orra/Hesh first contact and art | `marsh_record`, `reedmarsh_npc` | Actual NPC visual and mobile acceptance |
| M14 | [Safe-passage restoration](MILESTONE_14.md), historically shipped | Finite resources and ribbons | `marsh_care`, `world_visual` | Manual in-game checkpoint / mobile |
| M15 | [Platform protection](MILESTONE_15.md), implemented | Backup save, touch, lite | `save_recovery`, `m15_touch`, `m15_lite` | Real Web browser Save→Continue, devices and context loss |
| M16 | [Amber Fields](MILESTONE_16.md), first slice | Evidence and NPC unlocks | `m16_amber`, `m16_npc` | Player route/story/device review |
| M17 | [Glasswater](MILESTONE_17.md), first slice | Evidence and Neri/Venn | `m17_glasswater`, `m17_npc` | Player route/story/device review |
| M18 | [Emberdeep](MILESTONE_18.md), first slice | Resource-funded finite work | `m18` | Balance/story/mobile |
| M19 | [Starfall](MILESTONE_19.md), first slice | Survey material sink | `m19` | Map route, world visual and device |
| M20 | [Silent Root](MILESTONE_20.md), first slice | Ledger and testimony | `m20` | Late-game route and device |
| M21 | [Professions](MILESTONE_21.md), pilot | Four Field Journal actions | `m21_professions`, `m21_journal` | Owner defines whether pilot meets full M21; balancing and mobile |
| M22 | [Dungeons](MILESTONE_22.md), first slice | Six one-time cache rewards | `m22_dungeon` | Real dungeon route, balance and device |
| M23 | [Companion health](MILESTONE_23.md), first slice | Injury-preserving scaling/labels | `m23_ally` | Actual five-calling accessible combat HUD |
| M24 | [First local climax](MILESTONE_24.md), playable | Chimecross lantern bridge, save/Cloudgrove choice | `m24_finale`, `story_convergence` | Owner ending, in-world and phone/desktop playthrough |
| M25 | [Solo RC1](MILESTONE_25.md), source/CI/production READY | Save migration, responsive title, Web bundle | `m25_save_contract`, Python fixture tests, independent CI and production SHA `b3428f9` | Real browser game Save→refresh→Continue, physical iOS/Android, owner approval |

## Current actionable defects / gaps

1. **Missing definition M1–M10** — created explicitly marked provenance recovery files, not fictional completion. Original Master GDD and historic PR scope must still be recovered.
2. **Missing M11 record** — created [reconstruction](MILESTONE_11.md) aligned to the current ledger and historical Cloudgrove tests.
3. **Cross-platform smoke scripts hard-coded `D:/tmp`** — replaced in 10 test scripts by Godot `user://`-based absolute temporary paths; these tests must pass natively and on the Linux certification CI workflow.
4. **Outdated release status documentation** — current ledger now distinguishes M25 RC1 production READY from final certification (still open).
5. **No full in-browser Save/Continue acceptance** — tracked in [issue #22](https://github.com/NoizceEra/BellrootHD2D/issues/22). A browser IndexedDB test marker is not a substitute.
6. **Physical device input and accessibility not signed off** — iPhone Safari, Android Chrome, touches, orientation, suspend/resume and performance to be verified by an authorized physical-device session.

## Automated evidence

Run `tools/audit_m1_m25.ps1` with pinned Godot 4.7.2. Its report `build/audit/m1-m25/results.json` stores the exact source commit and every focused native smoke. The manually dispatched [M1–M25 GitHub Actions workflow](../.github/workflows/m1-m25-certification.yml) is the independent cross-platform gate; it does **not** certify undefined original requirements or physical devices.

Do not mark the goal complete unless all 25 original or explicitly accepted replacement scopes have evidence and every release-critical gate is met.
