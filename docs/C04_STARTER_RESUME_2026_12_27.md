# C04.3 — Offline starter resume fence (release candidate lane)

Base: draft PR #838, f384f6511ff08c5d1fbed7cb6f5a440a03d081e0. No production change.

The previous title disabled all Continue actions until a verified far-lands pack
mounted. This includes the early local hero whose location, equipment and story
state use only the boot world. Continue may now proceed before the pack arrives
only when the exact SaveStore-validated snapshot is an explicitly recognized
early, offline starter save. Unknown fields, non-starter zones, advanced gear,
late progression, custom wardrobe and online sessions retain the previous
pack fence and retry. The title is a hint, not authority: game.load_game()
reclassifies the actual snapshot before any gameplay state mutation.

Authenticated sessions deliberately remain fenced. The existing cloud-receive
flow can write a differing server checkpoint before trying to load it. Relaxing
that path without redesigning the cloud transaction could leave a late server
checkpoint on disk while the active starter continues. This patch does not
change the remote sync contract or promise faster authenticated Continue.

The pack remains verified and background-prefetched exactly as before. Early
offline Continue neither demands nor waits for the ~39 MB *decoded* deferred
pack. No art, collision, geometry, progression, cloud code or package budget
was changed. This is a return-to-game latency improvement, not proof of the
35 MB compressed startup target or real hardware FPS.

Regression fixture: tools/starter_resume_pack_smoke.gd. Fresh isolated save
root, explicit offline flags, real title button and SaveStore writes/reads,
all five starting callings; late/invalid/online negatives and backup recovery.
This fixture is not a full earned campaign certification.

## Exact local evidence (Godot 4.7.2 stable official ed1daf0bf)

- Native source import succeeded. Generated importer-only sidecars remain uncommitted.
- `tools/starter_resume_pack_smoke.gd`: **67/67, zero failures**, exit 0.
  Actual five-callings new-game saves, actual Continue signal and positions,
  companion retained, no far-pack request and unchanged checkpoint bytes.
  The first Wren dialogue callback durably writes its early receipt, remains
  eligible even when a failed far-pack transfer is simulated, and restores.
  The valid starter backup recovers from a truncated primary without touching
  either file. Valid later save waits at the title and direct load, preserving
  both the active hero and on-disk bytes. Unknown/online/custom/late cases
  rejected. Native test pack failure warning deliberate; no script errors.
- Existing `tools/later_pack_recovery_smoke.gd`: **29/29, zero failures**,
  exit 0. Bad-copy retries, correct mount, late Continue and blocked travel
  preserved. Existing known teardown debt (51 ObjectDB instances, four
  resources and dummy RIDs) reproduced; not a clean shutdown certification.
- `tools/main_startup_load_smoke.gd`: **762/762, zero failures**, exit 0.
  Closure stays at 369 resources / 330 GD scripts. No new eager dependencies.
- `node tools/test_later_pack_policy.js`: **PASS** (15 deterministic scheduler
  scenarios); unchanged launcher byte logic, updated static title/direct-load
  contracts, CRLF normalization for Windows checkout. Original test initially
  failed to extract CRLF launcher text; corrected portable fixture extraction.
- Actual exported boot-only smoke and M25 package checks are still separate
  gates; native full-source passing is not evidence of an exported browser
  release or physical-device FPS.

## Exported artifact receipt (same runtime, local commit 4f650641)

Official preinstalled Godot 4.7.2 Web template debug and release archives
matched pinned SHA256 08962aefef811b603541d7951ac67ef00413aad2d978855183c28adee98f626a
and d3ee2f08cef0cf3cf6678a6355a92a8db48ccdd35cbd2e8bfd5f0e8a0b4032a0 respectively.
The unmodified build_web.py flow succeeded, with its own boot-pack title
check clean. Asset import-generated metadata drift remains uncommitted; this
is not a byte-parity claim against an earlier package from a different import.

- Strict M25 **PASS**, 114,722,383 B (109.408 MiB) essential, 110 MiB ceiling,
  headroom 620,977 B; full 215.795 MiB / 68 files, 31 verified pack records.
- Boot PCK 74,881,552 B SHA256
  cde9cfed42dd7d45344a574a3252c46097a882b4906643289f182453ba16e38e.
  WASM 39,514,754 B SHA256
  fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0.
  Later-region pack 39,293,000 B SHA256
  2e7c8bc84a5ebd87e47e2fb8464f22443271141d4b04db2b71b6a497497fd0cf.
  Split source 7,573 entries; 2,137 in far pack, 36 prologue entries, 38
  Chapter I media entries. No artwork or collision/placement source files changed.
- **Actual exported boot-only native engine smoke: 70/70 checks, zero
  failures, exit 0**, in a fresh empty working directory, using only the
  exported boot PCK and external QA script. Three genuine far-region assets
  confirmed absent before startup; all five real new-game saves resumed
  before pack mount, Wren progress and valid backup loaded, exact save bytes
  preserved and later resume remains fenced. No script/parse errors; one
  deliberate failed-mount warning. Log SHA256
  2dbacb3cf27e60e59d16e25604fb7a4ef4b760f20f65ebbbe5cae147955c4d6e.
- Local Brotli quality-5 diagnostic for the four essential files totals
  79,177,376 B (HTML 13,485; JS 65,970; WASM 8,300,310; PCK 70,797,611).
  **Not a measured network transfer**, remains above ~35 MB target. The
  new early offline Continue avoids waiting for the far pack but does not
  remove this initial downloaded payload or promise physical-device FPS.
- Exact browser/hosted auth and supported-device frame pacing remain separate
  gates. No production, public endpoint, or owner save was changed. Current
  Web launcher is the existing isolated soloQA profile, not a publishable
  hosted co-op release.
