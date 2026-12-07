"""Bellroot Obsidian vault synchronizer and verified on-disk snapshot utility.
No external services, no secret harvesting, no file deletions.
"""
from __future__ import annotations
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

REPO = Path(__file__).resolve().parent.parent
HOME = REPO.parent
VAULT = HOME / "Bellroot-Knowledge-Vault"
BACKUPS = HOME / "Bellroot-Backups"
DOCS = REPO / "docs"
SECTIONS = ["00 - Command Center", "01 - Game Design", "02 - Roadmap and Milestones",
            "03 - Engineering and Operations", "04 - Marketing and Community",
            "05 - Decisions and Change Log", "06 - Backups and Recovery", "90 - Source Documents"]
NOW = dt.datetime.now(dt.timezone.utc)
STAMP = NOW.strftime("%Y-%m-%d_%H%M%S_UTC")
def cmd(*args):
    return subprocess.check_output(args, cwd=REPO, text=True, stderr=subprocess.STDOUT).strip()
def put(where, text):
    where.parent.mkdir(parents=True, exist_ok=True)
    where.write_text(text, encoding="utf-8")
def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()
def note_link(filename, label=None):
    stem = filename.rsplit(".", 1)[0]
    return f"[[{stem}{'|' + label if label else ''}]]"
def main():
    for folder in SECTIONS:
        (VAULT / folder).mkdir(parents=True, exist_ok=True)
    put(VAULT / ".obsidian" / "app.json", json.dumps({
      "newFileLocation": "current", "attachmentFolderPath": "90 - Source Documents/images",
      "alwaysUpdateLinks": True, "showUnsupportedFiles": False,
      "useMarkdownLinks": False
    }, indent=2)+"\n")
    put(VAULT / ".obsidian" / "appearance.json", json.dumps({"baseFontSize": 16}, indent=2)+"\n")
    dest = VAULT / "90 - Source Documents"
    # Markdown and documentation images: no local .env, tokens, or private app files.
    doc_count = 0
    for source in sorted(DOCS.rglob("*")):
        if not source.is_file():
            continue
        relative = source.relative_to(DOCS)
        if source.suffix.lower() not in {".md", ".png", ".jpg", ".jpeg", ".webp", ".svg", ".json", ".csv"}:
            continue
        if any(x.startswith(".") for x in relative.parts):
            continue
        target = dest / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        doc_count += 1
    head = cmd("git", "rev-parse", "HEAD")
    dirty = cmd("git", "status", "--porcelain")
    # No stage-all: untracked/generated import files must never silently enter backup.
    latest = cmd("git", "log", "-1", "--format=%cs | %h | %s")
    base = "https://github.com/NoizceEra/BellrootHD2D"
    put(VAULT / "START HERE.md", f"""---
type: home
project: Bellroot
updated_utc: {NOW.isoformat()}
source_commit: {head}
---
# 🌳 Bellroot — Studio Command Center

> **One project, one source of truth.** This vault indexes the original docs; Git is authoritative for code and full version history. A milestone is never certified merely because its feature is implemented.

**Source repository:** {base}
**Game:** https://www.bellroot.fun/
**Discord:** https://discord.gg/jEDqu2Yfqa
**Git baseline:** `{head[:12]}` — {latest}

## Navigate the studio
- [[Project Dashboard]] — current snapshot, blocked work, priorities
- [[Game Design Index]] — narrative, world, creatures, systems
- [[Art and Asset Catalog]] — searchable production asset inventory
- [[Milestone Control Board]] — M1–M25 and release gates
- [[SHARED_WORLD_ROADMAP]] — SW01–SW08 shared world implementation
- [[Engineering Index]] — multiplayer, builds, source, operations
- [[Community and Marketing]] — Discord, social, content cadence
- [[Decision Register]] — approved choices and open questions
- [[Change Journal]] — dated changes and evidence
- [[Backup and Recovery]] — snapshot safety, verification and restore instructions
- [[Source Document Library]] — indexed original project documentation

## Operating rules
1. Record **intent** in the relevant GDD/decision note before major changes.
2. Make small commits; include a commit hash and tests in [[Change Journal]].
3. Update [[Milestone Control Board]] with evidence and remaining gates, not optimism.
4. After meaningful changes run the vault sync and backup script.
5. Do not put API keys, bot tokens, .env files, credentials or private user records in this vault.

The source-document mirror under `90 - Source Documents/` is refreshed from `BellrootHD2D/docs` each sync. **Edit original docs in the Git repository**, not their mirror.
""")
    put(VAULT / "00 - Command Center" / "Project Dashboard.md", f"""---
type: dashboard
status: active-development
updated_utc: {NOW.isoformat()}
---
# Project Dashboard

| Area | Current state | Primary source |
|---|---|---|
| Solo game | Browser alpha exists; device, Save/Continue and owner acceptance gates still open | [[UNIFIED_DEVELOPMENT_CHECKPOINT_2026_12_07]] |
| Story and world | Chimecross / Cloudgrove, additional regions and creature systems, staged approvals | [[NARRATIVE_GDD]] |
| Skills and progression | 5 callings, 220 ability icons installed; balance and real-device checks remain | [[ICON_STYLE_V2_IMPLEMENTATION]] |
| Multiplayer | Shared Sentinel hit feedback, party-private chat and live party/nearby HUD added; server-only movement remains opt-in, full persistent MMO still open | [[SHARED_WORLD_PARTY_CHAT_AND_COMBAT_FEEDBACK_2026_12_07]] |
| M1–M10 | **UNDEFINED ORIGINAL SCOPE**; recovery required | [[GOAL_M1_M25_CERTIFICATION]] |
| M11–M25 | Historical implementation evidence exists; **CERTIFICATION NOT COMPLETE** | [[M1_M25_EVIDENCE_MATRIX]] |
| Discord | Channel audit and illustrated onboarding; private-category access still needs owner audit | [[DISCORD_COMMUNITY_AUDIT_2026-12-07]] |
| Marketing | 30-day soft-launch plan, scheduled X/TikTok posts; Substack draft | [[MARKETING_PLAN_SOFT_LAUNCH_2026-12]] |
| Web release | Public www.bellroot.fun now serves Enter Bellroot from GitHub main via Vercel production READY at `42dce07`; browser two-client QA remains open | [[Release and Deployments]] |

## Current next-actions
- [ ] **Verify current www.bellroot.fun deployed SHA** and new landing appearance; Vercel daily limit was a blocker.
- [ ] Finish M1–M10 source-provenance recovery and owner approvals.
- [ ] Capture real browser + iOS Safari + Android Chrome acceptance evidence.
- [ ] Reconcile milestone CERTIFIED gates individually against tests, source, owner signoff.
- [ ] Review TikTok, X, Discord audience data and adapt posts.
- [ ] Confirm Substack's public newsletter URL before adding a subscription CTA.
- [ ] Audit private Discord categories under the server-owner account.
- [ ] Establish **second physical/offsite backup location** independent of this D: drive.

See [[Change Journal]] for new activities.
""")
    gdd = ["NARRATIVE_GDD.md", "WORLD_AND_MULTIPLAYER_GDD.md", "FIELD_JOURNAL_UI_GDD.md",
           "ROOTWILD_BESTIARY.md", "ROOTWILD_VOLUME_II.md", "ROOTWILD_VOLUME_III.md",
           "PLAYABLE_SPECIES_STRATEGY.md", "PROGRESSION_DEPTH.md", "COMBAT_DEPTH_ALL_TIERS.md",
           "CLOUDGROVE_WORLD_EXPANSION.md", "CHIMECROSS_LIFE.md", "FIELD_WARDROBE.md"]
    put(VAULT / "01 - Game Design" / "Game Design Index.md",
        "# Game Design Index\n\nThe linked originals remain authoritative.\n\n" +
        "\n".join("- " + note_link(x) for x in gdd if (DOCS/x).exists())+
        "\n\n## Canon rules\n- Frogs/toads are the main playable species. Proposed turtle/owl content must not be labeled playable without approval.\n- Weather is region-defined, not player switched.\n- Distinguish actual implemented features, prototype concepts, and narrative canon.\n")
    src = dest / "MILESTONE_LEDGER.md"
    milestone_lines = []
    for n in range(1,26):
        name=f"MILESTONE_{n}.md"
        status="UNDEFINED — recover original scope" if n<=10 else "EVIDENCE RECORDED — certification open"
        milestone_lines.append(f"| M{n:02} | {status} | {note_link(name)} | {note_link('M1_M25_EVIDENCE_MATRIX.md', 'Evidence matrix')} |")
    put(VAULT / "02 - Roadmap and Milestones" / "Milestone Control Board.md",
        "# Milestone Control Board\n\n> Status here is deliberately **conservative**. See the canonical [[MILESTONE_LEDGER]], [[GOAL_M1_M25_CERTIFICATION]] and [[M1_M25_EVIDENCE_MATRIX]] before marking anything CERTIFIED.\n\n"
        "| ID | Verification status | Original record | Cross-check |\n|---|---|---|---|\n" +
        "\n".join(milestone_lines) +
        "\n\n## Required evidence before CERTIFIED\n- [ ] Scope/provenance approved\n- [ ] Code/art in source and exact commit recorded\n- [ ] Targeted and full native regression checks\n- [ ] Browser play + save/restore checks\n- [ ] Relevant physical device QA\n- [ ] Owner signoff and production SHA verified\n\n## Future\nM26–M32: conditional prior multiplayer roadmap, **not included in M1–M25 certification**. The owner-directed shared-world-first SW01–SW08 plan is in [[SHARED_WORLD_ROADMAP]]. See also [[ROADMAP]] and [[MULTIPLAYER_SERVER_DECISION_2026_12_07]].\n")
    engineering=["MULTIPLAYER_ARCHITECTURE.md","MULTIPLAYER_PRIVATE_ALPHA.md","MULTIPLAYER_LAUNCH_CHECKLIST.md",
                 "SHARED_WORLD_ARCHITECTURE_NEXT_STAGES.md","SHARED_WORLD_ROADMAP.md",
                 "SHARED_WORLD_SW02_SW03_CHECKPOINT_2026_12_07.md",
                 "SHARED_WORLD_CHAT_AND_DATABASE_FOUNDATION_2026_12_07.md",
                 "SHARED_WORLD_COMBAT_SOCIAL_WAVE_2026_12_07.md",
                 "SHARED_WORLD_PARTY_CHAT_AND_COMBAT_FEEDBACK_2026_12_07.md",
                 "SHARED_WORLD_CONNECTION_AND_COLLISION_2026_12_07.md",
                 "SHARED_WORLD_CHIMECROSS_COLLISION_2026_12_07.md",
                 "SHARED_WORLD_AUTHORITY_BOUNDARY_2026_12_07.md",
                 "SHARED_WORLD_PROGRESSION_WAVE_2026_12_07.md",
                 "M26_LIVING_GROVE_INTEGRATION_2026_12_07.md",
                 "DOMAIN_ROUTING_2026_12_07.md","M15_PERFORMANCE.md","MILESTONE_25_SAVE_VALIDATION.md",
                 "UNIFIED_DEVELOPMENT_CHECKPOINT_2026_12_07.md","SHARED_WORLD_ENTRY_AND_PRESENCE_2026_12_07.md", "SHARED_WORLD_ROADMAP.md"]
    put(VAULT/"03 - Engineering and Operations"/"Engineering Index.md",
        "# Engineering and Operations\n\n"+ "\n".join("- "+note_link(x) for x in engineering if (DOCS/x).exists())+
        f"\n\n## Repository\n- Source: {base}\n- Working copy: `{REPO}`\n- Release build: `tools/build_web.py` and `build/web/` (generated artifacts)\n- Discord bot: `discord-bot/` (local Windows startup only, not 24/7 server)\n- Online services: Vercel web, Render experimental multiplayer (check live states before claiming ready).\n- Never place credentials in shared notes or backups.\n")
    put(VAULT/"03 - Engineering and Operations"/"Release and Deployments.md",
        f"""# Release and Deployments

## Baseline
- Local source HEAD: `{head}`
- Last commit: {latest}
- Website: https://www.bellroot.fun/
- Vercel project: `bellroot-hd2d`
- Git remote: {base}

## Known release limitation (2026-12-07)
The shared-world entry at `903b6fb` and follow-up roadmap at `42dce07` were committed and exported. Render backend was live at `903b6fb`; a two-client remote WebSocket test passed. Vercel automatically built `42dce07` from `main` and reached READY; a direct GET of the production domain returned the new Enter Bellroot page, without the old private co-op prompt. Real two-browser in-game acceptance and permanent account/character progression remain open.

**Do not call a Git push a production release** without verifying deployment SHA, site response, playability, and rollback path.

## Release record template
| Date UTC | Git SHA | Target | Build evidence | Tests | Public smoke | Device checks | Result / rollback |
|---|---|---|---|---|---|---|---|
| 2026-12-07 | `2f77efa` | Web marketing refresh | Local Godot Web export OK | Not full device regression | Old page remained live | Not claimed | Blocked: Vercel API limit & CLI TLS |
| 2026-12-07 | `903b6fb` | Shared presence backend / guest entry web | Godot web export and Render node build OK | Node 24/24, 2 live WSS peers + 403 cross-origin rejection | Backend LIVE; new web NOT deployed | Not claimed | Backend enabled, website blocked by Vercel quota |

Add one row per release attempt. Do not rewrite historical evidence.
""")
    marketing=["MARKETING_PLAN_SOFT_LAUNCH_2026-12.md","SOCIAL_CONTENT_FIRST_WAVE_2026-12.md",
               "SUBSTACK_ISSUE_01_BELLROOT_WORLD_TREE_DRAFT.md","DISCORD_COMMUNITY_AUDIT_2026-12-07.md","DISCORD_COMMUNITY_SETUP.md"]
    put(VAULT/"04 - Marketing and Community"/"Community and Marketing.md",
        "# Community and Marketing\n\n" + "\n".join("- "+note_link(x) for x in marketing if (DOCS/x).exists())+
        "\n\n## Channels\n- Game: https://www.bellroot.fun/\n- Discord: https://discord.gg/jEDqu2Yfqa\n- X: https://x.com/Bellroot_Fun\n- TikTok: https://www.tiktok.com/@bellroot_fun\n- Substack: connected through Buffer; newsletter URL not independently verified.\n\n## Publishing records\n- X posts x01/x02/x03: scheduled Dec 8, 10, 12 at noon Mountain, verified via Buffer creation receipts.\n- TikTok teaser: scheduled Dec 9 at noon Mountain, verified via Buffer receipt.\n- Substack: unpublished draft exists; long-form first issue is stored in source docs.\n- Discord: announcement with 10.8s teaser posted.\n\n## Archive locations\n- Source media: `marketing/week1`, `discord-assets`, `web/`.\n- Buffer scheduling receipts: `marketing/week1/*.json` in Git.\n")
    put(VAULT/"05 - Decisions and Change Log"/"Decision Register.md",
        "# Decision Register\n\n## Canonical source\n- [[DECISIONS]]: original project decisions and supersessions.\n- [[PLAYABLE_SPECIES_STRATEGY]]: limits on species playability.\n- [[MULTIPLAYER_SERVER_DECISION_2026_12_07]]: conditional multiplayer architecture.\n\n## Decision entry template\nDate / ID / Context / Options / Owner-approved decision / Consequences / Evidence commit / Supersedes / Review trigger.\n\n**New decisions go into the original Git-backed `docs/DECISIONS.md`; this index should link to that record.**\n")
    change_note = VAULT/"05 - Decisions and Change Log"/"Change Journal.md"
    if not change_note.exists():
        put(change_note, f"""# Change Journal

> Append new entries below (never silently rewrite prior entries).

## {NOW.date()} — Knowledge base and recovery baseline
- Built a separate Obsidian-compatible vault linked to project source docs.
- Baseline Git commit: `{head}`.
- Milestone statuses preserved conservatively; original M1–M10 scopes remain undefined.
- Recovery plan: [[Backup and Recovery]].
- Evidence: this vault and manifest in `Bellroot-Backups`.

## New entry template
### YYYY-MM-DD — [area] [change]
**Why:** …
**Changed files:** …
**Git SHA / PR:** …
**Tests:** …
**Impact / migration:** …
**Rollback:** …
**Follow-up:** …
""")
    files = sorted((DOCS).glob("*.md"))
    groups={}
    for f in files:
        key="Milestones" if re.match(r"MILESTONE_\d+\.md",f.name) else (
             "Narrative and World" if any(x in f.name for x in ["GDD","ROOTWILD","CLOUDGROVE","CHIMECROSS","SPECIES","TURTLE","OWL","REEDMARSH"]) else (
             "Operations and Community" if any(x in f.name for x in ["DISCORD","DOMAIN","MARKETING","SOCIAL","SUBSTACK","MULTIPLAYER","HOMEPAGE"]) else "Other evidence / design"))
        groups.setdefault(key,[]).append(f)
    catalog=["# Source Document Library", "", "Mirror of original `BellrootHD2D/docs/` documents. Open the linked notes for full text. Do not edit mirror files; edit their original Git counterparts.", ""]
    for group, members in sorted(groups.items()):
        catalog.append(f"## {group}")
        catalog.extend("- "+note_link(f.name) for f in members)
        catalog.append("")
    put(VAULT/"90 - Source Documents"/"Source Document Library.md","\n".join(catalog))
    put(VAULT/"06 - Backups and Recovery"/"Backup and Recovery.md",
        f"""# Backup and Recovery

## Where the files live
- Source repository: `{REPO}`.
- Obsidian vault: `{VAULT}`.
- Local snapshots: `{BACKUPS}` — **same parent drive, not offsite.**

## What a snapshot protects
1. Full **Git history of committed refs** in a verified `*.bundle` (includes all tracked code, art and prior commits).
2. Vault notes and original docs mirror in a separate ZIP, with SHA-256 integrity checks.
3. Metadata manifest with commit and Git status counts.

**Limitations:** Uncommitted/untracked files are not in the Git bundle; secret-bearing local files, .env, private credentials, cache directories and runtime logs are not backed up. Git remote is helpful but not a full independent backup of this vault. This tool never copies private tokens.

## Run and verify
From PowerShell:
```powershell
cd "{REPO}"
python tools/bellroot_vault.py
```
Each run refreshes the source-doc mirror and generates a dated snapshot. It verifies `git bundle verify`, ZIP CRC, SHA-256 checksums, and writes a restore note. Read `latest.json` in the backup folder for the most recent snapshot.

## Restore (to a NEW directory, not over live work)
```powershell
git clone --mirror "D:/.../Bellroot-Backups/<snapshot>/project-history.bundle" "D:/.../Bellroot-Restore.git"
git clone "D:/.../Bellroot-Backups/<snapshot>/project-history.bundle" "D:/.../Bellroot-Restore"
```
Check `git log` and review game build/tests before replacing anything. Extract `knowledge-vault.zip` into a **new** Obsidian vault directory. Verify `SHA256SUMS.txt` before extraction. No automatic destructive restore.

## Recommended 3-2-1 hardening
- [ ] Add an external drive or independent cloud backup destination outside D:.
- [ ] Copy `Bellroot-Backups` snapshots to that destination; test a restore periodically.
- [ ] Encrypt any backup containing private or commercial material. Never include live credentials.
- [x] Set daily snapshots in Windows Task Scheduler at 7:00 PM (Bellroot Knowledge Vault Daily Backup).
- [ ] Monitor free space and set deliberate retention after offsite backup is confirmed; **no automatic deletion** now.

See [[Change Journal]] and [[Milestone Control Board]].
""")
    asset_rows = []
    for folder_name in ["arrivals", "heroes", "enemies", "icons", "field_wardrobe", "layers",
                        "species", "owls", "turtles", "storybook", "ui", "vfx"]:
        folder = REPO / "art" / folder_name
        if folder.exists():
            count = sum(1 for file in folder.rglob("*") if file.is_file() and not file.name.endswith((".import", ".uid")))
            asset_rows.append(f"| {folder_name} | {count} | `art/{folder_name}/` |")
    put(VAULT/"01 - Game Design"/"Art and Asset Catalog.md",
        "# Art and Asset Catalog\n\nSource assets remain in the Git repository. This index is refreshed each backup; counts exclude engine-generated .import and .uid sidecars.\n\n"
        "| Library | Files | Source location |\n|---|---:|---|\n" +
        "\n".join(asset_rows) +
        "\n\n## Other media\n- `discord-assets/`: channel banners and illustrations\n- `web/`: landing images, icons and trailers\n- `marketing/week1/`: vertical teaser, overlays, Buffer receipts\n- `docs/images/`: milestone screenshots, HUD/icon comparisons, environmental art\n\n"
        "## Rules\nKeep original pixel/source files and their provenance. Identify concept art separately from shipped assets; do not regenerate over approved originals.\n")
    BACKUPS.mkdir(parents=True, exist_ok=True)
    folder=BACKUPS/STAMP
    if folder.exists():
        raise RuntimeError(f"Snapshot already exists: {folder}")
    folder.mkdir()
    bundle=folder/"project-history.bundle"
    subprocess.run(["git","bundle","create",str(bundle),"--all"],cwd=REPO,check=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    verified=subprocess.run(["git","bundle","verify",str(bundle)],cwd=REPO,capture_output=True,text=True)
    if verified.returncode:
        raise RuntimeError("Git bundle verify failed: "+verified.stdout+" "+verified.stderr)
    archive=folder/"knowledge-vault.zip"
    with zipfile.ZipFile(archive,"w",zipfile.ZIP_DEFLATED,compresslevel=6) as zipf:
        for source in sorted(VAULT.rglob("*")):
            if source.is_file():
                zipf.write(source, source.relative_to(VAULT))
    with zipfile.ZipFile(archive) as z:
        bad=z.testzip()
        if bad:
            raise RuntimeError("ZIP integrity check failed for "+bad)
        count=len(z.namelist())
    records=[(bundle,sha(bundle)),(archive,sha(archive))]
    put(folder/"SHA256SUMS.txt","\n".join(f"{digest}  {file.name}" for file,digest in records)+"\n")
    git_dirty_count=len(dirty.splitlines()) if dirty else 0
    manifest={
      "created_utc": NOW.isoformat(), "source_head": head, "source_branch": cmd("git","branch","--show-current"),
      "source_dirty_file_count":git_dirty_count,
      "snapshot_type":"Committed Git history + mirrored documentation vault; not a complete uncommitted working-directory snapshot",
      "verified_bundle": True, "verified_zip": True, "vault_files":count,
      "docs_files_copied":doc_count,
      "artifacts": [{"name":f.name,"bytes":f.stat().st_size,"sha256":digest} for f,digest in records],
      "paths":{"repo":str(REPO),"vault":str(VAULT),"backup":str(folder)}
    }
    put(folder/"manifest.json",json.dumps(manifest,indent=2)+"\n")
    put(BACKUPS/"latest.json",json.dumps(manifest,indent=2)+"\n")
    print(json.dumps(manifest,indent=2))
if __name__=="__main__":
    main()
