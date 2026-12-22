# Bellroot

HD-2D offline action RPG on the sky-tree, built in Godot 4.7. Frog Bellkeepers, regional weather, first story arc, five callings, eight Chorlings, 24 Murmurs.

## Run
```powershell
& "D:\AI\AI Studios\20-tooling\godot\Godot_v4.7.2-stable_win64.exe" --path "D:\AI\AI Studios\10-projects\games\bellroot"
```
After a fresh copy, import once: `<godot console exe> --headless --path . --import`

## Web build
Live: https://bellroot-hd2d.vercel.app (Vercel project `bellroot-hd2d`). Do not deploy to the `bellroot` project; that is the older "First Bell" game.

```
godot --headless --path . --export-release Web build/web/index.html
cd build/web
vercel deploy --prod --yes --archive=tgz
```

Templates live in `D:/AI/AI Studios/20-tooling/godot/export_templates/`. `export_presets.cfg` excludes editor addons and effect sheets the game does not use: when adding a new effect, remove it from `exclude_filter`.

## Controls
WASD move, Shift run (solo; shared world keeps an even pace), Space dodge, Tab/click target, 1-6 abilities (equip extra slots in Skills; touch page button switches 1-4 / 5-6), E talk/gather/craft/recruit/befriend, Q swap Chorling, T command Chorling, P companions, K skills, I inventory, J journal, V wardrobe, O options, R/F/G drink potions, M map, H help, Esc close/pause. In the menu, Q and E flip pages.

Touch: floating stick on the left (push to the rim to run, solo); abilities, Dodge, Foe (next target) and Use on the right; potions bottom centre; menu button beside the minimap; tap a foe to target it. Options > Touch controls: Auto (phones, or after a first touch) / On / Off. Options > Interface size: Small / Normal / Large. Add `--touch` to a `--shot` run to capture the touch layout.

## Menu and equipment
One tabbed menu: Inventory, Hero, Skills, Journal, Map, Wardrobe, Options. Ten slots: weapon, armour, head, gloves, boots, cloak, amulet, ring, charm, bell. Inventory has filters, sorting and a detail panel with stat comparison. Head, gloves, boots, amulet and ring change stats only, not the avatar.

Phones: the layout is landscape and has only been checked in desktop windows at phone and tablet sizes. No Android or iOS export exists yet (no export templates installed).

## Regions (weather is fixed per region)
| Region | Weather | Effect |
|---|---|---|
| Chimecross | Clear dusk (rain after the story) | Healing +25% while clear |
| Orchard Boughs | Wind | Bolt/chain/blast reach +25%, fliers slowed |
| Weeping Roots | Rain | Thunder +40%, fire -35% |
| Fogwood | Fog | Creatures notice you late |
| Rimeshelf | Snow | Frost and Echo +25% |
| Storm Crown | Thunderstorm | Rain and wind effects |
| Bell Tower | Drought (rain after the story) | none |

## Builds (free mix)
A calling is only the starting kit. On the K screen:
- **Weapon:** staff (+15% spells and healing), blade (+15% close range, crit), hammer (+15% close range, resist), hook (+15% close range, recharge), bow (+15% arrows). Any skill works with any weapon.
- **Armour:** light (speed, recharge), medium (health, damage), heavy (health, resist, slower).
- **Gear items:** each weapon and armour type has 3 tiers with its own look. Tier 1 sets are sold by Tansy, tier 2 by Cog or forged, tier 3 forged with Discord Shards; guardians (and sometimes Discords) drop tier 2.
- **Attributes:** Might, Agility, Spirit, Vigor. 5 points to start, 2 per level, free to move out of combat.
- **Skills:** learn any other kit's skill for 1 skill point (level 2; the two advanced ones at level 6).
- **Chimes:** close-range hits store up to 5, each +10% on your next heal or shield.

Every calling now has the same base health. Resource name and the Clapper Blades dodge charge still follow the calling. Numbers are first guesses in `scripts/skills.gd`.

## Callings
| Calling | Element | Role | Signature |
|---|---|---|---|
| Bellstaff Keeper | Clear | Healer | Plants a resonance bell that harms foes and mends friends |
| Resonance Bow | Wind | Damage | Shots ricochet to a second foe |
| Clapper Blades | Thunder | Damage | A perfect dodge doubles the next damaging skill |
| Chime Hammer | Echo | Tank | Shockwaves; Sunder breaks armour (+30% taken) |
| Windhook | Frost | Control | Yanks small foes in; leaps into them |

Saves from the earlier seven classes load into the matching calling with skill points refunded.

## Creatures
- **Chorlings** (8): Drizzlet, Puffernote, Mossbell, Hushcap, Cindersong, Knockroot, Thundersnoot, Glimmermoth. Each is won with a Dewberry; one walks with you (Q).
- **Discords** (3): Snarl burrows and bursts up beside you, Shrill slows the party, Knell wears down anyone close.
- **Murmurs** (24): shy fragments of the broken weather-song hidden across the map; walk into one. Rewards at 6 (health), 12 (cheaper skills), 18 (damage), 24 (faster recharge).

