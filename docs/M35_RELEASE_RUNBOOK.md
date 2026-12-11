# M35 public-alpha release runbook

Status: HOLD until all production gates pass. Local engineering acceptance is not production approval.

## 1. Recovery before mutation
- Obtain the project's current PostgreSQL connection details and trusted CA through the Supabase dashboard. Do not send credentials in chat or commit them.
- Use PostgreSQL client 17 or newer and GPG in a trusted local terminal. Run `bash tools/m35_production_backup.sh` interactively. This creates an encrypted logical archive and checksum and checks the table-of-contents for character, save, and auth user data. It has not been executed against production.
- Keep a separately secured copy and test decryption and restoration in a compatible isolated Supabase staging/recovery environment. Check application and auth row counts, ownership, foreign keys, RLS, and a real test-account login/save. Preserve provider configuration, auth settings, storage objects if used, and secrets separately. An archive catalog check alone is not a restore test.
- Record date, archive hash, restore result, recovery owner and rollback window in a restricted operations record; never put private player data in Git.
- Do not restore over production merely to test recovery.

## 2. Migration and deployment
- Current read-only production metadata preflight (2026-12-10): PostgreSQL 17, nine public tables secured by RLS, restricted bellroot_server role (no BYPASSRLS), existing server_all policies. New social/economy/housing tables absent. Migration 006 supplies the eleven new tables with explicit server-only policies and grants, removes browser grants inherited from Supabase defaults, and does not elevate the server role.
- BLOCKER: production bellroot_schema_migrations records 001_world_foundation.sql SHA-256 63ff1b7f3c051218b4622e2522ac55037b073d340b68064ba0c7513cad010951; repository file SHA-256 869cdf52f1ad3e4ce2330a231f95e5cc49618a7fa251f7246fead77bcc97958d. The historical Git blob at 8cefe1e34ce5f13cd99094bfd4aaa0dac7ed3df0 reproduces the stored SHA exactly with CRLF line endings. The reviewed migrator recognizes only this exact pair of digests for 001, preserving the ledger and rejecting edited SQL. Live schema comparison, 002 reconciliation and recovery signoff remain required. 002 character_saves exists but is absent from the custom ledger. The read-only catalog check confirmed its exact four columns/defaults/non-null constraints, primary key, cascading foreign key and both check constraints. The existing server_all policy is correct, but anon and authenticated still have broad table grants including TRUNCATE (not controlled by row-level policies). Staged 007 verifies schema and policy shape, revokes these privileges, and preserves restricted server access; apply only after recovery sign-off. Reconcile 002 using the existing transactional migrator, not an ad hoc ledger update. Do not bypass checksum enforcement or rewrite history.
- Rehearsal: bash tools/m35_recovery_rehearsal.sh in Ubuntu WSL (PostgreSQL 16). Fresh local private Unix-socket cluster, synthetic records and stub auth table, encrypted AES256 dump and isolated restore, preservation of saves/inventory/quests, migrations 003-007, all twelve RLS/grant checks and real restricted role writes/browser denials passed, including character_saves TRUNCATE denial and rollback on unexpected policy/schema drift. Temporary cluster, key and synthetic archive removed. This is not a production backup or Supabase Auth recovery test. Production requires PostgreSQL client 17+ and owner-entered credentials and encryption passphrase in trusted local terminal. Cloud branch requires explicit billing approval and contains no production data by default.
- Schedule a quiet window; capture current Vercel deployment and Render deployment IDs and exact Git SHA. Validate existing schemas and migration ledger.
- After recovery sign-off and migration-ledger reconciliation, apply 003_social_guilds.sql, 004_economy.sql, 005_housing.sql, 006_server_access.sql and 007_character_save_access.sql in order, using a transaction and the existing migration ledger conventions. Verify expected tables and RLS on every exposed application table; verify policies, grants and cross-account denial. Never expose privileged keys to browser code.
- Keep additive schemas if reverting application code; investigate unexpected data changes before any destructive rollback.
- Deploy the same reviewed commit to Render and Vercel. Render auto-deploy is disabled as of the audit. Set an initial conservative 30-player production cap, then tune only after hosted tests. Use the existing secure environment configuration and a dedicated secret for authenticated metrics; never log secrets.
- Run `node tools/m35_release_audit.js --expected=<full-commit-sha>` (check tool usage for options). Require exact frontend/backend identity and all four regional capabilities, including Willowmere and negotiated Chorling authority. Check server logs and metrics.

## 3. Production smoke and go/no-go
- With authorized test accounts: login, create/select, save/reconnect, travel, nearby movement, guild/friend/block, crafting/equipment/trade, private expedition and reward replay rejection.
- Complete actual iOS Safari and Android Chrome touch/portrait/landscape checks, including entry, field notes and travel. Desktop local browser and emulated mobile are not substitutes.
- Run gradual authorized hosted load checks at the initial cap; monitor latency, disconnects, CPU/memory, position writes, RLS errors and receipt integrity. Target p99 below 50 ms under agreed workload; stop on data loss, cross-account disclosure, uncontrolled queues or sustained overload.
- Have a staffed feedback/incident channel and escalation owner. Session reports are not a durable moderation queue; do not represent them as one.
- Proceed to limited public alpha only after the recovery, migration, deployment, smoke, device, and load gates are signed off. Expand gradually; current free-tier hosting is not certified for the 120-client local result.

## 4. Rollback
- Freeze further rollout and record symptoms, affected release and timestamps.
- Revert frontend and backend to the recorded compatible deployments, recheck health and auth; retain additive tables unless a reviewed recovery plan requires otherwise.
- For data corruption, suspend mutations, preserve evidence, and follow the verified recovery plan with the project owner. Reconcile writes since backup before restoring. Do not automatically drop tables or restore a stale dump.
- Resume only after verification and incident sign-off.
