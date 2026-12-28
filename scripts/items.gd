## Items, recipes, shops, townsfolk, quests and the inventory rules. Everything lives in game.flags.

const Skills := preload("res://scripts/skills.gd")

const STORY_ITEMS := ["wood", "silver", "dew"]       # kept as their own flags for the story
const SLOTS := {"weapon": "Weapon", "armour": "Armour", "head": "Head", "gloves": "Gloves", "boots": "Boots",
	"cloak": "Cloak", "amulet": "Amulet", "ring": "Ring", "charm": "Charm", "bell": "Bell"}
const RARITY := [Color("f2ead8"), Color("8ae89a"), Color("7ac0ff"), Color("d59aff"), Color("ffa850"), Color("ff6a6a")]

## kind: material, use or gear. "value" is the shop price; selling pays 40%.
const ITEMS := {
	"chimecross_reedrunner_browband": {"name": "Reedrunner Browband","kind": "gear","slot": "head","tier": 0,"icon": "chimecross_reedrunner_browband","rarity": 1,"value": 110,"stats": {"crit": 0.022,"haste": 0.008},"desc": "A bent twig braid with an asymmetric reed knot keeps sweat out of the eyes."},
	"chimecross_oakbell_helm": {"name": "Oakbell Helm","kind": "gear","slot": "head","tier": 0,"icon": "chimecross_oakbell_helm","rarity": 1,"value": 130,"stats": {"crit": 0.015,"ward": 0.012},"desc": "An open-faced oak crest carries a tiny hammered bell above its timber ribs."},
	"chimecross_reedrunner_rollcape": {"name": "Reedrunner Rollcape","kind": "gear","slot": "cloak","tier": 0,"icon": "chimecross_reedrunner_rollcape","rarity": 1,"value": 110,"stats": {"hp": 0.065,"speed": 0.018},"desc": "A rolled travel cloak is lashed diagonally over an uneven split drape."},
	"chimecross_oakbell_backshield": {"name": "Oakbell Backshield","kind": "gear","slot": "cloak","tier": 0,"icon": "chimecross_oakbell_backshield","rarity": 1,"value": 130,"stats": {"hp": 0.08,"ward": 0.016},"desc": "Three carved shingles protect the spine beneath a leather fastener."},
	"chimecross_reedrunner_striders": {"name": "Reedrunner Striders","kind": "gear","slot": "boots","tier": 0,"icon": "chimecross_reedrunner_striders","rarity": 1,"value": 110,"stats": {"speed": 0.042},"desc": "Crossed reed straps and stitched heel cuffs make a flexible walking shoe."},
	"chimecross_oakbell_sabatons": {"name": "Oakbell Sabatons","kind": "gear","slot": "boots","tier": 0,"icon": "chimecross_oakbell_sabatons","rarity": 1,"value": 130,"stats": {"speed": 0.025,"hp": 0.025},"desc": "Two-piece oak toe guards and riveted heels give a sure step under armor."},
	"innerroads_rimeglass_visor": {"name": "Rimeglass Visor","kind": "gear","slot": "head","tier": 1,"icon": "innerroads_rimeglass_visor","rarity": 2,"value": 430,"stats": {"crit": 0.042,"ward": 0.018},"desc": "Twin frostglass brow panels are framed in steel above the eyes.","req": 6},
	"innerroads_thunderkeel_crest": {"name": "Thunderkeel Crest","kind": "gear","slot": "head","tier": 1,"icon": "innerroads_thunderkeel_crest","rarity": 2,"value": 450,"stats": {"crit": 0.035,"hp": 0.035},"desc": "Swept metal crests catch the wind around a luminous storm stud.","req": 6},
	"innerroads_rimeglass_frostveil": {"name": "Rimeglass Frostveil","kind": "gear","slot": "cloak","tier": 1,"icon": "innerroads_rimeglass_frostveil","rarity": 2,"value": 430,"stats": {"hp": 0.115,"ward": 0.035},"desc": "Staggered translucent icicle panels hang from a crescent shoulder loop.","req": 6},
	"innerroads_thunderkeel_stormtail": {"name": "Thunderkeel Stormtail","kind": "gear","slot": "cloak","tier": 1,"icon": "innerroads_thunderkeel_stormtail","rarity": 2,"value": 450,"stats": {"hp": 0.13,"ward": 0.025},"desc": "Two plated vanes are hinged to a narrow spine brace for storm crossings.","req": 6},
	"innerroads_rimeglass_treads": {"name": "Rimeglass Treads","kind": "gear","slot": "boots","tier": 1,"icon": "innerroads_rimeglass_treads","rarity": 2,"value": 430,"stats": {"speed": 0.07,"ward": 0.012},"desc": "Wide crystalline wedges protect the instep and heel from frozen stone.","req": 6},
	"innerroads_thunderkeel_boots": {"name": "Thunderkeel Boots","kind": "gear","slot": "boots","tier": 1,"icon": "innerroads_thunderkeel_boots","rarity": 2,"value": 450,"stats": {"speed": 0.05,"hp": 0.045},"desc": "A steel instep cage and a luminous heel stud reinforce a thick sole.","req": 6},
	"lebellia_marshal_beret": {"name": "Marshal Beret","kind": "gear","slot": "head","tier": 2,"icon": "lebellia_marshal_beret","rarity": 3,"value": 1230,"stats": {"crit": 0.075,"haste": 0.015},"desc": "A lapis beret with a civic badge and angled ceremonial plume.","req": 12},
	"lebellia_council_diadem": {"name": "Council Diadem","kind": "gear","slot": "head","tier": 2,"icon": "lebellia_council_diadem","rarity": 3,"value": 1250,"stats": {"crit": 0.055,"ward": 0.04},"desc": "Arched brass panels surround a lapis stone in this open ceremonial crown.","req": 12},
	"lebellia_marshal_pennant": {"name": "Marshal Pennant","kind": "gear","slot": "cloak","tier": 2,"icon": "lebellia_marshal_pennant","rarity": 3,"value": 1230,"stats": {"hp": 0.16,"haste": 0.04},"desc": "An offset civic pennant bears a gold chevron and a single shoulder clasp.","req": 12},
	"lebellia_council_velvettrain": {"name": "Council Velvettrain","kind": "gear","slot": "cloak","tier": 2,"icon": "lebellia_council_velvettrain","rarity": 3,"value": 1250,"stats": {"hp": 0.18,"ward": 0.05},"desc": "Scalloped velvet panels and a separate gilded chain honor the council.","req": 12},
	"lebellia_marshal_marchers": {"name": "Marshal Marchers","kind": "gear","slot": "boots","tier": 2,"icon": "lebellia_marshal_marchers","rarity": 3,"value": 1230,"stats": {"speed": 0.1,"haste": 0.018},"desc": "Stiff lapis gaiters and brass heel straps keep pace in a civic march.","req": 12},
	"lebellia_council_greaves": {"name": "Council Greaves","kind": "gear","slot": "boots","tier": 2,"icon": "lebellia_council_greaves","rarity": 3,"value": 1250,"stats": {"speed": 0.07,"hp": 0.06},"desc": "Articulated gold arch guards and lapis heel stones protect ceremonial steps.","req": 12},
	"underroot_mothlight_cap": {"name": "Mothlight Cap","kind": "gear","slot": "head","tier": 3,"icon": "underroot_mothlight_cap","rarity": 4,"value": 2600,"stats": {"crit": 0.085,"cost": 0.03},"desc": "A soft inspection cap bears two cloth fins and a small amber lamp.","req": 22},
	"underroot_bastion_cage": {"name": "Bastion Cage","kind": "gear","slot": "head","tier": 3,"icon": "underroot_bastion_cage","rarity": 4,"value": 2620,"stats": {"crit": 0.07,"ward": 0.055},"desc": "Rear mineral bars and a luminous crown prism protect an open face.","req": 22},
	"underroot_mothlight_dustveil": {"name": "Mothlight Dustveil","kind": "gear","slot": "cloak","tier": 3,"icon": "underroot_mothlight_dustveil","rarity": 4,"value": 2600,"stats": {"hp": 0.19,"cost": 0.06},"desc": "Wing-shaped dust panels are stitched in amber thread for low-light surveys.","req": 22},
	"underroot_bastion_shuttercape": {"name": "Bastion Shuttercape","kind": "gear","slot": "cloak","tier": 3,"icon": "underroot_bastion_shuttercape","rarity": 4,"value": 2620,"stats": {"hp": 0.24,"ward": 0.065},"desc": "Three interlocking mineral slats and a central lamp shield the spine.","req": 22},
	"underroot_mothlight_slippers": {"name": "Mothlight Slippers","kind": "gear","slot": "boots","tier": 3,"icon": "underroot_mothlight_slippers","rarity": 4,"value": 2600,"stats": {"speed": 0.12,"cost": 0.025},"desc": "Padded survey soles use a dust-repellent flap and copper-thread heel seam.","req": 22},
	"underroot_bastion_crushers": {"name": "Bastion Crushers","kind": "gear","slot": "boots","tier": 3,"icon": "underroot_bastion_crushers","rarity": 4,"value": 2620,"stats": {"speed": 0.09,"hp": 0.07},"desc": "Segmented mineral toe armor and a glowing rear seam reinforce a heavy boot.","req": 22},
	"innerroads_kiteweaver_tunic": {"name": "Kiteweaver Tunic","kind": "gear","slot": "armour","tier": 1,"req": 6,"icon": "innerroads_kiteweaver_tunic","rarity": 2,"value": 440,"stats": {"cost": 0.06,"hp": 0.055},"desc": "Wind-held sailcloth and a knotted side sash leave the casting arm free.","type": "light","art": "robe1"},
	"innerroads_rimeglass_jack": {"name": "Rimeglass Jack","kind": "gear","slot": "armour","tier": 1,"req": 6,"icon": "innerroads_rimeglass_jack","rarity": 2,"value": 450,"stats": {"hp": 0.06,"ward": 0.02},"desc": "Glasswater rime ribs protect a padded travel jacket.","type": "medium","art": "leather1"},
	"innerroads_thunderkeel_plate": {"name": "Thunderkeel Plate","kind": "gear","slot": "armour","tier": 1,"req": 6,"icon": "innerroads_thunderkeel_plate","rarity": 2,"value": 475,"stats": {"hp": 0.07,"ward": 0.015},"desc": "A peaked storm keel and swept pauldrons channel the force of a crossing.","type": "heavy","art": "plate1"},
	"innerroads_kitecrest": {"name": "Kitecrest","kind": "gear","slot": "head","tier": 1,"req": 6,"icon": "innerroads_kitecrest","rarity": 2,"value": 400,"stats": {"crit": 0.04,"speed": 0.015},"desc": "An open crown with two wind-cut fins and a silver clasp."},
	"innerroads_sailwing": {"name": "Sailwing","kind": "gear","slot": "cloak","tier": 1,"req": 6,"icon": "innerroads_sailwing","rarity": 2,"value": 420,"stats": {"hp": 0.1,"haste": 0.025},"desc": "Two independent sail panels are held by flax battens."},
	"innerroads_rimeclasp_sandals": {"name": "Rimeclasp Sandals","kind": "gear","slot": "boots","tier": 1,"req": 6,"icon": "innerroads_rimeclasp_sandals","rarity": 2,"value": 410,"stats": {"speed": 0.065,"ward": 0.015},"desc": "Faceted soles, wrapped ankle straps and a raised heel fin grip frost."},
	"lebellia_inkscribe_coat": {"name": "Inkscribe Coat","kind": "gear","slot": "armour","tier": 2,"req": 12,"icon": "lebellia_inkscribe_coat","rarity": 3,"value": 1350,"stats": {"hp": 0.13,"cost": 0.05},"desc": "A split archive coat with scroll pockets and the crossed sash of a scribe.","type": "light","art": "robe2"},
	"lebellia_chorusmarshal_doublet": {"name": "Chorusmarshal Doublet","kind": "gear","slot": "armour","tier": 2,"req": 12,"icon": "lebellia_chorusmarshal_doublet","rarity": 3,"value": 1400,"stats": {"hp": 0.14,"haste": 0.035},"desc": "Quilted civic diamonds and gilded epaulettes mark a marshal of the chorus.","type": "medium","art": "leather2"},
	"lebellia_council_aegis": {"name": "Council Aegis","kind": "gear","slot": "armour","tier": 2,"req": 12,"icon": "lebellia_council_aegis","rarity": 3,"value": 1450,"stats": {"hp": 0.15,"ward": 0.035},"desc": "Brass arch plates and an enamel medallion echo the council halls.","type": "heavy","art": "plate2"},
	"lebellia_quill_circlet": {"name": "Quill Circlet","kind": "gear","slot": "head","tier": 2,"req": 12,"icon": "lebellia_quill_circlet","rarity": 3,"value": 1125,"stats": {"crit": 0.07,"cost": 0.02},"desc": "A pen-nib crest recalls the keepers of testimony."},
	"lebellia_banner_drape": {"name": "Banner Drape","kind": "gear","slot": "cloak","tier": 2,"req": 12,"icon": "lebellia_banner_drape","rarity": 3,"value": 1250,"stats": {"hp": 0.15,"ward": 0.045},"desc": "A notched civic banner, embroidered diamond and two separate clasps."},
	"lebellia_procession_sabots": {"name": "Procession Sabots","kind": "gear","slot": "boots","tier": 2,"req": 12,"icon": "lebellia_procession_sabots","rarity": 3,"value": 1150,"stats": {"speed": 0.085,"hp": 0.035},"desc": "Carved wood, lapis toes and gold straps for the kingdom processions."},
	"underroot_mothlight_smock": {"name": "Mothlight Smock","kind": "gear","slot": "armour","tier": 3,"req": 22,"icon": "underroot_mothlight_smock","rarity": 4,"value": 2650,"stats": {"hp": 0.17,"cost": 0.07},"desc": "Folded dust cloth and a shuttered chest lamp for a dark survey.","type": "light","art": "robe2"},
	"underroot_archive_spine_harness": {"name": "Archive-Spine Harness","kind": "gear","slot": "armour","tier": 3,"req": 22,"icon": "underroot_archive_spine_harness","rarity": 4,"value": 2750,"stats": {"hp": 0.18,"haste": 0.045,"ward": 0.025},"desc": "Fossil ribs brace a rear record frame and copper straps.","type": "medium","art": "leather2"},
	"underroot_veinlight_bastion": {"name": "Veinlight Bastion","kind": "gear","slot": "armour","tier": 3,"req": 22,"icon": "underroot_veinlight_bastion","rarity": 4,"value": 2850,"stats": {"hp": 0.2,"ward": 0.05},"desc": "Interlocking slate blocks and illuminated mineral seams form a salvage bastion.","type": "heavy","art": "plate2"},
	"underroot_lenswarden_hood": {"name": "Lenswarden Hood","kind": "gear","slot": "head","tier": 3,"req": 22,"icon": "underroot_lenswarden_hood","rarity": 4,"value": 2500,"stats": {"crit": 0.09,"ward": 0.02},"desc": "An open-faced survey hood bears an asymmetric amber inspection lens."},
	"underroot_lanternfold": {"name": "Lanternfold","kind": "gear","slot": "cloak","tier": 3,"req": 22,"icon": "underroot_lanternfold","rarity": 4,"value": 2700,"stats": {"hp": 0.21,"ward": 0.065},"desc": "Segmented protective panels fold around separate copper hinges and lamp clasps."},
	"underroot_boregrip_boots": {"name": "Boregrip Boots","kind": "gear","slot": "boots","tier": 3,"req": 22,"icon": "underroot_boregrip_boots","rarity": 4,"value": 2550,"stats": {"speed": 0.115,"hp": 0.035},"desc": "Cleated toe blocks and reinforced heel armor grip the deep routes."},
	"chimecross_seedkeeper_vest": {"name": "Seedkeeper Vest","kind": "gear","slot": "armour","tier": 0,"icon": "chimecross_seedkeeper_vest","rarity": 1,"value": 105,"stats": {"cost": 0.015},"desc": "A seed keeper stitches separate seed pockets into a flax waistcoat for the road.","type": "light","art": "robe0"},
	"chimecross_reedrunner_harness": {"name": "Reedrunner Harness","kind": "gear","slot": "armour","tier": 0,"icon": "chimecross_reedrunner_harness","rarity": 1,"value": 115,"stats": {"speed": 0.015},"desc": "Diagonal reed straps and a field-map roll keep both hands free on the inner paths.","type": "medium","art": "leather0"},
	"chimecross_oakbell_cuirass": {"name": "Oakbell Cuirass","kind": "gear","slot": "armour","tier": 0,"icon": "chimecross_oakbell_cuirass","rarity": 1,"value": 125,"stats": {"hp": 0.025},"desc": "Scalloped oak plates shelter a small bronze bell, a reminder of the first crossing.","type": "heavy","art": "plate0"},
	"chimecross_bellflower_cap": {"name": "Bellflower Cap","kind": "gear","slot": "head","tier": 0,"icon": "chimecross_bellflower_cap","rarity": 1,"value": 110,"stats": {"crit": 0.025},"desc": "Five curved bellflower petals frame an open crown without hiding the wearers eyes."},
	"chimecross_petalshawl": {"name": "Petalshawl","kind": "gear","slot": "cloak","tier": 0,"icon": "chimecross_petalshawl","rarity": 1,"value": 120,"stats": {"hp": 0.075,"ward": 0.01},"desc": "A five-panel travel shawl with separate brass clasps; it rests over the chest armor."},
	"chimecross_rootstep_shoes": {"name": "Rootstep Shoes","kind": "gear","slot": "boots","tier": 0,"icon": "chimecross_rootstep_shoes","rarity": 1,"value": 110,"stats": {"speed": 0.035},"desc": "Three woven root ribs protect each broad frog foot while leaving the step supple."},
	"loose_slate_cog": {"name":"Loose Slate Cog","kind":"material","icon":"loose_slate_cog","rarity":1,"value":7,"desc":"A roof-slate gear fallen from a Cobblepeck's brass winding pin."},
	"comb_plume": {"name":"Comb Plume","kind":"material","icon":"comb_plume","rarity":3,"value":34,"desc":"A cobalt plume with gold flecks shed by the Thundercomb Roc."},
	"glasslily_film": {"name":"Glasslily Film","kind":"material","icon":"glasslily_film","rarity":2,"value":25,"desc":"A thin lilac sheet left floating in a Lilyglass Lurker's wake."},
	"gilt_hedge_sprig": {"name":"Gilt Hedge Sprig","kind":"material","icon":"gilt_hedge_sprig","rarity":2,"value":26,"desc":"A tidy sprig from the Hedge Herald with one golden eyespot."},
	"veinlight_scale": {"name":"Veinlight Scale","kind":"material","icon":"veinlight_scale","rarity":3,"value":43,"desc":"A slate-dark scale from a Borewyrm with a thin lit mineral vein."},
	"sunseed_floss": {"name":"Sunseed Floss","kind":"material","icon":"sunseed_floss","rarity":2,"value":32,"desc":"Windborne silk gathered from the tuft of a Prairie Dustcloak."},
	"burrow_wax": {"name":"Burrow Wax","kind":"material","icon":"burrow_wax","rarity":1,"value":6,"desc":"Honey-warm wax from a Candlecap Mole's lantern cap."},
	"hushdown_tuft": {"name":"Hushdown Tuft","kind":"material","icon":"hushdown_tuft","rarity":2,"value":23,"desc":"Silvery down that keeps a little Cloudgrove air caught between the strands."},
	"amber_reedglass": {"name":"Amber Reedglass","kind":"material","icon":"amber_reedglass","rarity":2,"value":24,"desc":"An amber droplet hardened inside a Lilyglass reed-cage."},
	"lapis_drumskin": {"name":"Lapis Drumskin","kind":"material","icon":"lapis_drumskin","rarity":2,"value":25,"desc":"A lapis drum skin from an enchanted Lebellia practice drum."},
	"fossil_frond": {"name":"Fossil Frond","kind":"material","icon":"fossil_frond","rarity":3,"value":43,"desc":"A petrified fern plate with a bright green seam from the Brass Archive."},
	"thistle_fleece": {"name":"Thistle Fleece","kind":"material","icon":"thistle_fleece","rarity":2,"value":34,"desc":"Thistle-studded fleece left on the off-road verge at Outer Watch."},
	"spiral_vane": {"name":"Spiral Vane","kind":"material","icon":"spiral_vane","rarity":2,"value":22,"desc":"A small rotor a Sailwhorl leaves behind at Galecrest Verge."},
	"willow_fang": {"name":"Willow Fang","kind":"material","icon":"willow_fang","rarity":2,"value":24,"desc":"A polished bankwood fang from a Willowsnap Gharial."},
	"fountain_patina": {"name":"Fountain Patina","kind":"material","icon":"fountain_patina","rarity":2,"value":25,"desc":"Verdigris shed by the Spoutling Gargoyle in Lebellia's service yard."},
	"rushbarb": {"name":"Rushbarb","kind":"material","icon":"rushbarb","rarity":2,"value":31,"desc":"A tough grass spur from the rake of an Outer Watch Rushclaw Grazer."},
	"sifted_down": {"name": "Sifted Down", "kind": "material", "icon": "feather", "rarity": 0, "value": 2, "desc": "Flour-pale fluff left behind by a Marmot. Useful for softening a millfelt stitch."},
	"millfelt_wrap": {"name": "Millfelt Wrap", "kind": "material", "icon": "cloak_0", "rarity": 0, "value": 4, "desc": "A soft hand-stitched mill cloth for trade. It offers no battle bonus."},
	"pealpetal": {"name": "Pealpetal", "kind": "material", "icon": "pealpetal", "rarity": 1, "value": 10, "desc": "Soft pink petals from a Pealbud. They hum against a cookpot."},
	"wickthread": {"name": "Rainwick Thread", "kind": "material", "icon": "wickthread", "rarity": 1, "value": 13, "desc": "Braided root fibre that channels rain away from the light."},
	"echo_knot": {"name": "Echo Knot", "kind": "material", "icon": "echo_knot", "rarity": 1, "value": 18, "desc": "A small wooden knot with one note trapped in the grain."},
	"budbell_tea": {"name": "Budbell Tea", "kind": "use", "icon": "budbell_tea", "rarity": 1, "value": 27, "heal": 0.28, "mana": 0.26, "desc": "Restores 28% health and 26% of your resource."},
	"rainwick_wrap": {"name": "Rainwick Wrap", "kind": "gear", "slot": "cloak", "tier": 0, "req": 3, "icon": "rainwick_wrap", "rarity": 1, "value": 132, "stats": {"hp": 0.055, "ward": 0.024}, "desc": "A small woven cloak that trades some health for damage resistance."},
	"whisper_bell": {"name": "Whisper Bell", "kind": "gear", "slot": "bell", "tier": 1, "req": 5, "icon": "whisper_bell", "rarity": 2, "value": 260, "stats": {"haste": 0.04, "cost": 0.055}, "desc": "A wooden bell that favors faster recharge and cheaper skills over raw damage."},
	"kiln_pepper": {"name": "Kiln Pepper", "kind": "material", "icon": "kiln_pepper", "rarity": 1, "value": 31, "desc": "A red seed roasted inside a Kilnback's plates. Emberdeep cooks brew it for the forge shift."},
	"star_silk": {"name": "Starspool Silk", "kind": "material", "icon": "star_silk", "rarity": 2, "value": 39, "desc": "A strand so light it pulls upward. From Starfall Heights."},
	"hush_pollen": {"name": "Hush Pollen", "kind": "material", "icon": "hush_pollen", "rarity": 2, "value": 47, "desc": "Rose-violet dust from the Silent Root. Its hush makes a fine lining for a mantle."},
	"kilnwake": {"name": "Kilnwake Draught", "kind": "use", "icon": "kilnwake", "rarity": 2, "value": 46, "mana": 0.70, "cleanse": ["burn"], "desc": "Restores 70% of your resource and puts out burning."},
	"starweft_treads": {"name": "Starweft Treads", "kind": "gear", "slot": "boots", "tier": 3, "req": 34, "icon": "starweft_treads", "rarity": 4, "value": 1550, "stats": {"speed": 0.09, "haste": 0.055}, "desc": "Boots woven light for quicker steps and quicker skills."},
	"hushbloom_mantle": {"name": "Hushbloom Mantle", "kind": "gear", "slot": "cloak", "tier": 4, "req": 42, "icon": "hushbloom_mantle", "rarity": 4, "value": 2250, "stats": {"ward": 0.075, "cost": 0.10}, "desc": "A pollen-lined cloak that favors damage resistance and cheaper skills over extra health."},
	"lantern_amber": {"name": "Lantern Amber", "kind": "material", "icon": "lantern_amber", "rarity": 1, "value": 24, "desc": "Warm resin from a Reedmarsh Lantern Snail. Keeps the chill out of broth."},
	"rime_quill": {"name": "Rime Tuft", "kind": "material", "icon": "rime_quill", "rarity": 1, "value": 28, "desc": "Glassy fur from Glasswater's Rimeback Hares. Stays cold next to the forge."},
	"kite_membrane": {"name": "Kitefin Veil", "kind": "material", "icon": "kite_membrane", "rarity": 1, "value": 22, "desc": "A papery fin shed by a Kitefin Ray. Holds a little of Cloudgrove's wind."},
	"lantern_broth": {"name": "Lantern Broth", "kind": "use", "icon": "lantern_broth", "rarity": 2, "value": 52, "cleanse": ["slow"], "shield": 0.22, "desc": "Clears slow and shields you for 22% of your maximum health."},
	"rimeglass_loop": {"name": "Rimeglass Loop", "kind": "gear", "slot": "ring", "tier": 2, "req": 22, "icon": "rimeglass_loop", "rarity": 3, "value": 730, "stats": {"haste": 0.065, "ward": 0.025}, "desc": "A Glasswater ring for quicker skills and a little extra protection."},
	"gale_thread": {"name": "Gale-Thread Charm", "kind": "gear", "slot": "charm", "tier": 1, "req": 12, "icon": "gale_thread", "rarity": 2, "value": 480, "stats": {"cost": 0.08, "speed": 0.05}, "desc": "Cloudgrove thread that takes some of the effort out of travel and casting."},
	"wood": {"name": "Resonant Wood", "kind": "story", "icon": "wood", "rarity": 1, "value": 0, "desc": "Hums when tapped. Needed for the Rain Bell."},
	"silver": {"name": "Cloudsilver", "kind": "story", "icon": "silver", "rarity": 2, "value": 0, "desc": "Cold as high air. Needed for the Rain Bell."},
	"dew": {"name": "Dewberry", "kind": "story", "icon": "dew", "rarity": 1, "value": 0, "desc": "A Chorling cannot resist one."},
	"pith": {"name": "Ember Pith", "kind": "material", "icon": "pith", "rarity": 0, "value": 12, "desc": "Warm core of a Pith Forager."},
	"bark": {"name": "Rootbark", "kind": "material", "icon": "bark", "rarity": 0, "value": 14, "desc": "Tough plating from a Root Warden."},
	"spark": {"name": "Drumspark", "kind": "material", "icon": "spark", "rarity": 0, "value": 16, "desc": "A crackle caught from a Storm Drummer."},
	"feather": {"name": "Gale Feather", "kind": "material", "icon": "feather", "rarity": 0, "value": 10, "desc": "Never quite settles."},
	"mist": {"name": "Mist Drop", "kind": "material", "icon": "mist", "rarity": 0, "value": 15, "desc": "What an Echo leaves behind."},
	"sky_dew": {"name": "Dewdrift Seed", "kind": "material", "icon": "dew", "rarity": 1, "value": 28, "desc": "A floating nursery seed."},
	"kite_silk": {"name": "Kitefen Silk", "kind": "material", "icon": "feather", "rarity": 1, "value": 30, "desc": "A spool woven with the wind."},
	"driftglass": {"name": "Driftglass Fragment", "kind": "material", "icon": "shard", "rarity": 2, "value": 36, "desc": "Skyglass marked with forgotten routes."},
	"shard": {"name": "Discord Shard", "kind": "material", "icon": "shard", "rarity": 2, "value": 40, "desc": "A splinter of the broken song."},
	"ember_resin": {"name": "Ember Resin", "kind": "material", "icon": "pith", "rarity": 1, "value": 16, "refined": true, "desc": "Pith Forager cores strained through Gale Feathers. Used in ember salve and staffwork."},
	"mire_salts": {"name": "Mire Salts", "kind": "material", "icon": "mist", "rarity": 1, "value": 18, "refined": true, "desc": "Echo mist settled on Root Warden bark. Binds protective brews and Marshguard armour."},
	"stormglass": {"name": "Stormglass", "kind": "material", "icon": "shard", "rarity": 2, "value": 28, "refined": true, "desc": "Storm Drummer sparks set inside a Discord Shard. Holds a charge for brewers and bellsmiths."},
	"potion_red": {"name": "Berry Tonic", "kind": "use", "icon": "potion_red", "rarity": 0, "value": 25, "heal": 0.45, "desc": "Restores 45% health."},
	"potion_blue": {"name": "Breath Draught", "kind": "use", "icon": "potion_blue", "rarity": 0, "value": 25, "mana": 0.6, "desc": "Restores 60% of your resource."},
	"stew": {"name": "Hearth Stew", "kind": "use", "icon": "stew", "rarity": 1, "value": 55, "heal": 1.0, "mana": 1.0, "desc": "Restores everything."},
	"tonic": {"name": "Thunder Cordial", "kind": "use", "icon": "tonic", "rarity": 1, "value": 60, "buff": 60.0, "desc": "+20% damage for a minute."},
	"ember_salve": {"name": "Ember Salve", "kind": "use", "icon": "potion_red", "rarity": 2, "value": 32, "heal": 0.7, "cleanse": ["burn"], "desc": "Restores 70% health and puts out burning."},
	"windwake_draught": {"name": "Windwake Draught", "kind": "use", "icon": "potion_blue", "rarity": 2, "value": 34, "mana": 0.9, "cleanse": ["slow"], "desc": "Restores 90% of your resource and clears slowing effects."},
	"rootguard_decoction": {"name": "Rootguard Decoction", "kind": "use", "icon": "stew", "rarity": 2, "value": 55, "shield": 0.3, "desc": "Grants a shield equal to 30% of max health. Does not stack with existing shields."},
	"stormsong_reserve": {"name": "Stormsong Reserve", "kind": "use", "icon": "tonic", "rarity": 2, "value": 80, "buff": 90.0, "desc": "+20% damage for 90 seconds. Does not stack with other cordials."},
	"bell_0": {"name": "Copper Bell", "kind": "gear", "slot": "bell", "icon": "bell_0", "rarity": 1, "value": 150, "stats": {"power": 0.08}},
	"bell_1": {"name": "Silverpeal Bell", "kind": "gear", "slot": "bell", "icon": "bell_1", "rarity": 2, "value": 480, "stats": {"power": 0.12}},
	"bell_2": {"name": "Chorus Bell", "kind": "gear", "slot": "bell", "icon": "bell_2", "rarity": 3, "value": 1200, "stats": {"power": 0.18}},
	"cloak_0": {"name": "Reedweave Cloak", "kind": "gear", "slot": "cloak", "icon": "cloak_0", "rarity": 1, "value": 120, "stats": {"hp": 0.1}},
	"cloak_1": {"name": "Mistwarden Cloak", "kind": "gear", "slot": "cloak", "icon": "cloak_1", "rarity": 2, "value": 380, "stats": {"hp": 0.14, "ward": 0.04}},
	"cloak_2": {"name": "Rootsong Mantle", "kind": "gear", "slot": "cloak", "icon": "cloak_2", "rarity": 3, "value": 1000, "stats": {"hp": 0.2, "ward": 0.08}},
	"keepers_pitchpipe": {"name": "Keeper's Pitch-pipe", "kind": "gear", "slot": "amulet", "tier": 1, "icon": "amulet_0", "rarity": 2, "value": 360, "stats": {"cost": 0.08, "haste": 0.04}, "desc": "A sluice-keeper's little pipe. It only ever plays the first note."},
	"nursery_warm_ring": {"name": "Nursery Warm-ring", "kind": "gear", "slot": "ring", "tier": 1, "icon": "ring_1", "rarity": 2, "value": 380, "stats": {"power": 0.05, "haste": 0.03}, "desc": "Holds a little heat, evenly, the way a nurse likes it."},
	"kite_knot_charm": {"name": "Kite-knot Charm", "kind": "gear", "slot": "charm", "tier": 1, "icon": "charm_0", "rarity": 2, "value": 360, "stats": {"speed": 0.07, "haste": 0.04}, "desc": "A supper-kite knot. It tugs gently toward home."},
	"charm_0": {"name": "Leaf Charm", "kind": "gear", "slot": "charm", "icon": "charm_0", "rarity": 1, "value": 140, "stats": {"haste": 0.08}},
	"charm_1": {"name": "Tide Charm", "kind": "gear", "slot": "charm", "icon": "charm_1", "rarity": 2, "value": 420, "stats": {"cost": 0.18}},
	"charm_2": {"name": "Discord Heart", "kind": "gear", "slot": "charm", "icon": "charm_2", "rarity": 3, "value": 900, "stats": {"power": 0.08, "speed": 0.12, "haste": 0.08}},
	"w_staff0": {"name": "Bell Staff", "kind": "gear", "slot": "weapon", "type": "staff", "tier": 0, "art": "staff0", "icon": "staff0", "rarity": 0, "value": 90, "stats": {}},
	"w_staff1": {"name": "Silverpeal Staff", "kind": "gear", "slot": "weapon", "type": "staff", "tier": 1, "art": "staff1", "icon": "staff1", "rarity": 2, "value": 420, "stats": {"power": 0.1}},
	"w_staff2": {"name": "Chorus Staff", "kind": "gear", "slot": "weapon", "type": "staff", "tier": 2, "art": "staff2", "icon": "staff2", "rarity": 3, "value": 1300, "stats": {"power": 0.2}},
	"w_sword0": {"name": "Chime Blade", "kind": "gear", "slot": "weapon", "type": "sword", "tier": 0, "art": "sword0", "icon": "sword0", "rarity": 0, "value": 90, "stats": {}},
	"w_sword1": {"name": "Silverpeal Blade", "kind": "gear", "slot": "weapon", "type": "sword", "tier": 1, "art": "sword1", "icon": "sword1", "rarity": 2, "value": 420, "stats": {"power": 0.1}},
	"w_sword2": {"name": "Chorus Blade", "kind": "gear", "slot": "weapon", "type": "sword", "tier": 2, "art": "sword2", "icon": "sword2", "rarity": 3, "value": 1300, "stats": {"power": 0.2}},
	"w_bow0": {"name": "Resonance Bow", "kind": "gear", "slot": "weapon", "type": "bow", "tier": 0, "art": "bow0", "icon": "bow0", "rarity": 0, "value": 90, "stats": {}},
	"w_bow1": {"name": "Silverpeal Bow", "kind": "gear", "slot": "weapon", "type": "bow", "tier": 1, "art": "bow1", "icon": "bow1", "rarity": 2, "value": 420, "stats": {"power": 0.1}},
	"w_bow2": {"name": "Chorus Bow", "kind": "gear", "slot": "weapon", "type": "bow", "tier": 2, "art": "bow2", "icon": "bow2", "rarity": 3, "value": 1300, "stats": {"power": 0.2}},
	"w_hammer0": {"name": "Chime Hammer", "kind": "gear", "slot": "weapon", "type": "hammer", "tier": 0, "art": "hammer0", "icon": "hammer0", "rarity": 0, "value": 90, "stats": {}},
	"w_hammer1": {"name": "Silverpeal Hammer", "kind": "gear", "slot": "weapon", "type": "hammer", "tier": 1, "art": "hammer1", "icon": "hammer1", "rarity": 2, "value": 420, "stats": {"power": 0.1}},
	"w_hammer2": {"name": "Chorus Hammer", "kind": "gear", "slot": "weapon", "type": "hammer", "tier": 2, "art": "hammer2", "icon": "hammer2", "rarity": 3, "value": 1300, "stats": {"power": 0.2}},
	"w_hook0": {"name": "Windhook", "kind": "gear", "slot": "weapon", "type": "hook", "tier": 0, "art": "hook0", "icon": "hook0", "rarity": 0, "value": 90, "stats": {}},
	"w_hook1": {"name": "Silverpeal Hook", "kind": "gear", "slot": "weapon", "type": "hook", "tier": 1, "art": "hook1", "icon": "hook1", "rarity": 2, "value": 420, "stats": {"power": 0.1}},
	"w_hook2": {"name": "Chorus Hook", "kind": "gear", "slot": "weapon", "type": "hook", "tier": 2, "art": "hook2", "icon": "hook2", "rarity": 3, "value": 1300, "stats": {"power": 0.2}},
	"a_light0": {"name": "Cloth Robe", "kind": "gear", "slot": "armour", "type": "light", "tier": 0, "art": "robe0", "icon": "robe0", "rarity": 0, "value": 90, "stats": {}},
	"a_light1": {"name": "Mistweave Robe", "kind": "gear", "slot": "armour", "type": "light", "tier": 1, "art": "robe1", "icon": "robe1", "rarity": 2, "value": 420, "stats": {"hp": 0.08}},
	"a_light2": {"name": "Chorus Vestment", "kind": "gear", "slot": "armour", "type": "light", "tier": 2, "art": "robe2", "icon": "robe2", "rarity": 3, "value": 1300, "stats": {"hp": 0.16, "ward": 0.04}},
	"a_medium0": {"name": "Leather Jerkin", "kind": "gear", "slot": "armour", "type": "medium", "tier": 0, "art": "leather0", "icon": "leather0", "rarity": 0, "value": 90, "stats": {}},
	"a_medium1": {"name": "Rootbark Jerkin", "kind": "gear", "slot": "armour", "type": "medium", "tier": 1, "art": "leather1", "icon": "leather1", "rarity": 2, "value": 420, "stats": {"hp": 0.08}},
	"a_medium2": {"name": "Chorus Leathers", "kind": "gear", "slot": "armour", "type": "medium", "tier": 2, "art": "leather2", "icon": "leather2", "rarity": 3, "value": 1300, "stats": {"hp": 0.16, "ward": 0.04}},
	"a_heavy0": {"name": "Plate Armour", "kind": "gear", "slot": "armour", "type": "heavy", "tier": 0, "art": "plate0", "icon": "plate0", "rarity": 0, "value": 90, "stats": {}},
	"a_heavy1": {"name": "Silverpeal Plate", "kind": "gear", "slot": "armour", "type": "heavy", "tier": 1, "art": "plate1", "icon": "plate1", "rarity": 2, "value": 420, "stats": {"hp": 0.08}},
	"a_heavy2": {"name": "Chorus Plate", "kind": "gear", "slot": "armour", "type": "heavy", "tier": 2, "art": "plate2", "icon": "plate2", "rarity": 3, "value": 1300, "stats": {"hp": 0.16, "ward": 0.04}},
	"head_0": {"name": "Reed Circlet", "kind": "gear", "slot": "head", "tier": 0, "icon": "head_0", "rarity": 1, "value": 110, "stats": {"crit": 0.03}},
	"head_1": {"name": "Silverpeal Circlet", "kind": "gear", "slot": "head", "tier": 1, "icon": "head_1", "rarity": 2, "value": 400, "stats": {"crit": 0.05, "hp": 0.04}},
	"head_2": {"name": "Chorus Crown", "kind": "gear", "slot": "head", "tier": 2, "icon": "head_2", "rarity": 3, "value": 1100, "stats": {"crit": 0.08, "hp": 0.04}},
	"gloves_0": {"name": "Reedwrap Gloves", "kind": "gear", "slot": "gloves", "tier": 0, "icon": "gloves_0", "rarity": 1, "value": 110, "stats": {"haste": 0.03}},
	"gloves_1": {"name": "Silverpeal Grips", "kind": "gear", "slot": "gloves", "tier": 1, "icon": "gloves_1", "rarity": 2, "value": 400, "stats": {"haste": 0.05, "power": 0.03}},
	"gloves_2": {"name": "Chorus Gauntlets", "kind": "gear", "slot": "gloves", "tier": 2, "icon": "gloves_2", "rarity": 3, "value": 1100, "stats": {"haste": 0.08, "power": 0.06}},
	"boots_0": {"name": "Marsh Boots", "kind": "gear", "slot": "boots", "tier": 0, "icon": "boots_0", "rarity": 1, "value": 110, "stats": {"speed": 0.04}},
	"boots_1": {"name": "Silverpeal Striders", "kind": "gear", "slot": "boots", "tier": 1, "icon": "boots_1", "rarity": 2, "value": 400, "stats": {"speed": 0.07, "hp": 0.03}},
	"boots_2": {"name": "Chorus Treads", "kind": "gear", "slot": "boots", "tier": 2, "icon": "boots_2", "rarity": 3, "value": 1100, "stats": {"speed": 0.1, "hp": 0.04}},
	"ring_0": {"name": "Copper Band", "kind": "gear", "slot": "ring", "tier": 0, "icon": "ring_0", "rarity": 1, "value": 110, "stats": {"power": 0.03}},
	"ring_1": {"name": "Silverpeal Ring", "kind": "gear", "slot": "ring", "tier": 1, "icon": "ring_1", "rarity": 2, "value": 400, "stats": {"power": 0.05, "crit": 0.03}},
	"ring_2": {"name": "Chorus Signet", "kind": "gear", "slot": "ring", "tier": 2, "icon": "ring_2", "rarity": 3, "value": 1100, "stats": {"power": 0.08, "crit": 0.05}},
	"amulet_0": {"name": "Pebble Pendant", "kind": "gear", "slot": "amulet", "tier": 0, "icon": "amulet_0", "rarity": 1, "value": 110, "stats": {"cost": 0.05}},
	"amulet_1": {"name": "Silverpeal Pendant", "kind": "gear", "slot": "amulet", "tier": 1, "icon": "amulet_1", "rarity": 2, "value": 400, "stats": {"cost": 0.09, "ward": 0.03}},
	"amulet_2": {"name": "Chorus Locket", "kind": "gear", "slot": "amulet", "tier": 2, "icon": "amulet_2", "rarity": 3, "value": 1100, "stats": {"cost": 0.14, "ward": 0.03}},
	"home_chime": {"name": "Homeward Chime", "kind": "use", "icon": "bell_0", "rarity": 2, "value": 40, "home": true, "desc": "Ring it out of combat to return to Chimecross. Used up."},
	"bell_3": {"name": "Starforged Bell", "kind": "gear", "tier": 3, "slot": "bell", "icon": "bell_2", "rarity": 4, "value": 2600, "stats": {"power": 0.234}},
	"cloak_3": {"name": "Starforged Mantle", "kind": "gear", "tier": 3, "slot": "cloak", "icon": "cloak_2", "rarity": 4, "value": 2600, "stats": {"hp": 0.26, "ward": 0.104}},
	"charm_3": {"name": "Starforged Heart", "kind": "gear", "tier": 3, "slot": "charm", "icon": "charm_2", "rarity": 4, "value": 2600, "stats": {"power": 0.104, "speed": 0.156, "haste": 0.104}},
	"w_staff3": {"name": "Starforged Staff", "kind": "gear", "tier": 3, "slot": "weapon", "type": "staff", "art": "staff2", "icon": "staff2", "rarity": 4, "value": 2600, "stats": {"power": 0.26}},
	"w_sword3": {"name": "Starforged Blade", "kind": "gear", "tier": 3, "slot": "weapon", "type": "sword", "art": "sword2", "icon": "sword2", "rarity": 4, "value": 2600, "stats": {"power": 0.26}},
	"w_bow3": {"name": "Starforged Bow", "kind": "gear", "tier": 3, "slot": "weapon", "type": "bow", "art": "bow2", "icon": "bow2", "rarity": 4, "value": 2600, "stats": {"power": 0.26}},
	"w_hammer3": {"name": "Starforged Hammer", "kind": "gear", "tier": 3, "slot": "weapon", "type": "hammer", "art": "hammer2", "icon": "hammer2", "rarity": 4, "value": 2600, "stats": {"power": 0.26}},
	"w_hook3": {"name": "Starforged Hook", "kind": "gear", "tier": 3, "slot": "weapon", "type": "hook", "art": "hook2", "icon": "hook2", "rarity": 4, "value": 2600, "stats": {"power": 0.26}},
	"a_light3": {"name": "Starforged Vestment", "kind": "gear", "tier": 3, "slot": "armour", "type": "light", "art": "robe2", "icon": "robe2", "rarity": 4, "value": 2600, "stats": {"hp": 0.208, "ward": 0.052}},
	"a_medium3": {"name": "Starforged Leathers", "kind": "gear", "tier": 3, "slot": "armour", "type": "medium", "art": "leather2", "icon": "leather2", "rarity": 4, "value": 2600, "stats": {"hp": 0.208, "ward": 0.052}},
	"a_heavy3": {"name": "Starforged Plate", "kind": "gear", "tier": 3, "slot": "armour", "type": "heavy", "art": "plate2", "icon": "plate2", "rarity": 4, "value": 2600, "stats": {"hp": 0.208, "ward": 0.052}},
	"head_3": {"name": "Starforged Crown", "kind": "gear", "tier": 3, "slot": "head", "icon": "head_2", "rarity": 4, "value": 2600, "stats": {"crit": 0.104, "hp": 0.052}},
	"gloves_3": {"name": "Starforged Gauntlets", "kind": "gear", "tier": 3, "slot": "gloves", "icon": "gloves_2", "rarity": 4, "value": 2600, "stats": {"haste": 0.104, "power": 0.078}},
	"boots_3": {"name": "Starforged Treads", "kind": "gear", "tier": 3, "slot": "boots", "icon": "boots_2", "rarity": 4, "value": 2600, "stats": {"speed": 0.13, "hp": 0.052}},
	"ring_3": {"name": "Starforged Signet", "kind": "gear", "tier": 3, "slot": "ring", "icon": "ring_2", "rarity": 4, "value": 2600, "stats": {"power": 0.104, "crit": 0.065}},
	"amulet_3": {"name": "Starforged Locket", "kind": "gear", "tier": 3, "slot": "amulet", "icon": "amulet_2", "rarity": 4, "value": 2600, "stats": {"cost": 0.182, "ward": 0.039}},
	"bell_4": {"name": "Rootborn Bell", "kind": "gear", "tier": 4, "slot": "bell", "icon": "bell_2", "rarity": 5, "value": 5000, "stats": {"power": 0.288}},
	"cloak_4": {"name": "Rootborn Mantle", "kind": "gear", "tier": 4, "slot": "cloak", "icon": "cloak_2", "rarity": 5, "value": 5000, "stats": {"hp": 0.32, "ward": 0.128}},
	"charm_4": {"name": "Rootborn Heart", "kind": "gear", "tier": 4, "slot": "charm", "icon": "charm_2", "rarity": 5, "value": 5000, "stats": {"power": 0.128, "speed": 0.192, "haste": 0.128}},
	"w_staff4": {"name": "Rootborn Staff", "kind": "gear", "tier": 4, "slot": "weapon", "type": "staff", "art": "staff2", "icon": "staff2", "rarity": 5, "value": 5000, "stats": {"power": 0.32}},
	"w_sword4": {"name": "Rootborn Blade", "kind": "gear", "tier": 4, "slot": "weapon", "type": "sword", "art": "sword2", "icon": "sword2", "rarity": 5, "value": 5000, "stats": {"power": 0.32}},
	"w_bow4": {"name": "Rootborn Bow", "kind": "gear", "tier": 4, "slot": "weapon", "type": "bow", "art": "bow2", "icon": "bow2", "rarity": 5, "value": 5000, "stats": {"power": 0.32}},
	"w_hammer4": {"name": "Rootborn Hammer", "kind": "gear", "tier": 4, "slot": "weapon", "type": "hammer", "art": "hammer2", "icon": "hammer2", "rarity": 5, "value": 5000, "stats": {"power": 0.32}},
	"w_hook4": {"name": "Rootborn Hook", "kind": "gear", "tier": 4, "slot": "weapon", "type": "hook", "art": "hook2", "icon": "hook2", "rarity": 5, "value": 5000, "stats": {"power": 0.32}},
	"a_light4": {"name": "Rootborn Vestment", "kind": "gear", "tier": 4, "slot": "armour", "type": "light", "art": "robe2", "icon": "robe2", "rarity": 5, "value": 5000, "stats": {"hp": 0.256, "ward": 0.064}},
	"a_medium4": {"name": "Rootborn Leathers", "kind": "gear", "tier": 4, "slot": "armour", "type": "medium", "art": "leather2", "icon": "leather2", "rarity": 5, "value": 5000, "stats": {"hp": 0.256, "ward": 0.064}},
	"a_heavy4": {"name": "Rootborn Plate", "kind": "gear", "tier": 4, "slot": "armour", "type": "heavy", "art": "plate2", "icon": "plate2", "rarity": 5, "value": 5000, "stats": {"hp": 0.256, "ward": 0.064}},
	"head_4": {"name": "Rootborn Crown", "kind": "gear", "tier": 4, "slot": "head", "icon": "head_2", "rarity": 5, "value": 5000, "stats": {"crit": 0.128, "hp": 0.064}},
	"gloves_4": {"name": "Rootborn Gauntlets", "kind": "gear", "tier": 4, "slot": "gloves", "icon": "gloves_2", "rarity": 5, "value": 5000, "stats": {"haste": 0.128, "power": 0.096}},
	"boots_4": {"name": "Rootborn Treads", "kind": "gear", "tier": 4, "slot": "boots", "icon": "boots_2", "rarity": 5, "value": 5000, "stats": {"speed": 0.16, "hp": 0.064}},
	"ring_4": {"name": "Rootborn Signet", "kind": "gear", "tier": 4, "slot": "ring", "icon": "ring_2", "rarity": 5, "value": 5000, "stats": {"power": 0.128, "crit": 0.08}},
	"amulet_4": {"name": "Rootborn Locket", "kind": "gear", "tier": 4, "slot": "amulet", "icon": "amulet_2", "rarity": 5, "value": 5000, "stats": {"cost": 0.224, "ward": 0.048}},
	# Lebellia regional forge sidegrades; same power as Chorus tier.
	"w_lebellia_staff": {"name": "Heartroot Scepter", "kind": "gear", "slot": "weapon", "type": "staff", "tier": 2, "art": "staff2", "icon": "w_lebellia_staff", "rarity": 3, "value": 1300, "req": 12, "stats": {"power": 0.2}, "desc": "A lapis bell cradled by gilded root prongs."},
	"w_lebellia_sword": {"name": "Crownblade", "kind": "gear", "slot": "weapon", "type": "sword", "tier": 2, "art": "sword2", "icon": "w_lebellia_sword", "rarity": 3, "value": 1300, "req": 12, "stats": {"power": 0.2}, "desc": "A ceremonial edge with an enamel fuller and brass crossguard."},
	"w_lebellia_bow": {"name": "Bannerbow", "kind": "gear", "slot": "weapon", "type": "bow", "tier": 2, "art": "bow2", "icon": "w_lebellia_bow", "rarity": 3, "value": 1300, "req": 12, "stats": {"power": 0.2}, "desc": "A lapis recurve with gilded limb fittings."},
	"w_lebellia_hammer": {"name": "Council Maul", "kind": "gear", "slot": "weapon", "type": "hammer", "tier": 2, "art": "hammer2", "icon": "w_lebellia_hammer", "rarity": 3, "value": 1300, "req": 12, "stats": {"power": 0.2}, "desc": "A fluted bronze head with gold bands and an enamel seal."},
	"w_lebellia_hook": {"name": "Charterhook", "kind": "gear", "slot": "weapon", "type": "hook", "tier": 2, "art": "hook2", "icon": "w_lebellia_hook", "rarity": 3, "value": 1300, "req": 12, "stats": {"power": 0.2}, "desc": "A brass-banded hook from the capital roadwardens."},
	"a_order_arcanist":{"name":"Astral Concord Vestments","kind":"gear","slot":"armour","type":"light","art":"order_arcanist","hat":"order_arcanist_crest","icon":"order_arcanist","rarity":3,"value":900,"req":40,"stats":{"hp":.14,"cost":.10,"ward":.04}},
	"a_order_ranger":{"name":"Starline Regalia","kind":"gear","slot":"armour","type":"medium","art":"order_ranger","hat":"order_ranger_crest","icon":"order_ranger","rarity":3,"value":900,"req":40,"stats":{"hp":.14,"speed":.08,"crit":.04}},
	"a_order_windblade":{"name":"Quillstorm Attire","kind":"gear","slot":"armour","type":"medium","art":"order_windblade","hat":"order_windblade_crest","icon":"order_windblade","rarity":3,"value":900,"req":40,"stats":{"hp":.14,"crit":.07,"haste":.04}},
	"a_order_knight":{"name":"Citadel Vow Plate","kind":"gear","slot":"armour","type":"heavy","art":"order_knight","hat":"order_knight_crest","icon":"order_knight","rarity":3,"value":900,"req":40,"stats":{"hp":.18,"ward":.08}},
	"a_order_skywarden":{"name":"Rootwind Harness","kind":"gear","slot":"armour","type":"medium","art":"order_skywarden","hat":"order_skywarden_crest","icon":"order_skywarden","rarity":3,"value":900,"req":40,"stats":{"hp":.14,"haste":.07,"cost":.06}},
	"w_order_staff":{"name":"Celestial Chorus Scepter","kind":"gear","slot":"weapon","type":"staff","art":"staff3","icon":"staff3","rarity":3,"value":1500,"req":60,"stats":{"power":.23,"cost":.09}},
	"w_order_bow":{"name":"Zenith Bow","kind":"gear","slot":"weapon","type":"bow","art":"bow3","icon":"bow3","rarity":3,"value":1500,"req":60,"stats":{"power":.23,"crit":.06}},
	"w_order_sword":{"name":"Tempest Quillblade","kind":"gear","slot":"weapon","type":"sword","art":"sword3","icon":"sword3","rarity":3,"value":1500,"req":60,"stats":{"power":.23,"haste":.07}},
	"w_order_hammer":{"name":"Crown Aegis Maul","kind":"gear","slot":"weapon","type":"hammer","art":"hammer3","icon":"hammer3","rarity":3,"value":1500,"req":60,"stats":{"power":.23,"ward":.06}},
	"w_order_hook":{"name":"Axis Roothook","kind":"gear","slot":"weapon","type":"hook","art":"hook3","icon":"hook3","rarity":3,"value":1500,"req":60,"stats":{"power":.23,"cost":.09}},
	"w_grand_staff":{"name":"First Flight Scepter","kind":"gear","slot":"weapon","type":"staff","art":"staff3","icon":"staff3","rarity":4,"value":1900,"req":80,"stats":{"power":.30,"cost":.12}},
	"w_grand_bow":{"name":"Cometstring Bow","kind":"gear","slot":"weapon","type":"bow","art":"bow3","icon":"bow3","rarity":4,"value":1900,"req":80,"stats":{"power":.30,"crit":.08}},
	"w_grand_sword":{"name":"Sevenfold Quillblade","kind":"gear","slot":"weapon","type":"sword","art":"sword3","icon":"sword3","rarity":4,"value":1900,"req":80,"stats":{"power":.30,"haste":.09}},
	"w_grand_hammer":{"name":"Unbroken Citadel Maul","kind":"gear","slot":"weapon","type":"hammer","art":"hammer3","icon":"hammer3","rarity":4,"value":1900,"req":80,"stats":{"power":.30,"ward":.08}},
	"w_grand_hook":{"name":"Heartroot Axis Hook","kind":"gear","slot":"weapon","type":"hook","art":"hook3","icon":"hook3","rarity":4,"value":1900,"req":80,"stats":{"power":.30,"cost":.12}},
	"w_eternal_staff":{"name":"Scepter of the Eternal Accord","kind":"gear","slot":"weapon","type":"staff","art":"staff3","icon":"staff3","rarity":4,"value":2500,"req":100,"stats":{"power":.36,"cost":.14}},
	"w_eternal_bow":{"name":"Veilpiercer Bow","kind":"gear","slot":"weapon","type":"bow","art":"bow3","icon":"bow3","rarity":4,"value":2500,"req":100,"stats":{"power":.36,"crit":.10}},
	"w_eternal_sword":{"name":"Stormscript Blade","kind":"gear","slot":"weapon","type":"sword","art":"sword3","icon":"sword3","rarity":4,"value":2500,"req":100,"stats":{"power":.36,"haste":.11}},
	"w_eternal_hammer":{"name":"Worldheart Maul","kind":"gear","slot":"weapon","type":"hammer","art":"hammer3","icon":"hammer3","rarity":4,"value":2500,"req":100,"stats":{"power":.36,"ward":.10}},
	"w_eternal_hook":{"name":"Convergence Hook","kind":"gear","slot":"weapon","type":"hook","art":"hook3","icon":"hook3","rarity":4,"value":2500,"req":100,"stats":{"power":.36,"cost":.14}},
	# Skywrought: level 8 gear sold by Zephyra in Cloudgrove
	"w_sky_staff": {"name": "Nimbus Staff", "kind": "gear", "slot": "weapon", "type": "staff", "art": "staff3", "icon": "staff3", "rarity": 2, "value": 700, "req": 8, "stats": {"power": 0.15, "haste": 0.05}},
	"w_sky_sword": {"name": "Zephyr Edge", "kind": "gear", "slot": "weapon", "type": "sword", "art": "sword3", "icon": "sword3", "rarity": 2, "value": 700, "req": 8, "stats": {"power": 0.15, "crit": 0.05}},
	"w_sky_bow": {"name": "Galewing Bow", "kind": "gear", "slot": "weapon", "type": "bow", "art": "bow3", "icon": "bow3", "rarity": 2, "value": 700, "req": 8, "stats": {"power": 0.15, "speed": 0.05}},
	"w_sky_hammer": {"name": "Thunderhead Maul", "kind": "gear", "slot": "weapon", "type": "hammer", "art": "hammer3", "icon": "hammer3", "rarity": 2, "value": 700, "req": 8, "stats": {"power": 0.15, "hp": 0.05}},
	"w_sky_hook": {"name": "Skyreel Hook", "kind": "gear", "slot": "weapon", "type": "hook", "art": "hook3", "icon": "hook3", "rarity": 2, "value": 700, "req": 8, "stats": {"power": 0.15, "cost": 0.08}},
	"a_sky_robe": {"name": "Skyweaver Robe", "kind": "gear", "slot": "armour", "type": "light", "art": "sky_robe", "icon": "sky_robe", "rarity": 2, "value": 800, "req": 8, "hat": "skyhalo", "stats": {"hp": 0.12, "ward": 0.02, "cost": 0.08}},
	"a_sky_ranger": {"name": "Galefeather Mantle", "kind": "gear", "slot": "armour", "type": "medium", "art": "sky_ranger", "icon": "sky_ranger", "rarity": 2, "value": 800, "req": 8, "hat": "skyfeather", "stats": {"hp": 0.12, "ward": 0.02, "speed": 0.06}},
	"a_sky_dancer": {"name": "Stormdancer Garb", "kind": "gear", "slot": "armour", "type": "medium", "art": "sky_dancer", "icon": "sky_dancer", "rarity": 2, "value": 800, "req": 8, "hat": "skymask", "stats": {"hp": 0.12, "ward": 0.02, "crit": 0.05}},
	"a_sky_rider": {"name": "Windrider Harness", "kind": "gear", "slot": "armour", "type": "medium", "art": "sky_rider", "icon": "sky_rider", "rarity": 2, "value": 800, "req": 8, "hat": "skygoggles", "stats": {"hp": 0.12, "ward": 0.02, "haste": 0.05}},
	"a_sky_plate": {"name": "Bastion Cloudplate", "kind": "gear", "slot": "armour", "type": "heavy", "art": "sky_plate", "icon": "sky_plate", "rarity": 2, "value": 800, "req": 8, "hat": "skybastion", "stats": {"hp": 0.14, "ward": 0.06}},
	# Refined-drop sidegrades favor sustain, mobility and aggressive spell cycling.
	"w_emberreed": {"name": "Emberreed Staff", "kind": "gear", "slot": "weapon", "type": "staff", "tier": 1, "art": "staff1", "icon": "staff1", "rarity": 2, "value": 320, "req": 5, "stats": {"power": 0.07, "cost": 0.06}},
	"a_marshguard": {"name": "Marshguard Jack", "kind": "gear", "slot": "armour", "type": "medium", "tier": 1, "art": "leather1", "icon": "leather1", "rarity": 2, "value": 340, "req": 6, "stats": {"hp": 0.06, "speed": 0.04}},
	"charm_stormglass": {"name": "Stormglass Charm", "kind": "gear", "slot": "charm", "tier": 1, "icon": "charm_1", "rarity": 2, "value": 400, "req": 8, "stats": {"haste": 0.08, "crit": 0.03}},
}

