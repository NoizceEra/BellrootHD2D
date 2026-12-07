# Level-50 feedback: first playable pass

**All-class combat depth wave:** [Playable tier-specific traits, skill effects and pixel-VFX gallery](COMBAT_DEPTH_ALL_TIERS.md). Each of the five playable callings gains three new paid specialization talents at starting tier, level 16 and level 40, integrated into real SkillPanel purchases and existing build saves. All 45 advanced identities and 90 advanced actions retain their stable IDs. Effects now select distinct existing pixelfx sprite sheets by calling and advancement tier; no new species or incompatible save fields.

- At both level 16 and 40, a chosen advancement gives its existing signature and a new tactical skill. Previous path IDs and skill IDs are unchanged. The new skills also appear for existing advanced builds. Six new advanced talents span Fury, Guard, and Flow. Ordinary cross-class learning and weapon proficiency are unchanged.
- Dungeon formations now rotate between Vanguard, Pincer, Chime Lanes, and Rune Wake. Read floor markings and step out before they resolve. Room rewards, guardians, and checkpoints still work as before.
- Monster drops feed three refined components, four brews, and three forge sidegrades. Select Dismantle at a forge to preview salvaged materials before consuming a spare item. You cannot dismantle equipped-only gear or quest items.
- The six far lodges now have keepers, supplies, and one-time commissions. Three lodges have repeatable worktables.
- Large background trees outline the ground map without changing travel boundaries. Cloudgrove adds Galecrest Verge and a bridge; the new foes are variants using existing creature art.

For the isolated level-50 launcher, use --preview-level50 and set BELLROOT_QA_SAVE_ROOT. It creates a separate level50_preview.json on first launch and does not load or overwrite the normal save. Press K for skill, talent, and advancement choices.
