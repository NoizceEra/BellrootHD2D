# Cloudgrove Decor Wave 2

Scenery dressing only: no collision, no lights, no weather, no save data, no new terrain authority.
Code: `scripts/cloudgrove_decor_wave2.gd`, hooked from the end of `CloudgroveSkyIsles.dress(...)`.
Smoke: `tools/cloudgrove_decor_wave2_smoke.gd`.

## What it adds

Ten island rim dressings plus bridge bunting, all merged into **one `MeshInstance3D` with one surface**
(vertex colours, one material, shadow casting off), so the whole wave is a single draw call.

| Piece | Where |
|---|---|
| flower boxes, hanging moss planters (cliff face) | south (camera-facing) rims, low only |
| wind chimes, laundry lines, kites | north/side rims of residential islands |
| signposts, lantern posts (unlit emissive-colour box) | landing, market, quay, side rims |
| market stalls with striped awnings | market north rim |
| crate stacks, bollards with rope coils | Driftglass Quay and Celestial Harbor |
| bridge bunting (sagging cord + pennants) | every bridge with a 6+ long side, on the side opposite the existing `sky_swag` |

Islands dressed (index into `Cloudgrove.ISLES`): landing 0, market 1, Netters' Rest 3, Dewdrift 5,
Cloudbell Overlook 6, Kitefen 7, Driftglass Quay 9, Silverwind 10, Larkglass 11, Celestial Harbor 22.

## Placement rules (checked by the smoke)

- Every piece base is `Cloudgrove.walkable()` land, 0.8 units in from a true rim (the point 2.0 units outward is void).
- Never within 1.6 of any bridge rect, never within 3 units of the central x axis, 1.8+ apart from each other.
- Local +Z of a piece faces outward. South rim (camera side) only gets pieces at or under 1.0 high.
- Bridge strands anchor on the bridge rectangle's outer edge, never over the deck.
- Deterministic: seeded per island, so full/lite and multiplayer clients agree.

## Lite profile

`lite.on()` dresses only landing, Netters' Rest, Quay and Harbor (max 1–2 pieces per edge), four bridges,
and drops the small detail boxes (flower speckles, kite tails, chime clappers, crate barrels, stall goods).

## Not verified

Not viewed through the in-game camera or on the web (Compatibility) build; sizes, colours and clearances
against existing rim props/rails were checked numerically only.
