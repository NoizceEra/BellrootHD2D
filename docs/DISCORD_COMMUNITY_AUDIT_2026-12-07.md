# Bellroot Discord Community — Structure and Recovery
Updated December 7, 2026

## Verified changes
- Duplicated empty public text channels (14) removed after reading message history.
- Original general channel and its existing message preserved; general moved into THE GROVE.
- Public categories themed with emoji; public channel topics rewritten.
- Obsolete empty public categories removed.
- Original voice room moved to VOICE GROVE and styled.
- Duplicate unassigned Moderator and Playtester roles removed.
- Five embed onboarding posts added: welcome, rules, start-here, play-bellroot and known-issues.

## Public structure
🌱・START HERE: welcome, rules, announcements, start-here
🌳・THE GROVE: general, introductions, screenshots, lore-discussion
⚔️・ADVENTURERS: play-bellroot, find-a-party, classes-and-builds, game-help
🛠️・DEVELOPMENT: updates, bug-reports, suggestions, known-issues
🔊・VOICE GROVE: 🌿・Grove Voice

## Private category limitation
Multiple restricted categories are surfaced to the bot as '___hidden___' due to Discord 50001 access restrictions. These restricted categories were **not** deleted and must be audited by a server owner in Discord's UI. Attempts to update role permissions or lock private child permissions returned 50001. Do not mistake these for safely empty public categories. A staff category was created and a mod-chat child was created; verify their visibility and access before using them.

## Stability
- community.js is name-normalized and avoids recreating public categories when restarted.
- cleanup.js is an audited, message-preserving cleanup utility. Restricted categories are left untouched.
- welcome-posts.js avoids reposting the same bot embeds by title.
- Bot token remains in Windows local app data and should be rotated due to prior sharing in chat.
