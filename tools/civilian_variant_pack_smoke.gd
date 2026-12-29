extends SceneTree
## Actual compiled Web package, stock native headless engine; no real user
## saves, credentials, browser, network benchmark or earned campaign claim.
const DETACHED := [
	"frog_amber","frog_azure","frog_moss","frog_plum","frog_rose",
	"owl_ash","owl_barn","owl_dusk","owl_russet","owl_umber",
	"rat_blue","rat_charcoal","rat_cocoa","rat_cream",
	"turtle_ivory","turtle_ochre","turtle_slate"]
const RETAINED := [
	"frog_jade","owl_snow","rat_silver","turtle_jade","rat_russet","turtle_coral","turtle_olive"]
var checks:=0
var fails:=0
var models:GDScript
var lite:GDScript
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("CIVILIAN_VARIANT_FAIL "+label)
func path_of(stem:String)->String:
	return "res://art/capital_pixel/roam_var_"+stem+".png"
func sha(image:Image)->String:
	var ctx:=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(image.get_data())
	return ctx.finish().hex_encode()
func atlas_digest(texture:Texture2D)->String:
	var im:=texture.get_image()
	if im==null:return ""
	if im.is_compressed() and im.decompress()!=OK:return ""
	im.convert(Image.FORMAT_RGBA8)
	return sha(im)
func snapshot(root_node:Node,which:String)->void:
	var variants:Dictionary={}
	var rows:Array=[]
	for raw in root_node.find_children("*","Sprite3D",true,false):
		var actor:=raw as Sprite3D
		var id:String=str(actor.get_meta("capital_model_id",""))
		if not id.begins_with("roam_var_"):continue
		var source:String=models.atlas_id(id,lite.on())
		var frame:=actor.texture as AtlasTexture
		check(frame!=null and frame.atlas!=null and frame.atlas.resource_path=="res://art/capital_pixel/"+source+".png","actual actor texture "+which+"/"+id)
		check(actor.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST and actor.modulate.a==1.0,"actual actor alpha/filter "+which+"/"+id)
		for dir in 8:
			check(models.select_frame(actor,dir,4) and actor.texture.region==Rect2(320,dir*80,80,80),"actual walk frame "+which+"/"+id)
			check(models.select_frame(actor,dir,0) and actor.texture.region==Rect2(0,dir*80,80,80),"actual idle frame "+which+"/"+id)
		models.select_frame(actor,0,0)
		variants[id]=int(variants.get(id,0))+1
	for id in variants:rows.append([id,variants[id],models.atlas_id(id,lite.on())])
	rows.sort_custom(func(a,b):return a[0]<b[0])
	print("CIVILIAN_VARIANT_ROSTER ",which," ",JSON.stringify(rows))
	check(not variants.is_empty(),"actual regional civilian roster "+which)
	if which=="capital":check(variants.size()==24,"all capital variant identities")
