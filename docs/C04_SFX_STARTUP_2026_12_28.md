# C04.3 Startup cue initialization (Wave 11, Dec 28)

Scope: exact #838 6f956d8433e506e329c516d33bdda1a267298b9a. Targeted startup CPU only, not a transfer-size claim. After auditing remaining largest boot assets, mainland/connected terrain props, dynamic player and remote appearances, starter VFX and shared kits could not safely be removed. Exact raw identical entries in the boot archive would save only 958 bytes. Avoid artificial travel barriers or missing art. No main, owner checkout or production changes.

## Measured cause and repair

`Sfx._ready` constructed procedural fallback WAVs for every starting cue before immediately replacing most with already-shipped original samples. Existing source audio, title and music, volume/pitch/buses, loops, regional selection, and all fallback generation functions, parameters and RNG seeds remain unchanged. The only runtime change is selecting an existing sample first and invoking the original lazy fallback callable only for a genuinely absent sample; when present, the original ResourceLoader.exists/load path is still used without inventing a replacement. Keep existing cue insertion order, generic fallback for additional samples, no new music/audio/art.

## Exact actual exported boot measurements

Pinned Godot 4.7.2 official ed1daf0bf, actual fresh 68-file exported PCK runtime commit 38449ff4c2c60ebd0794e754497eb7ab1626482a. Baseline and candidate probe via external script in empty cwd, new isolated offline save; headless native engine reading exact Web boot PCK, dummy audio/rendering, not a live browser or device. Matched interleaved cold process runs (base,cand,cand,base,base,cand); other agent exports/workloads concurrent, no wall-clock assertions.

| Metric | Baseline | Candidate |
|---|---|---|
| Isolated Sfx._ready, 3 cold runs ms | 91.330, 85.134, 91.010 | 56.508, 53.225, 61.104 |
| Median isolated Sfx ready ms | 91.010 | 56.508 |
| Fallback synth calls per actual ready | 25 | 3 |
| Measured synth work ms, 3 runs | 58.346, 52.039, 56.186 | 23.017, 21.402, 24.763 |
| Median synth work ms | 56.186 | 23.017 |

22 discarded synth calls eliminated. Observed median isolated ready -34.502 ms (~37.91%); measured synth work -33.169 ms (~59.03%). Retained three actual always-needed procedural cues. This is a limited measured startup slice, not an FPS or browser cold-start guarantee.

Actual full-world title boot Standard baseline load/instantiate/ready 5881.820 / 85.208 / 3624.220 ms; candidate 4973.731 / 76.496 / 4103.757 ms. Lite baseline 5040.865 / 80.007 / 3755.629 ms; candidate 5113.203 / 80.108 / 3766.905 ms. Full scene duration variable; **no whole-game timing improvement claim** from these concurrent single pairs. Both actual title modes clean exit 0.

## Exact audio and fallback parity

Reproducible external `tools/sfx_startup_probe.gd` prints JSON of existing initialized 32 cues (PCM/resource-path SHA and metadata, mix/format/stereo/length/loop), title OGG stream metadata, player bus/pitch/volume, music state, and bus volumes. All six baseline/candidate pairs match exactly: 3 isolated shipped-sample runs, actual Standard title, actual Lite title, and isolated fault-injected copies with all 33 authored UI/adventure WAV sources intentionally withheld. Both missing-sample fixtures generated the exact same fallback PCM and metadata across all 32 cues and exactly 32 synth calls. The absent-sample copies are QA-only and never ship. No original data changed; tests do not introduce new music or sound.

Read-only archive parity `python tools/test_sfx_startup_pack_parity.py packs <base export> <candidate export>`: identical boot membership; every boot payload identical except compiled `scripts/sfx.gdc` and fixture UID cache; original far payload all byte-for-byte same. Strict M25 **104.185 MiB/110** (prior 104.184 MiB, +704 boot bytes for compiled code, no size reduction), boot 69,405,052 B SHA 5dbae32ca228ab53044914a04f2af6d485b2c7d8f12bcae060994a64009e5e28; exact far 44,940,204 B SHA 090fafaecee1ac4681cae77e0557455cb3d9f96cc93347af678e2cfc10b977db; WASM unchanged. ~35MB compressed initial target, physical phone and browser timing remain open.

Probe parity rerun: `python tools/test_sfx_startup_pack_parity.py compare <baseline probe log> <candidate probe log>`. Fault-injected artifact creation: `python tools/test_sfx_startup_pack_parity.py strip <boot pck> <new fixture pck>`. Fault fixture strips only 33 original sample remap/import pairs, not title or other assets; original PCK untouched. Exact local SHA-256 log receipts: matched baseline isolate1 5BA1653F5D66AA7FC88ECA2C591B810DCDA0C6E21A6988ED294B5C963881B239; candidate isolate1 DF6E5DE7160B73355F9A33BCE4138BD319567CAF3B32F39950CE78E709C2AADB; base withheld 530286B208F03A15800E9386CEB4ADCB612905181AEFF556688491AF512E2780; candidate withheld F93303BF1E526155D91C353F21ACDFDB9C72B75AFC9861E33CA3CD1AE766A792; M25 1C015091057F6056BCF0677219CD1DE360080D83F81982AE59B295C23210956B; export C922D9F273F1FDFED13C192AC49F71308614EA50F2BB083141097D46271DF877.

Candidate-only. No main or production promotion.
