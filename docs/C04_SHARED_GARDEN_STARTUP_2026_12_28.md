# C04.4 Shared garden startup resource lifetime (Wave 12)

Scope: exact combined draft #840 `671256e6919be2c907612a78f5b1294ce76e7a2c` (runtime `5d723b4cc51870914cef13d32a2e4a2d77e24053`; difference is the prior QA receipt only). The earlier scenery colour and road math optimizations are present and untouched. No Web transfer claim, new online feature, authored visual, geometry, collision, RNG or story changes.

The optional Shared Resting Garden view loads all three restoration-stage PackedScenes at parse time because of preload(), even when no shared session exists. They stay BOOT-resident (all existing original payloads), but now load only after an accepted snapshot actually requires its exact stage. The title and an unopened/empty view do not decode them. Stage 0 still has no model, valid stage transitions replace the previous model exactly at its original anchor; invalid/stale snapshots still return before updating anything. If the exact scene is unexpectedly unavailable, authoritative snapshot/UI state remains and a repeated valid same-stage snapshot can retry instead of losing the view.

## Actual exported boot pack diagnostics

Godot 4.7.2 baseline Web boot PCK SHA256 `b5a02ca4834ef223870ed40ce7f480acb48b4cc5d004260cd2727e75118b0a62` from independently verified combined export; fresh export of this isolated branch would trigger all importer metadata rescans after branch switch, so one private export/compile of the exact changed GDScript in a minimal project replaced only its compiled script payload in a diagnostic copy. No original baseline or production artifact changed. All archive membership and other payload bytes exact; diagnostic PCK SHA256 `4441dffae8a9cae1c2967614e82312eb494340c823fc78334329847a9f62fe17`, 69,412,796 bytes vs 69,412,540. Source import metadata/catalog not shipped. A **fresh full combined Web export is still required** before staging/promoting a release. Strict projected essential decoded weight 109,253,627 bytes / 104.192378 MiB (110 MiB limit); not a measured new full export. Original far pack unchanged SHA256 `eca801392d7d8b2378897a3ef6996bc47daaf1f935b5e72515f6ab49acb8bbd9`, 44,939,788 bytes. Compressed 35 MB goal remains open.

Matched interleaved isolated view load, native headless engine reading exact Web PCK bytes, separate cold processes, concurrent other development work:
| Measure | Baseline | Candidate |
|---|---|---|
| View script/resource decode, ms | 30.978 / 33.168 / 30.488 | 12.790 / 12.678 / 12.261 |
| Median localized decode, ms | 30.978 | 12.678 |
| All three model paths cache-resident during Standard/Lite actual title | yes | no |
| Same stage scene/model mesh counts | 0 / 34 / 54 / 75 | 0 / 34 / 54 / 75 |

Localized isolated decode reduced 18.300 ms (59.1%). Loading an actual newly requested stage takes ~4–7 ms in these diagnostic runs instead of ~0.5–1.2 ms with all assets eagerly decoded. That cost moves to the optional accepted online snapshot; it is not eliminated. Actual full title scene parse times are noisy (6.033→7.207s Standard, 5.480→5.436s Lite); no overall startup/performance/FPS claim. Headless native, no real browser, device, live network session or player save. Original source LW01 view smoke passed: retry UUID, guest read-only, stale state, all stages, kitchen/season/factions and viewport bounds.

Five paired actual archived probe logs (three isolated, one full Standard, one full Lite) match exact original scene paths/anchor, all mesh counts/local transforms/AABBs/surface counts/material resource paths/type, accepted points, and zero collisions. All original mesh and other payload bytes remain identical, not approximated.

## Final regression results

Hardened probe baseline 16/16, candidate 16/16, actual Standard and Lite full titles each 16/16. Deliberately remove the exact two imported stage-two entries in a private fault-only PCK: 19/19, one expected warning; accepted points/marker remained valid, mount the exact original two-entry recovery PCK and replay the same accepted snapshot, original stage geometry recovered. Invalid projects/stages, stale revisions, same-stage idempotence and stage-zero semantics explicitly checked. Final real detached travel protection and original amenity geometry smoke 163/163 both Standard and Lite (326 total), including refusal before real far pack mount, fees/checkpoint integrity and actual Willowmere, Fen, Sky Ferry and Wayfarer Gate. Source export-filter audit passed, all 54 filter unit tests passed. No actual player session/network/account or production deployment. Diagnostic patch stays private for coordinator's fresh exact merged package.
