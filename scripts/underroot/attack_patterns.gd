extends RefCounted
## Local candidate telegraphs; every geometry uses the same predicate for warning and hit.
static func spec(id:String,phase_two:bool=false)->Dictionary:
	match id:
		"dripglass_choir":return {"shape":"cone","radius":3.2,"arc":.41,"delay":1.45,"cd":4.5,"mult":1.4,"name":"Dripglass Choir"}
		"bonewatch":return {"shape":"line","length":4.4,"width":1.25,"delay":.95,"cd":4.8,"mult":1.35,"name":"Bone sweep"}
		"root_husk":return {"shape":"disc","radius":1.8,"delay":1.35,"cd":5.8,"mult":1.55,"name":"Root eruption"}
		"brass_revenant":return {"shape":"ring","inner":1.0,"radius":3.2,"delay":1.25,"cd":5.4,"mult":1.4,"name":"Resonance ring"}
		"sporeling":return {"shape":"disc","radius":1.25,"delay":1.05,"cd":4.2,"mult":1.05,"name":"Spore burst"}
		"root_crawler":return {"shape":"line","length":5.4,"width":.85,"delay":1.15,"cd":5.2,"mult":1.3,"name":"Root rake"}
		"lantern_moth":return {"shape":"ring","inner":1.55,"radius":3.0,"delay":1.4,"cd":5.8,"mult":1.2,"name":"Lantern halo"}
		"vault_listener":return {"shape":"disc","radius":2.0,"delay":1.4,"cd":5.8,"mult":1.05,"name":"Listening burst"}
		"vault_relay":return {"shape":"line","length":5.6,"width":1.1,"delay":1.5,"cd":5.5,"mult":1.2,"name":"Relay sweep"}
		"vault_custodian":
			return {"shape":"ring","inner":1.15,"radius":3.8,"delay":1.4,"cd":4.2,"mult":1.45,"name":"Archive pulse"} if phase_two else {"shape":"line","length":6.0,"width":2.1,"delay":1.5,"cd":5.5,"mult":1.4,"name":"Custodian sweep"}
	return {}
static func contains(s:Dictionary,origin:Vector3,axis:Vector3,p:Vector3)->bool:
	var d:=Vector2(p.x-origin.x,p.z-origin.z)
	if s.shape=="cone":
		var a:=Vector2(axis.x,axis.z).normalized()
		return d.length_squared()<=s.radius*s.radius and (d.length_squared()<.0001 or d.normalized().dot(a)>=cos(s.arc))
	if s.shape=="line":
		var a:=Vector2(axis.x,axis.z).normalized()
		return absf(d.dot(a))<=s.length*.5 and absf(d.dot(Vector2(-a.y,a.x)))<=s.width*.5
	if s.shape=="ring":return d.length()>=s.inner and d.length()<=s.radius
	return d.length()<=s.radius
