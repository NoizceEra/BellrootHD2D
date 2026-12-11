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
