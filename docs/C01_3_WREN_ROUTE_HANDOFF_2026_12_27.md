# C01.3 — Wren’s drawer handoff continuity (27 December 2026)

## Scope and evidence

This is a narrow repair to the already-built, optional Chapter I scene I-10. It does **not** certify the whole C01.3 milestone or advance the master checklist. The present game’s drawer callback always uses the earlier script’s line, “Go and see Lebellia first”, although the owner’s 22 December ordered story decision explicitly requires Chimecross → Willowmere → Cloudgrove → Lebellia. After the four-bell Chorus, a player can hear the drawer while Mina’s lantern crossing and the turtle handoff are still incomplete; the city portal legitimately refuses that player.

The closing page and its callback are kept intact. The reply now reads the existing authoritative `StoryChain` route without changing it:

- Before the crossing is complete, Wren sends the player to Mina; after it, the next earned objective in Willowmere or Cloudgrove is given verbatim from the existing quest-direction table.
- Once Lebellia is genuinely open, the original charter-and-chart line is kept, for either Cloudgrove choice.
- An older save in or beyond Lebellia hears a non-regressive archival reminder instead of being told to start there anew. This uses the existing `past_lebellia` predicate rather than inventing a migration or altering a gate.

Wren’s road-home promise comes from the established line in the story bible. The minimal connective wording is **PROPOSED** for normal owner review; it adds no new lore, canonical claims, resolved mysteries, location or reward. The Sedge map, all art, narrated pages, choices, scene skip and remembered drawer echoes are unchanged. No new save key, reward, condition or asset is introduced; no Willowmere/Hermes source, startup path or shared system is changed.

The existing `tools/chapter_one_flow_smoke.gd` now checks the route projections, including old-save shapes and both Cloudgrove outcomes, and exercises the normal Wren interaction prompt, scene callback in the actual HUD, saved choice, replay avoidance and remembered response. Fixtures deliberately isolate the route states and do not prove an unassisted full campaign or physical mobile acceptance.

## Verification (pinned Godot 4.7.2, isolated native headless profile)

- Asset import exited 0. Existing generated metadata (the engine removes an unused default GLB-import setting) and untracked import UIDs are not committed.
- Chapter I flow smoke exited 0: **64 checks, 0 failures**. The actual player prompt and interact-to-HUD path show accurate guidance for a fresh character still owing Mina's crossing and for a loaded older city-shaped save with no drawer record. The saved quiet answer remains one key, reloads and is acknowledged by Wren. Pure route checks cover the intervening Willowmere and Cloudgrove steps and earned city access for both tie/free.
- Native selftest exited 0: **733 PASS, selftest failures: 0**; the historical 3,360 compressed-image blit messages still occurred. No new script errors. This is not a physical-device or FPS measurement.
- Static preload closure using the existing startup budget's traversal rules: exact same resource set before and after (372 resources, 333 scripts on current main, zero added or removed), +856 source bytes only. The base counts already exceed the startup ceilings; this repair does not claim to resolve that independent performance gate. The separate C04 work must pass its own gates.

Run with the pinned Godot 4.7.2 binary following normal project asset import:

```sh
BELLROOT_QA_SAVE_ROOT=<isolated-existing-folder> godot --headless --path . --script res://tools/chapter_one_flow_smoke.gd
BELLROOT_QA_SAVE_ROOT=<separate-isolated-existing-folder> godot --headless --path . -- --selftest
```

The base is exact remote main `42e2545fa655ba41065a95523fbed81c0576bbf3`. The coordinator owns the master milestone ledger and staged integration. Public release, full narrative acceptance and actual physical-device QA stay open pending the agreed gates and owner promotion approval.