const STAT_NAMES := {"power": "damage", "hp": "health", "ward": "damage resisted", "haste": "faster recharge", "cost": "cheaper skills", "speed": "move speed", "crit": "critical chance"}

## [station, result, count, {ingredients}, coin fee]
## Cauldron consumable fees are the bench fee: a named recurring Chime sink
## for restocking, set so brewing to sell never profits (tests.gd asserts it)
## while brewing stays cheaper than buying outright.
const RECIPES := [
	# Taught by a finished side quest (sixth field: the key that unlocks it).
	["forge", "keepers_pitchpipe", 1, {"wickthread": 3, "bark": 2}, 160, "side_sluice_song_3"],
	["forge", "nursery_warm_ring", 1, {"ember_resin": 2, "pith": 2}, 160, "side_warm_stone_3"],
	["forge", "kite_knot_charm", 1, {"kite_silk": 2, "feather": 2}, 160, "side_kite_line_3"],
	["forge", "w_lebellia_staff", 1, {"w_staff1": 1, "lapis_drumskin": 3, "mist": 3}, 350],
	["forge", "w_lebellia_sword", 1, {"w_sword1": 1, "amber_reedglass": 3, "spark": 3}, 350],
	["forge", "w_lebellia_bow", 1, {"w_bow1": 1, "lapis_drumskin": 3, "feather": 3}, 350],
	["forge", "w_lebellia_hammer", 1, {"w_hammer1": 1, "amber_reedglass": 3, "bark": 3}, 350],
	["forge", "w_lebellia_hook", 1, {"w_hook1": 1, "fountain_patina": 3, "mist": 3}, 350],
	["forge","chimecross_reedrunner_browband",1,{"bark": 2,"feather": 1},10],
	["forge","chimecross_oakbell_helm",1,{"bark": 3,"spark": 1},10],
	["forge","chimecross_reedrunner_rollcape",1,{"bark": 2,"feather": 2},10],
	["forge","chimecross_oakbell_backshield",1,{"bark": 4,"spark": 1},10],
	["forge","chimecross_reedrunner_striders",1,{"bark": 1,"feather": 2},10],
	["forge","chimecross_oakbell_sabatons",1,{"bark": 3,"spark": 1},10],
	["forge","innerroads_rimeglass_visor",1,{"rime_quill": 2,"mist": 2},65],
	["forge","innerroads_thunderkeel_crest",1,{"spark": 3,"shard": 1},65],
	["forge","innerroads_rimeglass_frostveil",1,{"rime_quill": 3,"wickthread": 2},65],
	["forge","innerroads_thunderkeel_stormtail",1,{"shard": 2,"spark": 3},65],
	["forge","innerroads_rimeglass_treads",1,{"rime_quill": 2,"bark": 2},65],
	["forge","innerroads_thunderkeel_boots",1,{"shard": 2,"bark": 2},65],
	["forge","lebellia_marshal_beret",1,{"lapis_drumskin": 2,"feather": 3},160],
	["forge","lebellia_council_diadem",1,{"amber_reedglass": 3,"shard": 2},160],
	["forge","lebellia_marshal_pennant",1,{"lapis_drumskin": 3,"wickthread": 3},160],
	["forge","lebellia_council_velvettrain",1,{"amber_reedglass": 3,"wickthread": 3,"shard": 1},160],
	["forge","lebellia_marshal_marchers",1,{"lapis_drumskin": 3,"bark": 3},160],
	["forge","lebellia_council_greaves",1,{"amber_reedglass": 3,"shard": 2},160],
	["forge","underroot_mothlight_cap",1,{"lantern_amber": 3,"fossil_frond": 2},270],
	["forge","underroot_bastion_cage",1,{"veinlight_scale": 3,"shard": 2},270],
	["forge","underroot_mothlight_dustveil",1,{"fossil_frond": 3,"wickthread": 3,"lantern_amber": 2},270],
	["forge","underroot_bastion_shuttercape",1,{"veinlight_scale": 4,"shard": 3},270],
	["forge","underroot_mothlight_slippers",1,{"fossil_frond": 2,"bark": 3,"lantern_amber": 2},270],
	["forge","underroot_bastion_crushers",1,{"veinlight_scale": 3,"shard": 3,"bark": 2},270],
	["forge","innerroads_kiteweaver_tunic",1,{"kite_membrane": 3,"feather": 2},65],
	["forge","innerroads_rimeglass_jack",1,{"rime_quill": 3,"mist": 2},70],
	["forge","innerroads_thunderkeel_plate",1,{"spark": 4,"shard": 2},80],
	["forge","innerroads_kitecrest",1,{"kite_membrane": 2,"feather": 3},55],
	["forge","innerroads_sailwing",1,{"kite_membrane": 3,"wickthread": 2},65],
	["forge","innerroads_rimeclasp_sandals",1,{"rime_quill": 2,"bark": 3},60],
	["forge","lebellia_inkscribe_coat",1,{"lapis_drumskin": 3,"amber_reedglass": 2,"mist": 3},180],
	["forge","lebellia_chorusmarshal_doublet",1,{"lapis_drumskin": 4,"feather": 4,"shard": 2},190],
	["forge","lebellia_council_aegis",1,{"amber_reedglass": 4,"shard": 4},210],
	["forge","lebellia_quill_circlet",1,{"lapis_drumskin": 2,"amber_reedglass": 2},145],
	["forge","lebellia_banner_drape",1,{"lapis_drumskin": 3,"wickthread": 3},180],
	["forge","lebellia_procession_sabots",1,{"amber_reedglass": 3,"bark": 4},155],
	["forge","underroot_mothlight_smock",1,{"fossil_frond": 3,"lantern_amber": 3,"mist": 4},290],
	["forge","underroot_archive_spine_harness",1,{"fossil_frond": 4,"veinlight_scale": 2,"shard": 3},320],
	["forge","underroot_veinlight_bastion",1,{"veinlight_scale": 4,"fossil_frond": 2,"shard": 4},350],
	["forge","underroot_lenswarden_hood",1,{"veinlight_scale": 2,"lantern_amber": 2},240],
	["forge","underroot_lanternfold",1,{"fossil_frond": 3,"wickthread": 3,"lantern_amber": 2},290],
	["forge","underroot_boregrip_boots",1,{"veinlight_scale": 3,"bark": 3,"shard": 2},260],
	["forge","chimecross_seedkeeper_vest",1,{"bark": 2,"pith": 2},8],
	["forge","chimecross_reedrunner_harness",1,{"bark": 2,"feather": 2},10],
	["forge","chimecross_oakbell_cuirass",1,{"bark": 4,"spark": 1},12],
	["forge","chimecross_bellflower_cap",1,{"pealpetal": 2,"feather": 1},8],
	["forge","chimecross_petalshawl",1,{"pealpetal": 2,"bark": 1},10],
	["forge","chimecross_rootstep_shoes",1,{"bark": 2,"pith": 1},8],
	["cauldron", "budbell_tea", 1, {"pealpetal": 2}, 10],
	["forge", "millfelt_wrap", 1, {"sifted_down": 1}, 3],
	["forge", "rainwick_wrap", 1, {"wickthread": 3, "bark": 1}, 28],
	["forge", "whisper_bell", 1, {"echo_knot": 3, "mist": 2}, 55],
	["cauldron", "kilnwake", 1, {"kiln_pepper": 2, "pith": 1}, 16],
	["forge", "starweft_treads", 1, {"star_silk": 3, "feather": 3, "shard": 2}, 320],
	["forge", "hushbloom_mantle", 1, {"hush_pollen": 3, "mist": 3, "shard": 3}, 460],
	["cauldron", "lantern_broth", 1, {"lantern_amber": 2, "mist": 1}, 16],
	["forge", "rimeglass_loop", 1, {"rime_quill": 3, "shard": 2}, 145],
	["forge", "gale_thread", 1, {"kite_membrane": 3, "feather": 2}, 90],
	["cauldron", "potion_red", 2, {"pith": 2}, 14],
	["cauldron", "potion_blue", 2, {"mist": 2}, 14],
	["cauldron", "tonic", 1, {"spark": 2, "feather": 1}, 18],
	["cauldron", "stew", 1, {"pith": 1, "bark": 1, "feather": 1}, 14],
	["cauldron", "ember_resin", 2, {"pith": 2, "feather": 1}, 4],
	["cauldron", "mire_salts", 2, {"mist": 2, "bark": 1}, 3],
	["cauldron", "stormglass", 2, {"spark": 2, "shard": 1}, 8],
	["cauldron", "ember_salve", 2, {"ember_resin": 2, "pith": 2}, 16],
	["cauldron", "windwake_draught", 2, {"mire_salts": 2, "feather": 2}, 16],
	["cauldron", "rootguard_decoction", 1, {"mire_salts": 1, "bark": 3}, 18],
	["cauldron", "stormsong_reserve", 1, {"stormglass": 1, "spark": 2, "feather": 1}, 24],
	["forge", "w_emberreed", 1, {"w_staff0": 1, "ember_resin": 2, "pith": 3}, 100],
	["forge", "a_marshguard", 1, {"a_medium0": 1, "mire_salts": 2, "bark": 3}, 100],
	["forge", "charm_stormglass", 1, {"charm_0": 1, "stormglass": 2, "spark": 3}, 120],
	["cauldron", "sky_dew", 2, {"mist": 3, "feather": 1}, 12],
	["forge", "kite_silk", 2, {"feather": 4}, 18],
	["forge", "driftglass", 2, {"shard": 2, "mist": 1}, 26],
	["forge", "charm_1", 1, {"kite_silk": 2, "mist": 3}, 60],
	["forge", "amulet_1", 1, {"driftglass": 2, "sky_dew": 2}, 80],
	["forge", "bell_0", 1, {"bark": 4}, 40],
	["forge", "cloak_0", 1, {"feather": 4}, 30],
	["forge", "charm_0", 1, {"feather": 3, "bark": 3}, 40],
	["forge", "bell_1", 1, {"bell_0": 1, "spark": 5}, 120],
	["forge", "cloak_1", 1, {"cloak_0": 1, "mist": 5}, 100],
	["forge", "charm_1", 1, {"mist": 4, "spark": 4}, 120],
	["forge", "bell_2", 1, {"bell_1": 1, "shard": 6}, 400],
	["forge", "cloak_2", 1, {"cloak_1": 1, "shard": 5, "bark": 4}, 350],
	["forge", "charm_2", 1, {"shard": 8}, 300],
	["forge", "head_0", 1, {"feather": 3}, 30],
	["forge", "head_1", 1, {"head_0": 1, "feather": 5}, 100],
	["forge", "head_2", 1, {"head_1": 1, "shard": 5, "feather": 4}, 350],
	["forge", "gloves_0", 1, {"spark": 3}, 30],
	["forge", "gloves_1", 1, {"gloves_0": 1, "spark": 5}, 100],
	["forge", "gloves_2", 1, {"gloves_1": 1, "shard": 5, "spark": 4}, 350],
	["forge", "boots_0", 1, {"bark": 3}, 30],
	["forge", "boots_1", 1, {"boots_0": 1, "bark": 5}, 100],
	["forge", "boots_2", 1, {"boots_1": 1, "shard": 5, "bark": 4}, 350],
	["forge", "ring_0", 1, {"mist": 3}, 30],
	["forge", "ring_1", 1, {"ring_0": 1, "mist": 5}, 100],
	["forge", "ring_2", 1, {"ring_1": 1, "shard": 5, "mist": 4}, 350],
	["forge", "amulet_0", 1, {"mist": 3}, 30],
	["forge", "amulet_1", 1, {"amulet_0": 1, "mist": 5}, 100],
	["forge", "amulet_2", 1, {"amulet_1": 1, "shard": 5, "mist": 4}, 350],
	["forge", "w_staff1", 1, {"w_staff0": 1, "mist": 5}, 100],
	["forge", "w_staff2", 1, {"w_staff1": 1, "shard": 5, "mist": 5}, 350],
	["forge", "w_sword1", 1, {"w_sword0": 1, "spark": 5}, 100],
	["forge", "w_sword2", 1, {"w_sword1": 1, "shard": 5, "spark": 5}, 350],
	["forge", "w_bow1", 1, {"w_bow0": 1, "feather": 5}, 100],
	["forge", "w_bow2", 1, {"w_bow1": 1, "shard": 5, "feather": 5}, 350],
	["forge", "w_hammer1", 1, {"w_hammer0": 1, "bark": 5}, 100],
	["forge", "w_hammer2", 1, {"w_hammer1": 1, "shard": 5, "bark": 5}, 350],
	["forge", "w_hook1", 1, {"w_hook0": 1, "mist": 5}, 100],
	["forge", "w_hook2", 1, {"w_hook1": 1, "shard": 5, "mist": 5}, 350],
	["forge", "a_light1", 1, {"a_light0": 1, "mist": 5}, 100],
	["forge", "a_light2", 1, {"a_light1": 1, "shard": 5, "mist": 5}, 350],
	["forge", "a_medium1", 1, {"a_medium0": 1, "feather": 5}, 100],
	["forge", "a_medium2", 1, {"a_medium1": 1, "shard": 5, "feather": 5}, 350],
	["forge", "a_heavy1", 1, {"a_heavy0": 1, "bark": 5}, 100],
	["forge", "a_heavy2", 1, {"a_heavy1": 1, "shard": 5, "bark": 5}, 350],
	["forge", "bell_3", 1, {"bell_2": 1, "shard": 8}, 900],
	["forge", "cloak_3", 1, {"cloak_2": 1, "shard": 8}, 900],
	["forge", "charm_3", 1, {"charm_2": 1, "shard": 8}, 900],
	["forge", "w_staff3", 1, {"w_staff2": 1, "shard": 8}, 900],
	["forge", "w_sword3", 1, {"w_sword2": 1, "shard": 8}, 900],
	["forge", "w_bow3", 1, {"w_bow2": 1, "shard": 8}, 900],
	["forge", "w_hammer3", 1, {"w_hammer2": 1, "shard": 8}, 900],
	["forge", "w_hook3", 1, {"w_hook2": 1, "shard": 8}, 900],
	["forge", "a_light3", 1, {"a_light2": 1, "shard": 8}, 900],
	["forge", "a_medium3", 1, {"a_medium2": 1, "shard": 8}, 900],
	["forge", "a_heavy3", 1, {"a_heavy2": 1, "shard": 8}, 900],
	["forge", "head_3", 1, {"head_2": 1, "shard": 8}, 900],
	["forge", "gloves_3", 1, {"gloves_2": 1, "shard": 8}, 900],
	["forge", "boots_3", 1, {"boots_2": 1, "shard": 8}, 900],
	["forge", "ring_3", 1, {"ring_2": 1, "shard": 8}, 900],
	["forge", "amulet_3", 1, {"amulet_2": 1, "shard": 8}, 900],
	["forge", "bell_4", 1, {"bell_3": 1, "shard": 12}, 2000],
	["forge", "cloak_4", 1, {"cloak_3": 1, "shard": 12}, 2000],
	["forge", "charm_4", 1, {"charm_3": 1, "shard": 12}, 2000],
	["forge", "w_staff4", 1, {"w_staff3": 1, "shard": 12}, 2000],
	["forge", "w_sword4", 1, {"w_sword3": 1, "shard": 12}, 2000],
	["forge", "w_bow4", 1, {"w_bow3": 1, "shard": 12}, 2000],
	["forge", "w_hammer4", 1, {"w_hammer3": 1, "shard": 12}, 2000],
	["forge", "w_hook4", 1, {"w_hook3": 1, "shard": 12}, 2000],
	["forge", "a_light4", 1, {"a_light3": 1, "shard": 12}, 2000],
	["forge", "a_medium4", 1, {"a_medium3": 1, "shard": 12}, 2000],
	["forge", "a_heavy4", 1, {"a_heavy3": 1, "shard": 12}, 2000],
	["forge", "head_4", 1, {"head_3": 1, "shard": 12}, 2000],
	["forge", "gloves_4", 1, {"gloves_3": 1, "shard": 12}, 2000],
	["forge", "boots_4", 1, {"boots_3": 1, "shard": 12}, 2000],
	["forge", "ring_4", 1, {"ring_3": 1, "shard": 12}, 2000],
	["forge", "amulet_4", 1, {"amulet_3": 1, "shard": 12}, 2000],
]

