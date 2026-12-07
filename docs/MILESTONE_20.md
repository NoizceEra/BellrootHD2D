# Milestone 20 — The Silent Root: The Interval Without an Echo
Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; content and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

## Optional chapter
Three sequential late-game level-42 observations ask why a small instrument makes no sound near the Silent Root, without claiming the Great Bell is absent or time has stopped.
1. The Bell Without Tone: Nima feels a small bell move but hears no note, while Kell suspects a worn clapper. Site x239,z14.
2. The Quiet Measuring Rod: Kell's instrument measures no tremor on the rod; Nima perceives vibration through the roots. Site x259,z19.
3. The Unanswered Chime: Floor sensor and listening bowl yield differing observations without a verified cause. Site x280,z12.

Nima (listening keeper) and Kell (resonance technician) are local NPC individuals with opposing interpretations. Each becomes visible only after evidence discovery; final dialogue stays uncertain. The optional Keep the Quiet Ledger commission unlocks after all three and consumes five real Mist Drops once for two Tonics, 380 Chimes and 560 XP. No new boss, cosmic conclusion, forced late-game gate or playable species.

## Acceptance
- [x] Godot import EXIT 0 and tools/m20_smoke.gd PASS: region, ordered first-clear clues, staged NPCs, real paid item sink, duplicate refusal and JSON persistence
- [x] world_moments_smoke.gd PASS, seven ordered regional history trails
- [x] world_visual_smoke.gd PASS, in-world markers and saved state
- [x] Full integrated Godot 4.7.2 regression including M18, M19 and M20: **449 PASS, zero FAIL, exit 0**
- [ ] Owner-reviewed manual late-game movement, mobile camera and lore (native Vulkan 1280x720 screenshot QA for M18/M19/M20 via tools/milestone_vista_capture.gd succeeded; screenshots do not prove walkability)
- [ ] M15 physical Android/iOS WebGL context-loss/storage QA, browser preview READY

## Dependency
M20 stacks on M19, M18, M17 and M16; M15's platform gate remains a release requirement. The existing frog/toad protagonist, Cloudgrove choice and fixed region weather remain intact.
