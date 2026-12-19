extends RefCounted
## Chapter IV/V playable depth: module-NPC converse -> testimony wiring
## plus after-gated follow-up errands for the Underroot refuge (Ch IV)
## and the Great Plains / Windgrass Reach (Ch V).
##
## These neighbours live in region modules (refuge_life PEOPLE,
## plains_settlement PEOPLE, great_plains_story / windgrass_story sites),
## not in Items.NPCS, so the talk window's "Ask about the ages" button
## never reached them: their Lore.VOICES oral histories existed but could
## not be recorded in play. converse() is the missing wire. The first
## talk records the testimony (existing flags.testimonies list, same as
## game.record_testimony); only a later talk offers that neighbour's
## follow-up errand, so every errand is after-gated on having listened
## first. Errand state lives only in flags.chests string keys
## (ch45_ask_/ch45_met_/ch45_done_), the hinterland-resident pattern:
## no new save fields, no schema change, old saves load untouched.
## Solo play only; the game.gd wrapper refuses shared sessions.
## Cozy errands between neighbours, Chorlings come and go as they
## please, and nothing here settles an old mystery.
##
## Wave 3 (Ch IV depth): the four refuge neighbours who were only
## errand targets (Tiller, Nell, Orrin, Bram) now have asks of their
## own, so all eight Rootside Refuge residents give one errand. Each
## second ask is chain-gated ("after") on completing the errand that
## first brought the player to them, on top of the testimony gate:
## kindness received becomes kindness passed on, still flags.chests
## keys only.
##
## Wave 14 (Ch IV second + third asks): every Rootside Refuge
## resident now gives a second and a third errand too, each
## chain-gated ("after") on completing their own previous errand
## and carrying the kindness to a new pairing (no resident is asked
## to revisit the neighbour their earlier errand sent them to).
## Still flags.chests keys only; no new voices.
##
## Wave 20 (Ch IV fourth asks): every Rootside Refuge resident
## gives a fourth errand too, chain-gated ("after") on their own
## third, to a pairing no earlier round used.
##
## Wave 21 (Ch V plains second + third asks): the four plains
## neighbours who gave one ask each (Briar, the Mapkeeper, Aster
## the courier, Reed) now give a second and a third too, each
## chain-gated ("after") on their own previous errand, pairings
## unique within each round and never repeating an earlier one,
## kindness carried onward around the frontier doors.
##
## Wave 22 (Ch V plains fourth asks): each of the four plains
## neighbours gives a fourth errand too, chain-gated ("after")
## on their own third, pairings unique within the round and
## never repeating an earlier one for that giver.
##
## Wave 22 (Ch V plains target-only voices become givers): the
## nine plains neighbours who only ever received errands -- or,
## for the Owl Liaison, the Outer Watch Automaton and Sable,
## were never even errand targets, only recorded testimonies --
## now give two asks each. A first ask is chain-gated ("after")
## on the errand that first brought the player to that neighbour
## where one exists (the wave-3 pattern); the three never-targeted
## voices open on their testimony alone, like Briar's first ask.
## Each second ask is chain-gated on the giver's own first.
## Pairings are unique within each round, no giver revisits a
## target, and every plains resident now both gives and receives.
##
## Wave 24 (Ch IV/V fifth asks): the twelve neighbours who had
## reached a fourth ask (eight Rootside residents plus Briar,
## the Mapkeeper, Aster and Reed) give a fifth, chain-gated on
## their own fourth, pairings never repeating an earlier one
## for that giver. The nine plains neighbours at two asks are
## not fifth-eligible yet. Still flags.chests keys only.
##
## Wave 25 (plains third/fourth + Rootside sixth asks): the
## nine plains neighbours who became givers in wave 22 give a
## third and a fourth errand each, chain-gated on their own
## previous ask, pairings unique within each round and never
## repeating an earlier one for that giver; the eight Rootside
## residents give a sixth, chain-gated on their fifth, mostly
## carrying the kindness out to those newer plains doors.
## Still flags.chests keys only; no mystery answered.
##
## Wave 26 (plains fifth/sixth + Briar/Mapkeeper/Aster/Reed
## sixth asks): the nine plains neighbours who reached a
## fourth ask in wave 25 give a fifth and a sixth, and the
## four original plains givers give a sixth, each chain-gated
## on their own previous ask. Fifth targets are the nine
## themselves, sixth targets the remaining doors (the four,
## the Owl Signal Keeper, and the eight Rootside residents),
## so each combined round visits every target once and no
## pairing repeats for its giver. Still flags.chests only.
## Seventh asks (2026-12-19, Ch IV): the eight Rootside Refuge
## residents give a seventh errand each, chain-gated on their
## own sixth, carrying the kindness home to a Rootside neighbour
## no earlier round used for that giver (a single homecoming
## cycle visiting every refuge door once). Still flags.chests only.
##
## Seventh asks (2026-12-19, Ch V plains): the thirteen Great
## Plains / Windgrass neighbours give a seventh errand each,
## chain-gated on their own sixth, carrying the kindness home
## across the windy grass to a plains door no earlier round used
## for that giver. The pairings form two homecoming cycles (ten
## doors, then three) visiting every plains target exactly once,
## never self-targeting and never repeating a giver->target
## pairing from rounds one to six. Still flags.chests only;
## Chorlings free, fixed plains wind, no mystery answered.

const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")

## Module source key -> Lore.VOICES id. Source keys are unique across
## refuge_life PEOPLE, plains_settlement PEOPLE and the two plains
## story site lists, so one flat map is unambiguous.
const VOICE_BY_SOURCE := {
	# Chapter IV: Rootside Refuge residents (refuge_life.gd PEOPLE).
	"rest_hall": "underroot-fen",
	"provisions": "underroot-tiller",
	"archive": "underroot-vale",
	"warden": "underroot-pip",
	"gardener": "underroot-jun",
	"weaver": "underroot-nell",
	"lamplighter": "underroot-orrin",
	"stonemender": "underroot-bram",
	# Chapter V: Outer Watch story sites (great_plains_story.gd).
	"fox_scout": "plains-rowan",
	"owl_liaison": "plains-owl-liaison",
	"automaton_watch": "plains-automaton-watch",
	"fox_keeper": "plains-sable",
	# Chapter V: frontier settlement neighbours (plains_settlement.gd).
	"briar": "plains-briar",
	"mapkeeper": "plains-mapkeeper",
	"envoy": "plains-envoy",
	# Chapter V: Windgrass story sites (windgrass_story.gd ORDER).
	"courier": "windgrass-courier",
	"owl_watch": "windgrass-owl-watch",
	"waystation": "windgrass-waystation",
	# Chapter V: Windgrass settlement neighbours (plains_settlement.gd).
	"reed": "windgrass-reed",
	"quill": "windgrass-quill",
	"signal": "windgrass-signal",
}

