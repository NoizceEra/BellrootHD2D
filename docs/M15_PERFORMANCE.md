# M15 Rendering Budget — WebGL/mobile fallback

## Changes
- Optional --lite and --low-spec command-line switches select the lower-cost profile.
- Web builds with a touchscreen use the lite profile even when platform-specific web_android/web_ios tags are absent.
- Single static helper in scripts/lite.gd chooses the existing lower rain, gust, snow, firefly and village grass instance counts without changing full-quality desktop budgets.
- WebGL context-loss resilience is not guaranteed by these changes: the game still needs device/browser validation.

## Tests
- tools/m15_lite_smoke.gd: ordinary profile uses full particle counts; -- --lite and -- --low-spec use the lower counts; PASS in all three modes.
- Preserve existing fixed regional weather, same 3D environmental assets and gameplay collision, no class/save changes.
- Final full Godot regression, GL-compatibility and physical iOS/Android sessions remain required before milestone completion.

## Release
One independent component of M15, not a claim of phone WebGL stability or a complete M15 release.
