# Bellroot Studio — PRF-2 local workbench

## Open Studio
Double-click tools/studio/launch.cmd from the BellrootHD2D folder, then open http://127.0.0.1:4177 on the Windows computer. Keep the terminal open. Or run node tools/studio/server.js from the repository root. Node 20+; no extra frontend packages. Use one editor session at a time. Never expose the loopback port via a tunnel, proxy or public deployment.

## RPG Maker-inspired database
- Left navigation: overview, materials, weapons, armour, callings, crafting, creatures, regions/events, gathering sites, quests, player database, release/operations.
- Searchable record list and property inspector. Preview the original creature/hero pixel art. Add draft records, change names/prices/rewards/behaviors, retire gear or disable creatures.
- Save draft validates and writes only build/studio-draft.json (ignored). Review & apply shows the exact candidate revision and changed record IDs, then requires an explicit local confirmation. The CLI applies registry, append-only identity ledger and generated Godot sprite list. Stale drafts and invalid dependencies fail closed.
- No destructive persistent-ID deletion. Retired equipment remains owned and usable. Existing required kit/reward IDs, geometry and calling contracts are protected. New quest triggers and maps need engine work; new records do not automatically create game mechanics.
- Studio shares the PRF-1 validator, not a second authoritative catalog. Applied changes require tests, Git review and existing release runbook before deployment.

## Player database / live operations
The local dashboard opens the real Supabase dashboard and can display read-only PostgreSQL schema metadata/estimated row counts. It shows the last inspected schema snapshot if present in build/studio-db-snapshot.json; that file is not tracked and is clearly not a live connection.
To connect live, the owner must configure a dedicated restricted database login in a trusted local terminal via BELLROOT_STUDIO_READONLY_DB before launch. Use a restricted role with no write, DDL or auth-table privileges. Do not use the production owner, service-role key or public client. Remote TLS certificate verification is required; BELLROOT_STUDIO_DB_CA may point to the trusted CA file if needed. No secret is sent to the browser or saved by Studio. The fixed schema catalog query runs in BEGIN READ ONLY with short timeouts. No arbitrary SQL, personal records, player mutations, schema migrations or backup operations are exposed.
Release & operations can check fixed public frontend manifest and backend health URLs, and link to GitHub, Vercel, Render and Supabase. These checks are not deployment or launch certification. Production recovery gates remain unchanged.

## Security and scope
Local loopback binding, exact Host and Origin checks, per-process session token, bounded JSON requests, CSP and fixed sprite paths. The operating-system user controls access; this is not a multi-user authentication system. Do not publish the Studio app or its API. Use no production secrets in browser or Git.

## Tests
- node --test tools/studio/test.js: isolated temp copy; missing token/cross-origin denial, path validation, draft/save/retire/disable/confirmed apply, stale draft rejection, reset, real source unchanged.
- Browser smoke: start server with BELLROOT_STUDIO_PORT=4178 and BELLROOT_STUDIO_DRAFT=studio-browser-qa.json, then python tools/studio/smoke.py. Requires Playwright and Edge; no production writes. Screenshots in build/qa/studio.
- npm run content:check and npm test in multiplayer/server; native/Web checks for actual game changes.

## Next slices
Visual ingredients/objective editing, dependency graph, asset browser, actual map/event placement editor, solo skill/talent registry integration, controlled player support and incident dashboard with audited authorization, staging promotion. Do not merge multiplayer data and offline effects indiscriminately. Dedicated read-only production login and full device/hosted release verification remain pending.

## Acceptance evidence
PRF-1 full server regression: 150/150, native campaign selftest zero failures and Web export completed. PRF-2 isolated Studio API/apply test passed, including cross-origin/token denial and stale draft rejection; actual Edge browser smoke passed (draft persistence, review, sprite preview, database fallback and reset). Read-only production schema inspection found seven expected foundation/save tables with RLS enabled; social and economy tables were not present in the queried set. Snapshot counts are PostgreSQL estimates, not exact active player counts. Live direct Studio database connection is not yet configured or certified. No actual content change or production deployment performed.
