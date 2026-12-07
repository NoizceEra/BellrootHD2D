# Bellroot Discord community implementation
Updated: December 7, 2026.

The community uses the Discord app `1579562926279229550` and official guild `1579553199591915670`. The bot implementation is in [`discord-bot/`](../discord-bot/README.md).

- **Status**: bot token validated against Discord REST; bot has not yet been installed in the target guild (Discord returned 404 for guild lookup and 403 for guild command registration). User must approve an OAuth installation link once.
- Six slash commands implemented and tested; commands register against the official guild after bot installation.
- Channel/role bootstrap is idempotent and avoids altering existing channels. Staff channels are access-controlled. No administrator-level bot permission requested; setup requires Manage Channels and Manage Roles.
- Hosting: Bellroot Assistant successfully authenticated and entered Discord's Gateway with `guild_count=0`. A Windows startup shortcut and local process were configured; the bot is available only while that desktop is running and connected. A persistent 24/7 provider is not configured. Windows Task Scheduler creation returned Access Denied, so a current-user Startup shortcut was used instead.
- The existing game, Render co-op server, Vercel site and saves are not changed by this module.
- Security: Discord bot credentials reside only outside the repository. Rotate any credential disclosed in chat and replace the local secret file. Bot identity and server IDs are public identifiers, not authentication credentials.

[Authorize Bellroot Assistant in the official server](https://discord.com/oauth2/authorize?client_id=1579562926279229550&scope=bot%20applications.commands&permissions=268520464&guild_id=1579553199591915670&disable_guild_select=true)
