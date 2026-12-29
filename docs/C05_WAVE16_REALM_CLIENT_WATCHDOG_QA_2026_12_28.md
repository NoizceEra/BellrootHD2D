# C05 Wave 16 — persistent realm client watchdog QA (2026-12-28)

## Exact scope and acceptance boundaries

- Independent client base `08f3689ca75abe70be0aebc624772d28123ca0b3` (Wave 15 integrated draft). Initial six-path candidate `46bba8e0cf8a7355cebe2618686d6475ec09a2c0`, tree `2b549a05a0837bbc60cfa3b34a9f468c5cbb3273`. After interruption, the original patch was recovered from private local evidence (SHA-256 `96eb73c6204a1379baaef324a57d06c079f9a4412b5b041bcd4cc004b3621588`), reapplied to the exact fetched base and independently reproduced that tree (`1d04d695dd47fe6ea57b68c7c6aeac226653fbeb` recovered local commit). Runtime source patch SHA-256 `10bf8b037412b1bc9fffebbdb7d028f78b67165f60d98bb9f92fbd71273a2f28` is unchanged.
- Persistent-only omitted `account_ready` previously left an open authorizing socket indefinitely. A socket that stopped advancing authoritative position ACKs remained marked ready, continued inputs and predicted movement. Default solo/guest compatibility, real account/character association and offline archive remain separate.
- Bound persistent admission to 15 seconds of monotonic wall time; after verified progression, require a valid advancing ACK from the actual sent input sequence within 6 seconds. Missing/duplicate/stale/future/malformed ACKs and repeated progression cannot renew it. Expired state pauses movement, prediction and cast, closes its own generation, visibly marks realm paused/reconnecting, then uses existing bounded reconnect and same bound character. No guest fallback or save-peek/get/put. No server runtime/schema/hosted endpoint change in this client lane.

## Prior frozen native evidence, recovered and reclassified

Pinned Godot 4.7.2. All files below are raw logs from the original native run. Independent hash and PASS-marker inspection recovered them after the prior agent interruption:

| Gate | Actual checks | SHA-256 |
|---|---:|---|
| Frozen previous native QA PCK, stale admission 16s and stale movement 7.5s reproduced | 8/8 | `fa31aff81d73bbc1de53528d744270e9cff5188dab8ddb65f495ca887247c60b` |
| Candidate real native loopback socket watchdog | 27/27 | `d1dccda6c79578327ccc83a64bd6cf705cc0547bf4e5ce94566492464fe9f115` |
| Existing actual realm guards | 44/44 | `4032df4c709daea4b48569b8552646faf001fee16bcde5bd726e95dfe3ea2d36` |
| Existing real native socket fixture | 20/20 | `e07afb2911bd2c204bb93457e5d017ed54f6405c32750574ffd15f9e137e58b7` |
| Default solo full native selftest | 737/737 (0 failures, no engine diagnostics) | `7e597c519d5ecae15f2f7129fe790fbc169e0a29ec509709a036cc7ab8be813e` |

The 27-check actual native fixture observes three joins, two selections, 22 inputs and 30 duplicate cycles. It intentionally omits admission readiness, then delivers valid progressing ACKs, then injects duplicate/future/malformed ACKs and repeated progression, verifies no movement/cast/prediction after expiry and actual recovery of exact account/character/ledger. The archive SHA remains identical.

## Actual signed browser / real PostgreSQL 16 proof

A fresh **official** Web export from exact recovered candidate source ran on pinned 4.7.2 with verified Web template bytes. Export exited 0; `index.pck` 68,162,716 bytes SHA-256 `63a80c34f366d2c39509375ee8dd726e3f79f1850fc3ba8fe05c42bc1c07400c`, `index.wasm` 39,514,754 bytes SHA-256 `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`. Cold import generated local descriptor changes; no art or import changes committed and no exact release asset-parity/native reproducibility claim from this browser lane. Export remains public-preview default soloQA/blank world endpoint. The test host serves a transient loopback-only copy with explicit isolated persistent args and synthetic signed identity. Restricted disposable PostgreSQL 16 (16 exact migrations) reports HTTP 200 with zero character, legacy-save and reward-receipt rows before exercise. No real hosted access or actual credentials.

A first validly signed login with a **six-digit test tag** plus instance index was correctly refused by the existing all-ages name filter as phone-like seven consecutive digits (`invalid_identity`). It had no character, archive-transfer or reward writes and unchanged cloned synthetic archive bytes; a synthetic account record may have been created by identity registration before name validation. Prior report SHA-256 `a429a89e4980ec09502f6b7b92a75f5020f7d2166f88114a2d2634c2f9fe20c8`. This is a fixture-name error, not a demonstrated watchdog failure. Tightened **only the Python test CLI** to max five tag digits, tested rejection before host startup with no receipt directory created, then reran with a validated four-digit fixture tag; no production safety filter changed.

**Corrected run: 19/19 browser checks pass, exit 0; independent raw receipt reclassification 11/11 passes.** One actual Godot Web WASM/PCK instance in an isolated software Chromium browser, 0.5 DPR, 80 ms artificial proxy delay each direction (160 ms RTT). Actual boot 19.719s, no off-origin, page, engine or HTTP errors. This is not a physical device/FPS or concurrent two-player test; Wave 15 has separate two-player evidence.

- Actual signed account realm join/owned selection, initial level 1 / XP 0 / coins 0 despite seeded forged legacy save. Real D-key movement persisted from `(0.6,1.8)` to `(6.158,1.8)`.
- Test proxy toggles ACK blackhole only on the existing socket; it never closes the link or blocks other traffic. Withheld **17** acknowledged position frames. Client itself closed exactly one old generation and initiated exactly one new connection, reauthenticated/reselected the same bound account and character in **9.773 s** (whole tested reconnect, includes backoff/handshake), restored fresh advancing ACK. No extra reward or legacy save was added by the blackhole/reconnect.
- Existing genuine earned XP 12 / coins 0 and one receipt obtained before the blackhole remain after reconnect; position restored. The synthetic forged offline archive (1384 bytes) remains byte-exact before admission, after admission, and after reconnect, SHA-256 `048095605cfb73aa75ae2c2a604874f74b0cd8583a52df6749364c2e3b0cdd07`. No guest/legacy transfer packet.
- Corrected raw report SHA-256 `e84b5631215b73a279a98455a5bcc9eab533078cf2f1012ce036653977873c1a`; independent 11-check verifier output SHA-256 `200ae8f8dfda9bf52266542fb392cc3d3b7a0dcbf248b949760b43c67ec86980`. The synthetic fixture and isolated browser are stopped; raw logs/report/screenshots and rebuilder template/source hashes preserved separately from tracked runtime.

## Remaining gates

Independent signed real PostgreSQL and single-browser ACK-blackhole functionality is proven in a disposable loopback environment only. Hosted authentication, actual public persistent realm deployment, real-device performance, larger-scale concurrency, and Web art/cache release parity are separate gates. No main or production push; user saves, production configuration, original tracked artwork and all unrelated runtime files unchanged. Keep existing preview stable until separate owner approval.
