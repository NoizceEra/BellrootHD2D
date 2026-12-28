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
