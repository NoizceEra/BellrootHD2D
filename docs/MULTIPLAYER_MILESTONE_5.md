# Bellroot Multiplayer Milestone 5 — Live Equipment and Chorus Status

## Implemented

- Players in the experimental online training cell can change their equipped cosmetic appearance without disconnecting. The Godot client checks for a local equipment change at a modest cadence and sends only a known `look:<outfit>.<hat>.<weapon>` identifier.
- The Node room server validates incoming appearance requests against known layer art, limits appearance changes to one per 500 ms of room simulation time, and broadcasts an updated room snapshot. It does **not** trust or update ownership, attributes, inventory or combat power.
- Godot's remote frog renderer notices changed look IDs and re-composes the weapon/armor/hat layers immediately, even for an idle frog.
- A lightweight online preview status panel shows the number of connected Bellkeepers, player HP, wave progress and developer keys. The panel is created on join and removed on disconnect.
- The solo player and saves remain unaffected by the optional networking preview.

## Developer controls

F8 — Join/leave online training cell; F7 — Start/advance the Chorus; F6 — basic network attack; F5 — respawn after network defeat; F4 — Bell Pulse. Movement: WASD/arrows.

## Verification

- Server integration tests include post-join equipment changes, remote snapshots, and invalid cosmetic data rejection.
- Native Godot two-client test (`tools/network_live_gear_smoke.gd`) verifies the status panel and that a new staff and armor become visible to the other client without a reconnect.
- Run `npm test` from `multiplayer/server`, Godot `-- --selftest`, and the network pair/combat/lifecycle/cell and gear smoke tests before merging.

## Important limitations

This is still a private, in-memory networking prototype with cosmetic-only gear. Equipment changes made while the offline character is frozen are not a substitute for transactional multiplayer inventory. Server-authoritative inventory, login, persistence, the true Chimecross map, production-ready UI and multiplayer security remain future work. No Render deployment has occurred.
