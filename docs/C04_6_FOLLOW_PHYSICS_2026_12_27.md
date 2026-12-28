# C04.6 — follow/auto-run physics-tick test determinism

Wave 2 independent QA, 27 December 2026. The exact combined coordinator
run recorded an intermittent `manual input cancels follow` failure.
The native player clears the follow and auto-run latches from
`_physics_process`, but the old selftest awaited three idle
`process_frame` signals. Three idle frames are not three physics ticks.

A targeted actual-scene test uses the pinned engine's **test-only**
`--fixed-fps 300` launch, keeping the real 60Hz physics cadence, to
reproduce the ordering deterministically. It observed **three idle
frames, zero physics ticks, stale follow latch**. Waiting for actual
physics cleared it. This is a scheduling regression probe, not a
game-performance or physical-device measurement.

The test helper now waits three `physics_frame` signals to guarantee
two completed callbacks (signals are emitted *before* callbacks), and
uses it for manual auto-run/follow cancellation and a missing peer.
The paused auto-run assertion deliberately remains an idle wait: game
`_process`, not player physics, clears a paused latch. No production
input, movement, frame-rate or physics timing was changed.

The former manual follow test also reused the missing actor. Even a
broken manual cancellation could falsely pass because the missing-peer
path cleared follow. The stronger isolated fixture creates an actual
render-only OnlineVisual in the existing offline presence dictionary,
establishes that hands-off follow persists while the peer is nearby,
asserts unlocked real touch input, and requires follow to stop while
the same actor remains valid and nearby. It removes the fixture after
the assertion; no network calls, hosted peers, save changes or account
access are introduced by the test. Full selftest has four additional
assertions and no removed assertion.

Run in a clean pinned 4.7.2 checkout with fully imported original game
assets and a fresh, separate QA save root/XDG/HOME (no world URL):

```sh
godot --headless --fixed-fps 300 --path . --script res://tools/qa_follow_timing_probe.gd -- --chimecross-playtest
```

Observed on `4.7.2.stable.official.ed1daf0bf`:
```
FOLLOW_TIMING_PROBE idle=3 physics=0 stale=true tick_rate=60
PASS old idle-frame assertion reproduces stale latch
PASS actual physics clears old latch
PASS follow fixture owns an unused offline peer id
PASS follow fixture has unlocked hands-off input
PASS follow starts with a plain notice
PASS follow remembers the member
PASS follow toggles off on the same member
PASS follow ends when the member is not nearby
PASS nearby follow persists with no manual input
PASS follow cancellation exercises manual touch, not a blocked panel
PASS manual input cancels follow while the same peer is still nearby
FOLLOW_TIMING_PROBE failures=0
```

Actual focused exit 0, all 11 checks; log SHA-256
`dcd62486af8956fbf04727584c2d6cd89694ead4770da47f130b17bdbb98c93f`.
This closes the evidenced test-ordering defect, not touch/network
performance certification. The exact integrated full selftest is a
separate coordinator check.
