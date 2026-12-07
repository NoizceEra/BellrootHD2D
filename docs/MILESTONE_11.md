# Milestone 11 — Cloudgrove living-world integration

**Historical ledger classification:** SHIPPED (PR #4, exact in-branch component commits shown in Git history).
**Certification classification:** HISTORICALLY SHIPPED / FRESH ACCEPTANCE IN PROGRESS. This report reconstructs M11 from the current master ledger and historical commits; it is not an invented new culture or quest.

## Verified scope from master ledger and history

- Five Cloudgrove residents with island-safe animated routes and interaction pauses.
- Five discoverable Sky Echoes, evidence-gated keeper reactions, private Field Journal entries and one-time rewards.
- Fogwood `Footsteps That Return` and Weeping Roots `The Drowned Calendar`: three-stage clue trails, no early spoilers, one-time discovery rewards.
- Peaceful Chimecross and Cloudgrove funded gatherings with material costs and persistent participation.
- Saved discovery and local resonance, with conflicting testimony preserved; no guaranteed historic truth or new playable species.
- All routines and rewards are **solo save-local**, not hosted multiplayer state.

## Focused current-main evidence

| Requirement | Test | Status |
| --- | --- | --- |
| Cloudgrove animated five-citizen routes | `tools/cloudgrove_patrol_smoke.gd` | Pending clean cross-milestone run |
| Five Sky Echoes and private journal | `tools/cloudgrove_echo_smoke.gd` | Pending clean run |
| Cloudgrove content and gather/refine materials | `tools/cloudgrove_content_smoke.gd` | Pending clean run |
| Cloudgrove island expansion access | `tools/cloudgrove_expansion_smoke.gd` | Pending clean run |
| Fogwood/Roots trails and gatherings | `tools/world_moments_smoke.gd` | Pending clean run |
| Save/migration and complete regression | `tools/audit_m1_m25.ps1` / `-- --selftest` | Pending |
| Browser/manual/physical iOS/Android route, collisions and readable dialogue | Human device evidence | OPEN |

## Sign-off gates
- [ ] Reproduce current-main focused tests and native full regression; retain logs and exact SHA.
- [ ] Inspect routes, bridge/collision, marker placement and dialogue on native/WebGL.
- [ ] Verify Cloudgrove tied/free choice remains intact after discoveries, save/reload and M24 ending.
- [ ] Record browser and physical device acceptance.
- [ ] Owner approves story/art/interaction quality before changing certification status.

See [the dedicated certification goal](GOAL_M1_M25_CERTIFICATION.md) and [Milestone Ledger](MILESTONE_LEDGER.md).
