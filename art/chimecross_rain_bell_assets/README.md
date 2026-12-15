# Chimecross: cleared sluice cue

The blocked state already has `art/models/sluice.glb`. The progression
code hides the interactable after clearing it, leaving no replacement
to show which channel was restored. This scene is the cleared state
only: a raised bronze bar, a low stone channel, and three mint ripples.
No lights, scripts, collision, imported resources, or text labels.

Build handoff: place at the existing sluice position (ground origin),
+Z faces the approaching path, rotate around Y to follow the stream.
Toggle this independently of the blocked interactable using the actual
persisted sluice flag. Check before/after state from the normal camera
for both sluices, in Standard and Lite, and again after reload. Verify
clearance and leave the interaction and gate rules unchanged.

Measured standalone envelope: 0.78 m wide, 0.4125 m high, 0.52 m deep.
The mint channel reads in the 5 m orthographic Compatibility preview.
Confirm both placements from the actual camera before integration.
