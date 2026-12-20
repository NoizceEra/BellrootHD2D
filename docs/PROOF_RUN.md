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

The epilogue smoke seeds five pieces of state the earned chain should
produce on its own. The proof run is done when none of these are injected:

- `flags.quests["m24_lantern"] = {"n":1,"done":true}`
- `flags.testimonies = ["lebellia_charter","lebellia_council","lebellia_records"]`
- `flags.underroot_charter = {"schema":"underroot-charter-v1","accepted":true}`
- `flags.underroot_unaa` records (`boot`, `accord_ledger`,
  `memorial_register`, `annex_index`)
- `flags.underroot_act = {"schema":1,"stage":4,"choice":<preserve|share>}`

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

Both smokes require a disposable save root and exit 2 without one:

```sh
export BELLROOT_QA_SAVE_ROOT="$(mktemp -d)"
godot --headless --script tools/earned_chapter_chain_smoke.gd
godot --headless --script tools/campaign_epilogue_smoke.gd
godot --headless --script tools/campaign_epilogue_smoke.gd -- --share
godot --headless --script tools/campaign_epilogue_smoke.gd -- --mobile
godot --headless --script tools/campaign_epilogue_smoke.gd -- --share --mobile
```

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

## Known stale neighbour (not touched here)

`docs/NARRATIVE_GDD.md` still frames the four ages and Great Tree name as
provisional and lists answered questions as open (owner answers recorded
in `docs/DECISIONS.md`, 2026-12-20). It is claimed by open draft PRs
#15–#18 and #36, so this wave does not edit it; whoever lands one of
those should truth it up against DECISIONS.md.
