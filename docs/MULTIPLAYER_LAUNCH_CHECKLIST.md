# Bellroot multiplayer prototype review and launch checklist

This is a **prototype-readiness** checklist, not a production launch checklist. A checked prototype item must never be presented as evidence that Bellroot game physics, combat, character progression, inventory, saves, or economy are replicated. Current remote players and enemies are display markers driven by a separate abstract arena and fixed marker-HP encounter.

## 1. Exact local verification commands

Run from PowerShell. Use Godot **4.7.2 stable console**. Set `$Godot` to the real executable on the test machine; the command deliberately fails rather than silently using another version.

```powershell
$Repo = (Resolve-Path '.').Path
$Godot = 'D:\path\to\Godot_v4.7.2-stable_win64_console.exe'
if (-not (Test-Path -LiteralPath $Godot)) { throw "Set `$Godot to the installed Godot 4.7.2 console executable" }
Set-Location -LiteralPath $Repo
& $Godot --version
git branch --show-current
git status --short
```

Expected branch: `feature/multiplayer-foundation` (or an isolated QA branch with the same content). Confirm the Godot output starts with `4.7.2` and do not continue from another checkout.

### Deterministic Node install and server tests

```powershell
Push-Location -LiteralPath "$Repo\multiplayer\server"
npm ci
npm test
Pop-Location
```

Expected: four Node tests pass, including independent room-server isolation and malformed-message rate limiting. This covers health, room isolation, bounded direction-based marker movement, encounter phases, disconnect cleanup, selected invalid join/input cases, and a restartable encounter. It is not a load, authentication, origin, fuzz, persistence, reconnect, or real-game simulation test.

### Offline Godot regression suite

```powershell
Set-Location -LiteralPath $Repo
& $Godot --headless --path $Repo -- --selftest
if ($LASTEXITCODE -ne 0) { throw "Godot selftest failed with exit code $LASTEXITCODE" }
```

Required result: the suite reports `0 failures`. No networking should start during this command.

### Godot-to-Node protocol handshake

```powershell
$ServerDir = "$Repo\multiplayer\server"
$Server = Start-Process -FilePath 'node.exe' -ArgumentList 'index.js' -WorkingDirectory $ServerDir -WindowStyle Hidden -PassThru
$Health = $null
try {
    $Deadline = (Get-Date).AddSeconds(15)
    do {
        try {
            $Health = Invoke-RestMethod -Uri 'http://127.0.0.1:3000/health' -TimeoutSec 1
            if ($Health.status -eq 'ok') { break }
        } catch {}
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $Deadline)
    if ($null -eq $Health -or $Health.status -ne 'ok') { throw 'Local multiplayer server did not become healthy' }

    Set-Location -LiteralPath $Repo
    & $Godot --headless --path $Repo --script res://tools/network_smoke.gd
    if ($LASTEXITCODE -ne 0) { throw "Godot network smoke failed with exit code $LASTEXITCODE" }
} finally {
    if ($null -ne $Server -and -not $Server.HasExited) { Stop-Process -Id $Server.Id }
}
```

Required output includes `NETWORK_SMOKE_PASS`. This proves a local WebSocket join/welcome/snapshot handshake only.

### Interactive two-client marker check

Start the server:

```powershell
Push-Location -LiteralPath "$Repo\multiplayer\server"
npm start
```

In two other PowerShell windows, run this same command:

```powershell
& $Godot --path $Repo
```

On both clients choose a character and press F8. Verify each shows the other as a colored non-colliding marker. Press F7 to start/advance the marker encounter and F6 to attack the nearest marker echo when its server-side abstract position is in range. Disconnect one client and verify its marker disappears. Stop the server and verify normal offline play remains usable.

Record the exact commit, OS, Node/npm versions, Godot version, pass/fail output, and any console errors. Do not record credentials or session tokens.

## 2. Required prototype assertions

- [ ] Offline is the default; startup and `--selftest` make no connection.
- [ ] Two clients in one room see marker snapshots.
- [ ] A separate room remains isolated.
- [ ] Client-provided coordinates are ignored; direction is normalized and marker position remains inside the abstract bounds.
- [ ] Malformed joins/inputs and stale movement sequences are rejected.
- [ ] Room capacity and disconnect cleanup behave as documented.
- [ ] Wave advance is rejected before marker enemy HP reaches zero.
- [ ] Restarting the process visibly loses all rooms; no persistence is claimed.
- [ ] UI/build labels say `experimental prototype`, `no persistent rewards`, and `production saves are not connected`.
- [ ] Test notes explicitly say remote movement/enemies are markers, not replicated game physics, AI, combat, or character progression.

## 3. Render Blueprint review (no deployment authorization)

The repository Blueprint is manual-only source configuration. Reviewing or validating it does not authorize creating a Render service.

- [ ] Validate `render.yaml` against the current Render Blueprint schema or Render CLI.
- [ ] Confirm `rootDir`, lockfile, `npm ci --omit=dev`, `npm start`, `/health`, and `autoDeployTrigger: off` are still accepted.
- [ ] Pin/review the intended Git branch and region.
- [ ] Select and approve the compute plan and expected monthly/bandwidth cost; do not rely on an omitted plan.
- [ ] Keep exactly one instance for this in-memory prototype.
- [x] Confirm production clients use `wss://`; never ship the localhost `ws://` default as an Internet endpoint. (2026-12-18: web client bakes `wss://bellroot-coop-alpha.onrender.com/world` as DEFAULT_WORLD_URL in scripts/world_presence.gd; native stays opt-in, `--world-url=off` opts out.)
- [x] Decide whether a public `onrender.com` subdomain is acceptable and document access restrictions. (Owner 2026-12-18: always-on multiplayer on bellroot.fun via the free Render service for now; optional api.bellroot.fun CNAME later, paid/scale only after consistent players. Free tier sleeps — cold start on first connect, client reconnects with capped backoff.)
- [ ] Add ping/pong liveness, idle cleanup, graceful deploy drain, and client reconnect with exponential backoff/jitter before any external trial. (Client reconnect: persistent exponential backoff capped 60s landed 2026-12-18; ping/pong + drain still open.)
- [ ] Verify SIGTERM behavior and demonstrate that deploy/restart data loss is acceptable for the trial.
- [ ] Establish safe structured logs, metrics, alerts, connection/room/message counters, and an incident/rollback owner.
- [ ] Run load/soak and packet-loss/latency tests against the approved plan without production data.
- [ ] Confirm no secrets are stored in the Blueprint, repository, client, health response, or logs.

