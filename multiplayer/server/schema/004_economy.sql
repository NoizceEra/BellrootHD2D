-- Additive M33 server-only inventory/economy schema. Apply after verified backup.
BEGIN;
CREATE TABLE IF NOT EXISTS economy_equipment (
 character_id UUID NOT NULL REFERENCES player_characters(character_id) ON DELETE CASCADE,
 slot TEXT NOT NULL CHECK(slot IN ('weapon','armour')),
 item_id TEXT NOT NULL,
 PRIMARY KEY(character_id,slot)
);
CREATE TABLE IF NOT EXISTS economy_stock (
 item_id TEXT PRIMARY KEY,
 remaining INTEGER NOT NULL CHECK(remaining BETWEEN 0 AND 100),
 restock_at TIMESTAMPTZ NOT NULL
);
ALTER TABLE economy_equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE economy_stock ENABLE ROW LEVEL SECURITY;
COMMIT;