## After-gated follow-ups: giver/target are VOICES ids. Talk to the
## giver once their testimony is recorded to accept, carry the word to
## the target neighbour, then return to the giver. Rewards are existing
## materials plus Chimes, granted exactly once.
const QUESTS := {
	"fen_second_cot": {
		"giver": "underroot-fen", "target": "underroot-tiller",
		"name": "A Cot by the Hearth",
		"ask": "One more thing, since you listened so kindly: tell Tiller the rest hall could use an extra twist of lamp oil for the cot by the hearth. Whoever arrives too tired to choose deserves to arrive to light.",
		"remind": "Tiller keeps the provision shelves, just across the refuge. A word about lamp oil for the hearth cot, whenever your road bends that way.",
		"target_line": "Fen sent you? Then the hearth cot gets its extra oil, and a twist more for your own pack. Keep a lamp close, and listen for the running water.",
		"done": "Tiller already sent the oil over, with a note that said only 'for whoever is tiredest.' The cot is made, the lamp is lit, and the lower roads can wait until morning.",
		"material": "lantern_amber", "count": 2, "coins": 90,
	},
	"vale_wide_margin": {
		"giver": "underroot-vale", "target": "underroot-nell",
		"name": "A Margin Wide Enough",
		"ask": "Since you heard me out: ask Nell whether her reed strip of old marks may be copied into the survey archive, both readings side by side. Measures or route marks, the margin should be wide enough for either.",
		"remind": "Nell weaves at the refuge edge. Ask her about copying the old marks into the archive, both readings kept.",
		"target_line": "Vale wants my marks copied, both readings? Then tell Vale yes, gladly. A basket rim can hold two truths; so can a shelf. Mind the Chorlings in the finished baskets on your way out.",
		"done": "The copy is shelved spine to spine with the survey maps, both readings in the same careful hand. The archive lamp stays lit a little later tonight, for whoever comes looking.",
		"material": "wickthread", "count": 2, "coins": 95,
	},
	"pip_last_lantern": {
		"giver": "underroot-pip", "target": "underroot-orrin",
		"name": "The Last Lantern on the Round",
		"ask": "You walk kindly, so here is a warden's errand: tell Orrin the last lantern on my round is burning low and leaning, just past the next gate. Quiet is not the same as empty, and neither is dim.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. The leaning one past the next gate is the word to carry.",
		"target_line": "Pip's last lantern, leaning and low? I will walk the round backwards tonight and start with that one. Tell Pip the water will sound louder, and we will write down both observations.",
		"done": "Orrin walked the round backwards and the last lantern stands straight and bright. Follow the lanterns home, and if the road is quiet, listen for the stream.",
		"material": "lantern_amber", "count": 2, "coins": 95,
	},
	"jun_smaller_caps": {
		"giver": "underroot-jun", "target": "underroot-bram",
		"name": "Pebbles for the Cap Beds",
		"ask": "Since you listened: ask Bram for a handful of pale pebbles to edge the glowcap beds, so late pickers can see where the smaller caps were left standing. A garden that feeds only today is just a pantry.",
		"remind": "Bram mends the refuge paving seam by seam. Pale pebbles for the cap-bed edges, if his barrow can spare them.",
		"target_line": "Pebbles for Jun's beds? Take the pale ones from beside my older-looking seam; I edged that question so nobody trips on it, and the beds deserve the same kindness.",
		"done": "The beds are edged in pale pebbles and the smaller caps stand untouched for the next traveller. Jun left a soft lamp by the beds, so late pickers find their way home.",
		"material": "mist", "count": 3, "coins": 90,
	},
	"tiller_berry_twist": {
		"giver": "underroot-tiller", "target": "underroot-jun",
		"after": "fen_second_cot",
		"name": "Berries for the Late Pickers",
		"ask": "Fen's hearth cot has its oil, thanks to your carrying. Now one of mine: take word to Jun that the provision shelves have a twist of dried berries set by for the glowcap beds, for whoever picks late and forgets supper. Counted twice, once for the refuge and once for the road.",
		"remind": "Jun tends the glowcap beds by the damp roots. A twist of dried berries for the late pickers, whenever your road bends that way.",
		"target_line": "Tiller set berries by for my pickers? Then the smaller caps and the late hands both get looked after. Tell Tiller the beds send their thanks, and mind the Chorlings glowing faintly among the tall caps.",
		"done": "Jun shared the berries out cap by cap, and no late picker went home hungry. The soft lamp by the beds burned warm until the last basket was in.",
		"material": "stew", "count": 1, "coins": 100,
	},
	"nell_blanket_basket": {
		"giver": "underroot-nell", "target": "underroot-fen",
		"after": "vale_wide_margin",
		"name": "A Basket for the Folded Blankets",
		"ask": "Vale copied my marks both ways, so now I owe the refuge a kindness in return: tell Fen I have woven a wide basket for the rest hall's folded blankets, rim high enough that nothing spills when the Chorlings choose the warmest hollow. Ask where Fen wants it set.",
		"remind": "Fen keeps the rest hall and its hearth cot. Ask where the blanket basket should sit, so the beds are made before they are needed.",
		"target_line": "Nell wove us a blanket basket? Set it by the hearth cot, where tired arrivals can reach a folded blanket without choosing anything at all. Tell Nell the rest-hall lamp will thank her every evening.",
		"done": "The basket sits by the hearth cot, blankets folded neat and one warm hollow already claimed by a sleeping Chorling, free to leave whenever it wakes. The lamp stays lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 100,
	},
	"orrin_both_observations": {
		"giver": "underroot-orrin", "target": "underroot-vale",
		"after": "pip_last_lantern",
		"name": "Both Observations, Shelved",
		"ask": "Pip's last lantern stands straight, so my book has a page worth keeping: ask Vale whether the archive will shelve a copy of the lamplighter's page, the rising water and Pip's doubt in the same careful hand. Both observations, neither tidied away.",
		"remind": "Vale shelves the survey archive by disagreement. Ask about copying the lamplighter's page, both observations kept side by side.",
		"target_line": "Orrin's page, water and doubt together? Gladly. It will stand spine to spine with the route maps, margin wide for the next reader. Tell Orrin the archive lamp is lit early for whoever comes looking.",
		"done": "The page is copied and shelved, rising water and honest doubt in one hand. Every lantern on the round burned steady tonight, and the water sounded exactly as loud as it pleased.",
		"material": "lantern_amber", "count": 2, "coins": 105,
	},
	"bram_pebbles_to_gate": {
		"giver": "underroot-bram", "target": "underroot-pip",
		"after": "jun_smaller_caps",
		"name": "Pale Pebbles to the Next Gate",
		"ask": "Jun's beds are edged, so my barrow has pale pebbles to spare: ask Pip which stretch of the dusk round is darkest between lanterns, and I will edge that seam pale so nobody trips on the quiet. A mender's job is a safe path, not a tidy story.",
		"remind": "Pip walks the refuge paths at dusk, lantern to lantern. Ask which stretch between lamps is darkest, so the seam there can be edged pale.",
		"target_line": "Bram wants the darkest stretch? Past the damp roots, where the stream sounds nearest. Tell Bram I will walk it twice tonight, and the last lantern will point everyone home.",
		"done": "The dark stretch is edged in pale pebbles that catch the lantern light, and Pip's round feels shorter for it. Follow the lanterns home; the path is safe, and the stream keeps its own counsel.",
		"material": "mist", "count": 3, "coins": 105,
	},
	"fen_quiet_corner_list": {
		"giver": "underroot-fen", "target": "underroot-vale",
		"after": "fen_second_cot",
		"name": "A List of Quiet Corners",
		"ask": "The hearth cot is lit every night now, so here is my next kindness: ask Vale whether the archive would keep a short list of the refuge's quiet corners, for arrivals who need silence before they need supper. Both readings of quiet, if Vale insists.",
		"remind": "Vale shelves the survey archive by disagreement. Ask about a list of quiet corners for tired arrivals, whenever your road bends that way.",
		"target_line": "Fen's quiet corners? Gladly. I will shelve the list beside the route maps, margin wide, and note which corners stay quiet even when the stream is loud. Tell Fen the archive lamp is lit for whoever comes looking.",
		"done": "The list is shelved, three corners marked and one left honestly blank for the next arrival to find. The rest-hall lamp burns warm over the made beds tonight.",
		"material": "wickthread", "count": 2, "coins": 110,
	},
	"tiller_dusk_round_snack": {
		"giver": "underroot-tiller", "target": "underroot-pip",
		"after": "tiller_berry_twist",
		"name": "A Snack for the Dusk Round",
		"ask": "The late pickers have their berries, so the shelves can spare one more kindness: tell Pip there is a wrapped snack set by for the dusk round, counted twice, once for the warden and once for whoever Pip meets between lanterns.",
		"remind": "Pip walks the refuge paths at dusk, lantern to lantern. A wrapped snack for the round, whenever you pass the warden's path.",
		"target_line": "Tiller set a snack by for the round? Then the darkest stretch gets walked fed, and anyone I meet there gets half. Tell Tiller the last lantern will point us both home.",
		"done": "Pip shared the snack with a late arrival between lanterns, and neither walked the dark stretch hungry. Every lamp on the round burned steady home.",
		"material": "stew", "count": 1, "coins": 110,
	},
	"vale_shelf_for_baskets": {
		"giver": "underroot-vale", "target": "underroot-bram",
		"after": "vale_wide_margin",
		"name": "A Shelf That Does Not Wobble",
		"ask": "Nell's marks are copied both ways, so the archive owes the refuge a kindness: ask Bram whether the low shelf by the door can be steadied, so the basket of returned route notes stops sliding toward the lamp. A shelf should hold questions without dropping them.",
		"remind": "Bram mends the refuge paving seam by seam. Ask about steadying the archive's low shelf, whenever your road bends that way.",
		"target_line": "Vale's wobbling shelf? I will wedge it true with a pale pebble offcut, same as the cap beds. Tell Vale a safe shelf, like a safe path, is a mender's whole job.",
		"done": "The shelf stands true and the route notes rest where they were left, neither reading tidied away. The archive lamp stays lit a little later for the next reader.",
		"material": "mist", "count": 3, "coins": 115,
	},
	"pip_woven_lantern_sleeve": {
		"giver": "underroot-pip", "target": "underroot-nell",
		"after": "pip_last_lantern",
		"name": "A Sleeve for the Windy Lantern",
		"ask": "The last lantern stands straight now, so my round can spare a kindness: ask Nell whether she would weave a loose sleeve for the gate lantern, so the wind off the stream stops worrying its flame. Loose, mind, so any Chorling resting near it can come and go as it pleases.",
		"remind": "Nell weaves at the refuge edge. Ask about a loose woven sleeve for the gate lantern, whenever you pass her baskets.",
		"target_line": "Pip wants a sleeve for the windy lantern? Wide rim, loose weave, nothing held that wants to leave. Tell Pip it will be ready before the dusk round, and mind the Chorlings in the finished baskets.",
		"done": "The sleeve hangs loose and the gate flame burns even in the stream wind, bright enough to walk home by. Pip's round felt shorter tonight, lantern to lantern.",
		"material": "wickthread", "count": 2, "coins": 115,
	},
	"jun_lamp_by_the_beds": {
		"giver": "underroot-jun", "target": "underroot-orrin",
		"after": "jun_smaller_caps",
		"name": "A Lamp the Beds Can Borrow",
		"ask": "The cap beds are edged in pale pebbles, so here is my next kindness: ask Orrin whether the soft lamp by the beds may join the evening round, lit in the same order as the rest, so late pickers are never the last light burning alone.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. Ask whether the beds' soft lamp may join the round, whenever you pass.",
		"target_line": "Jun's bed lamp on the round? Gladly; I will light it between the gate and the stream path, and write it in the book with both observations. Tell Jun no picker walks home unlit.",
		"done": "The bed lamp joins the round every evening now, small and steady among the taller lights. The smaller caps stand untouched, and the path home is warm with lamplight.",
		"material": "lantern_amber", "count": 2, "coins": 110,
	},
	"nell_rim_for_the_shelves": {
		"giver": "underroot-nell", "target": "underroot-tiller",
		"after": "nell_blanket_basket",
		"name": "A Rim for the Berry Shelf",
		"ask": "Fen's blanket basket sits by the hearth cot, so my loom owes another kindness: tell Tiller I have woven a low rim for the provision shelf where the berry twists wait, so nothing rolls off in the night and every late picker finds supper where it was left.",
		"remind": "Tiller keeps the provision shelves, just across the refuge. A woven rim for the berry shelf, whenever your road bends that way.",
		"target_line": "Nell wove a rim for the berry shelf? Then the twists stay counted, twice over, and nobody's supper rolls into the dark. Tell Nell the shelves send their thanks, warm as lamplight.",
		"done": "The rim sits neat along the shelf and every berry twist stayed put through the night. Tiller left the provision lamp lit for whoever arrives late and hungry.",
		"material": "stew", "count": 1, "coins": 115,
	},
	"orrin_rest_hall_lamp": {
		"giver": "underroot-orrin", "target": "underroot-fen",
		"after": "orrin_both_observations",
		"name": "The Rest-Hall Lamp, on the Round",
		"ask": "My page is shelved with both observations, so the round can grow by one kindness: ask Fen whether the rest-hall lamp may be lit last on my round each evening, so tired arrivals see it come on and know the beds are made before they are needed.",
		"remind": "Fen keeps the rest hall and its hearth cot. Ask about lighting the rest-hall lamp last on the round, whenever you pass.",
		"target_line": "Orrin would light our lamp last, so arrivals see it come on? Yes, gladly. Whoever arrives too tired to choose deserves to arrive to light, and now they will watch it arrive first.",
		"done": "The rest-hall lamp comes on last every evening now, a small ceremony of welcome at the end of the round. Every bed was made, and the light stayed warm until morning.",
		"material": "lantern_amber", "count": 2, "coins": 120,
	},
	"bram_pebbles_for_the_beds_path": {
		"giver": "underroot-bram", "target": "underroot-jun",
		"after": "bram_pebbles_to_gate",
		"name": "Pebbles Where the Path Turns",
		"ask": "The dark stretch is edged pale, so my barrow can spare another kindness: ask Jun where the path to the glowcap beds turns slickest after the stream mist, and I will set flat pebbles there so late pickers keep their footing and their supper both.",
		"remind": "Jun tends the glowcap beds by the damp roots. Ask where the beds path turns slickest, whenever your road bends that way.",
		"target_line": "Bram wants the slick turn? Just past the tall caps, where the mist settles first. Tell Bram the beds thank him, and the smaller caps will watch his pebbles settle in.",
		"done": "Flat pebbles mark the slick turn now, catching the bed lamp's glow like a row of small moons. No late picker slipped, and everyone walked home warm and fed.",
		"material": "mist", "count": 3, "coins": 120,
	},
	"fen_suppers_for_the_round": {
		"giver": "underroot-fen", "target": "underroot-jun",
		"after": "fen_quiet_corner_list",
		"name": "Suppers Where the Beds Glow",
		"ask": "The quiet corners are listed, so the rest hall owes the beds a kindness: tell Jun the kitchen will send a covered supper down on misty evenings, for pickers who stay late among the caps. Nobody should have to choose between the harvest and a warm meal.",
		"remind": "Jun tends the glowcap beds by the damp roots. A covered supper on misty evenings, whenever your road bends that way.",
		"target_line": "Fen would send suppers down to the beds? Then the late hands eat warm and the smaller caps still stand for tomorrow. Tell Fen the bed lamp will thank the kitchen every misty evening.",
		"done": "The first covered supper arrived with the mist, still warm, and the pickers ate among the glowing caps. The walk home was short, lit, and unhurried.",
		"material": "stew", "count": 1, "coins": 125,
	},
	"tiller_thread_for_the_loom": {
		"giver": "underroot-tiller", "target": "underroot-nell",
		"after": "tiller_dusk_round_snack",
		"name": "Strong Thread, Counted Twice",
		"ask": "Pip's round is fed, so the shelves owe the loom a kindness: tell Nell a twist of strong thread is set by for her basket rims, counted twice, once for the weaving and once for whatever warm hollow a Chorling chooses in the finished work.",
		"remind": "Nell weaves at the refuge edge. Strong thread set by for her basket rims, whenever you pass her baskets.",
		"target_line": "Tiller set thread by for my rims? Then the next blanket basket will hold its shape through a whole winter of tired arrivals. Tell Tiller the loom sends its thanks, warm as a lit window.",
		"done": "The thread went into a wide-rimmed basket before the week was out, and one warm hollow was claimed by a sleeping Chorling, free to leave at waking. The refuge lamps burned kind and steady.",
		"material": "wickthread", "count": 3, "coins": 125,
	},
	"vale_lamp_page_for_orrin": {
		"giver": "underroot-vale", "target": "underroot-orrin",
		"after": "vale_shelf_for_baskets",
		"name": "A Page for the Lighting Order",
		"ask": "The low shelf stands true, so the archive owes the round a kindness: ask Orrin whether the lighting order may be copied onto the archive's first page, lamp by lamp, so any newcomer can learn the way home by reading it once at dusk.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. Ask about copying the lighting order into the archive, whenever you pass.",
		"target_line": "Vale wants the lighting order on the first page? Gladly, both observations and all. Tell Vale that whoever reads it at dusk will never be far from a lit door.",
		"done": "The lighting order opens the archive now, lamp by lamp in a careful hand. A newcomer read it at dusk and walked the whole round home without once losing the light.",
		"material": "lantern_amber", "count": 3, "coins": 130,
	},
	"pip_quiet_corner_check": {
		"giver": "underroot-pip", "target": "underroot-fen",
		"after": "pip_woven_lantern_sleeve",
		"name": "Quiet Corners, Walked Gently",
		"ask": "The gate flame burns even now, so my round owes the rest hall a kindness: tell Fen I will walk the quiet corners at dusk without a lantern raised, so arrivals resting there are checked on kindly and never startled awake by light or questions.",
		"remind": "Fen keeps the rest hall and its hearth cot. Quiet corners walked gently at dusk, whenever your road bends that way.",
		"target_line": "Pip would check the quiet corners without raising a lantern? That is the kindest kind of warden work. Tell Pip the rest hall thanks them, and a warm supper waits at the end of the round.",
		"done": "The quiet corners were walked gently and nobody was startled; one arrival slept through until the lamps came on. The rest-hall light stayed warm over every made bed.",
		"material": "mist", "count": 3, "coins": 125,
	},
	"jun_marks_for_the_archive": {
		"giver": "underroot-jun", "target": "underroot-vale",
		"after": "jun_lamp_by_the_beds",
		"name": "Bed Marks, Both Readings",
		"ask": "The bed lamp joins the round, so the beds owe the archive a kindness: ask Vale whether the glowcap bed marks may be copied beside Nell's reed marks, both readings kept, so pickers and archivists alike can see where the smaller caps were left standing.",
		"remind": "Vale shelves the survey archive by disagreement. Ask about copying the bed marks beside the reed marks, whenever your road bends that way.",
		"target_line": "Jun's bed marks beside Nell's, both readings? Gladly. The margin is wide enough for gardens and routes alike. Tell Jun the archive lamp is lit early for the late pickers.",
		"done": "The bed marks are shelved spine to spine with the reed marks, smaller caps and all. The bed lamp glowed soft that evening, and every picker found the way home.",
		"material": "wickthread", "count": 3, "coins": 125,
	},
	"nell_sleeve_for_the_round": {
		"giver": "underroot-nell", "target": "underroot-pip",
		"after": "nell_rim_for_the_shelves",
		"name": "A Sleeve for Every Windy Corner",
		"ask": "The berry shelf keeps its twists, so my loom owes the round a kindness: tell Pip I have woven loose sleeves for the two windiest lanterns on the dusk round, wide and open, so the flames burn even and nothing resting near them is ever held.",
		"remind": "Pip walks the refuge paths at dusk, lantern to lantern. Loose woven sleeves for the windiest lanterns, whenever you pass the warden.",
		"target_line": "Nell wove sleeves for the windy corners? Then the whole round burns even, gate to stream path. Tell Nell the last lantern will point everyone home, steadier than ever.",
		"done": "Both windy lanterns burn even now, their loose sleeves stirring gently in the stream air. Pip's round ended with every light lit and the path home warm.",
		"material": "lantern_amber", "count": 3, "coins": 130,
	},
	"orrin_flat_stones_for_bram": {
		"giver": "underroot-orrin", "target": "underroot-bram",
		"after": "orrin_rest_hall_lamp",
		"name": "Where the Round Wears Thin",
		"ask": "The rest-hall lamp comes on last now, so the round owes the mender a kindness: tell Bram I have marked where my boots wear the paving thinnest between lanterns, so his flat stones can go where the walking actually happens, not where the map guesses.",
		"remind": "Bram mends the refuge paving seam by seam. Marks where the round wears the paving thinnest, whenever your road bends that way.",
		"target_line": "Orrin marked the worn places by boot leather? That is better surveying than most maps. Tell Orrin the flat stones will follow the round, and the path home will hold everyone kindly.",
		"done": "Flat stones now sit exactly where the round wears thin, catching each lantern's light in turn. Nobody tripped on the quiet, and every walker reached a warm door.",
		"material": "mist", "count": 4, "coins": 130,
	},
	"bram_shelf_stone_for_tiller": {
		"giver": "underroot-bram", "target": "underroot-tiller",
		"after": "bram_pebbles_for_the_beds_path",
		"name": "A Cool Stone for the Shelves",
		"ask": "The beds path holds its footing, so my barrow owes the shelves a kindness: tell Tiller I have dressed a cool flat stone for the provision shelf, so the berry twists and wrapped snacks keep fresh through the warm evenings by the lamp.",
		"remind": "Tiller keeps the provision shelves, just across the refuge. A cool flat stone for the shelf, whenever your road bends that way.",
		"target_line": "Bram dressed a cool stone for my shelves? Then every twist and snack keeps fresh, counted twice and cool besides. Tell Bram the provision lamp will thank him every evening it burns.",
		"done": "The cool stone sits under the berry twists and nothing spoiled through the warm week. Tiller left the shelf lamp lit late, and the last arrival ate well before bed.",
		"material": "stew", "count": 2, "coins": 130,
	},
	"fen_lamp_for_the_round": {
		"giver": "underroot-fen", "target": "underroot-orrin",
		"after": "fen_suppers_for_the_round",
		"name": "A Lamp Kept for the Round",
		"ask": "The round suppers are settled, so one more kindness: ask Orrin whether a spare rest-hall lamp may stand at the round's darkest bend, lit for whoever walks it last.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. A spare lamp for the darkest bend of the round.",
		"target_line": "Fen offers a rest-hall lamp for the round? Gladly — I will set it where the path bends and light it first, so the last walker home is never the darkest. Tell Fen the round thanks the hearth.",
		"done": "The spare lamp stands at the bend, lit first each evening. Fen made the hearth cot up fresh beneath its glow, for whoever arrives too tired to choose.",
		"material": "lantern_amber", "count": 2, "coins": 170,
	},
	"tiller_stone_shelf_snack": {
		"giver": "underroot-tiller", "target": "underroot-bram",
		"after": "tiller_thread_for_the_loom",
		"name": "A Snack Shelf by the Stonework",
		"ask": "Nell's loom has its thread, so pass one kindness to the stonework: ask Bram whether a flat shelf stone by his seam could hold a wrapped snack for late menders, counted twice as always.",
		"remind": "Bram mends the refuge paving seam by seam. A flat shelf stone for a late mender's snack, if his barrow can spare one.",
		"target_line": "Tiller wants a snack shelf by my seam? Take the flat stone from beside the older-looking join — snacks rest level, nobody trips, and the question stays edged. Tell Tiller the lamp by the seam will keep it warm company.",
		"done": "The shelf stone sits level by Bram's seam, snack wrapped and waiting. Tiller counted it twice, once for the refuge and once for the road home.",
		"material": "stew", "count": 1, "coins": 165,
	},
	"vale_seedlings_for_the_beds": {
		"giver": "underroot-vale", "target": "underroot-jun",
		"after": "vale_lamp_page_for_orrin",
		"name": "A Page for the Cap Beds",
		"ask": "Orrin's lamp page is shelved, so carry one page the other way: ask Jun whether the archive may copy the glowcap beds' planting days into a bedside page, both readings of the season kept.",
		"remind": "Jun tends the glowcap beds by the damp roots. A bedside page of planting days, copied from the archive.",
		"target_line": "Vale would copy our planting days? Gladly — the beds keep their own calendar, and a page by the beds means late pickers read by cap-light. Tell Vale the smaller caps approve.",
		"done": "The planting page rests by the beds under Jun's soft lamp, both readings side by side. Late pickers find their way home by its light.",
		"material": "mist", "count": 3, "coins": 167,
	},
	"pip_stores_for_the_watch": {
		"giver": "underroot-pip", "target": "underroot-tiller",
		"after": "pip_quiet_corner_check",
		"name": "Stores for the Quiet Watch",
		"ask": "The quiet corner is checked, so one warden's kindness more: tell Tiller the watch could use a small stores basket by the gate, for whoever keeps the quiet hours and forgets supper.",
		"remind": "Tiller keeps the provision shelves across the refuge. A small stores basket for the gate watch.",
		"target_line": "Pip's watch forgets supper? Then the basket goes by the gate, counted twice — once for the quiet hours, once for the road. Tell Pip quiet is not the same as hungry.",
		"done": "The stores basket sits by the gate, and the quiet watch eats warm. Pip left the gate lantern lit a little longer tonight, for whoever comes home late.",
		"material": "stew", "count": 1, "coins": 163,
	},
	"jun_rim_for_the_blankets": {
		"giver": "underroot-jun", "target": "underroot-nell",
		"after": "jun_marks_for_the_archive",
		"name": "A Reed Rim for the Blanket Basket",
		"ask": "The archive has the bed marks, so carry one kindness to the loom: ask Nell whether a glowcap-dyed reed rim would suit the blanket basket, so tired hands find it in the dim.",
		"remind": "Nell weaves at the refuge edge. A pale reed rim for the blanket basket, if her loom can spare the strip.",
		"target_line": "Jun sends cap-dyed reed for my basket rim? Gladly — a rim that glows faintly is a kindness tired hands can find. Tell Jun the finished baskets send their thanks, Chorlings and all.",
		"done": "The pale rim circles the blanket basket, glowing faintly by the hearth cot. Nell folded the blankets neat beneath the rest-hall lamp.",
		"material": "wickthread", "count": 3, "coins": 166,
	},
	"nell_shelf_page_for_vale": {
		"giver": "underroot-nell", "target": "underroot-vale",
		"after": "nell_sleeve_for_the_round",
		"name": "A Woven Page for the Archive",
		"ask": "Pip's sleeve is woven, so one kindness for the shelves: ask Vale whether a woven page of basket patterns may shelve in the archive, both readings of every rim kept side by side.",
		"remind": "Vale shelves the survey archive by disagreement. A woven page of basket patterns for the shelves.",
		"target_line": "Nell's patterns in the archive? Gladly — a basket rim can hold two truths, and so can a shelf. Tell Nell the archive lamp will keep her page warm company.",
		"done": "The woven page shelves spine to spine with the survey maps. Nell left a small basket by the archive door, rim high, under the lamplight.",
		"material": "wickthread", "count": 2, "coins": 164,
	},
	"orrin_snack_for_the_watch": {
		"giver": "underroot-orrin", "target": "underroot-pip",
		"after": "orrin_flat_stones_for_bram",
		"name": "A Lantern for the Quiet Corner",
		"ask": "Bram's flat stones are set, so one kindness back along the round: tell Pip the quiet corner gets a lantern of its own tonight, lit first and trimmed last, so quiet never means dim.",
		"remind": "Pip keeps the warden's round past the next gate. Word that the quiet corner gets its own lantern tonight.",
		"target_line": "Orrin lights the quiet corner first? Then the round starts bright and ends brighter. Tell Orrin the water will sound louder, and we will write down both observations.",
		"done": "The quiet corner lantern burns steady, first lit and last trimmed. Orrin walked the round home by its light, and the stream sounded exactly as loud as it pleased.",
		"material": "lantern_amber", "count": 2, "coins": 169,
	},
	"bram_cot_stone_for_fen": {
		"giver": "underroot-bram", "target": "underroot-fen",
		"after": "bram_shelf_stone_for_tiller",
		"name": "A Warm Stone for the Hearth Cot",
		"ask": "Tiller's shelf stone is set, so one kindness for the rest hall: ask Fen whether a hearth-warmed flat stone at the cot's foot would serve tired feet, seam smooth and question edged.",
		"remind": "Fen keeps the rest hall and its hearth cot. A warm flat stone for the cot's foot, if it would serve.",
		"target_line": "Bram sends a warm stone for tired feet? Set it at the cot's foot — whoever arrives too tired to choose deserves warm toes as well as light. Tell Bram the hearth thanks the stonework.",
		"done": "The warm stone rests at the cot's foot, blankets folded above it. Fen lit the hearth lamp early, for whoever is tiredest tonight.",
		"material": "lantern_amber", "count": 2, "coins": 168,
	},
	"briar_empty_bench": {
		"giver": "plains-briar", "target": "plains-envoy",
		"name": "Supplies for the Empty Bench",
		"ask": "You heard the bench story, so carry this one: tell the Quartermaster the hearth could use one more crate of road supplies, for whoever the wind brings in late. A warm meal belongs on every long road.",
		"remind": "The Turtle Quartermaster loads every cart as if a friend were waiting at the far end. One more crate for the hearth, whenever you pass.",
		"target_line": "Briar's empty bench? Then the crate goes on top, where it cannot be forgotten. The same patient hands that keep the roots safe help keep these roads supplied.",
		"done": "The crate arrived before the evening wind, and the bench was filled by a courier too tired for questions. The hearth lamp stayed lit until the last name on the road was home.",
		"material": "stew", "count": 1, "coins": 110,
	},
	"mapkeeper_pale_pencil": {
		"giver": "plains-mapkeeper", "target": "plains-rowan",
		"name": "Edged in Pale Pencil",
		"ask": "Since you listened without asking the blank to confess: ask Rowan which stretch of the eastern road they have actually walked this season, so I may ink only that much and leave the rest honestly blank.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. Ask which stretch they have truly walked, no more than that.",
		"target_line": "Tell the Mapkeeper I walked as far as the split windgrass and no farther, and the lanterns beyond are other people's kindness, not my surveying. Ink that much, and keep the pencil pale.",
		"done": "Only the walked stretch is inked, edged in pale pencil, and the rest of the chart stays an honest question. The archive lamp glows warm over every road drawn true.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"aster_ribbon_patch": {
		"giver": "windgrass-courier", "target": "windgrass-quill",
		"name": "A Ribbon for the Satchel",
		"ask": "You carry reports kindly, so carry this small one: tell Quill my satchel strap is fraying where the ribbons patch it, and ask whether the report office has a spare length of strong thread before the western run.",
		"remind": "Quill keeps the western reports beside the owl observations. A spare length of strong thread for the satchel strap, if the office can spare it.",
		"target_line": "Aster's strap fraying again? Take the waxed thread and a ribbon from the office drawer; every report helps the next traveler find their way home, and so does a strap that holds.",
		"done": "The strap is mended with waxed thread and one new ribbon, bright as a flag. The courier-station lantern waits warm at the end of every run, including this one.",
		"material": "wickthread", "count": 2, "coins": 115,
	},
	"reed_boots_by_mat": {
		"giver": "windgrass-reed", "target": "windgrass-signal",
		"name": "A Steady Light for the Shelter",
		"ask": "Since you rested a moment and listened: ask the Signal Reader whether tonight's watch light can burn steady a little longer, so couriers caught by the rising wind can find the shelter door. Boots by the mat, kettle on.",
		"remind": "The Owl Signal Reader keeps the tower light. A steady light a little longer tonight, for couriers in the rising wind.",
		"target_line": "Reed asks for a longer steady light? Gladly. We record changes, but we do not guess why a signal changes, and a light kept for travellers needs no guessing at all.",
		"done": "The watch light burned steady past the wind's worst hour, and three couriers found the shelter door by it. The kettle was still warm, and every boot was by the mat.",
		"material": "lantern_amber", "count": 2, "coins": 115,
	},
	"briar_chart_for_the_hearth": {
		"giver": "plains-briar", "target": "plains-mapkeeper",
		"after": "briar_empty_bench",
		"name": "A Chart by the Hearth",
		"ask": "The bench filled and the crate is empty, so pass the kindness to the chart table: ask the Owl Mapkeeper whether a small copy of the surveyed road may hang by the hearth, pale pencil and honest blanks and all, so late arrivals can see how far home still is.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. A small chart for the hearth wall, blanks kept honest.",
		"target_line": "Briar wants the road by the hearth? Gladly — ink for the walked stretch, pale pencil for the rest, and the blank left a question. Tell Briar the archive lamp will keep a copy warm.",
		"done": "The chart hangs by the hearth where tired arrivals can study it over supper, blanks and all. Briar sets the empty bench beneath it, under the warm lamp.",
		"material": "feather", "count": 3, "coins": 125,
	},
	"mapkeeper_shelter_mark": {
		"giver": "plains-mapkeeper", "target": "windgrass-reed",
		"after": "mapkeeper_pale_pencil",
		"name": "A Mark for the Shelter Door",
		"ask": "Only the walked stretch is inked, so carry one mark further: ask Reed at the courier shelter whether the shelter door may carry a small surveyed-road sign, so a courier in rising wind knows the promise has a roof and boots go by the mat.",
		"remind": "Reed keeps the courier shelter where the wind rises first. A small road sign for the shelter door.",
		"target_line": "The Mapkeeper would mark my door? Yes — a sign a tired courier can read in the wind is a kindness with a roof. Tell them the kettle stays just shy of singing, and the shelter lamp is lit.",
		"done": "The little sign hangs by the shelter door, inked only as far as the road is known. Inside, the kettle was warm and every boot was by the mat.",
		"material": "lantern_amber", "count": 2, "coins": 130,
	},
	"aster_register_ribbon": {
		"giver": "windgrass-courier", "target": "windgrass-waystation",
		"after": "aster_ribbon_patch",
		"name": "A Ribbon for the Register",
		"ask": "My strap holds with its new ribbon, so pass one on: tell the Waystation Automaton a spare ribbon waits for the register's surveyed pages, to mark where the western lantern and the eastern lantern agree, and leave the last line blank as always.",
		"remind": "The Waystation Automaton records the surveyed road in careful ink. A ribbon for the register, last line left blank.",
		"target_line": "Aster sends a ribbon for the register? Entered, with thanks, in the same careful ink. A route confirmed is a kindness to whoever walks it next, and the waystation lamp burns warm for the courier.",
		"done": "The ribbon marks the agreed pages and the last line stays blank for the horizon. Aster read the addresses aloud once more under the station lantern, then ran home.",
		"material": "wickthread", "count": 3, "coins": 125,
	},
	"reed_bowl_for_briar": {
		"giver": "windgrass-reed", "target": "plains-briar",
		"after": "reed_boots_by_mat",
		"name": "A Bowl Kept Warm, Returned",
		"ask": "The watch light burned steady and three couriers found my door, so return the kindness westward: tell Briar the shelter sends a covered bowl for the empty bench, for whoever the wind brings in late and too tired for questions.",
		"remind": "Briar keeps the frontier hearth and one bench empty. A covered bowl from the shelter, for the next traveller.",
		"target_line": "Reed sends a bowl for my bench? Then the bench, the bowl and the lamp will all be waiting together. Tell Reed nobody here apologises for arriving tired either.",
		"done": "The covered bowl steamed beside the empty bench until the evening wind delivered its guest. Briar set the bowl anyway, and the hearth lamp stayed lit until the last name was home.",
		"material": "stew", "count": 1, "coins": 130,
	},
	"briar_lantern_for_rowan": {
		"giver": "plains-briar", "target": "plains-rowan",
		"after": "briar_chart_for_the_hearth",
		"name": "Supper for the Scout's Return",
		"ask": "The chart hangs by the hearth, so one kindness for the road itself: tell Rowan a covered supper waits at the hearth whenever the eastern stretch is walked and done, no report owed and no questions before the bowl is empty.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. A covered supper waiting at Briar's hearth, no report owed.",
		"target_line": "Briar keeps supper for my return? Then the stretch actually walked ends at a warm bench, and that is a mark worth inking. Tell Briar the Outer Watch lamp will point me home.",
		"done": "Rowan came in with the dusk, ate before reporting anything, and slept by the hearth. The chart's pale blanks glowed softly in the lamplight, patient as ever.",
		"material": "stew", "count": 2, "coins": 140,
	},
	"mapkeeper_cart_margin": {
		"giver": "plains-mapkeeper", "target": "plains-envoy",
		"after": "mapkeeper_shelter_mark",
		"name": "A Margin for the Supply Carts",
		"ask": "The shelter door is marked, so carry the chart to the carts: ask the Turtle Quartermaster which supply stops the carts actually reached this season, so I may ink those stops and leave the hoped-for ones in pale pencil.",
		"remind": "The Turtle Quartermaster loads every cart as if a friend were waiting. Ask which stops the carts truly reached.",
		"target_line": "The Mapkeeper wants the reached stops, not the hoped ones? Honest surveying. Ink the three we made, pencil the rest, and tell them the waystation lantern waits warm at every crossing.",
		"done": "Three stops inked, the rest pale and patient, and the chart is truer for it. The archive lamp glows warm over every road drawn as it was actually travelled.",
		"material": "feather", "count": 3, "coins": 140,
	},
	"aster_signal_copy": {
		"giver": "windgrass-courier", "target": "windgrass-owl-watch",
		"after": "aster_register_ribbon",
		"name": "A Copy for the Signal Keeper",
		"ask": "The register has its ribbon, so carry a copy uphill: tell the Owl Signal Keeper the western report's last page is copied fair for the tower, so report and signal can be compared kindly, agreeing or merely nodding.",
		"remind": "The Owl Signal Keeper compares the western report with the tower signal. A fair copy of the last page for the tower.",
		"target_line": "Aster's copy for my table? Then the two accounts can nod at each other in comfort. Tell Aster a signal compared kindly is worth two shouted, and the tower lantern is lit for the run home.",
		"done": "The copy rests beside the tower log under a steady light, neither account forced to agree. Aster's satchel ribbons fluttered all the way home through the windgrass.",
		"material": "feather", "count": 3, "coins": 135,
	},
	"reed_reports_shelf": {
		"giver": "windgrass-reed", "target": "windgrass-quill",
		"after": "reed_bowl_for_briar",
		"name": "Dry Shelf, Warm Shelter",
		"ask": "Briar's bench has its bowl, so one kindness for the records: tell Quill the shelter has a dry shelf by the kettle for report bundles caught in the wind, spine to spine with nothing but warm blankets and patience.",
		"remind": "Quill shelves the western reports beside the owl observations. A dry shelter shelf for wind-caught bundles.",
		"target_line": "Reed offers a dry shelf by the kettle? Two accounts of the same wind both deserve to stay dry. Tell Reed the office lamp burns until the last name is home — shelter included.",
		"done": "The first wind-caught bundle dried safely by the kettle, pages unharmed. Reed kept the shelter lamp lit, and the reports went home readable in the morning.",
		"material": "wickthread", "count": 3, "coins": 135,
	},	"envoy_oil_for_sable": {
		"giver": "plains-envoy", "target": "plains-sable",
		"after": "briar_empty_bench",
		"name": "Oil for the Eastern Lanterns",
		"ask": "Briar's bench got its crate, so the carts owe the lantern road a kindness: tell Sable a flask of lamp oil rides on top of the next load, for the eastern lanterns lit nearest first, so a traveller far out sees the road wake toward home.",
		"remind": "Sable lights the eastern lanterns in the same order every evening. A flask of oil on the next cart, whenever your road bends that way.",
		"target_line": "The Quartermaster sends oil for my lanterns? Then each wick gets trimmed like it was the only one, and the last light will point home. Tell them the road thanks the patient hands that supply it.",
		"done": "The oil arrived before dusk and the eastern lanterns woke one light at a time toward home. The Quartermaster loaded the next cart as if a friend were waiting, because one usually is.",
		"material": "lantern_amber", "count": 2, "coins": 145,
	},
	"rowan_logs_for_liaison": {
		"giver": "plains-rowan", "target": "plains-owl-liaison",
		"after": "mapkeeper_pale_pencil",
		"name": "The Walked Stretch, Read Aloud",
		"ask": "The Mapkeeper inked only what I walked, so carry that much further: tell the Owl Liaison the walked stretch is fair game for both signal logs, the watch inside the Tree and the watch beyond it, read aloud to each other whether they agree or not.",
		"remind": "The Owl Liaison keeps two signal logs on one table and reads them aloud every evening. The walked stretch, for both logs, whenever you pass.",
		"target_line": "Rowan offers the walked stretch to both logs? Gladly. A road between people who remember differently is still a road, and tonight both watches will hear the same honest miles. Tell Rowan the liaison lamp burns for both.",
		"done": "Both logs carry the walked stretch now, read aloud under the liaison lamp. Rowan trimmed the Outer Watch lamp and the road home was never part of the mystery.",
		"material": "feather", "count": 3, "coins": 150,
	},
	"liaison_register_blank": {
		"giver": "plains-owl-liaison", "target": "plains-automaton-watch",
		"name": "Two Logs, One Blank Line",
		"ask": "Since you listened to both watches kindly: ask the Outer Watch Automaton whether the register's blank last line may be noted in both my logs, so neither watch mistakes an honest blank for a missing page. A question kept open is a kindness too.",
		"remind": "The Outer Watch Automaton records every surveyed lantern and leaves the last line blank. Ask about noting that blank in both logs.",
		"target_line": "The Liaison would note my blank line in both logs? Entered, with thanks, in the same careful ink. An honest blank is a kindness, and the watch lamp stays lit until every traveller is home.",
		"done": "Both logs note the blank line now, neither tidied into an answer. The liaison lamp burned warm until both watches were home.",
		"material": "feather", "count": 3, "coins": 145,
	},
	"automaton_chart_agreement": {
		"giver": "plains-automaton-watch", "target": "plains-mapkeeper",
		"name": "Where Register and Chart Agree",
		"ask": "You heard the register out, so carry one entry westward: tell the Owl Mapkeeper the surveyed lanterns in my pages agree with the inked stretch of the chart, lantern for lantern, and the blank beyond agrees too, honestly blank in both hands.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. Word that register and chart agree, blanks and all, whenever you pass the chart table.",
		"target_line": "The register agrees with my chart, blank for blank? Then the pale pencil has done its work. Tell the Automaton the archive lamp will keep both accounts warm, side by side.",
		"done": "Chart and register rest side by side tonight, agreeing where the road is known and patient where it is not. The watch lamp glows warm over every lantern drawn true.",
		"material": "wickthread", "count": 3, "coins": 145,
	},
	"sable_bench_lantern": {
		"giver": "plains-sable", "target": "plains-briar",
		"name": "First Light for the Empty Bench",
		"ask": "Since you walked the lantern order with me: tell Briar the hearth lantern joins my round now, lit nearest first with the rest, so whoever the wind brings in late sees the bench wake toward home before they reach the door.",
		"remind": "Briar keeps the frontier hearth and one bench empty. Word that the hearth lantern joins the evening round, whenever you pass.",
		"target_line": "Sable lights my hearth lantern with the eastern road? Then the bench, the bowl and the lamp will all be waiting together. Tell Sable nobody here apologises for arriving tired, and supper keeps warm.",
		"done": "The hearth lantern came on with the first of the eastern lights, and the evening wind delivered its guest to a warm bench. The last lantern always points home.",
		"material": "lantern_amber", "count": 2, "coins": 145,
	},
	"quill_bundle_for_aster": {
		"giver": "windgrass-quill", "target": "windgrass-courier",
		"after": "aster_ribbon_patch",
		"name": "A Dry Bundle for the Western Run",
		"ask": "Aster's strap holds with its new ribbon, so the office owes the road a kindness: tell Aster the western reports are bundled dry and spine to spine for the next run, addresses read aloud once for the ones written in a hurry.",
		"remind": "Aster the courier carries the western watch report in a ribbon-patched satchel. A dry bundle ready for the western run, whenever you pass.",
		"target_line": "Quill bundled the reports dry? Then the run home reads easy and every address lands where it should. Tell Quill the courier-station lantern waits warm at the end of it, office included.",
		"done": "The bundle rode dry through the windgrass and every report arrived readable. Quill left the office lamp burning until the last name was home.",
		"material": "wickthread", "count": 3, "coins": 145,
	},
	"signal_steady_for_reed": {
		"giver": "windgrass-signal", "target": "windgrass-reed",
		"after": "reed_boots_by_mat",
		"name": "Steady Light, Written Down",
		"ask": "Reed asked for a longer steady light and got it, so pass the kindness back: tell Reed tonight's steady hours are written beside the weather in my book, so the shelter can plan the kettle around the light and boots stay by the mat.",
		"remind": "Reed keeps the courier shelter where the wind rises first. Tonight's steady hours, written down for the kettle's sake.",
		"target_line": "The Signal Reader wrote the steady hours down for us? Then the kettle stays just shy of singing and every courier finds the door. Tell them the shelter lamp is lit, and nobody apologises for arriving tired.",
		"done": "Three couriers timed the wind by the written hours and found the shelter door by its steady light. The kettle was warm, and every boot was by the mat.",
		"material": "lantern_amber", "count": 2, "coins": 145,
	},
	"waystation_stops_for_envoy": {
		"giver": "windgrass-waystation", "target": "plains-envoy",
		"after": "aster_register_ribbon",
		"name": "Reached Stops, Entered Fair",
		"ask": "The register has its ribbon, so carry one entry to the carts: tell the Turtle Quartermaster the reached supply stops are entered fair in the surveyed pages, western lantern and eastern lantern agreeing, last line blank as always.",
		"remind": "The Turtle Quartermaster loads every cart as if a friend were waiting. Word that the reached stops are entered fair in the register.",
		"target_line": "The register has our reached stops, entered fair? Then the next cart loads for a friend at a stop we know is real. Tell the Automaton the waystation lantern waits warm at every crossing.",
		"done": "The reached stops rest in careful ink and the hoped-for ones stay a kind question. The waystation lamp burns warm until every traveler is home.",
		"material": "stew", "count": 1, "coins": 150,
	},
	"owlwatch_copy_for_register": {
		"giver": "windgrass-owl-watch", "target": "windgrass-waystation",
		"after": "aster_signal_copy",
		"name": "Signal and Register, Nodding",
		"ask": "Aster's copy rests on my table, so carry the comparison onward: tell the Waystation Automaton tonight's signal and the register agree on the western lantern, and merely nod at each other on the eastern one, both readings kept.",
		"remind": "The Waystation Automaton records the surveyed road in careful ink. Tonight's signal compared kindly with the register, whenever you pass.",
		"target_line": "The Signal Keeper sends agreement and a nod, both kept? Entered exactly so, in the same careful ink. A route confirmed is a kindness, and so is a nod honestly recorded. The lamp burns warm.",
		"done": "Agreement and nod rest side by side in the register under a steady light. The Keeper kept a lantern burning for the road home, as always.",
		"material": "feather", "count": 3, "coins": 150,
	},
	"envoy_supper_for_rowan": {
		"giver": "plains-envoy", "target": "plains-rowan",
		"after": "envoy_oil_for_sable",
		"name": "A Crate for the Scout's Return",
		"ask": "Sable's lanterns have their oil, so the carts can spare one more kindness: tell Rowan a covered supper crate waits at the Outer Watch whenever the eastern stretch is walked and done, no report owed before the bowl is empty.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. A covered supper crate waiting, no report owed, whenever your road bends that way.",
		"target_line": "The Quartermaster keeps supper for my return? Then the stretch actually walked ends at a warm crate and a lit lamp. Tell them a lantern you can see is a promise, and this one kept.",
		"done": "Rowan came in with the dusk and ate before reporting anything. The waystation lantern waited warm at the crossing, and the last name on the road was home.",
		"material": "stew", "count": 2, "coins": 160,
	},
	"rowan_order_for_sable": {
		"giver": "plains-rowan", "target": "plains-sable",
		"after": "rowan_logs_for_liaison",
		"name": "The Order, Walked and Seen",
		"ask": "Both logs carry the walked stretch, so one kindness for the lights themselves: tell Sable I walked the eastern lanterns in her order at dusk, nearest first, and from the far grass the road truly wakes one light at a time toward home.",
		"remind": "Sable lights the eastern lanterns in the same order every evening. Word that the order was walked and seen from the far grass.",
		"target_line": "Rowan walked my order and saw it wake? Then nobody has to agree about the old road to walk the new one together. Tell Rowan the last lantern will point the scout home, trimmed like the only one.",
		"done": "The eastern lanterns woke in order over the windgrass, nearest first, all the way home. Rowan kept the Outer Watch lamp trimmed, and the road was a promise kept.",
		"material": "lantern_amber", "count": 3, "coins": 160,
	},
	"liaison_shelf_for_quill": {
		"giver": "plains-owl-liaison", "target": "windgrass-quill",
		"after": "liaison_register_blank",
		"name": "Both Logs, Shelved Dry",
		"ask": "The blank line is noted in both logs, so carry one kindness to the shelves: ask Quill whether copies of the two signal logs may rest beside the western reports, spine to spine, so the watches and the reports can nod at each other dryly.",
		"remind": "Quill shelves the western reports beside the owl observations. A dry shelf for copies of both signal logs, whenever you pass the office.",
		"target_line": "Both logs beside my reports? Two accounts of the same wind, and two watches besides, all deserve a dry shelf. Tell the Liaison the office lamp burns until the last name is home, both watches included.",
		"done": "The log copies rest spine to spine with the reports, agreeing or merely nodding. The liaison lamp burned warm until both watches were home.",
		"material": "wickthread", "count": 3, "coins": 155,
	},
	"automaton_signal_for_owlwatch": {
		"giver": "plains-automaton-watch", "target": "windgrass-owl-watch",
		"after": "automaton_chart_agreement",
		"name": "Register Lanterns for the Tower",
		"ask": "Register and chart agree, so carry the lantern list uphill: tell the Owl Signal Keeper the surveyed lanterns stand in my pages in lighting order, so tonight's signal can be compared kindly, lantern by lantern, agreeing or merely nodding.",
		"remind": "The Owl Signal Keeper compares the western report with the tower signal. The surveyed lanterns in lighting order, for a kind comparison.",
		"target_line": "The register's lanterns in lighting order, for my table? Then signal and register can nod at each other in comfort. Tell the Automaton a signal compared kindly is worth two shouted, and the tower lantern is lit.",
		"done": "Signal and register agreed lantern by lantern under a steady light, neither forced to agree where they only nodded. The watch lamp stayed lit until every traveller was home.",
		"material": "feather", "count": 3, "coins": 155,
	},
	"sable_door_lantern_for_reed": {
		"giver": "plains-sable", "target": "windgrass-reed",
		"after": "sable_bench_lantern",
		"name": "A Lantern for the Shelter Door",
		"ask": "Briar's hearth lantern joins the round, so the order can grow by one kindness: tell Reed the shelter door lantern is lit in the eastern order now, so a courier in rising wind watches the road wake toward boots by the mat and a warm kettle.",
		"remind": "Reed keeps the courier shelter where the wind rises first. Word that the shelter door lantern joins the evening order.",
		"target_line": "Sable lights my door with the eastern road? Then tired couriers watch home wake toward them, one light at a time. Tell Sable the kettle stays just shy of singing, and the shelter lamp is lit.",
		"done": "The shelter door lantern came on in order and three couriers found it through the rising wind. Every boot was by the mat, and the last lantern pointed home.",
		"material": "lantern_amber", "count": 3, "coins": 155,
	},
	"quill_observations_for_signal": {
		"giver": "windgrass-quill", "target": "windgrass-signal",
		"after": "quill_bundle_for_aster",
		"name": "Observations Beside the Weather",
		"ask": "Aster's bundle rode dry, so the shelves owe the tower a kindness: tell the Owl Signal Reader the owl observations are copied fair for the tower book, to rest beside the weather beside every change in the light, no guessing at why.",
		"remind": "The Owl Signal Reader records every change in the tower light and the weather beside it. A fair copy of the owl observations for the tower book.",
		"target_line": "Quill copied the observations fair? Then the book holds light, weather and watching, and guesses at none of them. Tell Quill a steady light means the post is ready, and the tower lantern is lit for the run home.",
		"done": "Observations, weather and light rest together in the tower book under a steady lamp. Quill left the office lamp burning until the last name was home.",
		"material": "feather", "count": 3, "coins": 155,
	},
	"signal_hours_for_aster": {
		"giver": "windgrass-signal", "target": "windgrass-courier",
		"after": "signal_steady_for_reed",
		"name": "Steady Hours for the Western Run",
		"ask": "Reed has the steady hours written down, so pass them to the road itself: tell Aster tonight's steady light is timed for the western run, so the satchel ribbons can flutter home by a light that needs no guessing at all.",
		"remind": "Aster the courier carries the western watch report in a ribbon-patched satchel. Tonight's steady hours, timed for the western run.",
		"target_line": "The Signal Reader timed the light for my run? Then every address lands home by lamplight. Tell them we carry more than supplies, and the courier-station lantern waits warm at the end of it.",
		"done": "Aster ran the western road by the steady light and read the addresses aloud once more under the station lantern, then ran home warm.",
		"material": "wickthread", "count": 3, "coins": 155,
	},
	"waystation_page_for_briar": {
		"giver": "windgrass-waystation", "target": "plains-briar",
		"after": "waystation_stops_for_envoy",
		"name": "A Register Page by the Hearth",
		"ask": "The reached stops are entered fair, so carry one page westward: ask Briar whether a copy of the register's agreed pages may hang by the hearth beside the chart, last line blank, so late arrivals can see the promise kept in careful ink.",
		"remind": "Briar keeps the frontier hearth and one bench empty. A register page for the hearth wall, last line left blank.",
		"target_line": "The register by my hearth, blank line and all? Gladly — bench, bowl, chart and register, all waiting together. Tell the Automaton nobody here apologises for arriving tired, and supper keeps warm.",
		"done": "The register page hangs by the hearth where tired arrivals study it over supper, last line blank for the horizon. The hearth lamp stayed lit until the last name was home.",
		"material": "stew", "count": 2, "coins": 160,
	},
	"owlwatch_stretches_for_mapkeeper": {
		"giver": "windgrass-owl-watch", "target": "plains-mapkeeper",
		"after": "owlwatch_copy_for_register",
		"name": "Only the Seen Stretches, Inked",
		"ask": "Signal and register nod kindly, so carry one comparison to the chart table: tell the Owl Mapkeeper which stretches the tower signal actually saw lit this season, so only those are inked and the rest stays pale pencil and patient.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. The stretches the tower signal actually saw lit, no more than that.",
		"target_line": "The Signal Keeper sends only the seen stretches? Honest surveying, tower and chart alike. Ink for the lit road, pale pencil for the rest, and tell them the archive lamp keeps both accounts warm.",
		"done": "Only the seen stretches are inked, edged in pale pencil, and the chart is truer for it. The Keeper kept a lantern burning for the road home, steady and kind.",
		"material": "feather", "count": 3, "coins": 160,
	},
	"briar_parcel_for_aster": {
		"giver": "plains-briar", "target": "windgrass-courier",
		"after": "briar_lantern_for_rowan",
		"name": "A Parcel for the Courier's Run",
		"ask": "Rowan ate before reporting, so the hearth owes the road another kindness: tell Aster a wrapped parcel waits by the empty bench, supper for the western run, tied with the good string and no questions knotted in.",
		"remind": "Aster runs the western reports out of Windgrass. A wrapped supper parcel by Briar's bench, whenever your road bends that way.",
		"target_line": "Briar's parcel for my run? Then the satchel carries supper beside the reports, and the ribbons will flutter fed. Tell Briar the courier-station lantern waits warm at the end of the run.",
		"done": "Aster ran west with the parcel riding light on top of the reports and ate it under a roadside lantern. Briar set the empty bench by the hearth again, lamp lit for whoever the wind brings next.",
		"material": "stew", "count": 2, "coins": 150,
	},
	"mapkeeper_chart_for_quill": {
		"giver": "plains-mapkeeper", "target": "windgrass-quill",
		"after": "mapkeeper_cart_margin",
		"name": "A Pale Chart for the Report Shelf",
		"ask": "Three cart stops are inked and the rest stay pale, so carry one copy east: ask Quill whether a pale-pencil chart may shelve beside the western reports, blanks honest, so a courier planning a run can see what is known and what is merely hoped.",
		"remind": "Quill shelves the western reports beside the owl observations. A pale chart for the shelf, blanks kept honest.",
		"target_line": "The Mapkeeper's chart for my shelf? Gladly. Two accounts of the same road both deserve a dry shelf, and the blank half is the truest part. Tell them the office lamp burns until the last name is home.",
		"done": "The chart shelves spine to spine with the reports, inked only as far as the road is known. Quill left the office lamp lit over it, and the next courier planned the run warm and unhurried.",
		"material": "feather", "count": 3, "coins": 150,
	},
	"aster_ribbon_for_signal": {
		"giver": "windgrass-courier", "target": "windgrass-signal",
		"after": "aster_signal_copy",
		"name": "A Ribbon for the Tower Light",
		"ask": "The signal keeper has the report's last page, so carry one ribbon uphill: tell the Owl Signal Reader a spare satchel ribbon waits for the tower rail, bright enough that a courier in rising wind can pick the light out from the grass.",
		"remind": "The Owl Signal Reader keeps the tower light over Windgrass. A bright ribbon for the tower rail, whenever your road climbs that way.",
		"target_line": "Aster's ribbon for my rail? Gladly. We record changes and do not guess at them, but a ribbon that helps couriers home needs no guessing. Tell Aster the watch light burns steady for the run.",
		"done": "The ribbon stirs on the tower rail beside the steady light, bright against the dusk grass. Aster's satchel ribbons fluttered all the way home, and the shelter door was easy to find.",
		"material": "wickthread", "count": 3, "coins": 145,
	},
	"reed_warm_stop_for_mapkeeper": {
		"giver": "windgrass-reed", "target": "plains-mapkeeper",
		"after": "reed_reports_shelf",
		"name": "A Warm Stop, Surveyed Honestly",
		"ask": "Quill's bundles dry by my kettle now, so return one kindness west: ask the Owl Mapkeeper whether the courier shelter may be inked as a warm stop on the surveyed road — but only once they have come and seen the kettle themselves. Ink what is walked, pencil the rest.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. An invitation to survey the shelter kettle in person, boots by the mat.",
		"target_line": "Reed invites a survey of the kettle? That is honest cartography. I will come, drink, and ink exactly one warm stop, no more. Tell Reed the archive lamp will keep the copy warm.",
		"done": "The Mapkeeper came, left boots by the mat, and inked one small warm stop where the shelter stands. Reed kept the kettle just shy of singing and the shelter lamp lit for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 145,
	},
	"fen_onward_briar_fifth": {
		"giver": "underroot-fen", "target": "plains-briar",
		"after": "fen_lamp_for_the_round",
		"name": "Folded Blanket for Briar, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Briar at the frontier hearth bench: a folded blanket for the hearth cot is theirs, with thanks and no hurry attached.",
		"remind": "Briar keeps the frontier hearth bench. A folded blanket for the hearth cot for them, whenever your road passes kindly.",
		"target_line": "Fen's gift, carried onward? Gladly. Tell Fen the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the frontier hearth bench in warm lamplight, received like it was always expected. Fen left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 176,
	},
	"tiller_onward_mapkeeper_fifth": {
		"giver": "underroot-tiller", "target": "plains-mapkeeper",
		"after": "tiller_stone_shelf_snack",
		"name": "Dried Berries for the Mapkeeper, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask the Mapkeeper at the frontier chart table whether a twist of dried berries, counted twice would serve, from my hands to theirs by way of yours.",
		"remind": "the Mapkeeper at the frontier chart table. Ask whether a twist of dried berries, counted twice would serve, whenever you pass.",
		"target_line": "From Tiller, by your carrying? Then yes, gladly. Tell Tiller thanks travels back the same road it came.",
		"done": "It serves, and then some: the frontier chart table looks kinder for it in the evening light, and Tiller chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 177,
	},
	"vale_onward_courier_fifth": {
		"giver": "underroot-vale", "target": "windgrass-courier",
		"after": "vale_seedlings_for_the_beds",
		"name": "Wide-Margin Copy for Aster, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Aster, who keeps the courier satchel route, that a wide-margin copy, both readings kept waits for them whenever the road is kind.",
		"remind": "Aster keeps the courier satchel route. Word that a wide-margin copy, both readings kept waits, no hurry on it.",
		"target_line": "Vale thought of us? Then the day improves. Tell Vale the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the courier satchel route, both readings of the day kept side by side. Vale put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 178,
	},
	"pip_onward_reed_fifth": {
		"giver": "underroot-pip", "target": "windgrass-reed",
		"after": "pip_stores_for_the_watch",
		"name": "Lantern Word for Reed, Passed Onward",
		"ask": "Pass this onward for me: word of the last lantern, straight and bright, for Reed at the courier shelter kettle. A kindness received is only finished when it is moving again.",
		"remind": "Reed at the courier shelter kettle. Word of the last lantern, straight and bright, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Pip? That is the best kind. Tell Pip it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the courier shelter kettle and is already being talked of as something to pass on. Pip smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 179,
	},
	"jun_onward_fen_fifth": {
		"giver": "underroot-jun", "target": "underroot-fen",
		"after": "jun_rim_for_the_blankets",
		"name": "Pale Pebbles for Fen, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a handful of pale pebbles for the bed edges to Fen at the rest hall hearth cot, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Fen keeps the rest hall hearth cot. A handful of pale pebbles for the bed edges for them, with the road's thanks.",
		"target_line": "For us, from Jun? Gladly, and tell Jun the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the rest hall hearth cot: thanks, lamplight, and a promise to pass the next kindness on. Jun counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 180,
	},
	"nell_onward_orrin_fifth": {
		"giver": "underroot-nell", "target": "underroot-orrin",
		"after": "nell_shelf_page_for_vale",
		"name": "Woven Basket for Orrin, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Orrin at the refuge lantern round to accept a wide woven basket, rim high, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Orrin at the refuge lantern round. Neighbour to neighbour: a wide woven basket, rim high, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Nell? Accepted with both hands. Tell Nell our door answers theirs, always.",
		"done": "Accepted with both hands at the refuge lantern round, door answering door down the road. Nell left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 181,
	},
	"orrin_onward_tiller_fifth": {
		"giver": "underroot-orrin", "target": "underroot-tiller",
		"after": "orrin_snack_for_the_watch",
		"name": "Lantern Light for Tiller, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Tiller at the provision shelves: a lantern lit in the same kind order is theirs, with thanks and no hurry attached.",
		"remind": "Tiller keeps the provision shelves. A lantern lit in the same kind order for them, whenever your road passes kindly.",
		"target_line": "Orrin's gift, carried onward? Gladly. Tell Orrin the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the provision shelves in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 182,
	},
	"bram_onward_vale_fifth": {
		"giver": "underroot-bram", "target": "underroot-vale",
		"after": "bram_cot_stone_for_fen",
		"name": "Seam Stones for Vale, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Vale at the survey archive whether a barrow of seam stones, edged kind would serve, from my hands to theirs by way of yours.",
		"remind": "Vale at the survey archive. Ask whether a barrow of seam stones, edged kind would serve, whenever you pass.",
		"target_line": "From Bram, by your carrying? Then yes, gladly. Tell Bram thanks travels back the same road it came.",
		"done": "It serves, and then some: the survey archive looks kinder for it in the evening light, and Bram chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 183,
	},
	"briar_onward_pip_fifth": {
		"giver": "plains-briar", "target": "underroot-pip",
		"after": "briar_parcel_for_aster",
		"name": "Hearth Bowl for Pip, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Pip, who keeps the warden's lantern round, that a warm bowl set for the next traveller waits for them whenever the road is kind.",
		"remind": "Pip keeps the warden's lantern round. Word that a warm bowl set for the next traveller waits, no hurry on it.",
		"target_line": "Briar thought of us? Then the day improves. Tell Briar the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the warden's lantern round, both readings of the day kept side by side. Briar put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 184,
	},
	"mapkeeper_onward_nell_fifth": {
		"giver": "plains-mapkeeper", "target": "underroot-nell",
		"after": "mapkeeper_chart_for_quill",
		"name": "Surveyed Road for Nell, Passed Onward",
		"ask": "Pass this onward for me: a surveyed road line, blank spaces honest, for Nell at the weaver's baskets. A kindness received is only finished when it is moving again.",
		"remind": "Nell at the weaver's baskets. A surveyed road line, blank spaces honest, passed onward whenever your road bends there.",
		"target_line": "Passed onward from the Mapkeeper? That is the best kind. Tell the Mapkeeper it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the weaver's baskets and is already being talked of as something to pass on. the Mapkeeper smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 185,
	},
	"courier_onward_bram_fifth": {
		"giver": "windgrass-courier", "target": "underroot-bram",
		"after": "aster_ribbon_for_signal",
		"name": "Carried Report for Bram, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a report carried like supplies, read aloud once to Bram at the refuge paving seams, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Bram keeps the refuge paving seams. A report carried like supplies, read aloud once for them, with the road's thanks.",
		"target_line": "For us, from Aster? Gladly, and tell Aster the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the refuge paving seams: thanks, lamplight, and a promise to pass the next kindness on. Aster counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 186,
	},
	"reed_onward_jun_fifth": {
		"giver": "windgrass-reed", "target": "underroot-jun",
		"after": "reed_warm_stop_for_mapkeeper",
		"name": "Shelter Kettle for Jun, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Jun at the glowcap beds to accept a kettle kept just shy of singing, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Jun at the glowcap beds. Neighbour to neighbour: a kettle kept just shy of singing, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Reed? Accepted with both hands. Tell Reed our door answers theirs, always.",
		"done": "Accepted with both hands at the glowcap beds, door answering door down the road. Reed left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 187,
	},
	"envoy_onward_liaison_third": {
		"giver": "plains-envoy", "target": "plains-owl-liaison",
		"after": "envoy_supper_for_rowan",
		"name": "Road Blanket for the Owl Liaison, Third Ask",
		"ask": "Pass this onward for me: a folded road blanket, counted twice, for the Owl Liaison at the two signal logs. A kindness received is only finished when it is moving again.",
		"remind": "The Owl Liaison at the two signal logs. A folded road blanket, counted twice, passed onward whenever your road bends there.",
		"target_line": "For us, from the Quartermaster? Gladly, and tell the Quartermaster the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the two signal logs and is already being talked of as something to pass on. The Quartermaster smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 150,
	},
	"rowan_onward_envoy_third": {
		"giver": "plains-rowan", "target": "plains-envoy",
		"after": "rowan_order_for_sable",
		"name": "Walked Miles for the Quartermaster, Third Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask the Quartermaster at the supply carts to accept a fair copy of the miles actually walked, blanks kept honest, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "The Quartermaster at the supply carts. Neighbour to neighbour: a fair copy of the miles actually walked, blanks kept honest, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Rowan? Accepted with both hands. Tell Rowan our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the supply carts, door answering door down the road. Rowan left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 151,
	},
	"liaison_onward_rowan_third": {
		"giver": "plains-owl-liaison", "target": "plains-rowan",
		"after": "liaison_shelf_for_quill",
		"name": "Both Logs for Rowan, Third Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Rowan at the Outer Watch: a page ruled for two hands at once is theirs, with thanks and no hurry attached.",
		"remind": "Rowan keeps the Outer Watch. A page ruled for two hands at once for them, whenever your road passes kindly.",
		"target_line": "The Owl Liaison's gift, carried onward? Gladly. Tell the Owl Liaison the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the Outer Watch: thanks, lamplight, and a promise to pass the next kindness on. The Owl Liaison counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 152,
	},
	"watch_onward_sable_third": {
		"giver": "plains-automaton-watch", "target": "plains-sable",
		"after": "automaton_signal_for_owlwatch",
		"name": "Blank Line for Sable, Third Ask",
		"ask": "One more kindness, then, and a glad one: carry a fresh register page with the last line left blank to Sable at the eastern lanterns, and tell them it comes with thanks and no hurry attached.",
		"remind": "Sable at the eastern lanterns. A fresh register page with the last line left blank for them, whenever your road passes kindly.",
		"target_line": "From the Outer Watch Automaton, by your carrying? Then yes, gladly. Tell the Outer Watch Automaton thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the eastern lanterns in warm lamplight, received like it was always expected. The Outer Watch Automaton left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 153,
	},
	"sable_onward_watch_third": {
		"giver": "plains-sable", "target": "plains-automaton-watch",
		"after": "sable_door_lantern_for_reed",
		"name": "Trimmed Wick for the Outer Watch Automaton, Third Ask",
		"ask": "One more door I have not sent you to: ask the Outer Watch Automaton at the outer register whether a spare wick, trimmed like it was the only one would serve, from my hands to theirs by way of yours.",
		"remind": "The Outer Watch Automaton at the outer register. Ask whether a spare wick, trimmed like it was the only one would serve, whenever you pass.",
		"target_line": "Sable thought of us? Then the day improves. Tell Sable the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the outer register looks kinder for it in the evening light, and Sable chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 154,
	},
	"quill_onward_waystation_third": {
		"giver": "windgrass-quill", "target": "windgrass-waystation",
		"after": "quill_observations_for_signal",
		"name": "Dry Shelf for the Waystation Automaton, Third Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell the Waystation Automaton, who keeps the waystation register, that a dry shelf label, spine to spine waits for them whenever the road is kind.",
		"remind": "The Waystation Automaton keeps the waystation register. Word that a dry shelf label, spine to spine waits, no hurry on it.",
		"target_line": "Passed onward from Quill? That is the best kind. Tell Quill it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the waystation register, both readings of the day kept side by side. Quill put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 155,
	},
	"signal_onward_quill_third": {
		"giver": "windgrass-signal", "target": "windgrass-quill",
		"after": "signal_hours_for_aster",
		"name": "Steady Light for Quill, Third Ask",
		"ask": "Pass this onward for me: a note of the steady hours, no guessing attached, for Quill at the report shelves. A kindness received is only finished when it is moving again.",
		"remind": "Quill at the report shelves. A note of the steady hours, no guessing attached, passed onward whenever your road bends there.",
		"target_line": "For us, from the Owl Signal Reader? Gladly, and tell the Owl Signal Reader the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the report shelves and is already being talked of as something to pass on. The Owl Signal Reader smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 156,
	},
	"waystation_onward_signal_third": {
		"giver": "windgrass-waystation", "target": "windgrass-signal",
		"after": "waystation_page_for_briar",
		"name": "Careful Ink for the Owl Signal Reader, Third Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask the Owl Signal Reader at the tower light to accept a bottle of careful ink for the register, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "The Owl Signal Reader at the tower light. Neighbour to neighbour: a bottle of careful ink for the register, whenever you pass.",
		"target_line": "Neighbour to neighbour, from the Waystation Automaton? Accepted with both hands. Tell the Waystation Automaton our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the tower light, door answering door down the road. The Waystation Automaton left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 157,
	},
	"watch_onward_briar_third": {
		"giver": "windgrass-owl-watch", "target": "plains-briar",
		"after": "owlwatch_stretches_for_mapkeeper",
		"name": "Compared Kindly for Briar, Third Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Briar at the frontier hearth: a comparison table with room for a nod is theirs, with thanks and no hurry attached.",
		"remind": "Briar keeps the frontier hearth. A comparison table with room for a nod for them, whenever your road passes kindly.",
		"target_line": "The Owl Signal Keeper's gift, carried onward? Gladly. Tell the Owl Signal Keeper the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the frontier hearth: thanks, lamplight, and a promise to pass the next kindness on. The Owl Signal Keeper counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 158,
	},
	"envoy_onward_watch_fourth": {
		"giver": "plains-envoy", "target": "plains-automaton-watch",
		"after": "envoy_onward_liaison_third",
		"name": "Shade Cloth for the Outer Watch Automaton, Fourth Ask",
		"ask": "One more kindness, then, and a glad one: carry a square of shade cloth for the cart bench to the Outer Watch Automaton at the outer register, and tell them it comes with thanks and no hurry attached.",
		"remind": "The Outer Watch Automaton at the outer register. A square of shade cloth for the cart bench for them, whenever your road passes kindly.",
		"target_line": "From the Quartermaster, by your carrying? Then yes, gladly. Tell the Quartermaster thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the outer register in warm lamplight, received like it was always expected. The Quartermaster left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 162,
	},
	"rowan_onward_quill_fourth": {
		"giver": "plains-rowan", "target": "windgrass-quill",
		"after": "rowan_onward_envoy_third",
		"name": "Seed-Head Marker for Quill, Fourth Ask",
		"ask": "One more door I have not sent you to: ask Quill at the report shelves whether a pale marker for the windgrass edge would serve, from my hands to theirs by way of yours.",
		"remind": "Quill at the report shelves. Ask whether a pale marker for the windgrass edge would serve, whenever you pass.",
		"target_line": "Rowan thought of us? Then the day improves. Tell Rowan the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the report shelves looks kinder for it in the evening light, and Rowan chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 163,
	},
	"liaison_onward_envoy_fourth": {
		"giver": "plains-owl-liaison", "target": "plains-envoy",
		"after": "liaison_onward_rowan_third",
		"name": "Evening Reading for the Quartermaster, Fourth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell the Quartermaster, who keeps the supply carts, that an invitation to hear both logs read aloud waits for them whenever the road is kind.",
		"remind": "The Quartermaster keeps the supply carts. Word that an invitation to hear both logs read aloud waits, no hurry on it.",
		"target_line": "Passed onward from the Owl Liaison? That is the best kind. Tell the Owl Liaison it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the supply carts, both readings of the day kept side by side. The Owl Liaison put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 164,
	},
	"watch_onward_rowan_fourth": {
		"giver": "plains-automaton-watch", "target": "plains-rowan",
		"after": "watch_onward_sable_third",
		"name": "Surveyed Lanterns for Rowan, Fourth Ask",
		"ask": "Pass this onward for me: a careful list of the lanterns actually surveyed, for Rowan at the Outer Watch. A kindness received is only finished when it is moving again.",
		"remind": "Rowan at the Outer Watch. A careful list of the lanterns actually surveyed, passed onward whenever your road bends there.",
		"target_line": "For us, from the Outer Watch Automaton? Gladly, and tell the Outer Watch Automaton the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the Outer Watch and is already being talked of as something to pass on. The Outer Watch Automaton smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 165,
	},
	"sable_onward_liaison_fourth": {
		"giver": "plains-sable", "target": "plains-owl-liaison",
		"after": "sable_onward_watch_third",
		"name": "Lantern Order for the Owl Liaison, Fourth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask the Owl Liaison at the two signal logs to accept the evening lighting order, written plain, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "The Owl Liaison at the two signal logs. Neighbour to neighbour: the evening lighting order, written plain, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Sable? Accepted with both hands. Tell Sable our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the two signal logs, door answering door down the road. Sable left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 166,
	},
	"quill_onward_sable_fourth": {
		"giver": "windgrass-quill", "target": "plains-sable",
		"after": "quill_onward_waystation_third",
		"name": "Two Accounts for Sable, Fourth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Sable at the eastern lanterns: a ribbon to mark where two accounts merely nod is theirs, with thanks and no hurry attached.",
		"remind": "Sable keeps the eastern lanterns. A ribbon to mark where two accounts merely nod for them, whenever your road passes kindly.",
		"target_line": "Quill's gift, carried onward? Gladly. Tell Quill the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the eastern lanterns: thanks, lamplight, and a promise to pass the next kindness on. Quill counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 167,
	},
	"signal_onward_waystation_fourth": {
		"giver": "windgrass-signal", "target": "windgrass-waystation",
		"after": "signal_onward_quill_third",
		"name": "Weather Beside It for the Waystation Automaton, Fourth Ask",
		"ask": "One more kindness, then, and a glad one: carry the weather written beside the light, kindly to the Waystation Automaton at the waystation register, and tell them it comes with thanks and no hurry attached.",
		"remind": "The Waystation Automaton at the waystation register. The weather written beside the light, kindly for them, whenever your road passes kindly.",
		"target_line": "From the Owl Signal Reader, by your carrying? Then yes, gladly. Tell the Owl Signal Reader thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the waystation register in warm lamplight, received like it was always expected. The Owl Signal Reader left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 168,
	},
	"waystation_onward_watch_fourth": {
		"giver": "windgrass-waystation", "target": "windgrass-owl-watch",
		"after": "waystation_onward_signal_third",
		"name": "Agreed Pages for the Owl Signal Keeper, Fourth Ask",
		"ask": "One more door I have not sent you to: ask the Owl Signal Keeper at the signal tower whether a ribbon for the pages where both lanterns agree would serve, from my hands to theirs by way of yours.",
		"remind": "The Owl Signal Keeper at the signal tower. Ask whether a ribbon for the pages where both lanterns agree would serve, whenever you pass.",
		"target_line": "The Waystation Automaton thought of us? Then the day improves. Tell the Waystation Automaton the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the signal tower looks kinder for it in the evening light, and the Waystation Automaton chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 169,
	},
	"watch_onward_signal_fourth": {
		"giver": "windgrass-owl-watch", "target": "windgrass-signal",
		"after": "watch_onward_briar_third",
		"name": "Tower Rail for the Owl Signal Reader, Fourth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell the Owl Signal Reader, who keeps the tower light, that a cushion for the tower rail at dusk waits for them whenever the road is kind.",
		"remind": "The Owl Signal Reader keeps the tower light. Word that a cushion for the tower rail at dusk waits, no hurry on it.",
		"target_line": "Passed onward from the Owl Signal Keeper? That is the best kind. Tell the Owl Signal Keeper it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the tower light, both readings of the day kept side by side. The Owl Signal Keeper put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 170,
	},
	"fen_onward_envoy_sixth": {
		"giver": "underroot-fen", "target": "plains-envoy",
		"after": "fen_onward_briar_fifth",
		"name": "Hearth Cot for the Quartermaster, Sixth Ask",
		"ask": "One more door I have not sent you to: ask the Quartermaster at the supply carts whether a second blanket for the hearth cot would serve, from my hands to theirs by way of yours.",
		"remind": "The Quartermaster at the supply carts. Ask whether a second blanket for the hearth cot would serve, whenever you pass.",
		"target_line": "Fen thought of us? Then the day improves. Tell Fen the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the supply carts looks kinder for it in the evening light, and Fen chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 198,
	},
	"vale_onward_rowan_sixth": {
		"giver": "underroot-vale", "target": "plains-rowan",
		"after": "vale_onward_courier_fifth",
		"name": "Wide Margin for Rowan, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Rowan, who keeps the Outer Watch, that a margin-wide page for two readings waits for them whenever the road is kind.",
		"remind": "Rowan keeps the Outer Watch. Word that a margin-wide page for two readings waits, no hurry on it.",
		"target_line": "Passed onward from Vale? That is the best kind. Tell Vale it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the Outer Watch, both readings of the day kept side by side. Vale put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 199,
	},
	"pip_onward_liaison_sixth": {
		"giver": "underroot-pip", "target": "plains-owl-liaison",
		"after": "pip_onward_reed_fifth",
		"name": "Dusk Round for the Owl Liaison, Sixth Ask",
		"ask": "Pass this onward for me: a spare lantern sleeve for the dusk round, for the Owl Liaison at the two signal logs. A kindness received is only finished when it is moving again.",
		"remind": "The Owl Liaison at the two signal logs. A spare lantern sleeve for the dusk round, passed onward whenever your road bends there.",
		"target_line": "For us, from Pip? Gladly, and tell Pip the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the two signal logs and is already being talked of as something to pass on. Pip smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 200,
	},
	"jun_onward_watch_sixth": {
		"giver": "underroot-jun", "target": "plains-automaton-watch",
		"after": "jun_onward_fen_fifth",
		"name": "Smaller Caps for the Outer Watch Automaton, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask the Outer Watch Automaton at the outer register to accept a pale pebble row for the smaller caps, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "The Outer Watch Automaton at the outer register. Neighbour to neighbour: a pale pebble row for the smaller caps, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Jun? Accepted with both hands. Tell Jun our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the outer register, door answering door down the road. Jun left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 201,
	},
	"tiller_onward_sable_sixth": {
		"giver": "underroot-tiller", "target": "plains-sable",
		"after": "tiller_onward_mapkeeper_fifth",
		"name": "Counted Twice for Sable, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Sable at the eastern lanterns: a twist of dried berries, counted twice is theirs, with thanks and no hurry attached.",
		"remind": "Sable keeps the eastern lanterns. A twist of dried berries, counted twice for them, whenever your road passes kindly.",
		"target_line": "Tiller's gift, carried onward? Gladly. Tell Tiller the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the eastern lanterns: thanks, lamplight, and a promise to pass the next kindness on. Tiller counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 202,
	},
	"nell_onward_quill_sixth": {
		"giver": "underroot-nell", "target": "windgrass-quill",
		"after": "nell_onward_orrin_fifth",
		"name": "Wide Rim for Quill, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a wide-rimmed basket, loose and welcoming to Quill at the report shelves, and tell them it comes with thanks and no hurry attached.",
		"remind": "Quill at the report shelves. A wide-rimmed basket, loose and welcoming for them, whenever your road passes kindly.",
		"target_line": "From Nell, by your carrying? Then yes, gladly. Tell Nell thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the report shelves in warm lamplight, received like it was always expected. Nell left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 203,
	},
	"orrin_onward_signal_sixth": {
		"giver": "underroot-orrin", "target": "windgrass-signal",
		"after": "orrin_onward_tiller_fifth",
		"name": "Lighting Order for the Owl Signal Reader, Sixth Ask",
		"ask": "One more door I have not sent you to: ask the Owl Signal Reader at the tower light whether the lighting order, lamp by lamp would serve, from my hands to theirs by way of yours.",
		"remind": "The Owl Signal Reader at the tower light. Ask whether the lighting order, lamp by lamp would serve, whenever you pass.",
		"target_line": "Orrin thought of us? Then the day improves. Tell Orrin the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the tower light looks kinder for it in the evening light, and Orrin chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 204,
	},
	"bram_onward_waystation_sixth": {
		"giver": "underroot-bram", "target": "windgrass-waystation",
		"after": "bram_onward_vale_fifth",
		"name": "Flat Stone for the Waystation Automaton, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell the Waystation Automaton, who keeps the waystation register, that a flat stone dressed smooth for a threshold waits for them whenever the road is kind.",
		"remind": "The Waystation Automaton keeps the waystation register. Word that a flat stone dressed smooth for a threshold waits, no hurry on it.",
		"target_line": "Passed onward from Bram? That is the best kind. Tell Bram it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the waystation register, both readings of the day kept side by side. Bram put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 205,
	},
	"envoy_onward_quill_fifth": {
		"giver": "plains-envoy", "target": "windgrass-quill",
		"after": "envoy_onward_watch_fourth",
		"name": "Waybills for the Report Office",
		"ask": "The watch register has its crate tally, so the carts owe the report office a kindness: tell Quill a bundle of spare waybills rides on top of the next load, so western reports and supply stops can be read side by side, agreeing or merely nodding.",
		"remind": "Quill keeps the western reports beside the owl observations. Spare waybills on the next cart, whenever your road bends that way.",
		"target_line": "The Quartermaster sends waybills? Then report and cart can nod at each other in comfort. Tell them the office lamp burns until the last name is home, carts included.",
		"done": "The waybills sit spine to spine with the western reports, neither forced to agree. The Quartermaster loaded the next cart as if a friend were waiting, under the warm yard lamp.",
		"material": "wickthread", "count": 3, "coins": 192,
	},
	"rowan_onward_watch_fifth": {
		"giver": "plains-rowan", "target": "plains-automaton-watch",
		"after": "rowan_onward_quill_fourth",
		"name": "The Walked Stretch, for the Register",
		"ask": "Quill has the fair copy, so carry the walked stretch to the register itself: tell the Outer Watch Automaton which lanterns I actually passed this season, no farther, so the surveyed line stays honest and the last line stays blank.",
		"remind": "The Outer Watch Automaton records every surveyed lantern and leaves the last line blank. The stretch actually walked, whenever you pass.",
		"target_line": "Rowan reports only the lanterns passed? Entered, with thanks, in the same careful ink. An honest blank is a kindness, and the watch lamp stays lit until every traveller is home.",
		"done": "Only the passed lanterns are entered, the rest left honestly blank. Rowan trimmed the Outer Watch lamp and walked home by its warm light.",
		"material": "feather", "count": 3, "coins": 194,
	},
	"liaison_onward_sable_fifth": {
		"giver": "plains-owl-liaison", "target": "plains-sable",
		"after": "liaison_onward_envoy_fourth",
		"name": "Both Logs, for the Lantern Keeper",
		"ask": "The Quartermaster has heard both logs read aloud, so carry them east: tell Sable the lantern order appears in both watches' logs now, read kindly whether the two accounts agree or merely nod, so no evening's lighting goes unthanked.",
		"remind": "Sable lights the eastern lanterns in the same order every evening. Word that both logs carry the lantern order, whenever you pass.",
		"target_line": "Both logs carry my lantern order? Then each wick gets trimmed like it was the only one, and the last light will point home. Tell the Liaison the road thanks both watches.",
		"done": "Both logs note the lantern order now, neither tidied into the other. The liaison lamp burned warm until both watches were home.",
		"material": "lantern_amber", "count": 3, "coins": 196,
	},
	"watch_onward_signal_fifth": {
		"giver": "plains-automaton-watch", "target": "windgrass-signal",
		"after": "watch_onward_rowan_fourth",
		"name": "A Blank Line for the Tower",
		"ask": "Rowan's walked stretch is entered, so one kindness uphill: ask the Owl Signal Reader whether the tower log may note the register's blank last line, so neither record mistakes an honest blank for a missing page.",
		"remind": "The Owl Signal Reader keeps the tower light and its log. Ask about noting the register's blank line, whenever you pass.",
		"target_line": "The Automaton would have my log note its blank? Gladly. We record changes and honest blanks alike, and a light kept for travellers needs no guessing at all. Tell it the tower lantern is lit.",
		"done": "The tower log notes the blank line now, beside the steady light. The watch lamp burned warm until every traveller was home.",
		"material": "feather", "count": 3, "coins": 198,
	},
	"sable_onward_waystation_fifth": {
		"giver": "plains-sable", "target": "windgrass-waystation",
		"after": "sable_onward_liaison_fourth",
		"name": "Lantern Order for the Register",
		"ask": "The Liaison's logs carry the order, so pass it to the register: tell the Waystation Automaton the eastern lanterns are lit nearest first each evening, so its surveyed pages can note the road waking toward home, last line blank as always.",
		"remind": "The Waystation Automaton records the surveyed road in careful ink. The lantern order, nearest first, whenever you pass.",
		"target_line": "Sable sends the lantern order? Entered, with thanks. A route confirmed is a kindness to whoever walks it next, and the waystation lamp burns warm for the keeper.",
		"done": "The order is entered lamp by lamp and the last line stays blank for the horizon. Sable lit the eastern lanterns that evening under a kind sky, each one pointing home.",
		"material": "lantern_amber", "count": 3, "coins": 200,
	},
	"quill_onward_envoy_fifth": {
		"giver": "windgrass-quill", "target": "plains-envoy",
		"after": "quill_onward_sable_fourth",
		"name": "Report Copies for the Carts",
		"ask": "Sable has the office's thanks, so one kindness to the carts: tell the Turtle Quartermaster a fair copy of the western report's supply page waits at the office, so loads can be planned by what the road actually said, not what we hoped it said.",
		"remind": "The Turtle Quartermaster loads every cart as if a friend were waiting at the far end. A fair copy of the supply page, whenever you pass.",
		"target_line": "Quill copied the supply page fair? Then the carts load by the road's own words, and a flask extra rides on top for whoever is waiting. Tell Quill the yard lamp thanks the office.",
		"done": "The copy rode out with the next cart, read at every stop by lamplight. Quill kept the office lamp lit until the last name was home.",
		"material": "wickthread", "count": 3, "coins": 202,
	},
	"signal_onward_owlwatch_fifth": {
		"giver": "windgrass-signal", "target": "windgrass-owl-watch",
		"after": "signal_onward_waystation_fourth",
		"name": "Steady Hours for the Signal Keeper",
		"ask": "The waystation register has the steady hours, so carry them to the other tower: tell the Owl Signal Keeper tonight's light burns steady a little longer, so report and signal can be compared kindly in the same warm hour.",
		"remind": "The Owl Signal Keeper compares the western report with the tower signal. Tonight's steady hours, whenever you pass.",
		"target_line": "A longer steady light from the Reader? Then the two accounts can nod at each other in comfort. Tell them a signal compared kindly is worth two shouted, and this tower's lantern answers theirs.",
		"done": "Both towers burned steady through the same warm hour, neither account forced to agree. The signal light stayed lit until the last courier was home.",
		"material": "lantern_amber", "count": 3, "coins": 204,
	},
	"waystation_onward_rowan_fifth": {
		"giver": "windgrass-waystation", "target": "plains-rowan",
		"after": "waystation_onward_watch_fourth",
		"name": "Register Pages for the Scout",
		"ask": "The Signal Keeper has the register copy, so one page for the road itself: tell Rowan the surveyed pages note a dry bench and a warm lamp at the waystation whenever the eastern stretch is walked and done, no report owed before resting.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. A dry bench and warm lamp at the waystation, no report owed.",
		"target_line": "The register keeps a bench for my return? Then the stretch actually walked ends at a warm lamp, and that is a mark worth inking. Tell the Automaton the Outer Watch lamp will point me home.",
		"done": "Rowan rested at the waystation bench before reporting anything, and the register noted only that the lamp was lit. The road home glowed warm the whole way.",
		"material": "stew", "count": 2, "coins": 206,
	},
	"owlwatch_onward_liaison_fifth": {
		"giver": "windgrass-owl-watch", "target": "plains-owl-liaison",
		"after": "watch_onward_signal_fourth",
		"name": "Tower Notes for Both Logs",
		"ask": "The Signal Reader has the tower copy, so carry the notes to both watches: tell the Owl Liaison the tower's compared pages may be read aloud with both logs, agreeing or merely nodding, so no watch keeps its evenings alone.",
		"remind": "The Owl Liaison keeps two signal logs on one table and reads them aloud every evening. The tower's compared pages, whenever you pass.",
		"target_line": "The Signal Keeper offers the compared pages to both logs? Gladly. A road between people who remember differently is still a road, and tonight all three accounts will hear the same honest miles.",
		"done": "The compared pages were read aloud under the liaison lamp, neither watch tidied into the other. Every lamp on the road burned warm home.",
		"material": "feather", "count": 3, "coins": 208,
	},
	"envoy_onward_briar_sixth": {
		"giver": "plains-envoy", "target": "plains-briar",
		"after": "envoy_onward_quill_fifth",
		"name": "A Crate for the Empty Bench, Again",
		"ask": "Quill's waybills are shelved, so the carts owe the hearth another kindness: tell Briar one more crate of road supplies rides on top of the next load, for whoever the wind brings in late to the empty bench.",
		"remind": "Briar keeps the frontier hearth and one bench empty. One more crate on the next cart, whenever you pass.",
		"target_line": "The Quartermaster sends another crate? Then the bench, the bowl and the lamp will all be waiting together. Tell them nobody here apologises for arriving tired either.",
		"done": "The crate arrived before the evening wind and the bench filled by suppertime. Briar kept the hearth lamp lit until the last name on the road was home.",
		"material": "stew", "count": 2, "coins": 212,
	},
	"rowan_onward_mapkeeper_sixth": {
		"giver": "plains-rowan", "target": "plains-mapkeeper",
		"after": "rowan_onward_watch_fifth",
		"name": "Ink Only What Was Walked, Again",
		"ask": "The register has the walked stretch, so carry it to the chart table once more: ask the Owl Mapkeeper to ink only the lanterns I passed this season and leave the rest in pale pencil, blanks kept honest.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. Ink for the passed lanterns, pale pencil for the rest.",
		"target_line": "Rowan walked only that far again? Honest surveying. Ink for the walked stretch, pale pencil for the rest, and the blank left a question. Tell Rowan the archive lamp will keep a copy warm.",
		"done": "Only the walked stretch is inked, edged in pale pencil, and the chart is truer for it. The archive lamp glows warm over every road drawn as it was actually travelled.",
		"material": "feather", "count": 3, "coins": 214,
	},
	"liaison_onward_courier_sixth": {
		"giver": "plains-owl-liaison", "target": "windgrass-courier",
		"after": "liaison_onward_sable_fifth",
		"name": "Both Logs, for the Courier",
		"ask": "Sable has heard both logs, so carry them to the fastest feet on the road: tell Aster both watches' logs note the courier runs kindly, read aloud whether they agree or not, so no run home goes unthanked.",
		"remind": "Aster the courier runs the western road with ribbons on the satchel. Word that both logs note the runs, whenever you pass.",
		"target_line": "Both logs note my runs? Then every ribbon on this strap just got heavier with thanks. Tell the Liaison the courier-station lantern waits warm at the end of every run, including this one.",
		"done": "Aster read the addresses aloud once more under the station lantern, both logs thanked by name, then ran home through the windgrass by warm lamplight.",
		"material": "wickthread", "count": 3, "coins": 216,
	},
	"watch_onward_reed_sixth": {
		"giver": "plains-automaton-watch", "target": "windgrass-reed",
		"after": "watch_onward_signal_fifth",
		"name": "A Register Mark for the Shelter",
		"ask": "The tower log notes the blank, so one kindness to the shelter door: ask Reed whether the register may mark the courier shelter as a surveyed stop, boots by the mat and kettle on, so a courier in rising wind knows the promise has a roof.",
		"remind": "Reed keeps the courier shelter where the wind rises first. A surveyed-stop mark for the shelter, whenever you pass.",
		"target_line": "The Automaton would mark my shelter surveyed? Yes — a stop a tired courier can trust in the wind is a kindness with a roof. Tell it the kettle stays just shy of singing, and the shelter lamp is lit.",
		"done": "The shelter is entered as a surveyed stop, last line still blank. Inside, the kettle was warm and every boot was by the mat, under the shelter lamp.",
		"material": "lantern_amber", "count": 3, "coins": 218,
	},
	"sable_onward_owlwatch_sixth": {
		"giver": "plains-sable", "target": "windgrass-owl-watch",
		"after": "sable_onward_waystation_fifth",
		"name": "Lantern Order for the Tower",
		"ask": "The register has the order, so pass it uphill: tell the Owl Signal Keeper the eastern lanterns wake nearest first each evening, so tower signal and lantern road can nod at each other in the same warm hour.",
		"remind": "The Owl Signal Keeper compares the western report with the tower signal. The lantern order, nearest first, whenever you pass.",
		"target_line": "Sable sends the lantern order to my tower? Then signal and road wake together, kindly. Tell Sable this tower's lantern answers the eastern road, light for light, all the way home.",
		"done": "Tower and lantern road woke together that evening, neither forced to agree. Sable trimmed each wick like it was the only one, and the last light pointed home.",
		"material": "lantern_amber", "count": 3, "coins": 220,
	},
	"quill_onward_fen_sixth": {
		"giver": "windgrass-quill", "target": "underroot-fen",
		"after": "quill_onward_envoy_fifth",
		"name": "Report Copies for the Rest Hall",
		"ask": "The carts have their copy, so carry one page below: tell Fen at the Rootside rest hall a fair copy of the western report waits for tired arrivals, to be read by the hearth cot or not at all, as each traveller prefers.",
		"remind": "Fen keeps the rest hall and its hearth cot in the Rootside Refuge. A fair report copy for tired arrivals, whenever your road bends below.",
		"target_line": "Quill sends reading for the hearth cot? Set it by the folded blankets — whoever arrives too tired to choose deserves a story that asks nothing back. Tell Quill the rest-hall lamp will thank the office every evening.",
		"done": "The copy rests by the hearth cot under the warm lamp, read or unread as each arrival prefers. Quill kept the office light lit until the last name was home.",
		"material": "wickthread", "count": 3, "coins": 222,
	},
	"signal_onward_tiller_sixth": {
		"giver": "windgrass-signal", "target": "underroot-tiller",
		"after": "signal_onward_owlwatch_fifth",
		"name": "Steady Hours for the Shelves",
		"ask": "The Signal Keeper has the steady hours, so carry them below: tell Tiller at the provision shelves the tower light burns steady a little longer on cart nights, counted twice, so late loads find the road home lit.",
		"remind": "Tiller keeps the provision shelves in the Rootside Refuge. Steady tower hours on cart nights, whenever your road bends below.",
		"target_line": "The Signal Reader keeps the light longer for our carts? Then the shelves send a wrapped snack up in return, counted twice — once for the tower, once for the road. Tell them quiet is not the same as hungry.",
		"done": "The tower light burned steady past the carts' worst hour and every load came home lit. Tiller left the provision lamp burning warm for whoever arrives late.",
		"material": "stew", "count": 2, "coins": 224,
	},
	"waystation_onward_vale_sixth": {
		"giver": "windgrass-waystation", "target": "underroot-vale",
		"after": "waystation_onward_rowan_fifth",
		"name": "Register Pages for the Archive",
		"ask": "Rowan has the bench page, so carry the register below: ask Vale whether the surveyed pages may shelve in the refuge archive, both readings side by side and the last line blank, so the road above and the roads below keep each other company.",
		"remind": "Vale shelves the survey archive by disagreement in the Rootside Refuge. Register pages for the shelves, whenever your road bends below.",
		"target_line": "The Waystation Automaton offers its pages? Gladly — spine to spine with the route maps, margin wide, blank line and all. Tell it the archive lamp is lit early for whoever comes looking.",
		"done": "The pages shelve beside the route maps, neither reading tidied away. The waystation lamp burns warm at the end of the surveyed road, pointing home.",
		"material": "feather", "count": 3, "coins": 226,
	},
	"owlwatch_onward_pip_sixth": {
		"giver": "windgrass-owl-watch", "target": "underroot-pip",
		"after": "owlwatch_onward_liaison_fifth",
		"name": "Tower Notes for the Dusk Round",
		"ask": "Both logs have the tower notes, so carry them below: tell Pip the warden that the tower compares its pages kindly each evening, the way the dusk round walks lantern to lantern, so quiet rounds above and below keep each other company.",
		"remind": "Pip walks the refuge paths at dusk, lantern to lantern, in the Rootside Refuge. Tower notes for the round, whenever your road bends below.",
		"target_line": "The Signal Keeper compares pages the way I walk the round? Then the darkest stretch gets walked in good company. Tell them the last lantern will point us both home.",
		"done": "Pip walked the round that evening with the tower notes in mind, every lamp lit in turn. The path home was warm, and the stream kept its own counsel.",
		"material": "mist", "count": 3, "coins": 228,
	},
	"briar_onward_jun_sixth": {
		"giver": "plains-briar", "target": "underroot-jun",
		"after": "briar_onward_pip_fifth",
		"name": "A Bowl for the Cap Beds",
		"ask": "Pip has the hearth's thanks, so pass the kindness to the beds: tell Jun the frontier hearth sends a covered bowl down for the late pickers, for whoever stays among the caps past supper and too tired for questions.",
		"remind": "Jun tends the glowcap beds by the damp roots in the Rootside Refuge. A covered bowl for the late pickers, whenever your road bends below.",
		"target_line": "Briar sends a bowl to the beds? Then the late hands eat warm and the smaller caps still stand for tomorrow. Tell Briar the bed lamp will thank the hearth every misty evening.",
		"done": "The covered bowl steamed beside the beds until the last picker came in. Briar set the empty bench anyway, under the warm hearth lamp, for the next traveller.",
		"material": "stew", "count": 2, "coins": 230,
	},
	"mapkeeper_onward_orrin_sixth": {
		"giver": "plains-mapkeeper", "target": "underroot-orrin",
		"after": "mapkeeper_onward_nell_fifth",
		"name": "A Chart for the Lighting Order",
		"ask": "Nell has the chart copy, so carry one below: ask Orrin whether a small chart of the surveyed road may hang beside the lighting order, pale pencil and honest blanks and all, so the round below and the road above nod at each other.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening in the Rootside Refuge. A small road chart beside the order, whenever you pass below.",
		"target_line": "The Mapkeeper's chart beside my lighting order? Gladly, both observations and all. Tell them whoever reads it at dusk will never be far from a lit door.",
		"done": "The chart hangs beside the lighting order, blanks and all, glowing softly in the lamplight. The archive lamp above keeps a copy warm for every road drawn true.",
		"material": "feather", "count": 3, "coins": 232,
	},
	"courier_onward_nell_sixth": {
		"giver": "windgrass-courier", "target": "underroot-nell",
		"after": "courier_onward_bram_fifth",
		"name": "A Ribbon for the Blanket Basket",
		"ask": "Bram has the register ribbon's thanks, so pass one below: tell Nell a spare satchel ribbon waits for the blanket basket's rim, bright as a flag, so tired hands find the folded blankets in the dim.",
		"remind": "Nell weaves at the refuge edge in the Rootside Refuge. A bright ribbon for the blanket basket rim, whenever your road bends below.",
		"target_line": "Aster sends a ribbon for my basket? Gladly — a rim tired hands can find is a kindness with a flag on it. Tell Aster the finished baskets send their thanks, Chorlings and all, free to come and go.",
		"done": "The ribbon circles the blanket basket by the hearth cot, bright in the warm lamplight. Aster's satchel ribbons fluttered all the way home through the windgrass.",
		"material": "wickthread", "count": 3, "coins": 234,
	},
	"reed_onward_bram_sixth": {
		"giver": "windgrass-reed", "target": "underroot-bram",
		"after": "reed_onward_jun_fifth",
		"name": "A Flat Stone for the Shelter Door",
		"ask": "Jun has the shelter's thanks, so one kindness to the stonework: ask Bram whether a flat stone dressed smooth could serve as the shelter doorstep, so couriers in rising wind step in dry, boots by the mat and kettle on.",
		"remind": "Bram mends the refuge paving seam by seam in the Rootside Refuge. A flat doorstep stone for the courier shelter, whenever you pass below.",
		"target_line": "Reed wants a doorstep stone? Take the flat one from beside the older-looking seam — dry feet, nobody trips, and the question stays edged. Tell Reed the shelter lamp will keep it warm company.",
		"done": "The flat stone sits at the shelter door and every courier stepped in dry that week. Reed kept the shelter lamp lit, and the kettle was still warm at the last arrival.",
		"material": "mist", "count": 3, "coins": 236,
	},
	"fen_onward_bram_seventh": {
		"giver": "underroot-fen", "target": "underroot-bram",
		"after": "fen_onward_envoy_sixth",
		"name": "A Level Threshold for Bram, Seventh Ask",
		"ask": "The kindness has walked far roads, so bring one home: ask Bram whether the rest-hall threshold could be dressed level, so tired feet and full trays cross it without a wobble. Beds are made; the doorway should be as kind.",
		"remind": "Bram mends the refuge paving seam by seam. A level threshold for the rest hall, whenever you pass the stonework.",
		"target_line": "Fen wants the threshold level? Gladly — nobody should trip on the last step home. Tell Fen the stone is already chosen, and it will catch the hall lamp kindly.",
		"done": "The threshold sits level and true, and the first traveller crossed it half-asleep without a stumble, into the warm lamplight of the rest hall.",
		"material": "lantern_amber", "count": 3, "coins": 218,
	},
	"tiller_onward_fen_seventh": {
		"giver": "underroot-tiller", "target": "underroot-fen",
		"after": "tiller_onward_sable_sixth",
		"name": "Breakfast Jars for Fen, Seventh Ask",
		"ask": "Pass one home for me: tell Fen a row of breakfast jars waits on the provision shelves, labelled by appetite rather than hour, so whoever wakes first in the rest hall eats without waking the rest.",
		"remind": "Fen keeps the rest hall and its hearth cot. Breakfast jars labelled by appetite, whenever your road bends that way.",
		"target_line": "Tiller labelled them by appetite? Then the early risers eat in peace and the late ones still find theirs. Tell Tiller the hearth lamp thanks the shelves.",
		"done": "The jars line the rest-hall shelf by appetite, lids catching the morning lamplight, and nobody has had to whisper over breakfast since.",
		"material": "stew", "count": 2, "coins": 219,
	},
	"vale_onward_tiller_seventh": {
		"giver": "underroot-vale", "target": "underroot-tiller",
		"after": "vale_onward_rowan_sixth",
		"name": "Shelf Cards for Tiller, Seventh Ask",
		"ask": "One more door at home: ask Tiller whether archive shelf cards would serve the provision rows, so what is counted and what is merely hoped for stop sharing a label. Wide margins, as ever.",
		"remind": "Tiller keeps the provision shelves across the refuge. Shelf cards with wide margins, whenever you pass.",
		"target_line": "Vale's cards for my rows? Gladly — counted and hoped-for deserve separate lines. Tell Vale the stores lamp will read them every evening.",
		"done": "The provision rows wear their new cards, counts and hopes in separate columns, glowing softly under the stores lamp at closing time.",
		"material": "wickthread", "count": 3, "coins": 220,
	},
	"pip_onward_vale_seventh": {
		"giver": "underroot-pip", "target": "underroot-vale",
		"after": "pip_onward_liaison_sixth",
		"name": "A Dusk Round Note for Vale, Seventh Ask",
		"ask": "Carry one home along my round: tell Vale the warden's dusk note now leaves a blank line for the archive, so anything the shelves noticed by day can be written before the lamps are trimmed.",
		"remind": "Vale keeps the refuge archive. A blank line on the dusk round note, whenever your road bends there.",
		"target_line": "Pip left the archive a blank line? Then the shelves get their say before dark. Tell Pip the archive lamp will keep the pencil warm.",
		"done": "The dusk note carries the archive's small observations now, written in the blank line by lamplight, and the round ends a little wiser.",
		"material": "feather", "count": 3, "coins": 221,
	},
	"jun_onward_pip_seventh": {
		"giver": "underroot-jun", "target": "underroot-pip",
		"after": "jun_onward_watch_sixth",
		"name": "Cap Beds by the Round for Pip, Seventh Ask",
		"ask": "Pass one home from the garden: tell Pip the cap beds along the warden's round are marked with pale stones, so the dusk round can admire them without stepping in. Grown slow, labelled kind.",
		"remind": "Pip walks the warden's round at dusk. Pale stones marking the cap beds, whenever you pass.",
		"target_line": "Jun marked the beds for my round? Then dusk gets a garden tour built in. Tell Jun the round lantern will slow down there, respectfully.",
		"done": "The pale stones ring the cap beds along the round, catching the lantern glow each dusk, and not one cap has been stepped on since.",
		"material": "bark", "count": 3, "coins": 222,
	},
	"nell_onward_jun_seventh": {
		"giver": "underroot-nell", "target": "underroot-jun",
		"after": "nell_onward_quill_sixth",
		"name": "A Blanket for the Garden Bench, Seventh Ask",
		"ask": "One kindness home: ask Jun whether a woven blanket would serve the garden bench, for whoever sits with the cap beds a while. Chorlings may borrow the warm corner; they always leave it tidy.",
		"remind": "Jun tends the refuge garden beds. A woven blanket for the garden bench, whenever you pass.",
		"target_line": "Nell's blanket for my bench? Gladly — sitters stay longer, and the beds like company. Tell Nell the garden lamp approves of every thread.",
		"done": "The blanket folds over the garden bench in the evening light, warm from the lamp nearby, and the Chorlings take turns in the corner, free as ever.",
		"material": "wickthread", "count": 3, "coins": 223,
	},
	"orrin_onward_nell_seventh": {
		"giver": "underroot-orrin", "target": "underroot-nell",
		"after": "orrin_onward_signal_sixth",
		"name": "A Lit Corner for Nell, Seventh Ask",
		"ask": "Bring one home down the lighting order: tell Nell the weaver's corner gets its lamp first this week, before the hall, so fine threads are never asked to work in the dim. Order matters; so does kindness.",
		"remind": "Nell weaves at the refuge edge. Her corner lamp lit first this week, whenever your road bends there.",
		"target_line": "Orrin lights my corner first? Then the fine work gets the good hour. Tell Orrin every finished blanket will remember the order kindly.",
		"done": "The weaver's corner glows first each evening now, threads bright in the warm light, and the rest of the refuge lights up after, content.",
		"material": "lantern_amber", "count": 3, "coins": 224,
	},
	"bram_onward_orrin_seventh": {
		"giver": "underroot-bram", "target": "underroot-orrin",
		"after": "bram_onward_waystation_sixth",
		"name": "A Steady Step for Orrin, Seventh Ask",
		"ask": "One home along the seams: tell Orrin the step below the highest lantern is dressed flat at last, so the lighting order never asks for a balancing act. Stone should hold still so light can move.",
		"remind": "Orrin lights the refuge lanterns in the same order every evening. A flat step below the highest lantern, whenever you pass.",
		"target_line": "Bram flattened my balancing step? Then the order stays graceful. Tell Bram the highest lantern burns steadier for it, and so do I.",
		"done": "The flat step holds firm under the highest lantern, and the whole lighting order glows in sequence, warm and unhurried, every evening.",
		"material": "mist", "count": 3, "coins": 225,
	},
	"briar_onward_waystation_seventh": {
		"giver": "plains-briar", "target": "windgrass-waystation",
		"after": "briar_onward_jun_sixth",
		"name": "A Hearth Word for the Waystation, Seventh Ask",
		"ask": "Jun has the covered bowl, so bring one kindness home across the grass: tell the Waystation Automaton the frontier hearth keeps a bench for its register-keepers too, and a bowl that asks no report in return. The wind can wait outside.",
		"remind": "The Waystation Automaton keeps the register where the windgrass road bends. A bench and a bowl, no report owed, whenever you pass.",
		"target_line": "Briar keeps a bench for register-keepers? Then the register notes a kindness received, last line left blank for supper. Tell Briar the waystation lamp will answer the hearth lamp.",
		"done": "The Automaton rested at the hearth bench before opening the register, and the wind worried the door without getting in. Both lamps burned warm, hearth and waystation, all evening.",
		"material": "stew", "count": 2, "coins": 238,
	},
	"mapkeeper_onward_watch_seventh": {
		"giver": "plains-mapkeeper", "target": "plains-automaton-watch",
		"after": "mapkeeper_onward_orrin_sixth",
		"name": "A Chart Corner for the Watch, Seventh Ask",
		"ask": "Orrin has the small chart, so carry one home to the watch: ask the Automaton whether the chart's blank corner may hold the evening lantern order, pale pencil only, so surveyed road and waking lights share one honest page.",
		"remind": "The Outer Watch Automaton keeps the lantern order on the eastern road. A blank chart corner in pale pencil, whenever you pass.",
		"target_line": "The Mapkeeper offers the blank corner? Gladly — lantern order in pale pencil, blanks kept honest, nothing inked that was not walked. Tell them the watch lamp will keep the page warm.",
		"done": "The lantern order rests in the chart's corner in pale pencil, beside roads drawn only as far as feet have gone. The watch lamp glowed warm over the honest blank.",
		"material": "feather", "count": 3, "coins": 239,
	},
	"courier_onward_reed_seventh": {
		"giver": "windgrass-courier", "target": "windgrass-reed",
		"after": "courier_onward_nell_sixth",
		"name": "A Ribbon for the Shelter Mat, Seventh Ask",
		"ask": "Nell has the basket ribbon, so run one home along the grass: tell Reed a spare satchel ribbon waits for the shelter door, bright against the wind, so a courier arriving half-asleep can spot the mat, the kettle and the welcome at a glance.",
		"remind": "Reed keeps the courier shelter where the wind rises first. A bright ribbon for the shelter door, whenever your road bends that way.",
		"target_line": "Aster sends a ribbon for my door? Then tired couriers will find the mat before the wind finds them. Tell Aster the kettle stays just shy of singing and the shelter lamp is lit.",
		"done": "The ribbon flutters at the shelter door, bright in the steady wind, and the first courier in found boots, mat and kettle without a wrong step. The shelter lamp burned warm behind it.",
		"material": "wickthread", "count": 3, "coins": 240,
	},
	"reed_onward_envoy_seventh": {
		"giver": "windgrass-reed", "target": "plains-envoy",
		"after": "reed_onward_bram_sixth",
		"name": "Shelter Thanks for the Carts, Seventh Ask",
		"ask": "Bram's flat stone is at my door, so pass the thanks home: tell the Quartermaster the shelter sends word that cart nights end drier now, and a wrapped snack rides back with the next load for whoever counts the crates in the wind.",
		"remind": "The Quartermaster counts the frontier carts and their crates. Shelter thanks and a snack for the counter, whenever you pass.",
		"target_line": "Reed thanks the carts? Then the snack goes to the coldest hands on the load, counted twice so nobody is missed. Tell Reed the cart lamp will nod to the shelter lamp.",
		"done": "The snack reached the coldest hands on the night load, and every crate was counted dry. Cart lamp and shelter lamp nodded at each other across the warm dark.",
		"material": "stew", "count": 2, "coins": 241,
	},
	"envoy_onward_courier_seventh": {
		"giver": "plains-envoy", "target": "windgrass-courier",
		"after": "envoy_onward_briar_sixth",
		"name": "A Dry Satchel Lining, Seventh Ask",
		"ask": "Briar's bench has its crate, so one kindness for the fastest feet: tell Aster a dry satchel lining rides on top of the next cart, cut to the ribbons' measure, so letters cross the windy grass as dry as they left.",
		"remind": "Aster the courier runs the western road with ribbons on the satchel. A dry lining on the next cart, whenever you pass.",
		"target_line": "The Quartermaster sends a dry lining? Then every address stays legible through the windgrass. Tell them the courier-station lantern waits warm at the end of the run, lining and all.",
		"done": "The lining fits the satchel like it was measured by the road itself, and the letters arrived dry. Aster ran home by warm lantern light, ribbons fluttering.",
		"material": "wickthread", "count": 3, "coins": 242,
	},
	"rowan_onward_signal_seventh": {
		"giver": "plains-rowan", "target": "windgrass-signal",
		"after": "rowan_onward_mapkeeper_sixth",
		"name": "Walked Miles for the Tower, Seventh Ask",
		"ask": "The chart has only the walked stretch, so carry the same honesty uphill: tell the Signal Reader the eastern road was walked to the third lantern and no farther, so the tower log can leave the rest blank without guessing in the wind.",
		"remind": "The Signal Reader keeps the tower hours above the windgrass. Walked miles to the third lantern, the rest left blank, whenever you pass.",
		"target_line": "Rowan reports only what was walked? Then the tower log leaves its blank with pride, counted twice. Tell Rowan the tower light will point the road home.",
		"done": "The tower log holds three lanterns of honest miles and a blank that asks nothing. Rowan walked home under the steady tower light, warm the whole way.",
		"material": "feather", "count": 3, "coins": 243,
	},
	"liaison_onward_briar_seventh": {
		"giver": "plains-owl-liaison", "target": "plains-briar",
		"after": "liaison_onward_courier_sixth",
		"name": "Both Logs by the Hearth, Seventh Ask",
		"ask": "Aster has heard both logs, so bring them home to the hearth: ask Briar whether the empty bench may hold a reading of both watches' logs on cart nights, agreeing or merely nodding, so supper and signal keep each other company.",
		"remind": "Briar keeps the frontier hearth and one bench empty. Both logs read by the bench on cart nights, whenever you pass.",
		"target_line": "The Liaison would read both logs by my hearth? Gladly — the bench is empty for exactly such company. Tell them nobody here apologises for arriving tired, or for remembering differently.",
		"done": "Both logs were read by the hearth bench, neither tidied into the other, while the wind pressed softly at the door. The hearth lamp burned warm over every honest mile.",
		"material": "lantern_amber", "count": 3, "coins": 244,
	},
	"watch_onward_quill_seventh": {
		"giver": "plains-automaton-watch", "target": "windgrass-quill",
		"after": "watch_onward_reed_sixth",
		"name": "A Watch Note for the Office, Seventh Ask",
		"ask": "The shelter is a surveyed stop, so one note home to the office: tell Quill the watch log's last line stays blank on purpose, and the office copy may say so plainly, so no reader mistakes a quiet evening for a missing one.",
		"remind": "Quill keeps the report office and its fair copies. A blank last line, noted plainly, whenever you pass.",
		"target_line": "The Automaton notes its own blank? Then the office copy will carry the blank with respect, wide margin and all. Tell it the office light stays lit for the watch.",
		"done": "The office copy notes the blank last line in a fair hand, and the quiet evening reads as quiet, not missing. The office lamp glowed warm for the watch all night.",
		"material": "feather", "count": 3, "coins": 245,
	},
	"sable_onward_rowan_seventh": {
		"giver": "plains-sable", "target": "plains-rowan",
		"after": "sable_onward_owlwatch_sixth",
		"name": "A Trimmed Wick for the Scout, Seventh Ask",
		"ask": "The tower has the lantern order, so pass one home along the road: tell Rowan the nearest lantern's wick is trimmed long this week, so the scout's return through the wind finds the first light early and the rest waking in order.",
		"remind": "Rowan scouts the eastern road from the Outer Watch. A long-trimmed wick on the nearest lantern, whenever you pass.",
		"target_line": "Sable trimmed the first wick long for my return? Then the road home starts glowing before I reach it. Tell Sable the scout's lamp will answer, light for light.",
		"done": "The nearest lantern woke early and bright, and Rowan followed the waking order home through the grass. Every light on the road burned warm in turn.",
		"material": "lantern_amber", "count": 3, "coins": 246,
	},
	"quill_onward_owlwatch_seventh": {
		"giver": "windgrass-quill", "target": "windgrass-owl-watch",
		"after": "quill_onward_fen_sixth",
		"name": "A Fair Copy for the Tower, Seventh Ask",
		"ask": "Fen has the rest-hall copy, so carry one home uphill: tell the Owl Signal Keeper a fair copy of the western report waits for the tower shelf, both readings kept, so the comparison at dusk starts from the same honest page.",
		"remind": "The Owl Signal Keeper compares the western report with the tower signal. A fair copy for the tower shelf, whenever you pass.",
		"target_line": "Quill sends the tower its own fair copy? Then dusk comparison starts even, and neither account is tidied. Tell Quill this tower's lantern answers the office light.",
		"done": "The fair copy shelves in the tower beside the signal log, margins wide. At dusk the comparison began from one honest page, under warm tower light.",
		"material": "wickthread", "count": 3, "coins": 247,
	},
	"signal_onward_liaison_seventh": {
		"giver": "windgrass-signal", "target": "plains-owl-liaison",
		"after": "signal_onward_tiller_sixth",
		"name": "Steady Hours for Both Logs, Seventh Ask",
		"ask": "Tiller has the steady hours, so bring them home to the logs: tell the Owl Liaison the tower light burns steady a little longer on reading nights too, counted twice, so both logs can be read aloud without hurrying the last page.",
		"remind": "The Owl Liaison keeps two signal logs on one table and reads them aloud every evening. Steady tower hours on reading nights, whenever you pass.",
		"target_line": "The Signal Reader lengthens the light for our reading? Then both logs get their full hour, agreeing or nodding. Tell them the liaison lamp thanks the tower every evening.",
		"done": "Both logs were read to the last page under the steady tower light, unhurried. Liaison lamp and tower light kept warm company across the windy grass.",
		"material": "mist", "count": 3, "coins": 248,
	},
	"waystation_onward_mapkeeper_seventh": {
		"giver": "windgrass-waystation", "target": "plains-mapkeeper",
		"after": "waystation_onward_vale_sixth",
		"name": "A Register Mark for the Chart, Seventh Ask",
		"ask": "Vale has the register pages, so carry one mark home: ask the Owl Mapkeeper whether the waystation bench may be marked on the chart as a surveyed stop, pale pencil until walked, so tired travellers in rising wind know the promise has a roof.",
		"remind": "The Owl Mapkeeper marks only surveyed roads. A pale-pencil mark for the waystation bench, whenever you pass.",
		"target_line": "The Waystation asks its bench onto the chart? Yes — pale pencil until walked, then ink, blanks honest either way. Tell it the archive lamp will keep the mark warm.",
		"done": "The waystation bench is marked in pale pencil, a promise with a roof at the road's bend. The archive lamp glowed warm over the chart, and the waystation lamp answered.",
		"material": "feather", "count": 3, "coins": 249,
	},
	"owlwatch_onward_sable_seventh": {
		"giver": "windgrass-owl-watch", "target": "plains-sable",
		"after": "owlwatch_onward_pip_sixth",
		"name": "Tower Thanks for the Lantern Road, Seventh Ask",
		"ask": "Pip has the tower notes, so bring the thanks home: tell Sable the tower compared its pages with the lantern road all week and found them kindly in step, nearest first, so the eastern lights may wake exactly as they please.",
		"remind": "Sable keeps the eastern lanterns and their waking order. Tower thanks, nearest first, whenever you pass.",
		"target_line": "The tower thanks my lantern road? Then each wick gets trimmed like it is the only one, same as always. Tell the Signal Keeper the last light points us both home.",
		"done": "Tower and lantern road woke in step that evening, nearest first, neither hurried. Sable's last light pointed home, warm across the windgrass.",
		"material": "lantern_amber", "count": 3, "coins": 250,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch45_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch45_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch45_done_" + quest_id

## The giver's current errand: their first unfinished one, so a
## completed ask gives way to the chain-gated next ask.
static func quest_of_giver(flags: Dictionary, voice_id: String) -> String:
	for quest_id in QUESTS:
		if QUESTS[quest_id].giver == voice_id \
				and state(flags, quest_id) != "complete":
			return quest_id
	return ""

static func state(flags: Dictionary, quest_id: String) -> String:
	if not QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if done_key(quest_id) in chests:
		return "complete"
	if ask_key(quest_id) in chests:
		return "ready" if met_key(quest_id) in chests else "seeking"
	# After-gate: the errand opens only once the giver's oral history
	# has been recorded by an earlier conversation.
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	# Chain-gate (second asks): the errand that first brought the
	# player to this neighbour must be complete first.
	var after := str(QUESTS[quest_id].get("after", ""))
	if after != "" and not done_key(after) in chests:
		return "locked"
	return "offer"

## One conversation with a module neighbour. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}: line is extra dialogue to append to the
## neighbour's own speech, changed tells the caller to save (and to
## roll back on save failure), testimony marks a fresh oral history.
static func converse(flags: Dictionary, source_id: String) -> Dictionary:
	var result := {"line": "", "changed": false, "testimony": false}
	var voice_id := voice_for(source_id)
	if voice_id == "" or not Lore.VOICES.has(voice_id):
		return result
	if not flags.has("chests") or not flags.has("testimonies"):
		return result
	var lines: Array = []
	var met_any := false
	# Carrying a word: talking to an accepted errand's target neighbour
	# marks it met, once, and earns their reply line.
	for quest_id in QUESTS:
		if QUESTS[quest_id].target != voice_id:
			continue
		if state(flags, quest_id) == "seeking":
			flags.chests.append(met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(QUESTS[quest_id].target_line))
	# First talk: record the oral history, exactly once. The errand
	# waits for a later conversation (after-gate).
	if not voice_id in flags.testimonies:
		flags.testimonies.append(voice_id)
		result.changed = true
		result.testimony = true
		lines.append("\n\n%s: %s (Oral history recorded in your journal.)" % [str(Lore.voice(voice_id)[0]), str(Lore.voice(voice_id)[1])])
		result.line = " ".join(lines)
		return result
	if met_any:
		result.line = " ".join(lines)
		return result
	# Later talks: this neighbour's own follow-up errand, if any.
	var quest_id := quest_of_giver(flags, voice_id)
	if quest_id != "":
		var quest: Dictionary = QUESTS[quest_id]
		match state(flags, quest_id):
			"offer":
				flags.chests.append(ask_key(quest_id))
				result.changed = true
				lines.append("%s — %s" % [str(quest.name), str(quest.ask)])
			"seeking":
				lines.append(str(quest.remind))
			"ready":
				flags.chests.append(done_key(quest_id))
				Items.add(flags, str(quest.material), int(quest.count))
				flags.coins = int(flags.get("coins", 0)) + int(quest.coins)
				result.changed = true
				lines.append("%s (+%d %s, +%d Chimes)" % [str(quest.done),
					int(quest.count), str(Items.ITEMS[quest.material].name),
					int(quest.coins)])
			_:
				pass
	result.line = " ".join(lines)
	return result
