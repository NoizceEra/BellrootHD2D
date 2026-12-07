# Settlement arrivals

Chimecross is the pilot. The illustrated chapter card is generated painted art, with the town bell, root canopy, warm houses and custom hand-lettered title. Its first-visit tour uses the real town, in order: the Village Bell, Bramble's Market and the Old Waterwheel. The full sequence takes under seven seconds, is skippable by Escape, Enter, Space, controller A/B/Start or the on-screen button, and does not move the character. It is not a quest or a travel requirement.

Continuing an older save never forces the tour. Going away for at least two seconds and crossing back into town gets a small nonblocking crest. A fresh character starts with the tour. The visuals are one transparent painted title plate and a reused gameplay world rather than a video payload. Additional settlements should get different silhouettes and three useful, spoiler-free landmarks, not recolors of Chimecross.

QA: with an existing scratch directory in BELLROOT_QA_SAVE_ROOT, run Godot with --headless --script tools/chimecross_arrival_smoke.gd -- --chimecross-arrival. Omit headless and add --arrival-capture for screenshots; add --arrival-touch --lite for the small viewport. For fully rendered motion, launch the smoke entry point with Godot --write-movie and --arrival-movie.

## Cloudgrove

The painted crest uses a rope bridge, wind-kites, bells of blue flowers, and a sea of clouds. Cloudgrove's separate first-visit tour opens after the ferry drops the player off and shows Skybridge Landing, Kitefen Terraces, and Cloudbell Overlook in under seven seconds. The return-visit crest is nonblocking. Its watch status is saved independently of Chimecross; existing characters who already discovered Cloudgrove aren't forced to watch it.

To test the real Sky Ferry route, use the same QA flags with the tools/cloudgrove_arrival_smoke.gd entry point.
