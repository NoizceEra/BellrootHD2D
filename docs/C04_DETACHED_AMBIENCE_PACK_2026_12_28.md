# C04.5 Detached Underroot/Plains original ambience payload (Wave 13)

Exact base: combined draft #840 `10ec620236da41fc50a902f8c2b991984ebfd2f7`; the latest Wave12 compiled Web engine/boot and separate far pack were used read-only. No runtime, main, authored art, audio generation/conversion, mixing, collision, placement or gameplay changes. Original OGG import/remap payloads move byte-for-byte only.

## Closed late consumer set

The actual boot archive census shows ten authored ambient beds (not synthesized/recreated) with exactly one path reference each in `Sfx.SETTLEMENT_BEDS`, exactly one real distant zone in `Sfx.WORLD_BEDS`, no other literal or preload consumer. The new splitter checks those exact keys, original paths, zone mappings and source runtime consumer set, failing if a new mixed or direct caller appears.

- Underroot: landing, hushbell, accord, archive, annex, vault.
- Great Plains: outerwatch (Great Plains — Outer Watch), windgrass, briarwood, highwind.

`Weather.zone_at` classifies the Underroot/Plains detached physical positions via established catalog/route flags. `Game._process` hands that actual zone to `Sfx.set_region`; no title/global eager beds are decoded. `Sfx._select_settlement_bed` loads that bed synchronously on request, sets original loop, and applies existing bus/volume/fade unchanged. Its missing-file fallback is left untouched, never required for legitimate arrival. Existing capital entrance requires far mount before fees/checkpoint/streaming; Underroot entry begins only at capital survey/watch/bridge/trade points; Plains is connected through completed Vault, Windgrass and exterior gates. Every genuine late or ambiguous Continue is blocked before loading, including coordinates outside the conservative starter bounds. Shared QA explicitly requires own isolated flags/profile and is not a normal public entry path. No new gate or save migration.

Retained BOOT: all contiguous mainland beds, mixed `lumenwater` (Tidebound Root Cellar / Siltbound Vault), early/shared `seedways`, `celestial_works`, `submerged_histories`, globally-openable `campaign_finale`, title and village ambience, all other existing assets. Source guard tests reject new consumer, mixed zone, changed exact path and direct key outside the tables.

## Exact actual archive measurement

Prior actual combined boot SHA256 `cb205306be04f5a9f1650638a1db81904c097640253aa8e3c059d0cf6cbee29f`, far SHA256 `eca801392d7d8b2378897a3ef6996bc47daaf1f935b5e72515f6ab49acb8bbd9`. Reconstituted resident + previous far entries in a private copy, invoked updated real `split()` on that combined pack, preserved all other optional packs. Replaced only corresponding existing HTML pack manifest/file-size markers (same build logic), no runtime GDScript or engine changes. Candidate is exact re-split diagnostic of original fresh export, not new full editor export/deployment. Coordinator must fresh-export integrated exact source before release.

| Metric | Prior | New |
|---|---:|---:|
| Boot PCK bytes | 69,413,148 | 68,151,356 |
| Far PCK bytes | 44,939,788 | 46,201,580 |
| Entries moved | — | 20 (10 original streams + import remaps) |
| Exact payload bytes moved | — | 1,259,495 |
| M25 strict essential decoded MiB | 104.193 | 102.989 |
| Local Brotli Q5 four essential files (bytes) | 74,112,489 | 72,962,500 |
| Local Brotli Q5 boot PCK only (bytes) | 65,732,724 | 64,582,739 |

Actual re-split package M25 passed 102.989/110 MiB, 68 files; full payload 215.965 MiB. Local Brotli Q5 reduction 1,149,989 B, not a public CDN transfer measurement. 35 MB compressed target remains open. Candidate boot SHA256 `b84c1e8233f5f6a6a52ac7200a3b6551489c0199f97643f33ae65f00f4cc6b`; candidate far SHA256 `4942f48553e422e24f9649dd2316bd9a26179ecabae2229df93f496f030d91c1`. Entire union membership and every other payload including UID bytes equal; only the 20 exact entries switched archives. Tests read existing stream metadata only, no audio generation or audio output.

## Final actual exported runtime checks

Native Godot 4.7.2 headless reading the actual Web PCKs in fresh empty working directories with dedicated disposable QA save root. Because native QA charter checks exact isolated filename and empty explicit world URL, use `underroot-wave03.json` and `--world-url=` (native only, assert endpoint empty; no connection). A first test with `--world-url=off` and different filename correctly denied native QA charter; corrected test only, no gameplay authorization change.

- Baseline Standard 121/121, baseline Lite 121/121; candidate Standard 121/121, candidate Lite 121/121 (484 total).
- Exact old/new audio metadata parity in each mode: ten original 32-second loops and actual recovered Highwind replay; same resource paths, lengths, loop/offset and Ambience bus. Game process selected the actual mapped bed at each real region arrival; tests do not directly call bed selection. All original packed audio bytes/remaps equal. No warnings/errors in corrected tests.
- Real pre-mount paid capital gate rejects without fee, player move, build or save mutation. True shape-valid late capital Continue held by title/direct gates with exact save preserved; copy/hash actual far mount and Continue succeeds to capital with same coins. Real Lower Roads from capital watch, five connected eastern survey gates, Vault eastern gate to Plains, Windgrass gate, real exterior gates to Briarwood and Highwind, then actual saved Highwind Continue. Shared refuge original and title/village/early/shared assets retained. Synthetic valid prior campaign receipts only for route fixture; no earned campaign or real browser/device claim.
- New source guards 5/5; existing export-filter audit PASS and 54/54 tests. Archive parity command: `python tools/test_detached_ambience_pack_export.py packs <prior> <candidate>`. Audio log comparison: `python tools/test_detached_ambience_pack_export.py audio <prior-log> <candidate-log>`.
- Coordinator fresh exact combined export and integrated regression still required. No main, production or public release.
