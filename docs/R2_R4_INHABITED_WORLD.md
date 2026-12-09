# R2/R4/R5 — Inhabited World and Wardrobe Expansion

Baseline f11e9a4. Four additional native furnished interiors appended to existing room indices (21–24) and door locations; existing save indices unchanged.
| Region | Place | Door X/Z | Interior resident | Outdoor resident |
|---|---|---|---|---|
| Chimecross | Sunleaf Tailor | -16/-7 | Thimble | Pipkin |
| Cloudgrove | Moonweave Reading Room | 41/-170 | Quill | Nettlewing |
| Reedmarsh | Reedwatch House | 134/-43 | Pondlet | Rill |
| Amber Fields | Amber Seedbank | 137/33 | Saffron | Pollen |

Reuses native atelier/archive/bellhouse/greenhouse furnishings and established NPC sprite sheets. New signs, planters, paths, lore and eight NPC dialogue records. Four outdoor NPCs use the existing short walking routes and stop when spoken to. These are local native NPCs/interiors, not persistent synchronized multiplayer NPC routines or shops. No new species made playable. Three shared-region building footprints match the native house collider dimensions and are tested for standability and entry access. Cloudgrove walkable-union check now also rejects these explicit solid blockers. Server collision map still does not export every native solid object. Studio map shows new building labels/blockers; native room authoring remains in Godot.

## Wardrobe expansion
18 new authored palette variants: Amberplate, Moonweave Coat, Rosewood Cloak, Amber Breeches, Moon Trousers, Brassstep Boots, Frost Treads, Sunleaf Circlet, Twilight Cap, Amber Greathelm, Moonstone Mask, Silver Spectacles, Amber Whistle, Moonfire Staff, Sunleaf Blade, Moonweave Bow, Amber Maul, Silver Reedhook. 57 color sheets + 57 matching depth sheets, 8 directions × 15 animation frames. Reuses existing silhouettes/depth; these are new colorways, not newly modeled silhouettes. Regenerate with tools/build_refinement_wardrobe.py (Pillow). Existing original color/depth images unchanged. 40 choices in 7 slots, three new ensembles (Amber Artisan, Moonweave Traveler, Rosewood Sentinel). The persisted staff slot now supports cosmetic matching-family weapon skins; existing staff choices remain valid. Weapon mismatches are retained in local wardrobe but not rendered/transmitted. Server validation rejects forged or mismatched IDs. Older client decoders ignore unknown choices and base look remains compatible. All appearance choices remain cosmetic and independent of equipment ownership/stats. Studio Asset Library supports the field wardrobe sheets. Preview generated with actual Godot compositor, see [wardrobe gallery](images/refinement_wardrobe_ensembles.png) (rows: Amber Artisan, Moonweave Traveler, Rosewood Sentinel).

## Acceptance and scope
- Content compatibility pass, 164/164 backend full regression, focused settlement and appearance tests, isolated Studio API apply/security test. Godot import passed. Initial native run found a stale 24-target reachability count with no unreachable target, updated to 26 without changing reachability criteria. New wardrobe pixel and family checks, all new doors, lore, exits, residents and preset stat neutrality passed in initial run.
- Native/Web final validation and visual captures recorded separately. No production schema migration, production data mutations or manual deploys; R1/R9 recovery and matched release gates remain HOLD. Native graphical assets are palette variants, not new monster models or wholly new animation rigs. Persistent player housing, authored event graph, guild halls/professions, full solo talents, new terrain maps and synchronized NPCs remain open.

## Next
Expand with unique new Blender models and silhouettes, more populated districts and terrain/connected maps with shared collision exports. Use Studio for native room/actor authoring only after one stable declarative contract exists. Complete visual/physical device checks, multiplayer indoor transition design, production recovery and staging before public rollout.

## Final acceptance
512/512 native assertions, 164/164 backend tests, Godot import and Web export exit 0, shared Web entry check passed. Studio isolated API and Edge workbench smoke passed. Eight actual in-engine captures reviewed; [settlement exterior/interior gallery](images/refinement_settlements.jpg). Compatibility-renderer depth-of-field warning observed; captures otherwise succeeded. No hosted/device certification. All new wardrobe PNGs and depth PNGs explicitly staged with their new import metadata; old asset/import worktree changes excluded.