func close_ui(world:Node,g:Node)->void:
	if world.arrival.locked():world.arrival.finish()
	g.hud.close_menus()
	g.hud.dialog_panel.hide()
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if args.size()<3 or not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty() or OS.has_feature("web"):
		quit(2);return
	var original:=args[0]
	var f:=FileAccess.open(original,FileAccess.READ)
	var save_path:=scratch.path_join("civilian-hero.json")
	var attempt:=scratch.path_join("civilian-far.pck")
	if f==null or FileAccess.file_exists(save_path) or FileAccess.file_exists(attempt):
		quit(2);return
	var size:=f.get_length()
	f.close()
	var baseline:bool="--expect-resident" in args
	models=load("res://scripts/capital_species_3d.gd")
	lite=load("res://scripts/lite.gd")
	for stem in DETACHED:
		check(ResourceLoader.exists(path_of(stem),"Texture2D")==baseline,"exact expected boot membership "+stem)
	for stem in RETAINED:
		check(ResourceLoader.exists(path_of(stem),"Texture2D"),"retained resident/Lite atlas "+stem)
		var frame:AtlasTexture=models.frame("roam_var_"+stem,0,0)
		check(frame!=null and frame.atlas!=null,"retained selected frame "+stem)
	var world:Node=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var g:Node=world.game
	var pack:Node=world.later_pack
	pack.mount_path=attempt
	pack.setup(PackedStringArray(["--later-pack=%d"%size]))
	g.save_path=save_path
	g.new_game("hammer","CivilianQA")
	close_ui(world,g)
	for stem in DETACHED:check(not ResourceLoader.has_cached(path_of(stem)),"no early variant decode "+stem)
	var rook:Node=null
	for ally in g.allies:
		if ally.class_id=="rook":rook=ally
	check(rook!=null and rook.sprite.texture is AtlasTexture and rook.sprite.texture.atlas!=null,"eager Rook still has real art")
	if rook!=null and rook.sprite.texture is AtlasTexture and rook.sprite.texture.atlas!=null:
		check(rook.sprite.texture.atlas.resource_path==path_of("rat_silver" if lite.on() else "rat_russet"),"eager Rook exact atlas")
	check(g.save_game(),"fresh starter checkpoint")
	var hash:=FileAccess.get_sha256(save_path)
	check(g.load_game() and not pack.mounted and FileAccess.get_sha256(save_path)==hash,"starter Continue does not need far pack")
	close_ui(world,g)
	# Isolated story-gate fixture, not actual earned progression certification.
	g.flags.chests.append("lebellia_test_road_open")
	g.player.level=12
	g.player.refresh_stats()
	g.flags.coins=500
	var city:GDScript=load("res://scripts/lebellia.gd")
	g.dungeon._move(city.GATE)
	check(city.nearby(g.player.global_position)=="entry" and g.save_game(),"actual Wayfarer Gate checkpoint")
	hash=FileAccess.get_sha256(save_path)
	var pos:Vector3=g.player.global_position
	var fees:int=g.flags.coins
	check(not city.move(g,city.ARRIVAL,10),"paid capital gate refuses absent far pack")
	check(g.player.global_position==pos and g.flags.coins==fees and FileAccess.get_sha256(save_path)==hash and not world.region_stream.live.has("lebellia"),"gate preserves hero/fee/checkpoint")
	check(DirAccess.copy_absolute(original,attempt)==OK and FileAccess.get_sha256(original)==FileAccess.get_sha256(attempt),"exact far pack copied")
	pack.request()
	pack._process(0.2)
	check(pack.mounted and FileAccess.get_sha256(save_path)==hash,"actual mount preserves checkpoint")
	# All original raw artwork restored, including atlases not selected in Lite.
	# Compare per-atlas pixels and every actual directional/pose region.
	var all:Array=DETACHED+RETAINED
	all.sort()
	var pixel_images:Dictionary={}
	for stem in all:
		var tex:Texture2D=ResourceLoader.load(path_of(stem),"Texture2D") as Texture2D
		check(tex!=null,"original imported texture restored "+stem)
		if tex==null:continue
		var im:=tex.get_image()
		if im.is_compressed():im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		pixel_images["roam_var_"+stem]=im
		var digest:String=sha(im)
		check(not digest.is_empty() and tex.get_size()==Vector2(800,640),"original 8x10 texture "+stem)
		var selected:String=models.atlas_id("roam_var_"+stem,lite.on())
		var hashes:=PackedStringArray()
		for dir in 8:
			for col in 10:
				var frame:AtlasTexture=models.frame("roam_var_"+stem,dir,col)
				var ok:=frame!=null and frame.atlas!=null and frame.atlas.resource_path=="res://art/capital_pixel/"+selected+".png" and frame.region==Rect2(col*80,dir*80,80,80)
				check(ok,"exact source/direction/pose "+stem)
				if ok:
					if not pixel_images.has(selected):
						var img:=frame.atlas.get_image()
						if img.is_compressed():img.decompress()
						img.convert(Image.FORMAT_RGBA8)
						pixel_images[selected]=img
					var cached:Image=pixel_images[selected]
					hashes.append(sha(cached.get_region(Rect2i(frame.region))))
		print("CIVILIAN_VARIANT_ATLAS ",stem," ",digest," ",sha_strings(hashes))
	check(city.interact(g) and world.region_stream.live.has("lebellia"),"actual gate enters capital")
	check(g.player.global_position.is_equal_approx(city.ARRIVAL) and g.flags.coins==fees,"actual arrival/fee unchanged")
	close_ui(world,g)
	if world.region_stream.live.has("lebellia"):snapshot(world.region_stream.live.lebellia.root,"capital")
	check(city.move(g,city.RETURN),"actual return to starter")
	close_ui(world,g)
	g.flags.chests.append("cloudgrove_test_road_open")
	var cloud:GDScript=load("res://scripts/cloudgrove.gd")
	g.dungeon._move(g.town.npc_position("hopper")+Vector3(0,0,0.7))
	check(g.sky_ferry(true) and world.region_stream.live.has("cloudgrove"),"actual Sky Ferry after mount")
	close_ui(world,g)
	if world.region_stream.live.has("cloudgrove"):snapshot(world.region_stream.live.cloudgrove.root,"cloudgrove")
	check(g.sky_ferry(false) if g.town.nearby()=="gale" else city.move(g,city.RETURN),"return from sky")
	world.queue_free()
	await process_frame
	print("CIVILIAN_VARIANT_RESULT ",checks," checks; ",fails," failures; lite=",lite.on())
	quit(0 if fails==0 else 1)
func sha_strings(values:PackedStringArray)->String:
	return "\n".join(values).sha256_text()
