-- Optional Wave 12 housing schema. Apply only after verified backup and isolated restore.
BEGIN;
CREATE TABLE IF NOT EXISTS character_homes (
 character_id UUID PRIMARY KEY REFERENCES player_characters(character_id) ON DELETE CASCADE,
 privacy TEXT NOT NULL DEFAULT 'private' CHECK(privacy IN ('private','friends','guild')),
 layout TEXT NOT NULL DEFAULT '{}',
 revision INTEGER NOT NULL DEFAULT 0 CHECK(revision>=0)
);
ALTER TABLE character_homes ENABLE ROW LEVEL SECURITY;
COMMIT;
