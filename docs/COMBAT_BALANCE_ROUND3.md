# Bellroot combat balance audit — Round 3

This is an **automated static numerical audit** of the 220 real in-game skill definitions, not a substitute for live DPS, enemy AI, mobile performance or boss encounter playtesting.

**Findings:** 220 skills from 5 callings; 0 blocking numeric errors; 0 review flags.

## Throughput by calling and tier

| Calling | Tier | Skills | Median one-target raw DPS | Median maximum pulse/chain DPS | Max support/sec |
|---|---|---:|---:|---:|---:|
| bellstaff | Base | 8 | 0.4 | 1.5 | 11.2 |
| bellstaff | First (L16) | 12 | 2.0 | 3.6 | 10.6 |
| bellstaff | Final (L40) | 24 | 4.3 | 5.8 | 10.4 |
| bow | Base | 8 | 2.4 | 8.0 | 0.0 |
| bow | First (L16) | 12 | 3.2 | 6.1 | 8.6 |
| bow | Final (L40) | 24 | 4.3 | 5.8 | 9.3 |
| blades | Base | 8 | 4.1 | 4.5 | 3.6 |
| blades | First (L16) | 12 | 5.8 | 6.8 | 0.0 |
| blades | Final (L40) | 24 | 5.5 | 7.7 | 10.4 |
| hammer | Base | 8 | 3.5 | 3.5 | 7.5 |
| hammer | First (L16) | 12 | 1.9 | 3.0 | 7.9 |
| hammer | Final (L40) | 24 | 1.2 | 5.4 | 12.1 |
| windhook | Base | 8 | 2.9 | 3.3 | 4.5 |
| windhook | First (L16) | 12 | 4.4 | 4.4 | 0.0 |
| windhook | Final (L40) | 24 | 5.3 | 5.8 | 8.9 |

The raw numbers are **not actual player DPS**: they omit resource regeneration, rank modifiers, damage scaling, enemy armor/resistance, cast animation, targeting, range, movement, area size, hit probability and crowd-control uptime. Chain DPS assumes repeated 20% bounce falloff, while pulse/area damage is a theoretical ceiling.

## Outlier review

**Highest single-target raw throughput (often fast starter skills):**
- blades / Twin Clap: 33.3 damage/sec raw, strike, cost 3
- windhook / Hook Lash: 24.3 damage/sec raw, strike, cost 4
- hammer / Toll: 24.0 damage/sec raw, strike, cost 5
- bellstaff / Chime Strike: 20.0 damage/sec raw, bolt, cost 5
- bow / Ricochet Shot: 20.0 damage/sec raw, chain, cost 3
- blades / Broken Mirror: 14.4 damage/sec raw, strike, cost 30

**Lowest single-target raw throughput (typically area control, multi-pulse or healing bells):**
- bow / Grove Hearth: 0.7 damage/sec raw, resonance, cost 45
- bellstaff / Bellflower Field: 0.7 damage/sec raw, resonance, cost 22
- bellstaff / Warm Refrain: 0.7 damage/sec raw, resonance, cost 18
- bow / Hedgerow Well: 0.7 damage/sec raw, resonance, cost 22
- hammer / Warm Hearth: 0.7 damage/sec raw, resonance, cost 18
- bellstaff / Vigil Bell: 0.8 damage/sec raw, resonance, cost 48

These are **review indicators**, not automatic nerf/buff instructions; a fast risky melee opener should not be balanced identically to a crowd-control or healing area spell.

## Validity checks

- PASS: cooldown/resource budgets, effect values, target counts, positive area radii and 220 stable class-local IDs
- PASS: level-40 vs level-16 progression strength and status-control extremes

### Blocking errors
None.

### Nonblocking review flags
None detected.

## Gameplay QA still required

For each calling and final advancement: sample a 60-second single-target fight, 60-second three-foe fight, party sustain encounter, spell spam resource break-even, crowd-control chaining vs normal/boss targets, touch input under load and one mobile WebGL performance session. Review comparative clear times and skill pick rate before tuning cooldowns, healing or enemy AI. This automated audit preserves existing combat balance values and save schemas.
