# M29 — Connected World & Production Readiness

Date: December 8, 2026. Status: implemented foundation; production protocol acceptance passed; full browser/device and operational certification OPEN.

## Integrated mainline
- Fast-forwarded canonical main to b0d873bdcac854ab14135b176af0633e5ac67919 (19 commits); preserved unrelated local asset import changes.
- Integrated guest-first entry, anonymous Supabase authentication, email account linking, title/calling/HUD polish, cloud saves, Cloudgrove movement/collision and map rejoin fixes, and server-verified journey rewards.
- Website release.json returned b0d873bdcac854ab14135b176af0633e5ac67919.
- Render bellroot-coop-alpha live deployment dep-dcc59k7lk1mc738msp8g runs 0aa004a1a3862721a9f52b26341fcc5ff655db45. Git diff for multiplayer/server between the two revisions is empty. No unnecessary production restart.

## Verified December 8
- 96/96 serial backend tests passed, including account ownership, ES256, cloud-save validation/revisions, region persistence, instance isolation, and shared rewards.
- Static web entry smoke passed.
- Public M28 Harmony Bell: two independent signed guests cooperated and each received 12 XP / 3 Bells.
- Production audit 7/7: health, homepage, game entry, endpoint, origin denial, two-peer presence, and exact frontend SHA.
- Live authenticated QA: anonymous Supabase signup, OIDC account verification, owned character create/select, cloud save revision 1, disconnect/reconnect, and exact save recovery passed. Dedicated test character QA29_mxfd8hld is isolated from real players; cleanup is not automatic.

## Reproducible checks
- node tools/sw07_release_audit.js --expected=<published-full-sha> --json=build/qa/m29/release_audit.json
- node tools/m29_account_qa.js --allow-qa-account (creates one dedicated production QA account/character; not scheduled)
- python tools/m29_two_browser_qa.py (creates two isolated QA journeys; records sanitized events and screenshots)
- npm test --prefix multiplayer/server
- Never publish session tokens or raw WebSocket payloads. Browser screenshots and QA artifacts remain local.

## Remaining release gates
- Two full Godot Web browser clients with selected persistent characters and mutual avatar visibility; movement/interaction and actual rendering must be observed.
- Actual email-link delivery, recovery, cross-device session continuity and mobile browser input.
- Backup and restore rehearsal, retention/deletion rules, database security review, load testing and operational rollback.
- Shared cloud checkpoints are not a fully authoritative MMO inventory, economy or class progression system.

M29 is not fully certified until these gates pass. M30 should deepen shared combat and authoritative progression after the release gates are stable.
