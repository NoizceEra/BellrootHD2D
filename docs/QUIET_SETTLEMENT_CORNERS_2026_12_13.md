# Places Worth Staying In — quiet settlement corners and longer restscapes
Date: 2026-12-13
Base: 7d550a17745d75dd9c4a83d8e412a3be4e47fbf3
Owner direction: every area may be where someone leaves the game open to hang out and relax. Give each a distinct ambiance and feel. First five settlement centers; wider original saga remains open.

## Original quiet scenery
- Chimecross Seedcup Corner: wooden bench, tea table, cups and gently drifting steam-like motes.
- Lebellia Chorus Reading Garden: reading bench, books, planters and a warm mote.
- Willowmere Lilywatch Nook: waterside bench and ornamental lily basin.
- Cloudgrove Driftwatch Terrace: wind bell display and viewing bench.
- Rootside Refuge Lanternrest Nook: mineral lantern, illuminated cap clusters and bench.
- Five bespoke procedural designs (70 Standard / 58 Lite mesh children plus five name labels in each profile). No new colliders, lights, combat, seating interaction, reward, resource authority or story state.
- Mainland and streamed settlement hooks; nested Underroot life uses existing shift update, monotonic cosmetic time. Gentle bounded movement, distance/5Hz update gating outside refuge, reduced motion stops animation. No actual four-hour live soak: test samples positions through four hours of elapsed time. Placement provisional pending camera and navigation review.

## Sound
Five new original deterministic 48-second mono Ogg environmental beds, ~1.36 MB total: village woodland, capital workshop/chimes, Willowmere water, Cloudgrove wind, cavern droplets. No external audio samples or noncommercial model weights. Existing music retained; previous 16s beds remain available for rollback. Source PCM peak ~0.30, zero boundary step; imported Ogg duration and loop verified. Explicit settlement zone mapping avoids village fallback music carrying its ambient layer into wilds. Existing volume, mute, fade and finale behavior retained; same-theme changes update bed without restarting music. Actual listening and device verification open.

## QA
- Quiet corners isolated builder tests 198/198, both profiles, idempotency, no colliders, bounded geometry, long elapsed time and reduced motion.
- Audio isolated functional 33/33, five loops, volume/mute, finale, same-theme exit/reentry, repeated zone and rapid reversal. Headless teardown still reports 16 ObjectDB instances leaked and 4 resources in use; prior baseline warnings known. Not clean audio lifecycle or release acceptance.
- Refuge/NPC isolated nested regression 5,147/5,147 including prior assertions.
- Full-game camera/route review, actual long-session soak, performance, server compatibility, full selftest and production remain open. No remote push. No independent autonomous agent claims.
