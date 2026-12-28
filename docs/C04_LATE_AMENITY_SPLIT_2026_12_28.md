# C04.3 Detached-region amenity scene split (Wave 9, Dec 28)

Scope: dependency-safe Web boot transfer reduction off exact #838 8e1526384ed5cc6854a2f1f5c07eb9f6acb759f6. No game/runtime, native configuration, pixel/model/collider, placement, RNG, travel, save, or authority changes. External main not merged.

## Exact ownership audit

40 explicit GLBs across disconnected regions: Cloudgrove clifffall art, sky districts, sky/fen wagons and waystations, regional court and quiet corner variants, exclusively late meals, market and hospitality furniture, Perch Inn and Hearthroot Inn room scenery. Actual Willow hinterland wagon/stations live in its distinct Lilyglass Fen stream (reachable only through the Willow ferry and local skiff). Generic mainland arts, Willow housing shared by mainland marsh lodge, generic lanterns, starter court/quiet corner, mixed shared kits and unused replaced Willow district GLBs remain in boot. No whole-folder late glob.

The splitter pins exact region/room amenity names, folder-consumer sets, hospitality/commons/garden and hinterland wagon/district lookup tables, hard-preload and source-presence fences. Regional scene builders (cloudfall, hinterland, courtyard, retreat and hospitality) are unchanged. Existing Sky Ferry, Wayfarer Gate and mainland Willow ferry enforce later-pack demand before departure; saved late heroes remain fenced. The split preserves original resource IDs and geometry bytes.

## Actual fresh export and byte parity

Official Godot 4.7.2 ed1daf0bf. Export source commit 8f288c647b53935889218f1cd19a18791cf47837. Old fresh output preserved separately; reused isolated import cache, no generated import metadata staged. Boot-title smoke and M25 passed with a clean 68-file output.

| Metric | Prior draft | Wave 9 |
|---|---:|---:|
| Bootstrap PCK bytes | 70,385,468 | 69,234,764 |
| Later PCK bytes | 43,789,500 | 44,940,204 |
| Essential decoded MiB | 105.120 | 104.023 |
| Local Brotli q5 essential bytes | 74,772,911 | 73,931,840 |

Exact 80 scene/remap entries (40 original GLBs), 1,141,366 payload bytes moved byte-for-byte. Every old far entry identical, every other boot entry identical except external test UID cache. Boot SHA 1a270c73e59a1014f0ccc0d262eb93c848dc7cf1dd0c199987bac0eaa855ec2f; later SHA 090fafaecee1ac4681cae77e0557455cb3d9f96cc93347af678e2cfc10b977db; WASM SHA unchanged fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0; chapter1/prologue unchanged. Full payload 215.795 MiB. Local Q5 diagnostic is not hosted actual wire, and the ~35 MB initial target remains open. Deferred pack grows by the decoded boot bytes saved.

## Actual boot/far scene and route verification

External `late_amenity_pack_smoke.gd` executed from empty workdir against exact boot PCK/far PCK with isolated new offline QA save. Standard 163/163 and Lite/mobile-capital 163/163 exit 0. Combined 326 checks: all 40 GLB resources absent from boot, mainland shared props present, actual starter court and quiet corner intact; all three real disconnected departures refuse missing pack without changing player position, fee, checkpoint bytes or building destination; actual far copy/hash/mount; real Willow ferry, local Fen skiff and return; actual Sky Ferry/Perch Inn and return; actual Wayfarer Gate/Hearthroot Inn. For every moved scene, actual live region/room tree contains original PackedScene instance by exact resource path with nonempty original mesh surfaces, no fallback proxy. Synthetic gate receipts only (not earned progression). Initial external fixture audited Fen under Willow root and return interaction priority; corrected to actual Fen skiff/scene and actual Willow return method. No shipped source or archive change required.

Headless diagnostics Standard boot 12117 ms / mount 17 ms; Lite 10574 ms / mount 14 ms. Not comparable browser or real-device timing. The exact read-only archive parity test is `python tools/test_late_amenity_pack_export.py <prior export> <new export>`. Local receipt SHA-256: Standard 19A8ED0B946BF607F5771B8709B750E448E7595643AE83493D1980A297A128F0; parity 0C639FF9AF24FD8B3ED184CBFEE7CC6EB87B78A85116A6A4A9DAC4C2DB1ACDD7; Q5 A2B1AB62970BA3A3938BFC17D3B1306A362EED174FEE1FAD985F626A5AA1CD25; M25 C0F64D6AEFD231B76B1528084BCEA3915D1EE7649B48776F8DB321D731FFF834; fresh export CAEA1A751E1E1F2E9F493CDCFFAC70DCFD51BE2F826313290632073AC7C61715.

Candidate only. No main/owner checkout or production changes.
Lite fixture SHA B26B6DDA971CF1648BDA9FDE3BF7477E9C1207C9204AF997ECAAF8B27B81E17D.
