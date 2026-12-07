# Bellroot Icon Style V2 — Complete 220-Skill Art Integration

**Date:** December 7, 2026 (Mountain). **Branch:** single canonical `main`. **Owner direction:** continue the approved simpler icon style shown in the original 5×2 reference.

## Integrated source-art status

**220 / 220 active ability textures** are source-backed Style V2 pixel emblems, **44 per calling**: Bellstaff, Bow, Blades, Hammer and Windhook. The prior 50 base icons (ability IDs 0–7 and 24–25) remain byte-for-byte intact. The new 170 are advancement skills (IDs 8–23 and 26–43) for the five callings, all installed as standalone 64×64 PNGs at the exact existing `art/storybook/icon_skill_<calling>_<id>.png` paths.

The additional 170 icons were cropped from original AI-generated class-specific pixel-art sheets following the approved restrained gold frame, dark backdrop, silhouette and color conventions. Two supplemental icons per calling were sourced from a matching generated sheet. **They are not 170 individually painted commissions**: some motifs are symbolic interpretations of the underlying ability and some are visually similar within a calling. A future targeted art-direction review can refine semantic accuracy without modifying skill IDs. The only use of Canva was as a transient high-resolution media-transfer bridge. Game assets are local PNGs and do not depend on any external URL.

## Visual proof

![Complete 220 ability texture catalog](images/icon_v2_220_catalog.png)

![Actual Godot 4.7.2 Storybook Skills interface showing newly imported advancement-skill icons](images/icon_v2_220_advanced_in_game.png)

The gameplay screenshot is captured from a real native Godot OpenGL compatibility-renderer session with the Skills panel scrolled to advancement abilities. It is not a composited promotional mockup.

Class-specific catalogs:
- [Bellstaff — 44](images/icon_v2_44_bellstaff.png)
- [Bow — 44](images/icon_v2_44_bow.png)
- [Blades — 44](images/icon_v2_44_blades.png)
- [Hammer — 44](images/icon_v2_44_hammer.png)
- [Windhook — 44](images/icon_v2_44_windhook.png)

The earlier [50 base-icon catalog](images/icon_v2_50_catalog.png) and [native Skills screen](images/icon_v2_50_in_game.png) remain available as historical evidence. A fresh all-skill in-game Godot screenshot and Web export are separate release gates from these static contact sheets.

## Reproducibility and identity

- `tools/skill_icon_catalog.json`: authoritative real ability names, class-local IDs, mechanics and progression.
- `tools/icon_v2_candidate_manifest.json` and `tools/icon_v2_batch02_manifest.json`: the first ten approved icons and following 40 base artwork sources.
- `tools/icon_v2_advancement_manifest.json`: all 170 original advancement PNGs, source paths, individual SHA256 hashes and actual skill identities.
- `tools/icon_v2_active_manifest.json`: authoritative 220 installed images with saved source and runtime paths and hashes.
- `tools/install_icon_v2.py`: reproducibly installs all 220 source images into their assigned Godot gameplay textures, verifying catalog name, SHA256 and 64×64 format.
- `tools/register_icon_v2_advancement.py`: one-time staging from the transferred original PNGs; not required to build the checked-in project.
- `tools/verify_icon_v2.py`: checks installed file bytes against their source art, catalog names and 220 unique 64×64 actual image contents.
- `tools/build_icon_v2_full_atlas.py`: builds the 220-labeled catalog and five 44-icon calling boards from actual runtime textures.
- `tools/icon_v2_smoke.gd`: loads all 220 textures in Godot and checks ability name, stable ID, format and 44-per-calling coverage.
- `tools/generate_skill_icons.py`: protects **all 220** approved icon paths and will not regenerate old fallback glyphs on top of artwork.
- `tools/import_illustrated_skill_icons.py`: deliberately protects all V2 source-backed paths from historical 50-image importer overwrites.

## Compatibility

The game still resolves all icons through the existing `scripts/skill_art.gd` convention. No ability name, ID, class, advancement choice, perk, cost, cooldown, damage, resource use, hotbar slot, touch gesture, save schema, character progression, quest, multiplayer or story logic was edited for this art pass.

## QA and remaining acceptance

- **Asset source/identity audit:** all 220 exact runtime-vs-source images, 220 unique pixel identities, 64×64 sizes and stable ability name/ID mapping; verified after re-running both legacy generators to test overwrite protection.
- **Passed, Godot 4.7.2:** engine-level V2 icon smoke loaded all 220 at 64×64 (44 per calling), plus the original 50-base smoke, all-five-calling Skills/HUD/mobile/borrowed-kit smoke, combat expansion, 70-talent save/Continue roundtrip and **full native selftest 462 passing checks / 0 failures**. Editor asset import reported zero blocking errors.
- **Passed, Web release export:** `D:/tmp/bellroot-v2-220-web/index.html` with `index.pck` of **60,769,356 bytes**. Native OpenGL compatibility-renderer advancement-Skills capture was successful (a renderer-specific depth-of-field warning is nonblocking).
- **Passed, regeneration guard:** both the legacy illustrated importer and the procedural icon generator preserved all 220 installed V2 images, followed by the exact source-hash and pixel uniqueness verification.
- **Production:** a push to `main` alone is not proof that Vercel finished a successful production deployment. Inspect CI/deployment status at the exact Git commit.
- **Art polish remaining:** review 220 icons at 32px and 40px, replace overly similar emblems or thematically ambiguous skills with bespoke variants, and perform physical iPhone/Android browser and accessibility QA. These are separate from completion of this 220-image import.