## Town, items and quests
- **Townsfolk:** Bramble (merchant), Tansy (bellsmith: shop and forge), Old Puddle (brewer) and the notice board in Chimecross; Barley, Morel, Wick and Hoarwen in the wild regions; Cog (rare shop and forge) in the Storm Crown.
- **Money:** Chimes, from defeats, quests and selling (40% of price).
- **Loot:** each creature drops its own material; Discords and guardians drop Discord Shards.
- **Gear:** bell (damage), cloak (health, resist), charm (recharge, cost, speed). Three tiers; higher tiers are forged from lower ones.
- **Quests:** 8 one-time quests marked `!` and `?`, plus 3 rotating bounties on the board.
- Data lives in `scripts/items.gd`.

## The Hollow Belfry
Door east of the Chimecross square. Each floor is a wave; clear it, take the north stair or leave by the south-west pad. Every fifth floor is a guardian echo that drops gear (Silver at floor 5, Chorus from floor 10). The next climb starts after the last fifth floor cleared. Code: `scripts/dungeon.gd`.

## The Far Reaches

Six zones east of the Storm Crown, each with a waystone, a fixed weather and nine foes (one elder). Add or edit them in `scripts/zones.gd`.

| Zone | Level | Weather |
|---|---|---|
| Reedmarsh | 12 | rain |
| Amber Fields | 17 | wind |
| Glasswater Shore | 22 | frost |
| Emberdeep | 28 | drought |
| Starfall Heights | 34 | wind |
| The Silent Root | 42 | fog |

## Dungeons

Besides the endless Belfry, five repeatable dungeons end in a guardian. Foes track your level inside a band that starts at the dungeon's level.

| Dungeon | Door in | From level | Floors |
|---|---|---|---|
| Sunken Hollow | Reedmarsh | 12 | 3 |
| Amber Vault | Amber Fields | 18 | 4 |
| Glass Caverns | Glasswater Shore | 24 | 4 |
| Cinder Forge | Emberdeep | 31 | 5 |
| Unrung Deep | The Silent Root | 44 | 6 |

## Companions

Companions are the level of whoever recruited them. Health and power grow with it.

## Wardrobe
V swaps outfit (3), hat (3 or none) and weapon (3) on your frog. Layers come from `tools/render_layers.py` (colour plus depth) and are stacked by `scripts/look.gd`. V is appearance only (outfit and hat); the weapon shown is the one equipped.

## Story
Talk to Elder Wren, calm 4 creatures, gather 3 Resonant Wood (orchard) and 2 Cloudsilver (Fogwood, Rimeshelf),
craft the Rain Bell at the treehouse, clear the sluices (Weeping Roots, Storm Crown), enter the tower, defeat the
Parched Warden, return.
Chorlings live where they are found: Drizzlet and Mossbell (Weeping Roots), Puffernote and Glimmermoth (Orchard),
Hushcap (Fogwood), Cindersong (Rimeshelf), Knockroot (eastern Weeping Roots), Thundersnoot (Storm Crown).

Second arc: three more cracked bells with guardians in the Fogwood (Veiled Chime, level 6, blinks to you),
Rimeshelf (Frozen Peal, level 7, wide frost ring) and Storm Crown (Thunder Toll, level 9, triple strike).

## Tests and screenshots
```powershell
& "D:\AI\AI Studios\20-tooling\godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "D:\AI\AI Studios\10-projects\games\bellroot" -- --selftest
```
Screenshot: `-- --shot out.png [--town|--bag|--shop|--craft|--talk|--journal|--wheel|--orchard|--roots|--fogwood|--rime|--storm|--boss|--fogboss|--rimeboss|--stormboss|--chorling|--creatures|--title-art|--map|--perf]`

## Not built yet
Online play, bell chords and crafted bell parts, Cloudgrove and The Last Branch, songbook journal, cooking, dungeon interior.

## Advanced classes

First advancement at level 16 (20 points in its attribute), second at level 40 (45 points). Level cap 50. The choice is permanent. Each class adds passive bonuses, a signature skill and its own regalia (cosmetic; any earned set can be picked in the Wardrobe, or none).

**Reclass** (Skills, Paths): 1000 Chimes, out of combat. Starts the chosen calling at level 1 and saves the present class (up to 4 saved). Saved classes can be taken up again for free. Gear, bag and world are shared.

Edit classes in `tools/gen_paths.py`, then run it from the project root to rewrite `scripts/paths.gd`. Regalia layers: `tools/render_layers.py`.

