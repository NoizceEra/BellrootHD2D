# Regional original wearables — volume expansion
2026-12-13 | Godot HD2D | Base 23675713324970fac12c1e559dae17d7a260b5b5
Owner direction: add 2–3 times the current amount, never reuse clothing artwork or recolor old pieces. This wave adds 18 to six, total 24. The existing animation rig is reused; all equipment meshes are newly authored.
## New collection
### innerroads
- **Kiteweaver Tunic** — Wind-held sailcloth and a knotted side sash leave the casting arm free. Tier 1, level 6; forge materials 3 kite_membrane, 2 feather.
- **Rimeglass Jack** — Glasswater rime ribs protect a padded travel jacket. Tier 1, level 6; forge materials 3 rime_quill, 2 mist.
- **Thunderkeel Plate** — A peaked storm keel and swept pauldrons channel the force of a crossing. Tier 1, level 6; forge materials 4 spark, 2 shard.
- **Kitecrest** — An open crown with two wind-cut fins and a silver clasp. Tier 1, level 6; forge materials 2 kite_membrane, 3 feather.
- **Sailwing** — Two independent sail panels are held by flax battens. Tier 1, level 6; forge materials 3 kite_membrane, 2 wickthread.
- **Rimeclasp Sandals** — Faceted soles, wrapped ankle straps and a raised heel fin grip frost. Tier 1, level 6; forge materials 2 rime_quill, 3 bark.
### lebellia
- **Inkscribe Coat** — A split archive coat with scroll pockets and the crossed sash of a scribe. Tier 2, level 12; forge materials 3 lapis_drumskin, 2 amber_reedglass, 3 mist.
- **Chorusmarshal Doublet** — Quilted civic diamonds and gilded epaulettes mark a marshal of the chorus. Tier 2, level 12; forge materials 4 lapis_drumskin, 4 feather, 2 shard.
- **Council Aegis** — Brass arch plates and an enamel medallion echo the council halls. Tier 2, level 12; forge materials 4 amber_reedglass, 4 shard.
- **Quill Circlet** — A pen-nib crest recalls the keepers of testimony. Tier 2, level 12; forge materials 2 lapis_drumskin, 2 amber_reedglass.
- **Banner Drape** — A notched civic banner, embroidered diamond and two separate clasps. Tier 2, level 12; forge materials 3 lapis_drumskin, 3 wickthread.
- **Procession Sabots** — Carved wood, lapis toes and gold straps for the kingdom processions. Tier 2, level 12; forge materials 3 amber_reedglass, 4 bark.
### underroot
- **Mothlight Smock** — Folded dust cloth and a shuttered chest lamp for a dark survey. Tier 3, level 22; forge materials 3 fossil_frond, 3 lantern_amber, 4 mist.
- **Archive-Spine Harness** — Fossil ribs brace a rear record frame and copper straps. Tier 3, level 22; forge materials 4 fossil_frond, 2 veinlight_scale, 3 shard.
- **Veinlight Bastion** — Interlocking slate blocks and illuminated mineral seams form a salvage bastion. Tier 3, level 22; forge materials 4 veinlight_scale, 2 fossil_frond, 4 shard.
- **Lenswarden Hood** — An open-faced survey hood bears an asymmetric amber inspection lens. Tier 3, level 22; forge materials 2 veinlight_scale, 2 lantern_amber.
- **Lanternfold** — Segmented protective panels fold around separate copper hinges and lamp clasps. Tier 3, level 22; forge materials 3 fossil_frond, 3 wickthread, 2 lantern_amber.
- **Boregrip Boots** — Cleated toe blocks and reinforced heel armor grip the deep routes. Tier 3, level 22; forge materials 3 veinlight_scale, 3 bark, 2 shard.
## Delivery and integration
- 18 new geometry designs in tools/field_wardrobe_models/regional_original.py.
- 144 new 1200×640 full color/depth sheets (4 pose families, 8 directions, 15 frames; 8,640 color animation cells and 8,640 corresponding depth cells).
- 18 unique inventory icons generated from the new rendered equipment. No replacement of prior artwork; 162 new PNG files.
- 18 stable item IDs, 18 forge recipes using canonical material IDs; six Inner Roads items stocked by the tinker. Lebellia and Underroot are recipe-only; progression requirements are 6/12/22, stat budgets provisional pending normal-play balance. Lore is included in the item descriptions.
- 12 armor × 4 head × 4 cloak × 4 boots = 768 possible four-slot equipment combinations, excluding empty slots and existing cosmetics. Codec-tested all 768; tested cross-region armor/cloak composition for all 48 armor/cloak pairs. Not all 768 were visually rendered.
## Verification
- Blender cast geometry 2,160 bounds checks, no overflow. All four complete render jobs 18×120 frames, nonempty and registration/alpha-depth parity checks in renderer passed.
- Clean isolated Godot import succeeded. Full expanded isolated smoke: 4,403/4,403, no script errors or failures, before description-only change. Final catalogue-only smoke after description addition: 1,307/1,307. Last full-suite rerun timed out at 30 seconds; not a final full-suite pass. Prior Chimecross test narrowed to its six items to preserve its scope; not rerun here.
- No whole-game selftest, actual story-earned acquisition, visual human review, physical device, save/load, hosted/shared-world acceptance, or live deployment verified. No independent worker claim. Source integration isolated from dirty active checkout; candidate remains local and production unchanged.
## Milestones
Chimecross 6/6, Inner Roads 6/6, Lebellia 6/6, Underroot 6/6 locally authored/rendered and tested. Great Plains 0/6. 24/30 initial design target = 80%; W1–W6 full-game certification remains open. Do not interpret this as campaign certification.
