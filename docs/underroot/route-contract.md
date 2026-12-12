# UR00.2 — Proposed route and authority contract
Status: reviewed development draft; no new destination is registered. Baseline a6f33481c67fe0400bbf22a9d61fd55df782f412.

Existing registry: `scripts/region_registry.gd` VERSION 1, entries for lebellia, cloudgrove, willowmere, willowmere_fen, plus dungeon IDs; `destination(pos)` retains legacy coordinate classification and returns empty for unknown positions. The trusted builder owns geometry/arrival, optional packs only visuals. Do not treat a catalog entry or its report as travel authority. Do not mutate existing IDs or coordinates. Existing preload failures are compile-time errors; do not invent recoverable runtime API behavior.

Proposed graph (IDs reserved in design only): lebellia <-> underroot_landing <-> underroot_refuge <-> underroot_lumenwater <-> dungeon:underroot_lantern_vault. Opening the first edge requires actual M24 completion + three distinct existing charter testimonies + explicit charter acceptance, reviewed separately. The briefing status is not a permission bit. Server must independently validate account/character, allowed source/target edge, proximity, state, instance and arrival. Unknown routes, old client capabilities, malformed input, stale transition/receipt, missing assets and disabled flags fail closed; preserve origin checkpoint. No changing weather or travel from existing Silent Root. Preserve legacy and current saves; propose additive versioning only after schema review. Keep Underroot routes unregistered/off until UR02 tests and owner canon review.

Acceptance: export collision from authored Godot geometry; compare server and client bounds and safe spawn; enumerate reciprocal edges; negative tests for source spoof, wrong instance, unknown map, denied eligibility, stale replay, missing pack, and legacy saves. 100 round-trip/reload fixtures, two-client handoff and reconnect. Must capture actual physical phone and hosting evidence before release. Worker input retained separately; generic immutable entries/preload advice not treated as an existing runtime API. Registry and shared server implementation remain future tasks.

## Wave XVI native contract freeze
Eight registered native QA IDs and reciprocal graph in scripts/underroot/routes.gd; original proposed graph above is historical. Current save schema and flags remain additive; no new IDs or transport. Native 100 reloads and integrated port geometry passed. Shared candidate JSON and isolated SQLite are not production authority. No release activation.

## Wave XVII candidate authority
Authored static box export with 18 capsule-clear portals, Standard/Lite equal. Candidate checks source and reciprocal arrival support and conservative obstacle overlap. Internal edges only. Receipt replay is current revision/region/instance only, bounded last 32 receipts per character; pruned old revision rejected. Signed fixture ticket tests are loopback-only, not live auth or movement. External edges, browser and dynamic packs remain gated. See wave17-evidence.md.

## Wave XXIII disposable PostgreSQL route contract
Real PostgreSQL row lock, atomic mutation/receipt, current-only replay, 32 receipts, source/destination collision and exact 30-fixture JS/SQL parity. Trusted identity only, no live migration. Native signed OIDC socket harness uses separate SQLite transport; integrated world presence and PostgreSQL adapter remains required. See wave23-evidence.md.

## Wave XXIV private presence adapter
Existing world server explicitly injected QA controller; signed selected-character binding, server-derived instance, revision/expiry/epoch checks, process-local predecessor transaction fence. Real PostgreSQL snapshot and bounded input step with static capsule substeps. Default absent in index.js. Test-only WSL psql bridge and pg-mem account repository, sidecar positions not gameplay avatars; no unified economy/Vault or hosted deployment. See wave24-evidence.md.

## Wave XXV expedition visibility
Committed sidecar positions feed region/instance/proximity-filtered private roster; epoch/expiry/disconnect cleanup, dirty-only updates, max 29 remote actors. Native scratch main scene applies server replies to actual avatar and existing sprite renderer, keeping built-in presence disconnected. No public gameplay avatar handoff or distributed authority. See wave25-evidence.md.

## Deep closure native exclusive session
Explicit scratch-profile native-only loopback capability using actual WorldPresence socket and input. Verified selected-character binding, exclusive mainland suppression, streamed state, remote avatar, safe return and two actual native clients. No public activation, live accounts or unified rewards. See DEEP_CLOSURE.md.

## Private pooled account/provision authority
Real isolated PostgreSQL accounts and expedition storage in one cluster; SQL active-account/character binding and restricted inner functions. Exclusive native provision capability uses existing merchant and shared travel revision. Fixed day spot in private QA. No public activation or shared crafting/health/Vault. See AUTHORITY_CLOSURE.md.

## Private authored economy contract
Godot-exported sites, gather yields, recipes and quest prerequisites; server-owned supplies and equipment under the same account/instance/revision as movement. Private native QA only; no public combat or permanent reward changes. See ECONOMY_CLOSURE.md.
