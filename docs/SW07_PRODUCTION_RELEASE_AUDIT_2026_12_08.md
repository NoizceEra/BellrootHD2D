# SW07 — production release audit foundation (December 8, 2026)

## Scope
First non-destructive operational acceptance slice for the shared-world release. This is **not** full SW07 completion. In order not to conflict with ongoing multiplayer tuning, this milestone changes only release-verification tooling and CI; it does not change authoritative gameplay, data schema, account permissions, or production deployment configuration.

## Implemented
- `tools/sw07_release_audit.js`: standalone Node.js production verification, with configurable `--site`, `--server` and `--json`, a machine-readable evidence report, bounded network timeouts, and failing process exit code for failed gates.
- Public backend `/health` status and no-store cache control.
- Public homepage and actual generated Godot custom HTML shell at `/`.
- World-bootstrap argument and exact public `/world` backend target within the published HTML.
- Adversarial cross-origin WebSocket handshake must be denied with HTTP 403.
- Two fresh **non-persistent guest** connections see each other on the authoritative world socket, without writing player progression.
- Public release manifest `/release.json` has a valid Git commit SHA.
- `.github/workflows/sw07-production-smoke.yml`: twice-daily and manually dispatchable release audit; uploads JSON evidence even if a gate fails. No secrets, production restarts, or privileged logins.

## Acceptance evidence
Run from repo root after `npm ci --prefix multiplayer/server`:

```powershell
node tools/sw07_release_audit.js --json=build/qa/sw07/release_audit.json
```

December 8 2026 UTC 18:49:30: **7/7 PASS** against `https://www.bellroot.fun` and `https://bellroot-coop-alpha.onrender.com`; 2 live guest peers acknowledged one another, disallowed origin HTTP 403, and published web release manifest commit `a7a6685d3ad18d5a4848fd67ef85825fa9d5338e`. JSON evidence generated locally under `build/qa/sw07/` (not committed). The first audit attempt had a **test-tool false negative** for `/playtest.html`; Godot exports the configured custom shell as `/index.html`, and the corrected rerun passed.

## Explicitly open gates
- This suite tests WebSocket protocol presence, **not** two real Godot-rendering browsers moving visible avatars, physical mobile WebGL, or accessibility.
- No assertion that the public web SHA equals the Render backend SHA, or equals current `main`. SHA is reported for release-owner review.
- No durable Supabase connection, authenticated account login/rejoin, cloud save transaction, backups, RLS/role audit, or recovery proof.
- Full load/chaos testing, rate-limit metrics, incident handling and rollback rehearsal still pending.
- GitHub scheduled checks only take effect after the workflow is integrated into the default branch; an isolated feature branch does not schedule them.

## Safe release policy
This milestone must remain independent of multiplayer gameplay commits. Merge/test through the ordinary mainline review process; do not infer live gameplay certification from a green protocol smoke.
