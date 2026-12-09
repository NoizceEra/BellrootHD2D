# Bellroot cumulative engineering audit and release checkpoint

Date: December 8, 2026 Mountain / December 9 UTC. Scope: reconcile existing milestone evidence and current candidate, perform fresh combined tests; not independent certification of every historical milestone. Source baseline 4587fef (Wave 5), main cd7bd90. Candidate branch performance/pseries-streaming deliberately stays separate from main while production backend is out of sync.

## Architecture and content evidence matrix
| Track | Existing verified source/evidence | Acceptance status |
|---|---|---|
| M1–M10 | Recovery records and retrospective criteria in MILESTONE_LEDGER and GOAL_M1_M25_CERTIFICATION | Original scope UNVERIFIED; do not mark certified |
| M11–M25 | Historical solo content, 5 callings, 45 advancement paths, 220 skills, 210 talents; 30 focused historical smoke checks, current combined native 515 assertions | Fresh combined native pass; historical individual scope, narrative/art signoff, desktop Save/Continue and physical devices still open |
| M26–M31 | Shared presence/identity, characters, save protocol, cooperative encounters, private expedition | Implemented local server; Render last verified M31, not all candidate capabilities |
| M32–M35 | Social/guild/economy, living-world three shared regions, spatial expedition, receipt/locking, batched transport; historical actual local PostgreSQL journey and restore | Fresh 166 server tests; production migration/restore and real hosted/device gates open |
| PRF / Studio | Stable IDs, immutable shared registry, retirement lifecycle, draft/diff/apply, map/skills/asset/economy and Performance Lab; solo library read-only | Fresh compatibility and Studio API/browser pass; full visual event/terrain/solo editor not complete |
| R1–R9 | Regional craft trail, five tactical arts, wardrobe and settlement growth, bestiary, research and stewardship, movement fixes, Silverwind | Partial implementation per R1_R9_EXECUTION_LEDGER; actual gameplay and art breadth, durable live ops, production verification open |
| P1 | Exact release audit, migration/recovery runbook | HOLD 1/5, no recoverable production backup proven |
| P2 | Native startup and stage profiles, QA diagnostics | Local samples; controlled browser startup/frame-time measurements not certified |
| P3 | Bounded hero and VFX caches, distant NPC texture deferral, data-only module validation | Partial; unified dependency/texture memory management and old cache pruning open |
| P4 | Indexed visual patches, 26 lazy interiors (two cached), kingdom/seven dungeon scene ownership, staged ferry prefetch | Implemented slices; continuous mainland geometry/entity partitioning open |
| P5 | Two hashed optional weather packs, verified delivery/fallback in minimal native/Web harnesses | Implemented cosmetic pilot; reload cache retention and full kingdom downloads open |
| P6 | Proximity-driven visual NPC updates, basic offscreen behavior | Partial; safe enemy lifecycle and shared ecology interest open |
| P7 | Studio diagnostics, registry and read-only module inspector | Partial; actual terrain/prefab authoring and scenario editor open |
| P8 | Native, backend, collision, Studio, package and minimal pack checks | Full game browser journey gate not yet certified; physical/mobile/hosted tests open |
| P9 | 4,096 synthetic patch scaling, Silverwind data migration, isolated Willowmere pilot | Prototype; no new fully playable independent kingdom |

## Cumulative local evidence
Wave 1: 125/496 initial scenery patches and 2,125/5,600 visual instances, 74.8%/62.1% residency reduction; headless startup one sample slower. Wave 2: 0/26 initial rooms, 1,156 room children deferred, 26/26 walkthrough; 35 exact queries over 4,096 synthetic descriptors. Wave 3: 0/8 remote scene groups initially, 1,209 direct children deferred; 9 loads/evictions and isolated Cloudgrove save restore. Wave 4: independent 1.35/1.47 MB optional packs, native HTTP 8/8 and minimal Edge runtime; original local PCK (including QA artifacts) 88.43 MB -> 63.58 MB. Wave 5: 20,358 exact rail-cell checks, 66.083 vs 4.886 ms isolated query; peak step 137.886 vs 11.027 ms individual samples. Wave 6: 25 data objects / 41 matching scene children, six negative cases, five-object isolated pilot collision eviction. These are distinct measurements from different QA slices, not a combined controlled performance benchmark.

