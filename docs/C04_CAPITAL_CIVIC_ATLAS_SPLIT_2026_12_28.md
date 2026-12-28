# C04.3 Lebellia civic atlas split (Wave 8, Dec 28)

Exact parent draft #838 ff18272af06559025d6a237ecceb472a983746c9. Web package membership only, no runtime/native settings, original art pixels, routes, world geometry, collision, RNG, save, fee or authority changes.

## Dependency and role audit

The boot export held 25 explicitly capital-only guard/resident sheets: 12 species-specific armor (frog/owl/rat/turtle times aegis, marshal, watch), four baked guard bases, baked Nella/Clove/Skip sheets and six corresponding legacy resident-init hero sheets (no legacy rat; rat uses dimensional substitute). The builder's capital civic routes and capital-only records use these after Lebellia is streamed. The named legacy sheets are used by Willow._resident before the actual converted atlas attaches, so they are included together. The fallback baked rat guard is also used by the capital-only Rime/guard resolution. Source/content consumer scan finds only capital species conversion, Lebellia civic life, capital rows of shared settlement activity/commons/courts, and the Lebellia population/armory JSON. New consumers fail the split audit; shared-region tables' references must remain under the capital rows. The existing Wayfarer Gate demands the later pack before traveling or charging; genuine late saved heroes retain the existing gate.

No broad roam_ pattern. Generic common and all shared civilian/companion variants (including Lite's four substitute sheets) remain resident; no hero class, player wardrobe or shared VFX alteration. Exact 25 sources, all must be in export, none hard-preloaded.

## Actual fresh export and byte parity

Official pinned Godot 4.7.2 ed1daf0bf. Runtime/export commit 1b9cb9410e01cc06667c03dbb695125238f8f03b; old fresh output preserved separately; reused isolated import cache, no generated import metadata staged. Strict M25 passed fresh 68-file output:

| Metric | Prior draft | Wave 8 |
|---|---:|---:|
| Bootstrap PCK bytes | 72,281,620 | 70,385,468 |
| Later PCK bytes | 41,893,348 | 43,789,500 |
| Essential decoded MiB | 106.928 | 105.120 |
| Local Brotli q5 essential bytes | 76,675,138 | 74,772,911 |

Moved exactly 50 entries (25 original imported atlases/remaps), 1,890,141 raw payload bytes, all SHA-256 identical. All prior far entries unchanged; all other boot entries unchanged apart from external fixture UID cache. Boot SHA 3992069cc84fccc4120d675c10818a2863a327e096efab67777e73c395f3ed67; later SHA d834df2ff6c54b03310a5662f6883448874c465dab80bef4db7edf4a59fe0f0c; WASM SHA unchanged fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0, prologue/chapter1 unchanged. Full payload 215.795 MiB. Added far bytes equal decoded boot saving. These are local q5 diagnostics, not actual hosted wire or physical-device load timing; ~35 MB initial target remains open.

## Actual exported boot/route/art verification

Run external script `capital_civic_atlas_pack_smoke.gd` from empty work directory against exact exported boot + far PCK with isolated new save, no shared endpoint, synthetic gate receipt only (not earned campaign evidence). Standard actual engine **2231/2231** exit 0. All 25 sources absent in boot, common fallback sheets available; actual Wayfarer Gate plus paid travel refused without changing position, fee, save or creating capital; exact PCK copy/hash/mount; real Wayfarer Gate reaches capital; complete original 111 converted resident roster, 12 species-specific armor, 24 distinct citizen variants; original atlas resource path, 80x80 sprite region, original nearest filter, all eight movement/reduced-motion directions; all moved baked/legacy atlases decode exactly; correct return position/coins. Diagnostic headless boot 7393 ms, mount 15 ms (not browser/device timing).

Actual archive parity rerunnable `python tools/test_capital_civic_atlas_pack_export.py <prior export> <new export>`. Exact local SHA-256 receipts: Standard 7AC4FAF8A2BF873D7570FBA440956A56F4CDC8FDEA50B235D1710F348BE90B0F; byte parity 471989E4AE16A851AF3D842503A94F88468EF2E50EFF3B2550B6D69CB9340712; local Brotli 6EF7B2EC06D4A39E8C09466A38695C1A1466E481856F41439CFC9AF8B693A5DD; M25 8A09F08AB567114A7FFA043D95EA79075BDC17F0B89EF3FCC5E7CE32FB4120C4; export A2E0FF5387FE1E659B22EB3879BC979A81816982D65C99CFF5D903868DD47562.

Draft-only candidate, no owner checkout or main/public production promotion.

Lite/mobile-capital actual native fixture ("--lite --qa-mobile-capital"): **1845/1845** exit 0: all 91 converted residents, 6 distinct Lite uniforms, 24 later resident identities, exact four shared Lite substitute atlases, same 25 delivered original sheets and full animation/reduced motion tests. Diagnostic headless boot 8527 ms/mount 15 ms; not physical phone metrics. Standard + Lite 4076 actual checks. Lite log SHA 3381BEFBFC413780386C0B53D2B559B5F8BA76F0478A9AA336E4A2E9D1AADC04.
