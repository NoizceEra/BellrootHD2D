# Proof run — fresh character, start to credits

Plain words: the story is written and each half is smoke-tested, but no
single run has ever played a fresh character from arrival to credits
without seeded flags. This doc is the checklist for that run — the story
lane's acceptance test. It records what exists today, the exact seam to
close, and what "passed" means. Nothing here is new canon.

## What exists today (verified on main, 2026-12-20)

Two segments, with a seeded seam between them:

1. `tools/earned_chapter_chain_smoke.gd` — fresh level-1 `new_game("bow")`,
   no seeded quest/level flags. Real interactions through Wren, gathering
   and crafting the Rain Bell, the Warden, three guardians, the Chorus,
   the lantern-keeper crossing, Lebellia testimonies, and accepting the
   survey charter, ending at `underroot_route_allowed()` with a save/load
   reload check. Save-fault rollback is checked at each step.
2. `tools/campaign_epilogue_smoke.gd` — Great Plains sites, Windgrass
   gate, final completion, epilogue pages I–V, credits text, ending
   replay, forged-save rejection. Its own comment says the fixture "is
   the prior completed Vault story, not an end-to-end journey."

`tools/campaign_guidance_smoke.gd` is a seeded guidance fixture and says
it is "not a playthrough"; it does not count toward the proof run.

## The seam to close

The epilogue smoke seeds five pieces of state. Checked against the code
on main (2026-12-20), the earned chain already produces three of them
for real; the other two hide the actual remaining work:

- ✅ `flags.quests["m24_lantern"]` — earned via real buttons; assert the
  exact `{"n":1,"done":true}` shape, not just completion.
- ✅ `flags.testimonies` — the three Lebellia voices are visited in
  charter/council/records order; assert the exact array, not just count.
- ✅ `flags.underroot_charter` — earned by accepting the survey charter.
- ❌ `flags.underroot_unaa` records (`boot`, `accord_ledger`,
  `memorial_register`, `annex_index`) — booting UNAA first needs the
  `deep_progress` expedition chain (accord witness/testimony, lumenwater
  sample, lantern craft, archive machine record, report, repair key),
  then `unaa_interact_machine()` and one `unaa_record(id)` per record.
- ❌ `flags.underroot_act = {"schema":1,"stage":4,"choice":<preserve|share>}`
  — earned in the vault: listen/relay/custodian sites advance stages
  1→3, then the custodian window's "Preserve with UNAA-XII" / "Share a
  second copy" button writes stage 4 with the choice.

So the seam is not "seeded flags vs none" in the abstract: it is a
six-quest Underroot expedition plus three vault chambers, then the
Great Plains / Windgrass / epilogue tail the epilogue smoke already
walks (minus its seeds). Every writer on that path already exists and
is transactional with save-fault rollback; no game-code change is
expected, only smoke extension (~120–180 lines, one file). Runtime
risks to watch: depth residents near a target site can eat an
interact, region streaming after teleports, and save/load erasing
`underroot_unaa`/`underroot_act` when the QA route args below are
missing — wrong args strip progress silently at the reload check.

Preferred route: extend `tools/earned_chapter_chain_smoke.gd` past the
charter (Underroot act, Preserve/Share choice, Great Plains, Windgrass,
epilogue, credits) instead of adding a third smoke — fewer files, same
coverage. The epilogue smoke stays as the fast tail check.

## Assists the current segments still use

A proof run may keep test-only assists, but they must be listed, not
hidden. Today: teleporting via `dungeon._move`, lethal
`take_damage(99999,"none")` kills, and arrival skipped
(`arrival.finish()`, `arrival.story_available=false`). Walking
navigation, real combat pacing, and economy pacing are therefore **not**
proven by the smokes; they need one human (or human-like) playthrough.

## Run matrix and commands

