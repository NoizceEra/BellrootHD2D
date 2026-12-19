extends RefCounted
const RESIDENTS := {
 "bramble_cabin": {
  "name": "Alder",
  "role": "Woodland keeper",
  "art": "hermit",
  "target": "bramble_rootway",
  "title": "A Gift Beneath the Bark",
  "ask": "Read the old seed tally beneath this cabin. My grandfather left it for a traveler.",
  "done": "It was a promise, never a debt.",
  "material": "wickthread",
  "count": 2,
  "coins": 24
 },
 "clover_pavilion": {
  "name": "Pippa",
  "role": "Seed gardener",
  "art": "farmer",
  "target": "oldroot_shrine",
  "title": "The Missing Season",
  "ask": "Read the Wayside Shrine record. Does it remember our missing season?",
  "done": "Perhaps the empty season is the one we make ourselves.",
  "material": "bark",
  "count": 2,
  "coins": 20
 },
 "oldroot_shrine": {
  "name": "Sedge",
  "role": "Wayside keeper",
  "art": "priest",
  "target": "clover_pavilion",
  "title": "A Calendar of Roots",
  "ask": "Read the Seed Pavilion calendar; its seasons may be older than our bell.",
  "done": "Both accounts deserve a place here.",
  "material": "mist",
  "count": 2,
  "coins": 22
 },
 "aether_windhouse": {
  "name": "Cirrus",
  "role": "Sailwright",
  "art": "owl_wayfinder",
  "target": "sky_rootway",
  "title": "The Wind That Returns",
  "ask": "Follow the floor grate and read the old survey in the gallery.",
  "done": "Two arrows, neither crossed out. Keep both routes open.",
  "material": "kite_silk",
  "count": 2,
  "coins": 60
 },
 "starweft_lens": {
  "name": "Vesper",
  "role": "Sky observer",
  "art": "owl_archivist",
  "target": "nimbus_camp",
  "title": "Stars Under Canvas",
  "ask": "Read the notes at Nimbus Camp. A traveler saw stars below the clouds.",
  "done": "A sky beneath a sky. Leave a blank page for the next observer.",
  "material": "sky_dew",
  "count": 2,
  "coins": 55
 },
 "nimbus_camp": {
  "name": "Lark",
  "role": "Traveling cartographer",
  "art": "owl_wayfinder_festival",
  "target": "starweft_lens",
  "title": "An Upside-down Map",
  "ask": "Read the account at the Lens Tower. Perhaps my map is not upside down.",
  "done": "We can chart what we see without pretending to know where the tree ends.",
  "material": "driftglass",
  "count": 1,
  "coins": 65
 },
 "moonreed_hut": {
  "name": "Nerin",
  "role": "Reedweaver",
  "art": "turtle_orra_work",
  "target": "fen_rootway",
  "title": "The High-water Thread",
  "ask": "Read the cellar record beneath the marsh; its tide mark matches my doorway.",
  "done": "Two histories, one dry shelf. I shall weave both dates into the next door.",
  "material": "wickthread",
  "count": 3,
  "coins": 54
 },
 "shellsong_vault": {
  "name": "Tallow",
  "role": "Shell archivist",
  "art": "turtle_hesh_work",
  "target": "tideglass_lodge",
  "title": "The Guest Without a Date",
  "ask": "Read the Stilt Retreat ledger; a guest left a drawing there.",
  "done": "An undated journey can still belong in our archive.",
  "material": "lantern_amber",
  "count": 2,
  "coins": 60
 },
 "tideglass_lodge": {
  "name": "Mallow",
  "role": "Marsh host",
  "art": "turtle_talla",
  "target": "shellsong_vault",
  "title": "Journeys Instead of Years",
  "ask": "Read the Shellhouse tablets before we add another entry to our guestbook.",
  "done": "Another crossing remembered. Rest here whenever the marsh brings you back.",
  "material": "mist",
  "count": 3,
  "coins": 56
 }
}
const Items=preload("res://scripts/items.gd")
const Props=preload("res://scripts/underroot/props.gd")
const Lore=preload("res://scripts/lore.gd")
## Oral-history voice ids (#296) keyed by resident room id. Heard once
## the resident's request is complete; recorded in flags.testimonies
## like every other testimony, so the journal needs no new format.
const VOICES := {
 "bramble_cabin": "hinterland-alder",
 "clover_pavilion": "hinterland-pippa",
 "oldroot_shrine": "hinterland-sedge",
 "aether_windhouse": "hinterland-cirrus",
 "starweft_lens": "hinterland-vesper",
 "nimbus_camp": "hinterland-lark",
 "moonreed_hut": "hinterland-nerin",
 "shellsong_vault": "hinterland-tallow",
 "tideglass_lodge": "hinterland-mallow",
}
static func voice_id(id:String)->String:return VOICES.get(id,"")
static func spot(centre:Vector3)->Vector3:
	return centre+Vector3(-3.55,0,2.65)
static func accepted(id:String)->String:return "hinterland_request_"+id
static func resolved(id:String)->String:return "hinterland_resolved_"+id
static func record(id:String)->String:return "hinterland_read_"+id
static func state(flags:Dictionary,id:String)->String:
	if not RESIDENTS.has(id):return ""
	if resolved(id) in flags.chests:return "complete"
	if not accepted(id) in flags.chests:return "offer"
	return "ready" if record(RESIDENTS[id].target) in flags.chests else "seeking"
