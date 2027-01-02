# C04 Wave38: shader startup attribution before optimization

Scope: offline diagnostic, exact base a5e8ed7e5f6d36584c6c62f781ed2f52d206337c.
No new browser, engine, or GPU work in this lane. Independent startup probe
lane owns generated-GL hooks. No runtime/art changes.

## Actual original trace

Offline read of exact cold Wave36 trace SHA256
df928e1cf517f5043d9ac0d12e6bde16e5376f0d2db770cbc576b152e226d0b3:
140 linkProgram calls (sum 1.8 ms); 140 getProgramParameter calls
(sum 24,697.5 ms; max 2,363.9 ms); 280 compileShader (1.3 ms);
280 getShaderParameter (1,199.3 ms). Equality is consistent with one
status query per link/compile; NOT proof of GL enum, distinct programs,
material identity or shareable shader duplicates. No raw shader source
collection needed. Diagnostic overhead means no production FPS/benchmark.

## Source ownership and candidate

- main.gd _ready attaches light_look before building all world pieces,
  performs static joins/patches then game/HUD setup. Disconnected regions
  have region_stream gates; global authored collision/keeps must stay.
- light_look.gd _on_node queues geometry/lights/environment; deferred
  _flush rewrites shading modes and eligible custom spatial shaders.
  Default vertex is owner-approved (DECISIONS.md 2026-12-23), with prior
  measured shader wait 189s classic vs 80s vertex on old contended host.
  Converted material identities, source shaders, and mesh copies already
  cached. Old/new variants MAY both compile, not proven. Changing deferred
  ordering or skipping distant nodes risks first-frame visuals, static
  batching keys/cull/shadows and advanced-save/online arrival.
- main._mat uses world triplanar texture; _glow uses emission. Scenery
  uses vertex colour/dither/two-sided foliage; sprites, grass, ground,
  biome, water, canvas tilt shift have distinct shader features. Static
  batch groups compatible materials, not arbitrary shaders.
- region_vistas has one standard animated-grass shader, Lite stationary
  vertex-coloured material. Per-region petal material allocation is
  identical, but repetition doesn't prove unique generated GL shader.
- warmup.gd explicitly native-only at main._ready. Enabling broad
  prewarm Web may shift or increase cost, not remove it. Never fake or
  suppress LINK_STATUS, uniform/attribute discovery or other GL reads.
  Engine/template changes require separate exact compatibility proof.

Next: use actual new diagnostic phase/enum to locate LINK_STATUS waits
relative to first draw and GDScript setup. Compare sampled shader-pair
signatures across linked program IDs (investigation candidates only).
If waits cluster after deferred light_look rewriting AND actual initial/
replacement variants are distinguishable, candidate is early final vertex
mode in authored main._mat/_glow before first attachment, leaving
existing deferred safety net active. Preserve classic/painted/storybook,
do not touch imported materials or custom shaders. Earlier conversion
could change static-batch fingerprints; verify before considering it.
Acceptance needs exact standard/Lite/native/Web visible raster, material/
mesh/collider/shadow/range parity; no missing/blank art; fresh starter and
advanced save Continue, online spawn and disconnected-region readiness;
controlled quiet cold/warm A/B and frame-pacing checks. If dominant waits
are pre-world engine builtins, this factory change is not justified.

## Offline analysis

    python tools/web_shader_inventory.py private-trace.json --output new-inventory.json
    python -m unittest discover -s tools -p test_web_shader_inventory.py -v

The analyzer groups new phases by enum, associates captured slow program
status with latest preceding wrapper-link event for its session-local
ID, and ranks complete sampled vertex/fragment families. It retains
omissions, throws, incomplete pairs and unmatched queries. Captured
slow waits are lower bounds; sampled fingerprints are NOT byte-identity
or material identifiers. Legacy trace output is aggregate-only. Input
hash and reported artifact parity included; output exclusive, no
overwrites or production side effects. Eight deterministic tests
passed; actual aggregate trace read successfully. New attribution still
requires the actual follow-up trace.