const SHOPS := {
	"sky": ["w_sky_staff", "w_sky_sword", "w_sky_bow", "w_sky_hammer", "w_sky_hook", "a_sky_robe", "a_sky_ranger", "a_sky_dancer", "a_sky_rider", "a_sky_plate"],
	"general": ["potion_red", "potion_blue", "stew", "tonic", "home_chime"],
	"smith": ["chimecross_reedrunner_browband", "chimecross_oakbell_helm", "chimecross_reedrunner_rollcape", "chimecross_oakbell_backshield", "chimecross_reedrunner_striders", "chimecross_oakbell_sabatons", "chimecross_seedkeeper_vest", "chimecross_reedrunner_harness", "chimecross_oakbell_cuirass", "chimecross_bellflower_cap", "chimecross_petalshawl", "chimecross_rootstep_shoes", "bell_0", "cloak_0", "charm_0", "head_0", "gloves_0", "boots_0", "ring_0", "amulet_0", "w_staff0", "w_sword0", "w_bow0", "w_hammer0", "w_hook0", "a_light0", "a_medium0", "a_heavy0"],
	"tinker": ["innerroads_rimeglass_visor", "innerroads_thunderkeel_crest", "innerroads_rimeglass_frostveil", "innerroads_thunderkeel_stormtail", "innerroads_rimeglass_treads", "innerroads_thunderkeel_boots", "innerroads_kiteweaver_tunic", "innerroads_rimeglass_jack", "innerroads_thunderkeel_plate", "innerroads_kitecrest", "innerroads_sailwing", "innerroads_rimeclasp_sandals", "bell_1", "cloak_1", "charm_1", "head_1", "gloves_1", "boots_1", "ring_1", "amulet_1", "tonic", "ember_salve", "windwake_draught", "rootguard_decoction", "stormsong_reserve", "w_staff1", "w_sword1", "w_bow1", "w_hammer1", "w_hook1", "a_light1", "a_medium1", "a_heavy1"],
}

const DROPS := {"flourpuffmarmot": "sifted_down", "pealbud": "pealpetal", "rainwick": "wickthread", "echoburl": "echo_knot", "kilnback": "kiln_pepper", "starspool": "star_silk", "hushbloom": "hush_pollen", "lanternsnail": "lantern_amber", "rimehare": "rime_quill", "cloudray": "kite_membrane", "imp": "pith", "golem": "bark", "beetle": "spark", "bat": "feather", "wisp": "mist", "snarl": "shard", "shrill": "shard", "knell": "shard"}

const SALVAGE_BASE := {
	"staff": "mist", "sword": "spark", "bow": "feather", "hammer": "bark", "hook": "mist",
	"light": "mist", "medium": "feather", "heavy": "bark",
	"head": "feather", "gloves": "spark", "boots": "bark", "cloak": "feather",
	"amulet": "mist", "ring": "mist", "charm": "mist", "bell": "bark",
}

## prop: model beside them. station: crafting they offer. shop: stock list id.
const NPCS := {
	"silverwind-herbalist":{"name":"Serein","title":"Herbarium Keeper","sheet":"brewer","at":Vector3(752.5,0,170.8),"line":"Every drifting seed has a birthplace. Find its story before you put it in a pot."},
	"silverwind-gardener":{"name":"Sorrelwind","title":"Sky Gardener","sheet":"farmer","at":Vector3(123,0,-172),"line":"Our new island feeds the quay. Follow the blue roof to the herbarium; Serein keeps the records."},
	"silverwind-pilot":{"name":"Vireo","title":"Garden Courier","sheet":"lamplighter","at":Vector3(135,0,-168),"line":"The new bridge carries our baskets east. The garden pavilion is a quiet place to wait out the gusts."},
	"sunleaf_tailor_keeper": {"name": "Thimble", "title": "Wardrobe Artisan", "sheet": "merchant", "at": Vector3(632.5, 0, 170.8), "line": "The oldest patterns are stitched beside the newest. A keeper may change their colors without changing their oath."},
	"moonweave_reading_keeper": {"name": "Quill", "title": "Sky Historian", "sheet": "sage", "at": Vector3(662.5, 0, 170.8), "line": "The sky traders record each crossing in blue ink. Blank lines are left for travelers who have not yet returned."},
	"reedwatch_house_keeper": {"name": "Pondlet", "title": "Reedwatch Keeper", "sheet": "lamplighter", "at": Vector3(692.5, 0, 170.8), "line": "Three bells mark rising water; the fourth is rung only when the last traveler is home."},
	"amber_seedbank_keeper": {"name": "Saffron", "title": "Seed Archivist", "sheet": "farmer", "at": Vector3(722.5, 0, 170.8), "line": "Preserve the seeds, not the certainty. Every seed holds a possible season."},
	"sunleaf-apprentice": {"name":"Pipkin","title":"Tailor Apprentice","sheet":"gatherer","at":Vector3(-13.5,0,-7),"line":"Thimble keeps the Sunleaf patterns in the room next door. I keep the thread dry."},
	"quay-scribe": {"name":"Nettlewing","title":"Sky Scribe","sheet":"tinker","at":Vector3(38.5,0,-170),"line":"Quill collects stories of the sky roads. The reading room is just east of here."},
	"reedwatch-runner": {"name":"Rill","title":"Reedwatch Runner","sheet":"gatherer","at":Vector3(136.6,0,-43),"line":"Pondlet listens for high water. Stay near the watch house if the reeds start rattling."},
	"seedbank-apprentice": {"name":"Pollen","title":"Seedbank Apprentice","sheet":"farmer","at":Vector3(139.5,0,33),"line":"Saffron sorts seeds by the season they remember, not just their color."},

	"ledger": {"name": "Ledger", "title": "Chimecross Banker", "sheet": "npc_chimecross_ledger", "at": Vector3(-11.0, 0, 4.4), "bank": true,
		"line": "Your pack is for the road, Bellkeeper. Leave spare equipment and supplies in your own chest. They will be here when you return."},
	"reed-tamer": {"name": "Reed", "title": "Chorling Tamer", "sheet": "gatherer", "tint": Color(1.08, 0.98, 0.83), "at": Vector3(-1.6, 0, 4.4), "tamer": true,
		"line": "A Chorling won't follow a whistle it doesn't know. Bring a Dewberry to one in the wild. Once you have its trust, come here to choose a companion for the road."},
	"market-runner": {"name": "Copper", "title": "Market Runner", "sheet": "gatherer", "tint": Color(1.17, 0.89, 0.79), "at": Vector3(-3.4, 0, 2.0),
		"line": "Bramble sends me across the square twice for every note he writes. The town would run faster if he wrote both things at once."},
	"lantern-keeper": {"name": "Mina", "title": "Lantern Keeper", "sheet": "npc_chimecross_mina", "at": Vector3(3.0, 0, 1.4),
		"line": "I keep the lamps so you can see the gates before the fog sees you."},
	"street-gardener": {"name": "Fern", "title": "Street Gardener", "sheet": "farmer", "tint": Color(0.92, 1.1, 0.9), "at": Vector3(-7.2, 0, 2.0),
		"line": "Some roots push through the wall stones. I mend the wall and let the roots stay."},
	"bramble": {"name": "Bramble", "title": "Merchant", "sheet": "merchant", "at": Vector3(-8.0, 0, 6.8), "prop": "stall", "prop_at": Vector3(-9.8, 0, 6.2), "shop": "general",
		"line": "Tonics, stews, and stories from beyond our boughs. Some travelers count the ages differently. Look before you buy!"},
	"tansy": {"name": "Tansy", "title": "Bellsmith", "sheet": "npc_chimecross_tansy", "at": Vector3(-4.2, 0, 8.4), "prop": "forge", "prop_at": Vector3(-5.9, 0, 8.0), "shop": "smith", "station": "forge",
		"line": "Bring me bark and spark and I will make something that rings true. Spare gear can be broken down for a little material, but it will not come back whole."},
	"puddle": {"name": "Old Puddle", "title": "Brewer", "sheet": "brewer", "at": Vector3(-9.0, 0, 11.4), "prop": "cauldron", "prop_at": Vector3(-10.5, 0, 11.0), "station": "cauldron",
		"line": "Mind the bubbles. Pith makes resin, mist settles into salts, and a spark caught in a shard makes stormglass. A good brew starts with the right base."},
	"hopper": {"name": "Skipper Lotte", "title": "Wayfarer", "sheet": "lamplighter", "at": Vector3(-5.8, 0, 5.0), "travel": true,
		"line": "Any waystone you have stood beside, I can hop you to. For a fee. Walking back is free."},
	"marigold": {"name": "Marigold", "title": "Innkeeper", "sheet": "brewer", "at": Vector3(2.4, 0, 169.4),
		"line": "Beds are free for Bellkeepers. Just do not drip on the quilts."},
	"sorrel": {"name": "Sorrel", "title": "Clerk", "sheet": "merchant", "at": Vector3(31.6, 0, 167.4), "shop": "general",
		"line": "Bramble takes the sunshine, I take the stockroom. Same prices."},
	"flint": {"name": "Flint", "title": "Apprentice", "sheet": "smith", "at": Vector3(61.0, 0, 169.4), "shop": "smith", "station": "forge",
		"line": "Tansy lets me use the big forge when the outside one is busy."},
	"nettle": {"name": "Nettle", "title": "Brewhand", "sheet": "gatherer", "at": Vector3(90.8, 0, 169.4), "station": "cauldron",
		"line": "Old Puddle says never taste the green one. I tasted the green one."},
	"miller": {"name": "Miller Oat", "title": "Miller", "sheet": "farmer", "at": Vector3(121.0, 0, 170.4),
		"line": "No wind, no water, no flour. Ring the sky awake and this stone turns again."},
	# ---------- Cloudgrove ----------
	# Original sky scholars use Blender-baked 8-direction atlases.
	"sky-royal-aldren":{"name":"Aldren","title":"Royal Aerie Steward","sheet":"sky:sky_royal","at":Vector3(270,0,-145.1),"line":"Our register honors the bridge crews and seed keepers as much as the learned orders. Bring your service records to the salon."},
	"sky-royal-ceris":{"name":"Ceris","title":"Aerie Guard","sheet":"sky:sky_explorer","at":Vector3(278,0,-145.1),"line":"The lamps mark safe ground in a storm. Our duty is not to guard a wall, but to keep the paths between islands open."},
	"sky-silkwind-mira":{"name":"Mira","title":"Hearthkeeper","sheet":"sky:sky_sage","at":Vector3(291,0,-145.8),"line":"We cook before the evening winds arrive. Our neighbor's curtains need mending; there is a work order inside Lapis Hearth."},
	"sky-silkwind-lyra":{"name":"Lyra","title":"Household Weaver","sheet":"sky:sky_archivist","at":Vector3(309,0,-145.8),"line":"A good storm curtain needs patient hands and strong Kitefen Silk. Our houses may float, but our neighbors keep us grounded."},
	"sky-root-theron":{"name":"Theron","title":"Ancient Root Surveyor","sheet":"sky:sky_historian","at":Vector3(0.7,0,-218.1),"line":"The ruins were anchored long before our current charts were drawn. Read the survey inside, then compare it with the guarded Starweft records."},
	"sky-festival-luma":{"name":"Luma","title":"Festival Chimekeeper","sheet":"sky:sky_astronomer","at":Vector3(265.6,0,-136.0),"line":"We ring for the first flight and the generations who kept the islands together. Join the register before the blessing."},
	"sky-festival-rill":{"name":"Rill","title":"Festival Host","sheet":"sky:sky_royal","at":Vector3(282,0,-136.1),"line":"Our finest feast is the one we share. Visitors, pilots and scholars all have a place at the same table."},
	"sky-harbor-soren":{"name":"Soren","title":"Skyship Captain","sheet":"sky:sky_explorer","at":Vector3(240,0,-145.5),"line":"We follow the wind bells, not the stars, when the cloud sea grows thick. The nursery manifest is in the harbor office."},
	"sky-harbor-elara":{"name":"Elara","title":"Harbor Dispatcher","sheet":"sky:sky_archivist","at":Vector3(252,0,-145.5),"line":"Every seed crate, letter and parcel has its own line in my ledger. A ship is only as useful as the people awaiting it."},
	"sky-garden-iona":{"name":"Iona","title":"Mist Botanist","sheet":"sky:sky_sage","at":Vector3(242,0,-129.6),"line":"Our hanging roots catch the falling mist. The young plants will travel to the lower terraces when their leaves are strong."},
	"sky-garden-tess":{"name":"Tess","title":"Trellis Keeper","sheet":"sky:sky_archaeologist","at":Vector3(240,0,-132.8),"line":"The roots do not need to touch the ground to bind a community together. We prune them before the strong winds arrive."},
	"sky-aerie-maris":{"name":"Maris","title":"Commons Steward","sheet":"sky:sky_royal","at":Vector3(217,0,-145.2),"line":"No scholar is too grand to mend a bridge. Our dispatch desk has work for any willing visitor."},
	"sky-aerie-vey":{"name":"Vey","title":"Cloud Garden Keeper","sheet":"sky:sky_sage","at":Vector3(223.5,0,-145.8),"line":"I collect the mist in our fountain before sunrise. The flowers here need no spell, only someone to tend them."},
	"sky-exchange-orrin":{"name":"Orrin","title":"Windwright Foreman","sheet":"sky:sky_explorer","at":Vector3(217,0,-128.9),"line":"The Exchange signs off the maintenance schedules. Once the Commons has your receipt, we can offer you repair silk."},
	"sky-exchange-nella":{"name":"Nella","title":"Exchange Record Keeper","sheet":"sky:sky_archivist","at":Vector3(223,0,-128.9),"line":"Our oldest receipts name a root lift nobody remembers. A ledger tells us what somebody wrote, not whether they were right."},
	"sky-othriel": {"name": "Othriel", "title": "Arcane Lecturer", "sheet": "sky:sky_wizard", "at": Vector3(154,0,-175),
		"line": "A spell is a question asked of the wind. Bellstaff students, begin with Aether Lens. My Celestial Arcanist correspondence is at the Academy faculty desk."},
	"sky-lyssara": {"name": "Lyssara", "title": "Sage of the Terraces", "sheet": "sky:sky_sage", "at": Vector3(162,0,-175),
		"line": "The first terrace was built for silence. Hammer students, study Skyward Aegis before my Astral Knight dissertation. Consult the Academy desk."},
	"sky-eris": {"name": "Eris", "title": "Keeper of Driftglass Records", "sheet": "sky:sky_archivist", "at": Vector3(598,0,171.8),
		"line": "These ledgers disagree about the year we rose. We preserve every account; an erased mistake teaches nobody."},
	"sky-tavian": {"name": "Tavian", "title": "Historian of the Boughs", "sheet": "sky:sky_historian", "at": Vector3(658,0,171.8),
		"line": "Moonweave's oldest margin names a bridge that no chart shows. Perhaps it was a metaphor. Perhaps it fell."},
	"sky-rune": {"name": "Rune", "title": "Relic Surveyor", "sheet": "sky:sky_archaeologist", "at": Vector3(158,0,-171.5),
		"line": "The underside of a broken tablet can be older than its inscription. Windhook students, study Quillwind Step and seek the gallery inscriptions for my Skywarden dissertation."},
	"sky-seraphine": {"name": "Lady Seraphine", "title": "Royal Chronicler", "sheet": "sky:sky_royal", "at": Vector3(327,0,171.5),
		"line": "A crown inherits questions as well as ceremony. The Regent permits both accounts of our drifting to remain in the records."},
	"sky-caelum": {"name": "Caelum", "title": "Cloudway Explorer", "sheet": "sky:sky_explorer", "at": Vector3(156,0,-164.5),
		"line": "I map islands by the bridges that survive a storm. Blade students, Quillwind Step comes before my Windblade Scholar dissertation. The Academy desk has the research list."},
	"sky-novara": {"name": "Novara", "title": "Celestial Observer", "sheet": "sky:sky_astronomer", "at": Vector3(568,0,171),
		"line": "Aster and I compare our charts at dawn. Bow students, study Aether Lens and my forbidden appendix before the Astral Ranger dissertation. The missing year is still a question."},
	"gale": {"name": "Pilot Gale", "title": "Seed-pod Pilot", "sheet": "look:pilot.pilotcap.folk0", "at": Vector3(33.0, 0, -154.0), "travel": true,
		"line": "Welcome to Cloudgrove. We remember the branch differently up here. Mind the edges; I can take you down when you are ready."},
	"brisa": {"name": "Brisa", "title": "Sky Trader", "sheet": "look:trader.tradercap.folk1", "at": Vector3(23.5, 0, -170.5), "shop": "general",
		"line": "Ground goods, sky prices. Kidding. Same prices. Mostly."},
	"guard_n1": {"name": "Sir Wren Aloft", "title": "Skyguard", "sheet": "look:skyguard.skyhelm.lance0", "at": Vector3(27.4, 0, -197.2),
		"line": "The Regent receives visitors. Wipe your feet; clouds get everywhere."},
	"guard_n2": {"name": "Dame Corvel", "title": "Skyguard", "sheet": "look:skyguard.skyhelm.lance0", "at": Vector3(32.6, 0, -197.2),
		"line": "I swore to guard the Skyhall. Which way it floats is above my rank."},
	"guard_s1": {"name": "Sir Tumble", "title": "Skyguard", "sheet": "look:skyguard.skyhelm.lance0", "at": Vector3(26.5, 0, -158.5),
		"line": "Landing watch. Nobody has fallen on my shift. Today."},
	"guard_s2": {"name": "Dame Halloran", "title": "Skyguard", "sheet": "look:skyguard.skyhelm.lance0", "at": Vector3(33.0, 0, -158.5),
		"line": "New face. Keep to the bridges and we will get along."},
	"hale": {"name": "Captain Hale", "title": "Skyguard Captain", "after_line": {"tie": "Half the guard grumbles, but we sleep without watching the horizon.", "free": "New sails, new patrols. I have never been so busy or so pleased."}, "sheet": "look:skyguard.skycaptain.lance0", "at": Vector3(33.5, 0, -193.0),
		"line": "The Regent is inside. Half my guard wants the tether tied again. The other half would cut the rope themselves."},
	"pip": {"name": "Pip", "title": "Chime-watcher", "sheet": "look:watcher.belcap.folk2", "at": Vector3(55.0, 0, -171.0),
		"line": "The wind chimes used to answer the bells below. Now they only talk to each other."},
	"osier": {"name": "Osier", "title": "Elder", "sheet": "look:elderrobe.elderhat.folk3", "after_line": {"tie": "My grandchildren climbed down yesterday. They touched bark.", "free": "Perhaps home is the thing you keep choosing."}, "at": Vector3(2.0, 0, -170.0),
		"line": "We drifted off when the song broke. My grandchildren have never touched bark."},
	"aurel": {"name": "Regent Aurel", "title": "Regent of Cloudgrove", "sheet": "look:regent.regentcrown.folk4", "after_line": {"tie": "The tethers hold. For the first time in my life I can feel the tree under us.", "free": "We fly by our own song now. The tree will have to visit as a friend."}, "at": Vector3(330.0, 0, 168.6),
		"line": "Bellkeeper. The trunk calls us home, and many here do not wish to answer. I have not yet decided. Walk my city first."},
	"zephyra": {"name": "Zephyra", "title": "Guildmaster", "sheet": "look:guildcoat.guildhat.folk5", "at": Vector3(360.0, 0, 169.0), "shop": "sky", "station": "forge",
		"line": "Skywrought arms and armour, for any keeper of level eight. If we ever re-tie the branch, it will be our rope."},
	"cirro": {"name": "Cirro", "title": "Innkeeper", "sheet": "look:innkeeper.chefhat.folk6", "at": Vector3(392.4, 0, 169.4), "station": "cauldron",
		"line": "Beds by the window sway a little. Guests either love it or sleep on the floor."},
	"tamsin": {"name": "Reeve Tamsin", "title": "Village Reeve", "after_line": {"tie": "Bark under the rope, soil in the carts. The village eats well.", "free": "We chose to float. The Regent owes us better nets, and knows it."}, "sheet": "look:reeve.reevecap.folk7", "at": Vector3(421.0, 0, 169.4),
		"line": "Netters' Rest feeds the capital. Nobody up there asks us whether we want to be tied down again."},
	"sedge": {"name": "Tassel", "title": "Netmender", "sheet": "look:netmender.strawhat.folk8", "at": Vector3(451.0, 0, 169.4),
		"line": "I net seeds out of the clouds. Lean years lately. The wind brings less every season."},
	"luma": {"name": "Luma", "title": "Cloud Gardener", "sheet": "npc_cloud_luma", "at": Vector3(-23, 0, -171),
		"line": "The nursery remembers the soil below even when the seeds choose to rise. Visit my conservatory; some trays hide their own little sky."},
	"bellin": {"name": "Bellin", "title": "Bell-Tuner", "sheet": "npc_cloud_bellin", "at": Vector3(78, 0, -171),
		"line": "Each bell keeps a different account of our drift. My Bellhouse welcomes those who listen rather than insist."},
	"finch": {"name": "Finch", "title": "Kitewright", "sheet": "smith", "tint": Color(1.1, 1.0, 1.3), "at": Vector3(34, 0, -136),
		"line": "Come up to the atelier. My old silk spools once held a kite against a storm; they may still help us find our way."},
	"aster": {"name": "Aster", "title": "Sky Cartographer", "sheet": "npc_cloud_aster", "at": Vector3(25, 0, -213),
		"line": "There is a missing year on the Observatory chart. The wind insists it passed; the stars say nothing."},
	"mira": {"name": "Mira", "title": "Archivist", "sheet": "merchant", "tint": Color(0.9, 1.1, 1.2), "at": Vector3(100, 0, -169),
		"line": "Sky-trade leaves a paper trail. Search the Driftglass Archive and bring the glass that remembers the routes."},
	"board": {"name": "Notice Board", "title": "Bounties", "sheet": "", "at": Vector3(-1.0, 0, 7.4), "prop": "noticeboard", "prop_at": Vector3(-1.0, 0, 7.4),
		"line": "Notices flutter in the breeze. The town pays for a quieter wild."},
	"barley": {"name": "Barley", "title": "Orchard Keeper", "sheet": "npc_chimecross_barley", "at": Vector3(11.2, 0, 3.8),
		"line": "These boughs fed all of Chimecross once. Now the Foragers help themselves."},
	"orra": {"name": "Orra", "title": "Reedmarsh Ferry Guide", "sheet": "turtle_orra_work", "at": Vector3(136.0, 0, -37.5),
		"line": "Welcome to Reedmarsh, Bellkeeper. Read the reeds, but do not ignore the bridge beneath your boots."},
	"hesh": {"name": "Hesh", "title": "Reedmarsh Surveyor", "sheet": "turtle_hesh_work", "at": Vector3(152.0, 0, -42.0),
		"line": "I keep the old tallies, but I measure today's water before I trust any of them."},
	"ilex": {"name": "Ilex", "title": "Amber Fields Naturalist", "sheet": "npc_amber_ilex", "at": Vector3(123.0, 0, 23.0),
		"line": "A sealed seed is not a promise that it can grow. I have kept my notes, not my conclusions."},
	"bram": {"name": "Bram", "title": "Amber Fields Salvager", "sheet": "tinker", "tint": Color(1.05, 0.94, 0.73), "at": Vector3(151.0, 0, 23.0),
		"line": "That resin carries a likeness, not necessarily a living root. Look closer before calling it a miracle."},
	"neri": {"name": "Neri", "title": "Glasswater Shore Archivist", "sheet": "merchant", "tint": Color(0.80, 1.04, 1.20), "at": Vector3(183.0, 0, -27.0),
		"line": "A reflection is still a record of what somebody saw. I keep the two sketches side by side."},
	"venn": {"name": "Venn", "title": "Glasswater Glazier", "sheet": "npc_glass_venn", "at": Vector3(213.0, 0, -26.0),
		"line": "A doubled post could be flawed glass. The mismatched knot is a question, not an answer."},
	"cinder": {"name": "Cinder", "title": "Emberdeep Kiln Mender", "sheet": "npc_ember_cinder", "at": Vector3(184, 0, 27),
		"line": "A kiln needs a safe cooling plan more than a legend about who lit it."},
	"ashen": {"name": "Ashen", "title": "Emberdeep Scrap Reader", "sheet": "gatherer", "tint": Color(1.06, 0.85, 0.70), "at": Vector3(216, 0, 24),
		"line": "Old iron does not tell us who held it. The stamp may be for a maker or a salvage tally."},
	"lyra": {"name": "Lyra", "title": "Starfall Sky Surveyor", "sheet": "npc_starfall_lyra", "at": Vector3(243, 0, -25),
		"line": "I saw a light bend behind the ridge. The angle, not its source, is what I can record."},
	"fen": {"name": "Fen", "title": "Starfall Chart Maker", "sheet": "tinker", "tint": Color(0.91, 0.92, 1.24), "at": Vector3(274, 0, -24),
		"line": "A lens has deceived me before. The chart should leave room for a cloud."},
	"nima": {"name": "Nima", "title": "Silent Root Listening Keeper", "sheet": "npc_silent_nima", "at": Vector3(243, 0, 27),
		"line": "That bell moved, but I heard nothing. Silence itself is not proof of a missing age."},
	"kell": {"name": "Kell", "title": "Silent Root Resonance Technician", "sheet": "tinker", "tint": Color(0.78, 0.82, 1.08), "at": Vector3(269, 0, 27),
		"line": "One instrument marked a tremor, another did not. Neither is a verdict on the Bell."},
	"morel": {"name": "Morel", "title": "Gatherer", "sheet": "gatherer", "at": Vector3(18.0, 0, 38.6),
		"line": "The caps glow brighter after rain. So does my mood."},
	"wick": {"name": "Wick", "title": "Lamplighter", "sheet": "lamplighter", "at": Vector3(19.0, 0, -38.8),
		"line": "Keep to the lanterns. The fog forgets who walks in it."},
	"frost": {"name": "Hoarwen", "title": "Hermit", "sheet": "npc_rime_hoarwen", "at": Vector3(-11.8, 0, -37.8),
		"line": "Hush. If you listen, the snow still remembers the old peal."},
	"cog": {"name": "Cog", "title": "Storm Tinker", "sheet": "npc_storm_cog", "at": Vector3(83.2, 0, 7.0), "prop": "stall", "prop_at": Vector3(85.4, 0, 6.4), "shop": "tinker", "station": "forge",
		"line": "Every thunderclap is free power, if you are quick. Care to trade?"},
}

