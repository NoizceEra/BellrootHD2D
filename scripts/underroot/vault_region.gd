extends RefCounted
const P=preload("res://scripts/underroot/props.gd")
const L=preload("res://scripts/underroot/landing.gd")
const H=preload("res://scripts/underroot/hushbell.gd")
const A=preload("res://scripts/underroot/next_act.gd")
static func build(lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="LanternVault"
	var stone:=H.tex("stone",Color("#a2a6bb"),Vector3(12,8,1))
	var wall:=H.tex("stone",Color("#686577"),Vector3(4,3,1))
	var brass:=P.material(Color("#b39160"))
	var teal:=P.material(Color("#89dfd0"),.8)
	var gold:=P.material(Color("#f3c583"),.8)
	L.solid(n,Vector3(0,-.35,0),Vector3(40,.7,26),stone)
	for side in [-1,1]:
		L.solid(n,Vector3(0,2,side*13.2),Vector3(41,4,.8),wall)
		L.solid(n,Vector3(side*20.2,2,0),Vector3(.8,4,26),wall)
		# Partition walls leave a six-unit wide central passage, no sealed exit.
		for x in [-6.,6.]:
			L.solid(n,Vector3(x,1.65,side*8.2),Vector3(.8,3.3,9.6),wall)
			P.cylinder(n,Vector3(x,1.9,side*3.6),.5,.6,3.8,brass,8)
			P.box(n,Vector3(x,2.9,side*3.05),Vector3(.46,.6,.18),teal)
	for x in [-6.,6.]:
		P.box(n,Vector3(x,3.8,0),Vector3(.8,.5,7.6),brass)
	for x in [-16.,-3.,9.]:
		P.lantern(n,Vector3(x,0,8.0),lite)
		P.lantern(n,Vector3(x,0,-8.0),lite)
	P.box(n,Vector3(0,.04,0),Vector3(38,.08,5.5),P.material(Color("#827a6b")))
	for id in A.SITES:
		var at:Vector3=A.SITES[id]
		P.cylinder(n,at+Vector3(0,.14,-.8),1.05,1.2,.28,brass,12)
		P.box(n,at+Vector3(0,.68,-.9),Vector3(.9,1.15,.65),wall)
		P.box(n,at+Vector3(0,1.25,-.9),Vector3(1.0,.15,.75),gold)
		H.label(n,at+Vector3.UP*2.1,{"listen":"Listening Hall","relay":"Resonance Gallery","custodian":"Custodian Court"}[id])
	# Existing partitions are physical cover; no new collision.
	for x in [-6.,6.]:
		H.label(n,Vector3(x,2.5,4.5),"Stone cover")
	P.cylinder(n,A.REST+Vector3(0,.08,0),1.3,1.4,.16,brass,12)
	P.lantern(n,A.REST+Vector3(-1.2,0,0),true)
	H.label(n,A.REST+Vector3.UP*1.9,"Rest shelter")
	H.label(n,Vector3(-16,2.2,0),"Return to Annex")
	for i in 12:
		var t:=TAU*float(i)/12
		var marker:=P.box(n,Vector3(12+cos(t)*3.5,.05,sin(t)*3.5),Vector3(.16,.08,.7),teal)
		marker.rotation.y=-t
	preload("res://scripts/ch4_annex_vault_accord_depth.gd").decorate(n,"underroot_vault")
	return n
