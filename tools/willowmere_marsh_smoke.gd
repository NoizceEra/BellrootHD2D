extends SceneTree
## Moonreed Pools, Shellsong Marsh and Tideglass Grove: imported marsh GLBs, colliders
## clear of lanes and gathers, labels, lamps, Three Reflections record with rollback and
## the SwampLife sway/wisp node.
const Marsh=preload("res://scripts/willowmere_marsh.gd")
const Art=preload("res://scripts/willowmere_marsh_art.gd")
const Fen=preload("res://scripts/willowmere_fen.gd")
const Swamp=preload("res://scripts/willowmere_swamp.gd")
const Items=preload("res://scripts/items.gd")
class P extends Node3D:
	var alive:=true
class Stream extends RefCounted:
	var live:Dictionary={}
	func update(_p:Vector3)->void:pass
class W extends Node3D:
	var room_stream:=Stream.new()
	var region_stream:=Stream.new()
	var bounds:Array=[]
	var boxes:Array=[]
	var lamps:Array=[]
	var texts:Array=[]
	var cyls:=0
	func _mat(_tex:Texture2D)->Material:return StandardMaterial3D.new()
	func _cyl(_pos:Vector3,_top:float,_bottom:float,_h:float,_mat:Material,_sides:int=10)->void:cyls+=1
	func _collider(at:Vector3,size:Vector3)->void:
		bounds.append(Rect2(Vector2(at.x,at.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
	func _box(pos:Vector3,size:Vector3,_mat:Material)->void:
		boxes.append(Rect2(Vector2(pos.x,pos.z)-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z)))
	func _light(pos:Vector3,color:Color,energy:float,reach:float,shadows:bool)->OmniLight3D:
		var l:=OmniLight3D.new()
		l.position=pos
		l.light_color=color
		l.light_energy=energy
		l.omni_range=reach
		l.shadow_enabled=shadows
		add_child(l)
		return l
class Hud extends RefCounted:
	var banners:Array=[]
	var dialogs:Array=[]
	var toasts:Array=[]
	func banner(t:String,s:String)->void:banners.append([t,s])
	func show_dialog(t:String,s:String)->void:dialogs.append([t,s])
	func toast(t:String)->void:toasts.append(t)
class Presence extends Node:
	var connected:=false
	var connecting:=false
	var fen_requested:=false
	func home_active()->bool:return false
	func fen_vault_active()->bool:return false
	func fen_active()->bool:return false
class Dungeon extends RefCounted:
	func inside()->bool:return false
class G extends Node:
	var player:=P.new()
	var world:=W.new()
	var shared_presence:=Presence.new()
	var dungeon:=Dungeon.new()
	var hud:=Hud.new()
	var flags:Dictionary={"chests":[],"bag":{},"gear":{},"coins":100}
	var saves:=true
	var combat:=false
	var message:=""
	var denied:=""
	func in_combat()->bool:return combat
	func save_game()->bool:return saves
	func say(v:String)->void:message=v
	func _deny(v:String)->bool:
		denied=v
		message=v
		return false
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	var g:=G.new()
	root.add_child(g)
	g.add_child(g.player)
	g.add_child(g.world)
	g.add_child(g.shared_presence)
	# 1. District ground: each centre sits inside its own annex plateau rect.
	var ground:Dictionary={Marsh.MOON:Rect2(-70,-157,18,20),Marsh.SHELL:Rect2(-52,-157,28,20),Marsh.TIDE:Rect2(-52,-137,28,16)}
	for base in ground:
		check(Fen.holds(base),"marsh ground "+str(base))
		check((ground[base] as Rect2).has_point(Vector2(base.x,base.z)),"centre inside district rect")
	check(not Fen.holds(Vector3(-20,0,-147)) and not Fen.holds(Vector3(-61,0,-100)),"void beyond marsh")
	# 2. Art: standard and lite budgets, single-surface GLBs, colliders fit and stay clear.
	var spur:=[Rect2(-69.6,-144.35,5.4,1.7),Rect2(-35.7,-154.85,9.4,1.7),Rect2(-35.6,-133.85,9.2,1.7),Rect2(-58.5,-147.95,18.0,1.9),Rect2(-38.95,-144.5,1.9,12.6)]
	var gathers:=[Vector3(-68,0,-143),Vector3(-28,0,-154),Vector3(-28,0,-133)]
	for lite in [true,false]:
		var host:=W.new()
		root.add_child(host)
		Art.decorate(host as Node3D,lite)
		var meshes:=0
		var labels:=0
		for node in host.get_children():
			if node is Label3D:
				labels+=1
			elif node.has_meta("marsh_asset"):
				meshes+=1
				var id:String=node.get_meta("marsh_asset")
				check(id in ["moon_basin","moon_reed","reed_lamp","shell_cairn","shell_chime","shell_bed","mirror_pool","tide_bell","wattle_fence"],"known marsh prop")
				var found:=node.find_children("*","MeshInstance3D",true,false)
				check(found.size()==1 and found[0].mesh.get_surface_count()==1,"imported GLB "+id)
		check(meshes==(15 if lite else 30),"marsh models %d"%meshes)
		check(labels==0,"no duplicate marsh labels")
		check(host.bounds.size()==3,"marsh collisions")
		check(host.lamps.size()==9,"marsh lights")
		for b in host.bounds:
			var r:Rect2=b
			var inside:=false
			for k in ground:
				if (ground[k] as Rect2).encloses(r):
					inside=true
					check(r.size.x<=(Marsh.TOUCH-.45)*2.0 and r.size.y<=(Marsh.TOUCH-.45)*2.0,"touch reach from collider axis")
			check(inside,"collider inside a district")
			for s in spur:
				check(not r.intersects(s),"collider clear of lane spur")
			for gp in gathers:
				check(not r.grow(.8).has_point(Vector2(gp.x,gp.z)),"collider clear of gather")
			check(not r.grow(.4).has_point(Vector2(-73,-150)),"collider clear of bridge head")
		for i in host.bounds.size():
			for j in range(i):
				check(not (host.bounds[i] as Rect2).intersects(host.bounds[j]),"marsh colliders do not overlap")
		host.free()
	# 3. Marsh path pads built by the Fen region: spur to every gather, pads linked.
	var ph:=W.new()
	root.add_child(ph)
	Fen._marsh(ph,{"path":null})
	check(ph.boxes.size()==12,"marsh path boxes")
	var covered:=0
	for gp in gathers:
		var hit:=false
		for r in ph.boxes:
			if (r as Rect2).has_point(Vector2(gp.x,gp.z)):
				hit=true
		check(hit,"gather on a marsh path")
		covered+=1
	var linked:=false
	for r in ph.boxes:
		if (r as Rect2).has_point(Vector2(-49.5,-147)):
			linked=true
	check(linked,"moonreed and shellsong pads linked")
	check(ph.bounds.size()==3 and ph.lamps.size()==9,"Fen._marsh builds art")
	ph.free()
	# 4. SwampLife: registered flora, drifting wisps, gentle sway after a tick.
	var lh:=W.new()
	root.add_child(lh)
	Swamp.decorate(lh as Node3D,"fen",false)
	var life2:Node=lh.get_node_or_null("SwampLife")
	check(life2!=null,"life added by swamp decorate")
	var items:Array=life2.get("items")
	var wisps:Array=life2.get("wisps")
	check(items.size()>=20,"registered sway flora %d"%items.size())
	check(wisps.size()==7,"drift wisps")
	var moved:=false
	life2.call("_process",0.6)
	for it in items:
		if absf((it.node as Node3D).rotation.z)>0.0001:
			moved=true
	check(moved,"sway moves flora")
	var orbiting:=true
	for w in wisps:
		var p3:Vector3=(w.node as Node3D).position
		var c3:Vector3=w.centre
		check(absf(Vector2(p3.x-c3.x,p3.z-c3.z).length()-float(w.radius))<0.05,"wisp orbit radius")
		check(p3.y>0.2 and p3.y<2.5,"wisp height")
	check(orbiting,"wisps orbit")
	for node in lh.get_children():
		if node.has_meta("swamp_asset") and String(node.get_meta("swamp_asset"))=="heron":
			check((node as Node3D).rotation.z==0.0,"heron does not sway")
	lh.free()
	# 5. Three Reflections: prompt, combat gate, rollback, no duplicate payout.
	g.player.global_position=Marsh.MOON+Vector3(0,0,2.2)
	check(Fen.prompt(g)=="[E]  Look into the Moonreed Mirror","moonreed prompt")
	g.player.global_position=Marsh.SHELL+Vector3(0,0,1.35)
	check(Fen.prompt(g)=="[E]  Look into the Shellsong Cairn","shellsong prompt")
	g.player.global_position=Marsh.TIDE+Vector3(0,0,2.55)
	check(Fen.prompt(g)=="[E]  Look into the Tideglass Mirror","tideglass prompt")
	g.player.global_position=Marsh.MOON+Vector3(0,0,2.2)
	g.combat=true
	Fen.interact(g,false)
	check(Marsh.count(g.flags)==0 and g.denied!="","combat gate")
	g.combat=false
	g.denied=""
	g.saves=false
	Fen.interact(g,false)
	check(Marsh.count(g.flags)==0 and not Marsh.seen(g.flags,"moonreed_mirror"),"reflection rollback")
	check(g.hud.banners.is_empty(),"no banner on rolled back reflection")
	g.saves=true
	Fen.interact(g,false)
	check(Marsh.seen(g.flags,"moonreed_mirror") and Marsh.count(g.flags)==1,"first reflection recorded")
	check(g.hud.banners.back()[1]=="Reflection recorded - 1 of 3","first reflection banner")
	Fen.interact(g,false)
	check(Marsh.count(g.flags)==1 and g.hud.dialogs.back()[0]=="Moonreed Mirror","seen reflection shows dialog")
	g.player.global_position=Marsh.SHELL+Vector3(0,0,1.35)
	Fen.interact(g,false)
	check(Marsh.count(g.flags)==2 and not Marsh.complete(g.flags) and g.flags.coins==100,"second reflection no reward")
	g.player.global_position=Marsh.TIDE+Vector3(0,0,2.55)
	g.saves=false
	Fen.interact(g,false)
	check(Marsh.count(g.flags)==2 and not Marsh.complete(g.flags) and g.flags.coins==100,"completion rollback")
	g.saves=true
	Fen.interact(g,false)
	check(Marsh.complete(g.flags) and g.flags.coins==240 and Items.count(g.flags,"lantern_broth")==2,"three reflections reward")
	check(g.hud.banners.back()[0]=="Three Reflections","completion banner")
	Fen.interact(g,false)
	check(g.flags.coins==240 and Items.count(g.flags,"lantern_broth")==2,"no duplicate reflection reward")
	check(Marsh.reflect(g.flags,"moonreed_mirror")==0 and Marsh.reflect(g.flags,"nope")==0,"reflect guards")
	check(Marsh.looks(g.flags,"tideglass_mirror").contains("tideglass"),"reflection text")
	g.free()
	print("MARSH_REFLECTIONS_SMOKE ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