| Calling | First (attribute) | Second (attribute) |
|---|---|---|
| Bellstaff Keeper | Choirsage (spirit) | Seraph Cantor (spirit), Tidal Oracle (vigor) |
| Bellstaff Keeper | Dawnwarden (vigor) | Sunbulwark (vigor), Lightsworn (might) |
| Bellstaff Keeper | Starchime (agility) | Comet Herald (agility), Nova Weaver (spirit) |
| Resonance Bow | Gloamstalker (agility) | Nightfeather (agility), Thornwarden (vigor) |
| Resonance Bow | Skysplitter (might) | Heavenpiercer (might), Stormfletcher (agility) |
| Resonance Bow | Echowarden (spirit) | Grove Harmonist (spirit), Windchanter (agility) |
| Clapper Blades | Mistleaper (agility) | Veilwalker (agility), Phantom Tide (spirit) |
| Clapper Blades | Hushfang (might) | Deathbell (might), Shadow Clapper (agility) |
| Clapper Blades | Stormdancer (spirit) | Thunder Regent (spirit), Sparkblade (might) |
| Chime Hammer | Great Toller (vigor) | Belfry Colossus (vigor), Oathkeeper (spirit) |
| Chime Hammer | Knellbreaker (might) | Worldringer (might), Iron Clapper (vigor) |
| Chime Hammer | Hearthringer (spirit) | Ember Choir (spirit), War Banner (might) |
| Windhook | Galebinder (spirit) | Maelstrom Sovereign (spirit), Frostweaver (vigor) |
| Windhook | Skyreaver (might) | Heavenfall (might), Chainmaster (agility) |
| Windhook | Zephyr Strider (agility) | Tempest Dancer (agility), Cloud Monk (spirit) |

## Stats, gear comparison and proficiency

- **Inventory**: selecting gear shows it beside the worn piece, with a bar per changed number (green gain, red loss) and a six-sided chart of current against previewed bonuses.
- **Hero**: chart and bars of each bonus against its limit, attribute bars, weapon and armour tiles, and proficiency for all five weapon types.
- **Skills**: ability tiles with slot and rank marks, bars for damage, cost and cooldown with the next rank previewed, and the three talent paths drawn as trees (tap to inspect, tap again to buy).
- **Weapon proficiency**: defeating foes practises the held weapon type. Five ranks, +3% damage each, +5% critical chance at rank 5.
- **Limits**: bonuses are capped (`Items.CAPS` in `scripts/items.gd`).
- **Balance table**: `godot --headless --path . -- --balance`.

## Travel

There is no map fast travel. Skipper Lotte in Chimecross hops you, one way, to any waystone you have visited. Fee: 10 Chimes plus 3 per level of the destination region.

## Phones and map textures

Phones get light graphics automatically (`scripts/lite.gd`); try it on a desktop with `-- --lite`. After editing `scripts/biome.gd`, run the game once with `-- --bake`.

## Buildings, creatures and late-game gear

- Walk up to a lit doormat and press E. Inside: The Drowsy Lily (rest), Bramble's Storeroom (general shop), Tansy's Smithy (shop and forge), Puddle's Brewhouse (cauldron), the Mill House, and one lodge in each far zone (bed and a one-time chest). Rooms live in `scripts/interiors.gd`.
- More creatures: 15 per far zone, and every other ordinary creature in the older lands has a packmate.
- Gear tiers 3 (Starforged) and 4 (Rootborn): forge them, or find them on high-level foes and deep dungeon floors. They reuse tier 2 art.
- Homeward Chime (general shop): out of combat, returns the party to Chimecross.

## Cloudgrove

The sky kingdom (`scripts/cloudgrove.gd`). At level 8, Skipper Lotte flies you up by seed-pod for 40 Chimes; Pilot Gale brings you down free. Landing, market, palace court, Netters' Rest village and a wind garden, with the Skyhall, guild, inn and two cottages to enter. Desktop views: `-- --shot x.png --sky|--market|--palace|--village`.

### Cloudgrove, step two

- Cloud banks ring every island (one MultiMesh; half as many on phones).
- Two wild islands (levels 9-12) and the Skyroot Undercroft (4 floors, level 10) in the palace court.
- Quests from Captain Hale, Pip, Reeve Tamsin and Sedge; Regent Aurel's opens after Hale's and Pip's. Finishing it offers a permanent choice: re-tie the branch or stay free.
- Reputation unlocks dyes in the Wardrobe (V) for any class: Skyweave 100, Mistmint 300, then Rootbound or Unbound at 400 depending on the choice.
- Views: `--wilds`, `--croft`, `--ending=tie|free`.

### Skyguard and Skywrought gear

- Five Cloudgrove knights (Captain Hale plus four Skyguard) wear their own plate, winged helm, lance and kite shield. NPC art only.
- Zephyra, in the Windwrights' Guild, sells the Skywrought set. Level 8 to wear. Any class can wear any piece.

| Weapon (700 Chimes) | Armour (800 Chimes) |
|---|---|
| Nimbus Staff | Skyweaver Robe (light) |
| Zephyr Edge | Galefeather Mantle (medium) |
| Galewing Bow | Stormdancer Garb (medium) |
| Thunderhead Maul | Windrider Harness (medium) |
| Skyreel Hook | Bastion Cloudplate (heavy) |

Owned sets also unlock their hats in the Wardrobe. Shop view: `-- --shot x.png --skyshop`.

## Cloudgrove: Crown Grove

A 24 by 16 sanctuary north of the Zephyr Observatory, with flowering trees and stone seating, reached by one bridge. Quiet scenic sanctuary: flowering trees, clearly marked Observatory bypass paths, bridge rail caps and stone seating. No quests or foes. Solo exploration only until a separate shared-world movement certification. Capture it with `-- --shot <path> --crown-grove`.
