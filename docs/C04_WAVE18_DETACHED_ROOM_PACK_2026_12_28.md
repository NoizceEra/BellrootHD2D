# C04 – Wave 18 detached-room prop streaming

Scoped Web packaging change, based on exact approved main
`b11e84a1de1910ecea2917c4d879e6c0cd267d39`. No runtime, authored art,
collision, navigation, item, quest, network, save, or native-export changes.
No main/prod push. The full art remains delivered through the existing
checksummed far pack.

Six carefully audited mixed-region interior kits serve seven detached
Cloudgrove, Lebellia and Willowmere/Fen rooms: Dewdrift, Netmender, Skyhall,
Hearthroot Inn, Moonreed Hut, Shellsong Shellhouse and Tideglass Retreat.
Only those exact 42 bespoke GLB sources are moved; 30 sibling sources for
Amber Seedbank, Reedwatch, Chimecross Smithy, Reedmarsh Lodge and Oldroot
Shrine remain in boot. Each kit has exactly twelve unique PLAN entries, two
rooms with six props each. The dependency audit pins the complete PLAN,
source readers, actual room-builder callsite and disconnected doors, including
Sky Ferry, Willowmere departure, Lebellia region travel and Continue fences.
A new room assignment, alternate consumer, caller, moved door, or changed
travel fence rejects packaging until reviewed. Existing preload and SideTale
boot dependency checks remain in effect. No Willowmere source file changed.

## Measured diagnostic proof

Re-split the genuine official Wave17 Web export `65896fdb...` using exact
main source's audited selector (not a fresh official main export). Original
compiled assets and scripts were read, repacked and checked byte for byte.

| Metric | Baseline | Candidate |
| --- | ---: | ---: |
| Boot PCK | 65,882,980 B | 65,363,624 B |
| Later PCK | 48,481,252 B | 49,000,608 B |
| Local Brotli Q5 essential, same original HTML | 70,679,327 B | 70,210,574 B |
| Diagnostic M25 essential | 100.826 MiB | 100.330 MiB |

84 exact imported scene/remap entries, 507,828 original payload bytes,
transferred. All retained boot and far entries identical, all 30 other pack
files and WASM byte identical. Boot 519,356 bytes smaller; local comparable
Brotli Q5 transfer estimate 468,753 bytes smaller (~0.66%); longer far pack
is an explicit tradeoff, no asset cut. Candidate diagnostic manifest and HTML
far/boot byte mappings regenerated only in private proof folder. Strict M25
100.330/110 MiB and full 215.975 MiB across 68 files passed. True CDN
compression, initial transfer/latency and physical 60/30 FPS remain open;
local headless boot measurements are not representative performance claims.

Archive SHA-256:
- Before boot `9d62521cc01eb9a20f0d82d8c79caff3298e8dceb73da3b562a16220bb65071a`
- After boot `6da388118f8066ae1118185e573293e8363a518f25a46602139815c630ef954c`
- Before far `d4dd2736c8f7b5779057a363eedeee8e9ba6973d4a27d9348edce057de9be1a6`
- After far `d58c4e65fb7348cba7396b6824fcf4aef1cd11cd3afb78c69bd9b3b4dd56bfff`

## Real compiled asset fixture

Pinned official Godot 4.7.2 native headless runtime loads compiled Web PCK
and actual `main.tscn` (not a simulated resource table). Baseline Standard,
baseline Lite, candidate Standard and candidate Lite each passed 375 checks,
1,500 total, 0 errors/warnings. Actual starter Smithy entry and all five
sibling room streams built before the withheld far pack; original prop
geometry and exact collider size/placement checked. Actual Sky Ferry denied
before mount with save/position/fee unchanged. Far PCK hash verified and
mounted, actual ferry and Skyhall entrance succeeded; actual region holds
checks and all seven detached room streams built with each authored prop
rendered exactly once and all authored colliders unchanged. Synthetic
route-opening fixture only, not earned story certification; directly builds
other room geometry after mount, not a human travel/playthrough.

20 source/package unit checks (including 8 new mixed-kit ownership and
negative guard cases) passed on exact main source with patch. Re-split
archive audit passed. No main promotion, hosted realm or fresh official
main Web build performed by this lane. Coordinator should run the actual
new official main-based export and the exact fixture before promotion.
