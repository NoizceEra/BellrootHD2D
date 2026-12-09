# M32 production activation runbook

This is an additive database release. No existing player records need to be rewritten or deleted. Use the exact reviewed Git main commit; never expose database connection credentials, session tokens or backup contents in logs/chat.

## Before migration
1. Verify recoverable Supabase backup for the Bellroot project, including public player/character/inventory/quest/save/receipt data and the required auth recovery path. A local Git bundle is not a database backup.
2. Confirm restoration in an isolated disposable database, not the live project. Verify table counts, constraints and owner-only read/write behavior. Keep backup files access-restricted and encrypted.
3. Confirm the existing production frontend/backend revisions and release rollback candidates. Do not change paid plan or circumvent deployment quota.

## Activation
1. Apply the reviewed `multiplayer/server/schema/003_social_guilds.sql` transaction to Bellroot's actual database. Do not drop any pre-existing table.
2. Verify all eight social tables exist, RLS is enabled and there are no browser-facing policies:
   `SELECT relname, relrowsecurity FROM pg_class JOIN pg_namespace n ON n.oid=pg_class.relnamespace WHERE n.nspname='public' AND relname LIKE 'social_%' ORDER BY relname;`
3. Deploy Render from the tested Git SHA. Verify health and deployment metadata; legacy clients must keep working and capability is advertised only after schema readiness and authenticated opt-in.
4. Deploy Vercel from that same SHA once allowed. Verify `/release.json` and public audit.
5. With dedicated QA accounts, select owned characters, test friend request and acceptance, hide presence, reconnect, guild create/invite/accept/roles, guild-only chat across regions, block and blocked chat, consented friend rendezvous, and one eligible server-earned renown event. Do not manipulate real player inventory or reward records.
6. Perform physical browser/mobile accessibility and UI acceptance. Verify no secret or internal account UUID in social packets. Record results and release IDs. Remove dedicated QA test state only with a reviewed owner-authorized cleanup plan.

## Rollback
Roll back code to previously verified compatible releases if the feature is faulty. Leave additive tables intact rather than deleting potentially earned guild and social records. If data corruption occurs, stop writes and follow the verified isolated restore/recovery plan; do not restore over production without owner approval.
