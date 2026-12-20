extends RefCounted
## Original low-profile scenic landmarks. No new colliders, loot or safe zones.
const B=preload("res://scripts/biome.gd")
const P=preload("res://scripts/underroot/props.gd")
const StaticBatch=preload("res://scripts/static_batch.gd")
const SCENES:={
 "Rimeshelf":["Frostglass Cairn","b4d5ed","e0f1f8",0],
 "Weeping Roots":["Rainroot Hollow","527e6b","92e8ce",1],
 "Fogwood":["Veilstone Glade","6f7096","c1b5ed",2],
 "Orchard Boughs":["Honeybough Rest","a98449","e8c566",3],
 "Storm Crown":["Stormwatch Stones","656681","ddd1a1",0],
 "Reedmarsh":["Reedlight Bank","6d9057","c9dba1",1],
 "Amber Fields":["Sunseed Clearing","b58a48","e9cd72",3],
 "Glasswater Shore":["Glasspetal Bank","81bac4","d9f0ed",0],
 "Emberdeep":["Embercap Shelf","754c3e","e6ac68",2],
 "Starfall Heights":["Starglass Cairn","8279b7","dac9ed",0],
 "The Silent Root":["Hushed Lantern","696078","aba7ce",2]
}
static func site(name:String,important:Array)->Vector3:
	# Find an inset area by the real warped biome, river, pond and road functions.
	for land in B.LANDS:
		if land[0]!=name:continue
		var rect:Rect2=land[1]
		for ix in range(3,int(rect.size.x)-2,3):
			for iz in range(3,int(rect.size.y)-2,3):
				var p:=Vector3(rect.position.x+ix,0,rect.position.y+iz)
				if B.land(p)!=name:continue
				var v:=Vector2(p.x,p.z)
				if B.road_distance(v)<3.0 or B.water_distance(v)<2.5 or absf(p.x-B.river_x(p.z))<3.4:continue
				var clear:=true
				for prior in important:
					if p.distance_squared_to(prior)<16.0:clear=false;break
				if clear:return p
	return Vector3.INF
static func dress(parent:Node3D,at:Vector3,name:String,profile:Array,lite:bool)->Node3D:
	var n:=Node3D.new()
	n.name="Scenic_"+name.replace(" ","_")
	parent.add_child(n)
	n.position=at
	var base:=P.material(Color(profile[1]))
	var accent:=P.material(Color(profile[2]),.20)
	var kind:int=profile[3]
	for i in (2 if lite else 4):
		var theta:=float(i)*TAU/4.0
		var pos:=Vector3(cos(theta)*.66,0,sin(theta)*.66)
		match kind:
			0:
				var m:=P.cylinder(n,pos+Vector3.UP*.27,.06,.26,.54,accent,5)
				m.rotation.z=.12*sin(theta)
			1:
				for j in 2:
					var stem:=P.box(n,pos+Vector3(j*.12,.20,0),Vector3(.05,.4,.05),base)
					stem.rotation.z=.20*float(j)
				P.cylinder(n,pos+Vector3(.1,.42,0),.07,.12,.11,accent,6)
			2:
				P.cylinder(n,pos+Vector3.UP*.15,.07,.13,.30,base,6)
				P.cylinder(n,pos+Vector3.UP*.34,.12,.25,.13,accent,7)
			3:
				P.cylinder(n,pos+Vector3.UP*.14,.18,.15,.28,base,8)
				P.cylinder(n,pos+Vector3.UP*.31,.20,.12,.10,accent,7)
	P.cylinder(n,Vector3(0,.13,0),.27,.39,.26,base,7)
	P.cylinder(n,Vector3(0,.31,0),.10,.23,.18,accent,6)
	for node in n.get_children():
		if node is GeometryInstance3D:
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end=28.0 if lite else 48.0
	# Draw-call ratchet (opt wave 34 census): each pocket was ~10
	# unnamed shadow-off cylinders in two materials — the largest
	# named in-frustum family at the orchard and roots spots (10
	# surfaces each), refused by the world join sweep only for the
	# named holder and the 48/28 range. Join in place per material
	# (10 -> 2 surfaces per pocket, prims/colours identical); the
	# range-preserving opt-in keeps 48/28 with no fade margin, so
	# nothing draws farther than before. Holder name/position stay.
	StaticBatch.join_kit_landmarks(n,0,true,28.0 if lite else 48.0,0.0)
	return n
static func surface(parent:Node3D,important:Array,lite:bool)->int:
	var count:=0
	for name in SCENES:
		var pos:=site(name,important)
		if not pos.is_finite():continue
		dress(parent,pos,SCENES[name][0],SCENES[name],lite)
		important.append(pos)
		count+=1
	return count
