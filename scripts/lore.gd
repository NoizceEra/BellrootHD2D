## Field notes for the Bellkeeper's Journal. These are local observations, not objective cosmology.
## Keep the Great Bell's origin, the Fracture's cause, and other civilizations' ages unresolved.
const NOTES := {
	"Lebellia": ["The City of a Thousand Chimes", "Travelers gather beneath the Heartroot in the capital's central plaza. The archive preserves competing histories; the city council offers hospitality, not a final answer to the Tree’s mysteries."],
	"Willowmere": ["The kingdom beneath the reeds", "Willowmere keeps its histories in shells, lanterns and the slow movement of water. Its records disagree on the age of the Tree; no single testimony resolves the mystery."],
	"Chimecross": ["Home, beneath the boughs", "The village teaches that the Bell keeps the Tree's seasons and years in step. The stopped wheel and thirsty soil suggest the song has faltered. Elder Wren says to help our neighbors before chasing the distant echoes."],
	"Orchard Boughs": ["Too much of a good thing", "The orchard should grow and rest in turn. Now the branches crowd one another and the harvest is unsettled. Some farmers call it a sickness; others insist the Tree is trying to tell them something."],
	"Weeping Roots": ["What the rain remembers", "Water runs through old stone beneath the roots. Travelers speak of markings where no village stood, and of stories washed away before anyone could write them down."],
	"Fogwood": ["Paths without witnesses", "The fog muffles familiar bells. People disagree about how long the old paths have been here, and some say a lost turning returns them to a place they have never visited."],
	"Rimeshelf": ["A season that will not pass", "Cold has a way of keeping things. The higher ledges shelter shapes beneath the ice that older Bellkeepers do not agree how to name."],
	"Storm Crown": ["A sky full of questions", "Stormlight catches on distant branches. On some nights the flashes outline paths that cannot be seen by day. Nobody in Chimecross can say where they lead."],
	"Bell Tower": ["The silence above", "The tower's silence is real, but repairing the Rain Bell is only one step toward understanding it. A local bell can mend a wound without explaining what cracked the greater song."],
	"Reedmarsh": ["Stones under the water", "The marsh keeps old foundations beneath its reeds. Whether the stones belong to a forgotten settlement or a place still remembered elsewhere remains uncertain."],
	"Amber Fields": ["Stories held in sap", "Amber preserves traces that do not fit the villagers' familiar order of seasons. It may be older than their calendars."],
	"Glasswater Shore": ["Two versions of a shore", "The water sometimes resembles a window into a coastline that no traveler recognizes. Reflections are evidence of something, not proof of what."],
	"Emberdeep": ["The roots below the roots", "Buried work bears signs of careful hands. No one has yet agreed which people made it or whether their age truly ended."],
	"Starfall Heights": ["Things not grown here", "High branches collect objects with no familiar makers. Some may have fallen from other boughs; others defy easy explanation."],
	"The Silent Root": ["Where songs grow faint", "Here even familiar echoes are difficult to follow. A silence can mean absence, distance, or someone listening without answering."],
	"Cloudgrove": ["The branch that chose", "Cloudgrove's people debate whether a branch must remain tied to the Tree to thrive. Their history and Chimecross's account do not agree in every detail."],
}

static func note(zone: String) -> Array:
	return NOTES.get(zone, ["An unwritten path", "There is more here to learn. Listen to the people who call this place home."])

