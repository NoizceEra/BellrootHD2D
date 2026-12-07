# Illustrated Skill Icons — Batch 01 (December 6, 2026)

## Scope and provenance

**50 original AI-illustrated pixel-style icon images** are installed as real imported Godot PNG textures at 64×64: **10 per calling**, for all eight original calling abilities (IDs 0–7) and the two new calling abilities (IDs 24–25). The other **170** calling advancement icons remain on the existing procedural art pipeline pending new illustrations.

The source was the user-approved **Bellroot Skill Icon Collection** illustration sheet. Its individually cropped original PNGs were transferred from this conversation into the authorized Windows game machine using a temporary media conduit. The transfer was checked at the original 64×64 pixel resolution (with the original Bellstaff example matching its source pixel digest exactly). The delivered PNGs were copied **byte-for-byte** to the project's existing texture paths. There is **no Canva/CDN/network dependency in the game**: all imported textures reside inside the Git repository and Godot export.

The illustrations are separate pieces cropped from a generated composition, **not 50 independent commissioned paintings or native 128×128 art masters**. The current mapping is visually curated; a few symbolic images are interpretive rather than a literal depiction of a skill. More targeted skill-specific illustration can be undertaken later.

![Illustrated icons with final ability labels](images/illustrated_skill_icons_50_preview.png)

![Illustrated Bellstaff icons in the running native Godot Skills screen](images/illustrated_skill_icons_in_game.png)

## Stable ability assignments

| Calling | Source illustrations 01–10 map to |
| --- | --- |
| Bellstaff | 0 Chime Strike; 1 Mending Peal; 6 Hymn of Renewal; 2 Resonance Point; 5 Guarding Note; 24 Cradle Song; 3 Clear Chorus; 4 Daybreak Ring; 7 Aegis Peal; 25 Bellflower Field |
| Bow | 24 Reed Barrage; 1 Volley; 5 Burr Scatter; 2 Piercing Gale; 3 Tumble; 6 Dusk Mark; 4 Sleet Arrow; 0 Ricochet Shot; 7 Thunderfall Shot; 25 Thistle Step |
| Blades | 1 Clapper Flurry; 25 Sparkskip; 3 Quickstep; 24 Ringing Feint; 4 Spark Fang; 0 Twin Clap; 6 Mist Hop; 2 Thunder Rush; 7 Silent Knell; 5 Static Guard |
| Hammer | 0 Toll; 3 Bulwark; 1 Shockwave; 4 Groundbell; 24 Boulder Toss; 5 Second Breath; 6 The Great Toll; 2 Sunder; 7 Doomstroke; 25 Mossguard |
| Windhook | 0 Hook Lash; 5 Frost Cyclone; 2 Skyfall; 6 Eye of the Gale; 4 Squall; 1 Gale Yank; 24 Whirling Hook; 25 Rime Gust; 3 Updraft; 7 Meteor Hook |

The authoritative per-ability mapping and individual pixel digests are in `tools/illustrated_skill_icon_manifest.json`.

## Game integration and protection

- All textures replace existing `art/storybook/icon_skill_<calling>_<id>.png` paths used by `scripts/skill_art.gd`. No skill IDs, loadouts, ability stats, saves, hotbar references, touch icon references or combat logic are changed.
- `tools/import_illustrated_skill_icons.py --import-from <source-directory> --preview` imports byte-identical sources and checks metadata and per-icon hashes. Without `--import-from`, it verifies the already checked-in game files and may generate the preview with `--preview`.
- `tools/generate_skill_icons.py` explicitly **skips** all 50 manifest-listed illustrated targets, so rerunning the existing procedural generator will not overwrite the new art. It still generates the remaining 170.
- `tools/illustrated_icon_smoke.gd` validates original ability names/IDs, Godot texture imports, dimensions and 10-per-calling coverage. Existing `tools/skill_identity_mobile_smoke.gd` verifies the same shared texture paths in HUD, touch and Skills UI.

## Quality and remaining work

- **Passed:** Godot 4.7.2 native editor import; all 50 illustrated resources load at 64×64 and correspond to actual skill names and IDs.
- **Passed:** 220 distinct icon files; all 50 illustrated pixel digests match, even after rerunning the generator (which regenerated only the other 170).
- **Passed:** illustrated-icon smoke, five-class Skills/HUD/mobile smoke (including portrait layout), 5-class combat expansion smoke, 70-talent-purchase save/Continue smoke, Briarhand UI smoke, touch-layout smoke and the **458-check full native selftest (zero failures)**.
- **Passed:** Web release export with a 55,975,176-byte `index.pck` and native OpenGL compatibility-renderer Skills screenshot showing the illustration inside the actual parchment UI.
- **Outstanding:** physical iOS/Android browsers, real-device performance and owner art-direction acceptance. A compatibility-renderer depth-of-field warning is nonblocking.
- Illustrate the remaining 170 abilities, then independently art-direct advancement/talent/status icons.
- The new icons are intentionally framed and opaque, like the source art; do not strip their border or apply unsuitable alpha masks.
- Release status belongs to PR #25 until merged and deployed; importing into the branch does not imply production is updated.
