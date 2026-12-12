# Underroot Wave XVII | Foundations and Integration
Date: 2026-12-12. Merge c5e240d81e7254012023ca0b5d24f8c4acfaaa4e preserves Wave XVI ccc875f and exact live classic UI 3b87185 as parents. Implementation 730a133bd7448095be87050b1f098020a574fff8. Branch agent/underroot-integration-wave17-20261212.

## Implemented
- Merged production UI, resolved only roadmap append conflict preserving both histories; charter, journal, forge, travel controls retained. No live activation or save-schema change.
- Exported 75 authored StaticBody3D box bounds from eight regions, 18 portals including two external edges, at 0.001-unit resolution. Both Standard/Lite collision datasets identical. All portal floor and capsule clearance tests pass. Export SHA256: cf78b1efb2a9ad1411520a1c8cf2d81fe2738e67fb06bf445ced129f441e3f34. Candidate server now checks static support/obstruction at source and reciprocal arrival. AABB checks are conservative, not continuous movement simulation or dynamic obstacle/pack handling; external edges remain denied in shared candidate.
- Candidate SQLite transaction now returns a replay acknowledgment only when stored receipt matches current revision, region and instance. Stale receipts rejected; most recent 32 successful transition receipts retained per character. Pruned old-revision request fails compare-and-swap; request IDs outside retention may be reused at current revision. Live movement synchronization and client receipt application not implemented.
- Loopback-only test uses existing HMAC alpha ticket issuance/verification with ephemeral secret and server-owned character/instance bindings. Two WebSocket clients concurrently travel, reject malformed/expired/unbound/tampered tickets and spoofed character fields; storage close/reopen with reconnect and stale acknowledgment checks. Not Supabase auth, real player login, production presence, or PostgreSQL.
- Repository canon source matrix records existing observations, uncertainties, historical/implementation distinctions. External Master GDD not accessible via mounted Library; owner approval remains.
- Four concurrent local advisory review requests finished; coordinator implemented and verified code, 8-task Studio Swarm manifest and path ownership checks. Advisory reports are not independent acceptance or separate code authors.

## Verified exact implementation
| Suite | Result |
|---|---:|
| Charter/desk and failed-write recovery | 28/28 |
| Native route/reload certification | 1653/1653 (100 actual load_game calls) |
| Classic navigation desktop / touch landscape / narrow fixture | 79 / 79 / 76 |
| Storybook preferences and layout | 67/67 |
| Default disabled foundation | 11/11 |
| Authored collision export | 240/240 |
| Full native selftest | 542/542 |
| Node candidate groups | 12/12 |

2233 overlapping focused native checks plus 542 full native; 12 server groups separately. Native fixture coordinates and button signals, not physical device play. Default flag guard remains; browser Underroot, optional-pack missing recovery, measured 20-minute residency, real PostgreSQL CAS and account/server adapter remain outstanding. Initial collision export failed due to built-in snapped name collision; renamed helper, rerun clean. Initial merged Storybook test had two resources in use at exit; audio teardown fixed and rerun 67/67 with no errors. Charter deliberate save-write failure warning expected. No production deploy, push, database or player data mutation. No formal milestone accepted.

## Commands and evidence
All Godot runs with isolated scratch BELLROOT_QA_SAVE_ROOT and blank BELLROOT_WORLD_URL. Godot 4.7.2 native, --headless --path <worktree> --script res://tools/<suite>.gd --quit-after 3600; charter and certification with -- --qa-underroot-charter --qa-underroot-routes --qa-underroot-persistence --qa-underroot-navigator; touch fixtures -- --mobile and -- --mobile --portrait. Full --headless --path <worktree> -- --selftest. Node --test multiplayer/server/test/underroot_travel_candidate.test.js multiplayer/server/test/underroot_travel_store_candidate.test.js multiplayer/server/test/underroot_authenticated_handoff.test.js. Logs in SentinelX wave17 workspace. Independent reviewer unassigned; do not move any original gate to Accepted.
