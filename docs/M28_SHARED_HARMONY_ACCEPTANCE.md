# M28 — Cooperative Harmony & Shared World Integration

Date: December 7, 2026. M28 adds a genuinely shared, server-operated environmental cooperative action to the existing Grove Sentinel shared combat and progression slice. This milestone is NOT a claim that Bellroot has a persistent MMO economy, synchronized local RPG inventory, or fully server-authoritative class build system.

## Implemented in source
- Shared Chimecross Harmony Bell at (2.2, 1.8): two distinct nearby players must each ring once inside a 45-second window. The server enforces join identity, active character ownership, server-owned input movement, range, duplicate contribution and resting period (20 seconds). Disconnect or character switching revokes unfinished participation.
- Both players and witnesses receive server-controlled Bell state, participant names, activation signal, cooldown state and revision. Clients render a parchment interaction prompt, cosmetic world marker and shared activation VFX.
- Each eligible participating character receives 12 XP and 3 Bells from the server. Signed guest rewards remain session-only, verified characters use an idempotent server-minted repository transaction. There are no client-authored rewards, and Bell completion cannot forge Grove Vigil progress or a Sentinel Leaf.
- Sentinel now shows active contributor count; disconnect and character switch remove stale contributions. Existing server-owned damage, range, attack cooldown, respawn, class abilities and 30 XP / 6 Bells / leaf reward pipeline remain intact.
- Updated the optional Grove trials option on the website to describe the Harmony Bell and its explicit session-only/experimental scope.

## Local acceptance evidence
- Serial multiplayer test suite: 70/70 passing (new unit, security, real WebSocket pair and account-persistence tests).
- Godot 4.7.2 native boot/parse: exit 0.
- Godot UI marker smoke: M28_BELL_UI_SMOKE_PASS, exit 0 (test-only cleanup warnings on immediate shutdown).
- Godot Web release export: exit 0. Static web-entry smoke: passed.
- Two real in-game browser Godot clients seeing each other: MUST be verified separately; a prior M26 attempt stalled and does not count. Backend / frontend exact-source live deployment must be checked separately.
- No old local save files or existing other working copies changed. Render does not auto-deploy from main.

## Verification gates
1. Publish this exact Git commit and verify Vercel release.json SHA matches.
2. Trigger a separate Render production backend release and inspect its live commit SHA and deployment status.
3. Run tools/m28_live_world_qa.js against public backend to verify two remote independently connected WebSocket peers can join, cooperate, activate and earn separate rewards.
4. Use tools/m26_two_browser_qa.py (upgraded for M28 if needed) to verify two full Godot Web browser clients see each other in-game and can interact. Until this passes, mark the corresponding SW01 browser gate OPEN.
5. Permanent OIDC provider, backed-up database, full class mana/talent authority, all-region collision and full cross-device acceptance remain outside this bounded M28 slice.
