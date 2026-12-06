# M15 Touch and Modal Safety — December 6, 2026

## Scope of this first slice
- Prevent the on-screen movement stick and ability buttons from processing game actions when the player has an inventory, journal, map, dialogue, skills window, pause, or title overlay.
- Release the held virtual joystick, held skills and movement input whenever a modal opens or the window loses focus.
- Preserve touch-mode preferences and existing desktop keyboard/controller interactions.
- Keep the existing mobile hotbar layout and ability timing unchanged. Never treat this work as a new playable-race or story feature.

## Validation
- tools/m15_touch_smoke.gd checks joystick engagement, movement and release, modal interception and pause safety, focus-loss release.
- tools/visual_ui_smoke.gd checks compact mode, menu interaction and field notes.
- Full 439-test regression and real-device touchscreen play remain required before milestone completion.
- Native headless success does not prove the game can handle browser WebGL context loss; physical Android and iOS sessions are still an M15 release gate.

## Compact landscape layout
At viewports narrower than 800 logical pixels, combat targets and the joystick use smaller, rebalanced radii; quick items move away from the clustered bottom-right buttons. The 640x360 Godot scene smoke checks every drawn touch-circle pair for overlap, including an interaction button when present. This remains native simulation; a physical orientation, notch/safe-area and real finger test must be completed separately.
