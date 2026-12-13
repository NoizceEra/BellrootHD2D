extends RefCounted
## Stable, authored site contracts. No ownership or companion authority.
const SITES := {
	"bramble_cabin":{"name":"Bramblebrook Keeper's Cabin","region":"chimecross","style":"log_cabin","door":Vector3(-80,0,6),"habitat":Vector3(-68,0,17),"chorling":"wickbun"},
	"clover_pavilion":{"name":"Cloverbell Seed Pavilion","region":"chimecross","style":"petal_tent","door":Vector3(-48,0,-17),"habitat":Vector3(-29,0,-7),"chorling":"plumslug"},
	"oldroot_shrine":{"name":"Oldroot Wayside Shrine","region":"chimecross","style":"root_shrine","door":Vector3(-49,0,18),"habitat":Vector3(-29,0,9),"chorling":"pebblebeak"},
	"aether_windhouse":{"name":"Aetherfern Windhouse","region":"cloudgrove","style":"sail_house","door":Vector3(151,0,-214),"habitat":Vector3(161,0,-199),"chorling":"spoolfin"},
	"starweft_lens":{"name":"Starweft Lens Tower","region":"cloudgrove","style":"lens_tower","door":Vector3(190,0,-213),"habitat":Vector3(196,0,-188),"chorling":"starpip"},
	"nimbus_camp":{"name":"Nimbus Wayfarer's Camp","region":"cloudgrove","style":"canopy_tent","door":Vector3(183,0,-164),"habitat":Vector3(200,0,-184),"chorling":"coppercoil"},
	"moonreed_hut":{"name":"Moonreed Reedweaver's Hut","region":"willowmere","style":"reed_hut","door":Vector3(-65,0,-153),"habitat":Vector3(-56,0,-144),"chorling":"siltwhisk"},
	"shellsong_vault":{"name":"Shellsong Shellhouse","region":"willowmere","style":"shell_dome","door":Vector3(-45,0,-153),"habitat":Vector3(-31,0,-142),"chorling":"thimblecrab"},
	"tideglass_lodge":{"name":"Tideglass Stilt Retreat","region":"willowmere","style":"stilt_house","door":Vector3(-43,0,-124),"habitat":Vector3(-29,0,-126),"chorling":"inknewt"},
}
const PASSAGES := {"bramble_rootway":["bramble_cabin","oldroot_shrine"],"sky_rootway":["aether_windhouse","nimbus_camp"],"fen_rootway":["moonreed_hut","tideglass_lodge"]}
