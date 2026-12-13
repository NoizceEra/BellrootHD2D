-- Read-only administrator preflight. No migrations or player data mutations.
SELECT current_setting('server_version') AS postgres_version;
SELECT name,to_regclass('public.'||name) IS NOT NULL AS present
FROM unnest(ARRAY['player_accounts','auth_identities','player_characters','character_inventory','character_quests','world_objects','mutation_receipts','character_saves','social_preferences','social_friends','social_blocks','social_guilds','social_guild_members','social_guild_invites','social_guild_receipts','social_guild_activity','economy_equipment','economy_stock','character_homes','settlement_projects','settlement_daily','market_escrow','festival_progress','character_discoveries','boss_reward_claims','pvp_season_ratings','pvp_ranked_receipts']) AS name;
SELECT rolname,rolsuper,rolbypassrls FROM pg_roles WHERE rolname='bellroot_server';
SELECT tablename,rowsecurity FROM pg_tables WHERE schemaname='public' ORDER BY tablename;
