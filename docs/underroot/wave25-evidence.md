# Underroot Wave XXV | Private expedition avatars and presence
Date: 2026-12-12. Parent 9047d98b5c02dc2969ae78328e47669b86b7f8e8. Implementation db4cb748cb302cd1af1e320ac786eeddf36730d9. Branch agent/underroot-avatar-wave25-20261212.

## Delivered
- Private expedition presence controller publishes only committed, validated server-owned positions. Same region and instance, 28-unit proximity, at most 29 nearest remote actors, stable ordering. No account or character identifiers in remote avatar entries; public peer ID, name, calling, coordinates and revision only.
- Integrates with existing explicit Underroot QA injection in world_presence.js. Successful snapshot/travel/step updates view; character selection and disconnect remove entries; expiry or invalid selection epoch pruned on tick. Stale revisions and blocked positions ignored. Dirty-only roster recomputation and unchanged packet suppression. No claim of capacity certification or cross-process distributed presence.
- Actual PostgreSQL integration harness exercises three Node accounts plus native Godot fixture on one isolated world server. Same-instance peers see each other after arrival, remote movement reflects committed position, region departure/disconnect remove actors; different instance and different region stay invisible.
- Native Godot rehearsal instantiates the existing main scene, real player, authored region stream and existing online_visual.gd remote sprite renderer. Applies confirmed Archive/Annex coordinates and bounded motion to real player in a frozen scratch scene, rejects stale local packet and verifies scratch save unchanged during handoff. Private QA fixture, separate socket, built-in shared_presence disconnected, local eligibility seeded by test. No normal gameplay client connection or authoritative region transfer in public world server; mainland and sidecar still separate. No new gameplay assets.
- Four concurrent Qwen advisory workers finished (handoff, visibility, client, performance); seven scoped DAG tasks; coordinator implementation and tests.

## Tests
| Suite | Result |
|---|---:|
| Real world server + isolated PostgreSQL integrated rehearsal | 47/47 |
| Native scene and socket checks (nested in integration) | 13/13 |
| Targeted Node server regression, 17 files | 58/58 |
| Visibility unit tests (nested in Node) | 3/3 |

Final 105 reported checks/groups, no failures or skips in these runs. Visibility tests include distance, isolation, stale/blocked data, expiry/epoch/close cleanup, idle suppression and bounded nearest list. No fresh full server/native/browser run; client gameplay scripts and prior Web freeze unchanged, server candidate source changed. No 30-client network load or endurance claim.

## Remaining
Actual gameplay world_presence.gd connection and avatar migration from mainland into the shared Underroot instance, client input reconciliation, server-tick movement and distributed leases, persistent account database and production worker pool, authoritative eligibility, unified economy/Vault/encounter mutations, browser and physical device certification remain. Native fixture shows rendering and handoff mechanics, not playable live shared expedition. Streaming prewarm deferred until comparable measurements. G01 LB15, G02 owner-approved encrypted restore, G03 matched hosted baseline, art/rights and independent acceptance remain blocked. No live deploy, push, or player-data mutation; release HOLD.

## Reproduction
Same private Unix-socket PostgreSQL16 and WSL bridge as Wave XXIV. GODOT_QA_BIN and NODE_PATH passed through WSLENV; bash tools/underroot_pg_presence_rehearsal.sh. Node --test --test-concurrency=1 for underroot_expedition_presence, underroot_presence_candidate, underroot_travel_candidate, underroot_travel_store_candidate, underroot_authenticated_handoff, underroot_oidc_native_handoff, oidc_verify, oidc_presence, world_account_lifecycle, world_presence, world_instances, world_movement, world_collision, world_cloudgrove_account, world_cloud_save, m35_hardening, m30_authority test files. No production credentials.
