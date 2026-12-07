# Bellroot — Shared Grove Progression & Polish Wave

**Scope:** an initial server-owned, anti-forgery **Grove Sentinel** reward/quest loop plus an explicitly experimental in-game player experience. **Not** complete persistent MMO progression.

## Player experience
- Default game entrance remains a unified public world. The optional **Grove Sentinel trial** checkbox activates experimental server-owned `input_v1` movement; it is **OFF by default** because the current Godot character movement, authored collision and reconciliation have not completed real two-browser QA.
- A parchment-inspired Shared Grove Trials HUD displays trial level, XP progress, Bells, Sentinel Leaves and **Grove Vigil**, a five-Sentinel-victory objective.
- The panel states **SESSION-ONLY** for guests. Guest trial XP/coins/items/quests exist only in server memory for the current connection. They DO NOT alter local Godot saves and are NEVER represented as cloud-saved.
- When a configured verified account selects an owned character, the panel instead shows **SERVER-SAVED**, reflecting database-backed state. Public OIDC login, provider recovery and a durable backed-up database are not configured, so this option is not publicly active.

## Server authority and persistence design
- `world_encounter.js` tracks server-calculated contribution, account and character at the time of a valid strike. Defeat (not every hit) triggers the sole authorized reward event.
- Rewards per eligible, still-connected input_v1 contributor: **30 XP, 6 Bells, 1 Sentinel Leaf, +1 Grove Vigil stage**. No user-sent `reward`/damage amount or quest-stage request can mint anything.
- `world_progression.js` sends `progression_state` and `progression_reward`, with explicit storage scope. All rewards are session-only for guests, and a verified character's state is loaded from its account-owned repository.
- `world_repository.js` uses a character-row lock, parameterized transaction, server-generated deterministic mutation UUID, unique mutation receipt, XP level threshold and atomic updates to `player_characters`, `character_inventory`, `character_quests` and `mutation_receipts`. On duplicate receipts no reward is applied twice.
- Reward items and quests are **strictly allowlisted** to Sentinel Leaf and Grove Vigil. Character switching after defeat cannot redirect the reward to an unrelated character, and a database failure cannot silently downgrade into a guest reward.
- The Grove Vigil objective counts up to 5 victories. Rewards after the quest completes may still award XP/Bells/Leaves; the quest stage is capped.
- No permanent party quest distribution, synchronized Godot enemies/skills, full gear economy, inventory UI/actions, or stable multi-region backend is implemented.

## UX polish
- The landing page presents an accessible opt-in checkbox and honest local-vs-shared progress wording without adding 'private co-op alpha'.
- New parchment-toned HUD uses simple label and progress-bar elements; reward notices fade out and also appear in shared chat.
- The existing local RPG remains fully playable. Local save files and player inventory are not modified.

## Release evidence to capture
- Unit/integration: `node --test test/world_progression.test.js test/world_repository.test.js`
- All multiplayer regressions: `npm test`
- Godot project parse and web export of the client.
- Landing page smoke: `node tools/test_web_shared_entry.js`
- External public WSS guest trial completion: `node test/remote_progression_check.js` (after Render deployment).
- GitHub Actions, Render exact SHA and Vercel exact SHA verified independently.

## Production rollout constraints
- Render is free development-grade service with no horizontal scale or backup guarantees.
- The development PostgreSQL expires **January 6, 2027** and must not be treated as permanent player data storage.
- Cloud character registration, actual auth provider, backed-up Postgres, migration, recovery and deletion workflows remain **open gates**.
- Shared Trial access is an experimental opt-in, and the conventional shared presence mode remains default.

## Local acceptance recorded
- Full multiplayer serial regression: **61/61 PASSED**, including old arena and public world paths.
- Focused progression/repository tests after matching game LEVEL_CAP=50: **8/8 PASSED**.
- Godot 4.7.2 headless project check: **GODOT_EXIT=0**.
- Web landing entry smoke: **WEB_SHARED_ENTRY_CHECK_OK**, including new explicit trial toggle, no private-co-op text and honest local-save disclosure.
- Chimecross generated geometry: **CHIMECROSS_COLLISION_SYNC_OK**.
- Updated web export, CI, backend, website and external WSS defeat/reconnect smoke remain separately verified release gates.
