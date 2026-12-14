# Town Daily Life - settlement work scenes
Date: 2026-12-13
Parent: 8c34d1f84dd552777ae7a4421fe8971464d6cc37 (pinned hosted release candidate).
Owner resumed town population/decorating work; isolate all new changes from the release candidate and production.
- Chimecross: seed sorting, morning baking, basket repair.
- Lebellia: public records, glazier's bench, courier parcels.
- Cloudgrove: sail repair, wind survey, quay provisions.
- Willowmere: reed weaving, shell polishing, marsh tea.
- Rootside Refuge: wick trimming, glowcap tending, survey copies.
Fifteen small occupation scenes with 133 original procedural prop mesh instances in Standard / 103 Lite across all five towns. 15 decorative background workers Standard, 10 Lite. Existing region-appropriate art, four-frame idle loops, local scene ownership, no interaction/quests/loot/colliders/real-time lights, no database/network changes. Gentle sky cloth and wind-vane ornament motion, reduced-motion option, 5 Hz proximity-limited sprite update. Occupation activity implied by props; no bespoke working animations or new resident AI. All scenes retained in Lite, fewer props/workers.
Native full-scene QA: Lite 328/328 and Standard 338/338. Samples of occupied footprints checked against actual static collision; sky ground tested; sprite import and reduced-motion, per-town prop budgets and streamed region cleanup verified. Existing 53-room native Lite walkthrough also passed, two-room cache bound preserved. No player visual inspection or physical mobile measurement; no full campaign rerun or production release. No independent coding agents used. SentinelX direct implementation; separate native verification processes. No new feature work merged into release QA branch.
