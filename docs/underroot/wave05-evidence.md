# Wave V - Echoes of the Deep

Code checkpoint: 0aa04973d2f11217d941d189f093a843cc6344ae

- Reused Bellroot native atlas dimensions (80px garment color/depth; 96px ordinary enemies, 192px boss; 8 directions x 15 frames). Eight garment palettes and original woven patterns, existing silhouettes/depth; 64 files, 3840 paired frame positions. Missing tools/field_wardrobe_models.py prevents full geometry renderer; new silhouettes and temporal motif stability require further review.
- Ten original projected-pixel creature designs (seven Underroot including boss, Lebellia scarab, Cloudgrove ray, Reedmarsh crab). 1200 nonempty unclipped cells; some frames repeat. All generated sources/assets in art/underroot; no live catalog or spawn registration.
- Parallel asset generation succeeded (process wrapper returned false failure despite clean logs); original swarm directory scopes rejected, corrected to explicit enumerated paths; three local Qwen advisory reviews returned. Coordinator authored implementation.
- Separate native combat sandbox: three field foes, Lantern Vault gate, three Warden health phases, attack cooldown, proximity, revision checks, telegraphed damage, dodge, temporary loot once, reset/wipe. Warning ellipse matches world-to-screen damage radius. 567/567 combat and 369/369 journey checks, zero failures; two 920x560 graphical captures loaded four new creature textures. No live save, inventory, registry, multiplayer or production modifications.
- Actual source asset review and captures are in SentinelX planning workspace wave05-20261211. Run Godot with --path <worktree> --rendering-method gl_compatibility --resolution 920x560 --script res://tools/underroot_combat_preview.gd -- --qa-underroot-combat.
- Full native suite 539/539 belongs to Wave III; not rerun. Tracker 35 DAG/parity passed, no release-accepted milestones.
