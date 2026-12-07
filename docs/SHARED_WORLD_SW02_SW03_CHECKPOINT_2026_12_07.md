# Bellroot SW02 + SW03 Engineering Checkpoint
**Date:** December 7, 2026
**Goal:** one shared overworld with a safe path from temporary guests to verifiable accounts and server-owned movement.

## Implemented: SW03 movement transport vertical slice
- `multiplayer/server/world_movement.js` advances experimental input-protocol positions at a server-owned 20 Hz tick. The client submits `{type:"input",seq,dx,dz}`, NOT coordinates. Movement speed is capped at 4 world units/second; stale input expires in 300ms, values must be finite/normalized, and zone bounds are `[-34,34]` in x/z. Combat, collision against authored obstacles, vertical movement and world region handoff are NOT yet authoritative.
- `multiplayer/server/world_presence.js` advertises `input_movement_v1`, returns owner `position_ack`, broadcasts server position to nearby observers, and filters nearby avatars using 28-unit enter/34-unit leave hysteresis. Existing `position` messages remain accepted **only from legacy protocol peers** for backward compatibility with live clients.
- `scripts/world_presence.gd` supports experimental `--world-movement=input_v1`; it sends direction based on Godot player velocity, reads server ACK and corrects large discrepancies. This option is **not enabled in the public browser entry** yet. Explicit testing may reposition the client to the temporary server spawn; never use it to migrate existing local saves. Guest token resume and older sessions remain compatible.

## Implemented: SW02 trusted identity boundary (not user accounts yet)
- `multiplayer/server/oidc_verify.js` implements RS256 JWT signature and claim validation using a pinned, HTTPS JWKS endpoint. Checks issuer, audience, exp, nbf/iat, optional azp, algorithm allowlist, key ID, token length, time skew, key refresh and 4-second download timeout. Signed token failures fail closed.
- Optional `join.oidc_token` uses a **server-verified provider subject** to derive an opaque per-account presence identifier from the configured signing key; the private token is never broadcast. Duplicate simultaneous logins are refused.
- **No real identity provider has been configured, and no login UI is deployed.** To enable, provision a provider and configure all three Render environment variables together: `BELLROOT_OIDC_ISSUER`, `BELLROOT_OIDC_AUDIENCE`, `BELLROOT_OIDC_JWKS_URL`. Must use a verified provider URL, HTTPS, the exact client audience and server-side secure secrets. Do not set placeholder/example values on production.
- The new OIDC token is proof of an issuer's subject, **not** yet a durable game account or ownership of quests, characters, XP, inventory or currency. Migration from guest history to accounts is pending.
- The PostgreSQL schema in `multiplayer/server/schema/001_world_foundation.sql` is an **unapplied proposal**; Render currently has no PostgreSQL instance for the account. Do not provision a chargeable database or run migrations without infrastructure approval.

## Release safety
- `input_v1` must remain explicitly opt-in until two independent browsers and physical mobile acceptance pass. Public production still uses the legacy position protocol until deliberate promotion. Server deployment is backward compatible.
- Client command-line option is not visible in website UI and is **not** advertised to players as shared authoritative combat or cloud save.
- Signed guest tokens remain 24-hour pseudonymous credentials; they are not passwords, recovery methods or accounts.
- Origin allowlisting, rate limits, duplicate-session guards and input bounds are defense in depth; they do not make legacy movement honest or prevent all anti-cheat exploits.

## Verification checklist
- [x] Legacy shared-world join and private /ws training-room tests stay green
- [x] Experimental server-authored input, sequence, speed cap and bounds tests pass
- [x] Nearby-player AOI enter/exit and client-reported teleport rejection test passes
- [x] OIDC verifier tests for signed/forged/expired/wrong-audience tokens pass
- [x] Optional WebSocket OIDC identity reconnect and invalid/duplicate access tests pass
- [x] Full Node regression suite **34/34 passing** and Godot web export successful (2026-12-07); before release verify deployed commit and browser acceptance.
- [x] GitHub main push completed at `2d51bf9`; one cross-platform CI negative-signature test was flaky and has been corrected, requiring a fresh successful CI run.
- [x] Render deploy `dep-dcbhtfuq1p3s73dhds50` LIVE at `2d51bf9`. Two external WebSocket clients confirmed server-driven movement, owner ACK and observer movement; legacy guest reconnect/presence smoke still passes.
- [ ] New browser player with opt-in protocol actually moves in Chimecross with server ACK and another browser observing (not activated by public landing).
- [ ] CI re-run passes after cross-platform signature-test correction; Vercel website production update and independent browser QA verified.
- [ ] Full game movement and collisions move server-side; regional transitions authoritative
- [ ] Managed authentication provider, passwordless/recovery UI, server-stored account/character records, session revocation and guest migration
- [ ] PostgreSQL provisioned with secure runtime/migrator roles; applied, tested migrations, encrypted backups and restoration
- [ ] iOS/Android/browser QA, network reconnection, rollback, load test and owner acceptance

## Restore and rollback
The backend must be deployed explicitly in Render (autoDeploy is off); pushing `main` should update Vercel via GitHub integration but verify the actual production SHA. If the new server fails, revert to last known good Render deploy or set `BELLROOT_PUBLIC_WORLD_ENABLED=false`. Do not migrate, delete or overwrite existing local saves. Every verified checkpoint should be indexed by the Obsidian vault and Git bundle backup.

See [SHARED_WORLD_ROADMAP.md](SHARED_WORLD_ROADMAP.md) and [SHARED_WORLD_ARCHITECTURE_NEXT_STAGES.md](SHARED_WORLD_ARCHITECTURE_NEXT_STAGES.md).
