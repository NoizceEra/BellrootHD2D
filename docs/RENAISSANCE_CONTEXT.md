# Bellroot Renaissance: condensed project context
2026-12-09 — source of truth: repository docs, decisions and actual acceptance evidence; conversation history is a provenance aid, not certification.

## Historical direction
- Bellroot grew from Frog Diorama into a Godot HD-2D/2.5D action RPG on the Great Tree: frog Bellkeepers, fractured Bell, regional weather fixed by place, layered pixel avatars, parchment/Storybook UI and Briarhand lettering. Preserve mystery and competing oral histories; NPC turtles/owls and other species do not imply approval for playable species.
- Five starting callings (free-mix builds), two advancement tiers, stable skill and item IDs, 24 Murmurs and eight original Chorlings. Combat expansion introduced 220 abilities, 210 talents and 45 advancements in a prior local development wave; exact integration is governed by current source.
- M1–M10 original scope is still unverified; M11–M25 have historical implementation evidence, not blanket certification. Living world trails, stewardship, settlements, Cloudgrove and later kingdoms, finale and repeatable dungeons established the solo foundation.
- M26–M35 extended the shared-world candidate with presence, chat, parties, authoritative combat, dungeons, social systems, economy and operational testing. Distinguish working hosted features from candidate-only features.
- Runtime: Godot client and browser export, Vercel frontend, Render shared server, Supabase persistence. Public domain www.bellroot.fun. Preserve simple title/login/auth/play flow. Do not modify production DB or promote an incompatible candidate.
- P-series adds modular streaming, optional Web packs and region catalogs; MOB work reconciles mobile menu/touch and VFX stability with the candidate.
- Renaissance Wave 1: cc6a633 on origin/performance/pseries-streaming; merge 8288c33 incorporated b4219e7. Prior vault checkpoint reports native 515/515 and backend 166/166, 42 wardrobe styles, Steamveil/Cinderwind solo reactions, Willowmere QA pilot 32 placements/58 children, Studio preview. Public release audit 0/5 at that checkpoint; actual deployed version must be reverified.

## Renaissance gates
Canonical acceptance: [RENAISSANCE_ROADMAP.md](RENAISSANCE_ROADMAP.md).
REN-01 stability; REN-02 combat feedback; REN-03 customization; REN-04 ecosystems; REN-05 environment; REN-06 audio; REN-07 skill depth; REN-08 professions; REN-09 Willowmere; REN-10 housing; REN-11 social/events; REN-12 endgame; REN-13 narrative; REN-14 Studio; REN-15 release.
Wave 1 advanced 01/02/03/05/06/07/09/14 but did not certify them. 04/08/10/11/12/13 need implementation beyond existing foundations; 15 remains a release gate.

## Implementation order and constraints
First maintain mobile stability and stable saves, then extend existing gameplay loops with focused tests; make Willowmere independent with real travel, collision, NPCs and content before exposing it publicly; then housing, events, expeditions, narrative and Studio tooling. Shared features require server authority, replay-safe transactions, migration and hosted acceptance. Release requires recovery/restore, exact matching client/server versions and physical-device/browser QA.
Use explicit targeted staging; existing unrelated dirty files and generated Godot import metadata must not be overwritten. Vault is an Obsidian mirror and project journal, not a substitute for source or production database backup.
