# C04.6 — strict native UI foundation launch plan

**27 December 2026, Wave 1 candidate.** Base `42e2545fa655ba41065a95523fbed81c0576bbf3`.
This is an independent QA-tooling slice under the existing C04.6
checklist (stale launch options and one-command validation), not acceptance
of C04, C02 or C06. It changes no game script, art asset, save schema,
graphics setting, network configuration or release state.

## Reproduced acceptance gap

The ordinary `tools/run_smokes.py` runner launches every selected smoke
headless, without user arguments. That is valid for historical bulk
diagnostics, but not a complete acceptance gate. In particular:

- `m25_ui_layout_smoke.gd` exits 2 on headless DisplayServer. The legacy
  runner reports SKIP and an otherwise all-skipped run exits 0.
- `campaign_guidance_smoke.gd` explicitly requires three offline QA user
  flags also supplied by the proof-run workflow. The legacy generic
  launch omits them.
- Two profiles of one smoke (for example Standard and Lite touch) cannot
  be separately named in the legacy stem list.
- A silent exit 0 could be mistaken for completion evidence. The old
  classifier correctly catches SCRIPT ERROR, but no case-specific
  completion receipt is required.
- A QA save-root on its own does not select the isolated title Continue
  path in `main.gd`; an explicit native playtest flag is needed before
  the title probes for a save.

The new `--plan` mode keeps historical batch/filter/shard behavior but
requires every named case of a checked-in JSON plan to pass. It validates
unique case names/stems, the pinned engine version, display mode, allowlisted
offline-only user flags and required literal completion markers. The
graphical case is launched with the compatibility renderer and Dummy
audio, never forced headless; on Linux without a display it is explicitly
SKIP, which fails the strict overall gate. No partial selection or
`--timeout-ok` is accepted in strict mode. A clean exit without the
required completion markers, timeout, skipped case, SCRIPT ERROR or
loader parse failure fails the strict gate. Unrelated known rendering
warnings do not substitute for script failure detection; inspect logs.

Every case uses a fresh absolute QA save directory, removes
`BELLROOT_WORLD_URL`, and strict cases isolate common native
user-data/config/cache/home locations. The strict launch prepends
`--chimecross-playtest` (the existing native path selector; no content
feature enablement) so the title screen cannot probe a real default save
before the smoke sets its own fixture path. The plan rejects arbitrary
URLs/engine arguments. This is offline native QA; no production accounts
or saves are involved. Use a clean QA checkout on native hardware too.

## Launch

Use the repository-pinned Godot 4.7.2 binary, import the project
in a clean checkout first, then:

```sh
python3 tools/run_smokes.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 \
  --plan tools/qa_plans/ui_foundation.json \
  --timeout 180 --keep-logs build/qa/ui-foundation-fresh \
  --json build/qa/ui-foundation-fresh/report.json
```

The same command on a desktop with a graphical display must run all
seven cases. The JSON includes the exact engine version, each case,
actual user arguments, required receipt, isolated save root, log and
result. Keep a fresh output directory for each acceptance run.
`--list` shows the exact selected profiles; it does not execute tests.

The plan covers field-journal input passthrough/material surfaces,
touch inspect cues, audio controls, actual movement/touch menu and
focus release in Standard/Lite, campaign-journal fixture with its
required QA flags, and native graphical 390/640/1280 title/calling layout.
Campaign guidance deliberately seeds progression and uses QA flags; it
does not count as an unassisted earned browser playthrough. Touch is a
simulated native control harness, not a physical phone or a frame-rate
measurement. The matrix is a lane gate, not new CI coverage: the
existing smoke-matrix coverage audit remains unchanged.

## Evidence

- Python runner regression tests: 21/21 pass. Includes forbidden
  arguments, duplicate/missing cases, pinned engine, fresh scratch
  saves, no shared world URL, distinct Standard/Lite profiles, strict
  skip/timeout/missing receipt/script-loader negative controls and
  graphical-mode selection. The compressed-image blit warning remains
  distinct from a script parse failure. Actual CLI negative controls also
  rejected the installed 4.8 engine and partial `--plan --filter` with
  exit 2 before executing any plan case.
- Existing smoke-matrix audit: 732 tracked smokes, 67 CI-covered,
  25 batch-covered, PASS (this new plan is not counted as CI/batch).
- Native virtual-display attempt on cloud: installed isolated dummy Xorg
  cannot open local/unix listening sockets. No actual graphical window
  is available; do not treat the graphical case as passed.

Actual native import/run on the repository-pinned official
`4.7.2.stable.official.ed1daf0bf` binary in this isolated checkout.
The legacy diagnostic invocation (filtering campaign guidance and M25
layout, without user arguments) returned **0 PASS, 2 SKIP, exit 0**:
guidance skipped with the missing charter QA flag, and the title layout
skipped because it was headless. The strict plan then returned
**6 PASS, 0 FAIL, 1 SKIP, 0 TIMEOUT, exit 1** as designed:

| Case | Exact observed receipt |
|---|---|
| Field Journal components | plaque, tag, input passthrough and material styles PASS |
| Touch inspection contract | 18 checks, 0 failures |
| Touch audio controls | 33 checks, 0 failures |
| Touch Standard | real joystick, menu/pause blocking, focus release and 640px non-overlapping controls PASS |
| Touch Lite | same control contract PASS with `--lite` |
| Campaign journal | 23 checks, 0 failures; required charter/routes/Plains flags |
| Title/calling layout | SKIP; no Linux graphical display |

The isolated touch-audio smoke also emitted 16 ObjectDB instances and
7 resources still in use at process exit. Its explicit functional
assertions pass; this shutdown WARNING/ERROR pair is not proof of long-session
runtime stability, and is recorded as an open QA observation, not
silently promoted to a memory/soak pass. No SCRIPT ERROR was observed
in the six strict native case logs. The strict graphical skip is an
overall gate failure, not an acceptance exception.

Local evidence files: `build/qa/wave1-ui-legacy/report.json` and
`build/qa/wave1-ui-strict/report.json` plus per-case logs. SHA-256 receipts:
- Plan: `e0b5edfce53bde700a6b43c427e36b3f448754f8f31aedda7e800ccc44ffdf81`
- Legacy report: `c3159391c2c3b9e109be99a914c4dcc3175d47e0438cb67f3c78dda67e3f29a6`
- Strict report: `961a8c8f7705283b6fdacadacde3f93f91778f0bc144d2bb72cc56a28a8895e4`

Full pinned native selftest through `main.tscn -- --chimecross-playtest --selftest`: **733 PASS, selftest failures: 0, exit 0**. No SCRIPT ERROR/Parse Error marker in the complete selftest log. Known compressed-image blit warnings are retained in the raw log. Local log `build/qa/wave1-selftest/selftest.log`, SHA-256 `70ed73ad10679ec95660fd7e1d771f7ec2babf8fb8d9009a0d519379e5423f98`. This is native correctness evidence, not a cold-launch timing comparison.

## Remaining gates

Complete broader C04.6 stale-smoke/launch profile work and integrate the
exact candidate under owner-approved staging. Run the graphical case
on a real or virtual display, independently test actual browser and
20-minute physical Android/iOS sessions, input/hold/stop, readability,
performance/cold launch, and complete the unassisted five-calling
campaign and save/continue review. This plan must not reduce or replace
those existing acceptance conditions. No production promotion.
