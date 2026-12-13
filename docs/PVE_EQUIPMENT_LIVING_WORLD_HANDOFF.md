# Equipment, Chorlings and living-world PvE — post-PvP handoff
Owner direction, 2026-12-13. This is a design/implementation handoff, not a shipped expansion.

## Baseline inventory
Static one-line catalog scan at d31b14a (not a complete runtime asset audit): {'material': 39, 'use': 12, 'gear': 99, 'story': 3}. Gear slot counts from same scan: {'cloak': 7, 'bell': 6, 'boots': 6, 'ring': 6, 'charm': 7, 'weapon': 31, 'armour': 21, 'head': 5, 'gloves': 5, 'amulet': 5}. Existing slots weapon, armour, head, gloves, boots, cloak, amulet, ring, charm, bell. Existing Chorling profile keys: lilychime, drizzlet, puffernote, mossbell, hushcap, cindersong, knockroot, thundersnoot, glimmermoth. Preserve IDs, save format, equip rules and gear album. Recount by runtime catalog and verify every icon, sprite rig, shop, drop and recipe before adding more. The owner reports refreshed Chorling art; inspect actual current assets and avoid overwriting them from an older checkout. This pass does not certify those images.

## World maturity, not premature power
Make even the starter town feel inhabited before the Bellkeeper arrives: practiced crafts, lived-in shops, paths worn by trade, home and work routines, seasonal regional ambiance and evidence of old histories. Later regions should deepen, not simply inflate, these systems. Give new players readable starter choices and glimpses of aspirational equipment, never automatic endgame stats. Keep return visits useful with local services, optional discoveries, cosmetics and sensible sidegrades.

## Equipment families (proposals)
| Region identity | Suggested families and uses |
|---|---|
| Chimecross and wetlands | Reedwoven capes, seed-and-shell charms, artisan field tools, rain-tuned starter weapons |
| Fogwood and frozen regions | Mistwood masks, insulated wraps, frostglass accessories, control and survival sidegrades |
| Storm Crown and Cloudgrove | Stormsilver blades, skyweave garments, windhook fittings, mobility and timing alternatives |
| Renaissance routes | Region-specific crafts, research tools, heirlooms and practical trade goods grounded in local quests |
| Lebellia | Civic guard uniforms, court accessories, artisan insignia, service and crafting equipment |
| Underroot | Brass and mineral kits, lantern fittings, protective expedition armor, relic implements tied to exploration |
| Outer Realms | Roadwarden attire, travel cloaks, survey charms and frontier variants, earned from existing local activities |

Use the five calling weapon families plus current learnable/free-mix abilities. Expand horizontal choices across existing slots before adding schema or equipment slots. Cosmetic wearables must not change combat statistics; separate appearance from gameplay where current implementation supports it, otherwise design migration explicitly. Distinct visual silhouettes, material origin, descriptive lore, acquisition purpose and trade/craft loop for every item. Balance rarity, level requirement, cost, dismantle yield and supply; no infinite vendor/craft/reward loops. Preserve old IDs and achievements. Legendary equipment should be memorable and scarce, not invalidate the whole catalog. No unapproved canon claims in item descriptions.

## Chorlings
Treat the updated designs as the art baseline. Audit profile IDs, journal portraits, battle sprites, evolution variants, color/size consistency, animation directions, transparent edges, mobile readability, audio, spawn ecology and UI. Each companion needs a clear support role, recognizable field behavior, a discoverable habitat, understandable bonding and useful but bounded abilities. Improve discovery, interaction, bonding and creature personality within the current companion rules rather than adding generic recolors. Avoid mandatory companion grinding and permanent PvP combat bonuses. Keep companion resource, ownership and equip checks server-authoritative where shared.

## Shared combat PvE
Reuse stable ability intent, hit/collision checks, cooldown and energy primitives, telegraph presentation and confirmed effects from PvP where semantics genuinely match. Retain PvE-specific health, damage scaling, enemy AI, gear/talent progression, encounter rewards and persistent quest authority. Enemy kits should telegraph, counterplay, move with purpose and respond predictably; avoid just raising HP. Give regional enemies behavior that reflects habitat and lore. Bosses need readable phases, fair windows, meaningful rewards and a reason to exist in the story. Maintain solo viability and group scaling without forcing PvP. Test fresh characters, natural gear, all five callings, status effects, encounter reset, death/recovery, loot idempotency, reconnect, mixed PvP/PvE isolation and Standard/Lite physical-device performance.

## Three-stream delivery after PvP
Narrative: chapter rubric and clue ledger before rewriting; item lore and encounter objectives follow approved continuity. World/content: audit art and catalog, then coherent regional gear families and Chorling polish, integrate existing recipes/shops/loot. Combat: audit existing PvE controller and encounter contracts, then improve a representative chapter end-to-end before rolling through remaining regions. Freeze asset IDs and save schema until cross-stream review. Use original cozy audio and authored ambient variation; no new paid assets or services without approval. No claim of shipped content until exact source/asset tests and playthroughs pass.
