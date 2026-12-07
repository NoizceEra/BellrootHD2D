# Winter fields: Squall and Stillwinter

- **Squall** (Windhook, level 3): a wind-driven field around the target. The floor frosts over first, then four visible sleet fronts land on the spell’s existing damage ticks. The spell slows, not freezes.
- **Stillwinter** (Frostweaver, level 40 advancement): a larger, slower-looking storm with violet ice and a stronger frost seal. Its existing five pulses apply freeze.
- Effect radius comes from the effective ability, including Wide and Focused. Duration is synced to the combat tick sequence. Damage, status, range, cooldown and progression are unchanged.
- Each active field uses a terrain shader, one batched particle mesh and four-field cap. Lite mode cuts the flecks from 94 to 43. No full-screen flash, camera shake, added light or regional weather override.
- Reference was the localized blizzard feel of Ragnarok Online’s Storm Gust, not its art, sound or knockback behavior.
- Validation: run Godot with `--script tools/squall_vfx_smoke.gd --fixed-fps 30` and set `BELLROOT_QA_SAVE_ROOT` to a scratch directory. Add `-- --lite --stillwinter` to exercise the frost variant with the lite budget.
