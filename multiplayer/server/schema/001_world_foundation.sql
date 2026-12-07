-- Bellroot PostgreSQL persistence blueprint. NOT YET DEPLOYED.
-- Migrate only after database hosting, backups and verified auth are configured.
-- Backend access only; never expose database credentials to browser clients.
BEGIN;
CREATE TABLE IF NOT EXISTS player_accounts (
 account_id UUID PRIMARY KEY,
 status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','suspended','deleting')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS auth_identities (
 provider TEXT NOT NULL CHECK(provider IN ('oidc','passkey')),
 provider_subject TEXT NOT NULL,
 account_id UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 PRIMARY KEY(provider,provider_subject)
);
CREATE INDEX IF NOT EXISTS auth_by_account ON auth_identities(account_id);
CREATE TABLE IF NOT EXISTS player_characters (
 character_id UUID PRIMARY KEY,
 account_id UUID NOT NULL REFERENCES player_accounts(account_id),
 handle TEXT NOT NULL CHECK(handle ~ '^[A-Za-z0-9_]{2,20}$'),
 calling TEXT NOT NULL CHECK(calling IN ('bellstaff','bow','blades','hammer','windhook','sage')),
 level INTEGER NOT NULL DEFAULT 1 CHECK(level BETWEEN 1 AND 100),
 xp BIGINT NOT NULL DEFAULT 0 CHECK(xp >= 0),
 coins BIGINT NOT NULL DEFAULT 0 CHECK(coins >= 0),
 region_id TEXT NOT NULL DEFAULT 'chimecross',
 pos_x DOUBLE PRECISION NOT NULL DEFAULT 0 CHECK(pos_x BETWEEN -5000 AND 5000),
 pos_z DOUBLE PRECISION NOT NULL DEFAULT 0 CHECK(pos_z BETWEEN -5000 AND 5000),
 revision BIGINT NOT NULL DEFAULT 0 CHECK(revision >= 0),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS character_handle_unique ON player_characters(lower(handle));
CREATE INDEX IF NOT EXISTS characters_by_account ON player_characters(account_id);
CREATE TABLE IF NOT EXISTS character_inventory (
 character_id UUID NOT NULL REFERENCES player_characters(character_id) ON DELETE CASCADE,
 item_id TEXT NOT NULL CHECK(item_id ~ '^[a-z0-9_:.-]{1,80}$'),
 quantity BIGINT NOT NULL CHECK(quantity > 0 AND quantity <= 1000000000),
 PRIMARY KEY(character_id,item_id)
);
CREATE TABLE IF NOT EXISTS character_quests (
 character_id UUID NOT NULL REFERENCES player_characters(character_id) ON DELETE CASCADE,
 quest_id TEXT NOT NULL,
 stage INTEGER NOT NULL CHECK(stage BETWEEN 0 AND 1000),
 state JSONB NOT NULL DEFAULT '{}'::jsonb,
 PRIMARY KEY(character_id,quest_id)
);
CREATE TABLE IF NOT EXISTS world_objects (
 object_id TEXT PRIMARY KEY,
 region_id TEXT NOT NULL,
 kind TEXT NOT NULL,
 state JSONB NOT NULL DEFAULT '{}'::jsonb,
 revision BIGINT NOT NULL DEFAULT 0 CHECK(revision >= 0),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS objects_by_region ON world_objects(region_id);
CREATE TABLE IF NOT EXISTS mutation_receipts (
 mutation_id UUID PRIMARY KEY,
 character_id UUID NOT NULL REFERENCES player_characters(character_id),
 kind TEXT NOT NULL,
 committed_revision BIGINT NOT NULL,
 result JSONB NOT NULL DEFAULT '{}'::jsonb,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS receipts_by_character ON mutation_receipts(character_id,created_at DESC);
COMMIT;
-- All XP, inventory and currency mutations must run as transactions:
-- verify authenticated owner, SELECT character FOR UPDATE, validate action,
-- insert server-issued idempotency receipt ON CONFLICT DO NOTHING, apply only
-- once, increment revision, COMMIT. Never trust client-supplied rewards.
