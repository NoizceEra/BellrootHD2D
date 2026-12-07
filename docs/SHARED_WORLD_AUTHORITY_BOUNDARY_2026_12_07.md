# Bellroot Shared-World Authentication Boundary Hardening

**Checkpoint:** December 7, 2026. **Scope:** optional provider-verified account/character repository; **NOT yet wired to public account registration**.

## Fixed ownership boundaries
- When a real OIDC verifier and a character repository are both configured, verified account sessions use **server-owned input_v1 movement** regardless of the client-requested protocol. Legacy client-supplied `position` packets can no longer teleport a stored player character.
- Until an owned character is selected, the connection may create/list characters but cannot send movement, encounter strikes, world chat, or party invitations/acceptances. The server responds `character_selection_required`.
- The unselected account is **not announced as a world player** to nearby peers; other players see its actual name/class only once it chooses an owned character. Public guest presence and legacy guest movement are unchanged.
- Selection checks ownership via `characterForAccount` and validates `region_id=chimecross`, finite position, supported bounds and no overlap with the synced 16 Chimecross stone-wall/pillar blockers. Invalid saved location is rejected with `character_region_unavailable` **without replacing the active character**.
- Successful selection resets queued movement intent/sequence and enters server-owned movement. A first selection creates exactly one remote avatar announcement; changing already-active characters refreshes the actor for existing viewers.
- The world/nearby/party social sender routing does not deliver chat to account sessions that have yet to select a character.

## Regression evidence
- `test/world_account_lifecycle.test.js` now proves forced authoritative mode for OIDC accounts, rejection of preselection actions, prevention of client-teleport packets after selection, active input velocity bounds, hidden temporary log-in avatar, correct visible selected identity, no duplicate remote actor, blocked saved-position rejection, existing character preservation and cross-account/guest ownership checks.
- Full `npm test`, collision-export sync, GitHub Actions, Render exact commit, and Vercel source state are separate release gates.
- **Production remains guest-based** because no OIDC issuer/JWKS and durable backed-up PostgreSQL have been provisioned for players. This wave hardens the optional feature before public rollout; no login UI, account recovery or paid hosting has been created.
- Persistent storage has not been enabled and the free developer PostgreSQL expires January 6, 2027. Do not use it for user-owned saves.
- Real two-browser Godot acceptance remains OPEN; an explicit provider and durable backed-up DB are needed before account release.

## Verified local release gate
- Full Node multiplayer suite: **57/57 passed**. Includes OIDC ownership lifecycle, hidden unselected avatar, single selected-avatar announcement, rejection of client teleport, blocked saved-location denial, parties, social isolation and all prior movement/encounter/arena regressions.
- Chimecross geometry export check: `CHIMECROSS_COLLISION_SYNC_OK`.
- Web shared entry smoke: `WEB_SHARED_ENTRY_CHECK_OK`. No Godot script or browser bundle changed in this wave.
