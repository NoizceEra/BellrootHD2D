extends SceneTree
## C02 raw-load census 6 -> 2 -> 0: enemy deep/regional sheets, arsenal
## icons, deep_regions art, the journey ogg stream and online_visual
## sheets load via ResourceLoader (export-safe), not raw filesystem
## loads. Run:
##   godot --headless --path . --script tools/raw_load_resource_smoke.gd \
##     -- --qa-underroot-deep-combat --qa-underroot-routes
const Enemy=preload("res://scripts/enemy.gd")
const Arsenal=preload("res://scripts/underroot/arsenal.gd")
const DeepRegions=preload("res://scripts/underroot/deep_regions.gd")
const Journey=preload("res://scripts/underroot/journey.gd")
const OnlineVisual=preload("res://scripts/online_visual.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("FAIL "+label)
func _initialize()->void:
	for id in ["deep_skeleton","deep_husk","deep_automaton","deep_custodian"]:
		var frame:=Enemy.frame_of(id,0,0)
		check(id+" frame",frame!=null and frame.atlas!=null)
		check(id+" cell",frame!=null and frame.region.size.x>0.0 \
			and frame.region.size.x==frame.region.size.y)
	for id in Enemy.REGIONAL_ART:
		var cell:=192 if id=="rootglass_warden" else 96
		var frame:=Enemy.regional_frame(id,0,0,false)
		check(id+" regional",frame!=null and frame.atlas!=null \
			and frame.region.size==Vector2(cell,cell))
		var lite:=Enemy.regional_frame(id,7,14,true)
		check(id+" regional lite",lite!=null and lite.atlas!=null \
			and lite.region.size==Vector2(cell/2,cell/2))
	check("regional bad id",Enemy.regional_frame("nope",0,0)==null)
	var icon:=Arsenal.icon("rootglass")
	check("arsenal icon",icon!=null and icon.region.size==Vector2(40,40))
	check("arsenal hook icon",Arsenal.icon("rootglass_hook")!=null)
	check("arsenal bad id",Arsenal.icon("nope")==null)
	var unaa:=DeepRegions.art("unaa")
	check("deep_regions unaa",unaa!=null and unaa.get_width()>0)
	check("deep_regions items",DeepRegions.art("items")!=null)
	check("deep_regions bad id",DeepRegions.art("nope_xyz")==null)
	var music:=Journey._music_stream()
	check("journey music",music!=null and music.loop)
	var cached:=ResourceLoader.load("res://art/underroot/quiet_roots.ogg") as AudioStreamOggVorbis
	check("journey music duplicate",cached!=null and not cached.loop and music!=cached)
	for kind in ["bellstaff","imp"]:
		var visual:=OnlineVisual.new()
		visual.configure("Smoke",kind,kind=="imp")
		check("online_visual "+kind,visual.sheet!=null and visual.cell>0)
		visual.free()
	print("raw_load_resource_smoke: %d checks, %d failures"%[checks,failures])
	quit(1 if failures>0 else 0)
