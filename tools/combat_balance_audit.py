"""Static combat balance and progression audit over the 220 real Godot skill definitions.

This catches malformed or grossly imbalanced numeric inputs; it is NOT
substitutable for player encounter/DPS/CC playtesting or boss QA.
Run export_skill_icon_catalog.gd first to refresh the structured source.
"""
from pathlib import Path
from collections import Counter, defaultdict
import json, statistics

ROOT = Path(__file__).resolve().parents[1]
skills = json.loads((ROOT/"tools/skill_icon_catalog.json").read_text(encoding="utf-8"))
errors = []
warnings = []
clusters = defaultdict(list)
by_kind_stage = defaultdict(list)
for a in skills:
    cls, name, k = a["cls"], a["name"], a["kind"]
    level = int(a["level"])
    stage = "Base" if level < 16 else ("First (L16)" if level < 40 else "Final (L40)")
    cd, cost = float(a.get("cd", -1)), float(a.get("cost", -1))
    dmg, amount = float(a.get("dmg", 0)), float(a.get("amount", 0))
    ticks = max(1, int(a.get("ticks", 1)))
    jumps = max(1, int(a.get("jumps", 1)))
    scope = f"{cls}/{a['id']} {name}"
    if not (0.3 <= cd <= 90):
        errors.append(f"{scope}: unreasonable/nonpositive cooldown {cd}")
    if not (0 <= cost <= 160):
        errors.append(f"{scope}: unreasonable resource cost {cost}")
    if not (0 <= dmg <= 350 and 0 <= amount <= 350):
        errors.append(f"{scope}: unreasonable hit/heal/ward strength {dmg}/{amount}")
    if not (1 <= ticks <= 12 and 1 <= jumps <= 16):
        errors.append(f"{scope}: extreme pulse/chain target count")
    if k in ("blast", "nova", "resonance", "leap", "pull") and float(a.get("radius", 0)) <= 0:
        errors.append(f"{scope}: missing positive area radius")
    if k in ("party_heal", "heal", "shield", "party_shield") and amount <= 0:
        errors.append(f"{scope}: nonfunctional sustain/defense ability")
    if k not in ("dash", "heal", "party_heal", "shield", "party_shield") and dmg <= 0:
        errors.append(f"{scope}: nonfunctional damage ability")
    if 0 < float(a.get("dur", 0)) < 0.3:
        warnings.append(f"{scope}: status duration under 0.3 seconds")
    # Separate single-target throughput from maximum possible multi-hit throughput.
    single = dmg / cd if cd > 0 else 0
    multi_factor = sum(0.8**i for i in range(jumps)) if k == "chain" else float(ticks)
    area = max(0, dmg * multi_factor / cd) if cd > 0 else 0
    support = amount * ticks / cd if cd > 0 else 0
    clusters[(cls,stage)].append((single,area,support))
    by_kind_stage[(k,stage)].append((dmg,amount,cd,cost))
    if ticks >= 10 and k == "blast":
        warnings.append(f"{scope}: a persistent blast has {ticks} pulses")
if len(skills) != 220:
    errors.append(f"Expected 220 abilities, found {len(skills)}")
if len({(r["cls"],r["id"]) for r in skills}) != len(skills):
    errors.append("Duplicate persistent skill ID found")
for k in ("bolt","chain","blast","nova","strike","charge","pull","leap","heal","shield","party_heal","party_shield"):
    early = by_kind_stage.get((k,"First (L16)"),[])
    late = by_kind_stage.get((k,"Final (L40)"),[])
    if early and late:
        stat = 1 if k in ("heal","shield","party_heal","party_shield") else 0
        m1 = statistics.median(row[stat] for row in early)
        m2 = statistics.median(row[stat] for row in late)
        if m2 < m1:
            warnings.append(f"{k}: final-tier median strength {m2:g} below first-tier {m1:g}")

