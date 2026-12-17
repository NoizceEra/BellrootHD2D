# Bellroot milestone checklist

**16 December 2026.** The single ordered to-do list for every agent. Items sit under the six closure IDs in the [master roadmap](BELLROOT_MASTER_GDD_ROADMAP.md) (C01–C06); this file does not add a second milestone system.

## How an agent uses this
1. Take the **first unchecked item whose "needs" are all checked** and that no open pull request already claims.
2. Claim it by putting its ID in the pull request title, for example `[C04.2] Faster village frame`.
3. Meet the "done when" line, with evidence in the pull request. A passing test with seeded flags is not proof that a player can do it.
4. Tick the box in the same pull request. Nothing merges or deploys without the owner.
5. 🧑 means the owner has to decide or approve. Skip to the next item while waiting.

## Where the game stands (16 December 2026)
- bellroot.fun plays **Chapters I–III** and ends at Lebellia.
- **Chapters IV–V are not in the web version.** `scripts/underroot/routes.gd` and `great_plains_story.gd` return false on web and require developer test flags.
- Stability baseline: all 282 smoke tests were run. No player-facing script bug was found by them; several tests are out of date (C04.6).

---

## Milestone 1 · Everyone on one page
- [ ] **C01.1** 🧑 Answer the rest of story bible section 11, keep or replace Talla as the Unison's voice, and pick the villains in section 5b. *(Answered 16 December: Sedge stays; several forces with factions and villains; Underroot and Plains open to web.)* *Done when:* answers are dated in `docs/DECISIONS.md`.
- [ ] **C01.2** 🧑 Approve and merge the story bible pull request. Needs C01.1.
- [ ] **C04.1** 🧑 Decide what happens to the unmerged branches and unpushed studio-PC work (Wave XV Lebellia lore, the arrival-film fix, the CI fix). *Done when:* each is merged, pushed or marked archived.

## Milestone 2 · It runs smoothly
- [ ] **C04.2** Village frame cost: stop lamp shadows and use one sun shadow on web. *Measured:* about 3,700 → 1,800 draw calls and 86 → 49 ms a frame on a Quadro P3200. *Done when:* merged and re-measured.
- [ ] **C04.3** Startup: the page freezes about 90 seconds on a first visit on Windows Chromium while about 344 shaders compile. *Done when:* first visit is under 30 seconds, or the loading screen stays alive with honest progress.
- [ ] **C04.7** Bake built-up assemblies into single lightweight models (one mesh, few materials, same look, moving parts left separate). Pilot one Chimecross house first. *Done when:* before and after screenshots match, draw calls and load size are measured, and the owner likes it. Then roll out area by area.
- [ ] **C04.8** Until then: no new decoration that raises a village's draw calls. New dressing is baked, or replaces something.
- [ ] **C04.4** Village still above budget on integrated graphics. *Done when:* 30 frames a second on an Intel UHD 630 in Chimecross.
- [ ] **C04.5** Real phone pass: one Android and one iPhone, 20 minutes each.
- [ ] **C04.6** Repair or retire stale tests; make the needed launch options part of the test runner. *Done when:* one command runs green.

