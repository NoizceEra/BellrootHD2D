# C04 Reedmarsh visual residency – Phase B1 closure gate (2027-01-01)

**Scope:** read-only source audit and a parser-checked, opt-in **test-only**
closure/reparent prototype. No runtime, artwork, collision, save, route,
network, shader, export preset or pack changes. No speedup claim. The live
candidate is unaffected.

Exact staged source baseline: 4958d5a36e23f925448350fd4f216f3185953c48
(tree 12888ba3ba5b872c3fb74d768a3c64fcf2eb1b75). Exact existing runtime
876e1e0e81ccfb6a05687735e4525772581de6f0 native PCK SHA-256
477748a9b6e814d808576a273f493d4561b9bb9ea988196fbc89c3d1ad94d39e.

## Concrete blocker: closure of the final batch, not a model's own bounds

Phase A's 60 immutable records are exact pre-batch placement/collider
metadata. They are **not** ownership records for the final rendered scene.
Main's ordinary startup calls 'StaticBatch.join_kit_landmarks' globally over
the assembled world after scenery and actors. The join key for eligible
shadow-off ArrayMesh pieces is 16 m cell plus material print, irrespective
of kit. It also absorbs compatible nearby single-surface pieces across
cells by union/bounds growth. Lite computes joined centroid and spread
from members; final Standard/Lite clamps depend on that result. Skipping
the 60 raw rows during the eager join and later rebuilding them in a
sector-only holder would therefore not preserve the current batch or
range/visibility behavior. An origin within the Reedmarsh AABB is not
proof of exclusive ownership; nor is the material or cell name.

Verified source audit ('python tools/reedmarsh_sector_source_overlap.py'):
60 unique pilot rows across 14 origin cells; five share origins with all
11 non-pilot 'willowmere_story' landmark rows, and the shared cells contain
14 pilot rows. Exact source overlap:

|16 m cell|pilot origins|non-pilot story origins|
|---|---:|---|
|7,-3|4|reedgate_arch, lilygate_sign|
|8,-3|1|stilt_cottage_cluster, lantern_quay_post, quay_desk, kettle_landing_set|
|9,-3|2|ferry_bell_post, choir_stone|
|9,-2|4|waterline_marker, chorling_lily_perch|
|10,-3|3|dew_basin|

This is a source-level intersection, **not** proof of actual joined
membership: material, exemption and absorption can change the output.
No unrelated landmark, portal prop, or story-set visual has been hidden.

## Test-only prototype and fail-closed next gate

'tools/reedmarsh_sector_phase_b1_closure_smoke.gd' builds actual Main from
an already-exported exact PCK. For every authored source surface it
reconstructs the exact vertex array relative to the final cell centre and
matches both contiguous vertex and rebased index arrays, not approximate
bounds or names. It requires unique source matches and complete,
non-overlapping whole-surface vertex/index coverage. A mixed,
unclassified, missing, overlap or ambiguous row stays eager. Positive
and negative controls use a real imported source mesh plus a foreign
triangle; source missing or duplicate matching fails closed.

If complete exclusive candidate geometry exists, rehearsal detaches only
an exact retained original shadow-off draw node demonstrably outside the
starter camera's conservative point-to-AABB range. It keeps the full
original node/mesh; there is no new bake or asset free. It checks
simulated unavailable-destination preflight does not move the player or
change scene order, collider identities/transforms, keep/scatter/RNG/
minimap/patch state. Before close-camera access, it restores the original
nodes with exact child ordering and rechecks original surface arrays,
transform, visibility range/margin and shadow behavior. This is a
synchronous isolated lifecycle rehearsal, **not** real portal, warp,
Continue, network or physical-device certification.

Parser-only validation via Godot 4.7.2 using the exact native PCK and
'--check-only' exited 0 after correcting a diagnostic-only type inference.
The source audit above ran successfully. One actual Standard attempt was
started from the exact PCK only after 38/64/43% host samples averaged 48.3%;
subsequent host load 48/60/71% then 67/65% was sustained over the agreed
quiet window. Only the uniquely verified, own WSL Godot PID was sent TERM
before full Main became ready; exit 1 at wrapper, startup-only log retained.
There is no actual membership or lifecycle result, no Lite attempt and no
basis to claim runtime parity. Earlier transport disconnects were also
observed. No runtime code calls either tool.

Reproduction in a quiet native QA window, using the actual exact PCK:

    BELLROOT_QA_SAVE_ROOT=/path/to/isolated-evidence \
      BELLROOT_WORLD_URL=off \
      XDG_DATA_HOME=/path/to/isolated-evidence/xdg-data \
      XDG_CACHE_HOME=/path/to/isolated-evidence/xdg-cache \
      XDG_CONFIG_HOME=/path/to/isolated-evidence/xdg-config \
      nice -n 19 godot --headless --main-pack /path/to/exact/native.pck \
        --script /absolute/path/to/tools/reedmarsh_sector_phase_b1_closure_smoke.gd \
        -- --world-url=off

Use distinct new folders for Standard and '--lite'; check exit status,
zero SCRIPT ERROR, exact pack and harness hashes, and inspect
'sector_b1_result.json'. Match per-source and per-batch counts, preserve
actual membership evidence even if none are safe. Run actual graphical
viewport/raster, route preflight and Web parity before any product
change. Do not use the test's retained-node rehearsal as a startup or
memory saving estimate: all raw resources and global batches are still
built at startup. Eventual true delayed load likely needs a deterministic
closed batch ownership manifest (including absorbed neighboring rows)
with exact full-eager versus deferred final geometry/raster/range/shadow
parity and safe synchronous destination gating, or a narrower proved
exclusive closure. Keep all assets resident and no pack split until
then. The owner's 35 MB and physical 60/30 FPS targets remain open.
