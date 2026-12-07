# Homepage refresh — The World Tree Calls

Date: December 7, 2026. Built on the unified `main` branch.

## Visual and content direction
- Replace the founding-playtest landing page with a centered, welcoming Bellroot homepage. The title, lore hook, story invitation and one **Play Bellroot** button are centered on desktop, landscape and phone screens.
- Hero: **“Explore the World Tree. Hear the song of an age.”** A concise introduction retains Chimecross and the calling-selection promise without prematurely resolving Bellroot's lore.
- Use Briarhand Regular/Bold via locally served font files; retain a serif fallback during font loading. All player-facing page text uses Briarhand rather than system-ui or Georgia alone.
- Remove **FOUNDING PLAYTEST**, **Watch trailer**, the visible trailer/video, and **Leave playtest feedback** from the homepage. Keep concise controls and honest local browser-save guidance.
- Loading starts only after **Play Bellroot**. Show the scenic cover, centered title and Godot download progress, then transfer keyboard focus to the canvas. This does **not** stream the old trailer while WebGL/game assets download.
- Keep `web/bellroot-trailer.mp4` as a source-only archive for possible future social-video production; `tools/build_web.py` explicitly excludes the old MP4 from Web deployment. The cover image remains a separate light-weight image.
- Existing game's code, saves, combat, and routes are not changed.

## Desktop and phone browser captures

![Centered Briarhand homepage in a real Chromium desktop browser](images/homepage_world_tree_desktop.png)

![The same landing page at a 390-pixel phone viewport](images/homepage_world_tree_phone.png)

## Implementation and validation
- `web/playtest.html` — text, metadata, one CTA, loading-page flow, errors and retry button.
- `web/playtest.css` — centered responsive layout, custom Briarhand, readable contrast/focus and compact mobile/landscape.
- `tools/build_web.py` — copy both authored Briarhand styles into output and exclude stale trailer.
- `tools/qa/smoke_founding_web.py` — regression checks for visible copy, no trailer, real Briarhand, desktop/mobile centering, no eager PCK/WASM/video requests and actual Godot launch.

**Release gates:** Web export, real Chromium desktop/mobile viewport smoke, Git checks, and deployed Vercel commit status must be verified before claiming production is updated. Mobile viewport simulation is not a substitute for actual physical-device acceptance.
