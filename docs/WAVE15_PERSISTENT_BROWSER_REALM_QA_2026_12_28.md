# Wave 15: persistent Chimecross actual browser acceptance

Scope: isolated development/QA only. Bellroot's public Web release retains its
solo preview default and blank endpoint. No hosted authentication, database,
payment, hosting, production deployment, original account or save was touched.

## Frozen runtime and test artifact

- Integration base #840: `d7f8bdcc78beebdb6edb473a1fd4344243bb63e4`.
- A3 v2 exact eight-runtime-file patch SHA-256:
  `cf062721f912c45bd45581b59926e92506338d77c07e8396c201a6bbf8c90e1c`.
  A3 subsequently reported unchanged runtime bytes, with tests/docs only to follow.
- Actual pinned Godot 4.7.2 Web build with original art/source assets. Independently
  applied the patch and built on the local isolated full checkout; exit 0.
  The source overlay was not committed in the build checkout, so the local
  release identity file refers to the base; patch hash and PCK identify the
  tested runtime, not a public commit or deployment.
- Exported boot PCK SHA-256:
  `e21d8457fbceb6b1d2a45a14848fc9b6373020ed8915fdc95ea8ab0f499d1629`.
  Web WASM original SHA `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`.
  Original public shell SHA `98b5c2397b94876aaff88f55ac4377c8052455acc4019a63948170ad572a5fc4`;
  verified `soloQA = true`, only the isolated served copy receives the explicitly
  opted-in local candidate arguments. No rewrite of the public source.
- Temporary PostgreSQL 16 cluster bound only to 127.0.0.1:55492, explicit
  fixture marker before migrations; runtime account is the restricted
  `bellroot_server` role. All 16 exact canonical migrations applied/verified;
  real /ready returned 200 persistent_realm_v1. No real user rows.
- Synthetic RS256 OIDC tokens issued separately for the two isolated browser
  contexts via fixture sign-in; only the normal client bridge and actual game
  networking consumed them, no raw tokens recorded. WebSocket proxy introduces
  80 ms per direction without changing packet content. All off-origin requests
  and socket attempts are blocked; no hosted path attempted.

## Actual Web result (17/17, exit 0)

Final raw redacted receipt SHA-256:
`181a1dd49d730826854a596a8fe3573235c128c2f38f4e3d9fb8c99a915795f3`.
Independent offline receipt reclassification 10/10 (including proof **both**
characters reselected their same persisted identities and position/XP/currency
after reconnect). It is not simply a simulated protocol test.

Two actual exported browser clients clicked the landing, title, in-canvas
calling and character selection; independently signed joins advertised
persistent_realm_v1 + input_v1 and no guest token. The first context contained
a deliberately altered exact historical fixture in its isolated IndexedDB
at the observed native save path, level 20, XP 1740, 946217 local coins. Its
1384-byte archive remained identical during admission and after reconnect,
SHA-256 `048095605cfb73aa75ae2c2a604874f74b0cd8583a52df6749364c2e3b0cdd07`.
Actual server-created character was level 1, XP 0, coins 0, not the local
archive. Local Continue was absent and the title warned the archive would
stay on-device. Neither client sent save_get/save_put/save_peek packets.
No legacy save blob was stored.

Both authenticated characters appeared in each other's real HUD (1 nearby and
the other's name) and actual presence packets. Actual E-key interactions from
the two user-entry game canvases completed the Chimecross Harmony Bell:
server sent one verified nonduplicate reward of XP 12 / coins 3 to each;
actual PostgreSQL mutation_receipts increased by exactly 2. Both character
rows contained these earned values. Actual D-key movement produced authoritative
input/position_ack and remote batched movement packets; the second character
moved from (0.6, 1.8) to (1.324, 1.8), persisted by the server, and the first
observed movement. Forced fixture WebSocket drop followed by native game
reconnect selected the same immutable character IDs for both; first retained
pos (0.6, 1.8), second rejoined at (1.324, 1.8), both retained XP 12/coins 3.
No extra reward receipt, account substitution, archive overwrite or legacy
transfer. Zero browser page, engine or HTTP errors; no off-origin requests.
Final fixture closed cleanly and marker-scoped PostgreSQL stopped.

## What was not certified

This is isolated Chimecross admission/visibility/movement/reward/rejoin only.
No actual hosted authentication or hosted schema/data migration, full Saga
online quest/economy parity, party UI or broader region interoperability,
physical phone, global FPS, production latency, load/concurrency or 35 MB
download budget claim. The local preview remains available independently.

Earlier baseline real exported Wave14 browser entered local Chimecross and
created its real standalone archive, but its existing Web activation guard
requires WSS and refused plain loopback WS before any socket. Zero DB characters,
legacy blobs or receipts. This was a transport-guard observation, not a signed
backend rejection. The Wave14 protocol harness already independently tested
missing persistent mode against the real server.

Real browser boot attempts and limits were retained. Two same-process software
Chromium contexts had second engine boot timeouts at 120 s and 240 s (even DPR
0.5); each first actual login independently passed signed selection and
archive/wealth protection. Final functional run used two separate Chromium
processes, CSS viewport 1280x720, DPR 0.5 (640x360 actual rendered screenshot),
with first page temporarily frozen using browser lifecycle while second WASM
booted, then resumed before the two-player visibility, reward, movement and
reconnect checks. Measured software-rendered boot was 22.44 s and 53.715 s.
Do not confuse this with a frame-rate or actual-device certification.

## Reproduce with the guarded fixture

1. On a separate checkout of exact runtime, build actual Web export:
   `python tools/build_web.py`. Preserve public soloQA=true, do not configure
   a real service. Confirm pinned Godot 4.7.2.
2. On a local PostgreSQL 16 host/WSL, run
   `BELLROOT_PERSISTENT_REALM_QA=1 sh tools/online_test/realmqa_browser_pg_fixture.sh start`.
   Refuses any existing cluster path or occupied 55492; never deletes a DB.
   If the marker-owned previous fixture exists, inspect/restart it intentionally.
   Use canonical migration bytes (on Windows verify git blob LF, not arbitrary
   CRLF). Test rejects ambient hosted DB URLs and hosted env.
3. Install local pinned server lockfile dependencies (npm ci), Python
   Playwright and an installed Chromium/Edge. Set BELLROOT_PERSISTENT_REALM_QA=1.
   Run:
   ```
   python tools/online_test/persistent_realm_browser_qa.py --web <actual Web export> --variant candidate --out <new isolated QA directory> --delay 80 --render-scale 0.5 --separate-processes --freeze-first --boot-timeout 150 --budget 90
   python tools/online_test/verify_persistent_browser_receipt.py <QA directory>/report.json
   ```
   The candidate host only injects explicit loopback args into the served test
   copy; the signed token is local to context and never printed. The fixture
   seeds only the synthetic local archive from the tracked M25 fixture; this
   is adversarial test data, not a migration.
4. Stop the marker-owned cluster explicitly with the same opt-in and
   `realmqa_browser_pg_fixture.sh stop`. Keep report and test DB as isolated
   evidence; no actual data or deployment change.

Lightweight host guard and shell contract 9/9, node parse and Python compile
pass; no broad host/browser privilege changes.