Both smokes require a disposable save root and exit 2 without one.
Native runs also need the QA route args, or the Underroot/Great Plains
gates stay shut and the run cannot pass: `--qa-underroot-charter`,
`--qa-underroot-routes`, and `--qa-great-plains`. Do not pass
`--qa-underroot-deep-combat` — it makes the vault require combat
defeats the proof run does not earn.

```sh
export BELLROOT_QA_SAVE_ROOT="$(mktemp -d)"
QA="--qa-underroot-charter --qa-underroot-routes --qa-great-plains"
godot --headless --script tools/earned_chapter_chain_smoke.gd -- $QA
godot --headless --script tools/earned_chapter_chain_smoke.gd -- $QA --share
godot --headless --script tools/campaign_epilogue_smoke.gd -- $QA
godot --headless --script tools/campaign_epilogue_smoke.gd -- $QA --share
godot --headless --script tools/campaign_epilogue_smoke.gd -- $QA --mobile
godot --headless --script tools/campaign_epilogue_smoke.gd -- $QA --share --mobile
```

The extended earned chain must be run for real (Preserve and `--share`)
before anyone claims the proof run passed; a parse check proves syntax
only, since every gate, flag, and button on the path is dynamic.

Preserve and Share must both pass with equal rewards; mobile runs at
390x720 with touch and reduced motion on. Optional content never gates
credits in any variant.

## Pass criteria

- One fresh character reaches credits with zero seeded story flags.
- Both Preserve and Share branches pass; neither is rewarded over the
  other.
- Save/load at the charter seam and before the epilogue preserves state;
  save-fault rollback checks stay green.
- Epilogue pages I–V and credits render; ending replay works; a forged
  save missing `underroot_act` is rejected.
- Any failure becomes a smoke check before the run is retried.

## Execution record — 2026-12-21 (Wave 49)

First real execution of the matrix above, via the manual-only
`.github/workflows/proof-run.yml` on a clean runner (pinned Godot
4.7.2, headless import, disposable save root per case). Run
50933414761 on main `a086e997`; logs in the run's
`bellroot-proof-run-*` artifact (21-day retention).

| case | result |
|---|---|
| earned chain, Preserve | 100 checks, **1 failure** |
| earned chain, Share | 100 checks, **1 failure** |
| epilogue, Preserve / Share | 59 checks, 0 failures each |
| epilogue, Preserve / Share, mobile | 59 checks, 0 failures each |
| journal waymarks | 15,055 checks, 0 failures |
| ch345 chain integrity | 61,819 checks, 0 failures (1,363 errands, 97 residents) |

The one earned-chain failure is the same in both branches:
`capital handoff` (`earned_chapter_chain_smoke.gd:145`) —
`quest_info()[2]` is not the capital gate `L.GATE` right after the
lantern-keeper crossing completes. Every later check still passes
(capital entered, three testimonies, charter accepted, save/load
reload), so the campaign path works; the guidance target handed to
the player at that moment is wrong or stale. This is a known-red on
main until fixed — do not delete the check to make it pass.

Plain reading: the epilogue tail is proven in all four variants and
the journal/coin ceilings execute green, but the proof run has
**not** passed — the seam above is still open and the earned chain
carries this one failure. Next slices, in order: fix the capital
handoff guidance target, then extend the earned chain past the
charter to close the seam.

## Execution record — 2026-12-21 (Wave 50)

Capital handoff fixed: in `quest_info()`'s complete stage the Pebble
side-bridge objective outranked campaign guidance, so after the
crossing the tracker pointed at the mill pond instead of the capital
gate. Order is now local region objectives, then campaign guidance
(capital gate / testimonies / charter), then Pebble (still surfaces
when charter preview is off; pond/gate prompts unchanged). Proof-run
50939393750 all green: earned chain Preserve + Share 100 checks,
0 failures each; epilogue 59/0 x4; journal 15,253/0; pebble-return
32/0 (new matrix case); ch345 62,622/0 (1,381 errands). The seeded
`campaign_guidance_smoke` fixture fails 15/23 pre-existing and is not
in the matrix; fixing it is a separate slice. Next: extend the earned
chain past the charter to close the seam.

