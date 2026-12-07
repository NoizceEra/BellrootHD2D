# Milestone 17 — Glasswater Shore: The Shore That Keeps Two Faces
Date: December 6, 2026. Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; native visuals and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

## Narrative
The level-22 Glasswater Shore preserves incompatible reflections without resolving their cause. Neri, a local shore archivist, records two differing images of a mooring post. Venn, a glazier, suspects an optical flaw; a knot shown in one reflection, absent on the real post, keeps the disagreement unresolved. Neither testimony proves a duplicated age, a portal, a lost people, or the truth about the Great Bell.

## Implemented discovery
- Three ordered records: Paired Shore Marks at (178, -28), Glazier's Sounding at (206, -20), and Broken Lookout at (222, -8).
- Icy cyan stage markers, Field Journal and final freely revisitable recovered account. Uses existing one-time chest claims. No weather switching, physical collision, extra save flags, or other quest gates.
- This branch is based on the completed *M16 feature implementation*; production main currently excludes both milestones. Keep PR #14 and M15 upstream release gates intact.

## Verification
- [x] M17 dedicated sequential/geography/JSON/duplicate smoke: PASS
- [x] Common world moments smoke: PASS
- [x] Actual scene visual smoke: PASS, exit 0
- [x] Full native Godot selftest after Neri/Venn/commission: 439 PASS, 0 FAIL, exit 0
- [ ] Walkable approaches and physical mobile WebGL QA

## Remaining M17 work
Add two genuinely talkable distinct character actors with evidence-dependent responses, a small repeat-free shore chart preservation task, visual representation of two reflections, polished readable Field Journal and region balance. Owner review before claiming a complete chapter. Do not turn glass reflections into settled cosmology or playable turtle unlocks.

## Second implemented slice: living witnesses and chart preservation
- Archivist **Neri** (merchant portrait) appears after the first Glasswater clue, while glazier **Venn** (tinker portrait) appears after the second. Each responds according to the evidence found, including after all three. They remain independent NPC witnesses.
- Once the entire trail is recovered, Neri offers a one-time optional **Keep Both Shore Charts** commission. Five actual Mist Drops are removed from inventory for two Blue Potions, 210 Chimes and 380 XP. The original town quest state prevents duplicate payouts or repeats.
- `tools/m17_npc_smoke.gd`: checks distinct NPC placement in the correct zone, staged visible dialogue, no early quest leak, actual cost and second-payout refusal. Headless Godot PASS.
- This does not make the reflection mystery definitive; improved environmental art, physical walkability, mobile browser QA and full regression on the final source remain separate acceptance gates.