**Stop condition:** do not apply the Blueprint if cost, ownership, access policy, rate limits, monitoring, or rollback is unresolved. Do not scale beyond one instance until shared matchmaking/room ownership and recovery are implemented and tested.

## 4. Security and abuse blockers for any public endpoint

- [ ] Short-lived authenticated join ticket bound to account, character, room, environment, and expiry.
- [ ] Server-side authorization for every state-changing message; display names and room IDs are not identity or secrets.
- [ ] Explicit Origin/host policy where relevant plus signed authentication for native clients.
- [ ] Per-IP, per-account, per-connection, and per-message-class quotas with burst handling and connection caps.
- [ ] Versioned schema validation, unknown-message rejection, fuzz/property tests, and safe error responses.
- [ ] Ping/pong, idle timeout, reconnect/resume limits, replay protection, and idempotency rules.
- [ ] Server-owned real collision/combat/AI and all durable progression/reward decisions.
- [ ] Transactional persistence, migrations, backups, restore drill, audit trail, and rollback plan before saves/economy connect.
- [ ] Reporting, blocking, moderation, ban/evasion policy, privacy/retention/deletion review.
- [ ] Dependency, license, vulnerability, branch protection, CI, artifact provenance, and secret-rotation review.
- [ ] Adversarial, load, soak, restart, deploy, multi-instance, and recovery evidence reviewed by an owner independent of implementation.

Any unchecked item above blocks a public production claim. Basic payload bounds, validation, and the current per-connection counter are defense-in-depth for a private prototype, not a complete security boundary.

## 5. Colyseus decision gate

Do not treat a framework migration as a security or authority milestone by itself.

- [ ] Write the server-authoritative Bellroot gameplay slice and persistence/auth boundary before choosing transport/room tooling.
- [ ] Time-box a separate-branch Colyseus spike; do not rewrite this prototype in place.
- [ ] Pin and license-review the Godot SDK and verify its current beta/breaking-change status.
- [ ] Build and connect Godot 4.7.2 desktop and Web exports; Web must be tested with extension support enabled.
- [ ] Test room isolation, reconnect through process replacement, schema compatibility, malformed input, rate limits, and teardown.
- [ ] Confirm headless CI can install/build the native extension on every intended platform.
- [ ] Compare raw `ws` and Colyseus using measured bandwidth, CPU/memory, code/complexity, upgrade risk, testability, observability, and operator burden.
- [ ] Record a go/no-go decision with rollback cost and an SDK/framework upgrade owner.

Adopt Colyseus only when the spike lowers total delivery risk. Regardless of choice, Bellroot must still implement its real trusted physics/collision, combat, enemy AI, progression, inventory, persistence, authorization, and abuse controls.

## 6. Evidence language

Use only claims matched to evidence:

- `npm test passed`: the small Node protocol cases in `test/server.test.js` passed.
- `Godot selftest passed`: offline automated regressions reported zero failures.
- `network smoke passed`: one local Godot process joined and received welcome/snapshot messages.
- `two-client marker check passed`: two local clients displayed each other's abstract server markers.
- `Blueprint validated`: current Render schema accepted the YAML; no service or runtime behavior is implied.

Never convert those into "multiplayer works," "server-authoritative Bellroot," "production-ready," "secure," "persistent," or "MMO-ready." Production approval requires every applicable security, simulation, operations, data, cost, and recovery gate above plus independent evidence.