## Fresh gate matrix
| Check | Result |
|---|---|
| Backend full | 166/166 after fixing stale Cloudgrove SHA |
| Godot combined native | 515/515; zero failures |
| Collision | 485/485 full/Lite and 29 walkable rectangles; only generated source hash refreshed |
| Shared content history | PASS against main; revision 817dec476657c3b5 |
| Region module | PASS original geometry signature and malformed inputs, isolated pilot eviction |
| Studio | PASS isolated API and actual Edge workbench |
| Full local Web export | PASS; PCK 63,592,844; WASM 39,514,754; 98.619 MiB essential package; parent-stamped precommit build |
| Full game browser | First run desktop boot wait timeout, rendered title screenshot; mobile viewport boot PASS, actual desktop multiplayer journey not completed |
| Production | HOLD 1/5 |
| Database recovery | HOLD; source/vault backup is NOT live DB recovery |

## Risk register and ordered next actions
1. P0 RELEASE: recoverable encrypted production backup including auth; compatible isolated restore and login/save evidence, migrations 003/004, matched Render/Vercel release and rollback rehearsal. No public rollout until this gate.
2. P1 PERFORMANCE/QA: reproduce desktop boot timing under idle workstation and actual hardware; complete two-browser live movement/save journey, physical iOS/Android and network jitter; measure cold/warm transfers/frame-time. Prior 90-player local soak p99 43.06ms is historical only, not hosted capacity.
3. P2 ARCHITECTURE: split mainland geometry and entity lifecycle, destination collision prepared before crossing; maintain server/native parity and safe save semantics. Some prior shutdown diagnostics emitted object-leak warnings; trace ownership and clean up rather than claim resolved.
4. P3 CONTENT: data schema footprint/overlap and walkable-route validation, visual Studio authoring (draft/validate/diff/apply), generalized versioned assets and cache pruning/reload; implement an approved new kingdom using this architecture only after release gates.
5. P4 GAMEPLAY/ART: targeted encounter tuning, approved new monsters/equipment/cosmetics, narrative choices, durable community systems. Frogs/toads remain only playable species until owner approval.
6. P5 RECOVERY: source and vault snapshots on same device are not offsite backups. Copy encrypted appropriate data to independent storage and verify restore. Preserve unrelated working tree; no blanket git add/reset. Existing local modified soak_m34.js and numerous generated/untracked files excluded from committed snapshot. No production DB backups included.

## Continuation sources
MILESTONE_LEDGER.md; GOAL_M1_M25_CERTIFICATION.md; UNIFIED_DEVELOPMENT_CHECKPOINT_2026_12_07.md; M35_IMPLEMENTATION_ACCEPTANCE.md; M35_RELEASE_RUNBOOK.md; POST_RELEASE_FRAMEWORK.md; BELLROOT_STUDIO_2.md; R1_R9_EXECUTION_LEDGER.md; P1_P9_STREAMING_AND_RELEASE_LEDGER.md; P_SERIES_WAVE6_MODULE_AUTHORING.md. Actual QA under build/qa/pseries6, retry separate. Earlier evidence remains historical and is not overwritten.

## Final browser acceptance update
Performance-mode retry passed two local authenticated synthetic desktop clients, both living-world states and reciprocal peer visibility, with actual remote movement observed. Boot samples 143.969s / 27.557s; no reported page errors. Automatic-mode timeout and mobile emulation result retained. This closes the local two-player Performance-mode journey slice, NOT the startup latency, real-device or public release gates. P8 remains partial.