## kind "kill" counts defeats of `target`; "bring" takes materials on hand-in.
const QUESTS := {
	# Cloudgrove. "sky": only foes of the sky count. "after": quests that must be finished first. "rep": standing earned.
	"cg_watch": {"giver": "hale", "name": "Clear the Skyway", "kind": "kill", "target": "bat", "count": 5, "sky": true, "rep": 100, "coins": 140, "xp": 340, "reward": {"potion_red": 3},
		"ask": "Flutterers have taken the west island. Clear five, across the village bridge and north."},
	"cg_chimes": {"giver": "pip", "name": "Quiet the Chimes", "kind": "kill", "target": "wisp", "count": 5, "sky": true, "rep": 100, "coins": 140, "xp": 340, "reward": {"potion_blue": 3},
		"ask": "Mist Echoes swallow the chime songs. Five of them, past the wind garden."},
	"cg_nets": {"giver": "tamsin", "name": "Mend the Nets", "kind": "bring", "target": "feather", "count": 4, "rep": 80, "coins": 120, "xp": 260, "reward": {"stew": 2},
		"ask": "Four Gale Feathers will weight our nets again."},
	"cg_seed": {"giver": "sedge", "name": "Drops for the Seedbeds", "kind": "bring", "target": "mist", "count": 4, "rep": 80, "coins": 120, "xp": 260, "reward": {"tonic": 2},
		"ask": "The seedbeds are dry. Four Mist Drops, if you can."},
	"cg_nursery": {"giver": "luma", "name": "Seeds That Learned to Fly", "kind": "bring", "target": "sky_dew", "count": 2,
		"region": "Cloudgrove", "rep": 70, "coins": 145, "xp": 330, "reward": {"potion_red": 3},
		"ask": "The Conservatory's old growing trays hold two Dewdrift Seeds. Bring them before the winds scatter them."},
	"cg_silks": {"giver": "finch", "name": "A Stitch Across the Sky", "kind": "bring", "target": "kite_silk", "count": 2,
		"region": "Cloudgrove", "rep": 70, "coins": 150, "xp": 360, "reward": {"feather": 4},
		"ask": "Search the Kitefen Atelier for two spools of silk. They once tethered a kite, though no two windwrights agree to what."},
	"cg_routes": {"giver": "mira", "name": "The Routes We Forgot", "kind": "bring", "target": "driftglass", "count": 2,
		"region": "Cloudgrove", "rep": 90, "coins": 190, "xp": 410, "reward": {"potion_blue": 3},
		"ask": "There are two route fragments in the Driftglass Archive. Follow the quay and look beyond the ordinary shelves."},
	"cg_bellhouse": {"giver": "bellin", "name": "The Bell With Two Voices", "kind": "kill", "target": "wisp", "count": 4,
		"sky": true, "after": ["cg_chimes"], "region": "Cloudgrove", "rep": 100, "coins": 200, "xp": 440, "reward": {"mist": 3},
		"ask": "The Bellhouse sings twice when the Whisperfen Echoes pass. Quiet four Wisps in our wilds, then listen to both versions."},
	"cg_stargap": {"giver": "aster", "name": "The Missing Year's Wind", "kind": "kill", "target": "bat", "count": 4,
		"sky": true, "after": ["cg_watch"], "region": "Cloudgrove", "rep": 110, "coins": 220, "xp": 470, "reward": {"charm_0": 1},
		"ask": "Four flutterers cloud the Observatory's sky-lens. Clear them from the floating wilds; the chart may reveal a missing year."},
	"cg_anchor": {"giver": "aurel", "name": "The Anchor Below", "kind": "kill", "target": "rimewarden", "count": 1, "sky": true, "after": ["cg_watch", "cg_chimes"], "rep": 150, "coins": 400, "xp": 700, "reward": {"shard": 4},
		"ask": "Something sits on our old anchor in the Skyroot Undercroft, under the palace court. Wake it, and still it. Then we decide what Cloudgrove is."},
	"stall": {"giver": "bramble", "name": "Stock the Stall", "kind": "bring", "target": "pith", "count": 5, "coins": 80, "xp": 150, "reward": {"stew": 2},
		"ask": "My shelves are bare. Five Ember Pith would see me through the week."},
	"metal": {"giver": "tansy", "name": "Songs in the Bark", "kind": "bring", "target": "bark", "count": 4, "coins": 20, "xp": 150, "reward": {"bell_0": 1},
		"ask": "Four pieces of Rootbark and your first bell is on me."},
	"tea": {"giver": "puddle", "name": "Feather Tea", "kind": "bring", "target": "feather", "count": 4, "coins": 40, "xp": 150, "reward": {"potion_blue": 4},
		"ask": "Four Gale Feathers, please. For tea. Do not ask."},
	"pests": {"giver": "barley", "name": "Pests in the Orchard", "kind": "kill", "target": "imp", "count": 5, "coins": 90, "xp": 220, "reward": {"potion_red": 3},
		"ask": "Send five Pith Foragers packing before they strip the boughs."},
	# Chimecross follow-ups: each opens only after that giver's first ask.
	"tansy_quench": {"giver": "tansy", "name": "Quench the Casting", "kind": "bring", "target": "mist", "count": 5, "after": ["metal"], "coins": 60, "xp": 200, "reward": {"tonic": 1},
		"ask": "Your bell rings true, so hear the next lesson: five Mist Drops to quench the new casting. Gently, mind — bells remember rough hands."},
	"puddle_second_pot": {"giver": "puddle", "name": "The Second Pot", "kind": "bring", "target": "pith", "count": 5, "after": ["tea"], "coins": 70, "xp": 210, "reward": {"potion_blue": 2},
		"ask": "The feather tea took. Now five Ember Pith to keep the second pot warm — a cold brew tells no stories, and mine are just getting good."},
	"barley_fence": {"giver": "barley", "name": "Mend the Orchard Fence", "kind": "bring", "target": "bark", "count": 5, "after": ["pests"], "coins": 100, "xp": 240, "reward": {"potion_red": 3},
		"ask": "You sent the Foragers packing, bless you. Five Rootbark to mend the rails they gnawed, and the boughs can rest easy again."},
	"seed_notes": {"giver": "ilex", "name": "Preserve the Evidence", "kind": "bring", "target": "bark", "count": 5, "coins": 180, "xp": 300, "reward": {"tonic": 1},
		"ask": "Five Rootbark pieces can protect the fragile field notes without forcing the amber open. We are saving evidence, not proving the seed lives."},
	"shore_charts": {"giver": "neri", "name": "Keep Both Shore Charts", "kind": "bring", "target": "mist", "count": 5, "coins": 210, "xp": 380, "reward": {"potion_blue": 2},
		"ask": "Five Mist Drops can preserve the old chart inks. Keep the conflicting sketches legible, rather than choosing one."},
	"kiln_safety": {"giver": "cinder", "name": "Bank the Kiln", "kind": "bring", "target": "pith", "count": 5, "coins": 280, "xp": 450, "reward": {"tonic": 2},
		"ask": "Five Ember Pith can protect the kiln while we cool it. Preserve the craft; let the records remain disputed."},
	"sky_chart": {"giver": "lyra", "name": "Preserve the Sky Survey", "kind": "bring", "target": "spark", "count": 5, "coins": 340, "xp": 520, "reward": {"potion_blue": 3},
		"ask": "Five Sparks will preserve the survey tools and both charts. The bright object can remain unidentified."},
	"quiet_ledger": {"giver": "nima", "name": "Keep the Quiet Ledger", "kind": "bring", "target": "mist", "count": 5, "coins": 380, "xp": 560, "reward": {"tonic": 2},
		"ask": "Five Mist Drops will preserve both measurements without naming a cause. Some questions should survive us."},
	# Inner Roads witness follow-ups: each opens only after that giver's first ask.
	"ilex_press": {"giver": "ilex", "name": "Soften the Press Leaves", "kind": "bring", "target": "mist", "count": 5, "after": ["seed_notes"], "coins": 210, "xp": 360, "reward": {"stew": 1},
		"ask": "The notes are safe under Rootbark, thank you. Five Mist Drops now, to soften the press leaves — evidence keeps best when nobody has to force it flat."},
	"neri_second_shelf": {"giver": "neri", "name": "A Second Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["shore_charts"], "coins": 240, "xp": 440, "reward": {"potion_blue": 3},
		"ask": "Both charts are legible, side by side, as they should be. Five Rootbark for a second shelf — there is always another sketch, and it deserves its own place, not a verdict."},
	"cinder_cooling": {"giver": "cinder", "name": "Fill the Cooling Troughs", "kind": "bring", "target": "mist", "count": 5, "after": ["kiln_safety"], "coins": 310, "xp": 520, "reward": {"stew": 2},
		"ask": "The kiln is banked and breathing easy. Five Mist Drops for the cooling troughs — slow cooling, strong pots, and no legends required."},
	"lyra_margin": {"giver": "lyra", "name": "Leave a Margin", "kind": "bring", "target": "feather", "count": 5, "after": ["sky_chart"], "coins": 360, "xp": 560, "reward": {"potion_blue": 3},
		"ask": "Both charts survived, crooked light and all. Five Gale Feathers to bind a blank margin beside them — tomorrow's watcher deserves room to disagree with me."},
	"nima_second_cup": {"giver": "nima", "name": "The Second Cup", "kind": "bring", "target": "bark", "count": 5, "after": ["quiet_ledger"], "coins": 380, "xp": 580, "reward": {"tonic": 2},
		"ask": "Both measurements are kept, and neither was forced to explain the other. Five Rootbark to mend the listening-post bench — visitors should sit comfortably while the quiet decides nothing."},
	# Cloudgrove follow-ups: each opens only after that giver's first ask.
	"pip_quiet_hour": {"giver": "pip", "name": "An Hour for the Chimes", "kind": "bring", "target": "feather", "count": 5, "after": ["cg_chimes"], "rep": 90, "coins": 170, "xp": 400, "reward": {"potion_blue": 3},
		"ask": "The chimes can hear themselves again, bless you. Five Gale Feathers to pad their frames, so the next song starts soft and nobody has to shout over the wind."},
	"tamsin_spare_net": {"giver": "tamsin", "name": "A Net Held in Reserve", "kind": "bring", "target": "bark", "count": 5, "after": ["cg_nets"], "rep": 90, "coins": 160, "xp": 380, "reward": {"stew": 2},
		"ask": "The nets hold, and Netters' Rest eats. Five Rootbark for the reserve-net frames — a village that feeds a capital should never be one tear from hunger."},
	"hale_two_rosters": {"giver": "hale", "name": "Two Rosters, One Skyway", "kind": "bring", "target": "bark", "count": 5, "after": ["cg_watch"], "rep": 90, "coins": 170, "xp": 400, "reward": {"potion_red": 3},
		"ask": "The skyway is clear, and both patrols walked it together. Five Rootbark for two roster boards — one for each opinion, hung side by side, so the watch stays honest either way the village chooses."},
	"sedge_spare_net": {"giver": "sedge", "name": "A Net for Napping Guests", "kind": "bring", "target": "feather", "count": 5, "after": ["cg_seed"], "rep": 90, "coins": 160, "xp": 380, "reward": {"tonic": 2},
		"ask": "The seedbeds drank deep, thank you. Five Gale Feathers to line the spare net — Chorlings nap there at noon, and a guest should wake to softness, not knots."},
	"luma_quarter_turn": {"giver": "luma", "name": "Turned Toward Morning", "kind": "bring", "target": "mist", "count": 5, "after": ["cg_nursery"], "rep": 80, "coins": 175, "xp": 410, "reward": {"potion_blue": 3},
		"ask": "The Dewdrift Seeds are safe in their trays. Five Mist Drops for the morning turning — a quarter-circle each dawn, so nothing here learns to lean only one way."},
	"finch_storm_labels": {"giver": "finch", "name": "Labeled by Weather", "kind": "bring", "target": "feather", "count": 5, "after": ["cg_silks"], "rep": 80, "coins": 180, "xp": 430, "reward": {"stew": 2},
		"ask": "The silk spools came home, whatever they once tethered. Five Gale Feathers for new labels — I mark them by the weather they survived, not the year, and the wind keeps its own counsel."},
	"mira_route_copies": {"giver": "mira", "name": "Copies for Every Quay", "kind": "bring", "target": "driftglass", "count": 3, "after": ["cg_routes"], "rep": 90, "coins": 230, "xp": 480, "reward": {"potion_blue": 3},
		"ask": "The forgotten routes read clear again, thank you. Three Driftglass shards to copy them for every quay — a route only one owl remembers is just a rumour with good posture."},
	"bellin_both_versions": {"giver": "bellin", "name": "Both Versions, Written Down", "kind": "bring", "target": "mist", "count": 5, "after": ["cg_bellhouse"], "rep": 90, "coins": 240, "xp": 510, "reward": {"tonic": 3},
		"ask": "The Bellhouse still sings twice, and now I listen twice. Five Mist Drops to damp the ink while I write both versions down — neither crossed out, neither crowned. Let the next keeper hear what I heard."},
	"aster_gap_left_blank": {"giver": "aster", "name": "The Gap, Left Blank", "kind": "bring", "target": "feather", "count": 5, "after": ["cg_stargap"], "rep": 100, "coins": 260, "xp": 540, "reward": {"potion_blue": 3},
		"ask": "The sky-lens is clear, and the missing year is still missing. Five Gale Feathers to bind the chart with the gap left honestly blank — I would rather frame a question than forge an answer."},
	"aurel_anchor_tended": {"giver": "aurel", "name": "Tending What Holds Us", "kind": "bring", "target": "bark", "count": 5, "after": ["cg_anchor"], "rep": 120, "coins": 380, "xp": 760, "reward": {"shard": 3},
		"ask": "The anchor rests, and Cloudgrove has not finished deciding what it is. Five Rootbark to shore its housing meanwhile — tied or free, whatever holds a home deserves tending while we choose."},
	# M24: first-game local finale. Only offered after the original Chimecross Chorus.
	# Regional M16-M20 evidence remains optional; combat + material repair are finite.
	"m24_watch": {"giver": "lantern-keeper", "name": "The Last Lantern Watch", "kind": "kill", "target": "discord", "count": 3, "coins": 210, "xp": 450, "reward": {"potion_red": 2},
		"ask": "The lantern crossing is unsafe after dusk. Quiet three Discords anywhere along the roads, then bring me word so we can brace the passage."},
	"m24_lantern": {"giver": "lantern-keeper", "name": "A Crossing That Holds", "kind": "bring", "target": "bark", "count": 4, "after": ["m24_watch"], "coins": 350, "xp": 650, "reward": {"tonic": 2},
		"ask": "Bring four Rootbark to brace the lantern crossing. We can make the road safe without deciding which old records are true."},
	"medicine": {"giver": "morel", "name": "Mushroom Medicine", "kind": "bring", "target": "bark", "count": 6, "coins": 120, "xp": 260, "reward": {"tonic": 2},
		"ask": "Six Rootbark to steep with the glowcaps."},
	"lanterns": {"giver": "wick", "name": "Relight the Way", "kind": "bring", "target": "mist", "count": 6, "coins": 90, "xp": 320, "reward": {"charm_0": 1},
		"ask": "My lanterns drink Mist Drops. Six will light the whole road."},
	"hush": {"giver": "frost", "name": "A Quieter Mountain", "kind": "kill", "target": "wisp", "count": 6, "coins": 100, "xp": 380, "reward": {"cloak_1": 1},
		"ask": "Six Mist Echoes drown out the snow. Quiet them."},
	"salvage": {"giver": "cog", "name": "Static Salvage", "kind": "kill", "target": "beetle", "count": 6, "coins": 260, "xp": 460, "reward": {"spark": 5},
		"ask": "Six Storm Drummers. I want to hear them stop."},
	# Road-keeper follow-ups: each opens only after that giver's first ask.
	"bramble_second_shelf": {"giver": "bramble", "name": "A Shelf for Travellers", "kind": "bring", "target": "bark", "count": 5, "after": ["stall"], "coins": 100, "xp": 200, "reward": {"stew": 2},
		"ask": "The pith sold before noon, bless you. Five Rootbark now, to build a second shelf for travellers' parcels and lost gloves — a stall should feel a little like home."},
	"morel_rain_caps": {"giver": "morel", "name": "Steep Them Gently", "kind": "bring", "target": "mist", "count": 5, "after": ["medicine"], "coins": 150, "xp": 320, "reward": {"tonic": 2},
		"ask": "The glowcap medicine took, and the caps are brighter after rain. Five Mist Drops to steep the next batch gently — a remedy goes down easier beside a warm hearth."},
	"wick_fog_lamps": {"giver": "wick", "name": "Trim the Fog Lamps", "kind": "bring", "target": "pith", "count": 5, "after": ["lanterns"], "coins": 120, "xp": 380, "reward": {"potion_blue": 3},
		"ask": "The road lights are holding, thanks to you. Five Ember Pith to warm the fog-lamp housings before the next damp night — keep to the lanterns, and their light will see you home."},
	"cog_storm_jars": {"giver": "cog", "name": "Jars for the Next Storm", "kind": "bring", "target": "spark", "count": 5, "after": ["salvage"], "coins": 300, "xp": 520, "reward": {"tonic": 2},
		"ask": "Quiet at last, and my ears thank you. Five Drumsparks, carefully jarred, to light the tinker bench through the next storm — free power is best shared warm."},
	# Witness first asks: orra/hesh/bram/venn kept oral histories but had no
	# quests; frost follow-up opens only after "hush". Claims stay unsettled.
	"orra_ferry_rope": {"giver": "orra", "name": "A Rope for the Crossing", "kind": "bring", "target": "bark", "count": 5, "coins": 170, "xp": 290, "reward": {"stew": 2},
		"ask": "The ferry rope is fraying where the reeds lean in. Five Rootbark to splice it sound again — folks argue about what the old crossing meant, but nobody argues about arriving dry, and there is always a lantern lit on the far bank."},
	"hesh_tally_boards": {"giver": "hesh", "name": "Boards for Both Tallies", "kind": "bring", "target": "bark", "count": 5, "coins": 190, "xp": 320, "reward": {"tonic": 1},
		"ask": "My survey tallies disagree with the old ones, and both deserve keeping. Five Rootbark for two tally boards, hung side by side — measure today's water, respect yesterday's, and come home by lamplight either way."},
	"bram_resin_cradle": {"giver": "bram", "name": "A Cradle, Not a Claim", "kind": "bring", "target": "mist", "count": 5, "coins": 200, "xp": 340, "reward": {"potion_red": 2},
		"ask": "That resin likeness needs a soft cradle while we look closer. Five Mist Drops to keep it from cracking in the dry field air — whatever it turns out to be, it can rest warm and unhurried while we decide nothing at all."},
	"venn_spare_panes": {"giver": "venn", "name": "Panes for the Question", "kind": "bring", "target": "mist", "count": 5, "coins": 220, "xp": 400, "reward": {"potion_blue": 2},
		"ask": "Five Mist Drops to wash the spare panes clear. The doubled post may be flawed glass or may not — either way, a clean pane lets the evening light through honest, and my workshop stays warm for whoever comes to look."},
	"frost_snow_lantern": {"giver": "frost", "name": "A Lantern in the Snow", "kind": "bring", "target": "pith", "count": 5, "after": ["hush"], "coins": 130, "xp": 460, "reward": {"tonic": 2},
		"ask": "The mountain is quieter now, and the snow still keeps its own counsel. Five Ember Pith for my door lantern — travellers who hear what I hear, or hear nothing at all, should still find a warm light waiting."},
	# Witness first asks, second row: ashen/fen/kell kept oral histories
	# but had no quests. Claims stay unsettled; care comes first.
	"ashen_scrap_hooks": {"giver": "ashen", "name": "Hooks from Old Iron", "kind": "bring", "target": "bark", "count": 5, "coins": 260, "xp": 440, "reward": {"stew": 2},
		"ask": "Old iron keeps its counsel, and I mean to keep mine. Five Rootbark for sorting trays, so bent nails can become lantern hooks and split handles spoon rests — whatever hands held them first, they can brighten somebody's evening now, warm by the forge light."},
	"fen_pencil_margins": {"giver": "fen", "name": "Room for a Cloud", "kind": "bring", "target": "feather", "count": 5, "coins": 320, "xp": 500, "reward": {"potion_blue": 2},
		"ask": "A lens has deceived me before, so my charts start in pencil. Five Gale Feathers to bind spare leaves with room left for a cloud — if the sky corrects me, I would rather erase kindly than ink a certainty, and there is a kettle by the chart table under the lamplight."},
	"kell_two_readings": {"giver": "kell", "name": "Two Readings, One Page", "kind": "bring", "target": "spark", "count": 5, "coins": 360, "xp": 540, "reward": {"tonic": 2},
		"ask": "One instrument marked a tremor, the other marked stillness, and I write both on the same page. Five Drumsparks to keep both instruments honest through the next listening — neither reading gets the last word, and I will carry the page back down by lantern light."},
	# Chimecross commons first asks: marigold/miller/nettle/flint/sorrel
	# gained oral histories (#249) but had no quests. Care comes first;
	# no old question is settled by a neighbourly errand.
	"marigold_porch_lantern": {"giver": "marigold", "name": "Until the Last Guest", "kind": "bring", "target": "pith", "count": 5, "coins": 80, "xp": 190, "reward": {"stew": 2},
		"ask": "Beds are free for Bellkeepers, and the quilts are aired whether anyone slept in them or not. Five Ember Pith for the porch lantern, so it can stay lit until the last guest is home and nobody climbs my steps in the dark."},
	"miller_quiet_stones": {"giver": "miller", "name": "Notes for the Quiet Stones", "kind": "bring", "target": "bark", "count": 5, "coins": 90, "xp": 210, "reward": {"potion_red": 2},
		"ask": "No wind, no water, no flour — yet neighbours still leave grain sacks with hopeful notes pinned on. Five Rootbark to mend the sack shelves while the wheel waits, oiled and patient, and I will read every note aloud before I hang the lantern for the walk home."},
	"nettle_green_one": {"giver": "nettle", "name": "A Meadow with Opinions", "kind": "bring", "target": "mist", "count": 5, "coins": 85, "xp": 200, "reward": {"potion_blue": 2},
		"ask": "Old Puddle says never taste the green one. I tasted the green one — once. Five Mist Drops to rinse the cooling ladles clean, so the next batch argues less, and the brewhouse door stays open to the warm evening air."},
	"flint_almost_tin": {"giver": "flint", "name": "The Tin Labeled Almost", "kind": "bring", "target": "spark", "count": 5, "coins": 95, "xp": 220, "reward": {"tonic": 1},
		"ask": "Tansy lets me use the big forge when the outside one is busy, and I sweep the floor twice a day — once for her, once for luck. Five Drumsparks to bank the coals kindly tonight, so the smithy starts the morning warm."},
	"sorrel_second_ledger": {"giver": "sorrel", "name": "Remembering Is Free", "kind": "bring", "target": "feather", "count": 5, "coins": 100, "xp": 230, "reward": {"stew": 1, "tonic": 1},
		"ask": "Bramble takes the sunshine, I take the stockroom — same prices for everyone. Five Gale Feathers for quills, because my second ledger is the one that matters: who needs lamp oil before winter, whose boots are wearing thin, and the shop window stays warm and bright for late shoppers."},
	# Witness follow-ups: each opens only after that giver's first ask
	# (#267/#282). Claims stay unsettled; care comes first, light last.
	"orra_far_bank_lantern": {"giver": "orra", "name": "A Lantern for the Far Bank", "kind": "bring", "target": "mist", "count": 5, "after": ["orra_ferry_rope"], "coins": 200, "xp": 360, "reward": {"tonic": 2},
		"ask": "The spliced rope holds, and folks cross dry again, thank you. Five Mist Drops to clean the far-bank lantern glass — whatever the old crossing meant, the next traveller should see a warm light waiting on the other side."},
	"hesh_rain_gauge": {"giver": "hesh", "name": "A Gauge for Both Seasons", "kind": "bring", "target": "feather", "count": 5, "after": ["hesh_tally_boards"], "coins": 220, "xp": 390, "reward": {"potion_blue": 2},
		"ask": "Both tally boards hang side by side now, and neither has fallen off in a huff. Five Gale Feathers to float the rain gauge true — measure today, respect yesterday, and come home by lamplight either way."},
	"bram_field_shade": {"giver": "bram", "name": "Shade for the Sorting Table", "kind": "bring", "target": "bark", "count": 5, "after": ["bram_resin_cradle"], "coins": 230, "xp": 410, "reward": {"stew": 2},
		"ask": "The resin likeness rests easy in its cradle, still telling us nothing it does not choose to. Five Rootbark for a shade over the sorting table — salvaged things and salvagers alike do better out of the glare, with a warm meal at day's end."},
	"venn_evening_panes": {"giver": "venn", "name": "Panes for the Evening", "kind": "bring", "target": "pith", "count": 5, "after": ["venn_spare_panes"], "coins": 250, "xp": 470, "reward": {"potion_red": 2},
		"ask": "The spare panes are washed clear, doubled post and all, and I have made my peace with looking twice. Five Ember Pith to warm the workshop stove — flawed glass or honest glass, the evening light comes through warm for whoever stops to look."},
	"ashen_hook_row": {"giver": "ashen", "name": "A Row of Lantern Hooks", "kind": "bring", "target": "spark", "count": 5, "after": ["ashen_scrap_hooks"], "coins": 290, "xp": 510, "reward": {"tonic": 2},
		"ask": "The sorting trays are full and the first lantern hooks are already holding somebody's evening. Five Drumsparks to light the bench for the next row — old iron keeps its counsel, and mine stays kept, warm by the forge light."},
	"fen_kettle_chart": {"giver": "fen", "name": "Ink Only What Held", "kind": "bring", "target": "mist", "count": 5, "after": ["fen_pencil_margins"], "coins": 350, "xp": 570, "reward": {"potion_blue": 3},
		"ask": "The spare leaves are bound with room for every cloud that corrects me. Five Mist Drops to mix a gentle ink for the lines that held — the rest stays pencil, the kettle stays on, and the chart table glows under its lamp."},
	"kell_bench_by_the_door": {"giver": "kell", "name": "A Bench by the Listening Door", "kind": "bring", "target": "feather", "count": 5, "after": ["kell_two_readings"], "coins": 390, "xp": 610, "reward": {"tonic": 3},
		"ask": "Both readings sit on the same page, and the instruments hum along without quarrelling. Five Gale Feathers to cushion a bench by the listening door — visitors can sit a while, hear tremor or stillness, and head home by lantern light."},
	# Chimecross commons first asks, second five: hopper/ledger/reed/
	# copper/fern complete the #249 oral-history commons. Care first;
	# Chorlings choose, roads stay walked, nothing old is settled here.
	"hopper_ribbon_waystone": {"giver": "hopper", "name": "The Walk Back Is Free", "kind": "bring", "target": "feather", "count": 5, "coins": 90, "xp": 210, "reward": {"tonic": 1},
		"ask": "I charge for the hop out and never for the walk back, because a road you have walked once is yours to keep. Five Gale Feathers to tie fresh ribbons at the waystones I have stood beside, and the last one keeps its small lamp burning so nobody arrives home in the dark."},
	"ledger_ribbon_latch": {"giver": "ledger", "name": "Exactly As You Left It", "kind": "bring", "target": "bark", "count": 5, "coins": 95, "xp": 220, "reward": {"stew": 1},
		"ask": "Your pack is for the road, Bellkeeper, and your chest stays exactly as you left it, down to the ribbon on the latch. Five Rootbark to mend the chest shelves before spring, because coming home should feel like being expected, and I keep a lamp in the window for whoever promised to return."},
	"reed_quiet_sitting": {"giver": "reed-tamer", "name": "Trust, Offered Not Taken", "kind": "bring", "target": "mist", "count": 5, "coins": 85, "xp": 200, "reward": {"potion_blue": 2},
		"ask": "A Chorling will not follow a whistle it does not know, and the choosing always belongs to the Chorling. Five Mist Drops to keep the dewberry bowls fresh by the quiet sitting place, where patience helps most of all and the ones who wander off are wished well under the evening stars and warm lantern light."},
	"copper_both_things": {"giver": "market-runner", "name": "Twice Across the Square", "kind": "bring", "target": "spark", "count": 5, "coins": 80, "xp": 190, "reward": {"potion_red": 2},
		"ask": "Bramble sends me across the square twice for every note he writes, and I have memorised which neighbours need the message read aloud and which need it folded small. Five Drumsparks to keep the market braziers kind through the last run of the day, which ends at home, where supper is warm."},
	"fern_roots_stay": {"giver": "street-gardener", "name": "Mend the Wall, Keep the Roots", "kind": "bring", "target": "pith", "count": 5, "coins": 90, "xp": 210, "reward": {"stew": 2},
		"ask": "Some roots push through the wall stones, and I mend the wall and let the roots stay, because they were here first and pay their rent in shade. Five Ember Pith to warm the lane lamps while I tuck herb seedlings into the mortar gaps, and by evening the whole lane smells green and warm in the lantern light."},
	# Chimecross commons follow-ups: each opens only after that giver's
	# first ask (#288/#302). Care first; Chorlings choose; light last.
	"marigold_guest_quilts": {"giver": "marigold", "name": "Quilts for Whoever Comes", "kind": "bring", "target": "feather", "count": 5, "after": ["marigold_porch_lantern"], "coins": 110, "xp": 260, "reward": {"stew": 2},
		"ask": "The porch lantern stayed lit and the last guest found the steps, thank you. Five Gale Feathers to restuff the guest quilts — beds are free for Bellkeepers, and a warm quilt says welcome before I even reach the door."},
	"miller_sack_labels": {"giver": "miller", "name": "Every Note Read Aloud", "kind": "bring", "target": "feather", "count": 5, "after": ["miller_quiet_stones"], "coins": 120, "xp": 280, "reward": {"potion_red": 3},
		"ask": "The sack shelves are mended and the wheel still waits, oiled and patient. Five Gale Feathers for quills to copy every hopeful note before the pins fade — I read them aloud either way, and hang the lantern for the walk home."},
	"nettle_second_batch": {"giver": "nettle", "name": "The Batch That Argues Less", "kind": "bring", "target": "pith", "count": 5, "after": ["nettle_green_one"], "coins": 115, "xp": 270, "reward": {"potion_blue": 3},
		"ask": "The ladles rinsed clean and the next batch argued less, just as promised. Five Ember Pith to keep the brewhouse kettle kind — Old Puddle still says never taste the green one, and the door stays open to the warm evening."},
	"flint_quiet_tongs": {"giver": "flint", "name": "Once for Her, Once for Luck", "kind": "bring", "target": "bark", "count": 5, "after": ["flint_almost_tin"], "coins": 125, "xp": 290, "reward": {"tonic": 2},
		"ask": "The coals banked kindly and the smithy started warm, thank you. Five Rootbark for new tong handles and a hook by the door — I still sweep twice a day, once for Tansy and once for luck, and leave a lamp lit for her."},
	"sorrel_lamp_oil_list": {"giver": "sorrel", "name": "Before Winter, By Name", "kind": "bring", "target": "mist", "count": 5, "after": ["sorrel_second_ledger"], "coins": 130, "xp": 300, "reward": {"stew": 2, "tonic": 1},
		"ask": "The quills are cut and the second ledger is up to date, name by name. Five Mist Drops to rinse the lamp-oil measures — who needs oil before winter gets it first, and the shop window stays warm and bright for late shoppers."},
	"hopper_return_ribbons": {"giver": "hopper", "name": "Ribbons for the Way Back", "kind": "bring", "target": "bark", "count": 5, "after": ["hopper_ribbon_waystone"], "coins": 120, "xp": 280, "reward": {"tonic": 2},
		"ask": "The waystone ribbons flutter fresh and the walk back is still free, always. Five Rootbark to mend the little ribbon box I carry — a road you have walked once is yours to keep, and its last lamp burns so you arrive home."},
	"ledger_window_lamp": {"giver": "ledger", "name": "Expected, By Lamplight", "kind": "bring", "target": "pith", "count": 5, "after": ["ledger_ribbon_latch"], "coins": 125, "xp": 290, "reward": {"stew": 2},
		"ask": "The chest shelves are mended and every ribbon sits exactly as it was left. Five Ember Pith for the window lamp — coming home should feel like being expected, and I keep that light burning for whoever promised to return."},
	"reed_dewberry_shade": {"giver": "reed-tamer", "name": "Shade Offered, Never Required", "kind": "bring", "target": "feather", "count": 5, "after": ["reed_quiet_sitting"], "coins": 115, "xp": 270, "reward": {"potion_blue": 3},
		"ask": "The dewberry bowls stayed fresh and the quiet sitting place stayed quiet. Five Gale Feathers to soften the shade mat where guests may rest — the choosing always belongs to the Chorling, and those who wander off go wished well into the warm evening."},
	"copper_folded_notes": {"giver": "market-runner", "name": "Folded Small, Read Aloud", "kind": "bring", "target": "mist", "count": 5, "after": ["copper_both_things"], "coins": 110, "xp": 260, "reward": {"potion_red": 3},
		"ask": "The braziers stayed kind through the last run, twice across the square and home. Five Mist Drops to dampen the note satchel's lining so ink never smudges — some messages read aloud, some folded small, and supper stays warm at the end."},
	"fern_mortar_herbs": {"giver": "street-gardener", "name": "Herbs in the Mortar Gaps", "kind": "bring", "target": "mist", "count": 5, "after": ["fern_roots_stay"], "coins": 120, "xp": 280, "reward": {"stew": 3},
		"ask": "The lane lamps warmed the seedlings and the roots stayed, paying rent in shade. Five Mist Drops for the herb seedlings tucked in the mortar gaps — mend the wall, keep the roots, and by evening the lane glows green in the lantern light."},
	# Witness third asks: each opens only after that giver's second ask
	# (Inner Roads + witness rows). Claims stay unsettled; care first,
	# light last. Existing givers/materials/rewards only.
	"ilex_possible_seasons": {"giver": "ilex", "name": "A Shelf of Possible Seasons", "kind": "bring", "target": "feather", "count": 5, "after": ["ilex_press"], "coins": 240, "xp": 420, "reward": {"stew": 2},
		"ask": "The press leaves softened kindly and nothing had to be forced flat. Five Gale Feathers to cushion the seed packets on their shelf — a sealed seed is still not a promise, only a possible season, and the field hut stays warm for whoever reads beside the lamp."},
	"neri_third_sketch": {"giver": "neri", "name": "Room for a Third Sketch", "kind": "bring", "target": "pith", "count": 5, "after": ["neri_second_shelf"], "coins": 270, "xp": 500, "reward": {"potion_blue": 3},
		"ask": "The second shelf filled faster than either of us expected, sketch beside sketch. Five Ember Pith to warm the archive stove while I clear room for a third — conflicting shores can share a wall, and readers deserve a warm light to disagree by."},
	"cinder_warm_bench": {"giver": "cinder", "name": "A Bench by the Kiln", "kind": "bring", "target": "bark", "count": 5, "after": ["cinder_cooling"], "coins": 340, "xp": 590, "reward": {"stew": 2},
		"ask": "The cooling troughs did their slow work and the pots came out strong. Five Rootbark for a bench where apprentices can sit out the cooling — safe craft, disputed records, and nobody sent home past a dark yard without a lantern."},
	"lyra_margin_kept": {"giver": "lyra", "name": "The Margin, Kept Open", "kind": "bring", "target": "mist", "count": 5, "after": ["lyra_margin"], "coins": 390, "xp": 630, "reward": {"potion_blue": 3},
		"ask": "The blank margin beside both charts is still blank, and I have grown fond of it. Five Mist Drops to clean the survey lenses — the crooked light keeps its angle, the next watcher keeps their room, and the chart table glows warm at dusk."},
	"nima_bench_cushions": {"giver": "nima", "name": "Cushions for the Quiet", "kind": "bring", "target": "feather", "count": 5, "after": ["nima_second_cup"], "coins": 410, "xp": 650, "reward": {"tonic": 3},
		"ask": "The listening-post bench is mended and visitors linger longer than they planned. Five Gale Feathers for cushions — both measurements kept, neither explained away, and a soft seat waiting in the warm lamplight for whoever sits with the quiet."},
	"orra_crossing_bench": {"giver": "orra", "name": "A Bench at the Crossing", "kind": "bring", "target": "pith", "count": 5, "after": ["orra_far_bank_lantern"], "coins": 230, "xp": 430, "reward": {"stew": 2},
		"ask": "The far-bank lantern shines clear and travellers wave at it like an old friend. Five Ember Pith to warm the crossing bench brazier — folks may argue about the old crossing forever, but they can wait for the ferry warm, dry, and home-bound."},
	"hesh_gauge_shelter": {"giver": "hesh", "name": "A Roof for the Gauge", "kind": "bring", "target": "bark", "count": 5, "after": ["hesh_rain_gauge"], "coins": 250, "xp": 460, "reward": {"tonic": 2},
		"ask": "The rain gauge floats true and both tally boards still agree to disagree. Five Rootbark for a little shelter over the gauge — measure today, respect yesterday, and read the marks by lantern light before heading home."},
	"bram_shade_cloth": {"giver": "bram", "name": "Cloth for the Shade Frame", "kind": "bring", "target": "feather", "count": 5, "after": ["bram_field_shade"], "coins": 260, "xp": 480, "reward": {"potion_red": 3},
		"ask": "The sorting table shade frame is up and the resin likeness rests easy beneath it, still choosing silence. Five Gale Feathers to pad the cloth edges — salvaged things deserve gentle handling, and supper tastes better after a warm day's work."},
	"venn_workshop_shelf": {"giver": "venn", "name": "A Shelf for Spare Panes", "kind": "bring", "target": "bark", "count": 5, "after": ["venn_evening_panes"], "coins": 280, "xp": 540, "reward": {"potion_blue": 3},
		"ask": "The evening light still comes through the panes warm, doubled post and all. Five Rootbark for a shelf to hold the spares upright — flawed glass or honest glass, each pane gets its place, and the workshop lamp stays lit for visitors."},
	"kell_door_lantern": {"giver": "kell", "name": "A Lantern by the Listening Door", "kind": "bring", "target": "pith", "count": 5, "after": ["kell_bench_by_the_door"], "coins": 420, "xp": 680, "reward": {"tonic": 3},
		"ask": "Visitors found the bench by the listening door and stayed to hear both readings out. Five Ember Pith for a door lantern — tremor or stillness, nobody leaves a listening post in the dark, and the path home stays warm and lit."},
	# Chimecross commons third asks: each opens only after that giver's
	# second ask (#306). Care first; Chorlings choose; light last.
	# Existing givers/materials/rewards only; no old question settled.
	"marigold_guest_book": {"giver": "marigold", "name": "A Page for Every Guest", "kind": "bring", "target": "bark", "count": 5, "after": ["marigold_guest_quilts"], "coins": 140, "xp": 330, "reward": {"stew": 3},
		"ask": "The guest quilts are plump again and nobody has dripped on one all week, which I count as a small festival. Five Rootbark to bind a proper guest book — beds are free for Bellkeepers, and a name written kindly is a promise the porch lantern keeps until the last guest is home."},
	"miller_warm_waiting": {"giver": "miller", "name": "Warmth for the Waiting", "kind": "bring", "target": "pith", "count": 5, "after": ["miller_sack_labels"], "coins": 150, "xp": 350, "reward": {"potion_red": 3},
		"ask": "Every hopeful note is copied and read aloud, and the wheel still waits, oiled and patient. Five Ember Pith for the mill-shed brazier, so neighbours who come to check their sacks can wait warm — no wind, no water, no flour yet, but nobody goes home cold."},
	"nettle_gentle_strainers": {"giver": "nettle", "name": "Strainers for the Gentle Batch", "kind": "bring", "target": "feather", "count": 5, "after": ["nettle_second_batch"], "coins": 145, "xp": 340, "reward": {"potion_blue": 3},
		"ask": "The kettle stayed kind and the batch argued less, and I still have not tasted the green one again, whatever Old Puddle tells people. Five Gale Feathers to line the strainers soft — a gentle pour, a clear brew, and the brewhouse door open to the warm evening."},
	"flint_quench_bucket": {"giver": "flint", "name": "The Quench Bucket, Kept Clear", "kind": "bring", "target": "mist", "count": 5, "after": ["flint_quiet_tongs"], "coins": 155, "xp": 360, "reward": {"tonic": 3},
		"ask": "The new tong handles fit like they grew there, and the hook by the door holds Tansy's apron. Five Mist Drops to top up the quench bucket clear and cold — I still sweep twice a day, once for her and once for luck, and bank the coals so the smithy starts warm."},
	"sorrel_oil_shelf": {"giver": "sorrel", "name": "Oil, Shelved by Name", "kind": "bring", "target": "bark", "count": 5, "after": ["sorrel_lamp_oil_list"], "coins": 160, "xp": 370, "reward": {"stew": 2, "tonic": 2},
		"ask": "The lamp-oil measures rinsed clean and the second ledger says who needs oil before winter, name by name. Five Rootbark for a shelf where each flask waits with its name tied on — remembering is free, and the shop window stays warm and bright for late shoppers."},
	"hopper_clear_glass": {"giver": "hopper", "name": "Clear Glass at Every Stone", "kind": "bring", "target": "mist", "count": 5, "after": ["hopper_return_ribbons"], "coins": 150, "xp": 350, "reward": {"tonic": 3},
		"ask": "The ribbon box mended and the way back is still free, always — I checked twice, out of habit. Five Mist Drops to wash the little waystone lamp glasses clear, so every stone I have stood beside can greet the next traveller with a clean, warm light."},
	"ledger_fair_hand": {"giver": "ledger", "name": "Receipts in a Fair Hand", "kind": "bring", "target": "feather", "count": 5, "after": ["ledger_window_lamp"], "coins": 155, "xp": 360, "reward": {"stew": 3},
		"ask": "The window lamp burned steady and two travellers came home to chests exactly as they left them, ribbons and all. Five Gale Feathers for quills, so every receipt is written in a fair hand — coming home should feel like being expected, by lamplight."},
	"reed_warm_stone": {"giver": "reed-tamer", "name": "A Warm Stone, Offered", "kind": "bring", "target": "pith", "count": 5, "after": ["reed_dewberry_shade"], "coins": 145, "xp": 340, "reward": {"potion_blue": 3},
		"ask": "The shade mat stayed soft and the quiet sitting place stayed quiet, and one shy visitor napped there of their own choosing. Five Ember Pith to warm the flat stones at its edge — an offer, never a requirement, and those who wander off go wished well into the warm evening."},
	"copper_message_board": {"giver": "market-runner", "name": "Both Things, Written Once", "kind": "bring", "target": "bark", "count": 5, "after": ["copper_folded_notes"], "coins": 140, "xp": 330, "reward": {"potion_red": 3},
		"ask": "No ink smudged all week, folded small or read aloud, and I only crossed the square twice on Tuesday. Five Rootbark for a message board by Bramble's stall, so both things can be written once — and the last run of the day still ends at home, where supper is warm."},
	"fern_feather_mulch": {"giver": "street-gardener", "name": "Feather Mulch for Young Herbs", "kind": "bring", "target": "feather", "count": 5, "after": ["fern_mortar_herbs"], "coins": 150, "xp": 350, "reward": {"stew": 3},
		"ask": "The mortar herbs took hold and the roots stayed, paying rent in shade over the whole lane. Five Gale Feathers to mulch the youngest seedlings against the cold nights — mend the wall, keep the roots, and by evening the lane glows green in the lantern light."},
	# Chapter I third asks: the Chimecross core (tansy/puddle/barley/
	# bramble) and the guardian-road keepers (morel/wick/frost/cog) were
	# the last Ch I-area givers with only two asks while the commons and
	# witnesses have three. Each opens only after that giver's second
	# ask. Existing givers/materials/rewards only; no new quest fields
	# (no save-format change); no old question settled; Chorlings free.
	"tansy_listening_bench": {"giver": "tansy", "name": "A Bench for Listening", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_quench"], "coins": 80, "xp": 250, "reward": {"tonic": 2},
		"ask": "The quench took gentle and the new casting rings true, so hear the third lesson: five Rootbark for a listening bench outside the forge, where apprentices learn a bell by ear before they ever lift a hammer. Bells remember rough hands — and kind ones, and the bench will sit warm in the forge light."},
	"puddle_third_cup": {"giver": "puddle", "name": "The Third Cup", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_second_pot"], "coins": 90, "xp": 260, "reward": {"potion_blue": 3},
		"ask": "The second pot is still telling stories, and the chipped cup by the cauldron has had company every night this week. Five Gale Feathers to line a basket for spare cups — a brew judged by its bubbles deserves guests to judge it kindly, and the last ladleful still walks somebody home by lantern light."},
	"barley_ladder_rungs": {"giver": "barley", "name": "Rungs for the Orchard Ladder", "kind": "bring", "target": "mist", "count": 5, "after": ["barley_fence"], "coins": 120, "xp": 290, "reward": {"potion_red": 3},
		"ask": "The mended rails are holding and the boughs rest easier, bless you. Five Mist Drops to wash the ladder rungs clean before pruning — a keeper climbs careful, leaves one hollow branch for whoever naps there at noon, and comes down to supper while the orchard still holds the warm light."},
	"bramble_parcel_lantern": {"giver": "bramble", "name": "A Lantern over the Parcels", "kind": "bring", "target": "pith", "count": 5, "after": ["bramble_second_shelf"], "coins": 120, "xp": 250, "reward": {"stew": 3},
		"ask": "The second shelf filled with travellers' parcels and lost gloves, every one of them claimed but the gloves, which are becoming a collection. Five Ember Pith for a lantern over that shelf, so late arrivals can find their names in the warm light and feel a little like home."},
	# Chapter I fourth asks (wave 06:30): the Chimecross core each
	# opens a fourth ask after their third, carrying the bench, the
	# spare cups, the hollow branch and the glove collection one
	# neighbourly step further. Existing givers/materials/rewards
	# only; no new quest fields (no save-format change); no old
	# question settled; Chorlings free; every ask ends on light.
	"tansy_bench_cushions": {"giver": "tansy", "name": "Cushions for the Listening Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_listening_bench"], "coins": 100, "xp": 300, "reward": {"tonic": 3},
		"ask": "The listening bench has heard three apprentices this week, and every one of them sat longer than the lesson asked. Five Gale Feathers to cushion it, so the next pair of rough hands can settle in and learn patience before the hammer — bells remember kind ones, and a soft seat in the forge light teaches faster than a scolding."},
	"puddle_fourth_chair": {"giver": "puddle", "name": "A Fourth Chair by the Cauldron", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_third_cup"], "coins": 110, "xp": 310, "reward": {"potion_blue": 3},
		"ask": "The spare cups are lined and ready, and the chipped cup has not sat alone all week — so now the cauldron wants a fourth chair. Five Rootbark to build it sturdy, for whoever the road brings in next; a brew judged by its bubbles deserves company, and nobody should have to stand while the last ladleful walks them home by lantern light."},
	"barley_hollow_lantern": {"giver": "barley", "name": "A Lantern for the Hollow Branch", "kind": "bring", "target": "pith", "count": 5, "after": ["barley_ladder_rungs"], "coins": 140, "xp": 340, "reward": {"potion_red": 3},
		"ask": "The ladder rungs are clean and the pruning is done, bless you — all but the hollow branch I leave for whoever naps there at noon. Five Ember Pith for a small lantern hung beneath it, so the napper wakes gentle and finds the path down; a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_gloves_claimed": {"giver": "bramble", "name": "The Gloves, Claimed at Last", "kind": "bring", "target": "mist", "count": 5, "after": ["bramble_parcel_lantern"], "coins": 140, "xp": 300, "reward": {"stew": 3},
		"ask": "Under the parcel lantern, the lost gloves finally got claimed — a traveller came back for them, laughed at the collection, and left a spare pair for the next cold hands. Five Mist Drops to wash the whole shelf of them soft, so late arrivals find warm gloves waiting beside their names and feel a little like home."},
	"morel_glowcap_bed": {"giver": "morel", "name": "A Bed for the Glowcaps", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_rain_caps"], "coins": 170, "xp": 370, "reward": {"tonic": 3},
		"ask": "The steeped batch went down gentle and the caps glow brighter after rain, as they do. Five Gale Feathers to mulch a soft bed at the roots' edge — gatherers take what is offered, never all of it, and the path back stays marked by that small green glow."},
	"wick_lantern_bench": {"giver": "wick", "name": "A Bench at the Fog's Edge", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_lamps"], "coins": 140, "xp": 430, "reward": {"potion_blue": 3},
		"ask": "The fog lamps are trimmed and holding through the damp nights. Five Rootbark for a bench at the fog's edge, with spare wicks in a dry box beneath — keep to the lanterns, rest when you need to, and the light will see you home."},
	"frost_doorstep_windbreak": {"giver": "frost", "name": "A Windbreak for the Doorstep", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_snow_lantern"], "coins": 150, "xp": 510, "reward": {"tonic": 3},
		"ask": "The door lantern burns steady and the snow still keeps its own counsel, which is its right. Five Gale Feathers to pad a windbreak by the doorstep — travellers may listen to what I listen to, or hear nothing at all, and still step in out of the wind to a warm hearth."},
	"cog_jar_crate": {"giver": "cog", "name": "A Crate for the Storm Jars", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_storm_jars"], "coins": 330, "xp": 580, "reward": {"tonic": 3},
		"ask": "The storm jars are jarred careful and the bench glows through every blow. Five Rootbark for a padded crate to carry them down to the village when the road is dark — free power is best shared warm, and nobody should walk the crown road home without a light."},
	# Ch I commons + witness fourth asks (wave 08:30): commons and
	# witnesses each had three asks while the Chimecross core had
	# four; each fourth opens only after that giver's third. Ashen/
	# fen remain at two (third ask still owed, not skipped here).
	# Existing givers/materials/rewards only; no new quest fields
	# (no save-format change); no old question settled; Chorlings
	# choose freely; every ask ends on light/home/warm.
	"marigold_second_guest_book": {"giver": "marigold", "name": "A Second Guest Book", "kind": "bring", "target": "feather", "count": 5, "after": ["marigold_guest_book"], "coins": 170, "xp": 380, "reward": {"stew": 3},
		"ask": "The guest book filled faster than the quilts wore thin, name after kind name. Five Gale Feathers to pad a second book's cover soft, so late signatures rest easy — beds are free for Bellkeepers, and the porch lantern keeps its promise until the last guest is home."},
	"miller_note_shelf": {"giver": "miller", "name": "A Shelf for the Notes", "kind": "bring", "target": "bark", "count": 5, "after": ["miller_warm_waiting"], "coins": 180, "xp": 390, "reward": {"potion_red": 3},
		"ask": "Neighbours waited warm by the brazier and read their own notes back to me, laughing. Five Rootbark for a shelf where copied notes can wait beside their sacks — no wind, no water, no flour yet, but every hope is kept dry and the lantern hangs ready for the walk home."},
	"nettle_clear_ladle": {"giver": "nettle", "name": "A Ladle That Pours Clear", "kind": "bring", "target": "spark", "count": 5, "after": ["nettle_gentle_strainers"], "coins": 175, "xp": 380, "reward": {"potion_blue": 3},
		"ask": "The gentle batch poured clear and nobody argued with it, least of all me. Five Drumsparks to warm the ladle rack so the next pour starts kind — Old Puddle still warns about the green one, and the brewhouse door stays open to the warm evening."},
	"flint_apron_hook": {"giver": "flint", "name": "A Hook for Every Apron", "kind": "bring", "target": "pith", "count": 5, "after": ["flint_quench_bucket"], "coins": 185, "xp": 400, "reward": {"tonic": 3},
		"ask": "The quench bucket stayed clear and Tansy's apron found its hook every night. Five Ember Pith to warm a row of hooks for visiting apprentices — I still sweep twice a day, once for her and once for luck, and leave a lamp lit for whoever comes home late."},
	"sorrel_name_tags": {"giver": "sorrel", "name": "Names Tied On With Care", "kind": "bring", "target": "mist", "count": 5, "after": ["sorrel_oil_shelf"], "coins": 190, "xp": 410, "reward": {"stew": 2, "tonic": 2},
		"ask": "Every oil flask sits shelved by name and nobody has gone without before winter. Five Mist Drops to rinse the little name tags clean for the next round — remembering is free, and the shop window stays warm and bright for late shoppers."},
	"hopper_ribbon_knots": {"giver": "hopper", "name": "Knots That Hold in Weather", "kind": "bring", "target": "feather", "count": 5, "after": ["hopper_clear_glass"], "coins": 180, "xp": 390, "reward": {"tonic": 3},
		"ask": "The waystone lamp glasses shine clear and the way back is still free, always. Five Gale Feathers to pad the ribbon knots against rough weather, so each stone I have stood beside keeps greeting travellers with a clean, warm light."},
	"ledger_return_shelf": {"giver": "ledger", "name": "A Shelf for Returns", "kind": "bring", "target": "bark", "count": 5, "after": ["ledger_fair_hand"], "coins": 185, "xp": 400, "reward": {"stew": 3},
		"ask": "Receipts went out in a fair hand and two more chests came home exactly as they were left. Five Rootbark for a returns shelf by the window, ribbons and all — coming home should feel like being expected, by lamplight."},
	"reed_shade_mat": {"giver": "reed-tamer", "name": "The Mat, Mended Soft", "kind": "bring", "target": "mist", "count": 5, "after": ["reed_warm_stone"], "coins": 175, "xp": 380, "reward": {"potion_blue": 3},
		"ask": "The warm stones were offered and taken up by choice, and the quiet sitting place stayed quiet. Five Mist Drops to rinse the shade mat fresh for the next shy visitor — the choosing always belongs to the Chorling, and those who wander off go wished well into the warm evening."},
	"copper_board_lantern": {"giver": "market-runner", "name": "A Lantern over the Board", "kind": "bring", "target": "spark", "count": 5, "after": ["copper_message_board"], "coins": 170, "xp": 370, "reward": {"potion_red": 3},
		"ask": "Both things got written once on the message board, folded small or read aloud as each neighbour prefers. Five Drumsparks for a lantern over that board, so the last run of the day can read clear and still end at home, where supper is warm."},
	"fern_lane_bench": {"giver": "street-gardener", "name": "A Bench in the Green Lane", "kind": "bring", "target": "pith", "count": 5, "after": ["fern_feather_mulch"], "coins": 180, "xp": 390, "reward": {"stew": 3},
		"ask": "The feather mulch kept the youngest herbs through the cold nights and the roots stayed, paying rent in shade. Five Ember Pith to warm a small bench in the lane, where passers-by can sit among the mortar herbs and watch the lane glow green in the lantern light."},
	"ilex_packet_ribbons": {"giver": "ilex", "name": "Ribbons for Possible Seasons", "kind": "bring", "target": "bark", "count": 5, "after": ["ilex_possible_seasons"], "coins": 270, "xp": 480, "reward": {"stew": 3},
		"ask": "The seed packets rest cushioned on their shelf, each one still only a possible season. Five Rootbark to carve little ribbon toggles for their labels, so nothing is sealed tighter than it must be — evidence keeps best unforced, and the field hut stays warm beside the lamp."},
	"neri_fourth_wall": {"giver": "neri", "name": "A Wall That Holds Disagreement", "kind": "bring", "target": "feather", "count": 5, "after": ["neri_third_sketch"], "coins": 300, "xp": 560, "reward": {"potion_blue": 3},
		"ask": "Room for a third sketch became room for a fourth, and the shores still disagree politely. Five Gale Feathers to cushion the frames where they hang side by side — conflicting charts can share a wall, and readers deserve a warm light to disagree by."},
	"cinder_apprentice_cups": {"giver": "cinder", "name": "Cups for the Cooling Watch", "kind": "bring", "target": "pith", "count": 5, "after": ["cinder_warm_bench"], "coins": 370, "xp": 650, "reward": {"stew": 3},
		"ask": "Apprentices sat out the cooling on the new bench and the pots came out strong. Five Ember Pith to keep their tea warm through the next slow watch — safe craft, disputed records, and nobody sent home past a dark yard without a lantern."},
	"lyra_watcher_chair": {"giver": "lyra", "name": "A Chair for the Next Watcher", "kind": "bring", "target": "spark", "count": 5, "after": ["lyra_margin_kept"], "coins": 420, "xp": 690, "reward": {"potion_blue": 3},
		"ask": "The margin beside both charts is still blank and still fondly kept. Five Drumsparks to light a small lamp over a chair for the next watcher — the crooked light keeps its angle, the room to disagree stays open, and the chart table glows warm at dusk."},
	"nima_quiet_kettle": {"giver": "nima", "name": "A Kettle for the Quiet", "kind": "bring", "target": "mist", "count": 5, "after": ["nima_bench_cushions"], "coins": 440, "xp": 710, "reward": {"tonic": 3},
		"ask": "Visitors linger on the cushioned bench longer than they planned, listening to whatever the quiet offers. Five Mist Drops to keep the kettle filled beside them — both measurements kept, neither explained away, and a warm cup waiting in the lamplight."},
	"orra_waiting_lantern": {"giver": "orra", "name": "A Lantern for Waiting", "kind": "bring", "target": "bark", "count": 5, "after": ["orra_crossing_bench"], "coins": 260, "xp": 490, "reward": {"stew": 3},
		"ask": "Travellers wait warm at the crossing bench and wave at the far-bank lantern like an old friend. Five Rootbark to mend the bench's weather hood — folks may argue about the old crossing forever, but they can wait dry, warm, and home-bound."},
	"hesh_marking_stones": {"giver": "hesh", "name": "Stones for Both Marks", "kind": "bring", "target": "feather", "count": 5, "after": ["hesh_gauge_shelter"], "coins": 280, "xp": 520, "reward": {"tonic": 3},
		"ask": "The gauge shelter kept the rain off and both tally boards still agree to disagree. Five Gale Feathers to pad the marking-stone box, so each season's mark is stored gently — measure today, respect yesterday, and read the marks by lantern light before heading home."},
	"bram_gentle_gloves": {"giver": "bram", "name": "Gloves for Gentle Handling", "kind": "bring", "target": "mist", "count": 5, "after": ["bram_shade_cloth"], "coins": 290, "xp": 540, "reward": {"potion_red": 3},
		"ask": "The shade cloth edges stayed soft and the resin likeness rests easy beneath it, still choosing silence. Five Mist Drops to rinse a pair of sorting gloves clean — salvaged things deserve gentle handling, and supper tastes better after a warm day's work."},
	"venn_pane_cradles": {"giver": "venn", "name": "Cradles for Spare Panes", "kind": "bring", "target": "pith", "count": 5, "after": ["venn_workshop_shelf"], "coins": 310, "xp": 600, "reward": {"potion_blue": 3},
		"ask": "Spare panes stand upright on their shelf, doubled post and all, each in its place. Five Ember Pith to warm the workshop while I pad their cradles — flawed glass or honest glass, the evening light comes through warm for whoever stops to look."},
	"kell_listening_kettle": {"giver": "kell", "name": "A Kettle by the Listening Door", "kind": "bring", "target": "spark", "count": 5, "after": ["kell_door_lantern"], "coins": 450, "xp": 740, "reward": {"tonic": 3},
		"ask": "The door lantern brought visitors in to hear both readings out, bench and all. Five Drumsparks to keep a kettle warm beside that bench — tremor or stillness, nobody leaves a listening post in the dark, and the path home stays warm and lit."},
	# Ch I ashen/fen third + fourth asks (wave 26): the two
	# witness givers left at two asks since the commons/witness
	# fourth round now reach four, level with kell and the other
	# witnesses. Each opens only after that giver's previous ask;
	# existing materials/rewards only, no new quest fields, no
	# old question settled, every ask ends on light/home/warm.
	"ashen_spoon_rest_row": {"giver": "ashen", "name": "Spoon Rests for the Neighbours", "kind": "bring", "target": "mist", "count": 5, "after": ["ashen_hook_row"], "coins": 320, "xp": 580, "reward": {"stew": 3},
		"ask": "The lantern hooks hold somebody's evening in every house on the row now, so the scrap can rest a while. Five Mist Drops to rinse the sorting trays clean before the spoon rests go out — whatever hands held this iron first, it can brighten a supper table now, warm by the forge light."},
	"fen_margin_lantern": {"giver": "fen", "name": "A Lantern for the Margins", "kind": "bring", "target": "pith", "count": 5, "after": ["fen_kettle_chart"], "coins": 380, "xp": 640, "reward": {"potion_blue": 3},
		"ask": "The lines that held are inked gentle and the rest stays pencil, room for every cloud. Five Ember Pith for a small lantern over the chart table margins — if the sky corrects me after dark, I would rather see the correction kindly, with the kettle on and the lamp lit for home."},
	"ashen_warm_tray_row": {"giver": "ashen", "name": "Warm Trays by the Forge Door", "kind": "bring", "target": "pith", "count": 5, "after": ["ashen_spoon_rest_row"], "coins": 350, "xp": 650, "reward": {"tonic": 3},
		"ask": "The spoon rests went out to every supper table on the row, and nobody asked the iron where it had been. Five Ember Pith to warm a tray by the forge door for travellers' cold hands — old iron keeps its counsel, and whoever stops here leaves warmer than they arrived, by lamplight."},
	"fen_cloud_margin_book": {"giver": "fen", "name": "A Book of Clouds That Corrected Me", "kind": "bring", "target": "spark", "count": 5, "after": ["fen_margin_lantern"], "coins": 410, "xp": 710, "reward": {"potion_blue": 3},
		"ask": "The margin lantern showed me three corrections in one evening, each one kind. Five Drumsparks to bind a small book of clouds that corrected me, pencil first and ink only where it held — a chart that admits its weather is a warmer companion, and the kettle by the table stays on until home."},
	# Chapter I core fifth + guardian-road keepers fourth/fifth asks
	# (wave 27): the Chimecross core (tansy/puddle/barley/bramble)
	# each give a fifth ask after their fourth; the guardian-road
	# keepers (morel/wick/frost/cog) were one round behind at three,
	# so each gives a fourth and then a fifth, level with the core.
	# Existing givers/materials/rewards only; no new quest fields
	# (no save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_bench_lantern": {"giver": "tansy", "name": "A Lantern for the Listening Bench", "kind": "bring", "target": "pith", "count": 5, "after": ["tansy_bench_cushions"], "coins": 120, "xp": 350, "reward": {"tonic": 3},
		"ask": "The cushioned bench has settled three pairs of rough hands this week, and every one of them learned patience before the hammer. Five Ember Pith for a small lantern at the bench's end, so evening apprentices can listen by a kind light — bells remember kind hands, and the forge light will keep them company home."},
	"puddle_fifth_cup_shelf": {"giver": "puddle", "name": "A Shelf for the Spare Cups", "kind": "bring", "target": "mist", "count": 5, "after": ["puddle_fourth_chair"], "coins": 130, "xp": 360, "reward": {"potion_blue": 3},
		"ask": "The fourth chair has not sat empty since it was built, and the chipped cup has more company than it can gossip with. Five Mist Drops to rinse a little shelf for the spare cups, so every guest finds one clean and waiting — a brew judged by its bubbles deserves a warm welcome, and the last ladleful still walks somebody home by lantern light."},
	"barley_orchard_gate_lantern": {"giver": "barley", "name": "A Lantern at the Orchard Gate", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_hollow_lantern"], "coins": 160, "xp": 390, "reward": {"potion_red": 3},
		"ask": "The hollow-branch lantern wakes the noon napper gentle, bless you, and the path down is found easy every time. Five Gale Feathers to line a weather hood for a gate lantern, so late pickers find the orchard gate in the dusk — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_spare_glove_lantern": {"giver": "bramble", "name": "Gloves by Lamplight", "kind": "bring", "target": "spark", "count": 5, "after": ["bramble_gloves_claimed"], "coins": 160, "xp": 350, "reward": {"stew": 3},
		"ask": "The washed spare gloves have warmed two travellers already, and the shelf looks like it was always meant to hold kindness. Five Drumsparks to keep a small lantern glowing over that shelf through the cold evenings, so late arrivals find warm gloves beside their names and feel a little like home."},
	"morel_glowcap_path_stones": {"giver": "morel", "name": "Stones Along the Glowcap Path", "kind": "bring", "target": "pith", "count": 5, "after": ["morel_glowcap_bed"], "coins": 190, "xp": 420, "reward": {"tonic": 3},
		"ask": "The mulched bed glows soft at the roots' edge and gatherers still take only what is offered, never all of it. Five Ember Pith to warm the flat stones along the glowcap path, so evening gatherers can kneel dry and unhurried — the path back stays marked by that small green glow, all the way home."},
	"wick_spare_wick_lantern": {"giver": "wick", "name": "A Lantern for the Spare Wicks", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_lantern_bench"], "coins": 160, "xp": 480, "reward": {"potion_blue": 3},
		"ask": "The bench at the fog's edge has rested more travellers than I can count, and the dry box still holds spare wicks. Five Gale Feathers to line that box soft against the damp, so the next wick lights first try — keep to the lanterns, rest when you need to, and the light will see you home."},
	"frost_doorstep_bench": {"giver": "frost", "name": "A Bench Inside the Windbreak", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_doorstep_windbreak"], "coins": 170, "xp": 560, "reward": {"tonic": 3},
		"ask": "The padded windbreak has taken the bite out of the doorstep, and the snow still keeps its own counsel, which is its right. Five Rootbark for a small bench just inside it, so travellers can sit to shake the snow from their boots — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_village_lantern_round": {"giver": "cog", "name": "Lanterns for the Village Round", "kind": "bring", "target": "mist", "count": 5, "after": ["cog_jar_crate"], "coins": 350, "xp": 630, "reward": {"tonic": 3},
		"ask": "The padded crate carried storm jars down to the village and not one of them so much as chimed. Five Mist Drops to wash the jar glass clear for the next round, so every borrowed light goes out bright — free power is best shared warm, and nobody should walk the crown road home without a light."},
	"morel_hearth_steep_shelf": {"giver": "morel", "name": "A Shelf by the Hearth", "kind": "bring", "target": "spark", "count": 5, "after": ["morel_glowcap_path_stones"], "coins": 210, "xp": 470, "reward": {"tonic": 3},
		"ask": "The warm path stones have kept evening gatherers dry, and the caps still glow brighter after rain, as they do. Five Drumsparks to light a small shelf by my hearth where the steeping jars can rest in view — a remedy goes down easier beside a warm hearth, and the glow will mark the path home."},
	"wick_fog_bell_rope": {"giver": "wick", "name": "A Rope for the Fog Bell", "kind": "bring", "target": "spark", "count": 5, "after": ["wick_spare_wick_lantern"], "coins": 180, "xp": 530, "reward": {"potion_blue": 3},
		"ask": "The spare wicks light first try now, dry and soft in their lined box. Five Drumsparks to warm the fog-bell housing on the darkest nights, so its small voice carries kindly through the damp — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_hearth_kettle": {"giver": "frost", "name": "A Kettle for Whoever Climbs", "kind": "bring", "target": "mist", "count": 5, "after": ["frost_doorstep_bench"], "coins": 190, "xp": 610, "reward": {"tonic": 3},
		"ask": "The doorstep bench has shaken snow from a dozen pairs of boots, and nobody was asked what they heard on the mountain. Five Mist Drops to keep a kettle filled just inside the door, so whoever climbs up finds tea before questions — the snow keeps its counsel, and the hearth stays warm for every traveller home."},
	"cog_bench_lantern_stand": {"giver": "cog", "name": "A Stand for the Bench Lantern", "kind": "bring", "target": "feather", "count": 5, "after": ["cog_village_lantern_round"], "coins": 370, "xp": 680, "reward": {"tonic": 3},
		"ask": "The village round went out bright and every jar came home washed and whole. Five Gale Feathers to pad a stand for the bench lantern, so it sits steady while I tinker through the next storm — free power is best shared warm, and a steady light makes for careful hands and a safe walk home."},
	# Chapter I core + guardian-road keepers sixth asks (wave 30):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give a sixth ask after
	# their fifth, carrying the bench, the cups, the gate lantern,
	# the spare gloves, the hearth shelf, the fog bell, the kettle
	# and the lantern stand one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_bench_brazier": {"giver": "tansy", "name": "A Brazier by the Listening Bench", "kind": "bring", "target": "spark", "count": 5, "after": ["tansy_bench_lantern"], "coins": 140, "xp": 400, "reward": {"tonic": 3},
		"ask": "The bench lantern has lit three evening lessons, and cold fingers still hurry the listening. Five Drumsparks for a small brazier at the bench's foot, so apprentices can warm their hands between bells — bells remember kind hands, and warm ones learn patience before the hammer, then walk home by forge light."},
	"puddle_cauldron_edge": {"giver": "puddle", "name": "Warmth for the Cauldron's Edge", "kind": "bring", "target": "spark", "count": 5, "after": ["puddle_fifth_cup_shelf"], "coins": 150, "xp": 410, "reward": {"potion_blue": 3},
		"ask": "The spare-cup shelf is rinsed and ready, and guests now linger past the last ladleful. Five Drumsparks to warm the cauldron's broad edge, so elbows resting there stay comfortable while stories finish — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_lantern_kindling": {"giver": "barley", "name": "Kindling for the Gate Lantern", "kind": "bring", "target": "spark", "count": 5, "after": ["barley_orchard_gate_lantern"], "coins": 180, "xp": 440, "reward": {"potion_red": 3},
		"ask": "The gate lantern's weather hood has kept the dusk pickers finding their way, bless you. Five Drumsparks to kindle it quick on the coldest evenings, so no picker waits in the dark for a slow flame — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_lining": {"giver": "bramble", "name": "Feather Lining for Spare Gloves", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_spare_glove_lantern"], "coins": 180, "xp": 400, "reward": {"stew": 3},
		"ask": "The shelf lantern has warmed the spare gloves' corner all week, and two more travellers found their names. Five Gale Feathers to line the thinnest pair soft, so the next cold hands are warm before the road asks anything of them — late arrivals should find kindness waiting and feel a little like home."},
	"morel_hearth_shelf_rail": {"giver": "morel", "name": "A Rail for the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_steep_shelf"], "coins": 230, "xp": 520, "reward": {"tonic": 3},
		"ask": "The steeping jars rest in view on their hearth shelf, and the caps still glow brighter after rain, as they do. Five Rootbark for a low rail along the shelf's edge, so no jar rolls when the door sighs shut — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_glass": {"giver": "wick", "name": "Clear Glass for the Fog Bell", "kind": "bring", "target": "mist", "count": 5, "after": ["wick_fog_bell_rope"], "coins": 200, "xp": 580, "reward": {"potion_blue": 3},
		"ask": "The fog bell's housing stayed warm through the darkest nights and its small voice carried kindly. Five Mist Drops to wash the lamp glass beside it clear, so bell and light agree about where the path runs — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_lamp": {"giver": "frost", "name": "A Lamp Beside the Kettle", "kind": "bring", "target": "spark", "count": 5, "after": ["frost_hearth_kettle"], "coins": 210, "xp": 660, "reward": {"tonic": 3},
		"ask": "The kettle inside the door has met a dozen climbers with tea before questions, and the snow still keeps its own counsel. Five Drumsparks for a small lamp beside it, so pouring never happens by guesswork in the dark — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_warmth": {"giver": "cog", "name": "Warmth Under the Lantern Stand", "kind": "bring", "target": "pith", "count": 5, "after": ["cog_bench_lantern_stand"], "coins": 390, "xp": 730, "reward": {"tonic": 3},
		"ask": "The padded stand has kept the bench lantern steady through two storms of tinkering, not one wobble. Five Ember Pith to warm the bench boards beneath it, so cold fingers stay careful on small screws — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers seventh asks (wave 33):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give a seventh ask after
	# their sixth, carrying the brazier, the cauldron, the gate
	# lantern, the spare gloves, the hearth shelf, the fog bell,
	# the kettle and the lantern stand one neighbourly step
	# further. Existing givers/materials/rewards only; no new
	# quest fields (no save-format change); no old question
	# settled; Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stools": {"giver": "tansy", "name": "Stools Around the Listening Brazier", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_bench_brazier"], "coins": 160, "xp": 450, "reward": {"tonic": 3},
		"ask": "The brazier has warmed more hands than I can count, and apprentices now linger to listen a second time. Five Rootbark for low stools around it, so nobody has to choose between warm fingers and a seat — bells remember kind hands, and kind hands learn patience before the hammer, then walk home by forge light."},
	"puddle_cauldron_rinse_basin": {"giver": "puddle", "name": "A Rinse Basin by the Cauldron", "kind": "bring", "target": "mist", "count": 5, "after": ["puddle_cauldron_edge"], "coins": 170, "xp": 460, "reward": {"potion_blue": 3},
		"ask": "Elbows rest easy on the cauldron edge now, and the stories run longer than the ladlefuls. Five Mist Drops to fill a rinse basin beside it, so cups come back clean without breaking the tale — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_lantern_step": {"giver": "barley", "name": "A Step Below the Gate Lantern", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_lantern_kindling"], "coins": 200, "xp": 490, "reward": {"potion_red": 3},
		"ask": "The gate lantern kindles quick on the coldest evenings, and pickers find the latch without fumbling. Five Rootbark for a broad step below it, so muddy boots pause before the orchard rows — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_wash_basin": {"giver": "bramble", "name": "A Wash Basin for the Glove Shelf", "kind": "bring", "target": "mist", "count": 5, "after": ["bramble_glove_lining"], "coins": 200, "xp": 450, "reward": {"stew": 3},
		"ask": "The lined gloves came back folded once, with thanks tucked in the cuff, which I count a small festival. Five Mist Drops for a wash basin under the shelf, so returned gloves are rinsed before the next cold hands need them — late arrivals should find kindness waiting, warm and a little like home."},
	"morel_hearth_shelf_padding": {"giver": "morel", "name": "Padding for the Hearth Shelf Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_rail"], "coins": 250, "xp": 570, "reward": {"tonic": 3},
		"ask": "No jar has rolled since the rail went up, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad the rail where the jars lean, so glass rests soft through the winter — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_cloth_box": {"giver": "wick", "name": "A Soft Cloth Box by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_glass"], "coins": 220, "xp": 630, "reward": {"potion_blue": 3},
		"ask": "Bell and lamp agree about where the path runs now, clear glass and all, and walkers come in unhurried. Five Gale Feathers to line a cloth box beside them, so the wiping cloths stay dry and ready — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_wood_box": {"giver": "frost", "name": "A Wood Box Beside the Kettle Lamp", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_lamp"], "coins": 230, "xp": 710, "reward": {"tonic": 3},
		"ask": "The kettle lamp has poured a dozen teas without a guess or a spill, and the snow still keeps its own counsel. Five Rootbark for a wood box beside it, so the fire never waits on a trip into the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_second_lamp": {"giver": "cog", "name": "A Second Lamp for the Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_warmth"], "coins": 410, "xp": 780, "reward": {"tonic": 3},
		"ask": "Warm boards, steady stand, careful fingers — the bench has never been kinder through a storm. Five Drumsparks to kindle a second small lamp on the stand, so visitors can watch the tinkering without crowding the light — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers eighth asks (wave 40):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give an eighth ask after
	# their seventh, carrying the brazier stools, the cauldron
	# basin, the gate-lantern step, the glove shelf, the hearth
	# shelf, the fog bell, the kettle and the lantern stand one
	# neighbourly step further. Existing givers/materials/rewards
	# only; no new quest fields (no save-format change); no old
	# question settled; Chorlings free; every ask ends on
	# light/home/warm.
	"tansy_brazier_stool_cushions": {"giver": "tansy", "name": "Cushions for the Brazier Stools", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stools"], "coins": 180, "xp": 500, "reward": {"tonic": 3},
		"ask": "The low stools around the brazier fill up every evening now, and apprentices linger to listen a second time. Five Gale Feathers to cushion them soft, so warm fingers and a kind seat come together — bells remember kind hands, and kind hands learn patience before the hammer, then walk home by forge light."},
	"puddle_cauldron_cup_hooks": {"giver": "puddle", "name": "Cup Hooks Above the Rinse Basin", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_rinse_basin"], "coins": 190, "xp": 510, "reward": {"potion_blue": 3},
		"ask": "Cups come back clean from the rinse basin now, and the stories still run longer than the ladlefuls. Five Rootbark for a row of cup hooks above it, so every rinsed cup has a home of its own — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_lantern_bench": {"giver": "barley", "name": "A Warm Bench by the Gate Lantern", "kind": "bring", "target": "pith", "count": 5, "after": ["barley_gate_lantern_step"], "coins": 220, "xp": 540, "reward": {"potion_red": 3},
		"ask": "Muddy boots pause on the broad step below the gate lantern, and pickers rest a moment before the rows. Five Ember Pith to warm a small bench beside it, so that pause is a kind one even in frost — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_drying_rack": {"giver": "bramble", "name": "A Drying Rack for the Glove Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_wash_basin"], "coins": 220, "xp": 500, "reward": {"stew": 3},
		"ask": "Returned gloves are rinsed in the wash basin now, folded once with thanks tucked in the cuff. Five Rootbark for a drying rack above the shelf, so each pair dries warm before the next cold hands need them — late arrivals should find kindness waiting, warm and a little like home."},
	"morel_hearth_shelf_lamp": {"giver": "morel", "name": "A Small Lamp for the Hearth Shelf", "kind": "bring", "target": "spark", "count": 5, "after": ["morel_hearth_shelf_padding"], "coins": 270, "xp": 620, "reward": {"tonic": 3},
		"ask": "The padded rail holds every jar soft through the winter, and the steeping caps still glow brighter after rain, as they do. Five Drumsparks for a small lamp at the shelf's end, so labels can be read without lifting a jar into the cold — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_step_stones": {"giver": "wick", "name": "Step Stones to the Fog Bell", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_cloth_box"], "coins": 240, "xp": 680, "reward": {"potion_blue": 3},
		"ask": "The cloth box keeps the wiping cloths dry, bell and lamp agree about the path, and walkers come in unhurried. Five Rootbark for step stones across the damp patch before them, so nobody arrives with wet feet — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_mug_shelf": {"giver": "frost", "name": "A Warm Mug Shelf by the Kettle", "kind": "bring", "target": "pith", "count": 5, "after": ["frost_kettle_wood_box"], "coins": 250, "xp": 760, "reward": {"tonic": 3},
		"ask": "The wood box means the fire never waits on a trip into the cold, and the snow still keeps its own counsel. Five Ember Pith to warm a mug shelf beside the kettle lamp, so the first pour lands in a warm cup — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_shade_trim": {"giver": "cog", "name": "Shade Trim for the Second Lamp", "kind": "bring", "target": "feather", "count": 5, "after": ["cog_lantern_stand_second_lamp"], "coins": 430, "xp": 830, "reward": {"tonic": 3},
		"ask": "Two lamps on the stand now, warm boards and careful fingers, and visitors watch the tinkering without crowding the light. Five Gale Feathers to trim the second lamp's shade soft, so its glow falls gentle on the bench — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers ninth asks (wave 41):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give a ninth ask after
	# their eighth, carrying the brazier stools, the cauldron
	# hooks, the gate bench, the glove rack, the hearth shelf,
	# the fog bell, the kettle and the lantern stand one
	# neighbourly step further. Existing givers/materials/rewards
	# only; no new quest fields (no save-format change); no old
	# question settled; Chorlings free; every ask ends on
	# light/home/warm.
	"tansy_brazier_stool_lamp": {"giver": "tansy", "name": "A Low Lamp for the Brazier Stools", "kind": "bring", "target": "spark", "count": 5, "after": ["tansy_brazier_stool_cushions"], "coins": 190, "xp": 530, "reward": {"tonic": 3},
		"ask": "The cushioned stools around the brazier hold apprentices through the second telling now, and the forge light still walks everyone home. Five Drumsparks for a low lamp at the stools' end, so mending can be seen to without crowding the fire — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_ladle_rest": {"giver": "puddle", "name": "A Ladle Rest by the Cup Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_cup_hooks"], "coins": 200, "xp": 540, "reward": {"potion_blue": 3},
		"ask": "Every rinsed cup hangs on its own hook now, and the stories still run longer than the ladlefuls. Five Rootbark for a ladle rest beneath the hooks, so the ladle waits warm and ready between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_cushion": {"giver": "barley", "name": "A Cushion for the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_lantern_bench"], "coins": 230, "xp": 570, "reward": {"potion_red": 3},
		"ask": "Pickers rest on the warm bench below the gate lantern now, and muddy boots pause kinder for it. Five Gale Feathers to cushion the bench soft, so that pause is a gentle one even in frost — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_warm_liners": {"giver": "bramble", "name": "Warm Liners for the Drying Rack", "kind": "bring", "target": "pith", "count": 5, "after": ["bramble_glove_drying_rack"], "coins": 230, "xp": 530, "reward": {"stew": 3},
		"ask": "Gloves dry warm on the rack above the shelf now, folded once with thanks tucked in the cuff. Five Ember Pith to warm a row of spare liners beside them, so the next cold hands find kindness ready — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_label_rail": {"giver": "morel", "name": "A Label Rail for the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_lamp"], "coins": 280, "xp": 650, "reward": {"tonic": 3},
		"ask": "The small lamp at the shelf's end reads every label clear, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for a label rail along the padded shelf, so no jar need be lifted into the cold to be known — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_step_mat": {"giver": "wick", "name": "A Soft Mat on the Step Stones", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_step_stones"], "coins": 250, "xp": 710, "reward": {"potion_blue": 3},
		"ask": "Step stones carry walkers dry-footed to the fog bell now, and bell and lamp still agree about the path. Five Gale Feathers for a soft mat where the stones meet the door, so the last step in is a kind one — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_spoon_rest": {"giver": "frost", "name": "A Spoon Rest by the Mug Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_mug_shelf"], "coins": 260, "xp": 790, "reward": {"tonic": 3},
		"ask": "The warm mug shelf means the first pour lands in a warm cup, and the snow still keeps its own counsel. Five Rootbark for a spoon rest beside the kettle lamp, so the stirring spoon waits warm between teas — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_reading_lamp": {"giver": "cog", "name": "A Reading Lamp for the Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_shade_trim"], "coins": 440, "xp": 860, "reward": {"tonic": 3},
		"ask": "The trimmed shade lets the second lamp fall gentle on the bench now, and visitors watch the tinkering without crowding the light. Five Drumsparks to kindle a small reading lamp at the stand's end, so fine work stays easy on kind eyes — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers tenth asks (wave 43):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give a tenth ask after
	# their ninth, carrying the brazier stools, the cauldron
	# hooks, the gate bench, the glove rack, the hearth shelf,
	# the fog bell, the kettle and the lantern stand one
	# neighbourly step further. Existing givers/materials/rewards
	# only; no new quest fields (no save-format change); no old
	# question settled; Chorlings free; every ask ends on
	# light/home/warm.
	"tansy_brazier_stool_footrail": {"giver": "tansy", "name": "A Footrail for the Brazier Stools", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_lamp"], "coins": 200, "xp": 560, "reward": {"tonic": 3},
		"ask": "The low lamp at the stools' end lets mending be seen to without crowding the fire, and the forge light still walks everyone home. Five Rootbark for a footrail along the brazier stools, so tired feet rest warm through the second telling — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_cloth_rail": {"giver": "puddle", "name": "A Cloth Rail by the Ladle Rest", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_ladle_rest"], "coins": 210, "xp": 570, "reward": {"potion_blue": 3},
		"ask": "The ladle waits warm on its rest beneath the cup hooks now, and the stories still run longer than the ladlefuls. Five Gale Feathers to pad a cloth rail beside it, so drying cloths hang soft and ready between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_footboard": {"giver": "barley", "name": "A Footboard for the Gate Bench", "kind": "bring", "target": "mist", "count": 5, "after": ["barley_gate_bench_cushion"], "coins": 240, "xp": 600, "reward": {"potion_red": 3},
		"ask": "The cushioned bench below the gate lantern makes that pause a gentle one even in frost, and muddy boots pause kinder for it. Five Mist Drops to settle a footboard under the bench, so resting feet stay dry above the cold ground — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_hook_row": {"giver": "bramble", "name": "A Hook Row Above the Warm Liners", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_warm_liners"], "coins": 240, "xp": 560, "reward": {"stew": 3},
		"ask": "Spare liners wait warm beside the drying rack now, so the next cold hands find kindness ready. Five Rootbark for a hook row above them, so each pair hangs in its own place, folded once with thanks tucked in the cuff — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_step_stool": {"giver": "morel", "name": "A Step Stool for the Hearth Shelf", "kind": "bring", "target": "spark", "count": 5, "after": ["morel_hearth_shelf_label_rail"], "coins": 290, "xp": 680, "reward": {"tonic": 3},
		"ask": "The label rail along the padded shelf means no jar need be lifted into the cold to be known, and the steeping caps still glow brighter after rain, as they do. Five Drumsparks to warm a step stool at the shelf's end, so the top row can be read by lamplight — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_lantern_hook": {"giver": "wick", "name": "A Lantern Hook by the Step Mat", "kind": "bring", "target": "pith", "count": 5, "after": ["wick_fog_bell_step_mat"], "coins": 260, "xp": 740, "reward": {"potion_blue": 3},
		"ask": "The soft mat where the step stones meet the door makes the last step in a kind one, and bell and lamp still agree about the path. Five Ember Pith to warm a lantern hook beside the mat, so walkers can hang their light and rest their hands — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tea_tin_rail": {"giver": "frost", "name": "A Tea Tin Rail by the Spoon Rest", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_spoon_rest"], "coins": 270, "xp": 820, "reward": {"tonic": 3},
		"ask": "The spoon rest beside the kettle lamp keeps the stirring spoon warm between teas, and the snow still keeps its own counsel. Five Gale Feathers to line a tea tin rail along the mug shelf, so every tin sits soft and known by touch — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tool_rail": {"giver": "cog", "name": "A Tool Rail for the Lantern Stand", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_reading_lamp"], "coins": 450, "xp": 890, "reward": {"tonic": 3},
		"ask": "The small reading lamp at the stand's end keeps fine work easy on kind eyes, and visitors watch the tinkering without crowding the light. Five Rootbark for a tool rail beneath it, so every small tool waits in reach and in order — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers eleventh asks (wave 45):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give an eleventh ask after
	# their tenth, carrying the brazier stools, the cauldron
	# cloth rail, the gate bench, the glove hook row, the hearth
	# shelf, the fog bell, the kettle and the lantern stand one
	# neighbourly step further. Existing givers/materials/rewards
	# only; no new quest fields (no save-format change); no old
	# question settled; Chorlings free; every ask ends on
	# light/home/warm.
	"tansy_brazier_stool_tool_rest": {"giver": "tansy", "name": "A Tool Rest by the Footrail", "kind": "bring", "target": "mist", "count": 5, "after": ["tansy_brazier_stool_footrail"], "coins": 210, "xp": 590, "reward": {"tonic": 3},
		"ask": "The footrail along the brazier stools lets tired feet rest warm through the second telling now, and the forge light still walks everyone home. Five Mist Drops to cool a tool rest beside it, so hot tongs wait safe between workings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_peg_row": {"giver": "puddle", "name": "A Peg Row Above the Cloth Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_cloth_rail"], "coins": 220, "xp": 600, "reward": {"potion_blue": 3},
		"ask": "Drying cloths hang soft on the rail beside the ladle rest now, and the stories still run longer than the ladlefuls. Five Rootbark for a peg row above it, so every cloth has a peg of its own between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_basket_shelf": {"giver": "barley", "name": "A Basket Shelf Under the Footboard", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_footboard"], "coins": 250, "xp": 630, "reward": {"potion_red": 3},
		"ask": "The footboard under the cushioned bench keeps resting feet dry above the cold ground now, and muddy boots pause kinder for it. Five Rootbark for a basket shelf beneath it, so pickers' baskets wait off the damp while they rest — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_name_tags": {"giver": "bramble", "name": "Name Tags for the Hook Row", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_hook_row"], "coins": 250, "xp": 590, "reward": {"stew": 3},
		"ask": "Each pair hangs in its own place on the hook row above the warm liners now, folded once with thanks tucked in the cuff. Five Gale Feathers to soften name tags for every hook, so returned gloves find their owners without a search — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_curtain_rail": {"giver": "morel", "name": "A Curtain Rail for the Hearth Shelf", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_step_stool"], "coins": 300, "xp": 710, "reward": {"tonic": 3},
		"ask": "The step stool at the shelf's end means the top row can be read by lamplight now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad a curtain rail along the shelf, so a soft curtain keeps dust from the jars between gatherings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_rest_bench": {"giver": "wick", "name": "A Rest Bench by the Lantern Hook", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_lantern_hook"], "coins": 270, "xp": 770, "reward": {"potion_blue": 3},
		"ask": "Walkers hang their light on the warm hook beside the step mat now, and bell and lamp still agree about the path. Five Rootbark for a rest bench beside it, so hands and feet can rest together before the road home — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_cup_rail": {"giver": "frost", "name": "A Cup Rail Beside the Tea Tins", "kind": "bring", "target": "pith", "count": 5, "after": ["frost_kettle_tea_tin_rail"], "coins": 280, "xp": 850, "reward": {"tonic": 3},
		"ask": "Every tea tin sits soft and known by touch along the mug shelf now, and the snow still keeps its own counsel. Five Ember Pith to warm a cup rail beside the tins, so cups wait warm beside the tea they will hold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_parts_tray": {"giver": "cog", "name": "A Parts Tray for the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tool_rail"], "coins": 460, "xp": 920, "reward": {"tonic": 3},
		"ask": "Every small tool waits in reach and in order on the rail beneath the reading lamp now, and visitors watch the tinkering without crowding the light. Five Drumsparks to warm a parts tray beside it, so small screws and springs wait sorted in the lamplight — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twelfth asks (wave 47):
	# the Chimecross core (tansy/puddle/barley/bramble) and the
	# keepers (morel/wick/frost/cog) each give a twelfth ask after
	# their eleventh, carrying the tool rest, the peg row, the
	# basket shelf, the name tags, the curtain rail, the rest
	# bench, the cup rail and the parts tray one neighbourly step
	# further. Existing givers/materials/rewards only; no new
	# quest fields (no save-format change); no old question
	# settled; Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_shade_board": {"giver": "tansy", "name": "A Shade Board Above the Tool Rest", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_tool_rest"], "coins": 220, "xp": 620, "reward": {"tonic": 3},
		"ask": "Hot tongs wait safe on the tool rest beside the footrail now, and the forge light still walks everyone home. Five Rootbark for a shade board above it, so resting tools cool out of the brazier glare between workings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_cloth_basket": {"giver": "puddle", "name": "A Cloth Basket Under the Peg Row", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_peg_row"], "coins": 230, "xp": 630, "reward": {"potion_blue": 3},
		"ask": "Every cloth has a peg of its own above the rail now, and the stories still run longer than the ladlefuls. Five Gale Feathers to soften a cloth basket beneath the peg row, so clean cloths wait folded and ready between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_lantern_hook": {"giver": "barley", "name": "A Lantern Hook by the Basket Shelf", "kind": "bring", "target": "spark", "count": 5, "after": ["barley_gate_bench_basket_shelf"], "coins": 260, "xp": 660, "reward": {"potion_red": 3},
		"ask": "Pickers' baskets wait off the damp on the shelf beneath the footboard now, and resting feet stay dry above the cold ground. Five Drumsparks to warm a lantern hook beside it, so a small light hangs ready for guests arriving after dusk — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_tag_basket": {"giver": "bramble", "name": "A Tag Basket by the Name Tags", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_name_tags"], "coins": 260, "xp": 620, "reward": {"stew": 3},
		"ask": "Returned gloves find their owners by the soft name tags on every hook now, folded once with thanks tucked in the cuff. Five Rootbark for a tag basket beside the hook row, so spare tags wait tidy for the next late pair — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_curtain_ties": {"giver": "morel", "name": "Curtain Ties for the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_curtain_rail"], "coins": 310, "xp": 740, "reward": {"tonic": 3},
		"ask": "A soft curtain keeps dust from the jars along the padded rail now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for curtain ties at the shelf ends, so the curtain draws back kindly when gatherers come to read the rows — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_bench_cushion": {"giver": "wick", "name": "A Cushion for the Rest Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_rest_bench"], "coins": 280, "xp": 800, "reward": {"potion_blue": 3},
		"ask": "Hands and feet rest together on the bench beside the lantern hook now, and bell and lamp still agree about the path. Five Gale Feathers to soften a cushion for the bench, so walkers settle warm a moment before the road home — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_towel_rail": {"giver": "frost", "name": "A Towel Rail Beside the Cup Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_cup_rail"], "coins": 290, "xp": 880, "reward": {"tonic": 3},
		"ask": "Cups wait warm beside the tea they will hold along the cup rail now, and the snow still keeps its own counsel. Five Gale Feathers to pad a towel rail beside it, so drying cloths hang soft within reach of the kettle — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tray_lid": {"giver": "cog", "name": "A Lid for the Parts Tray", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_parts_tray"], "coins": 470, "xp": 950, "reward": {"tonic": 3},
		"ask": "Small screws and springs wait sorted in the warmed parts tray now, and every small tool rests in reach on the rail beneath the reading lamp. Five Rootbark for a lid over the tray, so sorted parts stay safe and known between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers thirteenth asks
	# (wave 49): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a thirteenth ask after their twelfth, carrying the shade
	# board, the cloth basket, the lantern hook, the tag
	# basket, the curtain ties, the bench cushion, the towel
	# rail and the tray lid one neighbourly step further.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_shade_hooks": {"giver": "tansy", "name": "A Hook Row Under the Shade Board", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_shade_board"], "coins": 230, "xp": 650, "reward": {"tonic": 3},
		"ask": "Resting tools cool out of the brazier glare beneath the shade board now, and the forge light still walks everyone home. Five Gale Feathers to soften a hook row under it, so cooling tongs hang clear of the footrail between workings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_basket_lid": {"giver": "puddle", "name": "A Lid for the Cloth Basket", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_cloth_basket"], "coins": 240, "xp": 660, "reward": {"potion_blue": 3},
		"ask": "Clean cloths wait folded and ready in the basket beneath the peg row now, and the stories still run longer than the ladlefuls. Five Rootbark for a lid over the basket, so folded cloths stay soft and dust-free between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_hook_rail": {"giver": "barley", "name": "A Rail Beside the Lantern Hook", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_lantern_hook"], "coins": 270, "xp": 690, "reward": {"potion_red": 3},
		"ask": "A small light hangs ready by the basket shelf for guests arriving after dusk now, and resting feet stay dry above the cold ground. Five Rootbark for a rail beside the lantern hook, so spare lanterns wait in a row for the next late picker — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_tag_lid": {"giver": "bramble", "name": "A Lid for the Tag Basket", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_tag_basket"], "coins": 270, "xp": 650, "reward": {"stew": 3},
		"ask": "Spare name tags wait tidy in the basket beside the hook row now, folded once with thanks tucked in the cuff. Five Gale Feathers to soften a lid for the tag basket, so the tags stay dry and ready for the next late pair — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_tie_hooks": {"giver": "morel", "name": "Hooks for the Curtain Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_curtain_ties"], "coins": 320, "xp": 770, "reward": {"tonic": 3},
		"ask": "The curtain draws back kindly on its ties when gatherers come to read the rows now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad hooks for the curtain ties at the shelf ends, so the ties rest soft between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_cushion_cover": {"giver": "wick", "name": "A Cover for the Bench Cushion", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_bench_cushion"], "coins": 290, "xp": 830, "reward": {"potion_blue": 3},
		"ask": "Walkers settle warm a moment on the bench cushion before the road home now, and bell and lamp still agree about the path. Five Rootbark for a cover over the cushion, so the soft seat stays dry through playful weather — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_towel_hooks": {"giver": "frost", "name": "Hooks Along the Towel Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_towel_rail"], "coins": 300, "xp": 910, "reward": {"tonic": 3},
		"ask": "Drying cloths hang soft within reach of the kettle along the towel rail now, and the snow still keeps its own counsel. Five Rootbark for hooks along the rail, so each cloth has a place of its own beside the cup rail — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_lid_rail": {"giver": "cog", "name": "A Rail for the Tray Lid", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tray_lid"], "coins": 480, "xp": 980, "reward": {"tonic": 3},
		"ask": "Sorted parts stay safe and known beneath the parts tray lid now, and every small tool rests in reach on the rail beneath the reading lamp. Five Drumsparks to warm a rail for the tray lid beside the stand, so the lid rests handy while tinkering — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers fourteenth asks
	# (wave 51): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a fourteenth ask after their thirteenth, carrying the
	# shade hooks, the basket lid, the hook rail, the tag lid,
	# the tie hooks, the cushion cover, the towel hooks and
	# the lid rail one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_rail": {"giver": "tansy", "name": "A Tie Rail for the Shade Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_shade_hooks"], "coins": 240, "xp": 680, "reward": {"tonic": 3},
		"ask": "Cooling tongs hang clear of the footrail on the softened hook row under the shade board now, and the forge light still walks everyone home. Five Rootbark for a tie rail along the hooks, so each pair rests in its own place between workings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_lid_handle": {"giver": "puddle", "name": "A Handle for the Basket Lid", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_basket_lid"], "coins": 250, "xp": 690, "reward": {"potion_blue": 3},
		"ask": "Folded cloths stay soft and dust-free beneath the basket lid now, and the stories still run longer than the ladlefuls. Five Gale Feathers to soften a handle for the lid, so it lifts kind and quiet between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_rail_hooks": {"giver": "barley", "name": "Hooks Along the Lantern Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_hook_rail"], "coins": 280, "xp": 720, "reward": {"potion_red": 3},
		"ask": "Spare lanterns wait in a row along the rail beside the lantern hook now, and resting feet stay dry above the cold ground. Five Gale Feathers to pad hooks along the rail, so each lantern hangs soft and ready for the next late picker — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_lid_rail": {"giver": "bramble", "name": "A Rail for the Tag Lid", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_tag_lid"], "coins": 280, "xp": 680, "reward": {"stew": 3},
		"ask": "The name tags stay dry and ready beneath the softened tag lid now, folded once with thanks tucked in the cuff. Five Rootbark for a rail beside the lid, so it rests handy while the next late pair is sorted — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_hook_rail": {"giver": "morel", "name": "A Rail for the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_tie_hooks"], "coins": 330, "xp": 800, "reward": {"tonic": 3},
		"ask": "The curtain ties rest soft on their padded hooks at the shelf ends now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for a rail along the tie hooks, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_cover_ties": {"giver": "wick", "name": "Ties for the Cushion Cover", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_cushion_cover"], "coins": 300, "xp": 860, "reward": {"potion_blue": 3},
		"ask": "The soft bench seat stays dry beneath its cover through playful weather now, and bell and lamp still agree about the path. Five Gale Feathers to soften ties for the cushion cover, so it stays put for every walker who settles warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_hook_rail": {"giver": "frost", "name": "A Rail for the Towel Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_towel_hooks"], "coins": 310, "xp": 940, "reward": {"tonic": 3},
		"ask": "Each drying cloth has a place of its own on the hooks along the towel rail now, and the snow still keeps its own counsel. Five Gale Feathers to pad a rail for the towel hooks, so cloths hang soft and even beside the cup rail — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_rail_hooks": {"giver": "cog", "name": "Hooks Along the Lid Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_lid_rail"], "coins": 490, "xp": 1010, "reward": {"tonic": 3},
		"ask": "The parts tray lid rests handy on its warmed rail beside the stand now, and every small tool rests in reach on the rail beneath the reading lamp. Five Rootbark for hooks along the lid rail, so spare lids and cloths wait known between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers fifteenth asks
	# (wave 53): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a fifteenth ask after their fourteenth, carrying the
	# tie rail, the lid handle, the rail hooks, the lid rail,
	# the hook rail, the cover ties, the hook rail and the
	# rail hooks one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_rail_hooks": {"giver": "tansy", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_hook_rail"], "coins": 250, "xp": 710, "reward": {"tonic": 3},
		"ask": "Each pair of cooling tongs rests in its own place along the tie rail now, and the forge light still walks everyone home. Five Gale Feathers to pad hooks along the tie rail, so spare ties wait soft beside the shade hooks — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_handle_wrap": {"giver": "puddle", "name": "A Wrap for the Lid Handle", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_lid_handle"], "coins": 260, "xp": 720, "reward": {"potion_blue": 3},
		"ask": "The basket lid lifts kind and quiet by its softened handle now, and the stories still run longer than the ladlefuls. Five Rootbark for a wrap along the handle, so warm hands and cool hands alike lift it easy between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_hook_ties": {"giver": "barley", "name": "Ties for the Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_rail_hooks"], "coins": 290, "xp": 750, "reward": {"potion_red": 3},
		"ask": "Each lantern hangs soft and ready on its padded rail hook now, and resting feet stay dry above the cold ground. Five Rootbark for ties along the rail hooks, so no lantern swings loose when the orchard wind gets playful — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_rail_hooks": {"giver": "bramble", "name": "Hooks Along the Lid Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_lid_rail"], "coins": 290, "xp": 710, "reward": {"stew": 3},
		"ask": "The tag lid rests handy on its rail while the next late pair is sorted now, folded once with thanks tucked in the cuff. Five Gale Feathers to pad hooks along the lid rail, so spare tags wait soft and dry beside it — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_rail_ties": {"giver": "morel", "name": "Ties Along the Hook Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_hook_rail"], "coins": 340, "xp": 830, "reward": {"tonic": 3},
		"ask": "Each curtain tie keeps its own place along the hook rail now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to soften ties along the rail, so spare ties rest even between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_tie_hooks": {"giver": "wick", "name": "Hooks for the Cover Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_cover_ties"], "coins": 310, "xp": 890, "reward": {"potion_blue": 3},
		"ask": "The cushion cover stays put through playful weather on its softened ties now, and bell and lamp still agree about the path. Five Rootbark for hooks beside the cover ties, so each tie rests known between walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_rail_ties": {"giver": "frost", "name": "Ties for the Towel-Hook Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_hook_rail"], "coins": 320, "xp": 970, "reward": {"tonic": 3},
		"ask": "Cloths hang soft and even along the padded hook rail now, and the snow still keeps its own counsel. Five Rootbark for ties along the towel-hook rail, so each cloth keeps its place beside the cup rail through the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_hook_ties": {"giver": "cog", "name": "Ties Along the Lid-Rail Hooks", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_rail_hooks"], "coins": 500, "xp": 1040, "reward": {"tonic": 3},
		"ask": "Spare lids and cloths wait known on the hooks along the lid rail now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm ties along the rail hooks, so nothing small wanders between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers sixteenth asks
	# (wave 55): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a sixteenth ask after their fifteenth, carrying the
	# rail hooks, the handle wrap, the hook ties, the rail
	# hooks, the rail ties, the tie hooks, the rail ties and
	# the hook ties one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_ties": {"giver": "tansy", "name": "Ties for the Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_rail_hooks"], "coins": 260, "xp": 740, "reward": {"tonic": 3},
		"ask": "Spare ties wait soft beside the shade hooks on their padded rail hooks now, and the forge light still walks everyone home. Five Rootbark for ties along the rail hooks, so no tie swings loose when the brazier breathes warm — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_wrap_ties": {"giver": "puddle", "name": "Ties for the Handle Wrap", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_handle_wrap"], "coins": 270, "xp": 750, "reward": {"potion_blue": 3},
		"ask": "Warm hands and cool hands alike lift the basket lid easy by its wrapped handle now, and the stories still run longer than the ladlefuls. Five Gale Feathers to soften ties along the handle wrap, so the wrap stays snug between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_tie_hooks": {"giver": "barley", "name": "Hooks for the Rail Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_hook_ties"], "coins": 300, "xp": 780, "reward": {"potion_red": 3},
		"ask": "No lantern swings loose on its tied rail hook now, even when the orchard wind gets playful, and resting feet stay dry above the cold ground. Five Gale Feathers to pad hooks beside the rail ties, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_hook_ties": {"giver": "bramble", "name": "Ties for the Lid-Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_rail_hooks"], "coins": 300, "xp": 740, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry on the hooks along the lid rail now, folded once with thanks tucked in the cuff. Five Rootbark for ties along the rail hooks, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_rail_tie_hooks": {"giver": "morel", "name": "Hooks for the Rail Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_rail_ties"], "coins": 350, "xp": 860, "reward": {"tonic": 3},
		"ask": "Spare ties rest even along the hook rail now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for hooks beside the rail ties, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_hook_rail": {"giver": "wick", "name": "A Rail for the Tie Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_tie_hooks"], "coins": 320, "xp": 920, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known on its hook beside the cushion now, and bell and lamp still agree about the path. Five Gale Feathers to pad a rail for the tie hooks, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tie_hooks": {"giver": "frost", "name": "Hooks for the Rail Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_rail_ties"], "coins": 330, "xp": 1000, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold now, tied soft along the towel-hook rail, and the snow still keeps its own counsel. Five Gale Feathers to pad hooks beside the rail ties, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tie_hooks": {"giver": "cog", "name": "Hooks for the Rail-Hook Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_hook_ties"], "coins": 510, "xp": 1070, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings on the warmed ties along the rail hooks now, and every small tool rests in reach beneath the reading lamp. Five Rootbark for hooks beside the hook ties, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers seventeenth asks
	# (wave 57): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a seventeenth ask after their sixteenth, carrying the
	# hook ties, the wrap ties, the tie hooks, the hook ties,
	# the rail tie hooks, the hook rail, the tie hooks and the
	# tie hooks one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_tie_hooks": {"giver": "tansy", "name": "Hooks for the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_hook_ties"], "coins": 270, "xp": 770, "reward": {"tonic": 3},
		"ask": "No tie swings loose along the rail hooks now, even when the brazier breathes warm, and the forge light still walks everyone home. Five Gale Feathers to pad hooks beside the hook ties, so spare ties wait soft and known between warmings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_wrap_hooks": {"giver": "puddle", "name": "Hooks for the Wrap Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_wrap_ties"], "coins": 280, "xp": 780, "reward": {"potion_blue": 3},
		"ask": "The handle wrap stays snug between pours on its softened ties now, and the stories still run longer than the ladlefuls. Five Rootbark for hooks beside the wrap ties, so each tie rests known between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_rail_tie_hooks": {"giver": "barley", "name": "Hooks for the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_tie_hooks"], "coins": 310, "xp": 810, "reward": {"potion_red": 3},
		"ask": "Each tie rests known between lanterns on its padded hook now, and resting feet stay dry above the cold ground. Five Rootbark for hooks beside the tie hooks, so no tie swings loose when the orchard wind gets playful — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_tie_hooks": {"giver": "bramble", "name": "Hooks for the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_hook_ties"], "coins": 310, "xp": 770, "reward": {"stew": 3},
		"ask": "No tag drifts when the sorting basket is lifted warm now, folded once with thanks tucked in the cuff. Five Gale Feathers to pad hooks beside the hook ties, so spare tags wait soft and dry along the lid rail — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_tie_hook_rail": {"giver": "morel", "name": "A Rail for the Tie Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_rail_tie_hooks"], "coins": 360, "xp": 890, "reward": {"tonic": 3},
		"ask": "Each tie keeps its own place between readings on its hook beside the rail ties now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad a rail for the tie hooks, so spare ties rest even between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_rail_hooks": {"giver": "wick", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_hook_rail"], "coins": 330, "xp": 950, "reward": {"potion_blue": 3},
		"ask": "The tie hooks hang soft and even along their padded rail now, and bell and lamp still agree about the path. Five Rootbark for hooks along the tie rail, so each cover tie rests known for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_hook_ties": {"giver": "frost", "name": "Ties for the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_tie_hooks"], "coins": 340, "xp": 1030, "reward": {"tonic": 3},
		"ask": "Cloths hang even through the coldest evenings on their hooks beside the rail ties now, and the snow still keeps its own counsel. Five Rootbark for ties along the tie hooks, so each cloth keeps its place beside the cup rail through the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_hook_rail": {"giver": "cog", "name": "A Rail for the Tie Hooks", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tie_hooks"], "coins": 520, "xp": 1100, "reward": {"tonic": 3},
		"ask": "Spare lids and cloths wait known and handy on their hooks beside the hook ties now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm a rail for the tie hooks, so nothing small wanders between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers eighteenth asks
	# (wave 59): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# an eighteenth ask after their seventeenth, carrying the
	# tie hooks, the wrap hooks, the rail tie hooks, the tie
	# hooks, the tie hook rail, the rail hooks, the hook ties
	# and the hook rail one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_tie_hook_rail": {"giver": "tansy", "name": "A Rail Beside the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_tie_hooks"], "coins": 280, "xp": 800, "reward": {"tonic": 3},
		"ask": "Spare ties wait soft and known on their hooks beside the hook ties now, even when the brazier breathes warm, and the forge light still walks everyone home. Five Rootbark for a rail beside the tie hooks, so no tie swings loose between warmings — bells remember kind hands, and kind hands learn patience before the hammer, then rest warm."},
	"puddle_cauldron_hook_ties": {"giver": "puddle", "name": "Ties for the Wrap Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_wrap_hooks"], "coins": 290, "xp": 810, "reward": {"potion_blue": 3},
		"ask": "Each wrap tie rests known between pours on its hook beside the wrap ties now, and the stories still run longer than the ladlefuls. Five Gale Feathers to pad ties for the wrap hooks, so the handle wrap stays snug between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_tie_hook_rail": {"giver": "barley", "name": "A Rail for the Tie-Hook Row", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_rail_tie_hooks"], "coins": 320, "xp": 840, "reward": {"potion_red": 3},
		"ask": "No tie swings loose when the orchard wind gets playful along the tie hooks now, and resting feet stay dry above the cold ground. Five Gale Feathers to pad a rail for the tie-hook row, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_hook_rail": {"giver": "bramble", "name": "A Lid Rail for the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_tie_hooks"], "coins": 320, "xp": 800, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry on their hooks beside the hook ties now, folded once with thanks tucked in the cuff. Five Rootbark for a lid rail beside the tie hooks, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_tie_rail_hooks": {"giver": "morel", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_tie_hook_rail"], "coins": 370, "xp": 920, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings on the rail for the tie hooks now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for hooks along the tie rail, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_tie_rail": {"giver": "wick", "name": "A Tie Rail for the Rail Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_rail_hooks"], "coins": 340, "xp": 980, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known along the tie rail hooks now, and bell and lamp still agree about the path. Five Gale Feathers to pad a tie rail for the rail hooks, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_rail_hook_ties": {"giver": "frost", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_hook_ties"], "coins": 350, "xp": 1060, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold on the ties along the tie hooks now, and the snow still keeps its own counsel. Five Gale Feathers to pad ties along the rail hooks, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tie_rail_hooks": {"giver": "cog", "name": "Hooks for the Tie Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_hook_rail"], "coins": 530, "xp": 1130, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings along the rail for the tie hooks now, and every small tool rests in reach beneath the reading lamp. Five Rootbark for hooks along the tie rail, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers nineteenth asks
	# (wave 61): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a nineteenth ask after their eighteenth, carrying the
	# rail ties, the tie wraps, the tie rail, the tie rail,
	# the hook ties, the tie hooks, the hook ties and the
	# rail ties one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_rail_tie_hooks": {"giver": "tansy", "name": "Hooks Along the Rail Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_tie_hook_rail"], "coins": 290, "xp": 830, "reward": {"tonic": 3},
		"ask": "No tie swings loose beside the brazier now that the rail stands by the tie hooks, and the forge light still walks everyone home. Five Gale Feathers to pad hooks along the rail ties, so each tie rests soft and known between warmings — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_tie_wrap_hooks": {"giver": "puddle", "name": "Hooks for the Tie Wraps", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_hook_ties"], "coins": 300, "xp": 840, "reward": {"potion_blue": 3},
		"ask": "The handle wrap stays snug between liftings now that the ties hang padded on the wrap hooks, and the stories still run longer than the ladlefuls. Five Rootbark for hooks along the tie wraps, so each wrap rests known between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_tie_rail_hooks": {"giver": "barley", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_tie_hook_rail"], "coins": 330, "xp": 870, "reward": {"potion_red": 3},
		"ask": "Each tie rests known between lanterns along the rail for the tie-hook row now, and resting feet stay dry above the cold ground. Five Rootbark for hooks along the tie rail, so no tie swings loose when the orchard wind gets playful — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_tie_rail_hooks": {"giver": "bramble", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_hook_rail"], "coins": 330, "xp": 830, "reward": {"stew": 3},
		"ask": "No tag drifts when the sorting basket is lifted warm now that the lid rail stands beside the tie hooks, folded once with thanks tucked in the cuff. Five Gale Feathers to pad hooks along the tie rail, so spare tags wait soft and dry — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_hook_tie_rail": {"giver": "morel", "name": "A Rail Beside the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_tie_rail_hooks"], "coins": 380, "xp": 950, "reward": {"tonic": 3},
		"ask": "Each tie keeps its own place between readings on the hooks along the tie rail now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad a rail beside the hook ties, so spare ties rest even between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_tie_hook_rail": {"giver": "wick", "name": "A Rail Beside the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_tie_rail"], "coins": 350, "xp": 1010, "reward": {"potion_blue": 3},
		"ask": "The hooks hang soft and even for walkers who settle warm a moment along the tie rail for the rail hooks now, and bell and lamp still agree about the path. Five Rootbark for a rail beside the tie hooks, so each cover tie rests known — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_hook_tie_rail": {"giver": "frost", "name": "A Rail Beside the Hook Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_rail_hook_ties"], "coins": 360, "xp": 1090, "reward": {"tonic": 3},
		"ask": "Cloths hang even through the coldest evenings on the ties along the rail hooks now, and the snow still keeps its own counsel. Five Rootbark for a rail beside the hook ties, so each cloth keeps its place beside the cup rail through the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_rail_tie_hooks": {"giver": "cog", "name": "Hooks Along the Rail Ties", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tie_rail_hooks"], "coins": 540, "xp": 1160, "reward": {"tonic": 3},
		"ask": "Spare lids and cloths wait known and handy on the hooks along the tie rail now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm hooks along the rail ties, so nothing small wanders between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twentieth asks
	# (wave 63): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twentieth ask after their nineteenth, carrying the
	# hook rail, the wrap ties, the hook rail, the rail ties,
	# the rail hooks, the hook rail, the tie rail and the
	# hook ties one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_rail_ties": {"giver": "tansy", "name": "Ties Along the Hook Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_rail_tie_hooks"], "coins": 300, "xp": 860, "reward": {"tonic": 3},
		"ask": "Each tie rests soft and known between warmings on the hooks along the rail ties now, and the forge light still walks everyone home. Five Rootbark for ties along the hook rail, so no tie swings loose beside the brazier — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_wrap_tie_hooks": {"giver": "puddle", "name": "Hooks for the Wrap Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_tie_wrap_hooks"], "coins": 310, "xp": 870, "reward": {"potion_blue": 3},
		"ask": "Each wrap rests known between pours on the hooks along the tie wraps now, and the stories still run longer than the ladlefuls. Five Gale Feathers to pad hooks for the wrap ties, so the handle wrap stays snug between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_hook_rail_ties": {"giver": "barley", "name": "Ties Along the Hook Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_tie_rail_hooks"], "coins": 340, "xp": 900, "reward": {"potion_red": 3},
		"ask": "No tie swings loose when the orchard wind gets playful along the hooks on the tie rail now, and resting feet stay dry above the cold ground. Five Gale Feathers to pad ties along the hook rail, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_rail_tie_hooks": {"giver": "bramble", "name": "Hooks Along the Rail Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_tie_rail_hooks"], "coins": 340, "xp": 860, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry on the hooks along the tie rail now, folded once with thanks tucked in the cuff. Five Rootbark for hooks along the rail ties, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_rail_hook_ties": {"giver": "morel", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_hook_tie_rail"], "coins": 390, "xp": 980, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings on the rail beside the hook ties now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for ties along the rail hooks, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_hook_rail_ties": {"giver": "wick", "name": "Ties Along the Hook Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_tie_hook_rail"], "coins": 360, "xp": 1040, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known beside the rail next to the tie hooks now, and bell and lamp still agree about the path. Five Gale Feathers to pad ties along the hook rail, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tie_rail_hooks": {"giver": "frost", "name": "Hooks Along the Tie Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_hook_tie_rail"], "coins": 370, "xp": 1120, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold beside the rail next to the hook ties now, and the snow still keeps its own counsel. Five Gale Feathers to pad hooks along the tie rail, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_hook_tie_rail": {"giver": "cog", "name": "A Rail Beside the Hook Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["cog_lantern_stand_rail_tie_hooks"], "coins": 550, "xp": 1190, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings beside the hooks along the rail ties now, and every small tool rests in reach beneath the reading lamp. Five Rootbark for a rail beside the hook ties, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-first asks
	# (wave 65): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-first ask after their twentieth, carrying the
	# rail hooks, the wrap hooks, the rail hooks, the rail
	# hooks, the hook ties, the rail hooks, the tie hooks and
	# the tie hooks one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_rail_hook_ties": {"giver": "tansy", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_hook_rail_ties"], "coins": 310, "xp": 890, "reward": {"tonic": 3},
		"ask": "No tie swings loose beside the brazier now that the ties rest along the hook rail, and the forge light still walks everyone home. Five Gale Feathers to pad ties along the rail hooks, so each tie rests soft and known between warmings — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_wrap_hook_ties": {"giver": "puddle", "name": "Ties for the Wrap Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_wrap_tie_hooks"], "coins": 320, "xp": 900, "reward": {"potion_blue": 3},
		"ask": "The handle wrap stays snug between liftings now that the hooks pad the wrap ties, and the stories still run longer than the ladlefuls. Five Rootbark for ties along the wrap hooks, so each wrap rests known between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_rail_hook_ties": {"giver": "barley", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_hook_rail_ties"], "coins": 350, "xp": 930, "reward": {"potion_red": 3},
		"ask": "Each tie rests known between lanterns along the hook rail now, and resting feet stay dry above the cold ground. Five Rootbark for ties along the rail hooks, so no tie swings loose when the orchard wind gets playful — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_rail_hook_ties": {"giver": "bramble", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_rail_tie_hooks"], "coins": 350, "xp": 890, "reward": {"stew": 3},
		"ask": "No tag drifts when the sorting basket is lifted warm now that the hooks stand along the rail ties, folded once with thanks tucked in the cuff. Five Gale Feathers to pad ties along the rail hooks, so spare tags wait soft and dry — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_hook_tie_rails": {"giver": "morel", "name": "Rails Beside the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_rail_hook_ties"], "coins": 400, "xp": 1010, "reward": {"tonic": 3},
		"ask": "Each tie keeps its own place between readings along the rail hooks now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad rails beside the hook ties, so spare ties rest even between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_rail_hook_ties": {"giver": "wick", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_hook_rail_ties"], "coins": 370, "xp": 1070, "reward": {"potion_blue": 3},
		"ask": "The hooks hang soft and even for walkers who settle warm a moment along the hook rail now, and bell and lamp still agree about the path. Five Rootbark for ties along the rail hooks, so each cover tie rests known — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tie_hook_rails": {"giver": "frost", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_tie_rail_hooks"], "coins": 380, "xp": 1150, "reward": {"tonic": 3},
		"ask": "Cloths hang even through the coldest evenings along the tie rail hooks now, and the snow still keeps its own counsel. Five Rootbark for rails beside the tie hooks, so each cloth keeps its place beside the cup rail through the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tie_hook_rails": {"giver": "cog", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_hook_tie_rail"], "coins": 560, "xp": 1220, "reward": {"tonic": 3},
		"ask": "Spare lids and cloths wait known and handy beside the hook tie rail now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm rails beside the tie hooks, so nothing small wanders between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-second asks
	# (wave 67): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-second ask after their twenty-first, carrying
	# the rail hooks, the wrap hooks, the rail hooks, the rail
	# hooks, the hook ties, the rail hooks, the tie hooks and
	# the tie hooks one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_tie_hook_rails": {"giver": "tansy", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_rail_hook_ties"], "coins": 320, "xp": 920, "reward": {"tonic": 3},
		"ask": "Each tie rests soft and known between warmings along the rail hooks now, and the forge light still walks everyone home. Five Rootbark for rails beside the tie hooks, so no tie swings loose beside the brazier — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_hook_tie_wraps": {"giver": "puddle", "name": "Wraps Along the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_wrap_hook_ties"], "coins": 330, "xp": 930, "reward": {"potion_blue": 3},
		"ask": "Each wrap rests known between pours along the wrap hooks now, and the stories still run longer than the ladlefuls. Five Gale Feathers to pad wraps along the hook ties, so the handle wrap stays snug between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_tie_hook_rails": {"giver": "barley", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_rail_hook_ties"], "coins": 360, "xp": 960, "reward": {"potion_red": 3},
		"ask": "No tie swings loose when the orchard wind gets playful along the rail hooks now, and resting feet stay dry above the cold ground. Five Gale Feathers to pad rails beside the tie hooks, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_hook_tie_rails": {"giver": "bramble", "name": "Rails Beside the Hook Ties", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_rail_hook_ties"], "coins": 360, "xp": 920, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry along the rail hooks now, folded once with thanks tucked in the cuff. Five Rootbark for rails beside the hook ties, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_rail_tie_hook_rails": {"giver": "morel", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_hook_tie_rails"], "coins": 410, "xp": 1040, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings beside the hook ties now, and the steeping caps still glow brighter after rain, as they do. Five Rootbark for rails beside the tie hooks, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_tie_hook_rails": {"giver": "wick", "name": "Rails Beside the Tie Hooks", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_rail_hook_ties"], "coins": 380, "xp": 1100, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known along the rail hooks now, and bell and lamp still agree about the path. Five Gale Feathers to pad rails beside the tie hooks, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_hook_tie_rails": {"giver": "frost", "name": "Rails Beside the Hook Ties", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_tie_hook_rails"], "coins": 390, "xp": 1180, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold beside the tie hooks now, and the snow still keeps its own counsel. Five Gale Feathers to pad rails beside the hook ties, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_rail_hook_ties": {"giver": "cog", "name": "Ties Along the Rail Hooks", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tie_hook_rails"], "coins": 570, "xp": 1250, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings beside the tie hooks now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm ties along the rail hooks, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-third asks
	# (wave 69): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-third ask after their twenty-second, carrying
	# the rail ties, the tie wraps, the rail ties, the tie
	# rails, the tie rails, the rail ties, the rail ties and
	# the tie rails one neighbourly step further. Existing
	# givers/materials/rewards only; no new quest fields (no
	# save-format change); no old question settled; Chorlings
	# free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_tie_row": {"giver": "tansy", "name": "Rail Ties by the Brazier Stool", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_tie_hook_rails"], "coins": 330, "xp": 950, "reward": {"tonic": 3},
		"ask": "No tie swings loose beside the brazier now that the rails rest beside the tie hooks, and the forge light still walks everyone home. Five Gale Feathers to pad rail ties along the hooks, so each tie rests soft and known between warmings — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_wrap_tie_row": {"giver": "puddle", "name": "Tie Wraps by the Cauldron", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_hook_tie_wraps"], "coins": 340, "xp": 960, "reward": {"potion_blue": 3},
		"ask": "The handle wrap stays snug between liftings now that the ties pad the hook wraps, and the stories still run longer than the ladlefuls. Five Rootbark for tie wraps along the hooks, so each wrap rests known between pours — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_hook_tie_row": {"giver": "barley", "name": "Rail Ties by the Gate Bench", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_tie_hook_rails"], "coins": 370, "xp": 990, "reward": {"potion_red": 3},
		"ask": "Each tie rests known between lanterns beside the tie hook rails now, and resting feet stay dry above the cold ground. Five Rootbark for rail ties along the hooks, so no tie swings loose when the orchard wind gets playful — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_rail_tie_row": {"giver": "bramble", "name": "Tie Rails by the Glove Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_hook_tie_rails"], "coins": 370, "xp": 950, "reward": {"stew": 3},
		"ask": "No tag drifts when the sorting basket is lifted warm now that the rails stand along the hook ties, folded once with thanks tucked in the cuff. Five Gale Feathers to pad tie rails along the hooks, so spare tags wait soft and dry — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_hook_tie_row": {"giver": "morel", "name": "Tie Rails by the Hearth Shelf", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_rail_tie_hook_rails"], "coins": 420, "xp": 1070, "reward": {"tonic": 3},
		"ask": "Each tie keeps its own place between readings beside the tie hook rails now, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to pad tie rails along the hooks, so spare ties rest even between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_rail_tie_row": {"giver": "wick", "name": "Rail Ties by the Fog Bell", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_tie_hook_rails"], "coins": 390, "xp": 1130, "reward": {"potion_blue": 3},
		"ask": "The hooks hang soft and even for walkers who settle warm a moment beside the tie hook rails now, and bell and lamp still agree about the path. Five Rootbark for rail ties along the hooks, so each cover tie rests known — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tie_hook_row": {"giver": "frost", "name": "Rail Ties by the Frost Kettle", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_hook_tie_rails"], "coins": 400, "xp": 1210, "reward": {"tonic": 3},
		"ask": "Cloths hang even through the coldest evenings along the hook tie rails now, and the snow still keeps its own counsel. Five Rootbark for rail ties along the hooks, so each cloth keeps its place beside the cup rail through the cold — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_rail_tie_row": {"giver": "cog", "name": "Tie Rails by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_rail_hook_ties"], "coins": 580, "xp": 1280, "reward": {"tonic": 3},
		"ask": "Spare lids and cloths wait known and handy along the rail hook ties now, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm tie rails along the hooks, so nothing small wanders between tinkerings — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-fourth asks
	# (wave 71): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-fourth ask after their twenty-third, carrying
	# the tie row one neighbourly step further to its hooks.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_tie_row_hooks": {"giver": "tansy", "name": "Hooks Along the Tie Row", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_hook_tie_row"], "coins": 340, "xp": 980, "reward": {"tonic": 3},
		"ask": "Each rail tie rests soft and known between warmings beside the brazier now that the row stands along the stool hooks, and the forge light still walks everyone home. Five Rootbark to pad hooks along the tie row, so no tie swings loose beside the warm stool — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_tie_row_hooks": {"giver": "puddle", "name": "Row Hooks by the Cauldron", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_wrap_tie_row"], "coins": 350, "xp": 990, "reward": {"potion_blue": 3},
		"ask": "Each tie wrap rests known between pours now that the row stands along the cauldron hooks, and the stories still run longer than the ladlefuls. Five Gale Feathers to pad row hooks by the cauldron, so each wrap hangs soft between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_tie_row_hooks": {"giver": "barley", "name": "Row Hooks by the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_hook_tie_row"], "coins": 380, "xp": 1020, "reward": {"potion_red": 3},
		"ask": "No tie swings loose when the orchard wind gets playful now that the row stands along the bench hooks, and resting feet stay dry above the cold ground. Five Gale Feathers to pad row hooks by the gate bench, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_tie_row_hooks": {"giver": "bramble", "name": "Row Hooks by the Glove Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_rail_tie_row"], "coins": 380, "xp": 980, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry now that the row stands along the glove rail hooks, folded once with thanks tucked in the cuff. Five Rootbark to pad row hooks by the glove rail, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_tie_row_hooks": {"giver": "morel", "name": "Row Hooks by the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_hook_tie_row"], "coins": 430, "xp": 1100, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings now that the row stands along the hearth shelf hooks, and the steeping caps still glow brighter after rain, as they do. Five Rootbark to pad row hooks by the hearth shelf, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_tie_row_hooks": {"giver": "wick", "name": "Row Hooks by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_rail_tie_row"], "coins": 400, "xp": 1160, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known now that the row stands along the fog bell hooks, and bell and lamp still agree about the path. Five Gale Feathers to pad row hooks by the fog bell, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_tie_row_hooks": {"giver": "frost", "name": "Row Hooks by the Frost Kettle", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_tie_hook_row"], "coins": 410, "xp": 1240, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold now that the row stands along the kettle hooks, and the snow still keeps its own counsel. Five Gale Feathers to pad row hooks by the frost kettle, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_tie_row_hooks": {"giver": "cog", "name": "Row Hooks by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_rail_tie_row"], "coins": 590, "xp": 1310, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings now that the row stands along the lantern stand hooks, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm row hooks by the lantern stand, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-fifth asks
	# (wave 73): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-fifth ask after their twenty-fourth, tying the
	# row hooks one neighbourly step further along the row.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_row_hook_ties": {"giver": "tansy", "name": "Hooks Tied Along the Row", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_tie_row_hooks"], "coins": 350, "xp": 1010, "reward": {"tonic": 3},
		"ask": "Each tie rests soft and known between warmings beside the brazier now that the hooks stand along the tie row, and the forge light still walks everyone home. Five Gale Feathers to tie hooks along the row, so no hook swings loose beside the warm stool — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_row_hook_ties": {"giver": "puddle", "name": "Row Hook Ties by the Cauldron", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_tie_row_hooks"], "coins": 360, "xp": 1020, "reward": {"potion_blue": 3},
		"ask": "Each wrap rests known between pours now that the hooks stand along the cauldron row, and the stories still run longer than the ladlefuls. Five Rootbark to tie row hooks by the cauldron, so each wrap hangs soft between liftings — a brew judged by its bubbles deserves company, and nobody leaves before the lantern light walks them home."},
	"barley_gate_bench_row_hook_ties": {"giver": "barley", "name": "Row Hook Ties by the Gate Bench", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_tie_row_hooks"], "coins": 390, "xp": 1050, "reward": {"potion_red": 3},
		"ask": "No hook swings loose when the orchard wind gets playful now that the hooks stand along the bench row, and resting feet stay dry above the cold ground. Five Rootbark to tie row hooks by the gate bench, so each tie rests known between lanterns — a keeper climbs careful, and the orchard should hold its warm light for guests as well as kin."},
	"bramble_glove_row_hook_ties": {"giver": "bramble", "name": "Row Hook Ties by the Glove Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_tie_row_hooks"], "coins": 390, "xp": 1010, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry now that the hooks stand along the glove rail row, folded once with thanks tucked in the cuff. Five Gale Feathers to tie row hooks by the glove rail, so no tag drifts when the sorting basket is lifted warm — late arrivals should find the light on, warm and a little like home."},
	"morel_hearth_shelf_row_hook_ties": {"giver": "morel", "name": "Row Hook Ties by the Hearth Shelf", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_tie_row_hooks"], "coins": 440, "xp": 1130, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings now that the hooks stand along the hearth shelf row, and the steeping caps still glow brighter after rain, as they do. Five Gale Feathers to tie row hooks by the hearth shelf, so each tie keeps its own place between readings — gatherers take what is offered, never all of it, and the glow marks the path home."},
	"wick_fog_bell_row_hook_ties": {"giver": "wick", "name": "Row Hook Ties by the Fog Bell", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_tie_row_hooks"], "coins": 410, "xp": 1190, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known now that the hooks stand along the fog bell row, and bell and lamp still agree about the path. Five Rootbark to tie row hooks by the fog bell, so the hooks hang soft and even for walkers who settle warm a moment — keep to the lanterns, listen for the bell, and the light will see you home."},
	"frost_kettle_row_hook_ties": {"giver": "frost", "name": "Row Hook Ties by the Frost Kettle", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_tie_row_hooks"], "coins": 420, "xp": 1270, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold now that the hooks stand along the kettle row, and the snow still keeps its own counsel. Five Rootbark to tie row hooks by the frost kettle, so cloths hang even through the coldest evenings — hear what I hear, or hear nothing at all, and still step in to a warm hearth."},
	"cog_lantern_stand_row_hook_ties": {"giver": "cog", "name": "Row Hook Ties by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tie_row_hooks"], "coins": 600, "xp": 1340, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings now that the hooks stand along the lantern stand row, and every small tool rests in reach beneath the reading lamp. Five Drumsparks to warm row hook ties by the lantern stand, so spare lids and cloths wait known and handy — free power is best shared warm, and a steady light makes for a safe walk home."},
	# Chapter I core + guardian-road keepers twenty-sixth asks
	# (wave 75): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-sixth ask after their twenty-fifth, tying the
	# row hooks one neighbourly step further along the row.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_row_tie_hooks": {"giver": "tansy", "name": "Tie Hooks Along the Row", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_row_hook_ties"], "coins": 360, "xp": 1040, "reward": {"tonic": 3},
		"ask": "The ties rest soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Rootbark for tie hooks along the row, so each tie hangs known beside the warm stool — bells remember kind hands, and kind hands rest warm."},
	"puddle_cauldron_row_tie_hooks": {"giver": "puddle", "name": "Row Tie Hooks by the Cauldron", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_row_hook_ties"], "coins": 370, "xp": 1050, "reward": {"potion_blue": 3},
		"ask": "The ties rest known between pours now, and the stories still run longer than the ladlefuls by the cauldron. Five Gale Feathers for row tie hooks by the cauldron, so each wrap hangs soft above the warm steam — supper remembers kind hands, and kind hands rest warm."},
	"barley_gate_bench_row_tie_hooks": {"giver": "barley", "name": "Row Tie Hooks by the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_row_hook_ties"], "coins": 400, "xp": 1080, "reward": {"potion_red": 3},
		"ask": "No tie swings loose when the orchard wind gets playful now, and resting feet stay dry above the cold ground by the gate bench. Five Gale Feathers for row tie hooks by the gate bench, so each resting place stays known — the gate lamp remembers kind hands, and kind hands rest warm."},
	"bramble_glove_row_tie_hooks": {"giver": "bramble", "name": "Row Tie Hooks by the Glove Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_row_hook_ties"], "coins": 400, "xp": 1040, "reward": {"stew": 3},
		"ask": "Spare tags wait soft and dry along the glove rail now, folded once with thanks tucked in the cuff. Five Rootbark for row tie hooks by the glove rail, so no tag drifts when the sorting wind visits — the rail lamp remembers kind hands, and kind hands rest warm."},
	"morel_hearth_shelf_row_tie_hooks": {"giver": "morel", "name": "Row Tie Hooks by the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_row_hook_ties"], "coins": 450, "xp": 1160, "reward": {"tonic": 3},
		"ask": "Spare ties rest even between readings now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Rootbark for row tie hooks by the hearth shelf, so each reading keeps its place — the hearth light remembers kind hands, and kind hands rest warm."},
	"wick_fog_bell_row_tie_hooks": {"giver": "wick", "name": "Row Tie Hooks by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_row_hook_ties"], "coins": 420, "xp": 1220, "reward": {"potion_blue": 3},
		"ask": "Each cover tie rests known along the fog bell row now, and bell and lamp still agree about the path home. Five Gale Feathers for row tie hooks by the fog bell, so the ties hang soft and even for walkers — the bell light remembers kind hands, and kind hands rest warm."},
	"frost_kettle_row_tie_hooks": {"giver": "frost", "name": "Row Tie Hooks by the Frost Kettle", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_row_hook_ties"], "coins": 430, "xp": 1300, "reward": {"tonic": 3},
		"ask": "Each cloth keeps its place beside the cup rail through the cold now, and the snow still keeps its own counsel by the frost kettle. Five Gale Feathers for row tie hooks by the frost kettle, so cold hands find warmth waiting — the kettle lamp remembers kind hands, and kind hands rest warm."},
	"cog_lantern_stand_row_tie_hooks": {"giver": "cog", "name": "Row Tie Hooks by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_row_hook_ties"], "coins": 610, "xp": 1370, "reward": {"tonic": 3},
		"ask": "Nothing small wanders between tinkerings now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks to warm row tie hooks by the lantern stand, so each tie glows known in the lamplight — the stand light remembers kind hands, and kind hands rest warm."},
	# Chapter I core + guardian-road keepers twenty-seventh asks
	# (wave 77): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-seventh ask after their twenty-sixth, carrying
	# the tie hooks one neighbourly step further along the row.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_tie_rows": {"giver": "tansy", "name": "Hook Tie Rows by the Brazier Stool", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_row_tie_hooks"], "coins": 370, "xp": 1070, "reward": {"tonic": 3},
		"ask": "The tie hooks rest soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Gale Feathers for hook tie rows by the brazier stool, so each tie hangs known beside the warm stool — kind hands are remembered here, and kind hands rest warm."},
	"puddle_cauldron_hook_tie_rows": {"giver": "puddle", "name": "Hook Tie Rows by the Cauldron", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_row_tie_hooks"], "coins": 380, "xp": 1080, "reward": {"potion_blue": 3},
		"ask": "The tie hooks rest soft and even along the row now, and the stories still run longer than the ladlefuls by the cauldron. Five Rootbark for hook tie rows by the cauldron, so each wrap hangs soft above the warm steam — kind hands are remembered here, and kind hands rest warm."},
	"barley_gate_bench_hook_tie_rows": {"giver": "barley", "name": "Hook Tie Rows by the Gate Bench", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_row_tie_hooks"], "coins": 410, "xp": 1110, "reward": {"potion_red": 3},
		"ask": "The tie hooks rest soft and even along the row now, and resting feet stay dry above the cold ground by the gate bench. Five Rootbark for hook tie rows by the gate bench, so each resting place stays known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	"bramble_glove_hook_tie_rows": {"giver": "bramble", "name": "Hook Tie Rows by the Glove Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_row_tie_hooks"], "coins": 410, "xp": 1070, "reward": {"stew": 3},
		"ask": "The tie hooks rest soft and even along the row now, and spare tags wait soft and dry along the glove rail, folded once with thanks tucked in the cuff. Five Gale Feathers for hook tie rows by the glove rail, so no tag drifts when the sorting wind visits — kind hands are remembered here, and kind hands rest warm."},
	"morel_hearth_shelf_hook_tie_rows": {"giver": "morel", "name": "Hook Tie Rows by the Hearth Shelf", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_row_tie_hooks"], "coins": 460, "xp": 1190, "reward": {"tonic": 3},
		"ask": "The tie hooks rest soft and even along the row now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Gale Feathers for hook tie rows by the hearth shelf, so each reading keeps its place by the hearth light — kind hands are remembered here, and kind hands rest warm."},
	"wick_fog_bell_hook_tie_rows": {"giver": "wick", "name": "Hook Tie Rows by the Fog Bell", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_row_tie_hooks"], "coins": 430, "xp": 1250, "reward": {"potion_blue": 3},
		"ask": "The tie hooks rest soft and even along the row now, and bell and lamp still agree about the path home. Five Rootbark for hook tie rows by the fog bell, so the ties hang soft and even for walkers — kind hands are remembered here, and kind hands rest warm."},
	"frost_kettle_hook_tie_rows": {"giver": "frost", "name": "Hook Tie Rows by the Frost Kettle", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_row_tie_hooks"], "coins": 440, "xp": 1330, "reward": {"tonic": 3},
		"ask": "The tie hooks rest soft and even along the row now, and the snow still keeps its own counsel by the frost kettle. Five Rootbark for hook tie rows by the frost kettle, so cold hands find warmth waiting by the cup rail — kind hands are remembered here, and kind hands rest warm."},
	"cog_lantern_stand_hook_tie_rows": {"giver": "cog", "name": "Hook Tie Rows by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_row_tie_hooks"], "coins": 620, "xp": 1400, "reward": {"tonic": 3},
		"ask": "The tie hooks rest soft and even along the row now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks to warm hook tie rows by the lantern stand, so each tie glows known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	# Chapter I core + guardian-road keepers twenty-eighth asks
	# (wave 79): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-eighth ask after their twenty-seventh, carrying
	# the hook tie rows one neighbourly step further along.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_tie_hook_rows": {"giver": "tansy", "name": "Tie Hook Rows by the Brazier Stool", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_hook_tie_rows"], "coins": 380, "xp": 1100, "reward": {"tonic": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Rootbark for tie hook rows by the brazier stool, so each tie hangs known beside the warm stool — kind hands are remembered here, and kind hands rest warm."},
	"puddle_cauldron_tie_hook_rows": {"giver": "puddle", "name": "Tie Hook Rows by the Cauldron", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_hook_tie_rows"], "coins": 390, "xp": 1110, "reward": {"potion_blue": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and the stories still run longer than the ladlefuls by the cauldron. Five Gale Feathers for tie hook rows by the cauldron, so each wrap hangs soft above the warm steam — kind hands are remembered here, and kind hands rest warm."},
	"barley_gate_bench_tie_hook_rows": {"giver": "barley", "name": "Tie Hook Rows by the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_hook_tie_rows"], "coins": 420, "xp": 1140, "reward": {"potion_red": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and resting feet stay dry above the cold ground by the gate bench. Five Gale Feathers for tie hook rows by the gate bench, so each resting place stays known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	"bramble_glove_tie_hook_rows": {"giver": "bramble", "name": "Tie Hook Rows by the Glove Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_hook_tie_rows"], "coins": 420, "xp": 1100, "reward": {"stew": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and spare tags wait soft and dry along the glove rail, folded once with thanks tucked in the cuff. Five Rootbark for tie hook rows by the glove rail, so no tag drifts when the sorting wind visits — kind hands are remembered here, and kind hands rest warm."},
	"morel_hearth_shelf_tie_hook_rows": {"giver": "morel", "name": "Tie Hook Rows by the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_hook_tie_rows"], "coins": 470, "xp": 1220, "reward": {"tonic": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Rootbark for tie hook rows by the hearth shelf, so each reading keeps its place by the hearth light — kind hands are remembered here, and kind hands rest warm."},
	"wick_fog_bell_tie_hook_rows": {"giver": "wick", "name": "Tie Hook Rows by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_hook_tie_rows"], "coins": 440, "xp": 1280, "reward": {"potion_blue": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and bell and lamp still agree about the path home. Five Gale Feathers for tie hook rows by the fog bell, so the ties hang soft and even for walkers — kind hands are remembered here, and kind hands rest warm."},
	"frost_kettle_tie_hook_rows": {"giver": "frost", "name": "Tie Hook Rows by the Frost Kettle", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_hook_tie_rows"], "coins": 450, "xp": 1360, "reward": {"tonic": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and the snow still keeps its own counsel by the frost kettle. Five Gale Feathers for tie hook rows by the frost kettle, so cold hands find warmth waiting by the cup rail — kind hands are remembered here, and kind hands rest warm."},
	"cog_lantern_stand_tie_hook_rows": {"giver": "cog", "name": "Tie Hook Rows by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_hook_tie_rows"], "coins": 630, "xp": 1430, "reward": {"tonic": 3},
		"ask": "The hook tie rows rest soft and even along the row now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks to warm tie hook rows by the lantern stand, so each tie glows known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	# Chapter I core + guardian-road keepers twenty-ninth asks
	# (wave 81): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a twenty-ninth ask after their twenty-eighth, carrying
	# the tie hook rows one neighbourly step further along.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_row_ties": {"giver": "tansy", "name": "Hook Row Ties by the Brazier Stool", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_tie_hook_rows"], "coins": 390, "xp": 1130, "reward": {"tonic": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Rootbark for hook row ties by the brazier stool, so each tie hangs known beside the warm stool — kind hands are remembered here, and kind hands rest warm."},
	"puddle_cauldron_hook_row_ties": {"giver": "puddle", "name": "Hook Row Ties by the Cauldron", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_tie_hook_rows"], "coins": 400, "xp": 1140, "reward": {"potion_blue": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and the stories still run longer than the ladlefuls by the cauldron. Five Gale Feathers for hook row ties by the cauldron, so each wrap hangs soft above the warm steam — kind hands are remembered here, and kind hands rest warm."},
	"barley_gate_bench_hook_row_ties": {"giver": "barley", "name": "Hook Row Ties by the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_tie_hook_rows"], "coins": 430, "xp": 1170, "reward": {"potion_red": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and resting feet stay dry above the cold ground by the gate bench. Five Gale Feathers for hook row ties by the gate bench, so each resting place stays known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	"bramble_glove_hook_row_ties": {"giver": "bramble", "name": "Hook Row Ties by the Glove Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_tie_hook_rows"], "coins": 430, "xp": 1130, "reward": {"stew": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and spare tags wait soft and dry along the glove rail, folded once with thanks tucked in the cuff. Five Rootbark for hook row ties by the glove rail, so no tag drifts when the sorting wind visits — kind hands are remembered here, and kind hands rest warm."},
	"morel_hearth_shelf_hook_row_ties": {"giver": "morel", "name": "Hook Row Ties by the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_tie_hook_rows"], "coins": 480, "xp": 1250, "reward": {"tonic": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Rootbark for hook row ties by the hearth shelf, so each reading keeps its place by the hearth light — kind hands are remembered here, and kind hands rest warm."},
	"wick_fog_bell_hook_row_ties": {"giver": "wick", "name": "Hook Row Ties by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_tie_hook_rows"], "coins": 450, "xp": 1310, "reward": {"potion_blue": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and bell and lamp still agree about the path home. Five Gale Feathers for hook row ties by the fog bell, so the ties hang soft and even for walkers — kind hands are remembered here, and kind hands rest warm."},
	"frost_kettle_hook_row_ties": {"giver": "frost", "name": "Hook Row Ties by the Frost Kettle", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_tie_hook_rows"], "coins": 460, "xp": 1390, "reward": {"tonic": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and the snow still keeps its own counsel by the frost kettle. Five Gale Feathers for hook row ties by the frost kettle, so cold hands find warmth waiting by the cup rail — kind hands are remembered here, and kind hands rest warm."},
	"cog_lantern_stand_hook_row_ties": {"giver": "cog", "name": "Hook Row Ties by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_tie_hook_rows"], "coins": 640, "xp": 1460, "reward": {"tonic": 3},
		"ask": "The tie hook rows rest soft and even along the row now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks for hook row ties by the lantern stand, so each tie glows known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	# Chapter I core + guardian-road keepers thirtieth asks
	# (wave 83): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a thirtieth ask after their twenty-ninth, carrying
	# the hook row ties one neighbourly step further along.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_hook_row_tie": {"giver": "tansy", "name": "Hook Row Tie by the Brazier Stool", "kind": "bring", "target": "feather", "count": 5, "after": ["tansy_brazier_stool_hook_row_ties"], "coins": 400, "xp": 1160, "reward": {"tonic": 3},
		"ask": "The hook row ties rest soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Gale Feathers for hook row ties by the brazier stool, so each hook hangs known beside the warm stool — kind hands are remembered here, and kind hands rest warm."},
	"puddle_cauldron_hook_row_tie": {"giver": "puddle", "name": "Hook Row Tie by the Cauldron", "kind": "bring", "target": "bark", "count": 5, "after": ["puddle_cauldron_hook_row_ties"], "coins": 410, "xp": 1170, "reward": {"potion_blue": 3},
		"ask": "The hook row ties rest soft and even along the row now, and the stories still run longer than the ladlefuls by the cauldron. Five Rootbark for hook row ties by the cauldron, so each wrap hangs soft above the warm steam — kind hands are remembered here, and kind hands rest warm."},
	"barley_gate_bench_hook_row_tie": {"giver": "barley", "name": "Hook Row Tie by the Gate Bench", "kind": "bring", "target": "bark", "count": 5, "after": ["barley_gate_bench_hook_row_ties"], "coins": 440, "xp": 1200, "reward": {"potion_red": 3},
		"ask": "The hook row ties rest soft and even along the row now, and resting feet stay dry above the cold ground by the gate bench. Five Rootbark for hook row ties by the gate bench, so each resting place stays known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	"bramble_glove_hook_row_tie": {"giver": "bramble", "name": "Hook Row Tie by the Glove Rail", "kind": "bring", "target": "feather", "count": 5, "after": ["bramble_glove_hook_row_ties"], "coins": 440, "xp": 1160, "reward": {"stew": 3},
		"ask": "The hook row ties rest soft and even along the row now, and spare tags wait soft and dry along the glove rail, folded once with thanks tucked in the cuff. Five Gale Feathers for hook row ties by the glove rail, so no tag drifts when the sorting wind visits — kind hands are remembered here, and kind hands rest warm."},
	"morel_hearth_shelf_hook_row_tie": {"giver": "morel", "name": "Hook Row Tie by the Hearth Shelf", "kind": "bring", "target": "feather", "count": 5, "after": ["morel_hearth_shelf_hook_row_ties"], "coins": 490, "xp": 1280, "reward": {"tonic": 3},
		"ask": "The hook row ties rest soft and even along the row now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Gale Feathers for hook row ties by the hearth shelf, so each reading keeps its place by the hearth light — kind hands are remembered here, and kind hands rest warm."},
	"wick_fog_bell_hook_row_tie": {"giver": "wick", "name": "Hook Row Tie by the Fog Bell", "kind": "bring", "target": "bark", "count": 5, "after": ["wick_fog_bell_hook_row_ties"], "coins": 460, "xp": 1340, "reward": {"potion_blue": 3},
		"ask": "The hook row ties rest soft and even along the row now, and bell and lamp still agree about the path home. Five Rootbark for hook row ties by the fog bell, so the hooks hang soft and even for walkers — kind hands are remembered here, and kind hands rest warm."},
	"frost_kettle_hook_row_tie": {"giver": "frost", "name": "Hook Row Tie by the Frost Kettle", "kind": "bring", "target": "bark", "count": 5, "after": ["frost_kettle_hook_row_ties"], "coins": 470, "xp": 1420, "reward": {"tonic": 3},
		"ask": "The hook row ties rest soft and even along the row now, and the snow still keeps its own counsel by the frost kettle. Five Rootbark for hook row ties by the frost kettle, so cold hands find warmth waiting by the cup rail — kind hands are remembered here, and kind hands rest warm."},
	"cog_lantern_stand_hook_row_tie": {"giver": "cog", "name": "Hook Row Tie by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_hook_row_ties"], "coins": 650, "xp": 1490, "reward": {"tonic": 3},
		"ask": "The hook row ties rest soft and even along the row now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks to warm hook row ties by the lantern stand, so each hook glows known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	# Chapter I core + guardian-road keepers thirty-first asks
	# (wave 85): the Chimecross core (tansy/puddle/barley/
	# bramble) and the keepers (morel/wick/frost/cog) each give
	# a thirty-first ask after their thirtieth, carrying
	# the hook row tie one neighbourly step further along.
	# Existing givers/materials/rewards only; no new quest
	# fields (no save-format change); no old question settled;
	# Chorlings free; every ask ends on light/home/warm.
	"tansy_brazier_stool_row_hook_tie": {"giver": "tansy", "name": "Row Hook Tie by the Brazier Stool", "kind": "bring", "target": "bark", "count": 5, "after": ["tansy_brazier_stool_hook_row_tie"], "coins": 410, "xp": 1190, "reward": {"tonic": 3},
		"ask": "The hook row tie rests soft and even along the row now, and the forge light still walks everyone home past the brazier. Five Rootbark for row hook ties by the brazier stool, so each tie hangs known beside the warm stool — kind hands are remembered here, and kind hands rest warm."},
	"puddle_cauldron_row_hook_tie": {"giver": "puddle", "name": "Row Hook Tie by the Cauldron", "kind": "bring", "target": "feather", "count": 5, "after": ["puddle_cauldron_hook_row_tie"], "coins": 420, "xp": 1200, "reward": {"potion_blue": 3},
		"ask": "The hook row tie rests soft and even along the row now, and the stories still run longer than the ladlefuls by the cauldron. Five Gale Feathers for row hook ties by the cauldron, so each wrap hangs soft above the warm steam — kind hands are remembered here, and kind hands rest warm."},
	"barley_gate_bench_row_hook_tie": {"giver": "barley", "name": "Row Hook Tie by the Gate Bench", "kind": "bring", "target": "feather", "count": 5, "after": ["barley_gate_bench_hook_row_tie"], "coins": 450, "xp": 1230, "reward": {"potion_red": 3},
		"ask": "The hook row tie rests soft and even along the row now, and resting feet stay dry above the cold ground by the gate bench. Five Gale Feathers for row hook ties by the gate bench, so each resting place stays known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
	"bramble_glove_row_hook_tie": {"giver": "bramble", "name": "Row Hook Tie by the Glove Rail", "kind": "bring", "target": "bark", "count": 5, "after": ["bramble_glove_hook_row_tie"], "coins": 450, "xp": 1190, "reward": {"stew": 3},
		"ask": "The hook row tie rests soft and even along the row now, and spare tags wait soft and dry along the glove rail, folded once with thanks tucked in the cuff. Five Rootbark for row hook ties by the glove rail, so no tag drifts when the sorting wind visits — kind hands are remembered here, and kind hands rest warm."},
	"morel_hearth_shelf_row_hook_tie": {"giver": "morel", "name": "Row Hook Tie by the Hearth Shelf", "kind": "bring", "target": "bark", "count": 5, "after": ["morel_hearth_shelf_hook_row_tie"], "coins": 500, "xp": 1310, "reward": {"tonic": 3},
		"ask": "The hook row tie rests soft and even along the row now, and the steeping caps still glow brighter after rain, as they do, by the hearth shelf. Five Rootbark for row hook ties by the hearth shelf, so each reading keeps its place by the hearth light — kind hands are remembered here, and kind hands rest warm."},
	"wick_fog_bell_row_hook_tie": {"giver": "wick", "name": "Row Hook Tie by the Fog Bell", "kind": "bring", "target": "feather", "count": 5, "after": ["wick_fog_bell_hook_row_tie"], "coins": 470, "xp": 1370, "reward": {"potion_blue": 3},
		"ask": "The hook row tie rests soft and even along the row now, and bell and lamp still agree about the path home. Five Gale Feathers for row hook ties by the fog bell, so the hooks hang soft and even for walkers — kind hands are remembered here, and kind hands rest warm."},
	"frost_kettle_row_hook_tie": {"giver": "frost", "name": "Row Hook Tie by the Frost Kettle", "kind": "bring", "target": "feather", "count": 5, "after": ["frost_kettle_hook_row_tie"], "coins": 480, "xp": 1450, "reward": {"tonic": 3},
		"ask": "The hook row tie rests soft and even along the row now, and the snow still keeps its own counsel by the frost kettle. Five Gale Feathers for row hook ties by the frost kettle, so cold hands find warmth waiting by the cup rail — kind hands are remembered here, and kind hands rest warm."},
	"cog_lantern_stand_row_hook_tie": {"giver": "cog", "name": "Row Hook Tie by the Lantern Stand", "kind": "bring", "target": "spark", "count": 5, "after": ["cog_lantern_stand_hook_row_tie"], "coins": 660, "xp": 1520, "reward": {"tonic": 3},
		"ask": "The hook row tie rests soft and even along the row now, and every small tool rests in reach beneath the reading lamp by the lantern stand. Five Drumsparks to warm row hook ties by the lantern stand, so each hook glows known in the lamplight — kind hands are remembered here, and kind hands rest warm."},
}

## The board offers these in turn, forever.
const BOUNTIES := [
	{"name": "Bounty: Discords", "kind": "kill", "target": "discord", "count": 3, "coins": 180, "xp": 300, "reward": {}},
	{"name": "Bounty: Root Wardens", "kind": "kill", "target": "golem", "count": 5, "coins": 140, "xp": 250, "reward": {}},
	{"name": "Bounty: Gale Flutterers", "kind": "kill", "target": "bat", "count": 4, "coins": 90, "xp": 180, "reward": {"feather": 3}},
]

static func count(flags: Dictionary, id: String) -> int:
	if id in STORY_ITEMS:
		return int(flags[id])
	return int(flags.bag.get(id, 0))

static func add(flags: Dictionary, id: String, n: int) -> void:
	if id in STORY_ITEMS:
		flags[id] = maxi(0, int(flags[id]) + n)
		return
	var left := count(flags, id) + n
	if left > 0:
		flags.bag[id] = left
	else:
		flags.bag.erase(id)

static func category(id: String) -> String:
	var slot: String = ITEMS[id].get("slot", "")
	return {"weapon": "Weapons", "armour": "Armour", "head": "Armour", "gloves": "Armour", "boots": "Armour", "": "Supplies"}.get(slot, "Trinkets")

## Everything of one slot that is worn or in the bag.
static func owned(flags: Dictionary, slot: String) -> Array:
	return ITEMS.keys().filter(func(id): return ITEMS[id].get("slot", "") == slot and (flags.gear.get(slot, "") == id or count(flags, id) > 0))

static func sell_price(id: String) -> int:
	return int(ITEMS[id].value * 0.4)

const ORIGINAL_WEARABLE_SETS := {
	"chimecross_seedkeeper": {"name": "Seedkeeper","region": "chimecross","archetype": "light","pieces": {"armour": "chimecross_seedkeeper_vest","head": "chimecross_bellflower_cap","cloak": "chimecross_petalshawl","boots": "chimecross_rootstep_shoes"}},
	"chimecross_reedrunner": {"name": "Reedrunner","region": "chimecross","archetype": "medium","pieces": {"armour": "chimecross_reedrunner_harness","head": "chimecross_reedrunner_browband","cloak": "chimecross_reedrunner_rollcape","boots": "chimecross_reedrunner_striders"}},
	"chimecross_oakbell": {"name": "Oakbell","region": "chimecross","archetype": "heavy","pieces": {"armour": "chimecross_oakbell_cuirass","head": "chimecross_oakbell_helm","cloak": "chimecross_oakbell_backshield","boots": "chimecross_oakbell_sabatons"}},
	"innerroads_kiteweaver": {"name": "Kiteweaver","region": "innerroads","archetype": "light","pieces": {"armour": "innerroads_kiteweaver_tunic","head": "innerroads_kitecrest","cloak": "innerroads_sailwing","boots": "innerroads_rimeclasp_sandals"}},
	"innerroads_rimeglass": {"name": "Rimeglass","region": "innerroads","archetype": "medium","pieces": {"armour": "innerroads_rimeglass_jack","head": "innerroads_rimeglass_visor","cloak": "innerroads_rimeglass_frostveil","boots": "innerroads_rimeglass_treads"}},
	"innerroads_thunderkeel": {"name": "Thunderkeel","region": "innerroads","archetype": "heavy","pieces": {"armour": "innerroads_thunderkeel_plate","head": "innerroads_thunderkeel_crest","cloak": "innerroads_thunderkeel_stormtail","boots": "innerroads_thunderkeel_boots"}},
	"lebellia_inkscribe": {"name": "Inkscribe","region": "lebellia","archetype": "light","pieces": {"armour": "lebellia_inkscribe_coat","head": "lebellia_quill_circlet","cloak": "lebellia_banner_drape","boots": "lebellia_procession_sabots"}},
	"lebellia_chorusmarshal": {"name": "Chorusmarshal","region": "lebellia","archetype": "medium","pieces": {"armour": "lebellia_chorusmarshal_doublet","head": "lebellia_marshal_beret","cloak": "lebellia_marshal_pennant","boots": "lebellia_marshal_marchers"}},
	"lebellia_council": {"name": "Council","region": "lebellia","archetype": "heavy","pieces": {"armour": "lebellia_council_aegis","head": "lebellia_council_diadem","cloak": "lebellia_council_velvettrain","boots": "lebellia_council_greaves"}},
	"underroot_mothlight": {"name": "Mothlight","region": "underroot","archetype": "light","pieces": {"armour": "underroot_mothlight_smock","head": "underroot_mothlight_cap","cloak": "underroot_mothlight_dustveil","boots": "underroot_mothlight_slippers"}},
	"underroot_archive_spine": {"name": "Archive-Spine","region": "underroot","archetype": "medium","pieces": {"armour": "underroot_archive_spine_harness","head": "underroot_lenswarden_hood","cloak": "underroot_lanternfold","boots": "underroot_boregrip_boots"}},
	"underroot_veinlight_bastion": {"name": "Veinlight Bastion","region": "underroot","archetype": "heavy","pieces": {"armour": "underroot_veinlight_bastion","head": "underroot_bastion_cage","cloak": "underroot_bastion_shuttercape","boots": "underroot_bastion_crushers"}},
}

## A matching set is a collection label, not a class lock or an unearned stat bonus.
static func original_set_for(id: String) -> Dictionary:
	for set_id in ORIGINAL_WEARABLE_SETS:
		var entry: Dictionary = ORIGINAL_WEARABLE_SETS[set_id]
		if id in entry.pieces.values():
			return entry
	return {}

static func describe(id: String) -> String:
	var it: Dictionary = ITEMS[id]
	if it.kind != "gear":
		return it.desc
	var parts: Array = []
	if it.slot == "weapon":
		parts.append(Skills.WEAPONS[it.type].tip.trim_suffix("."))
	elif it.slot == "armour":
		parts.append(Skills.ARMOUR[it.type].tip.trim_suffix("."))
	for key in it.stats:
		parts.append("+%d%% %s" % [roundi(it.stats[key] * 100.0), STAT_NAMES[key]])
	if it.has("req"):
		parts.push_front("Level %d" % it.req)
	var summary := "%s slot: %s" % [SLOTS[it.slot], ", ".join(parts)]
	if id.begins_with("chimecross_") or id.begins_with("innerroads_") or id.begins_with("lebellia_") or id.begins_with("underroot_"):
		var lore: String = it.get("desc", "")
		if lore != "":
			summary += "\n" + lore
	var ensemble := original_set_for(id)
	if not ensemble.is_empty():
		summary += "\n" + str(ensemble.name) + " set (" + str(ensemble.archetype).capitalize() + ")"
	return summary

## No stack of gear, songs and talents goes past these.
const CAPS := {"power": 0.8, "hp": 0.7, "ward": 0.4, "haste": 0.3, "cost": 0.35, "speed": 0.3, "crit": 0.4}

static func gear_bonus(flags: Dictionary, key: String) -> float:
	var total := 0.0
	for id in flags.get("gear", {}).values():
		# ensure_gear prunes corrupt gear at load; stay safe if a caller
		# ever hands this an unsanitized flags dict.
		if ITEMS.has(id):
			total += ITEMS[id].get("stats", {}).get(key, 0.0)
	return total

## Wears `id` from the bag; whatever was in that slot goes back.
## What wearing `id` would change against the piece now in its slot.
static func compare(flags: Dictionary, id: String) -> Dictionary:
	if not ITEMS.has(id) or ITEMS[id].get("kind", "") != "gear":
		return {}
	var worn: String = flags.gear.get(ITEMS[id].slot, "")
	var old: Dictionary = ITEMS[worn].get("stats", {}) if ITEMS.has(worn) else {}
	var diff := {}
	for key in ITEMS[id].stats.keys() + old.keys():
		var d: float = ITEMS[id].stats.get(key, 0.0) - old.get(key, 0.0)
		if absf(d) > 0.0001:
			diff[key] = d
	return diff

static func equip(flags: Dictionary, id: String) -> bool:
	if not ITEMS.has(id) or count(flags, id) < 1 or ITEMS[id].kind != "gear":
		return false
	var slot: String = ITEMS[id].slot
	var old: String = flags.gear.get(slot, "")
	add(flags, id, -1)
	flags.gear[slot] = id
	if old != "":
		add(flags, old, 1)
	return true

static func unequip(flags: Dictionary, slot: String) -> bool:
	if not flags.gear.has(slot):
		return false
	add(flags, flags.gear[slot], 1)
	flags.gear.erase(slot)
	return true

static func recipe_known(flags: Dictionary, recipe: Array) -> bool:
	if recipe.size() < 6:
		return true
	var chests: Variant = flags.get("chests", [])
	return chests is Array and recipe[5] in chests

static func can_craft(flags: Dictionary, recipe: Array) -> bool:
	if recipe not in RECIPES or not recipe_known(flags, recipe) or flags.coins < recipe[4]:
		return false
	for id in recipe[3]:
		if count(flags, id) < recipe[3][id]:
			return false
	return true

static func craft(flags: Dictionary, recipe: Array) -> bool:
	if not can_craft(flags, recipe):
		return false
	for id in recipe[3]:
		add(flags, id, -recipe[3][id])
	flags.coins -= recipe[4]
	add(flags, recipe[1], recipe[2])
	return true

## Show what one spare piece recovers. No fee, lower-tier gear, or refined
## reagent is refunded; crafted pieces return only a fraction of their raw inputs.
static func salvage_yield(id: String) -> Dictionary:
	var item: Dictionary = ITEMS.get(id, {})
	if item.get("kind", "") != "gear" or item.get("quest", false) or item.get("bound", false):
		return {}
	for recipe in RECIPES:
		if recipe[0] != "forge" or recipe[1] != id:
			continue
		var returns := {}
		for material in recipe[3]:
			if material not in DROPS.values():
				continue
			var recovered := floori(float(recipe[3][material]) / 3.0)
			if recovered > 0:
				returns[material] = recovered
		return returns
	# Starter and shop-only gear still break down by their construction.
	var base: String = SALVAGE_BASE.get(item.get("type", item.slot), "")
	return {base: 1} if base != "" else {}

static func can_dismantle(flags: Dictionary, id: String) -> bool:
	# Equipped items live exclusively in flags.gear, not the bag. A spare of
	# the same item ID is safe: only the bag stack is ever decremented.
	return int(flags.bag.get(id, 0)) > 0 and not salvage_yield(id).is_empty()

static func dismantle_ids(flags: Dictionary) -> Array:
	return ITEMS.keys().filter(func(id): return can_dismantle(flags, id))

static func dismantle(flags: Dictionary, id: String) -> Dictionary:
	var returns := salvage_yield(id)
	if returns.is_empty() or count(flags, id) < 1:
		return {}
	add(flags, id, -1)
	for material in returns:
		add(flags, material, returns[material])
	return returns
