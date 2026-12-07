# Bellroot Knowledge Vault and Local Backup System

**Established:** December 7, 2026
**Obsidian-compatible vault:** `D:/relocated-from-c/Documents/Bellroot-Knowledge-Vault`
**Local backups:** `D:/relocated-from-c/Documents/Bellroot-Backups`
**Generator / snapshot script:** `tools/bellroot_vault.py`
**Windows Task Scheduler:** `Bellroot Knowledge Vault Daily Backup` — daily 7:00 PM local time, while the Windows computer and user scheduler are available.

## Workflow
- Open the Bellroot-Knowledge-Vault folder as a new Obsidian vault. Your existing STRATUM Obsidian vault remains untouched.
- Start at `START HERE.md`, then use linked dashboards for GDD, milestones, marketing, release notes, decisions and recovery procedures.
- Source documentation stays authoritative in `docs/` under Git. Vault's `90 - Source Documents` is a refreshed mirror, not a second editable master.
- Before a significant change, record the approved intent in `docs/DECISIONS.md` or the relevant GDD. Afterwards, commit code/art/docs and record exact SHA, tests, QA, rollout status and rollback in `Change Journal.md`.
- Run `python tools/bellroot_vault.py` manually after major milestones; scheduler normally runs once daily.

## Snapshot coverage
- A verified Git bundle preserves all **committed** refs and full Git history including tracked game assets, docs, code, marketing and Discord tooling.
- A SHA256-verified ZIP contains the full Obsidian vault (mirrored docs and images, dashboards and journal).
- Each timestamped snapshot has a manifest, SHA256SUMS and integrity test. `latest.json` points to the newest.
- **Not backed up:** uncommitted or untracked local changes, .env files, credentials, private app data, machine-specific local config, generated caches or the full platform state of Vercel/Discord/Buffer.
- The backup destination is on the **same D: drive**. It protects against accidental file edits and many source mistakes but **not** drive failure, ransomware, theft or disaster. Arrange an external/offsite encrypted copy and test restore independently.
- Retention is intentionally non-destructive until a second backup location and policy are confirmed. Monitor disk space.

## Verify / restore
Inspect `Bellroot-Backups/latest.json` for verified status and file checksums. Run `git bundle verify <snapshot>/project-history.bundle`. To restore, **clone into a new directory**, do not overwrite the active repository. Extract the vault ZIP to a new directory and check the SHA256SUMS, then review changes before merging.

## Known milestone status guardrails
M1–M10 original source definitions are still UNDEFINED / awaiting recovery. M11–M25 include implementation and test evidence but certification requires separate browser, device, source provenance, release and owner-signoff gates. See `docs/MILESTONE_LEDGER.md`, `docs/M1_M25_EVIDENCE_MATRIX.md`, and `docs/GOAL_M1_M25_CERTIFICATION.md`.