## Known stale neighbour (not touched here)

`docs/NARRATIVE_GDD.md` still frames the four ages and Great Tree name as
provisional and lists answered questions as open (owner answers recorded
in `docs/DECISIONS.md`, 2026-12-20). It is claimed by open draft PRs
#15–#18 and #36, so this wave does not edit it; whoever lands one of
those should truth it up against DECISIONS.md.

## Execution record — 2026-12-21 (Wave 53): seam closed

The earned chain now runs past the charter in the same fresh-character
session: Underroot expedition (six beats), repair key, UNAA-XII boot and
four records, vault listen/relay/custodian, the Preserve/Share choice
button, real Great Plains and Windgrass gates, epilogue pages I-V and
credits, forged-save rejection and completed-state reload. No seeded
story flags; save-fault rollback is checked at boot, choice and finale;
bag/Chimes/XP are asserted unchanged across the seam. Runs 50956284923,
50957740309, 50959161324 and 50960531052: earned Preserve and Share
**231 checks, 0 failures each**; epilogue 59/0 x4; journal, pebble and
ch345 green. Plain reading: one fresh character reaches credits in both
branches — the proof run has passed, with the listed assists (teleports,
lethal-damage kills, arrival skipped) still not proving walking
navigation, combat pacing or economy pacing.

`campaign_guidance_smoke` remains a known-red outside the matrix
(23 checks, 15 failures): guidance `goal()` itself is correct (verified
by debug print, run 50959161324), but `interact()` at the guide steward
is preempted before the Lebellia testimony records, cascading the rest.
Wave 53 added its QA-args fail-fast guard, `started=true`, the earned
visit pattern and fuller prior-campaign seeding; identifying the exact
preemptor in `game.interact()`'s chain is the next guidance slice. Do
not delete its checks to make it pass.

## Execution record — 2026-12-21 (Wave 54): guidance known-red cleared

`campaign_guidance_smoke`'s 15/23 was not a guidance bug: the seeded
fixture left `lebellia_intro_seen` unset, so the capital arrival film
opened on the gate frame and input-locked every testimony interact
(the film holding interaction is intended, covered by
`capital_civic_smoke`). The fixture now seeds the flag — one line, no
assertion weakened. The smoke joins the proof matrix, along with four
player-facing smokes that previously ran nowhere in CI (party roster,
chat dock, inventory nav, death plaque). Run 50962807392: guidance
23/0, party roster 16/0, chat dock 39/0, inventory nav 48/0, death
plaque 15/0, earned 231/0 both branches, journal 15649/0 — full
14-case matrix green. No game-code change.

## Execution record — 2026-12-21 (Wave 57): CPU frame-cost calibration

No probe gated frame time before this wave: `start_perf` and
`cloudgrove_perf_stats` print draw counts, run nowhere in CI, and never
measure frame time. `tools/frame_cost_smoke.gd` now boots the real main
scene headless at the starting village, warms up 30 frames, and samples
wall time per process frame over 120 frames. Headless rendering is a
dummy driver (draw_calls=0), so this measures script/scene CPU cost,
not GPU or device frame time. Asserts are sanity-only (frames advance,
average under a generous 250 ms ceiling) so CI noise cannot flake it;
the printed line is the calibration baseline future ratchets tighten.
The existing `campaign_stream_hotpath_smoke` also joins the matrix.

Run 50972260523 (17 cases, all green): FRAME_COST avg_ms=7.44
p95_ms=20.69 max_ms=21.90, nodes=5464; HOTPATH new_median_usec=14973
vs old 53072 per 12,340 queries; earned 231/0 both branches, journal
15847/0. Plain reading: starting-village CPU frame cost is now measured
in CI; device/GPU frame time remains unproven.

Wave 59 ratchet: ceilings tightened to avg < 50 ms and p95 < 100 ms
(6.7x/4.8x the Wave 57 sample; proof-run is manual-only, so a trip
costs a re-dispatch and is itself the regression signal).
