# Milestone 15 — Platform Reliability, Touch and Save Recovery
Last updated: December 6, 2026
Status: ACTIVE — not yet production.

## Release baseline
M14 Reedmarsh and visual/environmental polish PRs #8–#10 merged. The production Bellroot deployment for commit f69103a was READY. Frog/toad playable identity, turtle NPCs, regional weather, Cloudgrove choice and saved story flags remain unchanged.

## Sequential work slices
1. Save integrity [IN PROGRESS]: write a validated .tmp checkpoint and a last-known-good .bak before replacing live JSON. Save availability and loading recover from a corrupt primary without duplicate rewards. Run interrupted-write tests and the complete regression.
2. Touch/UI isolation [IN PROGRESS]: reject game action input during pause, dialog, map and inventory; clear held movement on focus loss and modal transitions. Maintain keyboard/controller input, test native small landscape layout.
3. Rendering budget [PLANNED]: audit GL compatibility, particle/instance counts, shadows and texture memory; compare normal and lite profiles, without degrading desktop styling or changing fixed regional weather.
4. Save/reload and orientation [PLANNED]: test normal loads, corrupt file recovery, controller focus, 960x540 journal layout and touch input overlaps.
5. Physical mobile WebGL gate [NOT VERIFIED]: test actual Android/iOS devices for 30-minute continuous gameplay, lock/unlock, tab switch, restore, five region transitions and context loss. Record OS/browser/device, FPS and logs; no claim of mobile support without evidence.
6. Release candidate [BLOCKED]: full 439+ suite, targeted tests, previews and real-device QA, or a clearly documented limited desktop-only release decision.

## Acceptance requirements
- Preserve existing save format and class migrations; no new required gameplay flags.
- A failed save preserves last known-good checkpoint.
- Touch movement cannot remain held through pause or focus loss.
- UI modal layers block casting and movement.
- All changed systems pass Godot headless and native scene tests.
- Browser HTTP 200 alone does not prove mobile gameplay.

## Subagent access
Two independent Codex coding-agent sessions were launched on dedicated performance and touch worktrees. The host denied their write operations despite the requested workspace-write mode; no agent-created code was accepted. Direct implementation continues under scoped file ownership and tests.
