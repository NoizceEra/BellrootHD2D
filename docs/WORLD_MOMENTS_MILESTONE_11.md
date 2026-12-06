# Bellroot — World Moments, Village Gatherings and Historical Clue Trails
Milestone 11 | Draft gameplay development | December 2026

This milestone implements the Narrative GDD's disputed histories and the Regional & Multiplayer GDD's call for noncombat community activity. The Tree remains existence and the Great Bell remains chronology. The evidence is deliberately incomplete.

## Two three-part environmental clue trails

**Fogwood — Footsteps That Return** starts with The Lantern Without Ash, continues at The Fork of Two Names, and ends with The Wayfarer's Return. Purple-lit objects follow the existing roads. The records raise questions about traveler memory and whether routes moved.

**Weeping Roots — The Drowned Calendar** connects The Rain-Counting Bowl, The Sunken Doorframe and The Witness Reed near the existing rootwater paths. Dates and testimony disagree without proving the ages literally overlapped.

Each discovery grants **25 XP and one existing inventory material**, cannot be obtained twice, and persists through existing flags.chests. The next marker becomes visible only after the prior clue is inspected. Field Notes display recovered passages only. Neither trail changes existing quests, weather or the Fracture's answer.

## Two optional village activities

**Chimecross — Lantern-Mending Circle:** An event near the southern village square costing 2 Gale Feathers, awarding 35 XP and +4 local Resonance per funded gathering.

**Cloudgrove — Sky-Kite Gathering:** A peaceful market event costing 2 Kitefen Silk, awarding 45 XP and +4 Cloudgrove Resonance. It neither requires nor changes Cloudgrove's tie/free political choice.

Events require normal inventory materials for every use. Existing flags.community_gatherings tracks total completions. One, two and three non-colliding hanging pennants become visible at each location after consecutive funded events, and return from saved counts. These are local solo-save activities, not synchronized multiplayer gatherings.

## World presentation

Small purple plinths with question marks mark active historical clues; gold markers show the villages' gatherings. E opens existing Storybook dialogues. Past clues disappear after discovery, future clues are initially hidden, and the journal has a readable trail counter and event count. None of the props block roads or doors.

The existing --shot QA helper now supports Fogwood, Roots, Cloudgrove and village-event viewpoints. Manual 3D camera and browser playthrough QA is still advisable after the automated scene check.

## Automated verification

- tools/world_moments_smoke.gd tests two consecutive three-step trails, region assignment, duplicate prevention, two resource-funded events and exhaustion.
- tools/world_visual_smoke.gd instantiates the game scene, validates six clue markers, two event markers, separate NPC interactions, and decoration stages restored from local save flags.
- Full Godot selftest checks story positions, progressive journal discovery, gathering costs, and marker counts.

No public co-op quests, server persistence, event schedule, new species, forced Cloudgrove resolution or weather switching is introduced. This remains on Draft PR #4 until reviewed.