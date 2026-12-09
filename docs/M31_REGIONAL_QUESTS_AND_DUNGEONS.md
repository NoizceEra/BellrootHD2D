# M31 — Regional quests and cooperative dungeons
Entry plan; implementation not yet complete.

M31 builds on M30's bounded regional combat and transactional reward foundation. Preserve the existing offline campaign and frog/toad player identity.

1. M31.1 — Shared quest definitions and server-tracked objectives (first Chimecross and Cloudgrove chains; accept/advance/complete only by validated server events; reconnect-safe quest stages).
2. M31.2 — Cooperative dungeon instance lifecycle: consent-based entry, party capacity, private instance, authoritative spawn and encounter state, disconnect/rejoin.
3. M31.3 — Dungeon mechanics: linked encounters, role-specific puzzles, telegraphed bosses, checkpoint/reset rules and fail-safe exits.
4. M31.4 — Transactional first-clear rewards and repeatable loot, per-character idempotency, inventory ownership.
5. M31.5 — Quest journal, party HUD, dungeon entry UI, accessibility and mobile performance.
6. M31.6 — Automated multi-peer acceptance, native and real browser playthrough, exact deployed revision, operations and rollback evidence.

Do not make persistent economy or all-ability authority claims until those broader gates have evidence. M30 physical browser/mobile and backup/restore gates carry forward as blockers for public-alpha certification.
