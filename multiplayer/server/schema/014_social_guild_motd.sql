-- Durable guild message of the day (guild_motd_v1).
-- Until this is applied, the server probes for the motd column and the
-- MOTD stays in a bounded in-memory map (a restart clears it), the same
-- probe-and-degrade pattern as schema 012 (mutes) and 013 (mail).
-- Bounds mirror world_social_repository.js: at most 160 characters, no
-- links (enforced server-side), owner/officer may set or clear, every
-- member may read. motd_set_by is server-only (mute/block filtering on
-- delivery) and is never serialized; clients see the handle in motd_by.
-- social_guilds already has RLS + the bellroot_server grant/policy from
-- schema 006, so no new grant is needed for these columns.
BEGIN;
ALTER TABLE public.social_guilds
 ADD COLUMN IF NOT EXISTS motd TEXT NOT NULL DEFAULT ''
  CHECK(char_length(motd) <= 160),
 ADD COLUMN IF NOT EXISTS motd_by TEXT NOT NULL DEFAULT ''
  CHECK(char_length(motd_by) <= 20),
 ADD COLUMN IF NOT EXISTS motd_set_by UUID
  REFERENCES public.player_accounts(account_id) ON DELETE SET NULL,
 ADD COLUMN IF NOT EXISTS motd_at TIMESTAMPTZ;
COMMIT;
