# Multiplayer Weapon and Equipment Visibility Fix

## Root cause
The online multiplayer character renderer used a base calling sprite sheet instead of the game's existing layered gear compositor. Online frogs therefore did not display the equipped weapon and armor correctly.

## Implemented
- The Godot client now sends a render-only outfit, hat and weapon look as part of its WebSocket join.
- The Node server validates layer identifiers against the installed art allowlist and replicates the safe appearance in player snapshots. Unknown identifiers fall back to starter gear.
- The Godot online proxy now renders the composite equipment frame with the existing Look.frame compositor, including all animation directions. Older clients without an appearance field still use their base class sprite.
- Equipment visuals remain cosmetic metadata; they do not grant items or combat attributes or prove ownership. Single-player equipment code remains unchanged.

## Verification
- Godot gear smoke: starter/upgraded staff, sword, hook, bow, hammer and Boughwarden set produce actual 80px composite sprites and visually distinct images.
- Godot starter gear smoke: original staff and hood resolve correctly.
- Two-client Godot live smoke: Boughwarden weapon and armor are replicated from one connected frog to the other.
- Node tests: valid appearances replicate to peers; malformed/unavailable art names safely fall back.
- Full Node and Godot regression suite to be checked prior to merge.

## Remaining limitations
Changing equipment during an existing online session does not yet broadcast a new appearance; reconnecting refreshes the gear display. Persistent online ownership and server-controlled inventory are future features. No Render deployment.