## Oral histories are testimony, not objective cosmology. Discover them through conversations.
const VOICES := {
	"lebellia_charter": ["The charter of open roads", "Warden Bellin says the charter promises a road home for travelers. This civic bell is not the Great Bell."],
	"lebellia_council": ["A seat without allegiance", "Steward Talla says the council speaks for Lebellia, not every kingdom. Independent visitors may keep their own calendars."],
	"lebellia_records": ["The archive of disagreements", "Archivist Luma keeps observed routes beside conflicting accounts. A chart of today's paths cannot settle the chronology of the Tree."],
	"bramble": ["A trader's calendar", "Bramble says distant traders use a different count of the ages. He has seen their coins, but has never visited their homeland."],
	"tansy": ["The bellsmith's doubt", "Tansy says small bells can hold a tune even when the Great Bell cannot. She does not know whether the old song was always the right one."],
	"barley": ["The orchard's memory", "Barley remembers harvests that rested between seasons. His grandmother claimed the Tree once gave fruit for a full year without sleeping."],
	"morel": ["The rain below", "Morel found a worked stone beneath the roots. The marks resemble no letters taught in Chimecross, although an old traveler claimed to recognize them."],
	"wick": ["Missing footsteps", "Wick keeps lanterns burning for travelers who cannot recall when they entered Fogwood. Some insist the paths are older than the village."],
	"frost": ["The frozen peal", "Hoarwen believes a sound can remain in ice long after the bell that made it is gone. Others say the mountain only echoes familiar things."],
	"cog": ["Thunder between branches", "Cog claims a flash revealed buildings on a distant bough. He is building an instrument to distinguish lightning from impossible sights."],
	"pip": ["A different song", "Pip says Cloudgrove remembers the branch's separation as a choice. Some travelers from below call it a calamity. Neither account convinces everyone."],
	"aurel": ["The regent's question", "Aurel says belonging to the Great Tree should not require every branch to follow the same tune. Some of Cloudgrove's own people disagree."],
	## Chapter II Inner Roads witnesses: the twelve trail-keepers of Reedmarsh,
	## Amber Fields, Glasswater Shore, Emberdeep, Starfall Heights and the
	## Silent Root. Testimony only; none of them settles an old question.
	"orra": ["The ferry that waits", "Orra says a ferry should wait for the slowest passenger, even when the reeds are already bowing toward home. Chorlings ride the bow when they please and hop off mid-crossing just as freely, and she poles on either way, lantern lit for whoever is still coming."],
	"hesh": ["Measuring today's water", "Hesh chalks a fresh line on the bridge post every morning, below all the proud old tallies. The highest mark on the post is not a flood line at all but a row of tiny Chorling footprints, and he refuses to chalk over them, hanging his lantern beside them instead."],
	"ilex": ["Seeds sorted by remembered season", "Ilex sorts her seed trays by the season each seed seems to remember, which is not always the season it fell. One tray is labeled only 'later, perhaps,' and she waters it with the same care as the certain ones, in the first light of the morning."],
	"bram": ["A likeness is not a root", "Bram says resin keeps a likeness the way a puddle keeps the sky: faithfully, and without holding it. He leaves split branches hollow-side up, because Chorlings like to nap in them at noon, and a salvaged thing can still be a resting place in the warm light."],
	"neri": ["Two sketches, one shore", "Neri keeps both shore sketches pinned where the morning light reaches them first. Visitors ask which one is true, and she pours tea and says the shore was kind enough to be seen twice."],
	"venn": ["The glazier's spare pane", "Venn leaves one pane in every winter window unglazed, though customers call it unfinished. Chorlings come and go through it all season, and he says a house that lets small guests pass is warmer than one sealed tight."],
	"cinder": ["Banking the kiln kindly", "Cinder banks the kiln coals low each night rather than letting them die, so the next mender starts from warmth instead of ash. Travelers leave their kettles by the kiln wall, and somehow the water is always just about to sing."],
	"ashen": ["Reading scrap without naming it", "Ashen turns bent nails into lantern hooks and split tool handles into spoon rests, without claiming to know whose hands bent them. What the scrap was matters less to him than whose evening it can brighten now."],
	"lyra": ["Charting a bent light", "Lyra draws the path of every odd light exactly as crooked as she saw it, and leaves a wide margin beside each chart. The margin, she says, is where tomorrow's watcher gets to write, under the same generous stars."],
	"fen": ["Room for a cloud", "Fen inks his star charts in pencil first, because a lens, a cloud, or his own tired eyes may have had the last word. He keeps a kettle by the chart table for whoever comes up the ridge to argue, kindly, under the lamplight."],
	"nima": ["Listening without demanding", "Nima sets out two cups at the listening post, one for herself and one for the quiet. Chorlings sometimes settle along the rootline beside her, saying nothing at all, and she calls that good company on the walk home."],
	"kell": ["Two instruments, one honest page", "Kell writes both instrument readings on the same page, the tremor and the stillness, in the same careful hand. A page that admits two things, he says, is the only kind worth carrying back down by lantern light."],
	## Chapter II Cloudgrove voices: the sky-village neighbours who had no
	## oral history yet. Testimony only; the tied-or-free question stays
	## theirs to argue, kindly, and no old mystery is settled here.
	"gale": ["The pilot's landing rule", "Pilot Gale says a seed-pod should land like a guest, not a verdict: slow, announced, and ready to leave the doorstep tidy. Chorlings sometimes ride the pod's rim for the view and hop off before the ropes are tied, and Gale salutes them like fellow pilots on the walk home by lantern light."],
	"hale": ["A guard of two opinions", "Captain Hale keeps two patrol rosters, one for guards who would tie the branch again and one for guards who would cut it free, and mixes them on purpose. A skyway watched by people who disagree, Hale says, gets watched twice as carefully, and everyone comes home under the same lanterns."],
	"osier": ["Bark, remembered by hand", "Osier remembers bark the way other elders remember faces, and describes it to grandchildren who have never touched a trunk: rough, warm from the day, patient. Osier keeps a smooth river-stone by the door for small hands to practice on, and says memory is a lamp you carry for someone else."],
	"zephyra": ["Rope, if rope there is", "Zephyra says the guild would forge the finest tether in the sky if Cloudgrove ever chose one, and would just as proudly forge the shears if it chose otherwise. A craftsperson's loyalty, Zephyra insists, is to the choosing, and the forge stays warm either way."],
	"cirro": ["Beds that sway", "Cirro keeps one bed by the window for guests who love the sway and one on the floorboards for guests who do not, and never teases either sort at breakfast. An inn in the sky, Cirro says, should hold people the way the branch holds the village: gently, and with a lamp left on for Chorlings who roost under the eaves and leave before the bill."],
	"tamsin": ["The village that feeds the capital", "Reeve Tamsin keeps the harvest tallies in two columns, what Netters' Rest grew and what the capital remembered to thank it for, and the second column is the shorter. Tamsin reads both aloud at the long table anyway, because gratitude, like lamplight, improves when somebody tends it."],
	"sedge": ["Netting what the wind brings", "Sedge the netmender sorts the cloud-catch by what it can become rather than what it was, and throws back anything still deciding. Chorlings nap in the spare nets at noon, warm as loaves, and Sedge mends around them rather than wake a guest for the sake of a tidy loft."],
	"luma": ["Trays that face the morning", "Luma the cloud gardener turns every growing tray a quarter-circle each dawn, so no seedling learns to lean only one way. Seeds that sprout facing the open sky are not scolded for it; Luma just moves their tray nearer the rail, where the light is generous."],
	"bellin": ["Tuning for two voices", "Bellin tunes the Bellhouse bells to answer each other rather than match, because a village that argues kindly should sound like it. When the evening chimes overlap, Bellin leaves the last note hanging unfinished, a small bright question for whoever walks home beneath it."],
	"finch": ["Silk that remembers a storm", "Finch keeps the old kite-silk spools oiled and labeled by the weather each one survived, not by the year. A kite, Finch says, is only a promise you make to the wind in writing, and Chorlings chase the tail ribbons home at dusk, free as punctuation."],
	"aster": ["The chart with a blank year", "Aster leaves the missing year blank on the Observatory chart rather than invent a tidy wind to fill it. Other cartographers call the gap untidy; Aster calls it honest, and hangs a small lamp beside the chart so visitors read the blank in good light."],
	"mira": ["Glass that keeps the routes", "Mira shelves the Driftglass fragments by the journeys they remember, not the harbours they name, because a route is mostly the people who walked it kindly. When a fragment shows a shore nobody recognises, Mira catalogues it anyway and leaves the reading lamp on for the next archivist."],
	## Chapter I Chimecross voices: the home-village neighbours who had no
	## oral history yet. Testimony only; the village's old questions stay
	## open, and Chorlings come and go exactly as they please.
	"puddle": ["Tasting by the bubbles", "Old Puddle judges a brew by the bubbles, never by the clock, and keeps a chipped cup by the cauldron for anyone who has had a long day. Chorlings sometimes warm their feet on the cauldron rim and leave before the tasting, which Old Puddle calls good manners, and the last ladleful is always saved for whoever walks home by lantern light."],
	"hopper": ["The fare for walking back", "Skipper Lotte charges for the hop out and never for the walk back, because a road you have walked once is yours to keep. She marks every waystone she has stood beside with a ribbon for the next traveler, and leaves a small lamp burning at the last one so nobody arrives home in the dark."],
	"marigold": ["Quilts aired on bright mornings", "Marigold airs every inn quilt on the first bright morning of the week, whether the beds were slept in or not, so the rooms always smell of sun. Travelers who arrive too tired for supper find a covered bowl by their door, and Marigold keeps the porch lantern lit until the last guest is home."],
	"sorrel": ["The stockroom ledger of kindnesses", "Sorrel keeps the stockroom shelves in strict order and a second, unofficial ledger beside them: who needs lamp oil before winter, whose boots are wearing thin. Prices stay the same for everyone, Sorrel says, but remembering is free, and the shop window stays warm and bright for late shoppers."],
	"flint": ["Learning the big forge", "Flint sweeps the forge floor twice a day, once for Tansy and once for luck, and keeps every bent nail he has ever made in a tin labeled 'almost.' Tansy says an apprentice who can laugh at an almost will mend anything in time, and Flint banks the coals each night so the smithy starts the morning warm."],
	"nettle": ["The green one, tasted once", "Nettle admits to tasting the green brew exactly once, against Old Puddle's advice, and describes it ever since as 'a meadow with opinions.' Chorlings steal sips from the cooling ladle when they please and pull the same face, and Nettle leaves the brewhouse door open so the evening air, and any small guest, can come and go under the lamplight."],
	"miller": ["Waiting for the wheel", "Miller Oat oils the mill wheel even while it stands still, so the day it turns again it will not complain. Neighbours leave sacks of grain by the door with notes pinned on, hopeful as seeds, and Miller Oat reads every note aloud to the quiet stones before hanging the lantern for the walk home."],
	"lantern-keeper": ["Lamps before fog", "Mina trims every Chimecross lamp before the fog can think about settling, walking the same round her grandmother walked. Chorlings sometimes follow her from lamp to lamp, free as sparks, and drift off whenever a better game appears, and Mina says a village that lights its gates is a village that expects its people home."],
	"street-gardener": ["Roots through the wall stones", "Fern mends the street walls around the roots that push through them, never the other way round, because the roots were there first and pay their rent in shade. She tucks herb seedlings into the mortar gaps for anyone to pick, and by evening the whole lane smells green and warm in the lantern light."],
	"market-runner": ["Twice across the square", "Copper runs Bramble's notes across the square twice for every one he writes, and has memorised which neighbours need the message read aloud and which need it folded small. Chorlings race Copper along the rooftops for the joy of it and always let the finish look close, and the last run of the day ends at home, where supper is warm."],
	"reed-tamer": ["Trust, offered not taken", "Reed says a Chorling's trust is offered, never taken, and the choosing always belongs to the Chorling. Dewberries help, patience helps more, and a quiet place to sit helps most of all; the ones who stay do so freely, and the ones who wander off are wished well under the evening stars."],
	"ledger": ["Chests kept for returning", "Ledger keeps every traveler's chest exactly as it was left, down to the ribbon on the latch, because coming home should feel like being expected. The bank book records deposits and withdrawals, but Ledger also remembers who promised to return by spring, and keeps a lamp in the window for them."],
}

static func voice(id: String) -> Array:
	return VOICES.get(id, [])

## This is a local, single-player prototype: no shared server or weather changes.
static func resonance(flags: Dictionary, zone: String) -> int:
	return clampi(int(flags.get("regional_resonance", {}).get(zone, 50)), 0, 100)

static func resonance_state(value: int) -> String:
	if value >= 75:
		return "Harmonious"
	if value >= 40:
		return "Unsteady"
	return "Fractured"
