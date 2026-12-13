# PvP — Chimecross practice duels

**Status:** implemented local candidate, disabled by default. Not public release acceptance.
**Base:** f7bd031912f439a8ce29bb914067b26936402235 (World Tree Saga RC1).
**Feature flag:** BELLROOT_PVP_DUELS_ENABLED=1 only for a controlled server with verified character storage and social-block storage. Do not enable on public Render before matched client/server QA.

## Rules and UX
- Consensual one-versus-one duels for selected authenticated characters in the same Chimecross instance. Both must stand in the practice square x=-32..-26, z=16..22; 625 sampled standable points. No PvP elsewhere, no legacy client-owned positions.
- Challenge range 5; 20-second invite; 3-second countdown; 90-second match; surrender, knockout, timeout and cleanup on leaving the arena, changing character, losing eligibility or disconnecting. Social blocks checked at challenge and acceptance; storage failure rejects challenge. No durable rewards, save mutations, gear loss, normal character HP damage or economy changes.
- Separate 100 practice HP and 100 energy. Practice strike: 20 damage, range 3, global 900ms cooldown. Signature uses the existing first skill name for each calling; normalized ranged damage 26/range 4.5, melee damage 30/range 3.2, cost 30 energy, cooldown 5s. Guard costs 25 energy, halves incoming practice damage for 1.5s, cooldown 6s. Energy regenerates 8/s. These are provisional tuning values, not competitive balance signoff.
- Dedicated scrollable Godot Duels panel: nearby peer selection, challenge, accept/decline, health and energy, countdown, signature, guard, surrender, outcome. Chat commands remain available. The server alone decides hit, cost, cooldown and result. No PvE skill-tree or loadout damage imported into practice.
- No open-world hostility, ranked matchmaking, wagers, guild wars, physical arena props or combat animation integration in this slice.

## Evidence
- 9/9 Node tests including actual localhost /world WebSocket sessions for three selected accounts (mock identity/repository), spectator rejection, full knockout, rematch, disconnect, five calling signatures, guard, energy, forged fields, replay and simultaneous acceptance.
- 8/8 existing combat authority and OIDC tests; 12/12 social/guild/housing tests. These regression runs preceded the final isolated action-kit extension, which reran the nine PvP tests.
- 19/19 standalone native Godot UI checks; candidate world_presence.gd parse check against base project dependencies. Dependency lock matches existing installed server node_modules; no production database or real players involved.
- Studio Swarm manifest checked; coordinator implemented sequentially in a dedicated sparse checkout; Llama advisory returned a truncated generic response, not independent signoff. No autonomous worker claimed.

## Next acceptance gate
Full clean Godot candidate boot, two actual game clients with authenticated test accounts, ordinary movement to grounds, click/touch interaction and combat presentation, Web export and device UI, staging with matched Render/Vercel revisions, abuse/latency/soak, then controlled enablement. All-callings talent/loadout/skill-tree PvP balance, arena art, ranked/group competition remain separate future slices. Preserve RC1 and its formal QA gates.


## Accelerated PvP I–VI checkpoint — 2026-12-13
- Parallel lanes: ladder, queue, arena. Each used its own branch/worktree at 13615fb; independent local worker scripts ran concurrently, passed, and were cherry-picked. This is actual parallel scripted work, not autonomous LLM worker execution.
- PvP I: direct opt-in duels preserved. PvP II: visual-only gold arena outline, four posts and sign, attached under server capability; no collision changes, no rendered-device or spectator acceptance. PvP III: normalized five calling signatures, guard and energy retained; advanced talents/equipment and natural combat controls remain open.
- PvP IV: opt-in rating-nearest session ranked queue, bounded Elo ledger with duplicate receipt rejection, public handle-only top 20 and personal standings. Ratings reset on server restart. Early surrender is unrated. No durable season, tournament, cosmetic reward or anti-win-trading signoff.
- PvP V: explicit 2v2/3v3 same-instance queue, all pairwise block checks, identity revalidation, team elimination, nearest living opponent, eliminated players cannot attack; leaving arena/disconnect invalidates whole match without rating. No party or guild rosters or larger battles yet.
- PvP VI: BLOCKED by absent authoritative Great Plains/Briarwood/Highwind map and travel contracts. Native exterior survey routes are not multiplayer zones. No open-world hostility or campaign gate bypass added.
- Two switches: BELLROOT_PVP_DUELS_ENABLED=1 for practice; BELLROOT_PVP_COMPETITIVE_ENABLED=1 also required for experimental queue modes. Capability pvp_queue_v1 gates client controls; defaults off. No production config change.
- Evidence: 15/15 Node tests, including six mock-authenticated world sockets across direct, ranked and team modes; controller elimination to knockout, live team surrender, ranked rating and cleanup. 28/28 standalone Godot panel checks, 8 arena meshes, 1 sign, 0 collision bodies. Native full game and hosted acceptance remain OPEN. Evidence D:/ai-studio/workspace/projects/bellroot-pvp-iii-vi-20261213.