columns = [
    "# Bellroot combat balance audit — Round 3",
    "",
    "This is an **automated static numerical audit** of the 220 real in-game skill definitions, not a substitute for live DPS, enemy AI, mobile performance or boss encounter playtesting.",
    "",
    f"**Findings:** {len(skills)} skills from {len({r['cls'] for r in skills})} callings; "
    f"{len(errors)} blocking numeric errors; {len(warnings)} review flags.",
    "",
    "## Throughput by calling and tier",
    "",
    "| Calling | Tier | Skills | Median one-target raw DPS | Median maximum pulse/chain DPS | Max support/sec |",
    "|---|---|---:|---:|---:|---:|",
]
for cls in ["bellstaff","bow","blades","hammer","windhook"]:
    for stage in ["Base","First (L16)","Final (L40)"]:
        entries = clusters.get((cls,stage),[])
        if entries:
            columns.append(f"| {cls} | {stage} | {len(entries)} | "
                           f"{statistics.median(x[0] for x in entries):.1f} | "
                           f"{statistics.median(x[1] for x in entries):.1f} | "
                           f"{max(x[2] for x in entries):.1f} |")
columns += [
    "",
    "The raw numbers are **not actual player DPS**: they omit resource regeneration, rank modifiers, damage scaling, enemy armor/resistance, cast animation, targeting, range, movement, area size, hit probability and crowd-control uptime. Chain DPS assumes repeated 20% bounce falloff, while pulse/area damage is a theoretical ceiling.",
    "",
    "## Outlier review",
    "",
]
attacks = [r for r in skills if r.get("dmg",0) and r.get("cd",0)]
strong = sorted(attacks, key=lambda a:a["dmg"]/a["cd"],reverse=True)[:6]
weak = sorted(attacks, key=lambda a:a["dmg"]/a["cd"])[:6]
columns += ["**Highest single-target raw throughput (often fast starter skills):**"]
columns += [f"- {r['cls']} / {r['name']}: {r['dmg']/r['cd']:.1f} damage/sec raw, {r['kind']}, cost {r['cost']}" for r in strong]
columns += ["", "**Lowest single-target raw throughput (typically area control, multi-pulse or healing bells):**"]
columns += [f"- {r['cls']} / {r['name']}: {r['dmg']/r['cd']:.1f} damage/sec raw, {r['kind']}, cost {r['cost']}" for r in weak]
columns += ["", "These are **review indicators**, not automatic nerf/buff instructions; a fast risky melee opener should not be balanced identically to a crowd-control or healing area spell.", "", "## Validity checks", ""]
columns += [f"- {'PASS' if not errors else 'FAIL'}: cooldown/resource budgets, effect values, target counts, positive area radii and 220 stable class-local IDs"]
columns += [f"- {'PASS' if not warnings else 'REVIEW'}: level-40 vs level-16 progression strength and status-control extremes"]
columns += ["", "### Blocking errors"]
columns += [f"- {x}" for x in errors] if errors else ["None."]
columns += ["", "### Nonblocking review flags"]
columns += [f"- {x}" for x in warnings] if warnings else ["None detected."]
columns += [
    "",
    "## Gameplay QA still required",
    "",
    "For each calling and final advancement: sample a 60-second single-target fight, 60-second three-foe fight, party sustain encounter, spell spam resource break-even, crowd-control chaining vs normal/boss targets, touch input under load and one mobile WebGL performance session. Review comparative clear times and skill pick rate before tuning cooldowns, healing or enemy AI. This automated audit preserves existing combat balance values and save schemas.",
    "",
]
path = ROOT/"docs/COMBAT_BALANCE_ROUND3.md"
path.write_text("\n".join(columns), encoding="utf-8")
print(f"COMBAT_BALANCE_AUDIT: skills={len(skills)} errors={len(errors)} reviews={len(warnings)} report={path}")
if errors:
    raise SystemExit(1)
