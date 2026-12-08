# M27 — Shared World Resilience and UX

December 7, 2026. This is a production-safe incremental engineering wave, not a claim of completed MMO authority.

## Implemented
- Throttled authoritative position acknowledgments to input sequence changes or 500ms idle heartbeats; bound outgoing movement packets to clients whose WebSocket buffers are below 64 KiB to avoid piling up stale movement data during slow mobile/browser sessions.
- Re-sends a position acknowledgement whenever a fresh input sequence arrives, while retaining the 20Hz simulation and the existing stale-input anti-teleport rules.
- Verified shared Sentinel ignores detached WebSocket references and unselected verified accounts, in addition to existing server-side class/range/damage/cooldown validation.
- Fixed party-chat validation order: attempting party chat outside a party does not consume the regular world-chat cooldown.
- Improved the small Grove Link HUD into a parchment-themed responsive indicator, showing whether movement is server-owned and whether recent authoritative sync is healthy. Added bounds on the Godot outbound input buffer and rejection of stale position acknowledgments.

## Verification
- 64/64 serial Node multiplayer server tests passed; includes new detached/unselected encounter and invalid party-chat cooldown regressions.
- Godot 4.7.2 headless native boot/parse passed (exit 0) after an initial invalid notification symbol was corrected.
- Godot 4.7.2 Web release export passed (exit 0).
- Full Godot selftest attempted but stalled under machine load and was stopped; **NOT certified**.
- Real simultaneous two-browser in-game multiplayer and mobile device acceptance remain open. Current Vercel production release/Render backend SHA must still be verified before any public rollout claim.
- No persistent local save migration, new verified account provider, or permanent database setup occurred.
