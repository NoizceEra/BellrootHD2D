#!/usr/bin/env bash
# Run in an interactive local terminal only. Read-only logical dump; never
# enter database credentials into chat or commit them to this repository.
set -euo pipefail
umask 077
if [[ ! -t 0 ]]; then echo "Interactive terminal required" >&2; exit 1; fi
for cmd in pg_dump pg_restore gpg sha256sum; do command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 1; }; done
major="$(pg_dump --version | sed -E 's/.* ([0-9]+)\..*/\1/')"
[[ "$major" =~ ^[0-9]+$ && "$major" -ge 17 ]] || { echo "PostgreSQL 17 or newer client required for current production" >&2; exit 1; }
read -rp 'Bellroot session pooler hostname: ' PGHOST
[[ "$PGHOST" =~ ^[a-zA-Z0-9.-]+\.supabase\.com$ || "$PGHOST" == "db.hjsxgctwgcwrgorrkdye.supabase.co" ]] || { echo "Unexpected host" >&2; exit 1; }
read -rp 'Database username (session pooler, project-qualified): ' PGUSER
[[ "$PGUSER" == *hjsxgctwgcwrgorrkdye || "$PGHOST" == "db.hjsxgctwgcwrgorrkdye.supabase.co" ]] || { echo "Wrong project" >&2; exit 1; }
read -rp 'Path to trusted Supabase database CA certificate: ' PGSSLROOTCERT
[[ -r "$PGSSLROOTCERT" ]] || { echo "CA certificate not readable" >&2; exit 1; }
read -rsp 'Database password (not echoed): ' PGPASSWORD
echo
export PGHOST PGUSER PGPASSWORD PGSSLROOTCERT
export PGPORT=5432 PGDATABASE=postgres PGSSLMODE=verify-full PGCONNECT_TIMEOUT=15
dir="$HOME/bellroot-secure-db-backups"
mkdir -p "$dir"
chmod 700 "$dir"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
file="$dir/bellroot-$stamp.dump.gpg"
tmp="$(mktemp "$dir/.encrypted-XXXXXX")"
toc="$(mktemp "$dir/.catalog-XXXXXX")"
cleanup(){ unset PGPASSWORD; rm -f "$tmp" "$toc"; }
trap cleanup EXIT
# Encrypt directly from the pg_dump stream; no plaintext archive on disk.
# GPG uses its local pinentry to collect a separate encryption passphrase.
pg_dump --no-password --format=custom --dbname=postgres | gpg --symmetric --cipher-algo AES256 --yes --output "$tmp"
unset PGPASSWORD
gpg --decrypt "$tmp" | pg_restore --list >"$toc"
grep -Eq 'TABLE DATA public player_characters ' "$toc"
grep -Eq 'TABLE DATA public character_saves ' "$toc"
grep -Eq 'TABLE DATA auth users ' "$toc"
mv "$tmp" "$file"
sha256sum "$file" >"$file.sha256"
echo "Encrypted logical archive and checksum: $file"
echo "Archive catalog verified. This is NOT yet a restore rehearsal."
echo "Restore into a separate Supabase-compatible staging environment, verify Auth, ownership, counts and application reads, and keep an independent encrypted copy."
