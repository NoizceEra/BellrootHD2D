# Travel stability wave - 2026-12-15

Base: 10501db04659f14591bce0f04d9f9b425d738973 (travel hotfix PR 38).
Scope: no unrelated content, production, multiplayer server, or swarm worktree changes.

Changes:
- Ordinary paid waystone ferries now require a departure checkpoint, reject overlapping staged travel, and roll back position and fee if arrival checkpoint fails.
- Normal region switching detaches outgoing region geometry before constructing the destination; staged travel additionally yields to let queued resources retire.
- Added native journey and offline browser-contract smoke tests.

Evidence on Godot 4.7.2 and Playwright 1.62 / Edge:
- travel_stability_smoke.gd: 13/13 ownership, cancellation, frame-slice checks.
- travel_journey_smoke.gd: 37/37 checks, including two Cloudgrove round trips and Lebellia-to-Cloudgrove, duplicate request denial, failed departure save, exact fees, destination residency, arrival save.
- travel_browser_smoke.py: 24/24 checks on actual shell travel handlers in an offline fixture; synthetic graphics events, diagnostic persistence and bounded ring, recovery overlay, mobile viewport.
- Latest lite native trip: 1232 destination children and 27 staged Cloudgrove build slices; second visit reused the same scene size. Maximum observed slice 94.669 ms in the capital test, 212.075 ms in the preceding trip. These are native timings, not mobile WebGL performance.
- Native journey exits 0 but reports resource leaks at shutdown (11 material RIDs, 3 shader RIDs, 13 texture RIDs, 50 ObjectDB instances and 4 resources still in use). Investigate independently; no clean-memory claim.
- No actual Godot WASM execution, physical phone reproduction, full native certification or multiplayer certification in this wave. No production promotion.

Reproduction: create a new empty directory outside the checkout, set BELLROOT_QA_SAVE_ROOT to it, clear BELLROOT_WORLD_URL, and run:
    godot_console --headless --path . --script res://tools/travel_journey_smoke.gd -- --qa-staged-cloud --qa-staged-capital --qa-mobile-capital --lite
    godot_console --headless --path . --script res://tools/travel_stability_smoke.gd
    python tools/travel_browser_smoke.py --channel msedge
The native journey refuses to run without the explicit isolated save root. Browser fixture blocks all external requests. Do not use real character saves.
