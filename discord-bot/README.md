# Bellroot Assistant — Discord bot

**Discord application:** `1579562926279229550`
**Official server:** `1579553199591915670`
**Official website:** https://www.bellroot.fun
**X:** https://x.com/Bellroot_Fun

## Installation and authorization

The Discord bot uses *only* the Guilds gateway intent and official slash commands. The first server authorization **must be confirmed by a person who administers the Discord server**:

[Authorize Bellroot Assistant in the official Discord server](https://discord.com/oauth2/authorize?client_id=1579562926279229550&scope=bot%20applications.commands&permissions=268520464&guild_id=1579553199591915670&disable_guild_select=true)

The requested permissions are **Manage Channels, Manage Roles, View Channels, Send Messages, Embed Links, Read Message History**; not Administrator. After installation you may revoke Manage Channels and Manage Roles once setup is complete; `/setup-bellroot` will need them again if run later.

## Setup behavior

On connecting to the official server, this bot registers its six guild-scoped slash commands and **creates missing channels and roles only**. It **does not delete, rename, or reconfigure existing channels**. The STAFF category and its channels deny access to `@everyone` and allow the Developer and Moderator roles (server administrators can still see them). Role assignment is deliberately manual so no unintended member privilege escalation occurs.

New channels (grouped into five categories):
- START HERE: welcome, rules, announcements, start-here
- THE GROVE: general, introductions, screenshots, lore-discussion
- ADVENTURERS: play-bellroot, find-a-party, classes-and-builds, game-help
- DEVELOPMENT: updates, bug-reports, suggestions, known-issues
- STAFF (private): mod-chat, bot-logs

Roles: Developer, Moderator, Playtester, Adventurer (not automatically granted).

Commands:
- `/help` — bot commands and X link.
- `/play` — public game URL and honest private co-op limitations.
- `/server-status` — query the Render multiplayer service's health.
- `/roadmap` — link to the game's canonical GitHub roadmap.
- `/report-bug summary:<text> steps:<text>` — send a bug report to #bug-reports.
- `/setup-bellroot` — admin-only idempotent community setup.

## Run

Requirements: Node.js 20+, network connection and Discord OAuth installation in official server. The credential is read exclusively from `DISCORD_BOT_TOKEN` or the current Windows user's `%LOCALAPPDATA%\Bellroot\discord-bot-token.txt`. **Never commit the token, print it, post it in Discord, or paste it into chat.** Because a credential was shared outside its intended secure storage, rotation is strongly recommended: Discord Developer Portal → Bot → Reset Token. Replace the local file after rotation.

```powershell
cd discord-bot
npm ci
npm test
node bot.js
```

The bot will attempt command registration and channel creation when it joins the official server. If already installed, it runs setup on startup. If Discord reports insufficient permissions, inspect the invite's permission settings and rerun `node setup.js` after correcting permissions. To register slash commands explicitly, run `node register.js`.

The authorized Windows machine has a Bellroot Assistant shortcut in the current user's Startup folder, launching `start-bot.ps1` on sign-in. The bot is running locally as of the initial setup check; it will only stay online while that computer is awake, connected to Discord and the process is alive. The shortcut can be removed from the Windows Startup folder if no longer wanted. A running Windows process provides bot availability only while the machine is online. Discord Gateway service on Render Free is **not** an always-on option because that service may sleep; use a separately authorized always-on worker or paid service for 24/7 operation. The multiplayer service remains independent.

## Safety and scope

No privileged Message Content intent, automatic mass-DMs, invitations handed out publicly, destructive channel actions, AI-generation API credentials, or server-administration by arbitrary members. The current assistant is a rules-based Discord bot, **not an instance of the ChatGPT conversation**. Future OpenAI integration requires separate API credentials, privacy policy, per-channel opt-in and spending limits.
