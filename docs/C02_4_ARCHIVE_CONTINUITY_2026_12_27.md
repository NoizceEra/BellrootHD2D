# C01.15 / C02.4 — Picture-book and settlement name continuity, Wave 3

The December 16 owner decision names the Oldroot shrine keeper Burdock and the Cloudgrove netmender Tassel; Wren's surveyor partner remains Sedge. The December 20 reunion and December 22 first-person letter decisions remain unchanged. Connective prose remains PROPOSED for owner review.

- Corrected 43 obsolete name mentions across 35 Oldroot-related dialogue lines, plus four mentions across the two existing lore entries. An exact source comparison proves those changes consist only of the name replacements and that all quest IDs, testimony IDs, rewards, targets, and other code are unchanged. No Hermes Willowmere source was edited. The older PR #36 also edits the lore file, but only unrelated Lebellia entries; no same-line overlap. Old stable IDs `sedge` and `hinterland-sedge` remain intact.
- Archive page The Road Home now uses first-person lines from the earned crossing letter, without inventing a three-day duration or asserting that a clue is the reunion.
- The Last Page (For Now) describes a hoped-for beacon until the existing `plains_bridge_held` witness key is present. Both initial reading and reread project from flags without mutating the original page or adding state. All 24 page IDs, six-line structures, unlock/read keys and rewards remain unchanged; legacy letter-only saves can read the same 24-page book without a false bridge claim.

## Exact staged source and integration evidence

Based on #839 `64b27340ec161fd1ba364d5d4df80fe65643185f`, isolated narrative source commit `40e79fd0fef1731d148bf16aa37a5861fceee326` (tree `ac5fa3cfd11f2f87f8769764d07b9e87c8c89535`). Tested against #838 `f384f6511ff08c5d1fbed7cb6f5a440a03d081e0`, exact local combined source `7eab5edbd372e0d7740fccd09caa688a0c706a83`, tree `f7bbf1aae5b51668c86cd9c1e42f444db51337c8` (performance roadmap prose omitted only; runtime/test source included). Godot 4.7.2 verified against repository checksum; fresh import zero script/parse errors; 28 known identical importer metadata changes restored, no art/shader/content changes. No other writer was available in this wake; coordinator performed bounded direct work and tests, not independent subagent review.

| Native check | Passed / failures |
|---|---:|
| Frontier lore depth | 864 / 0 |
| Cloudgrove lore depth | 790 / 0 |
| Frontier testimony wiring | 134 / 0 |
| Hinterland second asks | 372 / 0 |
| Hinterland third asks | 615 / 0 |
| Picture book real scene, HUD, save failure/retry, legacy and bridge witness reread | 481 / 0 |
| Wren letter actual scene | 63 / 0 |
| Full selftest | 737 / 0 |
| Startup budget: 369 resources, 330 scripts, 9,423,542 bytes | 762 / 0 |

All seven focused processes exit zero, 3,319 focused assertions, no script/parse errors. Full selftest log SHA256 892ccb2d48399bbcf9716903ac5c4069cf32b698cb347767247262a5b5486ea2; same 3,360 historical compressed-blit diagnostics remain open. Picture book log SHA256 33bdb081a290d5b2cfcce265973e85ad9b36eef83e7f251abe620872c6ec1ad4. Fixture records exercise actual existing scene interfaces; these are not a full earned saga run.

Exact combined Web export passed real boot-only test and M25 strict 110 MiB decoded gate: 114,671,881 B / 109.36 MiB essential, 215.746 MiB full, 31 pack records, 7,573 split original paths. PCK 74,831,696 B SHA256 143a0f500834985ab895bdf67ae6b883a71cce13dcf1bf6d0e9c42d192524745; WASM 39,514,754 B SHA256 fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0. The later pack retains 39,292,840 B size with a new verified content hash 49d6997d20f8f4219f9ea2a826521ffc582ea7aca3e0d7fc648cc017d4144d27; no claim of exact exported asset-byte identity across fresh imports. Export uses existing isolated soloQA launch contract, not production authentication. No new browser or physical-device acceptance, no current compression/network timing claim, and no promotion. All C01–C06 gates remain partial/open. Performance reduction and all-five Water Routes are next.
