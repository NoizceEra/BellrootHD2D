# Lebellia Expansion → Underroot Expansion
**Wave VIII, 2026-12-11 — Owner-directed expansion, implementation ledger**

Source of truth: [capital GDD](LEBELLIA_CAPITAL_GDD_AND_ROADMAP.md), [Living World](LIVING_WORLD_EXPANSION_SPEC.md), [narrative](NARRATIVE_GDD.md), [decisions](DECISIONS.md). Lebellia is the social and travel heart of the known roads. Underroot is the next regional chapter, not a replacement of the Silent Root, Fen, existing dungeons, or any explanation of the Great Bell. Names and proposed lore below are working design, not established cosmological facts.

## Lebellia expansion: a place to live
| ID | Goal | Acceptance |
|---|---|---|
| LE01 | Heartroot and ward identity | distinct street silhouettes, historical masonry, planted corners, readable mobile paths, no collider mismatch |
| LE02 | Cozy living soundscape | original rights-cleared tracks, low-volume regional instrumentation, transitions/mute, seam, browser performance |
| LE03 | Residents and wildlife | varied routes and dwell rhythms, stable orientation, region-owned lifetime, no quest/shop interference; later shared daypart and species-specific activity |
| LE04 | Social interiors | first tavern and guild hall with entry/return, no clipping, accessible NPCs, no save trap |
| LE05 | Market and civic economy | server escrow and maintenance, receipt/recovery, tested two-client and restricted role paths; no simulated wealth duplication |
| LE06 | Festival and transport | calendar-consistent local displays, actual server-validated activities, moving caravan and safe boarding |
| LE07 | Archive and expedition desk | three charter testimonies and M24 completion gate a read-only Underroot survey briefing; future route requires separately validated map and story prerequisites |
| LE08 | Release readiness | full regression, physical phone, rendered client pairing, Web budget, compatible server, rollback and backup restoration |

## Underroot expansion: roads beneath the roads
A survey expedition investigates abandoned lower routes after M24 and the optional charter chapter. The council does not claim ownership over the root communities. The existing Silent Root remains a distinct location. Use witnessed, disputed accounts; no final origin claim, no new playable species, no mandatory retcon. Proposed thematic palette: moss-covered stone, warm lanterns, luminous fungi, roots and underground streams. Cozy refuges contrast with dangerous stretches without sacrificing readability.

| ID | Goal | Acceptance |
|---|---|---|
| UR00 | Lore/route contract | owner-directed expansion plan; explicit relation to existing maps, regional weather, known versus proposed facts |
| UR01 | Expedition briefing | read-only gated Northwatch copy; no new travel, loot or save flag; no spoilers for fresh characters |
| UR02 | Lower survey landing | distinct region ID, bidirectional travel, gate prerequisites, checkpoint compatibility and shared collision parity |
| UR03 | Rootside refuge | small independent community, original art review, local ambient life, transport and services |
| UR04 | Survey trail and encounters | authored landmarks and creatures, optional field notes, existing combat/skill contracts, server validation where shared |
| UR05 | Quest and profession loop | discoverable routes, bounded rewards, save/receipt idempotence, no power inflation |
| UR06 | Dungeon and return | distinct boss mechanics and telegraph accessibility, recovery on disconnect, replay-safe rewards |
| UR07 | Integrated release | full cross-system acceptance, mobile and hosted tests, rollback/backup, explicit production verification |

## Integration rules
LW completion remains a separate evidence ledger. Prioritize real Colossus combat/receipts, actual caravan transit, festival/faction activities, history ledger and escrow recovery before new production feature flags. Keep old saves, stable IDs and solo/shared economy separation. No force pushes; isolate concurrent work, merge reviewed commits. Never call a draft or local test a public release. Wave VIII includes resident cadence and soundtrack R2, and the UR01 briefing slice; other items are not complete merely because named here.

## Audio studio
Local YuE2 repository discovered at D:/ai-studio/YuE; its documented 24 GB BF16 GPU requirement exceeds DEFIANT's 6 GB Quadro P3200. No ready audio checkpoint found in inspected ComfyUI audio/checkpoint folders. Avoid heavy downloads, paid fallback and unknown license samples. Local Ollama audio-design worker suggested organic melodic instrumentation, depth, texture, reverb. Implemented R2 through the existing NumPy/FFmpeg generator: warm detuned keys, gentle bass, brushed rhythm, short stereo reflections, soft saturation; five 48-second original Ogg tracks. Record model-generated material and licenses separately if a suitable local engine becomes available.

## Overnight handoff
Checkpoint base 5f0955a; each run should revalidate Git, use separate worktrees or serialize integration, inspect actual prior logs and choose the next smallest coherent vertical slice. User authorized production for verified compatible changes; the existing physical-device and recovery acceptance gates still apply. Update vault and Discord with factual status, distinguishing development, preview and live.

