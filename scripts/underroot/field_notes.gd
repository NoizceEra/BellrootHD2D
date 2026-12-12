extends RefCounted
const REGION:="underroot_lumenwater"
const PUBLIC:=["spring","fungal_bank","root_span","waterline","stone_vista","survey_post"]
const SECRETS:=["reed_notch","shell_imprint","silt_measure","weathered_mark"]
const RECORDS:={
	"spring":{"at":Vector3(0,0,-4),"name":"Lumenwater Spring","note":"Clear water gathers beneath the roots."},
	"fungal_bank":{"at":Vector3(-12,0,5),"name":"Glowcap Bank","note":"The taller caps gather beside the damp bank."},
	"root_span":{"at":Vector3(12,0,-2.5),"name":"Root Span","note":"Two roots meet above the dry crossing."},
	"waterline":{"at":Vector3(-6,0,4),"name":"Waterline","note":"Shallow channels mark an earlier water level."},
	"stone_vista":{"at":Vector3(14,0,7),"name":"Stone Vista","note":"The stream reflects a pale shelf of stone."},
	"survey_post":{"at":Vector3(-12,0,-5),"name":"Survey Post","note":"Two marks point in different directions; their dates are unknown."},
	"reed_notch":{"at":Vector3(-15,0,9),"name":"Reed Notch","note":"A small notch lies beside the reeds; its purpose is unclear."},
	"shell_imprint":{"at":Vector3(5,0,9),"name":"Shell Imprint","note":"A shallow spiral in the silt may be a shell impression."},
	"silt_measure":{"at":Vector3(6,0,-7),"name":"Silt Measure","note":"Three parallel scratches are visible on a loose stone."},
	"weathered_mark":{"at":Vector3(-5,0,-8),"name":"Weathered Mark","note":"A worn mark resembles one on the survey post, but the link is uncertain."}}
static func nearby(local:Vector3)->String:
	if not local.is_finite():return ""
	var result:=""
	var best:=1.6
	for id in RECORDS:
		var distance:float=local.distance_to(RECORDS[id].at)
		if distance<=best:
			best=distance
			result=id
	return result
