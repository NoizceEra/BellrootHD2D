# Server-held saves, and switching online play on

Status 2026-12-23: built and tested on this machine. Nothing here is switched on or deployed.

## What the server now does

The game runs in the browser, so the server cannot prove how progress was earned.
It holds the account's copy and refuses a save that could not have happened since
that copy (`multiplayer/server/world_save_rules.js`). A patched client can still
earn faster than honest play, within those limits.

| Check | Limit |
|---|---|
| Always | coins + banked coins at most 10,000,000; no negative wealth; at most 100,000 of an item |
| XP gained between saves | 10,000 plus 2,000 a minute |
| Coins gained | 20,000 plus 3,000 a minute |
| Items gained | 500 plus 100 a minute |
| Spending, losing, starting over | always allowed |

`BELLROOT_SAVE_RULES=log` records refusals (reason code only) without refusing.
Start a public test in `log`, read the logs, then use `enforce` (the default).

## Existing browser saves

A character's first upload is accepted as it is (within the "Always" row), so a
player's browser save moves to their account the first time they connect.

- One veteran import per account. Further characters must be new journeys.
- `BELLROOT_SAVE_IMPORT_UNTIL=YYYY-MM-DD` closes the import window.
- An edited browser save can be imported during the window. That cannot be detected.
- The device keeps its copy only when it continues from the server's copy.
  Otherwise the server copy is loaded and the old one is kept as `save.json.replaced`.

## Guest first, email later

The page signs a player in as a Supabase anonymous user. Adding an email keeps the
same user id, so the account, hero and save stay. Needed before real players can use it:

1. Our own email sender (custom SMTP). Supabase's built-in one only mails the
   project's team members. A free plan from an email provider is enough to start.
2. `https://www.bellroot.fun` in Supabase's allowed redirect URLs.
3. Anonymous sign-ins stay enabled (they are today).

## Switching on: order of work

1. Back up the Supabase database and check that the backup restores.
2. Find which database the live world server uses (not verified). It needs the
   tables from `multiplayer/server/schema/`; this Supabase project has only 001-002.
3. Deploy the world server first, with `BELLROOT_REQUIRE_ACCOUNT=1`,
   `BELLROOT_PUBLIC_WORLD_ENABLED=true`, `BELLROOT_ALLOWED_ORIGINS`,
   `NODE_ENV=production` (also turns on safe chat), the sign-in verifier settings,
   the database URL and `BELLROOT_SAVE_RULES=log`.
4. Test two devices against it, including an old browser save and an email upgrade.
5. In `web/playtest.html` set `soloQA` to `false`, and restore search indexing
   (`robots`) if wanted. Release the web build.
6. After a few days of clean logs, set `BELLROOT_SAVE_RULES=enforce`.

To back out: set `soloQA` to `true` again. Browser saves stay on the device.

Known limits of the free hosting: the server sleeps when idle and takes up to a
minute to wake, and the older free Render database expires on 6 January 2027.

## Privacy

What is held once online play is on:

| Data | Where | Kept |
|---|---|---|
| Account id; email only if the player adds one | Supabase sign-in | until deleted |
| Hero name and handle, save file (includes the chosen name) | database | until deleted |
| Friends, blocks, mutes, mail (up to 280 characters), guilds | database, when those tables exist | until removed |
| Recent chat lines and reports | server memory only | lost on restart |
| IP address and request logs | Render, Vercel, Supabase | per their own policies |
| Sign-in token, settings, a copy of the save | the player's browser | until cleared |

Missing before a public launch:

- A way to delete an account and its data, and to get a copy of it. Neither exists.
- A contact address for those requests.
- A decision on children. The game is for all ages, and asking a child for an
  email can require a parent's consent (COPPA in the US, GDPR-K in the EU).
  The simplest safe choice is guest play for everyone and an email step that asks
  the player to confirm they are 13 or older. Get proper advice; this is not legal advice.

### Notice text (PROPOSED)

> **Your Bellroot account**
> When you play online, Bellroot keeps a guest account, your adventurer's name and
> your progress so you can carry on later. Other players can see your adventurer's
> name, what you do in the shared world and what you say to them. We keep your
> email only if you choose to add one, and only to let you back into your account.
> We do not sell your information or show ads. Do not use your real name or share
> personal details in chat. To see or delete your data, write to [CONTACT ADDRESS].
> Under 13? Play as a guest and ask a grown-up before adding an email.

The "no ads, no selling" sentence needs the owner's confirmation, and the contact
address must be filled in before this is shown.