## Wave VIII verified checkpoint
- Five R2 Ogg files generated successfully, 48 seconds each, 1,241,618 total bytes (ffprobe duration/size confirmed). Godot import completed. Resident cadence/briefing smoke passed; full city and settlement smoke 40/40; regional audio switch test passed with existing exit-time resource warnings. No human listening or physical-device approval claimed.
- Local audio-design review completed; local LW audit worker failed twice with malformed request responses, so direct audit used instead. No delegated code was merged.
- Full native, server and Web release sweep launched in isolated scratch path build/qa/overnight-wave8 (SentinelX job_142a83e8cf08); check actual results before release. Current production branch was b4219e7; previous integration baseline 5f0955a. Production promotion is not yet verified.

## Wave IX — Civic life, festival participation and local collection history (2026-12-11)
Baseline Wave VIII 07d4857 fully verified: native selftest zero failures, server 219/219, content revision 521b2c56e4cbddfb, Web 98,863,234 bytes.
- LE04/LB06: first three enterable capital rooms: Hearthroot Inn (rest and guestbook), Charter Hall (civic records and expedition furniture), Rootsong Reading Hall (disputed ledgers). Appended stable room IDs; actual marked doors in matching building approaches; room streaming retains at most two room scenes, city unloads while inside and rebuilds on return, older saves reload at Chimecross. Existing local rest semantics retained, no new shared service authority. Shared sessions are denied entry; these are not shared instanced interiors. Distinct decorative furnishings, existing sprite residents, regional soundtrack carried into rooms.
- LW12/LE06: four seasonal civic trails, each with three ordered physical stations at Lantern Gardens, Heartroot Plaza, South Commons. Local Monday UTC week matches shared calendar without changing older local commission-week semantics. Optional journal commemoration only: no XP, material, currency, shared contribution or faction reward. Four bounded season records, no repeated step, clock rollback denial, valid known keys, failed-save rollback, prior seasonal commemorations remain after later participation. Shared sessions cannot write local festival state.
- LW14/LB13: checkpoint-backed local equipment album, includes actual known gear in local bag, equipped slots and bank. On successful checkpoint, append recorded designs; disposal does not erase prior records. On failure, no new album records commit. Legacy saves without album accepted; unknown, duplicate or nongear identifiers rejected. Searchable local Journal separates held/recorded designs and current shared-account ownership. Does not reconstruct lost pre-checkpoint history or grant power. Shared lifetime collection remains separate and open.
- Prior to final furniture/station placement refinement: civic smoke 75/75, focused server 12/12, 4 rendered 1280x720 captures. Final focused regression, full suite and Web export must be recorded from actual jobs. Initial test harness format syntax fixed; exit-time Godot resource warnings remain (not a release certification).
- Remaining: shared festivals, player interior instances, Colossus combat/vitals/payout, moving regional transit, shared ownership history/market recovery, full Underroot survey region. No hosted migrations, production changes or paid resources. The user-approved overnight campaign continues from the verified Git checkpoint; check jobs before working on the same branch.

Wave IX verified: full native 539/539 and previous capital smoke 40/40; full server 219/219 and content check passed; final revised civic suite 75/75, final focused server 12/12, four final rendered captures, final Web 98,877,586 bytes (94.30 MiB). Full regression began before the final decorative furniture and station-position refinement; those changes passed final focused tests and export. Godot civic smoke reports 9 ObjectDB instances and 2 resources at exit; cleanup review remains open. Production not promoted.


## Wave X — escrow recovery preflight (2026-12-11, isolated candidate)
- Branch `agent/lw10-recovery-20261211` based on verified Wave IX `856f75c`; integration checkout preserved, generated imports/backups untouched.
- Implemented `multiplayer/server/world_lw_market_recovery_audit.js`: bounded, read-only consistency audit for staged LW09 escrow. Reports duplicate listing IDs, malformed seller/buyer/status, unsupported materials, invalid quantity/price/expiry, overdue open listings, and per-item units still reserved in open/return-pending escrow. No automatic inventory/coin mutation, network endpoint, browser permissions or live migration.
- `test/lw_recovery_audit.test.js` focused suite 3/3 passing. Complete server regression is separately running; don't equate targeted passing with production certification.
- Recovery remains **HOLD** until actual consistent DB snapshot audit, transaction/receipt conservation under concurrent buy/cancel/expiry, encrypted backup/restore, hosted role checks and actual two-client mobile/Web validation. Boss, caravans and shared festivals remain preview-only where specified. Never promote this inspection utility as completed live escrow recovery.

- Full server pass in fresh worktree initially recorded 144/161 passing and 17 failing due to missing local `pg-mem` dev dependency (not an acceptance result); rerun uses pre-existing integration worktree node_modules via `NODE_PATH`, without installs or downloads. Record its exact final outcome before integration.

- Corrected full server run with existing integration `node_modules` via `NODE_PATH`: **222/222 passing**, exit code 0, 109022 ms; isolated worktree did not install any dependency. This is server regression only; no hosted PostgreSQL restoration, native/Web export, physical-device or complete production gate verification.
