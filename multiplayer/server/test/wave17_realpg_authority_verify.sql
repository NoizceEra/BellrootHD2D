-- Independently verify the synthetic Wave17 fixture after the signed test/restart.
-- Read-only checks on exact local QA database, never use a deployment database.
DO $$
BEGIN
 IF current_database() <> 'wave17_realpg_authority' OR current_user <> 'wave17_admin'
 OR current_setting('port') <> '55496' THEN
  RAISE EXCEPTION 'Wrong fixture database, role or port';
 END IF;
 IF (SELECT count(*) FROM player_accounts) <> 3 OR (SELECT count(*) FROM auth_identities) <> 3
 OR (SELECT count(*) FROM player_characters) <> 4 OR (SELECT count(*) FROM character_saves) <> 0
 OR (SELECT count(*) FROM mutation_receipts) <> 2 THEN
  RAISE EXCEPTION 'Unexpected fixture cardinalities';
 END IF;
 IF (SELECT count(*) FROM player_characters c JOIN character_inventory i USING(character_id)
 JOIN character_quests q USING(character_id)
 WHERE c.handle IN ('W17Hammer','W17Bow') AND c.level=1 AND c.xp=30 AND c.coins=6
 AND i.item_id='sentinel_leaf' AND i.quantity=1 AND q.quest_id='grove_vigil' AND q.stage=1) <> 2 THEN
  RAISE EXCEPTION 'Missing original recipient durable reward';
 END IF;
 IF (SELECT count(*) FROM player_characters c WHERE c.handle IN ('W17Alt','W17Late') AND c.level=1 AND c.xp=0 AND c.coins=0
 AND NOT EXISTS(SELECT 1 FROM character_inventory i WHERE i.character_id=c.character_id AND i.item_id='sentinel_leaf')
 AND NOT EXISTS(SELECT 1 FROM character_quests q WHERE q.character_id=c.character_id AND q.quest_id='grove_vigil')) <> 2 THEN
  RAISE EXCEPTION 'Unexpected alternate or late award';
 END IF;
 IF (SELECT count(*) FROM mutation_receipts r JOIN player_characters c USING(character_id)
 WHERE c.handle IN ('W17Hammer','W17Bow') AND r.kind='server_reward'
 AND r.result->>'xp'='30' AND r.result->>'coins'='6'
 AND r.result->'inventory'->>'sentinel_leaf'='1'
 AND r.result->'quests'->>'grove_vigil'='1'
 AND r.committed_revision=(r.result->>'revision')::bigint) <> 2 THEN
  RAISE EXCEPTION 'Receipt projection mismatch';
 END IF;
 IF (SELECT count(*) FROM player_characters WHERE handle='W17Hammer' AND region_id='chimecross'
 AND pos_x>=1.5 AND pos_x<3 AND abs(pos_z-1.8)<0.01) <> 1 THEN
  RAISE EXCEPTION 'Missing persisted authoritative position';
 END IF;
 IF (SELECT count(*) FROM bellroot_schema_migrations) <> 16 OR
 (SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
 WHERE n.nspname='public' AND c.relkind='r' AND c.relrowsecurity) <> 29 THEN
  RAISE EXCEPTION 'Unexpected restored schema/RLS';
 END IF;
END $$;

SELECT c.handle,c.level,c.xp,c.coins,c.region_id,c.pos_x,c.pos_z,
 COALESCE((SELECT i.quantity FROM character_inventory i WHERE i.character_id=c.character_id AND i.item_id='sentinel_leaf'),0) AS leaf,
 COALESCE((SELECT q.stage FROM character_quests q WHERE q.character_id=c.character_id AND q.quest_id='grove_vigil'),0) AS vigil,
 (SELECT count(*) FROM mutation_receipts r WHERE r.character_id=c.character_id) AS receipts
FROM player_characters c ORDER BY c.handle;
SELECT pg_postmaster_start_time() AS restarted,version() AS version,
 (SELECT count(*) FROM character_saves) AS legacy_rows,(SELECT count(*) FROM bellroot_schema_migrations) AS migrations;
SELECT 'WAVE17_REALPG_INDEPENDENT_SQL_PASS' AS result;
