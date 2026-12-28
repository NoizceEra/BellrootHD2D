# C04.3 Cloudgrove room prop-kit split (Wave 7, Dec 28)

Scope: a dependency-safe Web transfer reduction, exact parent draft #838 15bca0e2303d400961479c3f70af5ee9ca9cfbd8. No game/runtime or native configuration changes, visual alterations, collider, placement, route, RNG, save or quest changes.

## Audit and structural change

The boot export still contained nine fully Cloudgrove-only PROP kits even though the region is behind the existing far-pack travel fence. Their sole script consumers build room plan rows from `Interiors._room` on demand through `RoomStream.ensure`. Sky Ferry calls the later-pack gate before charging or entering, real late saved heroes remain fenced; the Cloudgrove rootway links only its own region. Unlike these kits, mixed/region-reused folders cannot safely move wholesale: e.g. `hinterland_interiors_b2` is also used by mainland lodge_amber and lodge_star, both retained.

The audited two-room pairs: driftglass/moonweave, silverwind/kitefen, perch/zephyr, lapis/sage, aerie/windwright, celestial/gardens, convocation/proving, library/palace, grandmaster/aerie. The splitter validates the pinned PLAN room IDs, 12 exact GLB names per kit, all source files present, one builder consumer per kit, unchanged real Interiors hook and no hard preload. It moves only the 108 resulting GLB scene/remap sources, not manifests, scripts, mixed kit families or unrelated art. No indiscriminate glob. Re-evaluate if a kit gains a new consumer or room.

## Fresh exact actual export and bytes

Official Godot 4.7.2 ed1daf0bf, exact runtime/source commit 6ed3e5b1f8382187d19811e3fde99276c7915474 with prior fresh output preserved outside the checkout. Reused the isolated importer cache; generated metadata excluded from commits. Strict M25 passes with fresh 68-file output.

| Metric | Prior draft | This wave |
|---|---:|---:|
| Bootstrap PCK bytes | 73,503,436 | 72,281,620 |
| Later PCK bytes | 40,671,532 | 41,893,348 |
| Essential decoded MiB | 108.094 | 106.928 |
| Local Brotli q5 essential bytes | 77,778,675 | 76,675,138 |

Exactly 216 entries (108 original scenes/remaps), 1,192,019 payload bytes moved byte-for-byte. Every existing far entry identical; every other boot entry identical except the external test harness UID cache. WASM SHA unchanged fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0. New boot SHA 6b7b49d7b00d969e37d65d37f68595bc7fc7f29d20282ca7457d6f56d493f85d; later SHA fad30b8c8c259017c20108584302b947011dd0ac3a5d901e7b7ef8c469670bd4; prologue and chapter 1 packs unchanged. Full payload 215.795 MiB. Q5 compression diagnostics approximate local transfer only, not actual hosted wire; initial ~35 MB target remains open and no physical-device FPS certified. Deferred pack grows by precisely the decoded boot saving.

## Actual boot + exact deferred route / collider verification

`cloud_room_kit_pack_smoke.gd` executed as external script from empty workdir using the exact exported boot PCK, isolated offline synthetic character, and actual far PCK. **550/550 checks, exit 0**: all 108 GLBs genuinely absent before mount; actual starter inn door/interior works; actual sky ferry rejects unmounted destination without movement, fee or checkpoint change; all 18 rooms unbuilt early; exact far pack copy/hash and mount; actual sky ferry reaches landing; actual Perch Inn door/interior works; live room stream constructs every one of 18 rooms, checks original prop rendering exactly once (including joined real meshes) and every authored nonzero box collider shape and world position. Direct stream construction for restricted rooms only inspects scenery; no claim of earned progression. Synthetic travel gate fixture, no account or real hero. Diagnostic headless boot 7777 ms, mount 13 ms; not a browser or comparable physical-device metric.

Reproducible read-only actual archive parity: `python tools/test_cloud_room_kit_pack_export.py <prior export> <new export>` -> 216 entries exact, 1,192,019 bytes. Strict M25 output passed. Local receipts SHA-256: actual smoke EA0BB45436D473219E2DDDFBFC26D7740318F597573042D2DDD57DED4A61291E; exact export parity 9D6AAB8539C13591AA875D17B8F47B967A0C918578C2068B3772B358538B3D8E; local Brotli 551CA7C9B08FDF44798D7338190B678AEADB2ECCC754754633D7E9818794771E; M25 5F95FDE33A172DE2477640445E65E2AFC52354F0E8AFF36A9D88D40F85CCF054; fresh export C4EEDDB2CD429634B7C43A369586DB720D17333A505B8E5E052140F9500ACADA.

Candidate-only; no main, owner checkout, live deployment or production promotion.
