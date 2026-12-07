# Bellroot Founding Playtest

The public browser entry point is the existing Bellroot HD2D production site. The game still uses the same origin, export basename, and save path. The trailer is optional and streamed only when requested. There is no multiplayer service, account signup, analytics, or new external service in this release.

## Player-facing changes

- A browser welcome page with the short gameplay trailer, keyboard and touch guidance, explicit solo-play scope, and a feedback link.
- The game downloads only after choosing Play. Download progress is announced by screen readers; a failed start offers a route back.
- Starting a new journey with an existing save requires confirmation. Escape and the default focused action keep the old save.
- The opening objective points new players to Elder Wren with device-appropriate controls.

## Release checks

Run the standard game self-test and web export. For the landing, real Godot start, and phone checks: `python tools/qa/smoke_founding_web.py <scratch-folder>` (Python Playwright and Chrome). For save continuity: set `BELLROOT_QA_SAVE_ROOT` to a temporary directory and run `godot --headless --path . --script res://tools/qa/playtest_save_guard.gd`.

Validate the exact candidate preview before merging. The browser build writes `release.json` with the Git commit so production can be verified without relying on a cached homepage. Restore the previous production deployment if the new build cannot serve the game. The trailer itself is not included in the Godot Web resource pack.

## First announcement draft (not posted)

Bellroot's founding playtest is open. Play a tiny frog adventurer in a storybook world held together by bells. Start in Chimecross, choose a calling, and tell us what you find.

https://bellroot-hd2d.vercel.app/
