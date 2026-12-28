# C02.4 / C02.3 — Chapter V letter and reunion continuity (27 December 2026)

## What changed and why

The owner explicitly settled Sedge's ending on 20 December: the lantern at the eastern waystation remains the first clue, Wren and Sedge reunite in the finale, and the second lantern can stay. On 22 December the owner specified short first-person letter lines based on what the player did and whom they helped. See the dated entries in [DECISIONS](DECISIONS.md). The Story Bible's older “gone further east, no meeting” proposal is superseded, not a second valid ending. Its Chapter V and epilogue paragraphs now identify the settled decisions and distinguish the **PROPOSED** presentation from canon.

Three existing runtime scripts changed, with no alterations to scene locations, regions, character art, dialogue gating, save schema, core progression or rewards:

- The optional Wren crossing scene reads a short first-person letter, using existing Rowan/lantern keys (including their legacy prerequisite relationship) and validated route records. A player before the final report cannot claim to have joined the complete western and eastern routes; a save that omitted the optional lantern visit does not claim it. The two-lantern callback remains optional, transactional and idempotent.
- Rowan's references to Sedge now agree with the established he/him wording in Wren's drawer, the survey and the waystation note. An optional companion scene first read or revisited after a validated finale no longer speaks as if their mentor remains missing; the existing companion recruitment behavior is untouched.
- The original reunion paragraph in the epilogue was accidentally conditional on the optional Wren-letter flag. It now appears for **every** validated complete campaign, as the owner decided; the two-lantern scene echo still depends on its original flag. The read-only earned first-person letter appears with the reunion. Preserve/Share and prior legwork/companion reflections, credits, final glimpse and final-route validation still use their original contracts. A partial or orphaned final record never displays the ending.

This is a continuity implementation slice, not completion of C02.4, C02.3 or the whole saga. The new connective wording is **PROPOSED** for owner review. Existing visual storybook pages remain intact; check their independent optional archive text for continuity in a later scoped review. This patch neither creates a new cinematics package nor establishes new lore.

## Verification (exact local runtime commit `a0e7aca1e0ce1a0c4dc04634a44d08ad8ead54cd`)

Base: staged draft #839 at `f3be94d034bbc63ad89ab41e678065b9a452e3da`, main unchanged. Original tracked art/data/shader trees match the pinned performance lane. A private copy of the completed verified Godot 4.7.2 import cache and generated metadata was used; independent import exited zero, with no script/parse errors. Generated import metadata is excluded from this patch.

| Test | Result |
|---|---:|
| Chapter V Wren letter, ACTUAL prompt/interact/HUD, save failure + retry, earned text, single key + reload, no coin/bag/XP reward | 63 / 0 |
| Chapter V Rowan companion, ACTUAL prompt/interact/HUD, rollback + legacy load, established pronouns | 60 / 0 |
| Epilogue lanterns: absent/legacy optional keys, both choices, partial/malformed records, exact read-only projection, late Rowan | 36 / 0 |
| Cross-chapter gate and one-time key audit | 229 / 0 |
| Actual native final-route interaction, ending HUD, save fault and retry, backup recovery, journal replay: Preserve and Share, standard and emulated 390px narrow UI | 4 × 67 / 0 |

**656 focused assertions** passed, all eight processes exit 0, zero script/parse errors. These are controlled isolated fixture runs, including prerequisite records intentionally supplied to exercise late scenes. They are not earned whole-saga playthroughs or physical device/browser measurements. The injected failed-save cases report expected retained-checkpoint warnings. No production endpoint or account is used. The independent full native selftest additionally passed **733 / 0**, exit 0; the same historical 3,360 compressed-image blit diagnostics remain, with zero script/parse errors and no new runtime errors.

Static startup preload closure, applying the existing budget's BFS regex to exact Git objects: baseline and candidate 372 resources / 333 scripts, no resource path added or removed, source bytes 9,424,803 → 9,426,152 (+1,349). This separate draft already exceeds the strict 370/331 count ceiling; the separate performance draft must independently certify combined export. Nothing about this narrative slice lowers the budget.

Reproducible headless commands after pinned 4.7.2 asset import (use a separate existing scratch save folder and isolated XDG/HOME per run):

```sh
godot --headless --path . --script res://tools/ch5_wren_letter_smoke.gd
godot --headless --path . --script res://tools/ch5_rowan_companion_smoke.gd
godot --headless --path . --script res://tools/ch5_epilogue_lanterns_smoke.gd
godot --headless --path . --script res://tools/story_chapter_gates_smoke.gd
godot --headless --path . --script res://tools/campaign_epilogue_smoke.gd -- --qa-underroot-charter --qa-underroot-routes --qa-great-plains
# repeat with --share; --mobile; --share --mobile
godot --headless --path . -- --selftest
```

For these smokes set `BELLROOT_QA_SAVE_ROOT` to an empty disposable directory, and leave `BELLROOT_WORLD_URL` unset. The coordinator owns the master C01–C06 checklist and independent export tests. No production promotion is authorized by this receipt.
