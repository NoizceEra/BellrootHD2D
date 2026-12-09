# M30.6 — Release acceptance gate
December 8, 2026

## Required evidence
- Full backend regression, focused regional suite, Godot regional HUD smoke, Web release export, shared entry check.
- Git main exact release commit, Vercel release.json exact commit, Render live deployment exact commit.
- Public health, origin allowlist, homepage and entry, shared client endpoint, two-peer presence.
- New public protocol smoke: node tools/m30_live_region_qa.js (temporary guests only, no attacks or durable accounts).
- Production two-browser visual journey/combat and physical mobile checks, and database backup/restore verification remain separate open gates unless independently observed.

## Local release candidate
- Final full backend regression: 117/117 passed, zero failures. Initial legacy timing-sensitive test failed; after bounded snapshot-confirmed retries, the entire suite passed. Godot regional UI smoke and release export passed, as did the Web shared entry check.

## Initial preflight
- Public SW07 audit 6/7; expected M30.3 SHA did not match frontend at time of check. Render had autoDeploy disabled and live pre-M30 commit 0aa004a.
- Do not mark M30 fully production-certified solely from Git push or local Web export. Exact deployed versions and protocol smoke required.
