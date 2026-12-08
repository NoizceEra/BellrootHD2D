-- Cloud save: one validated client save blob per character. Backend access only.
-- The blob is a client-authored checkpoint, NOT authoritative game state: rewards, XP and
-- currency that the server grants still live in player_characters/character_inventory.
BEGIN;
CREATE TABLE IF NOT EXISTS character_saves (
 character_id UUID PRIMARY KEY REFERENCES player_characters(character_id) ON DELETE CASCADE,
 data TEXT NOT NULL CHECK(length(data) <= 200000),
 revision BIGINT NOT NULL DEFAULT 1 CHECK(revision >= 1),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
COMMIT;
