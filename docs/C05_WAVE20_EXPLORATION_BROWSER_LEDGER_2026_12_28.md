# C05 - Wave 20 exploration receipt and responsive shared progress ledger (2026-12-28)

Base staged #869 e00534870e922fd9d3a6570d8c82a2c250d0892c. The prior official compiled Web runtime ec01f6f2ebde9e4285a39c257121de2568f88ce2 is exact applicable source: #869 final child changes only evidence/docs tooling. Boot PCK SHA256 0349af8360034aa5047b19e534de5c4d847798dc34c82a13a7412143b2c57a68, WASM fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0.

## Reproduced client UI defect and fix

The original shared progress ledger offsets at widths below 620 place its actual combined minimum width of 313 outside the viewport: at 480x800 left=200, right=513; at 360x640 left=140, right=453. This clips both the pinned ledger and reward display. The actual compiled PCK Control geometry regression failed six of 29 checks (four narrow viewport overflow and two resize-centering checks). The source patch centers the ledger through live viewport resize, wraps long numeric status and quest labels and keeps its intended readable width without changing progression, save or network data. Native actual candidate Control checks 29/29 pass without errors. At 360x640 the panel is 320x389, x=20, y=34; desktop 1280x720 panel 320x389 versus baseline 313x389. These are actual Godot viewport checks with representative content; they are not physical-device FPS or a full-journal vertical layout certification. The real signed browser baseline screenshot shows the full authored journal is tall (fits the desktop screenshot); future compact scrolling/pinned visibility investigation remains open.

## Existing persistent realm scope and actual browser validation

The first signed actual browser pilot stopped cleanly on its incorrect assumption that existing living-world gathering and economy were advertised. The selected persistent realm deliberately advertises exploration_discovery_v1 but **not** living_world_v1 or economy_v1; neither capability is enabled or broadened for QA. The pilot report and failure screenshot are kept, not reclassified as success.

Corrected real single-browser D3D11 Edge run used an isolated PostgreSQL16 fixture (port 55540, restricted role and migration 16), synthetic signed identity, same 160ms round-trip delay, actual WASD, normal player commands, no synthesized gameplay packets or real accounts. It passed all 22 runner checks and 17 independently reclassified packet/DB/artifact checks. Raw report SHA256 06d93091587a150b1d47e1760b36fde405f02c19351a8f43b6bd104e70398ebc. Fresh character spawned x0.6/z1.8, then actual W/D/W inputs yielded acknowledged x1.9763200249671942/z-1.7990400652885445, inside the authored Root Fibre Patch discovery radius. Exactly one server_reward receipt, +12 XP / 0 Bells and no materials or quest/gear changes. Actual /quests opened a real visible server ledger, /gather and /inventory emitted neither unsupported gameplay message. Player returned to x0.6036800000667568/z1.9140800020694737 (outside the 4u radius), walked back to x1.9174400238990785/z-0.8017600471973428, and the one receipt remained unchanged. After deliberate isolated connection drop, the same original character rejoined and actual progression_state retained 12 XP; inventory and quest ledger unchanged, planted synthetic archive unchanged (runner digest), no legacy save transfers or off-origin, HTTP, browser or engine errors. Baseline real boot 56.164s on this desktop, not a physical device or performance target.

The actual discovery screenshot also surfaces a narrow unresolved wording issue: the authored material hint invites gathering/crafting while this restricted persistent realm has those capabilities closed. This is a separate future UI affordance/notice issue and not a reason to enable unreviewed features. No such feature change was made.

## Reproduction

Loopback fixture slots seven/eight/nine are separate owned marker-checked PG directories, ports 55539/55540/55541. Use only a new disposable fixture for each run. Explicit opt-in flags:

    BELLROOT_PERSISTENT_REALM_QA=1 BELLROOT_REALM_BROWSERCOMBAT_QA=1 BELLROOT_REALM_PARTYBROWSER_SLOT=eight sh tools/online_test/realmqa_partybrowser_pg_fixture.sh start
    python tools/online_test/persistent_realm_exploration_browser_qa.py --web PATH --out UNIQUE_PRIVATE_DIR --tag 20502
    python tools/online_test/verify_exploration_browser_receipt.py UNIQUE_PRIVATE_DIR/report.json --release-commit EXACT_SHA --pck-sha256 EXACT_HASH

Use same explicit fixture flags when stopping. Slot nine is reserved for exact integrated build. Test native compiled geometry with stock Godot 4.7.2 headless --main-pack <index.pck> --script <absolute tools/progression_ledger_geometry_smoke.gd> -- --world-url=off. The candidate source geometry uses --path <isolated source> instead of --main-pack. The browser uses exact existing runtime and ordinary game UI; the final integrated compiled browser/geometry rerun remains a separate gate. No main, production, hosted database or account changes.
