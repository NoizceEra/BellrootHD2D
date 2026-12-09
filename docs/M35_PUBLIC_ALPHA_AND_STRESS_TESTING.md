# M35 — Public alpha and stress testing
Next milestone; not a public-launch claim.

1. Release integrity: verified recoverable production DB backup (including auth), additive M32/M33 schema migrations and RLS verification, exact Git/Render/Vercel revision, rollback rehearsal.
2. Full player journey: real browsers and physical mobile/desktop, login, character persistence, region transfer, solo handoff, two-player spatial Underroot, equipment/crafting/trade, guild/friend/block, disconnect/reconnect.
3. Load and latency: controlled isolated runs, 30/60/90/120 peers, target p99 simulation loop delay below 50 ms for initial capacity, realistic client action mix, bandwidth/CPU/memory and long-run stability, backpressure and safe degradation. Do not infer production capacity from a 15-second local test.
4. Abuse and resilience: concurrent reward/economy replay, reconnect and identity conflicts, moderation, request limits, malformed packets, data restore and failure scenarios.
5. Art/content and accessibility: region map discovery, readable mobile HUD and spatial controls, performance budgets, complete campaign regression; review player feedback and address high-impact issues before expansion.
6. Controlled alpha rollout: capacity limit, release notes, feedback channel, issue triage, monitoring, verified rollback, explicit owner approval before broader public launch.

Carry forward outstanding M1-M33 certification rather than marking historical milestones completed without evidence.
