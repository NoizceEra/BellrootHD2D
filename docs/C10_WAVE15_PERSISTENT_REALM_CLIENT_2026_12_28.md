# Wave 15 A3 — explicit persistent Chimecross client candidate

Status: isolated candidate, not a public release approval. Base #840
`d7f8bdcc78beebdb6edb473a1fd4344243bb63e4`; existing public build remains
`soloQA = true` and `world_endpoint = ""`. Read the Wave 14 C10 integrated
receipt before changing the server or database.

## Narrow mode contract

- An explicit command line `--realm-mode=persistent_realm_v1` selects realm
  handling, even when accompanying configuration is invalid. Invalid mode and
  endpoint stop rather than becoming local/guest play.
- Candidate endpoint must be `ws://127.0.0.1:PORT/world` or
  `ws://localhost:PORT/world`. A web document must itself be localhost or
  127.0.0.1. There is no production endpoint fallback. This intentionally
  creates no real authentication provider, hosted token flow or live account.
- Native testing may use `--world-token=fixture-native-token`; browser QA can
  supply a synthetic signed in-memory token through the existing
  `window.bellrootAuthToken()` bridge in a disposable local exported HTML
  copy. Never put an actual user token in command arguments, a committed
  file, client log, URL fragment or public build. No public query switch.
- Join contains exact realm mode, signed token, Chimecross, input movement
  protocol, desired typed character name and calling. It contains neither
  guest session nor local inventory, companion, appearance, position or save.
- Reject legacy/guest/incompatible welcome. New account may create its typed
  named character; existing account must select the typed name. On reconnect,
  exact admitted account and selected character are pinned for the session;
  any substitution or unavailable selection locks the candidate.
- Movement does not start until verified account progression arrives. A
  disconnect pauses movement and server actions; reconnect does not perform
  local or guest fallback. Existing connection pill distinguishes account
  realm connected, authorizing/paused and locked.
- No server `save_peek`, `save_get`, `save_put`, guest-session read/write or
  local save loading/writing; local Continue and local Save/Replace actions do
  not exist in this mode. Existing local saves remain accessible only through
  the unchanged normal preview/standalone launch. No auto-migration.
- In this candidate, local story scripts, monsters, loot, gear/quest UI and
  local quick actions are not persistent realm actions. The existing shared
  Sentinel skill path, Harmony Bell, movement, party and chat remain the
  intended server-scoped slices. The visible local hero starter art is not
  authoritative equipment. Level, XP, Chimes derive from a verified server
  progression packet, not local grants.
- Unsupported systems (expanded regions, local story in shared realm,
  trading/commission/market, server-backed gear/character wardrobe and full
  account inventory UI) remain separate work, not silently enabled.

## QA and release boundaries

The two focused native scripts instantiate the actual main scene. The
guard test exercises refused configuration, invalid endpoints/welcome and
identity binding, valid veteran archive isolation, movement lock, and
legacy reward/save rejection. The socket test uses a loopback Godot WebSocket
fixture to verify real join/selection, movement packets, reconnect and
wrong-account refusal, preserving archive bytes. This is a protocol fixture,
not real signed database/browser authentication. Independent A4 must test
actual exported browser clients with disposable PG and signed synthetic
tokens, latency, reward and rejoin. Real device frame rate, actual hosted
realm/schema and storage/auth privacy/recovery remain release gates.

The default native/web preview and Saga files stay byte-identical and
unchanged. Do not promote main/production from this candidate.

## Exact A3 source acceptance

Tested executable source commit `67da1a8fc54f7120edbd51fdba2e8d9e92dbff94`,
tree `a463989511f5a8ca509e5f0c4ccd8bf220a4d5ea`. Runtime-only patch SHA256
`cf062721f912c45bd45581b59926e92506338d77c07e8396c201a6bbf8c90e1c`;
all eight runtime files match the v2 transfer sent to A4 exactly. Pinned
Godot 4.7.2.stable.official.ed1daf0bf, isolated source checkout, exact
original assets imported. No source artwork changed or importer sidecar
staged. All three tests executed actual main game scene/entrypoint:

| Gate | Result | Raw log SHA256 |
|---|---|---|
| Explicit realm refusal + valid veteran archive isolation | 44/44, exit 0, zero diagnostics | 4283509b1f1c55ea5698110a17f915d1db8f76c06f7eb6367994a92da8f0cf8a |
| Actual native local WebSocket fixture | 20/20, exit 0, zero diagnostics | b47b9c45934dd5e294c2ed77da7ca733417ce1b09e8aae6c13dd158c672e1e17 |
| Unchanged default native solo selftest | 737/737, exit 0, zero diagnostics | a8497a22ed98b4e77eabad75463cc776fc1d59de88d12e4066ff9fda331e1e6e |

The solo selftest log matches the prior integrated Wave 14 receipt exactly.
The socket fixture exercised three actual joins, two exact character
selections, three movement inputs, verified ledger and server calling
rendering (not archive state); connection loss paused movement, the same
account/character rejoined, and the third deliberately conflicting account
welcome was refused. Byte-identical valid veteran local archive and no
legacy save packets/sidecars. The server fixture is not a signed identity
provider or PostgreSQL: those are the independent A4 gates. Public
configuration, account infrastructure, main, production, original art and
saved player files remain untouched.
