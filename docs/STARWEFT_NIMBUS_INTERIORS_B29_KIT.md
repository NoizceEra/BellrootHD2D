# Starweft/nimbus interiors batch 29 kit

Generator: `tools/build_starweft_nimbus_interiors_b29.py`
Assets: `art/models/starweft_nimbus_interiors_b29/` (12 GLBs + MANIFEST.json)
Placement: `scripts/starweft_nimbus_b29_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b28 hook)
Smoke: `tools/starweft_nimbus_b29_placement_smoke.gd`
Rooms shot: `tools/starweft_nimbus_b29_rooms_shot.gd`

Why these rooms: `starweft_lens` (Starweft Lens Tower, Vesper
sky observer) paired with `nimbus_camp` (Nimbus Wayfarer's
Camp, Lark cartographer), the next thinnest non-Willowmere
pair queued by b28 citadel/aether (#853); the willowmere six
remains the Hermes lane, untouched. Six new keeper props
each, distinct from starweft b2/b5/b9 kits (lens cradle, star
chart desk, skydew still, starpip perch, moonphase dial
stand, prism spectroscope bench, lens polishing turntable,
thread spool cabinet, eclipse shutter crank stand, dewpoint
hygrometer post, constellation naming slate rack,
counterweight chain hoist frame) and nimbus b2/b5/b10 kits
(upside-down map board, driftglass sorter, camp log stand,
coppercoil pack, altitude barometer post, waypoint pennant
rack, route thread spool rack, sky-current kite cradle,
waypoint lantern shelf, map drying line frame, travelling
kettle tripod, pack mending bench).

Palette: starweft indigo `4a4a8a` / dark `2c2c52` with brass,
lens pale and stargold accents; nimbus teal `3a7a8a` / dark
`224e5e` with cream canvas, coral and copper accents. Blank
labels/tags/pages only (no text/numerals), weather fixed per
region, no player weather bells, no mystery answered.

| Room | Props |
|---|---|
| starweft_lens | meridian sighting frame, blank star atlas cabinet, lens hood storage rack, brass eyepiece case bench, star-thread weaving loom, celestial globe cradle stand |
| nimbus_camp | blank itinerary board stand, tent canvas patch frame, wayfarer cloak airing rack, route cord measuring bench, blank waypoint letter box, sun-shadow sighting staff rack |

The Starweft Lens Tower reads as Vesper's observing post: the
brass meridian ring over its sighting bar, blank atlases
shelved in the narrow cabinet, lens hoods racked by size,
eyepiece cases clasped on the bench, star thread woven into
the night cloth on the loom, and the blank celestial globe
cradled in its brass ring. The Nimbus Wayfarer's Camp reads
as Lark's cartographer camp: the blank itinerary board over
its waypoint pegs, patched tent canvas on the frame, cloaks
airing on the bar, route cord coiled and stretched on the
measuring bench, blank letters in the waypoint letter box,
and sun-shadow sighting staffs racked by their blank discs.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6, z -0.85/0.2/1.9
west in both rooms; starweft east-north narrow atlas rack at
(2.3,-0.55), clear of the observatory lens at (3.7,-1.7);
nimbus east rows z -0.25/1.3/2.9, clear of the home table at
(2.8,-1.2) and the sky-rootway floor grate at (3,2.15).
Wall/north/south gaps left free for the placement lane.
Clear of b2/b5/b9/b10 kits, furnish, resident spot
(-3.55,2.65), entry corridor and all entry/rest/inspect/
chest/gather/counter spots (smoke-asserted).

Weight: avg 18.1 KB / 339 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