## Milestone 3 · Chapters I–III read as a story
- [ ] **C01.10** Build the prologue and Chapter I additions from `story/SCRIPT_PROLOGUE_CH1.md` (needs the owner to approve the script, and C01.15).
- [x] **C01.15** 🧑 Settle the name clash: Wren's partner Sedge versus the Cloudgrove netmender Sedge. *(Owner chose to rename the netmender: now "Tassel". The Oldroot wayside keeper, also Sedge, is now Burdock.)*
- [ ] **C01.11** 🧑 Review `story/COMPANIONS.md`; then build the party-of-two rules and the first companion (Orra).
- [ ] **C03.7** Build a test fight harness so companion balance is measured, not guessed.
- [ ] **C03.9** Build Orra as the first species companion (kit and plan in `docs/story/COMPANIONS.md`). Needs C03.5. *Done when:* she is recruitable after the Row quest, fights, saves and loads, and the selftest stays at 0 failures.
- [ ] **C03.8** Willowmere design wave: owner answers the six questions in `docs/story/WILLOWMERE_DESIGN.md` section 7, then agents build WM-1 to WM-11 in order. *Done when:* a scripted walk through II-A runs with zero script errors.
- [ ] **C01.12** 🧑 Review the three cabals in `story/PEOPLES.md` (leaders, aims, chapter clues). Then write each one's scenes.
- [ ] **C01.14** 🧑 Review `story/CHORLINGS.md`, then write the nine Chorling moments and the bond scenes.
- [ ] **C01.13** Check chapters II and III against the chain of whispers (bible section 1b): Willowmere first, then the owls and rats of Lebellia. Cloudgrove is the owls' home, so it comes after Willowmere and before Lebellia.
- [ ] **C01.3** Wren's hook (scene I-10). Needs C01.1.
- [ ] **C01.4** Cloudgrove stakes and aftermath (II-01, II-03). Needs C01.1.
- [ ] **C01.5** Speaking scenes for the five witness pairs (II-06 to II-10). Needs C01.1.
- [ ] **C01.6** Sedge memories in two kingdoms (II-11). Needs C01.1.
- [ ] **C01.7** Talla's petition and the council hearing (III-04, III-05). Needs C01.1.
- [ ] **C01.8** The ledger leaf and Wren's reason (III-06). Needs C01.3.
- [ ] **C01.9** Rename the duplicate characters (two Asters, two Reeds, two Brams). Needs C01.1.

## Milestone 4 · Chapters IV–V reach players
- [x] **C02.1** 🧑 Underroot and the Great Plains will open on web (owner, 16 December). Release still needs its own approval.
- [ ] **C02.2** Browser-ready Underroot: load size, save compatibility, phone budget. Needs C02.1.
- [ ] **C02.3** Browser-ready Great Plains, epilogue and credits. Needs C02.2.
- [ ] **C02.4** Sedge's thread in IV and V (IV-03, IV-06, V-04, V-06). Needs C01.1, C02.2.
- [ ] **C02.5** One unassisted run from a new save to the credits, in a browser, no test flags. Needs C02.3.

## Milestone 5 · Good to play
- [ ] **C03.1** All five callings finish the campaign; level and gear curve checked. Needs C02.5.
- [ ] **C03.5** Limit the party to the hero and one companion. Keep old saves safe (extra companions wait in town, nothing lost) and rebalance fights built for four. *(16 Dec: cap and old-save safety BUILT, selftest 0 failures; fight rebalance and retiring the frog allies still open.)*
- [ ] **C03.6** Give Chorlings a story role in every chapter (bible section 1b). 🧑 owner approves the design first.
- [ ] **C03.2** Chorling attunement quests replace the Dewberry recruit.
- [ ] **C03.3** Controller support, key remapping, reduced motion.
- [ ] **C03.4** 🧑 Travelling treehouse: build or drop.

## Milestone 6 · Ship the saga
- [ ] **C05.1** Shared world matches the live client and server, with real accounts and recovery. The campaign does not wait for it.
- [ ] **C06.1** Credits, licences and attribution complete.
- [ ] **C06.2** Release candidate the owner plays start to finish. Needs C02.5, C03.1, C04.3, C04.5.
- [ ] **C06.3** 🧑 Release.

---

## Gameplay checklist: what a player must be able to do
Run this on the web build before any release.

- [ ] Load the game and start a new journey without the page looking dead.
- [ ] Pick a calling, move, fight, dodge and use a potion with keyboard, then with touch.
- [ ] Finish Chimecross through the Rain Bell and the lantern crossing.
- [ ] Gather, craft, equip, buy and bank an item.
- [ ] Recruit and level a Chorling.
- [ ] Reach Cloudgrove and Willowmere and come back.
- [ ] Reach Lebellia, hear the three testimonies, file the Northwatch report.
- [ ] Go on into Underroot and the Great Plains (blocked until C02).
- [ ] See the epilogue and credits (blocked until C02).
- [ ] Close the tab, return, and find everything saved.
