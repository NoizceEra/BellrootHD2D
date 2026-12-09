extends RefCounted
## Trusted cosmetic pack definitions; only these namespaces may be mounted.
const IDS:=["falling-leaves","fog"]
const MAX_BYTES:=4000000
static func source(id:String,ext:String)->String:
	return "res://art/vfx/weather/"+id+"/"+id+"-web"+ext
static func destination(id:String,ext:String)->String:
	return "res://bellroot_optional/ambient/"+id+ext
