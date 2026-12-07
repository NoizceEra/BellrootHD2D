# Milestone 15 — Platform Reliability, Touch and Save Recovery
Last updated: December 6, 2026
Status: MERGED / NATIVE TARGETED PASS; real-device WebGL and browser recovery still open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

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

## Verified native integration checkpoint — December 6, 2026
- [x] Save recovery focus smoke: PASS; validated primary, .bak fallback and invalid/incomplete payload rejection.
- [x] Touch focus smoke: PASS; movement release, modal gating, focus-loss release, and nonoverlapping controls at 640x360.
- [x] Lite budgets: PASS under normal, --lite and --low-spec.
- [x] Environment scene with lite + GL compatibility: PASS.
- [x] First combined source integration: 439 PASS / 0 FAIL.
- [x] Final combined source integration after responsive touch update: 439 PASS / 0 FAIL, native Godot exit 0.
- [ ] Actual iOS and Android WebGL extended session, tab/background recovery, orientation, storage persistence, context-loss reproduction and FPS measurements.
- [ ] A final release-candidate decision, mobile signoff, Vercel preview readiness, and production publishing.
The integrated testing branch includes the source changes from draft PRs #11, #12 and #13, without changing the live production release. Do not merge it separately in addition to those three PRs: the branch is a single preview/QA checkpoint.

## Independent subagent review follow-up (December 6, 2026)
Two read-only Codex QA/design subagents inspected the M15 and M17 branches. An M15 QA review found four concrete issues and they were addressed on independent PR branches: strict numeric save field validation; frame-driven modal release of held joystick input; primary-finger target tap detection; and preserving full graphics for desktop touchscreen browsers. Dedicated save/touch/lite smoke tests pass with those revisions, including release without another touch event. The final combined Godot regression and browser-preview/hardware sessions are release gates, not substitutes for one another. M17 research was incorporated into a separate stacked storyline with region coordinates independently validated by tests.
