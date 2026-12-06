## Field notes for the Bellkeeper's Journal. These are local observations, not objective cosmology.
## Keep the Great Bell's origin, the Fracture's cause, and other civilizations' ages unresolved.
const NOTES := {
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
