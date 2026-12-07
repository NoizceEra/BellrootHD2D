# Bellroot Multiplayer Milestone 6 — Shared Chat and Noticeboard

## Implemented in the experimental online training cell

- Two selectable text channels: ROOM (only peers in the same in-memory room) and WORLD (all joined peers connected to the same Node server process). The server also authors SYSTEM announcements, such as when the community noticeboard is completed.
- Joined-player identity comes from the server. Incoming chat cannot assign a sender ID, and players cannot post to SYSTEM. Messages are trimmed, stripped of markup/control characters, capped at 180 Unicode characters and limited to one accepted chat send per second per connection.
- The Node server retains up to 30 recent messages per channel in memory and sends room/world history on join. History is lost on server restart; there is no moderation service, permanent archive, mute/report feature or account security yet.
- Godot provides a small storybook-toned text panel with room/world toggle, history and text entry. F9 focuses or releases chat; Enter sends. Typing focus suppresses network WASD movement and avoids triggering the solo game's controls.
- A visible Chimecross training noticeboard at the center of the server-owned training cell allows a shared contribution with F3 while nearby. Three different players can complete the same room objective. The server checks proximity, limits each player to one contribution, broadcasts shared progress, and sends a SYSTEM notice on completion. It awards no persistent items, XP, coins or quest progression.

## Local developer controls

F3: contribute at the training-cell noticeboard while nearby. F9: focus/release shared chat. Enter: send chat. Escape: leave text entry. Click the channel button to switch ROOM and WORLD. F4 Bell Pulse, F5 respawn, F6 attack, F7 Chorus, F8 connect/disconnect. No chat is connected during normal offline play.

## Tests

- Node multiplayer suite tests channel isolation/world reach, server-authored sender identity, markup filtering, spam cooldown, history-on-join, and once-per-player noticeboard contributions.
- Two real Godot WebSocket peers validate the chat panel, channel selection, synchronized messages, input focus and noticeboard updates.
- The original solo Godot selftest is run independently after integration.

## Important scope and safety limits

This is the FIRST shared social interaction inside the separate Chimecross TRAINING CELL, not multiplayer synchronization of the game's full Chimecross NPC/quest state. Accounts, persistent profiles, moderation/reporting, durable quest flags, trade, inventory, and server-owned main-world NPCs are NOT implemented. Rooms exist only in the current single server process. It is not ready for unrestricted public chat or a production MMO deployment.
