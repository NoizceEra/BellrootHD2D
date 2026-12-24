# Online test setup: accounts and a shared town

A **test setup on one machine**. Two players create accounts, meet in Chimecross, move, chat and
party up. Nothing hosted is used or changed. The public site behaves exactly as before.

## Run it

Needs: WSL Ubuntu with PostgreSQL 16 (already installed here), Node 20+, `openssl` on PATH (Git Bash
has it), Godot 4.7.2.

```sh
# Git Bash, from the repo root
(cd multiplayer/server && npm ci)

# 1. Web export (writes build/web)
export BELLROOT_GODOT='D:\tmp\bellroot-godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe'
export BELLROOT_QA_SAVE_ROOT='D:\tmp\bellroot-online\qa'
"$BELLROOT_GODOT" --headless --path . --import
python tools/build_web.py
# The import rewrites tracked *.import files; restore them (check you have no edits of your own there).

# 2. Disposable database (inside WSL, whose disk is on D:)
MSYS_NO_PATHCONV=1 wsl -d Ubuntu -- sh /mnt/d/<path-to-repo>/tools/online_test/db.sh start

# 3. Server
BELLROOT_ONLINE_TEST=1 node tools/online_test/server.js
```

Open `https://127.0.0.1:8443`, accept the self-signed certificate warning, **Create account**, then
press **Enter Bellroot**. For the second player use a **different browser or a private window**:
the game's local save is shared by every tab of one browser profile.

In town: the chat dock does world and nearby chat; `/invite Name`, `/accept`, `/leave` run parties.

Stop: Ctrl+C the server, then `... db.sh stop` (`db.sh destroy` deletes all test accounts).

Automated check (needs only steps 2 and `npm ci`): `node tools/online_test/smoke.js`

Native clients can join the same server with `--world-url=ws://127.0.0.1:3000/world
--world-token=<token from POST /local-auth/login>`.

## What was checked (2026-12-22)

- `smoke.js` passes: two accounts, guests and forged tokens refused, each sees the other move, world,
  nearby and party chat, private cloud saves that survive a reconnect.
- Two real browsers (headless Chromium, one per player, local web export): sign-up, into town, each
  sees the other, nearby chat shows on the other screen, `/invite` and `/accept` make a party of two,
  `/friends` answers. Frame rate was 3-4 per second there, so **feel and speed are untested**.
- Server tests: 559 pass, 0 fail (561 tests).
- Not checked: two physical machines, a real network, phones, native clients.

Seen on the way, not fixed:

- The invite popup stayed on screen after `/accept` was typed.
- At 1100x650 the chat text box was not visible behind the hotbar (typing still worked).
- A new account's first join shows "Friends and ignoring need a verified account" although it is
  signed in; it goes away once a character exists.
- "Surprise me" can give two players the same name; the server then refuses the second
  (`handle_taken`) and that hero shows under a numbered name.
- A background tab is throttled and drops to "Reconnecting". Keep both windows visible.
- Restarting the test server signs everyone out; reload the page.

## The real web export with the switch on (checked 2026-12-23)

`tools/online_test/release_web.js` serves `build/web` exported with `soloQA = false`, on
`https://127.0.0.1:8443`, with a local stand-in for Supabase guest sign-in. Steps are at the
top of the script. On Windows set `BELLROOT_GODOT` to the console `godot` binary, or
`build_web.py` downloads the Linux one. The committed page keeps `soloQA = true`.

The title screen asks the server for a returning player's hero (`join` with `save_peek`).
An online release therefore needs the game server updated too; against an older server the
title only says no saved hero was found.

## How the test switch works

- `tools/online_test/server.js` refuses to start without `BELLROOT_ONLINE_TEST=1`, refuses when
  `NODE_ENV=production` or a Render/Vercel/Railway variable is present, only uses a database on this
  machine, and listens on `127.0.0.1` only.
- It changes the served page **in memory**: it passes the game a local `--world-url` and adds a
  sign-in box. `web/playtest.html` and `build/web` are not edited; `soloQA` stays `true`. No query
  string does anything.
- One server option was added, `BELLROOT_REQUIRE_ACCOUNT=1` (off by default): anonymous guests and
  guest resumes are refused with `account_required`.
- The sign-in service is a stand-in for Supabase Auth: username and password (scrypt-hashed), signed
  tokens checked by the server's real token verifier. It is not meant for hosting.

## What already existed (audit, 2026-12-22)

| Area | State |
|---|---|
| Token verification (RS256/ES256 via JWKS), accounts, up to 3 characters each | In the server, on when `BELLROOT_OIDC_*` is set |
| Shared town, server-owned movement for accounts, chat, parties, duels, friends, guilds, mail | In the server and client |
| Parties | Invite, accept, kick, promote, ready check, markers, loot rule, pings. Held in memory |
| Per-character cloud save | In server and client. The client writes the whole save |
| Web account code | Supabase guest + email link in `web/playtest.html`, switched off by `soloQA = true` and empty `SB_URL` |
| Schema | 15 files in `multiplayer/server/schema`, applied by `migrate_world.js`. 006+ need a `bellroot_server` role |
| Hosted Supabase `bellroot` (us-west-1) | Exists, active. 9 tables, 26 accounts, 21 characters, 12 saves, 1 recorded migration. Social, economy and later tables are **not** there |
| Render | `bellroot-coop-alpha` (branch main, free), `bellroot-release-qa` (branch `qa/living-world-release-server-20261213`, free), `bellroot-dev-world-db` (free Postgres, **expires 2027-01-06**) |

