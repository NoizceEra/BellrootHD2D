extends RefCounted
## Candidate content. Not a global inventory or multiplayer entitlement.
const ITEMS:={
	"choir_glass":{"name":"Choir Glass","kind":"material"},
	"rootglass":{"name":"Rootglass","kind":"material"},"reed_fibre":{"name":"Reed Fibre","kind":"material"},"silt_pearl":{"name":"Silt Pearl","kind":"material"},"brass_fragment":{"name":"Brass Fragment","kind":"material"},"memory_thread":{"name":"Memory Thread","kind":"material"},"bone_dust":{"name":"Pale Bone Dust","kind":"material"},"lantern_resin":{"name":"Lantern Resin","kind":"material"},"spring_coil":{"name":"Spring Coil","kind":"material"},
	"accord_lantern":{"name":"Accord Lantern","kind":"utility"},"silt_salve":{"name":"Silt Salve","kind":"consumable"},"rootglass_sabre":{"name":"Rootglass Sabre","kind":"weapon","role":"melee sidegrade"},"siltbound_staff":{"name":"Siltbound Staff","kind":"weapon","role":"cast sidegrade"},"ratchet_bow":{"name":"Ratchet Bow","kind":"weapon","role":"ranged sidegrade"},"hollow_maul":{"name":"Hollow Maul","kind":"weapon","role":"heavy sidegrade"},"accord_blades":{"name":"Accord Twin Blades","kind":"weapon","role":"dual sidegrade"},"rootglass_hook":{"name":"Rootglass Hook","kind":"weapon","role":"windhook sidegrade"},"veilcoat":{"name":"Veilweaver Coat","kind":"armor","role":"mobility"},"siltguard_mail":{"name":"Siltguard Mail","kind":"armor","role":"guard"},"brassward_helm":{"name":"Brassward Helm","kind":"armor","role":"utility"},"memory_charm":{"name":"Memory Charm","kind":"accessory"},"repair_key":{"name":"Harmonic Repair Key","kind":"quest"}}
const RECIPES:={
	"accord_lantern":{"reed_fibre":1,"lantern_resin":1},"silt_salve":{"silt_pearl":1,"reed_fibre":1},"rootglass_sabre":{"rootglass":2,"brass_fragment":1},"siltbound_staff":{"rootglass":1,"reed_fibre":2},"ratchet_bow":{"spring_coil":1,"reed_fibre":2},"hollow_maul":{"brass_fragment":2,"rootglass":1},"accord_blades":{"brass_fragment":1,"rootglass":1},"rootglass_hook":{"rootglass":1,"spring_coil":1},"veilcoat":{"memory_thread":2,"reed_fibre":1},"siltguard_mail":{"brass_fragment":2,"reed_fibre":1},"brassward_helm":{"brass_fragment":1,"spring_coil":1},"memory_charm":{"memory_thread":1,"silt_pearl":1},"repair_key":{"spring_coil":1,"brass_fragment":1}}
const FOES:={
	"dripglass_choir":{"name":"Dripglass Choir","art":"dripglass_choir","role":"optional Lumenwater encounter; sidestep the bell with the falling drop","drop":"choir_glass"},
	"bonewatch":{"name":"Bonewatch","art":"skeleton","role":"skeleton, delayed sweep; evade side","drop":"bone_dust"},
	"root_husk":{"name":"Root Husk","art":"husk","role":"root-reanimated husk, slow lunging strike; retreat","drop":"memory_thread"},
	"brass_revenant":{"name":"Brass Revenant","art":"automaton","role":"automaton, rotating sweep; recovery window","drop":"spring_coil"},
	"sporeling":{"name":"Sporeling","art":"sporeling","role":"small delayed disc; retreat","drop":""},
	"root_crawler":{"name":"Root Crawler","art":"root_crawler","role":"long narrow sweep; step sideways","drop":""},
	"lantern_moth":{"name":"Lantern Moth","art":"lantern_moth","role":"wide ring; center or retreat","drop":""},
	"vault_listener":{"name":"Listening Sentinel","art":"automaton","role":"short resonance burst; retreat","drop":""},
	"vault_relay":{"name":"Relay Keeper","art":"skeleton","role":"narrow sweeping line; sidestep","drop":""},
	"vault_custodian":{"name":"Vault Custodian","art":"custodian","role":"boss candidate, resonance lock and rotating rings","drop":"brass_fragment"}}
# Sequence with two independent accounts, a crafted lantern and an undecoded machine.
const QUESTS:=[
	{"id":"accord_witness","name":"An Accord Older Than Roads","region":"underroot_accord","site":"marl","requires":[],"speech":"The old rat surveyors and our springkeepers rebuilt the flood gates together. Ask Rook what he remembers."},
	{"id":"rat_testimony","name":"Two Ledgers","region":"underroot_accord","site":"rook","requires":["accord_witness"],"speech":"We have two copies of the same treaty, but neither names its first witnesses. Take both accounts, not a verdict."},
	{"id":"lumen_sample","name":"A Light for the Lower Road","region":"underroot_lumenwater","site":"spring","requires":["rat_testimony"],"speech":"Gather a fibre and resin here. The accord lantern is a practical tool, not a relic."},
	{"id":"lantern_craft","name":"The Shared Flame","region":"underroot_accord","site":"forge","requires":["lumen_sample"],"craft":"accord_lantern","speech":"The springkeepers and rat metalworkers still use this pattern. Carry it to the sealed machine gallery."},
	{"id":"machine_record","name":"A Machine Without a Maker","region":"underroot_archive","site":"machine","requires":["lantern_craft"],"speech":"The condenser is cold, yet the chest dial moves in time with the nearby roots. Neither the maker nor the age is established."},
	{"id":"report","name":"What the Roots Remember","region":"underroot_accord","site":"marl","requires":["machine_record"],"speech":"We can preserve a copy without claiming we know who built it. Bring this account to Northwatch when the survey closes."}]
const SITES:={
	"underroot_accord":{"marl":{"at":Vector3(-8,0,-3),"name":"Marl, Springkeeper","species":"salamander"},"rook":{"at":Vector3(8,0,-3),"name":"Rook, Rat Surveyor","species":"rat"},"forge":{"at":Vector3(0,0,5),"name":"Accord Workbench","species":""}},
	"underroot_lumenwater":{"spring":{"at":Vector3(0,0,-4),"name":"Lumenwater Spring","species":""}},
	"underroot_archive":{"machine":{"at":Vector3(0,0,-4),"name":"Dormant Navigator","species":""},"salvage":{"at":Vector3(8,0,5),"name":"Loose Brass Salvage","species":""}},"underroot_annex":{"index":{"at":Vector3(8,0,-3),"name":"Damaged Index Stone","species":""}}}
const GATHER:={"spring":{"reed_fibre":3,"lantern_resin":2,"silt_pearl":2,"rootglass":2},"salvage":{"brass_fragment":3,"spring_coil":2}}
const FUTURE_EXITS:={"underroot_lumenwater":"Willowmere — sealed waterway","underroot_archive":"Cloudgrove — uncharted root lift","underroot_accord":"Lebellia — old trade stair (survey unlock)"}
static func site_at(region:String,pos:Vector3)->String:
	if not pos.is_finite():return ""
	var sites:Dictionary=SITES.get(region,{})
	for id in sites:
		if pos.distance_to(sites[id].at)<=1.8:return id
	return ""
