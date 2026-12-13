extends RefCounted
## Canonical local main-story endpoint: the entire Great Plains route.
## Ordered records are existing save data. No new grant or save schema.
const W=preload("res://scripts/underroot/windgrass_story.gd")
static func complete(flags:Dictionary)->bool:
	var state:Variant=flags.get(W.KEY)
	return W.valid(state,flags) and state.records==W.ORDER