static func remember(game:Node,id:String)->bool:
	var key:=record(id)
	if key in game.flags.chests:return true
	game.flags.chests.append(key)
	if game.save_game():return true
	game.flags.chests.erase(key)
	return false
static func converse(game:Node,id:String)->bool:
	if not RESIDENTS.has(id):return false
	var r:Dictionary=RESIDENTS[id]
	var current:=state(game.flags,id)
	var presence:Node=game.shared_presence
	if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
		game._deny("Local requests are available in solo play.")
		return true
	if current=="complete":
		var voice:String=voice_id(id)
		if voice!="" and not voice in game.flags.get("testimonies",[]):
			var account:Array=Lore.voice(voice)
			if account.size()==2 and game.record_testimony(voice):
				game.say(r.name+" - "+str(account[0])+": "+str(account[1]))
				return true
		game.say(r.name+": "+r.done)
		return true
	if current=="seeking":
		game.say(r.name+": "+r.ask)
		return true
	var previous:Dictionary=game.flags.duplicate(true)
	if current=="offer":
		game.flags.chests.append(accepted(id))
		if not game.save_game():
			game.flags=previous
			game._deny("The request could not be saved.")
			return true
		game.say(r.name+" - "+r.title+": "+r.ask)
		return true
	if current=="ready":
		game.flags.chests.append(resolved(id))
		Items.add(game.flags,r.material,r.count)
		game.flags.coins=int(game.flags.get("coins",0))+int(r.coins)
		if not game.save_game():
			game.flags=previous
			game._deny("The reward could not be saved.")
			return true
		game.say(r.name+": "+r.done+" (+"+str(r.count)+" "+Items.ITEMS[r.material].name+", +"+str(r.coins)+" Chimes)")
	return true

static func dress(world:Node3D,id:String,centre:Vector3)->Node3D:
	if not RESIDENTS.has(id):return null
	var r:Dictionary=RESIDENTS[id]
	var actor:=Node3D.new()
	actor.name="Resident_"+id
	actor.position=spot(centre)
	world.add_child(actor)
	var sheet:=load("res://art/heroes/"+r.art+".png") as Texture2D
	if sheet!=null:
		var sprite:=preload("res://scripts/hinterland_resident_idle.gd").new()
		sprite.configure(sheet,world)
		actor.add_child(sprite)
	var sign:=Label3D.new()
	sign.text=r.name+" - "+r.role
	sign.position=Vector3(0,1.9,0)
	sign.font_size=28
	sign.pixel_size=.005
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.modulate=Color("ffe7bc")
	actor.add_child(sign)
	var wood:=Props.material(Color("9a784c"))
	var paper:=Props.material(Color("e2d5a6"))
	var accent:=Props.material(Color("a5cbd1") if id in ["aether_windhouse","starweft_lens","nimbus_camp"] else Color("b9d1a0"))
	var at:=Vector3(-.73,0,.1)
	match id:
		"bramble_cabin":
			for i in 3:Props.cylinder(actor,at+Vector3(0,.13+i*.1,0),.28-i*.035,.30-i*.035,.12,wood,7)
		"clover_pavilion":
			Props.box(actor,at+Vector3(0,.12,0),Vector3(.54,.24,.42),wood)
			for i in 3:Props.cylinder(actor,at+Vector3((i-1)*.16,.35,0),.06,.10,.22,accent,6)
		"oldroot_shrine":
			Props.cylinder(actor,at+Vector3(0,.28,0),.07,.14,.56,wood,6)
			Props.cylinder(actor,at+Vector3(0,.60,0),.11,.24,.28,paper,8)
		"aether_windhouse":
			var sail:=Props.box(actor,at+Vector3(0,.41,0),Vector3(.58,.54,.05),accent)
			sail.rotation.z=.22
			Props.cylinder(actor,at+Vector3(0,.36,0),.035,.06,.72,wood,6)
		"starweft_lens":
			Props.cylinder(actor,at+Vector3(0,.25,0),.08,.22,.5,wood,7)
			var lens:=Props.cylinder(actor,at+Vector3(0,.63,0),.23,.16,.20,accent,10)
			lens.rotation.x=.8
		"nimbus_camp":
			Props.box(actor,at+Vector3(0,.16,0),Vector3(.55,.30,.39),wood)
			Props.box(actor,at+Vector3(0,.34,0),Vector3(.45,.04,.31),paper)
		"moonreed_hut":
			for i in 4:Props.cylinder(actor,at+Vector3((i-1.5)*.11,.35,0),.025,.045,.70,accent,6)
			Props.box(actor,at+Vector3(0,.28,0),Vector3(.48,.06,.16),wood)
		"shellsong_vault":
			for i in 3:Props.cylinder(actor,at+Vector3(0,.10+i*.14,0),.25-i*.04,.27-i*.04,.13,paper,9)
		"tideglass_lodge":
			Props.cylinder(actor,at+Vector3(0,.16,0),.23,.21,.32,wood,8)
			Props.cylinder(actor,at+Vector3(0,.34,0),.24,.24,.06,accent,8)
	return actor
