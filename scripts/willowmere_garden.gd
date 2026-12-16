extends RefCounted
## Dewfall Garden: Reedgate's quiet flowering sanctuary, east of the gate.
## Its record stone is the fourth Reedgate testimony (see Willowmere.SITES).
const BASE:=Vector3(-65,0,-76)
const SHRINE_OFFSET:=Vector3(0,0,-8.2)
const RECORD:="willowmere_dewfall"
static func shrine()->Vector3:
	return BASE+SHRINE_OFFSET