Worth checking: from the code, the public web game still tries to join
`wss://bellroot-coop-alpha.onrender.com/world` **as a guest** after character select, because
`world_presence.gd` uses that address on web when none is passed. `soloQA` only switches off web
sign-in. Whether the server accepts it depends on its settings, which were not read.

## Missing for production

Effort is a rough estimate in focused work days. Prices are approximate; check current pricing.

| Item | What is needed | Effort | Cost per month |
|---|---|---|---|
| Sign-in screen | Required account in the real page (username or email + password), token refresh, password reset, a clear "server unavailable" state. The client currently falls back to guest and, after one rejection, stops trying until reload | 2-4 d | - |
| Hosting | Always-on server (free ones sleep after idling). One instance only: rooms, chat and parties are in memory. Default cap in production is 30 players (`BELLROOT_WORLD_MAX_PLAYERS`) | 1 d, plus load test 1-2 d | ~$7+ (Render Starter) |
| Database and backups | Paid database with daily backups and a tested restore (`tools/m35_production_backup.sh`, `m35_recovery_rehearsal.sh` exist). Apply migrations 002-015 after a backup; confirm the server role can read the older tables, which no migration grants | 1-2 d | ~$6 (Render Postgres) or ~$25 (Supabase Pro) |
| Server-authoritative saves | Today a player can edit their save and upload any level or item; the server checks only its shape. Move rewards, inventory and quest steps to server actions | 10-20 d, or accept for a friends-only test | - |
| Browser save migration | A browser's existing local save is adopted by whichever account signs in there first, and a newer cloud save stops sync with only a warning. Needs an explicit "bring this hero into my account?" choice | 2-3 d | - |
| Privacy notice | What is stored (login, email if used, chat reports, play data), how to delete an account, age limit, contact. Plus an account-deletion path | 1-2 d plus owner review | - |
| Abuse protection | Sign-up and sign-in rate limits, name filtering, someone to read chat reports | 1-3 d | - |
| Party system | Exists, with chat commands and a player menu (menu not tested here). Missing: surviving a server restart, shared story scenes if wanted (progress stays each player's own) | 3-5 d | - |

## Hosted test: set up 2026-12-23 (guests only, no database)

- Test page: https://bellroot-online-test.onrender.com (Render static site `bellroot-online-test`, srv-dclpq0uk1f9s738m1qpg, free, auto-deploy off, `robots.txt` blocks search engines).
- Page source: orphan branch `test/online-web-20261223` (c98b0393, built from 4faf6f19), a copy of `build/web` without the teaser video and sitemap, with `index.pck` split into three parts that the Render build joins. `vercel.json` there turns Vercel deployments off.
- Server: `bellroot-release-qa`, commit 4faf6f19, env `BELLROOT_PUBLIC_WORLD_ENABLED=true`, `BELLROOT_ALLOWED_ORIGINS=https://bellroot-online-test.onrender.com`, `BELLROOT_SAFE_CHAT=1`.
- Checked 2026-12-23: `/health` reports 4faf6f19; protocol guests got set phrases, typed chat only after opt-in, a masked rude word, party credit and a refused rude name; two real browsers used the Say button and then typed after `/freechat on`.
- Typed chat stays behind `/freechat on` (agent pick, noted for the owner). It is not age verification.
- The free server sleeps after 15 idle minutes; the first join then takes about a minute.
- Turn it off: suspend the static site, or set `BELLROOT_PUBLIC_WORLD_ENABLED=false` on the server.

## All-ages safety (on the test server, not in production)

- `multiplayer/server/safety_filter.js`: masks rude words and refuses e-mail addresses and phone numbers in chat, mail, party banner and friend notes; refuses unclean player and guild names. The word list is short, English only and PROPOSED.
- Release note: with `NODE_ENV=production`, a server update turns safe chat on, and web clients older than this change have no Say button.
- Safe chat is on when `NODE_ENV=production` (override `BELLROOT_SAFE_CHAT=0|1`): players use set phrases (Say button, `/say`), and see typed lines only after `/freechat on`. That switch is not age verification. Phrases and notices are PROPOSED.
- Mute, block and report existed already. Blocks need an account; guests can mute and report. Reports are kept in memory only, with no screen for reading them.
- LFG notes, away notes and the guild message of the day pass the same filter.

## Party play and story progress

A defeat by one party member counts for nearby party members who have that quest open (same step: both credited). Finished quests and quests not yet accepted do not move. Story flags stay on each player's device. Not covered: story beats that are not defeat quests, and stopping a player from travelling to a later region with a friend.

## Old database: `bellroot-dev-world-db` (checked 2026-12-23, not backed up)

- Free Postgres 18, Oregon. Expires 2027-01-06; Render deletes it 14 days later. Free databases get
  no Render backups.
- No sign of use: its logs from 2026-12-16 show no connection by the application user, only
  Render's own `postgres` checks. `bellroot-coop-alpha` uses Supabase, and `bellroot-release-qa`
  logs no database. Other services' settings were not read. Its contents were not read.
- Backup is blocked: the database's IP allowlist is empty, so nothing outside Render can connect.
  To back it up: add this computer's address under the database's Networking settings, put the
  external connection string in an environment variable (not in chat or git), and run a
  PostgreSQL 18 `pg_dump` (WSL here has version 16, which cannot dump a version 18 server).
