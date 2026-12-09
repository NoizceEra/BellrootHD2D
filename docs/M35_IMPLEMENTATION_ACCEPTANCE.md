# M35 engineering acceptance

## Scope and status
Engineering release candidate; public alpha HOLD. No production database mutation, credential extraction, paid service change, or manual Render rollout performed.

## Evidence from this development wave
- Production preflight: Vercel M33 b335257291506bcfc04f8f476b89a72646eb11d6; Render M31 298287e7a03c86a939edf91d291cb50415152ec6; Git baseline M34 a4cc63c7a1013d454ff408c20e845a0a75780231. Supabase production missing migrations 003/004. Provider plan is free. Read-only exact-release audit failed closed, as expected.
- Transport: negotiated batched movement with legacy fallback, bounded queues, periodic refresh, rate/backpressure protection, concurrent identity reservation, serialized position saves, heartbeat and ops counters; conservative default production cap of 30.
- Initial sequential local synthetic guest load, 20 seconds each: 30/60/90/120 clients, p99 24.95/28.21/33.37/43.32 ms; zero region leaks. Comparable 90-client individual-packet run p99 109.38 ms vs batched 33.37 ms; 18,329 vs 2,770 messages/s. Local clients and server share host; not hosted capacity certification. Final-code reruns recorded separately below.
- Native campaign regression: 462 assertions passed, zero failures. Field Notes UI smoke passed after adding reachable toggle, portrait collapse and responsive controls.
- Actual desktop exported Web client: two independent browser sessions on isolated TLS host, synthetic auth and test DB. Both booted canvas, selected characters, entered living world, saw each other; remote movement observed; no reported errors. Earlier desktop boot timeout resolved with headed polling. Mobile 390x844 emulated title boot passed; no physical device check.
- Local actual PostgreSQL 16 disposable schema: six integrated journey checkpoints passed: ownership/cloud saves; social consent/guild; crafting/equip/atomic trade; private dungeon and reward; region transfer/reconnect/harvest replay; persistent block. Four concurrent economy cases passed. Synthetic backup/restore passed, verified RLS on ten M32/M33 tables. Isolated database stopped.
- Tools: m35_postgres_journey.js, m35_browser_journey.py, m35_local_browser_host.js, m35_release_audit.js, m35_production_backup.sh, soak_m35.js, m35_hardening.test.js. Evidence generated under build/qa/m35 (ignored local QA outputs).

## Open gates
Actual recoverable encrypted production backup (including auth and separate relevant provider/storage configuration); compatible isolated restore; production social/economy migrations and RLS verification; exact matched deployed source; real production account and physical-device journey; hosted load and incident/feedback operations. Production database is PostgreSQL 17; local PostgreSQL 16 client is insufficient for its dump. See M35_RELEASE_RUNBOOK.md. Never claim public-alpha certification from a local test.

## Final-code checks
- Backend regression: 143/143 passed, zero failures. Godot release Web export and shared-entry validation passed.
- Final 90-client, 30-second batched run: p99 30.05 ms, max 41.09 ms, zero regional leaks, zero dropped movement batches, zero slow-client disconnects.
- Final 120-client, 30-second batched run: p99 31.95 ms, max 64.16 ms, six region instances, zero regional leaks, zero dropped movement batches, zero slow-client disconnects. Both final runs met the p99 gate.
