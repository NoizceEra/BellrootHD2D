extends RefCounted
## Dressing for the three fen-annex marsh districts: Moonreed Pools (crescent moon
## basin), Shellsong Marsh (shell cairn with chimes) and Tideglass Grove (mirror pool
## with tideglass slab and brass bells). Centrepieces carry one collider each; deco
## pieces are non-solid and stay off the lanes.
const Kit=preload("res://scripts/lebellia_environment.gd")
const Marsh=preload("res://scripts/willowmere_marsh.gd")
const Swamp=preload("res://scripts/willowmere_swamp.gd")
const LAYOUT:Array=[
	{
		"base":Marsh.MOON,"title":"Moonreed Pools",
		"piece":"moon_basin","piece_yaw":0.0,"collider":Vector3(3.4,1.1,3.0),"pool":Color("cfe6ff"),
		"deco":[["moon_reed",Vector3(-3.1,0,-2.4),.3],["moon_reed",Vector3(3.0,0,-2.6),1.1],["moon_reed",Vector3(-3.5,0,1.7),2.2],["moon_reed",Vector3(3.6,0,1.5),.8],["moon_reed",Vector3(.5,0,-3.7),1.7],["wattle_fence",Vector3(0,0,-4.7),0.0],["wattle_fence",Vector3(4.5,0,.2),PI/2]],
		"lamps":[[Vector3(-3.1,0,2.0),0.0],[Vector3(3.1,0,1.8),PI]],
	},
	{
		"base":Marsh.SHELL,"title":"Shellsong Marsh",
		"piece":"shell_cairn","piece_yaw":0.0,"collider":Vector3(1.9,1.8,1.9),"pool":Color("ffd9a0"),
		"deco":[["shell_chime",Vector3(-3.4,0,1.5),.15],["shell_chime",Vector3(3.4,0,1.5),-.15],["shell_bed",Vector3(-2.7,0,-2.7),.4],["shell_bed",Vector3(2.8,0,-2.6),1.2],["shell_bed",Vector3(.3,0,3.4),2.4],["wattle_fence",Vector3(0,0,-4.7),0.0],["wattle_fence",Vector3(0,0,4.5),0.0]],
		"lamps":[[Vector3(-2.9,0,3.2),0.0],[Vector3(2.9,0,3.2),PI]],
	},
	{
		"base":Marsh.TIDE,"title":"Tideglass Grove",
		"piece":"mirror_pool","piece_yaw":0.0,"collider":Vector3(4.3,1.0,4.3),"pool":Color("bfeee6"),
		"deco":[["tide_bell",Vector3(-3.5,0,2.7),.5],["tide_bell",Vector3(3.7,0,-2.7),-2.4],["moon_reed",Vector3(-3.3,0,-2.6),.5],["moon_reed",Vector3(3.1,0,3.1),1.6],["shell_bed",Vector3(-2.7,0,3.4),.8],["wattle_fence",Vector3(0,0,-5.0),0.0],["wattle_fence",Vector3(0,0,4.7),0.0]],
		"lamps":[[Vector3(-3.4,0,1.2),0.0],[Vector3(3.5,0,-1.2),PI]],
	},
]
static func prop(world:Node3D,id:String,at:Vector3,yaw:float=0.0)->Node3D:
	var n:=Kit.prop(world,"marsh_"+id,at,1.0,yaw,"willowmere_marsh")
	if n!=null:
		n.remove_meta("capital_environment_id")
		n.set_meta("marsh_asset",id)
	return n
static func decorate(world:Node3D,lite:bool)->void:
	for row in LAYOUT:
		var base:Vector3=row.base
		if prop(world,row.piece,base,row.piece_yaw)!=null:
			var sz:Vector3=row.collider
			world._collider(base+Vector3(0,sz.y*.5,0),sz)
		var deco:Array=row.deco.slice(0,2) if lite else row.deco
		for d in deco:
			prop(world,d[0],base+d[1],d[2])
		for lamp in row.lamps:
			var off:Vector3=lamp[0]
			var yaw:float=lamp[1]
			if prop(world,"reed_lamp",base+off,yaw)!=null:
				var lantern:=off+Vector3(.62,2.10,-.02).rotated(Vector3.UP,yaw)
				Swamp.glow(world,[base+lantern],Color("ffdca0"),1.3)
		Swamp.glow(world,[base+Vector3(0,1.3,.2)],row.pool,1.1)
