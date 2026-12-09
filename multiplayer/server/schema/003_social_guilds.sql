-- M32 additive social schema. Apply once to the existing world database after backup.
BEGIN;
CREATE TABLE IF NOT EXISTS social_preferences (
 account_id UUID PRIMARY KEY REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 show_presence BOOLEAN NOT NULL DEFAULT true
);
CREATE TABLE IF NOT EXISTS social_friends (
 a UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 b UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 requester UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 accepted BOOLEAN NOT NULL DEFAULT false,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(a,b), CHECK(a<>b), CHECK(requester=a OR requester=b)
);
CREATE INDEX IF NOT EXISTS social_friends_b ON social_friends(b);
CREATE TABLE IF NOT EXISTS social_blocks (
 blocker UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 blocked UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 PRIMARY KEY(blocker,blocked), CHECK(blocker<>blocked)
);
CREATE TABLE IF NOT EXISTS social_guilds (
 guild_id UUID PRIMARY KEY,
 name TEXT NOT NULL, name_key TEXT NOT NULL UNIQUE,
 renown INTEGER NOT NULL DEFAULT 0 CHECK(renown BETWEEN 0 AND 1000000)
);
CREATE TABLE IF NOT EXISTS social_guild_members (
 account_id UUID PRIMARY KEY REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 guild_id UUID NOT NULL REFERENCES social_guilds(guild_id) ON DELETE CASCADE,
 role TEXT NOT NULL CHECK(role IN ('owner','officer','member'))
);
CREATE INDEX IF NOT EXISTS social_guild_roster ON social_guild_members(guild_id);
CREATE TABLE IF NOT EXISTS social_guild_invites (
 guild_id UUID NOT NULL REFERENCES social_guilds(guild_id) ON DELETE CASCADE,
 account_id UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 inviter UUID NOT NULL REFERENCES player_accounts(account_id) ON DELETE CASCADE,
 expires_at TIMESTAMPTZ NOT NULL,
 PRIMARY KEY(guild_id,account_id)
);
CREATE TABLE IF NOT EXISTS social_guild_receipts (
 mutation_id UUID PRIMARY KEY REFERENCES mutation_receipts(mutation_id),
 guild_id UUID NOT NULL REFERENCES social_guilds(guild_id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS social_guild_activity (
 activity_id UUID PRIMARY KEY,
 guild_id UUID NOT NULL REFERENCES social_guilds(guild_id) ON DELETE CASCADE,
 actor_handle TEXT NOT NULL,
 event_kind TEXT NOT NULL,
 detail TEXT NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS social_guild_activity_recent ON social_guild_activity(guild_id,created_at DESC);
-- Server connection only: no browser-facing RLS policies.
ALTER TABLE social_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_friends ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_guilds ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_guild_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_guild_invites ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_guild_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE social_guild_activity ENABLE ROW LEVEL SECURITY;
COMMIT;
